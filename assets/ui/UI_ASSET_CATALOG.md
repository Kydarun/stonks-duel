# Stonks Duel - UI Asset Catalog & Godot Reassembly Specification

This document defines the separated UI component assets, color tokens, 9-patch slice margins, and screen reassembly specifications for **Stonks Duel** in Godot 4.

---

## 1. Directory Structure

All separated UI assets are organized under `assets/ui/`:

```text
assets/ui/
├── colors/
│   ├── ui_palette.json             # Palette definitions with Hex, RGB, and Godot Color formats
│   └── UIColors.gd                 # Native GDScript static constants for colors
├── panels/                         # 9-patch sliceable frames and panels
│   ├── card_panel_cyan.png         # Cyan border card (Player 1 / active card)
│   ├── card_panel_magenta.png      # Magenta border card (Player 2 / opponent card)
│   ├── card_panel_neutral.png      # Cyber steel border card (Default containers)
│   ├── panel_header_dock.png       # Docked bar / header frame
│   ├── pill_trophy.png             # Inverted dark gold-bordered trophy pill
│   ├── criteria_win_box.png        # Glowing emerald winner scorecard panel
│   ├── criteria_loss_box.png       # Glowing crimson defeat scorecard panel
│   ├── anchor_handle.png           # 5-anchor trajectory drawing handle
│   └── slider_thumb.png            # 10% stepped trade allocation slider thumb
├── avatars/                        # 16-bit pixel character portraits (150x150)
│   ├── avatar_bull_runner.png      # Player 1 Bull Runner portrait
│   └── avatar_bear_raider.png      # Player 2 Bear Raider portrait
├── buttons/                        # 3D 16-bit arcade buttons with normal and pressed states
│   ├── button_green.png            # Emerald green button (READY, BUY, LOCK, PLAY AGAIN)
│   ├── button_green_pressed.png    # Emerald green pressed state
│   ├── button_red.png              # Crimson red button (SELL / SHORT)
│   ├── button_red_pressed.png      # Crimson red pressed state
│   ├── button_gold.png             # Arcade gold button (DUEL, LOBBY)
│   ├── button_gold_pressed.png     # Arcade gold pressed state
│   ├── button_neutral.png          # Dark slate button (VS AI, PRIVATE ROOM, RESET)
│   └── button_neutral_pressed.png  # Dark slate pressed state
└── icons/                          # Crisp 16-bit pixel icons and badges
    ├── coin.png                    # Gold currency coin (24x24)
    ├── gem.png                     # Sapphire gem currency (24x24)
    ├── trophy.png                  # Gold arcade trophy cup (24x24)
    ├── crown.png                   # Winner gold crown (24x24)
    ├── vs_badge.png                # Electric lightning VS confrontation badge (48x48)
    ├── asset_stnk.png              # Rocket & rising green volume bars (28x28)
    ├── asset_cryp.png              # Neon digital crypto token (28x28)
    ├── asset_forex.png             # Currency exchange globe (28x28)
    ├── asset_gold.png              # Bullion gold bars (28x28)
    ├── tab_stats.png               # Analytics / telemetry line chart (24x24)
    ├── tab_duel.png                # Crossed arcade swords (24x24)
    ├── tab_ranks.png               # Ranked podium with star (24x24)
    ├── tab_shop.png                # Arcade storefront (24x24)
    ├── lock_icon.png               # Security padlock for locked shop tab (16x16)
    ├── icon_settings.png           # Settings gear icon (24x24)
    ├── chevron_left.png            # Left carousel nav chevron (16x24)
    ├── chevron_right.png           # Right carousel nav chevron (16x24)
    ├── key_icon.png                # Private room key icon (20x20)
    └── bot_icon.png                # Practice vs AI robot icon (20x20)
```

---

## 2. Color Palette & Token Definitions

