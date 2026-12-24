<div align="center">

# MATLAB Blackjack

**A single-deck desktop Blackjack game written in MATLAB (`matlab.apps.AppBase`) with chip wagering, double down, split hands, soft-17 dealer logic, and three switchable casino themes.**

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=isaiascampiz/matlab-blackjack&file=playBlackjack.m)
[![Browser Preview](https://img.shields.io/badge/Browser_Preview-Play_Demo-1b7315?style=flat&logo=googlechrome&logoColor=white)](https://isaiascampiz.github.io/matlab-blackjack/demo/)
[![MATLAB](https://img.shields.io/badge/MATLAB-R2025b-0076A8?style=flat)](src/BlackjackApp.m)
[![MATLAB Tests](https://github.com/isaiascampiz/matlab-blackjack/actions/workflows/matlab-tests.yml/badge.svg)](https://github.com/isaiascampiz/matlab-blackjack/actions/workflows/matlab-tests.yml)

<br />

<img src="docs/screenshots/thunder-valley.png" alt="Thunder Valley Blackjack table captured from the interactive browser preview" width="840" />

<sub>Captured from the interactive browser preview (<code>demo/index.html</code>) mirroring the MATLAB layout.</sub>

</div>

---

## Try It / Run Locally

- **Browser Preview (No MATLAB Required):** Play at [**isaiascampiz.github.io/matlab-blackjack/demo/**](https://isaiascampiz.github.io/matlab-blackjack/demo/) or open [`demo/index.html`](demo/index.html) locally from a full clone.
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

## Themes & Gameplay

Switch between **Thunder Valley**, **Red Hawk**, and **Sky River** between rounds—updating the table felt, card backs, chips, and HUD palette together.

| Red Hawk — Double Down & Dealer Bust | Sky River — Split Hands |
| :---: | :---: |
| ![Red Hawk double down and dealer bust](docs/screenshots/red-hawk.png) | ![Sky River split hands](docs/screenshots/sky-river.png) |

## House Rules

- **Single 52-card deck**, reshuffled between rounds whenever fewer than 22 cards remain so no round ever spans two shuffles.
- **Soft/hard Aces (`11 → 1`)** for both hands, natural Blackjack check on the deal (3:2 player payout; push on dual Blackjack), and dealer hits on soft 17 or below.
- **Split & Double Down:** Splits equal-value pairs into two hands (max two hands per round), deals a second card to each split hand automatically, permits hitting split Aces, pays post-split 21 at 1:1, and allows doubling down on eligible two-card hands (card rotated 90°).
- **Wagering HUD:** `$5`, `$10`, `$25`, and `$100` chips, live Bankroll/Bet totals, **Clear Bet**, and **Reload $100** when bankroll drops below `$5`.

## Authors & What Changed

Built as a collaborative **Engineering Problem Solving** final project by **Isaias Campiz (IC)**, **CL**, and **EH**.

- **My Contribution (IC):** Wrote the original dealer turn logic (`playDealer`, annotated `(IC)` in the submitted source), handling hole-card reveal, soft-17 draws, Ace adjustment, and single/split-hand settlement alongside the team's table UI and split workflow.
- **Post-Course Refactor:** The original submission is preserved untouched in [`archive/OneHandSplit.mlapp`](archive/OneHandSplit.mlapp) and commit [`ed3faad`](https://github.com/isaiascampiz/matlab-blackjack/commit/ed3faad) (which retains its original root-level asset layout). The version in [`src/BlackjackApp.m`](src/BlackjackApp.m) was substantially refactored afterward with AI assistance: it converts the app to plain-text `matlab.apps.AppBase`, fixes gameplay and state bugs (such as starting dealer `A + A`), removes fixed card-slot limits, adds dealer blackjack checks and automatic second cards on splits, and adds the browser preview ([`demo/index.html`](demo/index.html)) and automated MATLAB UI tests ([`tests/tBlackjackApp.m`](tests/tBlackjackApp.m)).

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
│   └── screenshots/                # Browser preview captures & original submission screenshot
├── archive/
│   └── OneHandSplit.mlapp          # Preserved original App Designer course submission
└── .github/
    └── workflows/matlab-tests.yml  # GitHub Actions MATLAB UI test workflow
```

---

<p align="center">
  <sub>Card, chip, and casino theme graphics are retained from the original academic submission; third-party artwork provenance and permissions have not been documented, and no open-source license is granted by this repository.</sub>
</p>
