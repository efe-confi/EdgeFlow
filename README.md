# EdgeFlow

Network infrastructure protocol providing synthetic exposure to 5G proliferation, edge computing deployment, and distributed compute advancement.

## Overview

EdgeFlow is a Clarity smart contract deployed on the Stacks blockchain that enables users to stake STX tokens and gain synthetic exposure to network infrastructure metrics. The protocol tokenizes infrastructure growth through edge tokens, creating a bridge between blockchain assets and real-world network infrastructure advancement.

## Features

- **STX Staking**: Stake STX tokens to participate in the protocol
- **Edge Token Generation**: Receive edge tokens at a 1:1 ratio upon staking
- **Synthetic Infrastructure Exposure**: Gain calculated exposure to three key metrics:
  - 5G Network Proliferation
  - Edge Computing Deployment
  - Distributed Compute Advancement
- **Cooldown Mechanism**: Secure unstaking process with 144-block (~24 hour) cooldown period
- **Dynamic Metrics**: Infrastructure metrics can be updated by the contract owner
- **Protocol Governance**: Owner-controlled protocol enable/disable functionality
- **Transparent Calculations**: All exposure calculations are performed on-chain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v3
- **Token Standard**: Fungible Token (SIP-010 compatible)
- **Minimum Stake**: 1,000 microSTX
- **Unstake Cooldown**: 144 blocks (approximately 24 hours)
- **Metric Precision**: Scaled by 1,000 for decimal precision
- **Initial Metric Values**: 1,000 (1.0x multiplier)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for mainnet interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd EdgeFlow
```

2. Navigate to the contract directory:
```bash
cd EdgeFlow_contract
```

3. Install dependencies (if applicable):
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Staking STX

Stake STX tokens to receive edge tokens and begin earning infrastructure exposure:

```clarity
;; Stake 1,000,000 microSTX (1 STX)
(contract-call? .EdgeFlow stake u1000000)
```

**Returns**: Amount of edge tokens minted (equal to staked amount)

### Updating Exposure

Calculate and update your current infrastructure exposure based on your stake:

```clarity
(contract-call? .EdgeFlow update-exposure)
```

**Returns**: Object containing:
- `exposure-5g`: 5G proliferation exposure value
- `exposure-edge`: Edge computing exposure value
- `exposure-compute`: Distributed compute exposure value

### Requesting Unstake

Initiate the unstaking process (begins cooldown period):

```clarity
(contract-call? .EdgeFlow request-unstake)
```

**Returns**: Block height when unstake was requested

### Completing Unstake

After the 144-block cooldown period, complete the unstake to receive your STX back:

```clarity
(contract-call? .EdgeFlow complete-unstake)
```

**Returns**: Amount of STX returned to user

### Querying Stake Information

View your current stake details:

```clarity
(contract-call? .EdgeFlow get-stake tx-sender)
```

**Returns**: Object containing:
- `amount`: Staked STX amount
- `edge-tokens`: Edge tokens received
- `staked-at`: Block height of stake
- `unstake-requested`: Optional block height of unstake request

### Checking Exposure Metrics

View your current infrastructure exposure:

```clarity
(contract-call? .EdgeFlow get-user-exposure tx-sender)
```

**Returns**: Object containing:
- `exposure-5g`: Current 5G exposure
- `exposure-edge`: Current edge computing exposure
- `exposure-compute`: Current distributed compute exposure
- `last-updated`: Block height of last update

### Calculating Potential Exposure

Preview exposure for a specific stake amount before staking:

```clarity
(contract-call? .EdgeFlow calculate-potential-exposure u1000000)
```

## Contract Functions Documentation

### Public Functions

#### `stake (amount uint)`
Stakes STX tokens and mints edge tokens.

- **Parameters**:
  - `amount`: Amount of microSTX to stake (minimum 1,000)
- **Returns**: `(response uint uint)` - Edge tokens minted
- **Errors**:
  - `err-invalid-amount (u103)`: Amount below minimum
  - `err-already-staked (u104)`: User already has active stake
  - `err-owner-only (u100)`: Protocol is disabled

#### `request-unstake ()`
Initiates unstaking cooldown period.

- **Returns**: `(response uint uint)` - Block height of request
- **Errors**:
  - `err-not-staked (u105)`: User has no active stake
  - `err-cooldown-active (u106)`: Unstake already requested
  - `err-owner-only (u100)`: Protocol is disabled

#### `complete-unstake ()`
Completes unstaking after cooldown period, returns STX and burns edge tokens.

- **Returns**: `(response uint uint)` - Amount of STX returned
- **Errors**:
  - `err-not-staked (u105)`: User has no active stake or unstake request
  - `err-cooldown-active (u106)`: Cooldown period not yet elapsed
  - `err-owner-only (u100)`: Protocol is disabled

#### `update-exposure ()`
Calculates and updates user's infrastructure exposure metrics.

- **Returns**: `(response {exposure-5g: uint, exposure-edge: uint, exposure-compute: uint} uint)`
- **Errors**:
  - `err-not-staked (u105)`: User has no active stake

#### `update-metrics (metric-5g uint) (metric-edge uint) (metric-compute uint)`
Updates infrastructure metrics (owner only).

- **Parameters**:
  - `metric-5g`: New 5G proliferation metric (scaled by 1000)
  - `metric-edge`: New edge computing metric (scaled by 1000)
  - `metric-compute`: New distributed compute metric (scaled by 1000)
- **Returns**: `(response bool uint)`
- **Errors**:
  - `err-owner-only (u100)`: Caller is not contract owner
  - `err-invalid-metric (u107)`: Metric value is zero

#### `set-protocol-enabled (enabled bool)`
Enables or disables the protocol (owner only).

- **Parameters**:
  - `enabled`: Boolean to enable/disable protocol
- **Returns**: `(response bool uint)`
- **Errors**:
  - `err-owner-only (u100)`: Caller is not contract owner

### Read-Only Functions

#### `get-stake (user principal)`
Retrieves stake information for a user.

- **Returns**: `(optional {amount: uint, edge-tokens: uint, staked-at: uint, unstake-requested: (optional uint)})`

#### `get-user-exposure (user principal)`
Retrieves exposure metrics for a user.

- **Returns**: `(optional {exposure-5g: uint, exposure-edge: uint, exposure-compute: uint, last-updated: uint})`

#### `get-total-staked ()`
Returns total STX staked in the protocol.

- **Returns**: `(response uint uint)`

#### `get-edge-token-supply ()`
Returns total edge token supply.

- **Returns**: `(response uint uint)`

#### `get-metrics ()`
Returns current infrastructure metrics.

- **Returns**: `(response {metric-5g: uint, metric-edge: uint, metric-compute: uint} uint)`

#### `get-edge-balance (user principal)`
Returns edge token balance for a user.

- **Returns**: `(response uint uint)`

#### `is-protocol-enabled ()`
Checks if protocol is currently enabled.

- **Returns**: `(response bool uint)`

#### `get-contract-owner ()`
Returns the contract owner principal.

- **Returns**: `(response principal uint)`

#### `calculate-potential-exposure (amount uint)`
Calculates potential exposure for a given stake amount.

- **Parameters**:
  - `amount`: Hypothetical stake amount in microSTX
- **Returns**: `(response {exposure-5g: uint, exposure-edge: uint, exposure-compute: uint} uint)`

## Deployment Guide

### Using Clarinet

1. **Configure deployment settings**:

Edit the appropriate configuration file in `EdgeFlow_contract/settings/`:
- `Devnet.toml` - Local development
- `Testnet.toml` - Stacks testnet
- `Mainnet.toml` - Stacks mainnet

2. **Deploy to Devnet** (local testing):
```bash
clarinet integrate
```

3. **Deploy to Testnet**:
```bash
clarinet deploy --testnet
```

4. **Deploy to Mainnet**:
```bash
clarinet deploy --mainnet
```

### Manual Deployment

1. Build the contract:
```bash
clarinet check
```

2. Use the Stacks CLI or Hiro Platform to deploy:
```bash
stacks deploy contracts/EdgeFlow.clar --network <mainnet|testnet>
```

### Post-Deployment

After deployment, the contract owner should:

1. Verify the contract is enabled:
```clarity
(contract-call? .EdgeFlow is-protocol-enabled)
```

2. Set initial infrastructure metrics if different from defaults:
```clarity
(contract-call? .EdgeFlow update-metrics u1000 u1000 u1000)
```

3. Test basic functionality with a small stake on testnet before mainnet deployment

## Security Notes

### Protocol Security

- **Owner Privileges**: The contract owner can update metrics and disable the protocol. Ensure owner keys are securely stored using hardware wallets or multi-sig solutions.
- **Cooldown Protection**: The 144-block unstaking cooldown prevents rapid stake/unstake attacks and provides protocol stability.
- **Minimum Stake**: The 1,000 microSTX minimum prevents dust attacks and spam transactions.
- **Single Stake Limitation**: Users can only have one active stake at a time, simplifying state management and reducing attack vectors.

### User Security

- **Unstaking Process**: Users must request unstaking and wait for the cooldown period. Plan accordingly if liquidity is needed.
- **Edge Tokens**: Edge tokens represent staked positions. Do not transfer edge tokens unless you understand the implications, as they are required for unstaking.
- **Exposure Calculation**: Exposure values are calculated based on metrics at update time. Call `update-exposure` regularly to reflect current metrics.
- **Protocol Status**: Always check `is-protocol-enabled` before attempting transactions. A disabled protocol will reject stake/unstake operations.

### Smart Contract Audit

- This contract has not undergone a formal security audit
- Use at your own risk
- Consider starting with small amounts on testnet
- Review all code before deploying to mainnet
- Community code reviews are welcome

### Best Practices

1. **Regular Exposure Updates**: Call `update-exposure` periodically to keep your metrics current
2. **Monitor Metrics**: Track infrastructure metric changes to understand your exposure
3. **Secure Private Keys**: Never share your private keys or seed phrases
4. **Verify Transactions**: Always verify transaction details before signing
5. **Test First**: Use testnet for testing before mainnet deployment
6. **Track Cooldowns**: Note the block height when requesting unstake to calculate completion time

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Function restricted to contract owner or protocol disabled |
| u101 | err-not-found | Requested resource not found |
| u102 | err-insufficient-balance | Insufficient token balance |
| u103 | err-invalid-amount | Invalid amount (below minimum or zero) |
| u104 | err-already-staked | User already has an active stake |
| u105 | err-not-staked | User has no active stake |
| u106 | err-cooldown-active | Cooldown period still active |
| u107 | err-invalid-metric | Invalid metric value (zero or negative) |

## Contributing

Contributions are welcome. Please:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is provided as-is for educational and research purposes. Review the license file for full terms.

## Contact

For questions, issues, or contributions, please open an issue on the repository.

## Disclaimer

This smart contract is provided "as is" without warranty of any kind. Users interact with this contract at their own risk. The infrastructure metrics are managed by the contract owner and may not reflect actual real-world infrastructure deployment. This is not financial advice. Always do your own research before interacting with smart contracts.
