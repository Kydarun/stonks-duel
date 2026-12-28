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

---

## 5. Game Flow, Authentication & Staging Deployment Updates

### Hybrid API & Local Simulation
- The Godot client uses hybrid mode via [NetworkManager.gd](file:///Users/ken/Documents/Freelance/stonks-duel/client/scripts/autoloads/NetworkManager.gd) and [GameStateManager.gd](file:///Users/ken/Documents/Freelance/stonks-duel/client/scripts/autoloads/GameStateManager.gd): it calls the live Laravel API when reachable and falls back to local simulation when offline.
- `MainLobby` loads real profile balances, trophy tier progress (`get_tier_progress()`), match history (`STATS`), and leaderboard rankings (`RANKS`). `MatchmakingVS` dynamically displays the 4 match instruments returned by the backend. `DuelPrep` and `DuelBoard` run live 30-second countdown timers, CV validation, 1x spot trades, and a full 20-turn loop feeding `DuelResult` dynamically.

### Sanctum Authentication & Guest Upgrade
- Installed `laravel/sanctum` (`v4.5.0`) with UUID-compatible `personal_access_tokens` (`uuidMorphs('tokenable')`) and added `google_id` and `is_guest` columns to `users`.
- Every protected endpoint uses `auth:sanctum` Bearer tokens, including guests provisioned automatically on launch via `POST /api/auth/guest`.
- Registering with email (`POST /api/auth/register`) or signing in with Google (`POST /api/auth/google`) while holding a guest Bearer token upgrades the existing guest row in place, preserving its UUID, coins, gems, trophies, and match history.
- Verified with PHPUnit ([AuthControllerTest.php](file:///Users/ken/Documents/Freelance/stonks-duel/backend/tests/Feature/AuthControllerTest.php)): `6/6 passed, 48 assertions`.

### Zeroed Starting Balances & Admin Seeder
- New guest, email, and Google accounts start with `coins: 0`, `gems: 0`, and `trophies: 0`.
- [DatabaseSeeder.php](file:///Users/ken/Documents/Freelance/stonks-duel/backend/database/seeders/DatabaseSeeder.php) seeds `admin@kydarun.com` with `coins: 2450`, `gems: 120`, and `trophies: 1250`.

### Reverb, Docker & GitHub Actions
- Installed `laravel/reverb` (`v1.15.0`) and published `config/broadcasting.php`, `config/reverb.php`, and `routes/channels.php`.
- **Backend image** ([backend/Dockerfile](file:///Users/ken/Documents/Freelance/stonks-duel/backend/Dockerfile)): `php:8.4-fpm-alpine` running `php-fpm` (`9000`), `reverb:start` (`8080`), and `queue:work` via Supervisor (no bundled `nginx.conf`).
- **Frontend image** ([client/Dockerfile](file:///Users/ken/Documents/Freelance/stonks-duel/client/Dockerfile)): multi-stage Godot `4.6.3` single-threaded Web export served from `nginx:alpine` (`80`), generating `/usr/share/nginx/html/config.json` from `API_URL` and `REVERB_WS_URL` environment variables on container startup.
- **GitHub Actions**: [deploy-backend.yml](file:///Users/ken/Documents/Freelance/stonks-duel/.github/workflows/deploy-backend.yml) and [deploy-frontend.yml](file:///Users/ken/Documents/Freelance/stonks-duel/.github/workflows/deploy-frontend.yml) publish `ghcr.io/kydarun/stonks-duel-backend:latest` and `ghcr.io/kydarun/stonks-duel-frontend:latest`.
