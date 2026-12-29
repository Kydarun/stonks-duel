# Stonks Duel - Backend Technical Specification & Architecture

This document details the backend architectural design, database schema, domain models, execution logic, REST API endpoints, WebSocket event synchronization, and test verification for **Stonks Duel** (Laravel 12 / PHP 8).

---

## 1. Core Architecture & System Schema

**Stonks Duel** backend is built on a clean, 4-layer domain architecture for real-time competitive trading.

### Trajectory Storage & Asymmetric Execution
* **Instrument Catalog (`instruments`)**: A catalog table containing base stock, crypto, forex, and commodity asset templates.
* **Match Initialization**: When matchmaking pairs two players, the system randomly selects **4 asset templates** from `instruments` and stores their UUIDs in a JSON array `instrument_ids` on the `matches` record.
* **Asymmetric Price Curves**: During the preparation phase, players submit 20-step price trajectory arrays for these 4 selected assets. During match execution, Player A's portfolio evaluates against the price array submitted by Player B, and vice versa. All positions and transactions reference `instrument_id` directly.

### Database Schema (PostgreSQL)

```mermaid
erDiagram
    users {
        uuid id PK
        string name
        string email
        string google_id "Nullable unique Google subject ID"
        string avatar "avatar_bull_runner or avatar_bear_raider"
        int coins "Default: 0 (admin seeded with 2450)"
        int gems "Default: 0 (admin seeded with 120)"
        int trophies "Default: 0 (admin seeded with 1250)"
        int level "Default: 1 (admin seeded with 4)"
        int xp "Default: 0 (admin seeded with 85)"
        boolean is_guest "True for auto-provisioned guest sessions"
        timestamp created_at
    }
    matches {
        uuid id PK
        enum status "MATCHMAKING, PREPARATION, TRADING, COMPLETED"
        string arena "Stage arena, e.g. THE BASEMENT GARAGE, GOLD EXCHANGE"
        jsonb instrument_ids "List of 4 selected instrument UUIDs"
        int current_turn
        int max_turns "Configurable max turns (default: 20)"
        int warmup_steps "Configurable historical lookback candles (default: 10)"
        jsonb scorecard "Post-match 3-category results & reward breakdown"
        timestamp created_at
    }
    match_players {
        uuid id PK
        uuid match_id FK
        uuid user_id
        boolean is_ai "Identifies AI bot player"
        jsonb drawn_charts "Map: {instrument_id: [warmup_steps + max_turns price points]}"
        decimal current_cash
        decimal peak_nav "Peak Net Asset Value tracker"
        decimal roi
        decimal max_drawdown
        decimal sharpe
        boolean is_turn_ready
        timestamp created_at
    }
    instruments {
        uuid id PK
        string name
        string symbol
        string asset_type "Stock, Forex, Commodity, Crypto"
        decimal base_price
        string real_world_equivalent
        timestamp created_at
    }
    positions {
        uuid id PK
        uuid match_player_id FK
        uuid instrument_id FK
        decimal quantity "Positive = Long, Negative = Short"
        decimal average_buy_price
        timestamp created_at
    }
    transactions {
        uuid id PK
        uuid match_player_id FK
        uuid instrument_id FK
        enum type "BUY, SELL, SHORT, COVER"
        decimal quantity
        decimal price
        decimal fee
        int turn_number
        timestamp created_at
    }
    indicators {
        uuid id PK
        string slug "Unique indicator key, e.g., sma, rsi, macd"
        string name
        string description
        boolean is_default "If true, unlocked for all users"
        timestamp created_at
    }
    user_indicators {
        uuid id PK
        uuid user_id FK
        uuid indicator_id FK
        timestamp unlocked_at
    }
    trajectory_templates {
        uuid id PK
        string name
        string category
        jsonb trajectory_points
        decimal volatility_score
        timestamp created_at
    }

    matches ||--|{ match_players : contains
    match_players ||--|{ positions : holds
    match_players ||--|{ transactions : logs
    match_players }|--|{ instruments : trades
    user_indicators }|--|| indicators : unlocks
```

---

## 2. Gameplay Rules & Technical Guidelines

### A. Trajectory Volatility Budget (Anti-Flatline Validation)
To prevent players from submitting flat horizontal price lines (which would eliminate market movement and force guaranteed ties), the backend validates submitted price trajectory arrays using the **Coefficient of Variation** (CV):

$$\text{CV} = \frac{\sigma}{\mu}$$

