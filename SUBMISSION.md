# Project Submission Details

**Project Title**: Makarov: Decentralized AMM with NFT LP Positions
**Team ID**:  Makarov
**Theme**: Decentralized AMM with NFT LP Positions

## Project Description

**Problem Statement**:
Current Automated Market Makers (AMMs) on Sui often lack sophisticated liquidity position management, transparent LP rewards tracking, and comprehensive slippage protection. Users struggle with capital inefficiency and opaque fee distribution mechanisms.

**Objective**:
The objective of **Makarov** is to build a next-generation Decentralized AMM on Sui that introduces NFT-based Liquidity Provider (LP) positions. This allows for clear ownership representation, transferability of positions without withdrawing liquidity, and an automated, transparent fee distribution system.

**Methodology**:
We implemented a modular smart contract architecture using **Sui Move**:
1.  **Core AMM Logic**: Implemented the Constant Product Formula ($x \cdot y = k$) for standard volatile pairs and an optimized invariant for stable asset pairs.
2.  **NFT Integration**: Created a dedicated `LPPosition` module that mints an NFT for every liquidity provision. This NFT stores metadata about the position's liquidity share and accumulated fees.
3.  **Fee System**: Developed a robust fee collection mechanism where fees are tracked per position and can be claimed explicitly by the NFT holder, separate from the principal liquidity.
4.  **Verification**: The system was rigorously verified using the Sui Move testing framework, covering unit tests for math and logic, and integration tests for end-to-end user flows.

**Scope**:
The current submission includes the complete suite of smart contracts:
- `PoolFactory`: For creating new pools.
- `LiquidityPool`: Standard AMM logic.
- `StableSwapPool`: Stable pair AMM logic.
- `LPPositionNFT`: NFT logic for positions.
- `FeeDistributor` & `SlippageProtection`: Helper modules.

**Built With**:
- Sui Move
- Sui CLI

## Deployment Details (Testnet)

- **Network**: Sui Testnet
- **Transaction Digest**: `3yfssdySDzZbmcHHF6yCNPdSaedJLYw6DwM3NdfRKrYQ`
- **Sender Address**: `0xa886a0222ca14a4f11cdb6e77ac11216a07f436958d887e15347d5a9888ae8e7`
- **Package ID**: `0xb4da52d2b846ad03602d773fa85acf9a018ca5cd0eef3da1b16f9a0475b73e3d`
- **PoolFactory Object ID**: `0x2b4cab0f04d100fb41a70059849ee62cd8333e8d0e7a4e2eea965474123807aa`
- **UpgradeCap ID**: `0x357f761305b0b19fbf6956b067922d65315242d948910402bce8fe18c92054f4`


## Instructions for Judges

1.  **Prerequisites**: Ensure `sui` CLI is installed.
2.  **Build**: Run `sui move build` in the `sui_amm` directory.
3.  **Test**: Run `sui move test` to verify all functionalities.
4.  **Verify on Explorer**: Check the Package ID on [SuiScan (Testnet)](https://suiscan.xyz/testnet/object/0xb4da52d2b846ad03602d773fa85acf9a018ca5cd0eef3da1b16f9a0475b73e3d).
