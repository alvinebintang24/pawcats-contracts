# PawCats — Architecture

PawCats is a two-phase NFT ecosystem on BNB Chain. Five immutable Solidity
contracts, all deployed on mainnet and Sourcify-verified (`exact_match`).

## Components

| Piece | Contract | Role |
| --- | --- | --- |
| Phase 1 collection | `PixelCats.sol` | 500-piece collection, sold out 2026-10-31 |
| Phase 2 collection | `PixelCatsPhase2Final.sol` | 5,000-piece collection, random-draw minting (first 2 free per wallet, then 0.00028 BNB, max 10/wallet) |
| Marketplace | `PixelCatsMarket.sol` | Non-custodial listings and sales for Phase 2 cats |
| Job board | `PixelCatsJobs.sol` | Cat-hire job board with BNB escrow between owner and worker |
| Token | `PawCatsToken.sol` | PAW — ERC-20, fixed supply of 1,000,000,000, no mint function |

## Design notes

- **Immutability:** none of the contracts are upgradeable proxies; what is
  verified on Sourcify is exactly what runs on-chain.
- **Escrow:** the Jobs board holds the employer's BNB in-contract and
  releases it on completion, so neither side has to trust the other.
- **Fixed supply:** PAW's total supply was minted once at deployment to the
  deployer wallet; there is no admin mint path.

## Links

- Website: https://pawcats.pages.dev
- Demo video: https://youtu.be/lLWVnGiuVik
- Contract addresses and Sourcify match IDs: see the README.
