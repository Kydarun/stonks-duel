# Stonks Duel - Technical & Implementation Specification

This document details the complete architectural design, backend execution logic, design guidelines, and implementation plan for **Stonks Duel**.

---

## 1. Core Architecture & System Schema

**Stonks Duel** is built on a clean, focused domain schema for real-time competitive trading.

### The "Draw & Trade" Core Loop
* **Instrument Catalog (`instruments`)**: A catalog table containing base stock, crypto, forex, and commodity asset templates.
* **Match Initialization**: When matchmaking pairs two players, the system randomly selects **4 asset templates** from `instruments` and stores their UUIDs in a JSON array `instrument_ids` on the `matches` record.
* **Trajectory Drawing & Trading**: In the preparation phase, players draw 20-step price trajectory curves for these 4 selected assets. During match execution, Player A trades against the price curves drawn by Player B, and vice versa. All positions and transactions reference `instrument_id` directly.

### Database Schema (PostgreSQL)

```mermaid
erDiagram
    matches {
        uuid id PK
        enum status "MATCHMAKING, PREPARATION, TRADING, COMPLETED"
        jsonb instrument_ids "List of 4 selected instrument UUIDs"
        int current_turn
        int max_turns "Configurable max turns (default: 20)"
        int warmup_steps "Configurable historical lookback candles (default: 10)"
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

    matches ||--|{ match_players : contains
    match_players ||--|{ positions : holds
    match_players ||--|{ transactions : logs
    match_players }|--|{ instruments : trades
    user_indicators }|--|| indicators : unlocks
```

---

## 2. Gameplay Rules & Technical Guidelines

### A. Trajectory Volatility Budget (Anti-Flatline Validation)
To prevent players from drawing flat horizontal price lines (which would eliminate market movement and force guaranteed ties), the backend validates custom-drawn price arrays using the **Coefficient of Variation** (CV):

$$\text{CV} = \frac{\sigma}{\mu}$$

1. **Backend Validation Logic**: For each of the 4 drawn price trajectory arrays:
   - Calculate Mean ($\mu$) and Standard Deviation ($\sigma$).
   - Assert $\text{CV} \ge 0.05$ (requiring relative price volatility of at least 5%, configured via `DUELS_MIN_VOLATILITY` in `config/duels.php`).
   - If any chart fails, reject submission with error: `"The chart drawn is too flat. Inject more structural volatility."`

2. **Frontend Canvas Elastic Spring-Warping**:
   - *Trigger*: On `mouseup` or `touchend` events during drawing in `DuelPrep.jsx`, the canvas measures coordinate variance.
   - *Animation*: If coordinates fall below the volatility threshold, an elastic spring physics animation triggers. Flat line segments physically bend and bounce into a wavy, sinusoidal trajectory.
   - *UX Goal*: Provides immediate visual feedback that "flat markets are inherently unstable," ensuring submitted drawings always satisfy backend validation.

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

5. **Frontend UI State**:
   - The HUD settings menu renders unlocked indicators normally, while locked items display a padlock icon (`🔒`) and disabled state.

### C. Indicator Signals & Achievement Meme Triggers
* **Indicator Telemetry Alerts**:
  - `RSI > 70` (Overbought) $\rightarrow$ Alert: `"High probability of decline."`
  - `RSI < 30` (Oversold) $\rightarrow$ Alert: `"High probability of increase."`
  - Otherwise $\rightarrow$ Alert: `"Trajectory neutral."`

* **Achievement Event Triggers**:
  - **Diamond Hands 💎**: Position closed at a gain $\ge 25\%$ after holding for $\ge 8$ turns.
  - **Paper Hands 🧻**: Position closed at a loss ($< -10\%$) within 2 turns of opening.

---

## 3. Real-Time WebSocket Synchronization & Turn Engine

Turn advancement is synchronized in real time via **Laravel Reverb** WebSockets over channel `private-match.{match_id}`:

