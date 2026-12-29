# Stonks Duel — Godot 4 Client

Portrait 16-bit retro arcade trading client built with **Godot 4.6** (`768 × 1376` base viewport, `Nearest` pixel filtering). Connects to the Laravel 13 API and Reverb WebSockets in **hybrid mode** with automatic local simulation fallback when offline.

---

## Project Structure

```text
client/
├── project.godot                     # Engine config, viewport, icon, autoloads, Nearest filter
├── export_presets.cfg                # Web (HTML5) export preset (single-threaded + custom shell)
├── Dockerfile                        # Multi-stage Godot 4.6.3 Web export + gzip_static -> nginx:alpine
├── docker/
│   ├── 00-gzip-static.conf           # Enables gzip_static on; for pre-compressed .wasm/.pck/.js
│   └── 99-runtime-config.sh          # Generates /usr/share/nginx/html/config.json from env
├── web/
│   ├── custom_shell.html             # Custom HTML5 splash loading screen with live MB/% bar
│   └── loading_splash.webp           # Compressed 720x1280 STONKS DUEL splash art (92 KB)
├── assets/                           # Icon, fonts, quantized stage art, avatars, UI icons/panels
├── scenes/views/
│   ├── MainLobby.tscn                # Home lobby, editable profile/avatar, rank card, modals
│   ├── MatchmakingVS.tscn            # Pre-match VS reveal, P1 READY vs opponent status, asset dock
│   ├── DuelPrep.tscn                 # 30s 5-anchor trajectory drawing, CV validation, PvP wait poll
│   ├── DuelBoard.tscn                # 20-turn duel, carousel swipe, indicator pill, realized PnL fx
│   └── DuelResult.tscn               # Best 2-of-3 scorecard, rewards, Play Again / Lobby
├── scripts/
│   ├── autoloads/
│   │   ├── GameStateManager.gd       # State machine, token persistence, trade/turn/CV engine
│   │   ├── NetworkManager.gd         # REST API client + full-origin runtime config loader
│   │   ├── ReverbClient.gd           # Pusher v7 WebSocket client for Laravel Reverb
│   │   ├── MatchmakingManager.gd     # Matchmaking queue state
│   │   └── ChiptuneAudioManager.gd   # Audio trigger manager
│   ├── components/                   # Reusable neon UI panels, charts, slider, top bar, avatars
│   └── views/                        # Scene controller scripts
└── tools/
    ├── capture_screenshots.gd        # Renders all 5 screens to screenshots/*.png
    └── verify_game_flow.gd           # Headless CV, full BUY/SELL close, and 20-turn flow test
```

---

## Screen Highlights & Gameplay Flow

1. **Main Lobby (`MainLobby.tscn`):**
   - Loads saved Sanctum Bearer token from `user://auth.cfg` or auto-provisions a guest session via `POST /api/auth/guest`.
   - Clicking the top-left avatar or name opens the **Edit Profile** modal to change display name and profile image (`BULL` / `BEAR`) via `PATCH /api/me`.
   - Displays live `coins`, `gems`, `trophies`, `level`, rank tier, and tier progress bar (`(trophies % 500) / 500.0`).
   - **Settings modal** shows backend online/offline status, current account (`GUEST` or email), `LOGIN / REGISTER` (or `LOG OUT`), editable API URL, and SFX/Music toggles. The `CONTINUE WITH GOOGLE` button is automatically hidden unless `google_auth_enabled` is `true` from `GET /api/config`.
   - `STATS` (match history) and `RANKS` (leaderboard) open live overlay modals; `PRIVATE ROOM` and `SHOP` display Coming Soon modals.
2. **Matchmaking & VS Reveal (`MatchmakingVS.tscn`):**
   - Displays the actual 4 instruments from the match payload (`asset_type` icons and clean ticker symbols).
   - Player 1 has an active clickable **`READY`** button; Player 2 displays a **disabled** status button (`NOT READY` in PvP until they ready up, or `READY` in VS AI mode).
   - Polls `GET /api/matches/{id}` in Ranked PvP until both players are ready and `status == "PREPARATION"`.
3. **Preparation Phase (`DuelPrep.tscn`):**
   - Interactive 5-anchor draggable spline curve with live Coefficient of Variation ($\text{CV} \ge 0.05$) validation, preset templates (`BULL RUN`, `CRASH`, `SAWTOOTH`, `REVERSAL`), `RESET`, and 30-second countdown.
   - Polls `GET /api/matches/{id}` in Ranked PvP while showing `"WAITING FOR RIVAL CHARTS..."` until both players submit.
