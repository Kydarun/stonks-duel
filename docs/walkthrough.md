# Stonks Duel - Pixel-Perfect UI Prototype Implementation

## 1. Overview & Scope
This document details the rebuilt Godot 4 client UI, designed from the ground up to achieve 100% visual parity with the approved wireframe prototypes across all five primary screens:
1. [MainLobby.tscn](file:///Users/ken/Documents/Freelance/stonks-duel/client/scenes/views/MainLobby.tscn) (Reference: `assets/wireframe_main_lobby.jpg`)
2. [MatchmakingVS.tscn](file:///Users/ken/Documents/Freelance/stonks-duel/client/scenes/views/MatchmakingVS.tscn) (Reference: `assets/wireframe_matchmaking_vs.jpg`)
3. [DuelPrep.tscn](file:///Users/ken/Documents/Freelance/stonks-duel/client/scenes/views/DuelPrep.tscn) (Reference: `assets/wireframe_prep_phase.jpg`)
4. [DuelBoard.tscn](file:///Users/ken/Documents/Freelance/stonks-duel/client/scenes/views/DuelBoard.tscn) (Reference: `assets/wireframe_duel_board.jpg`)
5. [DuelResult.tscn](file:///Users/ken/Documents/Freelance/stonks-duel/client/scenes/views/DuelResult.tscn) (Reference: `assets/wireframe_duel_result.jpg`)

---

## 2. Project Configuration & Display Settings
- **Viewport Resolution**: 768 × 1376 (9:16 mobile portrait aspect ratio).
- **Stretch Mode**: `canvas_items` with `keep_width` aspect preservation.
- **Orientation**: Portrait (`window/handheld/orientation=1`).
- **Rendering Method**: Mobile Forward Plus.

---

## 3. Screen Structure & Interactive Hotspots

### Screen 1: Main Lobby (`MainLobby.tscn`)
- **Visual Presentation**:
  - Top header dock with `BULL_RUNNER LVL 4`, gold coins (`2,450`), gems (`120`), and settings gear.
  - Inverted gold trophy pill (`🏆 1,250`), `SEASON 1: 14D LEFT`, `GOLD EXCHANGE` label, and cyan-to-gold progress bar.
  - Center 16-bit basement garage trading desk with green CRT monitors.
  - Mode buttons deck: `VS AI` (cyan button with robot icon), `DUEL` (emerald green button with crossed swords), `PRIVATE ROOM` (slate button with golden key).
  - Bottom navigation dock with 4 tabs: `STATS`, `DUEL` (active neon cyan outline), `RANKS`, and `SHOP`.
- **Interactive Controls**:
  - Clicking `DUEL`, `VS AI`, or `PRIVATE ROOM` transitions to `MatchmakingVS.tscn`.
  - Pressing keyboard keys `1`–`5` allows instant navigation across all screens.

### Screen 2: Matchmaking & Confrontation (`MatchmakingVS.tscn`)
- **Visual Presentation**:
  - `★ MATCH FOUND! ★` neon marquee sign with corner sparkle stars, and `ARENA: THE BASEMENT GARAGE` subtitle pill.
  - Player 1 Card (top-left diagonal card) with Bull Runner avatar, `PLAYER 1`, `BULL_RUNNER`, `🏆 1,250`, and sleek emerald green `READY` button.
  - Central explosive 3D `VS` emblem with radiating electric lightning arcs.
  - Player 2 Card (bottom-right diagonal card) with Bear Raider avatar, `BEAR_RAIDER`, `READY` button, and `🏆 1,210`.
  - Asset classes dock: `[ STNK ]`, `[ CRYP ]`, `[ FOREX ]`, `[ GOLD ]` with pixel icons.
  - Countdown progress bar: `PREPARING CHARTS... 5` with circular countdown badge.
- **Interactive Controls**:
  - Clicking `READY` on either player card advances to `DuelPrep.tscn`.
  - Pressing keyboard keys `1`–`5` allows instant navigation across all screens.

### Screen 3: Trajectory Preparation Phase (`DuelPrep.tscn`)
- **Visual Presentation**:
  - Top header: `STONKS DUEL` neon sign with P1 and P2 avatar frames, and telemetry strip `P1 $14,500 | PREPARATION | TIME: 00:28 | P2 $12,800`.
  - Central Card: `BTC/USD - ASSET 1/4`, `CV: 0.082 (VALID)`, 5 circular anchor handles with vertical guide lines, glowing cyan bezier curve, coordinate grid, and swipe chevrons `<` `>`. Peeking `TSLA` card on right edge.
  - 4 Validation chips: `1. BTC: READY`, `2. TSLA: FLAT`, `3. EUR: EMPTY`, `4. GOLD: READY`, and label `VALIDATION CHIPS DOCK`.
  - Preset template rail: `[ BULL RUN ]`, `[ CRASH ]`, `[ SAWTOOTH ]`, `[ REVERSAL ]`, and label `PRESET TEMPLATES RAIL`.
  - Bottom action buttons: Slate `RESET` button with red text, golden `LOCK CHARTS` button, and `⏱ 30s` indicator.
- **Interactive Controls**:
  - Clicking `LOCK CHARTS` advances to `DuelBoard.tscn`.
  - Pressing keyboard keys `1`–`5` allows instant navigation across all screens.

### Screen 4: Duel Trading Board (`DuelBoard.tscn`)
- **Visual Presentation**:
  - Top header: `STONKS DUEL` neon sign with P1 and P2 avatar frames, and telemetry strip `P1 $14,500 | DUEL ACTIVE | TIME: 14:45 | P2 $12,800`.
  - Central Trading Card: `BTC/USD - ASSET 1/4`, `PRICE $64,200.00 | 24H CHG +4.1%`, candlestick chart with volume bars, entry price dashed line, emerald green shaded profit zone, and `+$1,240` pill badge. Timestamps `9:30` and `16:00`.
  - 4 Position chips: `1. BTC +$1,240`, `2. TSLA -$320`, `3. EUR FLAT`, `4. GOLD +$80`.
  - Capital Allocation slider: Discrete tick marks from `0%` to `100%` and cyan diamond thumb positioned at `50%`.
  - Bottom action buttons: `LONG/BUY` (green), `SHORT/SELL` (red), `LOCK TURN` (amber) with `30s` indicator.
- **Interactive Controls**:
  - Clicking `LOCK TURN` advances to `DuelResult.tscn`.
  - Pressing keyboard keys `1`–`5` allows instant navigation across all screens.

### Screen 5: Duel Result & Scorecard (`DuelResult.tscn`)
- **Visual Presentation**:
  - Top banner: `★ VICTORY! ★` in golden arcade sign with sparkles.
  - Head-to-head row: Crowned P1 Bull Trader (`$18,420.00`, `🏆 +25`), `VS 2-1`, P2 Bear Trader (`$11,200.00`, `🏆 -15`).
  - Scorecard Card: 3 metric rows (`ROI`, `MAX DRAWDOWN`, `SHARPE RATIO`) with green winning crown containers (`👑 +28.4%`, `👑 4.2%`, `2.40 👑`) and crimson red containers.
  - Rewards section: `REWARDS: +350 XP | +150 COINS`, `LVL 4: 85%` progress bar, and gold star.
  - Bottom action buttons: Green `⚡ PLAY AGAIN` button and slate `LOBBY` button.
- **Interactive Controls**:
  - Clicking `PLAY AGAIN` restarts the flow at `MatchmakingVS.tscn`.
  - Clicking `LOBBY` returns to `MainLobby.tscn`.
  - Pressing keyboard keys `1`–`5` allows instant navigation across all screens.

---

## 4. Screenshot Verification
All five scenes were captured directly via Godot engine rendering at 768 × 1376:
- `client/screenshots/MainLobby.png`
- `client/screenshots/MatchmakingVS.png`
- `client/screenshots/DuelPrep.png`
- `client/screenshots/DuelBoard.png`
- `client/screenshots/DuelResult.png`
