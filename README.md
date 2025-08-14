# LeverageHub - Smart Collateral Lending Protocol

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Clarity Version](https://img.shields.io/badge/Clarity-3.0-blue.svg)](https://docs.stacks.co/docs/clarity)
[![Stacks Blockchain](https://img.shields.io/badge/Blockchain-Stacks-purple.svg)](https://stacks.org)

## Overview

LeverageHub is an innovative decentralized lending platform built on the Stacks blockchain that transforms digital asset liquidity through intelligent collateralization. The protocol offers users unprecedented access to capital while maintaining full asset custody and control through a trustless lending ecosystem.

## 🚀 Key Features

### Smart Risk Engine

- AI-powered collateral monitoring with proactive position management
- Early warning systems for collateral health
- Automated liquidation protection mechanisms

### Dynamic Interest Optimization

- Market-responsive rates that adapt to supply and demand
- Real-time volatility adjustment algorithms
- Competitive 5% annual base interest rate

### Multi-Layer Security Framework

- Battle-tested smart contracts with comprehensive error handling
- Formal verification patterns and emergency pause mechanisms
- Owner-controlled administrative functions with proper access controls

### Instant Liquidity Access

- Zero-delay loan origination with minimal friction
- Flexible repayment schedules tailored to user preferences
- Automated collateral release upon full repayment

### Yield Maximization Tools

- Optimized returns on both collateral and borrowed capital
- Transparent fee structure (1% platform fee)
- Real-time portfolio tracking and analytics

## 📋 Protocol Specifications

### Supported Assets

- **BTC** (Bitcoin) - Primary collateral asset
- **STX** (Stacks) - Native blockchain token

### Risk Parameters

- **Minimum Collateral Ratio**: 150% (configurable)
- **Liquidation Threshold**: 120% (configurable)
- **Platform Fee**: 1%
- **Base Interest Rate**: 5% annually

### Technical Architecture

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity 3.0
- **Price Oracle**: Integrated price feed system
- **Block-based Interest**: ~10 minutes per block calculation

## 🏗️ Smart Contract Architecture

### Core Data Structures

#### Loan Registry

```clarity
(define-map loans
  { loan-id: uint }
  {
    borrower: principal,
    collateral-amount: uint,
    loan-amount: uint,
    interest-rate: uint,
    start-height: uint,
    last-interest-calc: uint,
    status: (string-ascii 20),
  }
)
```

#### User Portfolio Tracking

```clarity
(define-map user-loans
  { user: principal }
  { active-loans: (list 10 uint) }
)
```

#### Price Feed Registry

```clarity
(define-map collateral-prices
  { asset: (string-ascii 3) }
  { price: uint }
)
```

### Core Functions

#### Administrative Functions

- `initialize-platform()` - One-time protocol bootstrap
- `update-collateral-ratio(new-ratio)` - Dynamic risk management
- `update-liquidation-threshold(new-threshold)` - Liquidation calibration
- `update-price-feed(asset, new-price)` - Oracle price updates

#### User Operations

- `deposit-collateral(amount)` - Secure asset vault operations
- `request-loan(collateral, loan-amount)` - Advanced loan origination
- `repay-loan(loan-id, amount)` - Comprehensive repayment processing

#### Read-Only Functions

- `get-loan-details(loan-id)` - Complete loan information retrieval
- `get-user-loans(user)` - Portfolio overview
- `get-platform-stats()` - Real-time protocol metrics
- `get-valid-assets()` - Supported asset registry

## 🛠️ Development Setup

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development toolkit
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Git](https://git-scm.com/)

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/otobong-idim/leverage-hub.git
   cd leverage-hub
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Initialize Clarinet project**

   ```bash
   clarinet check
   ```

### Project Structure

```
leverage-hub/
├── contracts/
│   └── leverage-hub.clar          # Main smart contract
├── tests/
│   └── leverage-hub.test.ts       # Test suite
├── settings/
│   ├── Devnet.toml               # Development network config
│   ├── Testnet.toml              # Testnet configuration
│   └── Mainnet.toml              # Mainnet configuration
├── Clarinet.toml                 # Project configuration
├── package.json                  # Node.js dependencies
├── tsconfig.json                 # TypeScript configuration
└── vitest.config.js              # Test configuration
```

## 🧪 Testing

### Run Test Suite

```bash
npm test
```

### Run Tests with Coverage

```bash
npm run test:report
```

### Watch Mode for Development

```bash
npm run test:watch
```

### Contract Validation

```bash
clarinet check
```

### Format Code

```bash
clarinet fmt --in-place
```

## 📊 Usage Examples

### 1. Initialize Platform (Owner Only)

```clarity
(contract-call? .leverage-hub initialize-platform)
```

### 2. Update Asset Price (Oracle Function)

```clarity
(contract-call? .leverage-hub update-price-feed "BTC" u6500000) ;; $65,000
```

### 3. Deposit Collateral

```clarity
(contract-call? .leverage-hub deposit-collateral u100000000) ;; 1 BTC
```

### 4. Request Loan

```clarity
(contract-call? .leverage-hub request-loan u100000000 u4000000) ;; 1 BTC collateral, $40k loan
```

### 5. Repay Loan

```clarity
(contract-call? .leverage-hub repay-loan u1 u4050000) ;; Loan ID 1, $40.5k repayment
```

### 6. Check Loan Details

```clarity
(contract-call? .leverage-hub get-loan-details u1)
```

## 🔐 Security Considerations

### Access Control

- Contract owner has administrative privileges
- Users can only manage their own loans
- Price feeds are owner-controlled to prevent manipulation

### Risk Management

- Minimum 150% collateralization ratio
- Automatic liquidation at 120% threshold
- Comprehensive input validation and error handling

### Error Codes

```clarity
ERR-NOT-AUTHORIZED (100)           # Unauthorized access attempt
ERR-INSUFFICIENT-COLLATERAL (101)  # Below minimum collateral ratio
ERR-BELOW-MINIMUM (102)           # Amount below required minimum
ERR-INVALID-AMOUNT (103)          # Invalid input amount
ERR-ALREADY-INITIALIZED (104)     # Platform already initialized
ERR-NOT-INITIALIZED (105)         # Platform not yet initialized
ERR-INVALID-LIQUIDATION (106)     # Invalid liquidation attempt
ERR-LOAN-NOT-FOUND (107)          # Loan ID not found
ERR-LOAN-NOT-ACTIVE (108)         # Loan is not in active state
ERR-INVALID-LOAN-ID (109)         # Invalid loan identifier
ERR-INVALID-PRICE (110)           # Invalid price feed data
ERR-INVALID-ASSET (111)           # Unsupported asset type
```

## 🔄 Deployment

### Testnet Deployment

```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## 📈 Protocol Metrics

### Key Performance Indicators

- Total BTC Locked
- Total Loans Issued
- Average Collateralization Ratio
- Liquidation Events
- Protocol Revenue

### Monitoring Tools

- Real-time dashboard integration
- On-chain analytics support
- Third-party data provider compatibility

## 🤝 Contributing

We welcome contributions to LeverageHub! Please follow these guidelines:

1. **Fork the repository**
2. **Create a feature branch**

   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Write comprehensive tests**
4. **Follow Clarity best practices**
5. **Submit a pull request**

### Development Standards

- Comprehensive test coverage (>90%)
- Clear documentation and comments
- Consistent code formatting (use `clarinet fmt`)
- Security-first approach

## 📚 Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/docs/clarity)
- [Clarinet Documentation](https://docs.hiro.so/clarinet)
- [Stacks Blockchain Explorer](https://explorer.stacks.co/)
