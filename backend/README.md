# Stonks Duel — Backend API & Real-Time Server

REST API, turn execution engine, authentication service, and Laravel Reverb WebSocket server for **Stonks Duel**.

## Tech Stack

- **Framework:** Laravel 13 (`^13.8`), PHP 8.4+
- **Database:** PostgreSQL (`uuid` primary keys across users, matches, instruments, and Sanctum tokens)
- **Cache / Queue / Leaderboard:** Redis
- **Authentication:** Laravel Sanctum (`^4.5`) Bearer tokens for both guest and registered accounts
- **Real-Time WebSockets:** Laravel Reverb (`^1.15`) using Pusher v7 protocol
- **Admin Panel:** Filament (`^5.7`) at `/admin`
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

Configure PostgreSQL and Reverb variables in `backend/.env`:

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

GOOGLE_CLIENT_ID=your-google-oauth-client-id
ADMIN_PASSWORD=your-strong-admin-password
```

### 2. Migrate & Seed Database

```bash
php artisan migrate --force
php artisan db:seed --force
```

**Seeded accounts and defaults:**
- Regular players (guest, email registration, and Google Sign In) start with `coins: 0`, `gems: 0`, and `trophies: 0`.
- Only the seeded admin account (`admin@kydarun.com`, password from `ADMIN_PASSWORD` or `password`) is seeded with starting currency and trophies (`coins: 2450`, `gems: 120`, `trophies: 1250`).
- Also seeds technical indicators (`IndicatorsSeeder`), trading instruments (`InstrumentsSeeder`), and trajectory templates (`TrajectoryTemplatesSeeder`).

### 3. Run Services Locally

```bash
# HTTP API server
php artisan serve --host=127.0.0.1 --port=8000

# Laravel Reverb WebSocket server
php artisan reverb:start --host=0.0.0.0 --port=8080

# Queue worker (optional for local testing)
php artisan queue:work
```

Interactive OpenAPI docs are available automatically at `http://127.0.0.1:8000/docs/api`.

---

## Authentication & Guest Mode

All protected endpoints use `auth:sanctum` middleware and expect:

```http
Authorization: Bearer <token>
Accept: application/json
```

### Auth Flow

1. **Guest Session (`POST /api/auth/guest`)** — creates a `users` row with `is_guest = true`, zero starting wallet (`coins: 0`, `gems: 0`, `trophies: 0`), issues a Sanctum Bearer token (`guest-client`), and returns `{ token, user }`.
2. **Email Register (`POST /api/auth/register`)** — validates `name`, `email`, and `password` (`min:8`). If called with an active guest Bearer token, upgrades the existing guest row in place (`is_guest = false`, preserving UUID, wallet, trophies, and match history), revokes the old guest token, issues a new `game-client` token, and returns `200` with `"upgraded": true`. Without a guest token, creates a new user and returns `201`.
3. **Email Login (`POST /api/auth/login`)** — validates credentials and returns `{ token, user }`.
4. **Google Sign In (`POST /api/auth/google`)** — accepts `{ "id_token": "..." }`, verifies it via Google's `tokeninfo` endpoint (and checks `aud` against `GOOGLE_CLIENT_ID` when configured). Links to an existing account matching `google_id` or `email`; otherwise upgrades the active guest account in place (preserving progress) or creates a new user.
5. **Logout (`POST /api/auth/logout`)** — revokes the caller's current Sanctum token.

---

## REST API Endpoints

### Public Endpoints

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/api/auth/guest` | Create a guest account and issue a Sanctum Bearer token |
| `POST` | `/api/auth/register` | Register via email/password (upgrades active guest if Bearer token is sent) |
| `POST` | `/api/auth/login` | Sign in with email and password |
| `POST` | `/api/auth/google` | Sign in with Google ID token (upgrades active guest if Bearer token is sent) |
| `GET` | `/api/config` | Duel configuration (`max_turns`, `warmup_steps`, `min_volatility`) |
| `GET` | `/api/duel-templates` | Pre-seeded trajectory templates |
| `GET` | `/api/leaderboard` | Global ranked leaderboard |

### Protected Endpoints (`auth:sanctum`)

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/api/auth/logout` | Revoke the current Sanctum Bearer token |
| `GET` | `/api/me` | Authenticated user profile, wallet, trophies, tier, and `is_guest` |
| `GET` | `/api/user/matches` | Paginated match history for the authenticated user |
| `POST` | `/api/matchmaking/join` | Enter PvP matchmaking queue (`QUEUED` or `MATCH_FOUND` with `match_id`) |
| `POST` | `/api/matchmaking/cancel` | Leave PvP matchmaking queue |
| `GET` | `/api/matchmaking/status` | Check whether user is currently queued (`is_queued`) |
| `POST` | `/api/matches/practice` | Create a practice match against an AI bot |
| `GET` | `/api/matches/{match}` | Fetch match state, instruments, players, positions, and scorecard |
| `POST` | `/api/matches/{match}/ready` | Mark player ready in pre-match lobby |
| `POST` | `/api/matches/{match}/submit-charts` | Submit `drawn_charts` map (`{ instrument_id: [float, ...] }`, validates `CV >= 0.05`) |
| `POST` | `/api/matches/{match}/trade` | Execute order (`instrument_id`, `type`: `BUY`/`SELL`/`SHORT`/`COVER`, `quantity`, `price`) |
| `POST` | `/api/matches/{match}/lock-turn` | Lock current turn and advance when both players are ready |
| `GET` | `/api/indicators` | List technical indicators and unlock status |
| `POST` | `/api/matches/{match}/indicators/{slug}` | Calculate an unlocked indicator on match price history |

---

## Testing

Run the full PHPUnit suite or a specific test file:

```bash
./vendor/bin/phpunit
./vendor/bin/phpunit tests/Feature/AuthControllerTest.php
```

---

## Docker & Staging Deployment

The image is built from [Dockerfile](Dockerfile) (`php:8.4-fpm-alpine`) and managed by Supervisor ([docker/supervisord.conf](docker/supervisord.conf)):

- **Port `9000`:** PHP-FPM (connect your staging nginx via `fastcgi_pass`)
- **Port `8080`:** Laravel Reverb WebSockets (`REVERB_SERVER_PORT`, default `8080`)
- **Background worker:** `php artisan queue:work`
- **Entrypoint ([docker/entrypoint.sh](docker/entrypoint.sh)):** runs `php artisan migrate --force` when `RUN_MIGRATIONS=true`, caches config/routes/views, and starts Supervisor.

No `nginx.conf` is bundled so you can route through your existing staging reverse proxy.

GitHub Actions ([.github/workflows/deploy-backend.yml](../.github/workflows/deploy-backend.yml)) builds and pushes:

```text
ghcr.io/kydarun/stonks-duel-backend:latest
```

Run the initial database seed once on a fresh staging environment:

```bash
docker compose exec backend php artisan db:seed --force
```