```mermaid
sequenceDiagram
    autonumber
    participant P1 as Player 1 (Client)
    participant WS as WebSocket (Reverb)
    participant BE as Backend (MatchService)
    participant P2 as Player 2 (Client)

    P1->>BE: Submit Turn Action (Buy/Sell/Lock)
    BE->>WS: Broadcast MatchTurnReady (Player 1)
    WS-->>P2: Show Ready Status Indicator
    P2->>BE: Submit Turn Action (Lock Turn)
    BE->>BE: Both Players Ready? Execute advanceTurn()
    BE->>BE: Update NAV, ROI, Max Drawdown & Sharpe
    BE->>WS: Broadcast MatchTurnAdvanced (Turn N+1)
    WS-->>P1: Update Telemetry & Board
    WS-->>P2: Update Telemetry & Board
```

### Turn Transition Mechanics
1. **Turn Lock**: Submitting a turn marks `match_players.is_turn_ready = true` and broadcasts `MatchTurnReady`.
2. **Turn Advancement**: When both players are locked, `MatchService::advanceTurn()` runs:
   - Evaluates each player's open positions using the price point at index `current_turn` from the opponent's drawn trajectory chart.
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

## 4. HUD & UI Component Architecture

The primary trading interface provides a clean, unified dashboard layout:

```text
+-----------------------------------------------------------------------+
|  STONKS DUEL MAIN GAME CANVAS                                         |
|                                                                       |
|  - Real-time Price Chart (`AssetChart.jsx`)                           |
|  - Technical Indicators Menu (Overlay toggles & lock status)          |
|  - Order Entry Panel (`OrderEntryForm.jsx` - Buy, Sell, Short, Cover) |
|  - Active Positions & Costs (`ActivePositionsTable.jsx`)               |
|                                                                       |
|  SIDEBAR / CONTEXT PANEL                                              |
|  - P2P Delta Scoreboard (Live ROI, Drawdown, Sharpe comparisons)      |
|  - Turn Ready Sync Toggle & Opponent Telemetry                        |
+-----------------------------------------------------------------------+
```

### Core Frontend Components
- **`AssetChart.jsx`**: Renders trajectory curves, candlestick chart layers, and technical indicator overlays (SMA, RSI, MACD, Bollinger Bands).
- **`OrderEntryForm.jsx`**: Handles order creation (Buy, Sell, Short, Cover), leverage settings, and trade allocation sliders.
- **`ActivePositionsTable.jsx`**: Displays current quantities, average execution costs, live unrealized ROI, and position closure controls.
- **`DuelContextSidebar.jsx`**: Renders split-screen player comparison grid (ROI, Drawdown, Sharpe deltas), turn ready indicators, and turn locking controls.

---

## 5. Implementation Roadmap

### Phase 1: Database Setup & Model Naming Refactor
- [ ] Schema & Migrations (`matches`, `instruments`, `match_players`, `positions`, `transactions`, `indicators`, `user_indicators`)
- [ ] Clean Eloquent Models (`Match`, `MatchPlayer`, `Position`, `Transaction`, `Instrument`, `Indicator`)
- [ ] Database Seeders (`IndicatorsSeeder`, `InstrumentsSeeder`)
- [ ] Broadcast Events (`MatchOpponentJoined`, `MatchTurnReady`, `MatchTurnAdvanced`)

### Phase 2: Core Trading & Turn Logic
- [ ] Trade Action Execution Engine (`ExecuteTradeAction`)
- [ ] Turn Orchestrator (`MatchService`)
- [ ] Volatility Budget Validator ($\text{CV} \ge 0.05$)
- [ ] Technical Indicator Framework (`IndicatorStrategyInterface`, strategies, `IndicatorFactory`)
- [ ] Perk Action & Endpoint (`CalculateIndicatorAction`, entitlement check, `403` response handling)
- [ ] Filament Admin Management (`MatchResource`, `InstrumentResource`, `IndicatorResource`)
- [ ] Form Requests & Eloquent API Resources

### Phase 3: React Matchmaking & Duel Interface
- [ ] HUD Components (`AssetChart.jsx`, `OrderEntryForm.jsx`, `ActivePositionsTable.jsx`)
- [ ] Matchmaking Lobby (`DuelLobby.jsx` with queue animations)
- [ ] Preparation Canvas (`DuelPrep.jsx` with 3-anchor handle drawing, cosine interpolation, elastic spring-warping, trend templates)
- [ ] Stonks Duel Trading View (`DuelBoard.jsx` with `DuelContextSidebar.jsx`)
- [ ] Route Guarding & HUD Perk Gating (`FEATURE_LIVE_DUEL_ENABLED`)
- [ ] Documentation & API Spec Sync

