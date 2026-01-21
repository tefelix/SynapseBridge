;; title: SynapseBridge
;; version: 1.0.0
;; summary: Neural interface protocol with tokenized exposure to cognitive enhancement technology
;; description: A decentralized platform for tokenized investment in thought-to-action technology,
;;              cognitive enhancement systems, and brain connectivity advancement research.

;; ============================================
;; TRAITS
;; ============================================

;; ============================================
;; TOKEN DEFINITIONS
;; ============================================

;; SYNAPSE token - primary protocol token for neural interface ecosystem
(define-fungible-token synapse-token)

;; Neural Node NFT - represents ownership stake in neural research nodes
(define-non-fungible-token neural-node uint)

;; ============================================
;; CONSTANTS
;; ============================================

;; Contract owner
(define-constant CONTRACT_OWNER tx-sender)

;; Error codes
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INSUFFICIENT_BALANCE (err u101))
(define-constant ERR_INVALID_AMOUNT (err u102))
(define-constant ERR_NODE_EXISTS (err u103))
(define-constant ERR_NODE_NOT_FOUND (err u104))
(define-constant ERR_PROTOCOL_PAUSED (err u105))
(define-constant ERR_INVALID_TIER (err u106))
(define-constant ERR_ALREADY_REGISTERED (err u107))
(define-constant ERR_NOT_REGISTERED (err u108))
(define-constant ERR_COOLDOWN_ACTIVE (err u109))
(define-constant ERR_INVALID_RECIPIENT (err u110))

;; Protocol parameters
(define-constant TOKEN_DECIMALS u6)
(define-constant INITIAL_SUPPLY u1000000000000) ;; 1 million tokens with 6 decimals
(define-constant MAX_SUPPLY u10000000000000) ;; 10 million tokens max
(define-constant STAKE_COOLDOWN_BLOCKS u144) ;; ~24 hours at 10 min blocks

;; Research tier thresholds (tokens required)
(define-constant TIER_BASIC u100000000) ;; 100 tokens
(define-constant TIER_ADVANCED u500000000) ;; 500 tokens
(define-constant TIER_ELITE u1000000000) ;; 1000 tokens

;; ============================================
;; DATA VARIABLES
;; ============================================

;; Protocol state
(define-data-var protocol-paused bool false)
(define-data-var total-staked uint u0)
(define-data-var neural-node-counter uint u0)
(define-data-var total-research-contributions uint u0)
(define-data-var reward-rate uint u100) ;; Basis points (1% = 100)

;; ============================================
;; DATA MAPS
;; ============================================

;; User staking information
(define-map user-stakes
    principal
    {
        amount: uint,
        stake-block: uint,
        last-claim-block: uint,
        tier: uint
    }
)

;; Neural node metadata
(define-map neural-node-data
    uint
    {
        owner: principal,
        creation-block: uint,
        research-type: (string-ascii 50),
        contribution-score: uint,
        active: bool
    }
)

;; Research contributor registry
(define-map research-contributors
    principal
    {
        registered: bool,
        total-contributions: uint,
        reputation-score: uint,
        join-block: uint
    }
)

;; Protocol administrators
(define-map protocol-admins principal bool)

;; ============================================
;; PRIVATE FUNCTIONS
;; ============================================

;; Check if caller is contract owner or admin
(define-private (is-authorized)
    (or (is-eq tx-sender CONTRACT_OWNER)
        (default-to false (map-get? protocol-admins tx-sender)))
)

;; Calculate user's research tier based on staked amount
(define-private (calculate-tier (amount uint))
    (if (>= amount TIER_ELITE)
        u3
        (if (>= amount TIER_ADVANCED)
            u2
            (if (>= amount TIER_BASIC)
                u1
                u0
            )
        )
    )
)

;; Calculate pending rewards for a user
(define-private (calculate-rewards (user principal))
    (match (map-get? user-stakes user)
        stake-data
            (let (
                (blocks-staked (- stacks-block-height (get last-claim-block stake-data)))
                (staked-amount (get amount stake-data))
                (tier-multiplier (+ u100 (* (get tier stake-data) u25))) ;; 100%, 125%, 150%, 175%
            )
                (/ (* (* staked-amount blocks-staked) (var-get reward-rate) tier-multiplier) u10000000)
            )
        u0
    )
)

;; ============================================
;; PUBLIC FUNCTIONS
;; ============================================

;; Initialize protocol - mint initial supply to contract owner
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (try! (ft-mint? synapse-token INITIAL_SUPPLY CONTRACT_OWNER))
        (ok true)
    )
)

;; Transfer SYNAPSE tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) ERR_UNAUTHORIZED)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (not (is-eq sender recipient)) ERR_INVALID_RECIPIENT)
        (asserts! (not (var-get protocol-paused)) ERR_PROTOCOL_PAUSED)
        (match memo
            memo-data (begin (print memo-data) true)
            true
        )
        (ft-transfer? synapse-token amount sender recipient)
    )
)

