# MATLAB Blackjack

An interactive blackjack game built with MATLAB App Designer as a collaborative course final project. The app combines a graphical card table with shuffled dealing, automated dealer play, simulated betting, and split-hand gameplay.

![MATLAB Blackjack interface](docs/app-preview.png)

## Features

- A shuffled 52-card deck with card images and ace-value adjustment.
- Hit, stand, double down, and split-hand controls.
- Automated dealer play, including hitting on soft 17.
- Simulated bankroll, chip-based bets, and win/loss/push settlement.
- Selectable table themes, card backs, and chip graphics.

## Run the app

Requires MATLAB with App Designer. The uploaded app was saved with MATLAB R2025b; other releases have not been verified.

1. Download or clone this repository.
2. In MATLAB, set the Current Folder to the repository root so the app can locate its image assets.
3. Open `OneHandSplit.mlapp` in App Designer and click **Run**.

Select chips to place a simulated bet, then click **Deal** and use the available gameplay controls.

## Files

- `OneHandSplit.mlapp`: original editable App Designer application.
- `source/OneHandSplit.m`: readable source extracted from the app for code review. Edit the `.mlapp` as the canonical application; the extracted listing is a snapshot.
- Root-level PNG/JPG files: original card, chip, and table assets, retained in their expected locations.
- `docs/app-preview.png`: interface preview embedded in the original app file.

## Project status

This repository preserves the original course submission. Gameplay refactoring, edge-case fixes, asset attribution review, and automated tests are planned for a later update. The app has not been executed or runtime-tested as part of this initial upload.

## Credits

Collaborative final project by contributors identified in the submitted archive as **CL, IC, and EH**, including **Isaias Campiz (IC)**. Original contributor annotations remain in the source. Artwork and brand marks are retained from the submitted project; their provenance and permissions have not yet been documented. No open-source license is granted by this upload.
