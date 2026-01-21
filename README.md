# SynapseBridge

Neural interface protocol delivering tokenized exposure to thought-to-action technology breakthroughs, cognitive enhancement systems, and direct brain connectivity advancement.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

SynapseBridge is a decentralized protocol built on the Stacks blockchain that enables tokenized investment in neural interface research and cognitive enhancement technologies. The protocol features a dual-token system consisting of the SYNAPSE fungible token and Neural Node NFTs, combined with a tiered staking mechanism and research contribution tracking.

## Features

### Dual Token System
- **SYNAPSE Token (SIP-010 Compatible)**: Primary fungible token for the ecosystem with 6 decimal places
- **Neural Node NFT**: Non-fungible tokens representing ownership stakes in neural research nodes

### Tiered Staking Mechanism
- Three-tier system based on staked token amounts
- **Basic Tier**: 100 SYNAPSE tokens (100% reward multiplier)
- **Advanced Tier**: 500 SYNAPSE tokens (125% reward multiplier)
- **Elite Tier**: 1,000 SYNAPSE tokens (150% reward multiplier)

### Research Contribution System
- Contributor registration and reputation tracking
- Neural Node minting for tier-qualified stakers
- Contribution scoring and reputation accumulation

### Protocol Governance
- Multi-admin support with owner-controlled permissions
- Configurable reward rates (up to 10%)
- Emergency pause functionality

## Technical Specifications

| Parameter | Value |
|-----------|-------|
| Blockchain | Stacks |
| Smart Contract Language | Clarity 3 |
| Token Symbol | SYNAPSE |
| Token Decimals | 6 |
| Initial Supply | 1,000,000 SYNAPSE |
| Maximum Supply | 10,000,000 SYNAPSE |
| Stake Cooldown | 144 blocks (~24 hours) |
| Default Reward Rate | 100 basis points (1%) |

### Tier Thresholds