;; Stake SYNAPSE tokens to participate in neural research rewards
(define-public (stake-tokens (amount uint))
    (let (
        (current-stake (default-to
            { amount: u0, stake-block: stacks-block-height, last-claim-block: stacks-block-height, tier: u0 }
            (map-get? user-stakes tx-sender)
        ))
        (new-total (+ (get amount current-stake) amount))
        (new-tier (calculate-tier new-total))
    )
        (asserts! (not (var-get protocol-paused)) ERR_PROTOCOL_PAUSED)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (try! (ft-transfer? synapse-token amount tx-sender (as-contract tx-sender)))
        (map-set user-stakes tx-sender {
            amount: new-total,
            stake-block: (if (is-eq (get amount current-stake) u0) stacks-block-height (get stake-block current-stake)),
            last-claim-block: stacks-block-height,
            tier: new-tier
        })
        (var-set total-staked (+ (var-get total-staked) amount))
        (print { event: "tokens-staked", user: tx-sender, amount: amount, new-tier: new-tier })
        (ok new-total)
    )
)

;; Unstake SYNAPSE tokens (subject to cooldown)
(define-public (unstake-tokens (amount uint))
    (let (
        (stake-data (unwrap! (map-get? user-stakes tx-sender) ERR_NOT_REGISTERED))
        (staked-amount (get amount stake-data))
        (stake-block (get stake-block stake-data))
    )
        (asserts! (not (var-get protocol-paused)) ERR_PROTOCOL_PAUSED)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (<= amount staked-amount) ERR_INSUFFICIENT_BALANCE)
        (asserts! (>= (- stacks-block-height stake-block) STAKE_COOLDOWN_BLOCKS) ERR_COOLDOWN_ACTIVE)
        (let (
            (remaining (- staked-amount amount))
            (new-tier (calculate-tier remaining))
        )
            (try! (as-contract (ft-transfer? synapse-token amount tx-sender tx-sender)))
            (if (is-eq remaining u0)
                (map-delete user-stakes tx-sender)
                (map-set user-stakes tx-sender {
                    amount: remaining,
                    stake-block: stake-block,
                    last-claim-block: stacks-block-height,
                    tier: new-tier
                })
            )
            (var-set total-staked (- (var-get total-staked) amount))
            (print { event: "tokens-unstaked", user: tx-sender, amount: amount })
            (ok remaining)
        )
    )
)

;; Claim staking rewards
(define-public (claim-rewards)
    (let (
        (stake-data (unwrap! (map-get? user-stakes tx-sender) ERR_NOT_REGISTERED))
        (rewards (calculate-rewards tx-sender))
    )
        (asserts! (not (var-get protocol-paused)) ERR_PROTOCOL_PAUSED)
        (asserts! (> rewards u0) ERR_INVALID_AMOUNT)
        (try! (as-contract (ft-mint? synapse-token rewards tx-sender)))
        (map-set user-stakes tx-sender (merge stake-data { last-claim-block: stacks-block-height }))
        (print { event: "rewards-claimed", user: tx-sender, amount: rewards })
        (ok rewards)
    )
)

;; Register as a research contributor
(define-public (register-contributor)
    (let (
        (existing (map-get? research-contributors tx-sender))
    )
        (asserts! (not (var-get protocol-paused)) ERR_PROTOCOL_PAUSED)
        (asserts! (is-none existing) ERR_ALREADY_REGISTERED)
        (map-set research-contributors tx-sender {
            registered: true,
            total-contributions: u0,
            reputation-score: u100,
            join-block: stacks-block-height
        })
        (print { event: "contributor-registered", user: tx-sender })
        (ok true)
    )
)

;; Mint a Neural Node NFT (requires minimum stake tier)
(define-public (mint-neural-node (research-type (string-ascii 50)))
    (let (
        (stake-data (unwrap! (map-get? user-stakes tx-sender) ERR_NOT_REGISTERED))
        (node-id (+ (var-get neural-node-counter) u1))
    )
        (asserts! (not (var-get protocol-paused)) ERR_PROTOCOL_PAUSED)
        (asserts! (>= (get tier stake-data) u1) ERR_INVALID_TIER)
        (try! (nft-mint? neural-node node-id tx-sender))
        (map-set neural-node-data node-id {
            owner: tx-sender,
            creation-block: stacks-block-height,
            research-type: research-type,
            contribution-score: u0,
            active: true
        })
        (var-set neural-node-counter node-id)
        (print { event: "neural-node-minted", node-id: node-id, owner: tx-sender, research-type: research-type })
        (ok node-id)
    )
)

