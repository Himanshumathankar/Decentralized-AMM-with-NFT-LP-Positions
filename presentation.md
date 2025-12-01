# Makarov: Decentralized AMM with NFT LP Positions

---

## Problem Statement

- **Lack of Transparency**: Traditional LP tokens are fungible and don't carry specific position data.
- **Inefficient Management**: Tracking fees and impermanent loss is difficult for users.
- **Rigid Ownership**: Transferring liquidity positions often requires unwinding them first.

---

## Our Solution: Makarov

**Makarov** is a Sui-based AMM that tokenizes Liquidity Provider positions as **NFTs**.

- **NFT-Based Positions**: Each LP position is a unique NFT containing metadata about share and fees.
- **Dual AMM Types**: Supports both Standard (Constant Product) and StableSwap pools.
- **Explicit Fee Claiming**: Fees accumulate separately and can be claimed without removing liquidity.

---

## Technical Architecture

### Core Modules
1.  **`pool.move`**: Implements $x \cdot y = k$ invariant.
2.  **`stable_pool.move`**: Optimized for stablecoins.
3.  **`lp_position.move`**: Manages NFT minting, burning, and metadata.

### Key Features
- **Slippage Protection**: Enforced minimum output on all swaps.
- **Factory Pattern**: `PoolFactory` for permissionless pool creation.
- **Sui Object Model**: Leverages Sui's object-centric model for efficient state management.

---

## Verification & Testing

We have achieved **100% Pass Rate** on all test suites:

- **Unit Tests**: Verified mathematical correctness of swap and liquidity logic.
- **Integration Tests**: Validated full user journeys (Create Pool -> Add Liquidity -> Swap -> Claim Fees -> Remove Liquidity).

---

## Future Roadmap

1.  **Mainnet Launch**: Deploy contracts to Sui Mainnet.
2.  **Frontend Interface**: Build a user-friendly web app.
3.  **Advanced Analytics**: Dashboard for tracking LP performance and APY.
4.  **Governance**: Introduce a DAO for protocol parameter management.

---

## Thank You!

**Team Makarov**