1. **Backend Validation Logic**: For each of the 4 submitted price trajectory arrays:
   - Calculate Mean ($\mu$) and Standard Deviation ($\sigma$).
   - Assert $\text{CV} \ge 0.05$ (requiring relative price volatility of at least 5%, configured via `DUELS_MIN_VOLATILITY` in `config/duels.php`).
   - If any chart fails, reject submission with HTTP 422 Unprocessable Entity: `"The chart drawn is too flat. Inject more structural volatility."`

### B. Technical Indicators & Perks (4-Layer Pattern)
Database records are decoupled from calculation logic to enforce strict 4-layer architecture:

1. **Security Layer (Entitlement Check)**:
   - `User::hasUnlockedIndicator(string $slug): bool` checks whether the indicator is default or unlocked via `user_indicators`.
   ```php
   public function hasUnlockedIndicator(string $slug): bool {
       $indicator = Indicator::where('slug', $slug)->first();
       if (!$indicator) return false;
       if ($indicator->is_default) return true;
       return $this->unlockedIndicators()->where('indicators.id', $indicator->id)->exists();
   }
   ```

2. **Service Layer (Stateless Calculations)**:
   - `IndicatorStrategyInterface`: Defines contract `public function calculate(array $prices): array`.
   - Strategy implementations: `SmaStrategy`, `RsiStrategy`, `MacdStrategy`, `BollingerBandsStrategy`.
   - `IndicatorFactory`: Registry mapping database slugs to strategy classes:
     ```php
     class IndicatorFactory {
         protected array $strategies = [
             'sma' => SmaStrategy::class,
             'rsi' => RsiStrategy::class,
             'macd' => MacdStrategy::class,
             'bollinger_bands' => BollingerBandsStrategy::class,
         ];
         public function make(string $slug): IndicatorStrategyInterface {
             if (!isset($this->strategies[$slug])) {
                 throw new InvalidArgumentException("Strategy not found for {$slug}");
             }
             return app($this->strategies[$slug]);
         }
     }
     ```

3. **Action Layer (Orchestration)**:
   - `CalculateIndicatorAction`: Retrieves active match price histories and executes the resolved strategy.

4. **Presentation Layer (API Endpoint)**:
   - Endpoint `/api/matches/{id}/indicators/{slug}` verifies entitlement (Security) and invokes `CalculateIndicatorAction` (Action), returning `403 Forbidden` if locked.

---

## 3. Real-Time WebSocket Synchronization & Turn Engine

Turn advancement is synchronized in real time via **Laravel Reverb** WebSockets over channel `private-match.{match_id}`:

```mermaid
sequenceDiagram
    autonumber
    participant P1 as Player 1 Client
    participant BE as Laravel Backend (MatchService)
    participant WS as Reverb WebSockets
    participant P2 as Player 2 Client

    P1->>BE: POST /api/matches/{id}/lock-turn
    BE->>WS: Broadcast MatchTurnReady (player_id)
    WS-->>P2: Event MatchTurnReady
    P2->>BE: POST /api/matches/{id}/lock-turn
    BE->>BE: Both Players Ready? advanceTurn()
    BE->>BE: Evaluate Positions, NAV, ROI, MDD, Sharpe
    BE->>WS: Broadcast MatchTurnAdvanced (telemetry payload)
    WS-->>P1: Event MatchTurnAdvanced
    WS-->>P2: Event MatchTurnAdvanced
```

### Turn Transition Mechanics
1. **Turn Lock**: Submitting `POST /api/matches/{id}/lock-turn` marks `match_players.is_turn_ready = true` and broadcasts `MatchTurnReady`.
2. **Turn Advancement**: When both players are locked, `MatchService::advanceTurn()` runs:
   - Evaluates each player's open positions using the price point at index `current_turn` from the opponent's submitted trajectory array.
   - Updates current cash, portfolio NAV, ROI, Max Drawdown, and Sharpe Ratio.
   - Resets `is_turn_ready = false` and advances `current_turn += 1`.
   - Broadcasts `MatchTurnAdvanced` containing updated telemetry.

### Match Resolution (Best 2-out-of-3)
At Turn 20, the match finishes and evaluates 3 competitive categories:
1. **Primary Yield (ROI)** (higher is better)
2. **Risk Management (Max Drawdown)** (lower is better)
3. **Performance Balance (Sharpe Ratio)** (higher is better)

Winning at least 2 of 3 categories awards $+25$ ranking points (trophies); losing deducts $-15$. Ranks are updated instantly in the Redis sorted set `leaderboard:duels`.

---

## 4. REST API & WebSocket Channel Specifications

### REST API Endpoints

#### Public Authentication & Metadata Routes

