# Stonks Duel - AI Agent Guidelines & Architecture Rules

This document governs the coding standards, architectural rules, deployment conventions, and mandatory workflow directives for any AI coding agent working on **Stonks Duel**.

---

## 1. Mandatory Pre-Implementation Requirement

Before writing code, modifying schemas, or creating scenes, agents **MUST** read and adhere to the project specifications:
- [implementation_plan.md](file:///Users/ken/Documents/Freelance/stonks-duel/implementation_plan.md) — Backend REST API, PostgreSQL Schema, Laravel Sanctum Auth, Laravel Reverb WebSockets, and Volatility Budget Validation.
- [docs/GAME_DESIGN_DOCUMENT.md](file:///Users/ken/Documents/Freelance/stonks-duel/docs/GAME_DESIGN_DOCUMENT.md) — Game Design Document (GDD), core loops, win conditions, and progression.
- [docs/ART_BIBLE_AND_STYLE_GUIDE.md](file:///Users/ken/Documents/Freelance/stonks-duel/docs/ART_BIBLE_AND_STYLE_GUIDE.md) — Art Bible, 16-bit pixel scaling, color palette hierarchy, and arena stage art.
- [backend/README.md](file:///Users/ken/Documents/Freelance/stonks-duel/backend/README.md) — Backend setup, auth flows, Filament 5 admin panel, and Docker deployment.
- [client/README.md](file:///Users/ken/Documents/Freelance/stonks-duel/client/README.md) — Godot 4.6 client structure, runtime config, Web loading shell, and verification scripts.

---

## 2. Backend Software Engineering Best Practices (Laravel 13 / PHP 8.4)

1. **4-Layer Architecture**:
   - **Presentation**: Light Controllers (`MatchController.php`, `AuthController.php`, `UserController.php`) and Eloquent API Resources (`MatchResource.php`, `UserResource.php`, `ConfigResource.php`).
   - **Validation**: Form Requests (`SubmitDrawnChartsRequest.php`, `ExecuteTradeRequest.php`, `RegisterRequest.php`, `LoginRequest.php`, `GoogleAuthRequest.php`, `UpdateProfileRequest.php`).
   - **Domain / Service**: Single-purpose Actions (`ExecuteTradeAction.php`, `CalculateIndicatorAction.php`) and Stateless Services (`MatchService.php`, `MatchmakingService.php`, `IndicatorFactory.php`).
   - **Data Layer**: Eloquent Models (`GameMatch`, `MatchPlayer`, `Instrument`, `Position`, `Transaction`, `TrajectoryTemplate`, `Indicator`, `User`, `UserIndicator`).

2. **SOLID Principles**:
   - **Single Responsibility**: Every action class does exactly one task.
   - **Open/Closed**: Use Strategy pattern (`IndicatorStrategyInterface`) so new technical indicators can be added without modifying existing strategies.

3. **Strict Native PHP 8 Typing**:
   - Always declare strict parameter types and return types (`public function show(GameMatch $match): MatchResource`).

4. **UUID Primary Keys & Sanctum Authentication**:
   - All core models (`users`, `matches`, `instruments`, etc.) use UUID primary keys.
   - `personal_access_tokens` uses `uuidMorphs('tokenable')`.
   - Every protected API route uses `auth:sanctum` Bearer tokens, including guests provisioned via `POST /api/auth/guest`.
   - Registering with email (`POST /api/auth/register`) or signing in with Google (`POST /api/auth/google`) while holding a guest Bearer token upgrades the existing guest row in place (`is_guest = false`), preserving UUID, wallet, trophies, and match history.
   - New non-admin users always start with `coins: 0`, `gems: 0`, `trophies: 0`, `level: 1`, and `xp: 0`. Only `admin@kydarun.com` is seeded with starting currency, trophies, and level `4`.

5. **Filament 5 Compatibility**:
   - `App\Models\User` implements `Filament\Models\Contracts\FilamentUser` (`canAccessPanel()` allows `admin@kydarun.com`).
   - Use Filament 5 APIs: `Filament\Actions\EditAction` / `DeleteAction` inside `->recordActions([...])`, `->weight('bold')` (not `->bold()`), and `TextColumn::make(...)->badge()->color(...)` (not `BadgeColumn`).

6. **Reverse Proxy & HTTPS**:
   - `backend/bootstrap/app.php` configures `$middleware->trustProxies(at: '*');` and `backend/docker/nginx.conf` forwards `HTTP_X_FORWARDED_PROTO` to PHP-FPM so Laravel and Filament always generate `https://` asset URLs behind `nginx-proxy`.

7. **Automated API Docs via Dedoc Scramble**:
   - Use `dedoc/scramble` for OpenAPI documentation at `/docs/api`. Do **NOT** write verbose `@OA\` Swagger PHPDoc annotations.

8. **Minimal & Essential Source Code Comments**:
   - Avoid comments in source code except when strictly necessary to explain non-obvious math (e.g. Coefficient of Variation $\text{CV} = \sigma / \mu$ budget validation, Sharpe Ratio equations).

---

## 3. Godot 4.6 Client Engineering Rules (`client/`)

1. **Resolution & Pixel Integrity**:
   - Base viewport is `768 × 1376` portrait (`canvas_items`, `keep_width`, `Nearest` texture filter).
   - Keep `client/export_presets.cfg` tracked in git (`!client/export_presets.cfg` in `.gitignore`) so CI Web exports succeed.
   - Keep `*.import` files out of `client/.dockerignore` so custom font and `Nearest` filter settings persist in Docker builds.

2. **Hybrid API & Runtime Configuration**:
   - `NetworkManager.gd` resolves `API_URL` and `REVERB_WS_URL` at runtime from `window.location.origin + "/config.json?t=..."` on Web exports (never relative `"config.json"`, which Godot's `HTTPRequest` rejects), or from OS environment variables on Desktop.
   - All views communicate with the live Laravel API when reachable and fall back cleanly to local simulation when offline.

3. **GDScript 4 Pitfalls to Avoid**:
   - **Lambda primitive capture:** primitive locals (`String`, `int`, `float`, `bool`) are captured by value in GDScript 4 lambdas. Store mutable UI selection state (such as `_selected_avatar`) on class fields.
   - **Strict typing on `InputEvent`:** explicitly type derived values (`var dx: float = event.position.x - _drag_start_x`) instead of using `:=`.
   - **`TextureRect` sizing:** set `expand_mode = TextureRect.EXPAND_IGNORE_SIZE` before assigning `texture`, and use `clip_contents = true` on avatar frames.

4. **Real-Time & Polling Sync**:
   - `MatchmakingVS.gd`, `DuelPrep.gd`, and `DuelBoard.gd` poll `GET /api/matches/{id}` in Ranked PvP when waiting for the opponent to ready up, lock charts, or lock a turn.
   - `GameStateManager.apply_match_payload()` always hydrates opponent `drawn_charts` and advances candles, `price`, `prev_price`, `change_pct`, and unrealized `pnl` to `warmup_steps + current_turn - 1`.

---

## 4. Verification & Deployment Requirements

- **Backend Tests**: Run PHPUnit (`./vendor/bin/phpunit`) in `backend/` before declaring backend tasks complete.
- **Client Verification**:
  - Run `/Applications/Godot.app/Contents/MacOS/Godot --headless --path ./client --script res://tools/verify_game_flow.gd` to verify CV math, trade execution (including full `SELL`/`COVER` close resetting `pnl` to `0`), 20-turn resolution, and scorecard calculation.
  - Run `/Applications/Godot.app/Contents/MacOS/Godot --path ./client --script res://tools/capture_screenshots.gd` to compile and render all 5 screens with zero script/render errors when changing UI layouts.
- **CI/CD Images**:
  - `.github/workflows/deploy-backend.yml` builds and pushes `ghcr.io/kydarun/stonks-duel-backend:latest` (self-contained container running `nginx` on `8000`, `php-fpm` on `9000`, `reverb:start` on `8080`, and `queue:work` via Supervisor).
  - `.github/workflows/deploy-frontend.yml` builds and pushes `ghcr.io/kydarun/stonks-duel-frontend:latest` (Godot `4.6.3` single-threaded Web export with custom `custom_shell.html` + `loading_splash.webp` + `gzip -k -9` pre-compression), waits `60s` for Watchtower, and purges Cloudflare edge cache when `CLOUDFLARE_ZONE_ID` and `CLOUDFLARE_API_TOKEN` are configured.
- **Walkthrough Updates**: Update [docs/walkthrough.md](file:///Users/ken/Documents/Freelance/stonks-duel/docs/walkthrough.md) after major implementation phases.
- **Game Versioning**: `client/project.godot` (`config/version`) is the single source of truth displayed on both the Web loading screen (injected by `client/Dockerfile` into `custom_shell.html`) and the Settings modal. Starting at `0.0.1`, **increment the patch version before every push to `master`** unless the user explicitly asks for a major or minor version bump.
