# Stonks Duel — Godot 4 Client

Portrait 16-bit retro arcade trading client built with **Godot 4.6** (`768 × 1376` base viewport, `Nearest` pixel filtering). Connects to the Laravel 13 API and Reverb WebSockets in **hybrid mode** with automatic local simulation fallback when offline.

---

## Project Structure

```text
client/
├── project.godot                     # Engine config, viewport, autoloads, Nearest filter
├── export_presets.cfg                # Web (HTML5) export preset (single-threaded)
├── Dockerfile                        # Multi-stage Godot 4.6.3 Web export -> nginx:alpine
├── docker/
│   └── 99-runtime-config.sh          # Generates /usr/share/nginx/html/config.json from env
├── assets/                           # Fonts, stage art, avatars, icons, panels, palette
├── scenes/views/
│   ├── MainLobby.tscn                # Home lobby, currency/rank card, modals, bottom nav
│   ├── MatchmakingVS.tscn            # Pre-match VS reveal, asset dock, 5s countdown
│   ├── DuelPrep.tscn                 # 30s 5-anchor trajectory drawing & CV validation
│   ├── DuelBoard.tscn                # 20-turn live candlestick duel & stepped allocation
│   └── DuelResult.tscn               # Best 2-of-3 scorecard, rewards, Play Again / Lobby
├── scripts/
│   ├── autoloads/
│   │   ├── GameStateManager.gd       # State machine, token persistence, trade/turn engine
│   │   ├── NetworkManager.gd         # REST API client + runtime config loader
│   │   ├── ReverbClient.gd           # Pusher v7 WebSocket client for Laravel Reverb
│   │   ├── MatchmakingManager.gd     # Matchmaking queue state
│   │   └── ChiptuneAudioManager.gd   # Audio trigger manager
│   ├── components/                   # Reusable neon UI panels, charts, slider, top bar
│   └── views/                        # Scene controller scripts
└── tools/
    ├── capture_screenshots.gd        # Renders all 5 screens to screenshots/*.png
    └── verify_game_flow.gd           # Headless game-flow & CV validation test
```

---

## Running Locally

Open `client/project.godot` in Godot `4.6+`, or run directly from the CLI on macOS:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path /Users/ken/Documents/Freelance/stonks-duel/client
```

### Quick Navigation Shortcuts

- Keys `1`–`5` jump directly between `MainLobby`, `MatchmakingVS`, `DuelPrep`, `DuelBoard`, and `DuelResult`.
- Clicking the **Settings gear** in the top-right corner of `MainLobby` shows backend status (`ONLINE` / `OFFLINE (LOCAL SIM)`), account status (`GUEST` / signed-in email), `LOGIN / REGISTER` (or `LOG OUT`), editable API URL, and SFX/Music toggles.

---

## Runtime Configuration (`API_URL` & `REVERB_WS_URL`)

The client avoids hardcoded environment builds by reading configuration dynamically on startup in [NetworkManager.gd](scripts/autoloads/NetworkManager.gd):

- **Web exports:** fetches `config.json` relative to `index.html` before initializing the session.
- **Desktop / local runs:** reads `API_URL` and `REVERB_WS_URL` OS environment variables if set, falling back to:
  - `http://127.0.0.1:8000/api`
  - `ws://127.0.0.1:8080/app/stonks-duel-key`

On startup, `MainLobby` automatically loads any saved Sanctum Bearer token from `user://auth.cfg` or calls `POST /api/auth/guest` to start a real authenticated guest session. Registering or signing in with Google from guest mode upgrades the active guest account in place on the backend, preserving its progress.

---

## Verification & Screenshot Capture

```bash
# Headless flow test (CV validation, trade execution, 20-turn resolution, scorecard)
/Applications/Godot.app/Contents/MacOS/Godot --headless --path ./client --script res://tools/verify_game_flow.gd

# Render all 5 screens at 768x1376 to client/screenshots/
/Applications/Godot.app/Contents/MacOS/Godot --path ./client --script res://tools/capture_screenshots.gd
```

---

## Docker & Staging Deployment

[Dockerfile](Dockerfile) performs a two-stage build:

1. Exports the Godot `4.6.3` **Web** release using `barichello/godot-ci:4.6.3` with `variant/thread_support=false` (so strict COOP/COEP headers are not required on your reverse proxy).
2. Copies the static build to `/usr/share/nginx/html` on `nginx:alpine` (port `80`, default nginx config — no custom `nginx.conf` bundled).

On container startup, [docker/99-runtime-config.sh](docker/99-runtime-config.sh) generates `config.json` directly from your `docker-compose.yml` environment variables:

```yaml
services:
  frontend:
    image: ghcr.io/kydarun/stonks-duel-frontend:latest
    container_name: stonks-duel-frontend
    restart: unless-stopped
    environment:
      API_URL: "https://api-staging.yourdomain.com/api"
      REVERB_WS_URL: "wss://api-staging.yourdomain.com/app/your-reverb-key"
    ports:
      - "127.0.0.1:3000:80"
```

GitHub Actions ([.github/workflows/deploy-frontend.yml](../.github/workflows/deploy-frontend.yml)) builds and pushes:

```text
ghcr.io/kydarun/stonks-duel-frontend:latest
```
