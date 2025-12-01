# Project Submission Details

**Project Title**: Makarov
**Team ID**: [INSERT_TEAM_ID_HERE]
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

## Links & Uploads

**Video Link**: [UPLOAD_VIDEO_AND_PASTE_LINK_HERE]
*(Note: Use the video file generated in the artifacts folder: `amm_walkthrough_retry_....webp`)*

**Demo Link**: [PASTE_DEMO_LINK_IF_DEPLOYED]
*(Note: Since testnet deployment was not possible due to environment limitations, please refer to the video walkthrough and test results.)*

**Repository Link**: [PASTE_YOUR_GITHUB_REPO_LINK_HERE]

## Instructions for Judges

1.  **Prerequisites**: Ensure `sui` CLI is installed.
2.  **Build**: Run `sui move build` in the `sui_amm` directory.
3.  **Test**: Run `sui move test` to verify all functionalities.
4.  **Deployment**: Refer to `deployment.md` for steps to deploy to a live network if you have a funded wallet.

## Submission Checklist
- [ ] Fill in **Team ID**.
- [ ] Upload **Snapshots** (You can take screenshots from the video).
- [ ] Upload **Video** to YouTube/Vimeo and paste the link.
- [ ] Upload **Presentation** (Export `presentation.md` to PDF).
- [ ] Upload **Source Code** (Zip file provided).
- [ ] Paste **Repository Link**.
