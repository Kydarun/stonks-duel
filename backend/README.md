# Stonks Duel — Backend API & Real-Time Server

REST API, turn execution engine, authentication service, Filament 5 admin panel, and Laravel Reverb WebSocket server for **Stonks Duel**.

## Tech Stack

- **Framework:** Laravel 13 (`^13.8`), PHP 8.4+
- **Database:** PostgreSQL (`uuid` primary keys across users, matches, instruments, and Sanctum tokens)
- **Cache / Queue / Leaderboard:** Redis
- **Authentication:** Laravel Sanctum (`^4.5`) Bearer tokens for both guest and registered accounts
- **Real-Time WebSockets:** Laravel Reverb (`^1.15`) using Pusher v7 protocol
- **Admin Panel:** Filament (`^5.7`) at `/admin` (access restricted via `FilamentUser::canAccessPanel()` to `admin@kydarun.com`)
- **API Documentation:** Dedoc Scramble (`^0.13.37`) OpenAPI UI at `/docs/api`

---

## Local Development Setup

### 1. Install Dependencies & Environment

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
```

Configure PostgreSQL, Redis, Reverb, and optional OAuth variables in `backend/.env`:

```env
DB_CONNECTION=pgsql
DB_HOST=127.0.0.1
DB_PORT=5432
DB_DATABASE=stonks_duel
DB_USERNAME=your_db_user
DB_PASSWORD=your_db_password

BROADCAST_CONNECTION=reverb
REVERB_APP_ID=stonks-duel
REVERB_APP_KEY=your-reverb-key
REVERB_APP_SECRET=your-reverb-secret
REVERB_HOST=127.0.0.1
REVERB_PORT=8080
REVERB_SCHEME=http
REVERB_SERVER_PORT=8080

DUELS_MAX_TURNS=20
DUELS_WARMUP_STEPS=10
DUELS_MIN_VOLATILITY=0.05

GOOGLE_CLIENT_ID=your-google-oauth-client-id
ADMIN_PASSWORD=your-strong-admin-password
```

### 2. Migrate & Seed Database

```bash
php artisan migrate --force
php artisan db:seed --force
```

**Seeded accounts and defaults:**
- All new players (guest, email registration, and Google Sign In) start with `coins: 0`, `gems: 0`, `trophies: 0`, `level: 1`, and `xp: 0`.
- Only the seeded admin account (`admin@kydarun.com`, password from `ADMIN_PASSWORD` or `password`) is seeded with starting currency, trophies, and level (`coins: 2450`, `gems: 120`, `trophies: 1250`, `level: 4`, `xp: 85`).
- Also seeds technical indicators (`IndicatorsSeeder`: `sma`, `rsi`, `macd`, `bollinger_bands`), trading instruments (`InstrumentsSeeder`), and trajectory templates (`TrajectoryTemplatesSeeder`).

### 3. Run Services Locally

```bash
# HTTP API server
php artisan serve --host=127.0.0.1 --port=8000

# Laravel Reverb WebSocket server
php artisan reverb:start --host=0.0.0.0 --port=8080

# Queue worker (optional for local testing)
php artisan queue:work
```

Interactive OpenAPI docs are served automatically at `http://127.0.0.1:8000/docs/api`.

---

## Authentication, Guest Mode & Profile Updates

All protected endpoints use `auth:sanctum` middleware and expect:

```http
Authorization: Bearer <token>
Accept: application/json
```

### Auth Flow

1. **Guest Session (`POST /api/auth/guest`)** — creates a `users` row with `is_guest = true`, zero starting wallet/trophies/xp, `level: 1`, issues a Sanctum Bearer token (`guest-client`), and returns `{ token, user }`.
2. **Email Register (`POST /api/auth/register`)** — validates `name`, `email`, and `password` (`min:8`). If called with an active guest Bearer token, upgrades the existing guest row in place (`is_guest = false`, preserving UUID, wallet, trophies, level, XP, and match history), revokes the old guest token, issues a new `game-client` token, and returns `200` with `"upgraded": true`. Without a guest token, creates a new user and returns `201`.
3. **Email Login (`POST /api/auth/login`)** — validates credentials and returns `{ token, user }`.
4. **Google Sign In (`POST /api/auth/google`)** — accepts `{ "id_token": "..." }`, verifies it via Google's `tokeninfo` endpoint (and checks `aud` against `GOOGLE_CLIENT_ID` when configured). Links to an existing account matching `google_id` or `email`; otherwise upgrades the active guest account in place (preserving progress) or creates a new user.
5. **Logout (`POST /api/auth/logout`)** — revokes the caller's current Sanctum token.
6. **Profile Update (`PATCH /api/me`)** — updates the authenticated player's `name` (`min:2|max:32`) and/or `avatar` (`avatar_bull_runner` or `avatar_bear_raider`).

---

## REST API Endpoints

