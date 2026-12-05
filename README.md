# QMS-Vault
Decentralized, non-custodial token and liquidity locking protocol (Token &amp; LP Locker) built for the QMS Network ecosystem.
# QMS Vault — Quantum-Safe Token & Liquidity Locker

**QMS Vault** is a decentralized, non-custodial token and liquidity locking protocol built for the **QMS Network** ecosystem.

## Overview
New DeFi projects launching on QMS and QWAP require a transparent, trustless mechanism to lock liquidity pool (LP) tokens and manage team token vesting. QMS Vault provides lightweight, gas-optimized smart contracts built with OpenZeppelin standards to prevent rug pulls and strengthen ecosystem trust.

## Key Features
- **Native QMS & ERC-20 Support:** Lock both native QMS coins and any standard ERC-20 or QWAP LP tokens.
- **Time-Locked Security:** Assets are strictly locked on-chain until the exact `unlockTime` timestamp expires, protected against reentrancy attacks.
- **On-Chain Verifiability:** Public `getUserLocks` view functions allow users and investors to verify active locks directly on-chain.
- **Interactive Frontend:** Lightweight, mobile-first web interface with an interactive demo mode.

## Repository Structure
- `QMSVault.sol` — Core Solidity (`^0.8.20`) smart contract handling native and ERC-20 time-locks.
- `index.html` — Single-page frontend prototype designed for QMS Testnet (Chain ID: `19480`).

## 90-Day Roadmap
- **Days 1–30:** Full deployment on QMS Testnet (`Chain ID: 19480`), MetaMask & Rabby wallet integration, and automatic QWAP LP-token detection.
- **Days 31–60:** Linear vesting schedules, multi-recipient batch locks, and shareable on-chain lock certificates.
- **Days 61–90:** Comprehensive security audit, ERC-4337 post-quantum smart account compatibility, and QMS Mainnet launch.

## License
MIT