All colors follow the 60-30-10 rule and are accessible in GDScript via [assets/ui/colors/UIColors.gd](file:///Users/ken/Documents/Freelance/stonks-duel/assets/ui/colors/UIColors.gd) or in JSON via [assets/ui/colors/ui_palette.json](file:///Users/ken/Documents/Freelance/stonks-duel/assets/ui/colors/ui_palette.json).

| Token Name | Hex Code | RGB (0-255) | Godot Color Constructor | Application |
| :--- | :--- | :--- | :--- | :--- |
| `BACKGROUND_VOID` | `#080A10` | `8, 10, 16` | `Color(0.031, 0.039, 0.063, 1.0)` | Root screen background, chart canvas void |
| `PANEL_DARK` | `#121622` | `18, 22, 34` | `Color(0.071, 0.086, 0.133, 1.0)` | Base cards, dialogue containers, chart background |
| `PANEL_ELEVATED` | `#1A2030` | `26, 32, 48` | `Color(0.102, 0.125, 0.188, 1.0)` | Floating header pills, dock bars, neutral buttons |
| `BORDER_INACTIVE` | `#222A3E` | `34, 42, 62` | `Color(0.133, 0.165, 0.243, 1.0)` | Container borders, inactive frames, grid lines |
| `TELEMETRY_CYAN` | `#00E5FF` | `0, 229, 255` | `Color(0.0, 0.898, 1.0, 1.0)` | Player 1 card border, entry line, active glow |
| `OPPONENT_MAGENTA` | `#E040FB` | `224, 64, 251` | `Color(0.878, 0.251, 0.984, 1.0)` | Player 2 card border, VS lightning sparks |
| `BULLISH_EMERALD` | `#00E676` | `0, 230, 118` | `Color(0.0, 0.902, 0.463, 1.0)` | READY button, BUY button, positive PnL (+), valid budget |
| `BEARISH_CRIMSON` | `#FF1744` | `255, 23, 68` | `Color(1.0, 0.090, 0.267, 1.0)` | SELL/SHORT button, negative PnL (-), invalid budget |
| `TROPHY_GOLD` | `#FFD54F` | `255, 213, 79` | `Color(1.0, 0.835, 0.310, 1.0)` | DUEL button, trophy badge borders, gold accents |
| `GEM_SAPPHIRE` | `#29B6F6` | `41, 182, 246` | `Color(0.161, 0.714, 0.965, 1.0)` | Premium gem currency icon and accents |
| `TEXT_PRIMARY` | `#FFFFFF` | `255, 255, 255` | `Color(1.0, 1.0, 1.0, 1.0)` | Monospace price telemetry, usernames, headlines |
| `TEXT_MUTED` | `#90A4AE` | `144, 164, 174` | `Color(0.565, 0.643, 0.682, 1.0)` | Secondary labels, asset descriptions, inactive tabs |
| `TEXT_DARK_BUTTON` | `#080A10` | `8, 10, 16` | `Color(0.031, 0.039, 0.063, 1.0)` | High-contrast label for bright emerald, gold, cyan buttons |

---

## 3. 9-Patch Slicing & Panel Configurations

Each panel texture is authored on a scalable base with transparent padding and 2px borders. In Godot 4, configure either a `NinePatchRect` node or a `StyleBoxTexture` resource using the slice margins specified below:

| Panel Asset | Base Dimensions | Patch Margin (Left, Top, Right, Bottom) | Axis Stretch Mode | Usage |
| :--- | :---: | :---: | :---: | :--- |
| `card_panel_cyan.png` | $32 \times 32$ | `6, 6, 6, 6` | `Stretch` or `Tile` | Player 1 card, focused chart card, active dialogs |
| `card_panel_magenta.png` | $32 \times 32$ | `6, 6, 6, 6` | `Stretch` or `Tile` | Player 2 card, rival telemetry, countdown banner |
| `card_panel_neutral.png` | $32 \times 32$ | `6, 6, 6, 6` | `Stretch` or `Tile` | Unfocused asset cards, background panels |
| `panel_header_dock.png` | $32 \times 32$ | `8, 8, 8, 8` | `Stretch` | Top currency header, bottom navigation bar, asset dock |
| `pill_trophy.png` | $32 \times 16$ | `8, 6, 8, 6` | `Stretch` | Inverted dark slate trophy badge with gold outline |
| `criteria_win_box.png` | $32 \times 32$ | `6, 6, 6, 6` | `Stretch` | Green victory scorecard container on result screen |
| `criteria_loss_box.png` | $32 \times 32$ | `6, 6, 6, 6` | `Stretch` | Crimson defeat scorecard container on result screen |

---

## 4. Arcade Buttons Configuration

Arcade buttons use 3D bevels (light highlight top edge, dark shadow bottom edge) and switch to a pressed texture when active.

| Button Set | Normal Texture | Pressed Texture | Patch Margins | Text Color | Font | Target Actions |
| :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| **Emerald** | `button_green.png` | `button_green_pressed.png` | `6, 6, 6, 8` | `#080A10` | PressStart2P | `READY`, `BUY / LONG`, `LOCK CHARTS`, `PLAY AGAIN` |
| **Crimson** | `button_red.png` | `button_red_pressed.png` | `6, 6, 6, 8` | `#FFFFFF` | PressStart2P | `SELL / SHORT` |
| **Gold** | `button_gold.png` | `button_gold_pressed.png` | `6, 6, 6, 8` | `#080A10` | PressStart2P | `DUEL`, `LOBBY` |
| **Neutral** | `button_neutral.png` | `button_neutral_pressed.png` | `6, 6, 6, 8` | `#FFFFFF` | PressStart2P | `VS AI`, `PRIVATE ROOM`, `RESET` |

---

## 5. Screen Reassembly Blueprint

This matrix maps each separated asset back to the 5 approved wireframe mockups:

### Screen 1: Main Lobby
- **Background:** `stage_basement_garage.png` with `#080A10` dark vignette overlay.
- **Header:** `panel_header_dock.png` containing `coin.png` (`🪙 2,450`), `gem.png` (`💎 120`), and settings gear.
- **Rank Card:** `card_panel_neutral.png` with `pill_trophy.png` (`🏆 1,250`) and progress bar.
- **Action Buttons:** `button_gold.png` (`⚔️ DUEL`), `button_neutral.png` (`🤖 VS AI`, `🔑 PRIVATE ROOM`).
- **Bottom Dock:** `panel_header_dock.png` housing `tab_stats.png`, `tab_duel.png` (active), `tab_ranks.png`, and `tab_shop.png` + `lock_icon.png`.

### Screen 2: Matchmaking & VS Reveal
- **Top Header:** `panel_header_dock.png` with 'MATCH FOUND!' and 'ARENA: THE BASEMENT GARAGE'.
- **P1 Card:** `card_panel_cyan.png` with avatar, `pill_trophy.png` (`🏆 1,250`), and compact `button_green.png` (`READY`).
- **Center Confrontation:** `vs_badge.png` centered with electric lightning effects.
- **P2 Card:** `card_panel_magenta.png` with avatar, `pill_trophy.png` (`🏆 1,210`), and compact `button_green.png` (`READY`).
- **Asset Dock:** `panel_header_dock.png` with `asset_stnk.png`, `asset_cryp.png`, `asset_forex.png`, `asset_gold.png`.
- **Bottom Bar:** Countdown progress bar (`PREPARING CHARTS... 5`).

### Screen 3: Preparation Phase (Trajectory Drawing)
- **Top Header:** Asset carousel selector with `< >` chevrons.
- **Drawing Canvas:** `card_panel_cyan.png` hosting 5 `anchor_handle.png` interactive nodes connected by quadratic bezier or Catmull-Rom spline.
- **Template Rail:** 4 template buttons using `button_neutral.png` (`BULL RUN`, `CRASH`, `SAWTOOTH`, `REVERSAL`).
- **Control Bar:** `button_neutral.png` (`RESET`) and `button_green.png` (`LOCK CHARTS 30s`).

### Screen 4: Trading Duel Board
- **Chart Card:** Central swipeable `card_panel_cyan.png` showing live price action, entry line (`TELEMETRY_CYAN`), and PnL badge.
- **Position Dock:** `panel_header_dock.png` with 4 asset chips showing individual dollar PnLs.
- **Allocation Slider:** Custom `HSlider` using `slider_thumb.png` snapping to 10% increments.
- **Action Triggers:** `button_green.png` (`LONG / BUY`), `button_red.png` (`SHORT / SELL`), and `button_neutral.png` (`LOCK TURN 30s`).

### Screen 5: Duel Result Screen
- **Victory Header:** '★ VICTORY! ★' banner with `trophy.png` (`🏆 +25`).
- **Criteria Scorecard:**
  - Winning metrics: `criteria_win_box.png` with `crown.png` (`👑`).
  - Losing metrics: `criteria_loss_box.png`.
- **Action Buttons:** `button_green.png` (`PLAY AGAIN`) and `button_gold.png` (`LOBBY`).

---

## 6. Implementation Notes for Godot 4

1. **Pixel-Perfect Texture Import Settings:**
   - In Godot 4 `FileSystem`, select all files under `assets/ui/`.
   - In the `Import` dock, verify `Texture2D`:
     - **Filter:** `Nearest`
     - **Mipmaps:** `Disabled`
     - **Roughness:** `Disabled`
2. **Dynamic Resolution Scaling:**
   - Using 9-patch margins ensures that buttons and card panels expand seamlessly from $720 \times 1280$ base resolution up to modern tall aspect ratios ($9:19.5$, $9:21$) without pixel blurring or border distortion.
