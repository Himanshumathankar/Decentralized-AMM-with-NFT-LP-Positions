# Decentralized AMM with NFT LP Positions

## Project Overview
This project implements a Decentralized Automated Market Maker (AMM) on the Sui blockchain. It features a unique NFT-based Liquidity Provider (LP) position system, allowing for transparent ownership, transferability, and explicit fee claiming. The AMM supports both standard constant product pools and optimized stable swap pools.

## Features
- **Constant Product AMM**: Implements the standard $x \cdot y = k$ invariant for volatile token pairs.
- **StableSwap AMM**: Optimized invariant for stable asset pairs (e.g., USDC/USDT) with lower slippage.
- **NFT-Based LP Positions**: Liquidity positions are represented as NFTs (`LPPosition`), enabling:
    - Transfer of liquidity ownership without withdrawing.
    - Tracking of individual fee accumulation.
    - Metadata display for position value.
- **Explicit Fee Claiming**: LPs can claim accumulated fees separately from their principal liquidity.
- **Slippage Protection**: Built-in mechanisms to enforce minimum output amounts on swaps.
- **Fee Distribution**: Configurable fee tiers (default 0.3% for standard, 0.05% for stable).

## Architecture
The project is structured into the following Move modules:

- **`pool`**: Core logic for the Constant Product AMM. Handles swapping, liquidity management, and fee accumulation.
- **`stable_pool`**: Logic for the StableSwap AMM.
- **`lp_position`**: Manages the NFT representation of liquidity positions.
- **`factory`**: Registry and factory for creating new liquidity pools.
- **`fees`**: Helper module for fee calculations.
- **`slippage`**: Helper module for slippage protection checks.

## Getting Started

### Prerequisites
- [Sui CLI](https://docs.sui.io/guides/developer/getting-started/sui-install)

### Build
To build the smart contracts:
```bash
sui move build
```

### Test
To run the comprehensive test suite (Unit & Integration):
```bash
sui move test
```

## Deployment
For detailed deployment instructions, please refer to [deployment.md](deployment.md).

## License
MIT