| Method | URI | Controller Action | Description |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/auth/guest` | `AuthController@guest` | Creates a guest user (`is_guest = true`, zero starting wallet) and issues a Sanctum Bearer token |
| `POST` | `/api/auth/register` | `AuthController@register` | Registers via email and password; upgrades an active guest session in place when a guest Bearer token is sent |
| `POST` | `/api/auth/login` | `AuthController@login` | Authenticates with email and password and issues a Sanctum Bearer token |
| `POST` | `/api/auth/google` | `AuthController@google` | Verifies a Google ID token; links to an existing account or upgrades an active guest session in place |
| `GET` | `/api/config` | `ConfigController@config` | Retrieves duel volatility threshold, turn limits, `google_auth_enabled`, and `google_client_id` |
| `GET` | `/api/duel-templates` | `ConfigController@templates` | Lists pre-seeded valid trajectory templates |
| `GET` | `/api/leaderboard` | `LeaderboardController@index` | Retrieves global ranked leaderboard (top 50) |

#### Protected Routes (`auth:sanctum` Bearer Token Required)

| Method | URI | Controller Action | Description |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/auth/logout` | `AuthController@logout` | Revokes the caller's current Sanctum Bearer token |
| `GET` | `/api/me` | `UserController@me` | Retrieves authenticated user profile, wallet balances (coins, gems, trophies), level, xp, avatar, arena tier, and `is_guest` |
| `PATCH` | `/api/me` | `UserController@update` | Updates authenticated player's display `name` (`min:2\|max:32`) and/or `avatar` (`avatar_bull_runner`, `avatar_bear_raider`) |
| `GET` | `/api/user/matches` | `UserController@matches` | Retrieves paginated match history for authenticated user |
| `POST` | `/api/matchmaking/join` | `MatchmakingController@join` | Enters PvP matchmaking queue; returns `QUEUED` or `MATCH_FOUND` with `match_id` and `arena` |
| `POST` | `/api/matchmaking/cancel` | `MatchmakingController@cancel` | Leaves PvP matchmaking queue |
| `GET` | `/api/matchmaking/status` | `MatchmakingController@status` | Queries matchmaking status (`MATCH_FOUND` with cached `match_id` & `arena`, `QUEUED`, or `IDLE`) |
| `POST` | `/api/matches/practice` | `MatchController@practice` | Creates a practice match against an AI bot |
| `GET` | `/api/matches/{match}` | `MatchController@show` | Fetches match state, arena, instruments, player telemetry, positions, and scorecard |
| `POST` | `/api/matches/{match}/ready` | `MatchController@ready` | Marks player ready in pre-match lobby; dispatches `MatchPlayerReady` & `MatchStarting` |
| `POST` | `/api/matches/{match}/submit-charts` | `MatchController@submitCharts` | Submits `drawn_charts` map (`{ instrument_id: [float, ...] }`, validates CV $\ge 0.05$) |
| `POST` | `/api/matches/{match}/trade` | `MatchController@trade` | Executes `BUY`, `SELL`, `SHORT`, or `COVER` order (`instrument_id`, `type`, `quantity`, `price`) |
| `POST` | `/api/matches/{match}/lock-turn` | `MatchController@lockTurn` | Locks player turn and triggers turn advancement if ready |
| `GET` | `/api/indicators` | `IndicatorController@index` | Lists all technical indicators and unlock status |
| `POST` | `/api/matches/{match}/indicators/{slug}` | `IndicatorController@calculate` | Calculates indicator data for match price history |

### WebSocket Channels & Events (`Laravel Reverb`)

* **Channel**: `private-user.{user_id}`
  * `MatchFound`: Broadcasts to both players upon successful pairing with match ID, arena name, opponent profile, and instrument IDs.

* **Channel**: `private-match.{match_id}`
  * `MatchOpponentJoined`: Emitted when an opponent pairs into the match.
  * `MatchPlayerReady`: Emitted when a player clicks "READY" in the pre-match VS screen.
  * `MatchStarting`: Emitted when both players are ready, transitioning status to `PREPARATION`.
  * `MatchTurnReady`: Emitted when a player locks in their turn during trading.
  * `MatchTurnAdvanced`: Emitted when both players are ready and the turn advances, carrying updated NAV, ROI, Max Drawdown, Sharpe ratio telemetry, current prices, OHLC candles, and final scorecard.

---

## 5. Backend Implementation Roadmap

