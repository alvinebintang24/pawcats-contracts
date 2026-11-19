# PawCats (Pixel Cats)

A two-phase pixel-cat NFT ecosystem on BNB Chain: a sold-out 500-piece Fase 1 collection and a live 5,000-piece Fase 2 collection with random-draw minting, an on-chain marketplace, a cat-hire job board with BNB escrow, and the fixed-supply PAW token.

Demo video: https://youtu.be/lLWVnGiuVik

**Website:** https://pawcats.pages.dev

## Contracts (BNB Chain / BSC, chainId 56)

| Contract | Source | Address |
| --- | --- | --- |
| Fase 2 — PixelCatsPhase2Final (live, 5,000 supply) | `contracts/PixelCatsPhase2Final.sol` | [0x3f9FE202eDbf7d7274B8979e5827e2cC898290dA](https://bscscan.com/address/0x3f9FE202eDbf7d7274B8979e5827e2cC898290dA) |
| Fase 1 — PixelCats (sold out, 500 supply) | `contracts/PixelCats.sol` | [0x00ecF6aB22b38EE98b0E52F38E7A973a2E03D640](https://bscscan.com/address/0x00ecF6aB22b38EE98b0E52F38E7A973a2E03D640) |
| Fase 2 Marketplace — PixelCatsMarket | `contracts/PixelCatsMarket.sol` | [0x3700Ec6aB70c193695a46814f3C3AE3AfCd9Ed06](https://bscscan.com/address/0x3700Ec6aB70c193695a46814f3C3AE3AfCd9Ed06) |
| Jobs Board — PixelCatsJobs | `contracts/PixelCatsJobs.sol` | [0x7f7A664fA5924932537C35118C4Ee63e11a3F0E9](https://bscscan.com/address/0x7f7A664fA5924932537C35118C4Ee63e11a3F0E9) |
| PAW Token — PawCatsToken (ERC-20, fixed supply 1,000,000,000) | `contracts/PawCatsToken.sol` | [0x4598fCDA85Ecbd9f61dDe4d4Bf4B64b7fE77b55A](https://bscscan.com/address/0x4598fCDA85Ecbd9f61dDe4d4Bf4B64b7fE77b55A) |

## Verification

All contract sources are verified on Sourcify with **exact_match**:

- Fase 2 — matchId 59510297
- Fase 1 — matchId 59510302
- Jobs Board — matchId 59511309
- Fase 2 Marketplace — matchId 59511310
- PAW Token — verified 2026-11-08

## License

MIT — see [LICENSE](LICENSE).