;; Submit research contribution (increases node's contribution score)
(define-public (submit-contribution (node-id uint) (contribution-value uint))
    (let (
        (node-data (unwrap! (map-get? neural-node-data node-id) ERR_NODE_NOT_FOUND))
        (contributor-data (unwrap! (map-get? research-contributors tx-sender) ERR_NOT_REGISTERED))
    )
        (asserts! (not (var-get protocol-paused)) ERR_PROTOCOL_PAUSED)
        (asserts! (is-eq (get owner node-data) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (get active node-data) ERR_NODE_NOT_FOUND)
        (map-set neural-node-data node-id
            (merge node-data { contribution-score: (+ (get contribution-score node-data) contribution-value) })
        )
        (map-set research-contributors tx-sender
            (merge contributor-data {
                total-contributions: (+ (get total-contributions contributor-data) contribution-value),
                reputation-score: (+ (get reputation-score contributor-data) (/ contribution-value u10))
            })
        )
        (var-set total-research-contributions (+ (var-get total-research-contributions) contribution-value))
        (print { event: "contribution-submitted", node-id: node-id, value: contribution-value })
        (ok true)
    )
)

;; Transfer Neural Node NFT
(define-public (transfer-neural-node (node-id uint) (recipient principal))
    (let (
        (node-data (unwrap! (map-get? neural-node-data node-id) ERR_NODE_NOT_FOUND))
    )
        (asserts! (not (var-get protocol-paused)) ERR_PROTOCOL_PAUSED)
        (asserts! (is-eq (get owner node-data) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (not (is-eq tx-sender recipient)) ERR_INVALID_RECIPIENT)
        (try! (nft-transfer? neural-node node-id tx-sender recipient))
        (map-set neural-node-data node-id (merge node-data { owner: recipient }))
        (print { event: "neural-node-transferred", node-id: node-id, from: tx-sender, to: recipient })
        (ok true)
    )
)

;; ============================================
;; ADMIN FUNCTIONS
;; ============================================

;; Add protocol administrator
(define-public (add-admin (new-admin principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set protocol-admins new-admin true)
        (print { event: "admin-added", admin: new-admin })
        (ok true)
    )
)

;; Remove protocol administrator
(define-public (remove-admin (admin principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-delete protocol-admins admin)
        (print { event: "admin-removed", admin: admin })
        (ok true)
    )
)

;; Pause/unpause protocol
(define-public (set-protocol-paused (paused bool))
    (begin
        (asserts! (is-authorized) ERR_UNAUTHORIZED)
        (var-set protocol-paused paused)
        (print { event: "protocol-paused-updated", paused: paused })
        (ok true)
    )
)

;; Update reward rate (basis points)
(define-public (set-reward-rate (new-rate uint))
    (begin
        (asserts! (is-authorized) ERR_UNAUTHORIZED)
        (asserts! (<= new-rate u1000) ERR_INVALID_AMOUNT) ;; Max 10%
        (var-set reward-rate new-rate)
        (print { event: "reward-rate-updated", new-rate: new-rate })
        (ok true)
    )
)

;; Deactivate a neural node (admin only)
(define-public (deactivate-node (node-id uint))
    (let (
        (node-data (unwrap! (map-get? neural-node-data node-id) ERR_NODE_NOT_FOUND))
    )
        (asserts! (is-authorized) ERR_UNAUTHORIZED)
        (map-set neural-node-data node-id (merge node-data { active: false }))
        (print { event: "node-deactivated", node-id: node-id })
        (ok true)
    )
)

;; ============================================
;; READ-ONLY FUNCTIONS
;; ============================================

;; Get token name
(define-read-only (get-name)
    (ok "SynapseBridge Token")
)

;; Get token symbol
(define-read-only (get-symbol)
    (ok "SYNAPSE")
)

;; Get token decimals
(define-read-only (get-decimals)
    (ok TOKEN_DECIMALS)
)

;; Get token balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance synapse-token account))
)

;; Get total supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply synapse-token))
)

;; Get token URI
(define-read-only (get-token-uri)
    (ok (some u"https://synapsebridge.io/token-metadata.json"))
)

;; Get user stake information
(define-read-only (get-stake-info (user principal))
    (ok (map-get? user-stakes user))
)

;; Get total staked tokens
(define-read-only (get-total-staked)
    (ok (var-get total-staked))
)

;; Get pending rewards for user
(define-read-only (get-pending-rewards (user principal))
    (ok (calculate-rewards user))
)

;; Get neural node data
(define-read-only (get-neural-node (node-id uint))
    (ok (map-get? neural-node-data node-id))
)

;; Get neural node owner
(define-read-only (get-neural-node-owner (node-id uint))
    (ok (nft-get-owner? neural-node node-id))
)

;; Get total neural nodes minted
(define-read-only (get-total-neural-nodes)
    (ok (var-get neural-node-counter))
)

;; Get contributor information
(define-read-only (get-contributor-info (contributor principal))
    (ok (map-get? research-contributors contributor))
)

;; Get total research contributions
(define-read-only (get-total-contributions)
    (ok (var-get total-research-contributions))
)

;; Get protocol paused status
(define-read-only (is-protocol-paused)
    (ok (var-get protocol-paused))
)

;; Get current reward rate
(define-read-only (get-reward-rate)
    (ok (var-get reward-rate))
)

;; Check if address is admin
(define-read-only (is-admin (address principal))
    (ok (default-to false (map-get? protocol-admins address)))
)

;; Get tier thresholds
(define-read-only (get-tier-thresholds)
    (ok {
        basic: TIER_BASIC,
        advanced: TIER_ADVANCED,
        elite: TIER_ELITE
    })
)

;; Get user tier
(define-read-only (get-user-tier (user principal))
    (match (map-get? user-stakes user)
        stake-data (ok (get tier stake-data))
        (ok u0)
    )
)