### Phase 4: Single-Player Practice Mode (AI Bot Engine)
- [ ] Database Migration (`is_ai` boolean flag on `match_players`)
- [ ] Practice Mode Endpoint (`POST /api/matches/practice`)
- [ ] Automated Bot Curve Generation (4 curves meeting CV budget)
- [ ] Bot Decision Engine (`AiOpponentService` with Trend Follower & Contrarian RSI personalities)
- [ ] Frontend Practice Actions ("Practice against AI" mode)

### Phase 5: Dynamic Trajectory Templates & Volatility Config
- [ ] Database & Model for Templates (`trajectory_templates` table & `TrajectoryTemplate` model)
- [ ] Templates Seeder (10 seeded trajectory templates meeting minimum CV variance)
- [ ] Dynamic Volatility Config (`min_volatility` in `config/duels.php`, exported via `/api/config`)
- [ ] REST API Integration (`GET /api/duel-templates`)
- [ ] Write PHPDoc & Update `docs/API_SPECIFICATION.md`

---

## 6. Documentation Guidelines & Scramble API Integration

> [!IMPORTANT]
> **Automated API Documentation via Dedoc Scramble:**
> This project uses **Dedoc Scramble** (`dedoc/scramble`) for zero-config, automated OpenAPI/Swagger documentation generated directly from native PHP 8 type hints, Form Requests, and Eloquent API Resources.

1. **Dedoc Scramble Setup & REST API Docs (`/docs/api`)**:
   - Install Scramble via Composer: `composer require dedoc/scramble`.
   - Scramble automatically generates an interactive OpenAPI UI served at `/docs/api`.
   - **No manual PHPDoc `@OA\` OpenAPI annotations required!** API request/response schemas are derived automatically from:
     - Form Request validation rules (`SubmitDrawnChartsRequest.php`, `ExecuteTradeRequest.php`).
     - Eloquent API Resources (`MatchResource.php`, `MatchPlayerResource.php`, `InstrumentResource.php`).
     - Native PHP 8 parameter and return type hints (`public function show(Match $match): MatchResource`).

2. **Minimal & Essential Source Code Comments**:
   - Write source code comments **ONLY when strictly necessary** to explain non-obvious business math (e.g. Coefficient of Variation $\text{CV} = \sigma / \mu$ budget validation, Sharpe Ratio calculation) or complex turn state transitions.
   - Avoid redundant or noisy comments that simply restate self-descriptive native PHP 8 code. Clean, expressive method and variable names should carry primary clarity.

3. **Repository Real-Time & GKE Guides (`docs/`)**:
   - Scramble handles REST APIs automatically. For WebSocket events and GKE deployment, maintain markdown guides:
     - `docs/WEBSOCKET_EVENTS.md`: Real-time Reverb WebSocket channel specifications (`private-match.{match_id}`) and event payloads (`MatchTurnReady`, `MatchTurnAdvanced`).
     - `docs/DEPLOYMENT_GKE.md`: Kubernetes manifests, Helm charts, and GKE HPA scaling configs.

4. **Walkthrough Generation (`walkthrough.md`)**:
   - Generate or update the `walkthrough.md` artifact after completing implementation phases to summarize code additions, database migration results, and test verification output.

---

## Verification Plan

### Automated Tests
- Backend Test Suite (`./vendor/bin/phpunit`):
  - `SubmitDrawnChartsRequestTest`: Verifies CV calculation rejects flatline drawings ($\text{CV} < 0.05$).
  - `IndicatorFactoryTest`: Verifies strategy resolution and error throwing on unregistered slugs.
  - `UserIndicatorTest`: Verifies `User::hasUnlockedIndicator` entitlement checks.
  - `MatchServiceTest`: Verifies turn advancement math, metric tracking, and Best 2-out-of-3 resolution logic.

### Manual Verification
- Verify elastic spring-warp animation on flat drawing release in `DuelPrep.jsx`.
- Inspect WebSocket real-time event broadcasting (`MatchTurnReady`, `MatchTurnAdvanced`) in browser developer tools.
- Test instant offline practice match initialization against AI bot opponent via `/api/matches/practice`.