### Phase 1: Database Setup & Domain Models
- [x] Schema & Migrations (`matches`, `instruments`, `match_players`, `positions`, `transactions`, `indicators`, `user_indicators`, `trajectory_templates`)
- [x] Clean Eloquent Models (`GameMatch`, `MatchPlayer`, `Position`, `Transaction`, `Instrument`, `Indicator`, `TrajectoryTemplate`)
- [x] Database Seeders (`IndicatorsSeeder`, `InstrumentsSeeder`, `TrajectoryTemplatesSeeder`)
- [x] Broadcast Events (`MatchOpponentJoined`, `MatchTurnReady`, `MatchTurnAdvanced`)

### Phase 2: Core Trading & Turn Engine
- [x] Trade Action Execution Engine (`ExecuteTradeAction` handling BUY, SELL, SHORT, COVER)
- [x] Turn Orchestrator & Resolution (`MatchService::advanceTurn`)
- [x] Volatility Budget Validator (`SubmitDrawnChartsRequest` enforcing $\text{CV} \ge 0.05$)
- [x] Technical Indicator Strategy Framework (`IndicatorStrategyInterface`, `IndicatorFactory`, strategies)
- [x] Technical Indicator Calculation Action & Security Gate (`CalculateIndicatorAction` with `403` handling)
- [x] Form Requests & Eloquent API Resources (`MatchResource`, `MatchPlayerResource`, `InstrumentResource`)

### Phase 3: Practice Mode & Trajectory Config
- [x] Single-Player Practice Mode Endpoint (`POST /api/matches/practice`)
- [x] Automated AI Curve Generation (Sine-wave baseline satisfying minimum CV)
- [x] Bot Turn Automation (`MatchService::lockTurn` auto-ready for AI player)
- [x] Trajectory Templates Storage & Seeder (`trajectory_templates` table and 10 templates)
- [x] Dynamic Volatility Config (`min_volatility` in `config/duels.php`, exported via `/api/config`)
- [x] Dedoc Scramble OpenAPI Documentation (`/docs/api`)

---

## 6. Documentation Guidelines & Scramble API Integration

> [!IMPORTANT]
> **Automated API Documentation via Dedoc Scramble:**
> This project uses **Dedoc Scramble** (`dedoc/scramble`) for zero-config, automated OpenAPI/Swagger documentation generated directly from native PHP 8 type hints, Form Requests, and Eloquent API Resources.

1. **Dedoc Scramble Setup & REST API Docs (`/docs/api`)**:
   - Scramble automatically generates an interactive OpenAPI UI served at `/docs/api`.
   - Request/response schemas are derived automatically from:
     - Form Request validation rules (`SubmitDrawnChartsRequest.php`, `ExecuteTradeRequest.php`).
     - Eloquent API Resources (`MatchResource.php`, `MatchPlayerResource.php`, `InstrumentResource.php`).
     - Native PHP 8 parameter and return type hints (`public function show(GameMatch $match): MatchResource`).

2. **Minimal & Essential Source Code Comments**:
   - Write source code comments **ONLY when strictly necessary** to explain non-obvious business math (e.g. Coefficient of Variation $\text{CV} = \sigma / \mu$ budget validation, Sharpe Ratio calculation) or complex turn state transitions.
   - Clean, expressive method and variable names carry primary clarity.

3. **Repository Real-Time & GKE Guides (`docs/`)**:
   - `docs/WEBSOCKET_EVENTS.md`: Real-time Reverb WebSocket channel specifications (`private-match.{match_id}`) and event payloads (`MatchTurnReady`, `MatchTurnAdvanced`).
   - `docs/DEPLOYMENT_GKE.md`: Kubernetes manifests, Helm charts, and GKE HPA scaling configs.

4. **Walkthrough Generation (`walkthrough.md`)**:
   - Generate or update the `walkthrough.md` artifact after completing implementation phases to summarize code additions, database migration results, and test verification output.

---

## 7. Verification Plan

### Automated Tests
- Backend Test Suite (`./vendor/bin/phpunit` or `php artisan test`):
  - `SubmitDrawnChartsRequestTest`: Verifies CV calculation rejects flatline drawings ($\text{CV} < 0.05$).
  - `IndicatorFactoryTest`: Verifies strategy resolution and error throwing on unregistered slugs.
  - `UserIndicatorTest`: Verifies `User::hasUnlockedIndicator` entitlement checks.
  - `MatchServiceTest`: Verifies turn advancement math, metric tracking, and Best 2-out-of-3 resolution logic.

### Manual Verification
- Inspect Dedoc Scramble interactive documentation at `/docs/api`.
- Verify WebSocket real-time event broadcasting (`MatchTurnReady`, `MatchTurnAdvanced`) via Laravel Reverb.
- Test practice match initialization and turn progression against AI bot opponent via `/api/matches/practice`.
