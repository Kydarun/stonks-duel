# Stonks Duel - Godot 4 Client Implementation Plan

## 1. Overview & Technical Specifications

* **Engine:** Godot 4.6+ (Mobile / Desktop)
* **Orientation:** Portrait ($9:16$ Base Viewport: $720 \times 1280$)
* **Rendering Method:** `canvas_items` stretch mode with `expand` aspect ratio
* **Default Texture Filter:** `Nearest` (enforces strict 16-bit pixel art without blur or mixels)
* **Design System:** Centralized Theme (`stonks_duel_pixel_theme.tres`) with modular 9-patch StyleBox textures
* **Architecture Pattern:** Decoupled scene composition; nodes signal UP, call DOWN.

---

## 2. Directory Layout (`client/`)

```text
client/
├── project.godot                   # Engine configuration, window settings, autoloads
├── assets/                         # Imported textures, fonts, stage art, and audio
│   ├── fonts/                      # PressStart2P-Regular.ttf, JetBrainsMono-Regular.ttf
│   ├── stages/                     # stage_basement_garage.png, stage_exchange_floor.png
│   └── ui/                         # panels, buttons, icons, avatars, colors
├── resources/
│   ├── themes/
│   │   └── stonks_duel_theme.tres  # Centralized UI theme resource
│   └── styles/                     # StyleBoxTexture resources for buttons and panels
├── scenes/
│   ├── autoloads/                  # Global singletons
│   │   ├── NetworkManager.gd
│   │   ├── ReverbClient.gd
│   │   ├── GameStateManager.gd
│   │   ├── MatchmakingManager.gd
│   │   └── ChiptuneAudioManager.gd
│   ├── components/                 # Reusable UI widgets
│   │   ├── ChartRenderer2D.tscn    # High-frequency 2D candlestick canvas
│   │   ├── TrajectoryCanvas.tscn   # 5-anchor curve drawing canvas
│   │   ├── AssetDock.tscn          # 4-asset chips container
│   │   ├── HeaderCurrencyBar.tscn  # Coin, gem, and settings bar
│   │   └── SteppedSlider.tscn      # 10% stepped capital allocation slider
│   └── views/                      # Core full-screen views (1:1 with wireframes)
│       ├── MainLobby.tscn          # Screen 1: Home lobby & navigation dock
│       ├── MatchmakingVS.tscn      # Screen 2: Pre-match confrontation & ready check
│       ├── DuelPrep.tscn           # Screen 3: 30s trajectory configuration
│       ├── DuelBoard.tscn          # Screen 4: 20-turn live trading duel
│       └── DuelResult.tscn         # Screen 5: Post-match resolution & scorecard
└── tests/                          # GUT unit and integration tests
```

---

## 3. Autoload Singletons Specification

1. **`NetworkManager.gd`**:
   - Manages HTTP REST API calls to the Laravel 12 backend (`/api/v1`).
   - Handles Sanctum bearer token authorization and response deserialization.
2. **`ReverbClient.gd`**:
   - WebSocket client conforming to Pusher v7 protocol connecting to Laravel Reverb.
   - Manages connection lifecycle, channel subscription (`match.{id}`, `presence-match.{id}`), and event emission.
3. **`GameStateManager.gd`**:
   - Tracks active match state machine (`IDLE`, `MATCHMAKING`, `PREP`, `IN_ROUND`, `RESULT`).
   - Stores current match data: player IDs, instrument catalog, starting cash, round telemetry.
4. **`MatchmakingManager.gd`**:
   - Coordinates match queue entry, cancellation, and matchmaking reveal triggers.
5. **`ChiptuneAudioManager.gd`**:
   - Central sound manager with retro arcade sound effects and stage chiptune loop routing.

---

## 4. Centralized Theme System (`stonks_duel_theme.tres`)

- **Default Font:** `PressStart2P-Regular.ttf` for labels, buttons, headers.
- **Monospace Font:** `JetBrainsMono-Regular.ttf` for prices, PnLs, multipliers, countdowns.
- **Button Styles (`StyleBoxTexture`):**
  - Green (`button_green.png` / `button_green_pressed.png`): Margin `6, 6, 6, 8`.
  - Red (`button_red.png` / `button_red_pressed.png`): Margin `6, 6, 6, 8`.
  - Gold (`button_gold.png` / `button_gold_pressed.png`): Margin `6, 6, 6, 8`.
  - Neutral (`button_neutral.png` / `button_neutral_pressed.png`): Margin `6, 6, 6, 8`.
- **Panel Styles (`StyleBoxTexture`):**
  - Cyan Panel (`card_panel_cyan.png`): Margin `6, 6, 6, 6`.
  - Magenta Panel (`card_panel_magenta.png`): Margin `6, 6, 6, 6`.
  - Neutral Panel (`card_panel_neutral.png`): Margin `6, 6, 6, 6`.
  - Header Dock (`panel_header_dock.png`): Margin `8, 8, 8, 8`.

---

## 5. Implementation Phases

1. **Phase 1: Project Initialization & Asset Staging**
   - Generate `client/project.godot` with portrait window resolution, nearest filtering, and autoload definitions.
   - Stage all assets into `client/assets/`.
2. **Phase 2: Theme & StyleBox Resources**
   - Create `.tres` theme and stylebox resources mapping all 9-patch assets.
3. **Phase 3: Autoload Core Infrastructure**
   - Implement `NetworkManager.gd`, `ReverbClient.gd`, and `GameStateManager.gd`.
4. **Phase 4: Reusable Chart & Drawing Components**
   - Implement `ChartRenderer2D` with candlestick rendering.
   - Implement `TrajectoryCanvas` with 5 draggable anchors and $\text{CV} \ge 0.05$ budget calculation.
5. **Phase 5: Wireframe Scenes Assembly (1:1 Matching)**
   - Screen 1: `MainLobby.tscn`
   - Screen 2: `MatchmakingVS.tscn`
   - Screen 3: `DuelPrep.tscn`
   - Screen 4: `DuelBoard.tscn`
   - Screen 5: `DuelResult.tscn`
6. **Phase 6: Verification & Validation**
   - Run headless tests with `/Applications/Godot.app/Contents/MacOS/Godot --headless`.
