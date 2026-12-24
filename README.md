<div align="center">

# MATLAB Blackjack

**A single-deck desktop Blackjack game written in MATLAB (`matlab.apps.AppBase`) with chip wagering, double down, split hands, soft-17 dealer logic, and three switchable casino themes.**

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=isaiascampiz/matlab-blackjack&file=playBlackjack.m)
[![Browser Preview](https://img.shields.io/badge/Browser_Preview-Play_Demo-1b7315?style=flat&logo=googlechrome&logoColor=white)](https://isaiascampiz.github.io/matlab-blackjack/demo/)
[![MATLAB](https://img.shields.io/badge/MATLAB-R2025b-0076A8?style=flat)](src/BlackjackApp.m)
[![MATLAB Tests](https://github.com/isaiascampiz/matlab-blackjack/actions/workflows/matlab-tests.yml/badge.svg)](https://github.com/isaiascampiz/matlab-blackjack/actions/workflows/matlab-tests.yml)

<br />

<img src="docs/screenshots/thunder-valley.png" alt="MATLAB Blackjack active hand preview" width="840" />

<sub>Active gameplay preview captured from <code>demo/index.html</code> mirroring the MATLAB table layout.</sub>

</div>

---

## Try It / Run Locally

- **Browser Preview (No MATLAB Required):** Play directly at [**isaiascampiz.github.io/matlab-blackjack/demo/**](https://isaiascampiz.github.io/matlab-blackjack/demo/) or open [`demo/index.html`](demo/index.html) locally from a full clone.
- **MATLAB Online:** Click **Open in MATLAB Online** above, then run `playBlackjack`.
- **MATLAB Desktop (R2025b):**
  ```bash
  git clone https://github.com/isaiascampiz/matlab-blackjack.git
  ```
  Set MATLAB's Current Folder to `matlab-blackjack` and run:
  ```matlab
  playBlackjack
  ```
  Run the automated UI tests from the repository root with:
  ```matlab
  runtests('tests/tBlackjackApp.m')
  ```

## Three Table Themes

Switch between **Thunder Valley**, **Red Hawk**, and **Sky River** between rounds—updating the table felt, card backs, chip artwork, and HUD palette together.

| Thunder Valley — Natural Blackjack | Red Hawk — Double Down & Dealer Bust | Sky River — Split Hands |
| :---: | :---: | :---: |
| ![Thunder Valley Natural Blackjack](docs/screenshots/thunder-valley-blackjack.png) | ![Red Hawk Double Down](docs/screenshots/red-hawk.png) | ![Sky River Split Hands](docs/screenshots/sky-river.png) |

## House Rules

- **Single 52-card deck**, reshuffled between rounds whenever fewer than 22 cards remain so no round ever spans two shuffles.
- **Soft/hard Aces (`11 → 1`)** for both hands, natural Blackjack check on the deal (3:2 player payout; push on dual Blackjack), and dealer hits on soft 17 or below.
- **Split & Double Down:** Splits equal-value pairs into two hands (max two hands per round), deals a second card to each split hand automatically, permits hitting split Aces, pays post-split 21 at 1:1, and allows doubling down on eligible two-card hands (card rotated 90°).
- **Wagering HUD:** `$5`, `$10`, `$25`, and `$100` chips, live Bankroll/Bet totals, **Clear Bet**, and **Reload $100** when bankroll drops below `$5`.

## Authors

Built as a collaborative **Engineering Problem Solving** final project by **Isaias Campiz (IC)**, **CL**, and **EH**.

- **My Contribution (IC):** Implemented the automated dealer turn logic (`playDealer`, annotated `(IC)` in the source), handling hole-card reveal, soft-17 draw rules, Ace adjustment, and single/split-hand wager settlement alongside the team's table UI and split workflow.

## Project Structure

```text
matlab-blackjack/
├── playBlackjack.m                 # Function launcher (supports optional fixed test deck)
├── src/
│   └── BlackjackApp.m              # Main runnable MATLAB AppBase application
├── tests/
│   └── tBlackjackApp.m             # matlab.uitest.TestCase automated UI test suite
├── assets/
│   ├── cards/                      # 52 playing card PNGs (C2.png .. SA.png)
│   ├── card-backs/                 # Theme card backs
│   ├── chips/                      # Theme-specific $5, $10, $25, $100 chips
│   └── felts/                      # Green, red, and baby-blue table felts
├── demo/
│   └── index.html                  # Zero-dependency browser preview mirroring the MATLAB app
├── docs/
│   └── screenshots/                # Gameplay and theme screenshots
├── archive/
│   └── OneHandSplit.mlapp          # Original App Designer project file
└── .github/
    └── workflows/matlab-tests.yml  # GitHub Actions MATLAB R2025b UI test workflow
```

---

<p align="center">
  <sub>Card, chip, and casino theme graphics are retained from the original academic submission; third-party artwork provenance and permissions have not been documented, and no open-source license is granted by this repository.</sub>
</p>