4. **Trading Duel Board (`DuelBoard.tscn`):**
   - Symmetric **carousel card UI** with left/right peeking neighbor cards (hidden past asset 1/4 or 4/4), clickable peek cards, and smooth mouse/touch **swipe gestures** anywhere on the card.
   - Displays a seeded **technical indicator signal pill** (`SMA`, `RSI`, `MACD`, or `Bollinger Bands`) below the asset title without drawing over the candlesticks.
   - Supports 1× spot `BUY`, `SELL`, `SHORT`, and `COVER` execution with a **10%-stepped allocation slider**. Closing a position fully resets the chip to `FLAT` / `$0` and plays a floating emerald/crimson **realized PnL popup animation** near the top-left funds readout.
   - In online VS AI and Ranked PvP, `apply_match_payload()` hydrates the opponent's `drawn_charts` and advances candles, prices, `24H CHG`, and unrealized `pnl` on every turn.
   - When turn `20` finishes, displays a **1.8-second `MATCH COMPLETE!` banner** (`VICTORY!` / `DEFEAT`) before transitioning to `DuelResult`.
5. **Duel Result (`DuelResult.tscn`):**
   - Dynamically displays the Best 2-of-3 scorecard (`ROI`, `MAX DRAWDOWN`, `SHARPE RATIO`), crowns, trophy deltas, final NAVs, rewards, and XP bar.

---

## Running Locally

Open `client/project.godot` in Godot `4.6+`, or launch from the CLI on macOS:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path /Users/ken/Documents/Freelance/stonks-duel/client
```

Keys `1`–`5` jump directly between the 5 screens for quick UI review.

---

## Runtime Configuration (`API_URL` & `REVERB_WS_URL`)

The client resolves backend endpoints dynamically on startup in [NetworkManager.gd](scripts/autoloads/NetworkManager.gd):

- **Web exports:** fetches `window.location.origin + "/config.json?t=<unix_time>"` before initializing the session (cache-busted so environment changes take effect immediately).
- **Desktop / local runs:** reads `API_URL` and `REVERB_WS_URL` OS environment variables if set, falling back to `http://127.0.0.1:8000/api` and `ws://127.0.0.1:8080/app/stonks-duel-key`.

---

## Verification & Screenshot Capture

```bash
# Headless flow test (CV validation, BUY 100% -> SELL 100% close, 20-turn resolution)
/Applications/Godot.app/Contents/MacOS/Godot --headless --path ./client --script res://tools/verify_game_flow.gd

# Render all 5 screens at 768x1376 to client/screenshots/
/Applications/Godot.app/Contents/MacOS/Godot --path ./client --script res://tools/capture_screenshots.gd
```

---

## Docker, Performance & Staging Deployment

[Dockerfile](Dockerfile) performs a two-stage build:

1. Exports the Godot `4.6.3` **Web** release using `barichello/godot-ci:4.6.3` with `variant/thread_support=false` and the custom splash shell (`client/web/custom_shell.html`).
2. Copies `loading_splash.webp` into `/build/web/` and pre-compresses all `.wasm`, `.pck`, `.js`, and `.html` files with `gzip -k -9`.
3. Serves static files from `nginx:alpine` (port `80`) with [docker/00-gzip-static.conf](docker/00-gzip-static.conf) (`gzip_static on;`) and [docker/99-runtime-config.sh](docker/99-runtime-config.sh) generating `config.json` from `API_URL` and `REVERB_WS_URL`.

```yaml
services:
  frontend:
    image: ghcr.io/kydarun/stonks-duel-frontend:latest
    container_name: stonks-duel-frontend
    restart: unless-stopped
    environment:
      VIRTUAL_HOST: stonks-duel.kydarun.com
      LETSENCRYPT_HOST: stonks-duel.kydarun.com
      API_URL: "https://stonks-duel.api.kydarun.com/api"
      REVERB_WS_URL: "wss://stonks-duel.api.kydarun.com/app/your-reverb-key"
```

GitHub Actions ([.github/workflows/deploy-frontend.yml](../.github/workflows/deploy-frontend.yml)) pushes `ghcr.io/kydarun/stonks-duel-frontend:latest`, waits `60` seconds for Watchtower to pull the new image, and purges `index.wasm`, `index.pck`, `index.js`, `index.html`, `loading_splash.webp`, and `config.json` from Cloudflare when `CLOUDFLARE_ZONE_ID` and `CLOUDFLARE_API_TOKEN` secrets are configured.
