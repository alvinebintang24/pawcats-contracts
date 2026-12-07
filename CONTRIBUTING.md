# Contributing to PawCats

Thanks for your interest in PawCats (Pixel Cats) — an open-source, two-phase
pixel-cat NFT ecosystem on BNB Chain (MIT licensed).

## Getting started

1. Clone the repo and open the `contracts/` folder — all five production
   contracts live there as single-file Solidity sources.
2. Every contract in this repo is deployed on BNB Chain mainnet (chainId 56)
   and verified on Sourcify with `exact_match`, so the source you read here is
   byte-for-byte the code running on-chain. Addresses are in the README.

## How to contribute

- **Bug reports:** open a GitHub issue with the contract name, the function
  involved, and a minimal reproduction (testnet tx or a Hardhat/Foundry test).
- **Pull requests:** keep changes focused, explain the motivation, and note
  any gas or storage-layout impact. Changes to deployed contracts cannot be
  deployed in place (they are immutable), so contract PRs should target new
  versions or companion tooling.
- **Documentation:** fixes and clarifications are always welcome — see
  `docs/ARCHITECTURE.md` for the system overview.

## Security

If you find a vulnerability in a live contract, please do not open a public
issue first. Reach out to the maintainer via the contact in the GitHub
profile so it can be assessed responsibly.

## Code of conduct

Be kind, be specific, and assume good faith.