### Public Endpoints

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/api/auth/guest` | Create a guest account and issue a Sanctum Bearer token |
| `POST` | `/api/auth/register` | Register via email/password (upgrades active guest if Bearer token is sent) |
| `POST` | `/api/auth/login` | Sign in with email and password |
| `POST` | `/api/auth/google` | Sign in with Google ID token (upgrades active guest if Bearer token is sent) |
| `GET` | `/api/config` | Duel configuration (`max_turns`, `warmup_steps`, `total_points`, `min_volatility`, `google_auth_enabled`, `google_client_id`) |
| `GET` | `/api/duel-templates` | Pre-seeded trajectory templates |
| `GET` | `/api/leaderboard` | Global ranked leaderboard |

### Protected Endpoints (`auth:sanctum`)

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/api/auth/logout` | Revoke the current Sanctum Bearer token |
| `GET` | `/api/me` | Authenticated user profile, wallet, trophies, level, xp, tier, avatar, and `is_guest` |
| `PATCH` | `/api/me` | Update display `name` and/or `avatar` (`avatar_bull_runner`, `avatar_bear_raider`) |
| `GET` | `/api/user/matches` | Paginated match history for the authenticated user |
| `POST` | `/api/matchmaking/join` | Enter PvP matchmaking queue (`QUEUED` or `MATCH_FOUND` with `match_id` and `arena`) |
| `POST` | `/api/matchmaking/cancel` | Leave PvP matchmaking queue |
| `GET` | `/api/matchmaking/status` | Check matchmaking status (`MATCH_FOUND` with cached `match_id`, `QUEUED`, or `IDLE`) |
| `POST` | `/api/matches/practice` | Create a practice match against an AI bot |
| `GET` | `/api/matches/{match}` | Fetch match state, arena, instruments, players (with `drawn_charts`), positions, and scorecard |
| `POST` | `/api/matches/{match}/ready` | Mark player ready in pre-match lobby; transitions to `PREPARATION` when both are ready |
| `POST` | `/api/matches/{match}/submit-charts` | Submit `drawn_charts` map (`{ instrument_id: [float, ...] }`, validates `CV >= 0.05`) |
| `POST` | `/api/matches/{match}/trade` | Execute order (`instrument_id`, `type`: `BUY`/`SELL`/`SHORT`/`COVER`, `quantity`, `price`) |
| `POST` | `/api/matches/{match}/lock-turn` | Lock current turn and advance when both players are ready |
| `GET` | `/api/indicators` | List technical indicators and unlock status |
| `POST` | `/api/matches/{match}/indicators/{slug}` | Calculate an unlocked indicator on match price history |

---

## Real-Time WebSocket Channels

Channel authorization in [routes/channels.php](routes/channels.php) uses string UUID comparisons:
- `private-user.{id}` — authorizes the matching user UUID (`MatchFound`).
- `private-match.{matchId}` — authorizes users participating in the match (`MatchOpponentJoined`, `MatchPlayerReady`, `MatchStarting`, `MatchTurnReady`, `MatchTurnAdvanced`).

---

## Testing

```bash
./vendor/bin/phpunit
./vendor/bin/phpunit tests/Feature/AuthControllerTest.php
./vendor/bin/phpunit tests/Feature/MatchServiceTest.php
```

---

## Docker & Staging Deployment

The image built from [Dockerfile](Dockerfile) (`php:8.4-fpm-alpine`) is **self-contained** and managed by Supervisor ([docker/supervisord.conf](docker/supervisord.conf)):

- **Internal `nginx` on port `8000`** ([docker/nginx.conf](docker/nginx.conf)) — serves Laravel API, Filament admin panel (including all `/css`, `/js`, and `/fonts` static assets from `/var/www/html/public`), Scramble docs (`/docs/api`), and proxies `/app` WebSocket upgrades to Reverb (`127.0.0.1:8080`).
- **`php-fpm` on `127.0.0.1:9000`** — receives `HTTP_X_FORWARDED_PROTO` so Laravel generates HTTPS URLs behind `nginx-proxy` (paired with `$middleware->trustProxies(at: '*');` in [bootstrap/app.php](bootstrap/app.php)).
- **`reverb:start` on port `8080`** — Laravel Reverb WebSocket server (`REVERB_SERVER_PORT`, default `8080`).
- **`queue:work`** — background job worker.
- **Entrypoint ([docker/entrypoint.sh](docker/entrypoint.sh))** — runs `php artisan migrate --force` when `RUN_MIGRATIONS=true`, caches config/routes/views, and launches Supervisor.

GitHub Actions ([.github/workflows/deploy-backend.yml](../.github/workflows/deploy-backend.yml)) builds and pushes:

```text
ghcr.io/kydarun/stonks-duel-backend:latest
```

With `nginx-proxy` + `acme-companion`, set `VIRTUAL_PORT=8000` (no `VIRTUAL_PROTO=fastcgi`, no custom `vhost.d` file, and no host `public/` volume mount required). Run the initial seed once on a fresh staging database:

```bash
docker compose exec backend php artisan db:seed --force
```
