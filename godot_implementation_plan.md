# Stonks Duel - Godot 4 Client & Game Development Specification

This document details the complete client-side architecture, 16-bit retro arcade visual system, pixel art asset pipeline, matchmaking UI, animation design, networking integration, and game development lifecycle for **Stonks Duel** built with **Godot 4**.

---

## 1. Overview & Technology Stack Matrix

| Layer / Subsystem | Technology / Engine Component | Description |
| :--- | :--- | :--- |
| **Game Engine** | **Godot 4.2+ (2D Engine)** | Primary client engine for UI rendering, 2D pixel physics, and visual effects |
| **Visual Aesthetic** | **16-Bit Retro Wall Street Arcade** | Combines nostalgic pixel art avatars & LED tickers with authentic financial chart rendering |
| **Matchmaking System** | REST Queue API + Reverb WebSockets | Ranked PvP queue, instant AI practice match, and private room codes |
| **Scripting Language** | **GDScript** (or C#) | High-performance, concise scripting for UI control nodes and 2D canvas |
| **Target Build Platforms** | **Web (HTML5 / WebAssembly)**, macOS, Windows, iOS, Android | Multi-platform deployment from a single Godot codebase |
| **Backend REST API** | Laravel 12 API | Handles match initialization, authentication, matchmaking queues, and templates |
| **Real-Time Sync** | Laravel Reverb (Pusher WS Protocol) | Managed via Godot `WebSocketPeer` over channel `private-match.{match_id}` |
| **Shaders & Retro VFX** | Godot `.gdshader` & `CPUParticles2D` | CRT scanline shader, pixel line glow, 16-bit coin burst particle explosions |
| **Audio Subsystem** | Godot `AudioServer` | 16-bit Chiptune SFX and dynamic arcade soundtrack |
| **Testing Framework** | **GUT (Godot Unit Testing)** | Automated unit tests for GDScript math, curve interpolation, and network parsing |

---

## 2. Godot Project Architecture & Directory Structure

The project follows a modular, scene-driven architecture:

```text
res://
  ├── autoload/                         # Global Manager Singletons
  │   ├── NetworkManager.gd             # REST HTTP API Client & JWT Auth Storage
  │   ├── ReverbClient.gd               # WebSocket Listener & Event Dispatcher
  │   ├── MatchmakingManager.gd         # Queue state machine & room code manager
  │   ├── GameStateManager.gd           # Active match state, player profiles, telemetry
  │   └── ChiptuneAudioManager.gd       # 16-bit SFX & dynamic soundtrack manager
  ├── scenes/                           # UI & Game Stage Scenes
  │   ├── Main/
  │   │   └── MainApp.tscn              # Root scene managing screen transitions
  │   ├── Lobby/
  │   │   ├── DuelLobby.tscn            # Main matchmaking lobby & mode selector
  │   │   ├── MatchmakingQueueModal.tscn# Searching queue radar & LED ticker
  │   │   ├── MatchFoundVSModal.tscn    # 16-bit VS screen reveal countdown
  │   │   └── PrivateRoomModal.tscn     # 4-character room code generator/joiner
  │   ├── Prep/
  │   │   ├── DuelPrep.tscn             # Chart drawing stage container
  │   │   ├── DrawingCanvas2D.tscn      # Interactive Line2D chart canvas
  │   │   ├── PixelHandleControl2D.tscn # Draggable 16-bit handle cursor
  │   │   └── TemplateTrayUI.tscn       # Trend template selection tray
  │   └── Board/
  │       ├── DuelBoard.tscn            # Primary 20-turn trading match stage
  │       ├── ChartRenderer2D.tscn      # Authentic 2D price chart & overlay renderer
  │       ├── OrderPanelUI.tscn         # Long/Short action buttons & leverage sliders
  │       ├── ActiveHoldingsUI.tscn     # Position table & closure triggers
  │       ├── PixelAvatarDisplay.tscn   # Animated AI/Opponent pixel art avatar
  │       ├── DuelSidebarUI.tscn        # P2P delta comparison scoreboard
  │       └── MatchReportModal.tscn     # End-of-match victory/defeat modal
  ├── scripts/                          # Reusable Helper Logic
  │   ├── math/
  │   │   ├── VolatilityCalculator.gd   # Coefficient of Variation (CV) validator
  │   │   └── CosineInterpolator.gd     # Generates (warmup_steps + max_turns) points from handles
  │   ├── anim/
  │   │   ├── SpringWarpAnimator.gd     # Elastic spring physics Tween script
  │   │   └── BotAvatarAnimation.gd     # State machine for pixel avatar expressions
  │   └── strategies/
  │       ├── IndicatorSma.gd           # Client-side SMA preview calculation
  │       └── IndicatorRsi.gd           # Client-side RSI preview calculation
  ├── assets/                           # Media & Visual Catalog
  │   ├── sprites/                      # 16-Bit Pixel Art Spritesheets
  │   │   ├── avatars/                  # Bull, Bear, Diamond Hands, Paper Hands characters
  │   │   ├── icons/                    # Asset type pixel icons (Stock 📈, Crypto ⚡, etc.)
  │   │   ├── badges/                   # Pixel rank badges (Bronze to Master)
  │   │   ├── meme_stickers/            # Diamond Hands 💎 & Paper Hands 🧻 sprites
  │   │   └── ui_atlas.png              # 16-bit UI buttons, frames, & LED meters
  │   ├── fonts/
  │   │   ├── PressStart2P-Regular.ttf  # Retro 16-bit arcade title font
  │   │   └── JetBrainsMono-Regular.ttf # Crisp monospace font for financial numbers
  │   ├── shaders/
  │   │   ├── crt_terminal.gdshader     # Retro CRT monitor scanline & curve effect
  │   │   └── chart_neon_glow.gdshader  # Glowing line shader with gradient fill
  │   └── audio/
  │       ├── sfx/                      # Chiptune UI clicks, draw pops, trade chimes
  │       └── bgm/                      # 16-bit synthwave arcade soundtrack
  └── themes/
      └── stonks_duel_pixel_theme.tres  # Pixel Art UI Theme Resource
```

---

## 3. Matchmaking System & Flow Architecture

```mermaid
stateDiagram-v2
    [*] --> LOBBY_IDLE : Launch Game
    LOBBY_IDLE --> SEARCHING_QUEUE : Click "Find Ranked Match"
    LOBBY_IDLE --> PRACTICE_INIT : Click "Practice vs AI"
    LOBBY_IDLE --> ROOM_CODE_WAIT : Click "Create Private Room"
    
    SEARCHING_QUEUE --> LOBBY_IDLE : Click "Cancel Search"
    SEARCHING_QUEUE --> MATCH_FOUND : Opponent Joined (WebSocket Broadcast)
    PRACTICE_INIT --> MATCH_FOUND : AI Bot Assigned
    ROOM_CODE_WAIT --> MATCH_FOUND : Friend Joins Code
    
    MATCH_FOUND --> PREPARATION_STAGE : 5s VS Countdown Ends
    PREPARATION_STAGE --> TRADING_BOARD : Submit 4 Drawn Charts
```

### A. Matchmaking Game Modes
1. **Ranked PvP Queue**: Searches for online opponents within similar trophy ratings.
2. **Practice vs AI Bot**: Instantly bypasses queue server waits and matches against a chosen AI personality (*Bully the Bull* or *Bearly Solvent*).
3. **Private Room (4-Letter Code)**: Generates a 4-character room code (e.g., `BULL`) for friendly 1v1 duels.

### B. Matchmaking UI Components

#### 1. Main Lobby Dashboard (`DuelLobby.tscn`)
* **Player Profile Frame**: Shows player avatar, username, current competitive Rank Badge (e.g. Gold III), trophy count ($1,450\text{ Trophies}$), and win rate ($68\%$).
* **Game Mode Buttons**:
  - `[ 🔥 FIND RANKED MATCH ]` — Electric Blue primary button.
  - `[ 🤖 PRACTICE VS AI ]` — Emerald Green button.
  - `[ 🔑 PRIVATE ROOM ]` — Amber Gold button.

#### 2. Searching Queue Radar Modal (`MatchmakingQueueModal.tscn`)
* Appears as a floating overlay when searching for a match.
* **Animated Pixel Radar**: A 16-bit rotating radar sprite sweeping across a stock chart grid.
* **Scrolling LED Marquee**: Text ticker scrolling `"SEARCHING FOR WORTHY OPPONENT..."`.
* **Telemetry Counters**:
  - `Elapsed Time`: Monospace timer counter (`00:14`).
  - `Estimated Wait`: `~00:10`.
* **Cancel Button**: `[ ✖ CANCEL SEARCH ]` button that sends a dequeue request to backend.

#### 3. Match Found VS Reveal Screen (`MatchFoundVSModal.tscn`)

```text
+-----------------------------------------------------------------------+
|  [ MATCH FOUND! ]                                                     |
|                                                                       |
|  +-----------------------+     [ VS ]     +-----------------------+  |
|  | PLAYER 1 (YOU)        |    (Pulsing    | PLAYER 2 (OPPONENT)   |  |
|  | Avatar: Pixel Bull    |     Neon)      | Avatar: Pixel Bear    |  |
|  | Rank: Gold III        |                | Rank: Gold II         |  |
|  | Trophies: 1450 🏆     |                | Trophies: 1410 🏆     |  |
|  +-----------------------+                +-----------------------+  |
|                                                                       |
|                     DRAWING PREPARATION IN: [ 5 ]                     |
+-----------------------------------------------------------------------+
```

* **Visual Juiciness**:
  - Plays an explosive 16-bit fanfare (`sfx_match_found.wav`).
  - Player cards slam into position from left and right with screen-shake.
  - Central `[ VS ]` badge pulses with a neon ring.
  - A 5-second countdown timer transitions automatically to `DuelPrep.tscn`.

---

## 4. Visual Design, UI/UX & Artwork Specifications

### A. Aesthetic Concept: "16-Bit Wall Street Arcade"
* **Target Audience Alignment**: Combines approachable, nostalgic arcade visuals (for beginners) with authentic, precise financial charting (for veteran traders).
* **Frame & Overlay Design**: UI containers feature pixel-art border frames, LED price counters, and an optional **CRT Scanline Filter** toggle.

### B. Color Palette & UI Theme Tokens (`stonks_duel_pixel_theme.tres`)

| Color Token | Hex Code | Visual Application |
| :--- | :---: | :--- |
| **Arcade Dark Void** | `#080A10` | Deep CRT background behind charts |
| **Terminal Slate** | `#121622` | Retro container panel background |
| **16-Bit Bullish Emerald** | `#00E676` | Long order buttons, positive ROI, upward trend line |
| **16-Bit Bearish Crimson** | `#FF1744` | Short order buttons, negative ROI, downward trend line |
| **Arcade Amber Ticker** | `#FFD54F` | Ticker text, price numbers, active selections |
| **Trophy Gold** | `#FFC107` | Ranking points, leaderboard highlights, victory badges |
| **Telemetry Blue** | `#00E5FF` | Technical indicators, SMA/RSI lines, Sharpe ratio |

### C. Typography System
* **Retro Headers & Labels**: *Press Start 2P* or *Silkscreen* — 16-bit pixel font used for game titles, button text, rank labels, and victory announcements.
* **Authentic Financial Telemetry**: *JetBrains Mono* — Clean monospaced font used for real-time price charts, ROI percentages, cash balances, and order quantities so numbers **never jitter** during updates.

---

## 5. Pixel Art Character & Sprite Catalog

### A. Character Mascots & AI Personalities

```text
  [Bully the Bull]        [Bearly Solvent]       [Diamond Hands Dave]     [Paper Hands Pete]
   Aggressive Trend       Contrarian Short        HODL Master Avatar      Panic Seller Avatar
  (Sunglasses & Suit)    (Goggles & Coffee)       (Glowing Diamonds)      (Toilet Paper Band)
```

1. **Bully the Bull (Trend Follower AI)**:
   - *Idle*: Chews bubblegum, confident pixel animation.
   - *Win Reaction*: Adjusts sunglasses with a smug pixel smile.
   - *Loss Reaction*: Snorts pixel steam from nostrils.
2. **Bearly Solvent (Contrarian RSI AI)**:
   - *Idle*: Takes sips from a steaming pixel coffee mug.
   - *Win Reaction*: Gives a thumbs-up while checking chart goggles.
   - *Loss Reaction*: Coffee mug spills, sweat drop animation.
3. **Diamond Hands Dave (Player Avatar Option)**:
   - *Special Trigger*: Hands ignite into sparkling pixel diamonds when holding a position $\ge 8$ turns with $\ge 25\%$ profit.
4. **Paper Hands Pete (Player Avatar Option)**:
   - *Special Trigger*: Unrolls toilet paper scroll when panic-closing a position at a loss ($< -10\%$) within 2 turns.

### B. Pixel Sprite Asset Directory

```text
res://assets/sprites/
  ├── avatars/
  │   ├── bull_anim_sheet.png      # 64x64 frame grid (Idle, Win, Loss, Trade)
  │   ├── bear_anim_sheet.png      # 64x64 frame grid
  │   ├── diamond_hands_sheet.png  # 64x64 frame grid
  │   └── paper_hands_sheet.png    # 64x64 frame grid
  ├── icons/
  │   ├── icon_stock.png           # 32x32 pixel stock equity chart icon 📈
  │   ├── icon_crypto.png          # 32x32 pixel crypto lightning bolt ⚡
  │   ├── icon_forex.png           # 32x32 pixel currency exchange symbol 💱
  │   └── icon_commodity.png       # 32x32 pixel gold bar / commodity 🧈
  ├── badges/
  │   ├── badge_bronze.png         # 32x32 pixel bronze shield
  │   ├── badge_silver.png         # 32x32 pixel silver shield
  │   ├── badge_gold.png           # 32x32 pixel gold shield with sparkles
  │   ├── badge_diamond.png        # 32x32 pixel glowing diamond badge
  │   └── badge_master.png         # 32x32 pixel crown master badge
  └── meme_stickers/
      ├── sticker_diamond_hands.png# 48x48 pixel meme sticker popup
      ├── sticker_paper_hands.png  # 48x48 pixel meme sticker popup
      └── sticker_to_the_moon.png  # 48x48 pixel rocket ship sticker 🚀
```

---

## 6. Animation Design & Micro-Interactions

### A. Drawing Canvas & Flatline Spring Warping
* **Pixel Cursor Dragging**: 16-bit glove cursor scales up (`1.0` $\rightarrow$ `1.25`) with a pixel highlight when dragging price curve handles.
* **Elastic Spring Physics (`SpringWarpAnimator.gd`)**:
  - If a drawn chart violates the volatility budget ($\text{CV} < 0.05$), Godot's `Tween` morphs flat points into undulating sine wave curves (`Tween.TRANS_ELASTIC`, `Tween.EASE_OUT`).
  - Triggers a chiptune rubber-band sound effect (`sfx_elastic_warp.wav`) and a subtle pixel screen shake.

### B. Trade Execution & Turn Synchronization
* **Order Flash Feedback**:
  - Submitting a **BUY (Long)** order triggers a green pixel border flash and upward floating `$ +BUY` particle numbers.
  - Submitting a **SHORT** order triggers a red pixel border flash and downward floating `$ -SHORT` particle numbers.
* **Opponent Ready Indicator**: Opponent pixel ready checkmark pops in with scale bounce (`0.7` $\rightarrow$ `1.2` $\rightarrow$ `1.0`) and chiptune ping.

### C. Victory Celebrations & CRT Shaders
* **Match Victory**: `CPUParticles2D` node triggers a 16-bit pixel coin & diamond burst spilling across the screen accompanied by a victory fanfare sound.
* **Retro CRT Shader (`crt_terminal.gdshader`)**:
  ```glsl
  shader_type canvas_item;
  uniform float scanline_count : hint_range(100.0, 800.0) = 400.0;
  uniform float scanline_opacity : hint_range(0.0, 0.5) = 0.15;

  void fragment() {
      vec4 col = texture(TEXTURE, UV);
      float scanline = sin(UV.y * scanline_count * 3.14159) * scanline_opacity;
      COLOR = vec4(col.rgb - scanline, col.a);
  }
  ```

---

## 7. Core Gameplay Systems & Engine Architecture

```mermaid
graph TD
    A[Player Enters Lobby DuelLobby.tscn] --> B{Select Mode}
    B -- Ranked Match --> C[Open MatchmakingQueueModal.tscn]
    B -- Practice vs AI --> D[Call POST /api/matches/practice]
    C --> E[Reverb WS Receives MatchOpponentJoined]
    D --> E
    E --> F[Show MatchFoundVSModal.tscn 5s Reveal Screen]
    F --> G[Transition to Preparation Stage DuelPrep.tscn]
    G --> H[Draw 4 Trajectories & Submit]
    H --> I[Transition to Trading Stage DuelBoard.tscn]
    I --> J[Execute Orders & Advance 20 Turns]
    J --> K[Best 2-out-of-3 Match Resolution]
    K --> L[16-Bit Coin Explosion & Rank Trophies]
```

---

## 8. Networking & Protocol Adapter Layer

### A. Matchmaking & REST API Client (`NetworkManager.gd`)
```gdscript
extends Node

const BASE_URL = "http://localhost:8000/api"
var auth_token: String = ""

func enter_matchmaking_queue() -> void:
    var http = HTTPRequest.new()
    add_child(http)
    http.request_completed.connect(_on_queue_response.bind(http))
    var headers = ["Content-Type: application/json", "Authorization: Bearer " + auth_token]
    http.request(BASE_URL + "/matches/queue", headers, HTTPClient.METHOD_POST)

func leave_matchmaking_queue() -> void:
    var http = HTTPRequest.new()
    add_child(http)
    var headers = ["Content-Type: application/json", "Authorization: Bearer " + auth_token]
    http.request(BASE_URL + "/matches/dequeue", headers, HTTPClient.METHOD_POST)

func create_practice_match() -> void:
    var http = HTTPRequest.new()
    add_child(http)
    http.request_completed.connect(_on_practice_match_response.bind(http))
    var headers = ["Content-Type: application/json", "Authorization: Bearer " + auth_token]
    http.request(BASE_URL + "/matches/practice", headers, HTTPClient.METHOD_POST)

func _on_practice_match_response(result, response_code, headers, body, http_node):
    http_node.queue_free()
    if response_code == 200:
        var json = JSON.parse_string(body.get_string_from_utf8())
        GameStateManager.setup_match(json.data)
        MatchmakingManager.trigger_match_found(json.data)
```

### B. Real-Time WebSocket Listener (`ReverbClient.gd`)
```gdscript
extends Node

var ws: WebSocketPeer = WebSocketPeer.new()
signal match_opponent_joined(match_data)
signal match_turn_ready(player_id)
signal match_turn_advanced(match_data)

func _process(_delta):
    ws.poll()
    if ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
        while ws.get_available_packet_count():
            var packet = ws.get_packet()
            _handle_event(packet.get_string_from_utf8())

func _handle_event(json_string: String) -> void:
    var data = JSON.parse_string(json_string)
    if data.has("event"):
        match data.event:
            "MatchOpponentJoined":
                match_opponent_joined.emit(data.data)
            "MatchTurnReady":
                match_turn_ready.emit(data.data.player_id)
            "MatchTurnAdvanced":
                match_turn_advanced.emit(data.data)
```

---

## 9. Audio Architecture & 16-Bit Sound Design

### SFX Audio Catalog (`res://assets/audio/sfx/`)
* `sfx_matchmaking_queue.wav`: Ambient chiptune radar ping.
* `sfx_match_found.wav`: Explosive 16-bit match alert fanfare.
* `sfx_draw_pop.wav`: 16-bit pop sound when moving drawing handle controls.
* `sfx_elastic_warp.wav`: Chiptune twang when flatline spring animation triggers.
* `sfx_trade_buy.wav`: Upward 16-bit chime when submitting a Long order.
* `sfx_trade_short.wav`: Downward retro swoosh when submitting a Short order.
* `sfx_turn_ready.wav`: Clean checkmark chime when locking a turn.
* `sfx_victory_fanfare.wav`: 16-bit arcade fanfare on winning Best 2-out-of-3.

---

## 10. Game Development Lifecycle & Implementation Roadmap

```mermaid
gantt
    title Stonks Duel - Godot 4 Client Development Timeline
    dateFormat  YYYY-MM-DD
    section Phase 1: Pre-Production
    Godot Project Setup & Pixel Theme      :p1, 2026-08-04, 3d
    Autoload Singletons & Scene Router     :p1_2, after p1, 2d
    section Phase 2: Matchmaking UI
    DuelLobby & Profile Dashboard        :p2_m1, after p1_2, 3d
    Queue Modal Radar & MatchFound VS Modal:p2_m2, after p2_m1, 3d
    section Phase 3: Core Mechanics
    2D Drawing Canvas & Cosine Math      :p2, after p2_m2, 4d
    Elastic Spring Warping Physics       :p2_2, after p2, 3d
    section Phase 4: Trading HUD UI
    ChartRenderer2D Node & Overlays     :p3, after p2_2, 4d
    Order Entry Panel & Holdings Table   :p3_2, after p3, 3d
    section Phase 5: Networking & AI
    REST API & Reverb WebSocket Sync     :p4, after p3_2, 4d
    AI Bot Practice Mode Controls        :p5, after p4, 2d
    section Phase 6: Pixel Art & VFX
    Pixel Avatars & Animation States     :p6, after p5, 4d
    CRT Shader, Coin Particles & SFX     :p6_2, after p6, 4d
    section Phase 7: Export & QA
    Web (HTML5/Wasm) Build Pipeline      :p7, after p6_2, 3d
    GUT Unit Testing & Manual QA         :p7_2, after p7, 3d
```

### Phase 1: Pre-Production & Godot Project Setup
- [ ] Initialize Godot 4.2+ project in `/Users/ken/Documents/Freelance/stonks-duel/client`.
- [ ] Configure `project.godot` settings (Viewport: $1280 \times 720$, Stretch: `canvas_items`, Texture Filter: `Nearest`).
- [ ] Create directory structure (`autoload/`, `scenes/`, `scripts/`, `assets/`, `themes/`).
- [ ] Build `stonks_duel_pixel_theme.tres` with pixel frames and fonts.
- [ ] Set up `MainApp.tscn` root scene.

### Phase 2: Matchmaking & Lobby UI Development
- [ ] Implement `DuelLobby.tscn` dashboard (Player profile, rank badge, mode buttons).
- [ ] Implement `MatchmakingQueueModal.tscn` with pixel radar animation & LED text ticker.
- [ ] Implement `MatchFoundVSModal.tscn` with 16-bit VS layout, player cards, and 5s countdown timer.
- [ ] Implement `PrivateRoomModal.tscn` for 4-character room code entry/generation.
- [ ] Write `MatchmakingManager.gd` queue state machine.

### Phase 3: Core 2D Drawing Canvas & Spring Physics Engine
- [ ] Implement `DrawingCanvas2D.tscn` with `Line2D` and neon glow shader.
- [ ] Implement `PixelHandleControl2D.tscn` with drag handling (`_gui_input`).
- [ ] Write `CosineInterpolator.gd` to compute 20 discrete curve points.
- [ ] Write `VolatilityCalculator.gd` for Coefficient of Variation ($\text{CV} \ge 0.05$) budget checking.
- [ ] Build `SpringWarpAnimator.gd` with `Tween` elastic spring dampening on flatline rejection.
- [ ] Create `TemplateTrayUI.tscn` to load trend templates.

### Phase 4: Trading HUD UI & Technical Overlays
- [ ] Implement `ChartRenderer2D.tscn` with authentic price chart renderer and monospace typography.
- [ ] Build technical indicator overlays (`IndicatorSma.gd`, `IndicatorRsi.gd`).
- [ ] Implement `OrderPanelUI.tscn` (Long/Short buttons, leverage slider, order triggers).
- [ ] Implement `ActiveHoldingsUI.tscn` (Positions list, average cost, close triggers).
- [ ] Implement `DuelSidebarUI.tscn` (P2P ROI, Drawdown, Sharpe scoreboards).

### Phase 5: Networking & AI Practice Mode Integration
- [ ] Write `NetworkManager.gd` Autoload for REST API calls (`HTTPRequest`).
- [ ] Handle JWT token storage and authenticated request headers.
- [ ] Write `ReverbClient.gd` Autoload using `WebSocketPeer`.
- [ ] Connect `MatchOpponentJoined`, `MatchTurnReady`, and `MatchTurnAdvanced` signal dispatches.
- [ ] Wire AI Practice Mode triggers (`POST /api/matches/practice`).

### Phase 6: Pixel Art Characters, Avatars & VFX Polish
- [ ] Import 16-bit avatar sprite sheets (`bull_anim_sheet.png`, `bear_anim_sheet.png`, `diamond_hands_sheet.png`, `paper_hands_sheet.png`).
- [ ] Implement `BotAvatarAnimation.gd` state machine for avatar emotions (Idle, Win, Loss).
- [ ] Implement `crt_terminal.gdshader` scanline toggle.
- [ ] Create 16-bit coin burst particle system (`CPUParticles2D`).
- [ ] Implement `ChiptuneAudioManager.gd` with audio bus routing and SFX triggers.
- [ ] Add Meme Achievement popups (💎 Diamond Hands, 🧻 Paper Hands).

### Phase 7: Web (HTML5/WebAssembly) & Multi-Platform Export
- [ ] Configure Godot Web Export Preset (HTML5 / Wasm).
- [ ] Test cross-browser performance (Chrome, Safari, Firefox).
- [ ] Configure macOS and Windows Desktop Export Presets.

### Phase 8: Quality Assurance, GUT Testing & Documentation
- [ ] Install GUT (Godot Unit Testing) plugin.
- [ ] Write unit tests for `VolatilityCalculator.gd` (assert flatlines fail).
- [ ] Write unit tests for `CosineInterpolator.gd` (assert warmup + turn points generated).
- [ ] Write GDScript docstrings (`##`) for all core scripts & autoload singletons.
- [ ] Create `docs/GODOT_CLIENT_ARCHITECTURE.md` documentation guide.
- [ ] Perform end-to-end match testing (Matchmaking queue $\rightarrow$ VS screen $\rightarrow$ Prep stage $\rightarrow$ Trading stage $\rightarrow$ Victory modal).

---

## 11. Documentation Guidelines & AI Agent Directives

> [!IMPORTANT]
> **Mandatory AI Agent Instruction:**
> Any AI agent (or developer) implementing code within this Godot project MUST adhere strictly to the following documentation standards:

1. **Minimal & Essential Source Code Comments**:
   - Write source code comments **ONLY when strictly necessary** to explain complex 2D math algorithms (e.g. `CosineInterpolator.gd`, `SpringWarpAnimator.gd` physics dampening) or non-obvious node signals.
   - Avoid redundant or noisy comments that simply restate self-explanatory GDScript code. Clean method names and native type declarations should carry primary clarity.

2. **Client Architecture Documentation (`docs/`)**:
   - Maintain and update client-side markdown documentation inside `docs/`:
     - `docs/GODOT_CLIENT_ARCHITECTURE.md`: Complete Scene Tree map, Signal routing diagram, Autoload contracts, and Theme resource usage guide.
     - `docs/EXPORT_GUIDE.md`: Step-by-step instructions for WebAssembly (HTML5), macOS, Windows, and Mobile export builds.

3. **Walkthrough Generation (`walkthrough.md`)**:
   - After implementing GDScript features or scenes, generate or update the `walkthrough.md` artifact detailing newly created `.tscn` scenes, script logic, GUT test results, and visual verification.

---

## 12. Verification & Testing Plan

### Automated Tests (GUT Framework)
* **`test_volatility_calculator.gd`**:
  - Test flat line array `[10, 10, 10, ...]` $\rightarrow$ Asserts $\text{CV} = 0.0 < 0.05$ (Fails validation).
  - Test volatile array `[10, 15, 8, 22, ...]` $\rightarrow$ Asserts $\text{CV} \ge 0.05$ (Passes validation).
* **`test_cosine_interpolator.gd`**:
  - Asserts handle inputs produce exactly 20 non-null array elements.

### Manual Verification Matrix
1. **Matchmaking Queue**: Click "Find Ranked Match", verify radar animation rotates, timer counts up, and "Cancel Search" dequeues cleanly.
2. **VS Screen Reveal**: Trigger match start, verify 16-bit match fanfare plays, player cards animate into position, and 5s countdown transitions to drawing prep stage.
3. **Drawing Canvas**: Drag handles on `DrawingCanvas2D.tscn`, release as flat line, verify spring warp animation plays with chiptune twang.
4. **Order Execution**: Place Long and Short orders, verify order flash animation and holdings table updates.
5. **Avatar Expressions**: Complete turns with positive/negative ROI, verify Bull/Bear pixel avatars react with matching animations.
6. **Match Resolution**: Complete 20 turns, verify victory 16-bit coin burst and match report modal.