| Tier | Required Stake | Reward Multiplier |
|------|----------------|-------------------|
| None | < 100 tokens | 100% |
| Basic | 100 tokens | 125% |
| Advanced | 500 tokens | 150% |
| Elite | 1,000 tokens | 175% |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- Node.js v16 or higher (for testing)
- Git

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-org/SynapseBridge.git
cd SynapseBridge
```

2. Navigate to the contract directory:
```bash
cd SynapseBridge_contract
```

3. Install dependencies and verify setup:
```bash
clarinet check
```

4. Run the test suite:
```bash
clarinet test
```

5. Launch the local development console:
```bash
clarinet console
```

## Usage Examples

### Initialize the Protocol

```clarity
;; Deploy and initialize (contract owner only)
(contract-call? .SynapseBridge initialize)
```

### Token Operations

```clarity
;; Transfer SYNAPSE tokens
(contract-call? .SynapseBridge transfer u1000000 tx-sender 'ST1RECIPIENT... none)

;; Transfer with memo
(contract-call? .SynapseBridge transfer u1000000 tx-sender 'ST1RECIPIENT... (some 0x68656c6c6f))

;; Check balance
(contract-call? .SynapseBridge get-balance tx-sender)
```

### Staking Operations

```clarity
;; Stake 500 SYNAPSE tokens
(contract-call? .SynapseBridge stake-tokens u500000000)

;; Check stake information
(contract-call? .SynapseBridge get-stake-info tx-sender)

;; Check pending rewards
(contract-call? .SynapseBridge get-pending-rewards tx-sender)

;; Claim rewards
(contract-call? .SynapseBridge claim-rewards)

;; Unstake tokens (after cooldown period)
(contract-call? .SynapseBridge unstake-tokens u250000000)
```

### Neural Node Operations

```clarity
;; Register as a research contributor
(contract-call? .SynapseBridge register-contributor)

;; Mint a Neural Node (requires Basic tier or higher)
(contract-call? .SynapseBridge mint-neural-node "cognitive-enhancement")

;; Submit research contribution
(contract-call? .SynapseBridge submit-contribution u1 u100)

;; Transfer Neural Node
(contract-call? .SynapseBridge transfer-neural-node u1 'ST1RECIPIENT...)

;; Get Neural Node data
(contract-call? .SynapseBridge get-neural-node u1)
```

### Administrative Operations

```clarity
;; Add administrator (owner only)
(contract-call? .SynapseBridge add-admin 'ST1NEWADMIN...)

;; Remove administrator (owner only)
(contract-call? .SynapseBridge remove-admin 'ST1ADMIN...)

;; Pause protocol
(contract-call? .SynapseBridge set-protocol-paused true)

;; Update reward rate (in basis points, max 1000 = 10%)
(contract-call? .SynapseBridge set-reward-rate u200)

;; Deactivate a neural node
(contract-call? .SynapseBridge deactivate-node u1)
```

## Contract Functions

### Public Functions

| Function | Description | Access |
|----------|-------------|--------|
| `initialize` | Mint initial token supply to contract owner | Owner |
| `transfer` | Transfer SYNAPSE tokens between accounts | Any |
| `stake-tokens` | Stake tokens to earn rewards and tier status | Any |
| `unstake-tokens` | Withdraw staked tokens (after cooldown) | Stakers |
| `claim-rewards` | Claim accumulated staking rewards | Stakers |
| `register-contributor` | Register as a research contributor | Any |
| `mint-neural-node` | Create a Neural Node NFT | Tier 1+ |
| `submit-contribution` | Add contribution to owned Neural Node | Node Owner |
| `transfer-neural-node` | Transfer Neural Node ownership | Node Owner |
| `add-admin` | Grant admin privileges | Owner |
| `remove-admin` | Revoke admin privileges | Owner |
| `set-protocol-paused` | Enable/disable protocol operations | Admin |
| `set-reward-rate` | Configure staking reward rate | Admin |
| `deactivate-node` | Disable a Neural Node | Admin |

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-name` | Get token name | "SynapseBridge Token" |
| `get-symbol` | Get token symbol | "SYNAPSE" |
| `get-decimals` | Get token decimals | u6 |
| `get-balance` | Get account token balance | uint |
| `get-total-supply` | Get total token supply | uint |
| `get-token-uri` | Get token metadata URI | string |
| `get-stake-info` | Get user staking details | tuple |
| `get-total-staked` | Get total staked tokens | uint |
| `get-pending-rewards` | Calculate pending rewards | uint |
| `get-neural-node` | Get Neural Node metadata | tuple |
| `get-neural-node-owner` | Get Neural Node owner | principal |
| `get-total-neural-nodes` | Get total nodes minted | uint |
| `get-contributor-info` | Get contributor details | tuple |
| `get-total-contributions` | Get total contributions | uint |
| `is-protocol-paused` | Check pause status | bool |
| `get-reward-rate` | Get current reward rate | uint |
| `is-admin` | Check admin status | bool |
| `get-tier-thresholds` | Get tier requirements | tuple |
| `get-user-tier` | Get user's current tier | uint |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR_UNAUTHORIZED | Caller lacks required permissions |
| u101 | ERR_INSUFFICIENT_BALANCE | Insufficient token balance |
| u102 | ERR_INVALID_AMOUNT | Invalid amount specified |
| u103 | ERR_NODE_EXISTS | Neural Node already exists |
| u104 | ERR_NODE_NOT_FOUND | Neural Node not found |
| u105 | ERR_PROTOCOL_PAUSED | Protocol is currently paused |
| u106 | ERR_INVALID_TIER | User tier insufficient for operation |
| u107 | ERR_ALREADY_REGISTERED | User already registered |
| u108 | ERR_NOT_REGISTERED | User not registered |
| u109 | ERR_COOLDOWN_ACTIVE | Stake cooldown period active |
| u110 | ERR_INVALID_RECIPIENT | Invalid transfer recipient |

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks testnet wallet in Clarinet:
```bash
clarinet integrate
```

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

3. Initialize the contract after deployment:
```bash
stx call_contract_func <contract-address> SynapseBridge initialize --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Conduct security audit (recommended)
3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Initialize and verify:
```bash
stx call_contract_func <contract-address> SynapseBridge initialize --mainnet
```

### Post-Deployment Checklist

- [ ] Verify contract deployment on explorer
- [ ] Call `initialize` to mint initial supply
- [ ] Add trusted administrators via `add-admin`
- [ ] Configure reward rate if different from default
- [ ] Test all functions on deployed contract
- [ ] Publish contract source for verification

## Security Notes

### Access Control
- Contract owner has exclusive rights to initialize, add/remove admins
- Administrators can pause protocol, adjust reward rates, and deactivate nodes
- All privileged functions include authorization checks

### Staking Security
- 144-block cooldown period (~24 hours) prevents flash loan attacks
- Users can only unstake amounts up to their staked balance
- Tier calculations are performed atomically with stake updates

### Token Security
- SIP-010 compliant transfer function with sender verification
- Maximum supply cap of 10 million tokens
- Reward rate capped at 10% (1000 basis points) to prevent inflation attacks

### Protocol Safety
- Emergency pause functionality for all public operations
- Neural Node ownership verified before transfers and contributions
- Self-transfer prevention on token and NFT transfers

### Recommendations
- Conduct independent security audit before mainnet deployment
- Implement multi-signature control for owner address
- Monitor protocol state and admin actions
- Establish incident response procedures
- Consider time-locks for critical parameter changes

### Known Considerations
- Reward calculations depend on block height accuracy
- Large unstaking events may affect protocol liquidity
- Neural Node deactivation is irreversible

## License

This project is licensed under the MIT License. See the LICENSE file for details.

---

For more information, visit [https://synapsebridge.io](https://synapsebridge.io)
