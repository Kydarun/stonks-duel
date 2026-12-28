# Stonks Duel - Art Bible & Visual Style Guide

**Visual Aesthetic:** 16-Bit Retro Wall Street Arcade  
**Inspirations:** *Street Fighter II*, *Game Dev Story*, *Punch-Out!!*, *Cyberpunk 2077 Arcade Terminals*  
**Core Visual Mood:** High-energy neon financial arcade meeting 90s stock exchange satire.

---

## 1. Visual Pillars & The "No-Mixels" Standard

```
   +-----------------------------------------------------------------------+
   |                     THE THREE ARTISTIC PILLARS                        |
   |                                                                       |
   |   1. 16-BIT RETRO NOSTALGIA       2. CRISP FINANCIAL AUTHENTICITY     |
   |   Chunky, character-filled pixel   Razor-sharp, uncluttered numeric   |
   |   art avatars with expressive      telemetry and readable candlestick |
   |   reaction animations.             lines.                             |
   |                                                                       |
   |   3. ELECTRIC "JUICE" & FEEDBACK                                      |
   |   Pulsing neon glows, floating retro text numbers, and CRT scanlines. |
   +-----------------------------------------------------------------------+
```

### The Strict "No-Mixels" Rule
* **Native Pixel Art Scale:** All in-game sprites (avatars, icons, badges, buttons) are authored on a **$2\times$ pixel grid** ($32 \times 32$ or $64 \times 64$ native canvas size).
* **Zero Mixed Pixel Resolutions:** Sprites must never be scaled arbitrarily at non-integer multiples ($1.33\times$ or $1.7\times$). All sprite scaling must strictly snap to integer multiples ($1\times, 2\times, 3\times, 4\times$) to prevent pixel distortion and shimmering.
* **Canvas Settings in Godot 4:**
  * Viewport Width/Height: `1280 x 720` (Internal Base) $\rightarrow$ Scaled up to mobile displays using `canvas_items` stretch mode.
  * Default Texture Filter: `Nearest` (enforces crisp pixel borders, never blurry bilinear filtering).

---

## 2. Color Palette & Visual Hierarchy (60-30-10 Rule)

To prevent visual fatigue on mobile screens, colors follow a strict balance:

```
  ┌─────────────────────────────────┬──────────────────┬───────────┐
  │      60% DOMINANT BASE          │  30% STRUCTURAL  │  10% ACC  │
  │   Arcade Void / Terminal Slate   │   Panel Frames   │ Bull/Bear │
  └─────────────────────────────────┴──────────────────┴───────────┘
```

| Palette Layer | Color Name | Hex Code | Purpose & Application |
| :--- | :--- | :---: | :--- |
| **Dominant Base (60%)** | *Arcade Dark Void* | `#080A10` | Deep background behind price charts and modals |
| | *Terminal Slate* | `#121622` | Container box and card panel background |
| **Structural Frame (30%)** | *Chilled Cyber Steel* | `#222A3E` | Unfocused borders, divider lines, grid axes |
| | *Telemetry Cyan* | `#00E5FF` | Active selection outlines, SMA line, info badges |
| **Accent Action (10%)** | *Bullish Emerald* | `#00E676` | Long buttons, positive ROI text, upward chart candles |
| | *Bearish Crimson* | `#FF1744` | Short buttons, negative ROI text, downward chart candles |
| | *Arcade Amber* | `#FFD54F` | Ticker text, countdown timers, warning alerts |
| | *Trophy Gold* | `#FFC107` | Win medals, leaderboard crowns, unlock sparkles |

---

## 3. Typography Pairing & Readability Matrix

```
       PRESS START 2P  ────────►  GAME TITLES, BUTTONS, RANKS & VS ALERTS
       JETBRAINS MONO  ────────►  PRICES, BALANCES, PERCENTAGES, COUNTDOWNS
```

1. **Retro Arcade Font (`PressStart2P-Regular.ttf`):**
   * *Usage:* Screen headers (`"STONKS DUEL"`), mode buttons (`"FIND RANKED MATCH"`), victory banners, and turn counters.
   * *Rule:* Never use for multi-digit decimal numbers or long paragraphs (pixel fonts become illegible when crowded).
2. **High-Precision Monospace Font (`JetBrainsMono-Regular.ttf`):**
   * *Usage:* Financial telemetry (`"$12,450.00"`, `"+14.82%"`, `"CV: 0.082"`, `"00:14"`).
   * *Rule:* Monospace ensures numbers **never wiggle or jitter horizontally** when values update rapidly during turns.

---

## 4. Thematic Arena Backgrounds (Stage Art Design)

Matches take place in one of three unlockable thematic 16-bit environments based on competitive rank:

```
  STAGE 1: "THE BASEMENT GARAGE" (Bronze / Silver)
  - Atmospheric 90s hacker den: flickering fluorescent lights, stained coffee mugs, stack of CRT monitors, old pizza box.
  - Image Prompt: "16-bit retro pixel art background of a messy underground basement garage converted into a chaotic day-trader den. Dimly lit with a single hanging yellow incandescent work bulb and blue ambient light leaking from an array of old bulky CRT monitors displaying glowing green candlestick stock charts. Concrete cinderblock walls with cracks, exposed ceiling water pipes, a metal roll-up garage door with slight moonlight under the bottom gap. Wooden workbench cluttered with vintage beige 90s PC towers, floppy disks, tangled cables on the floor, an open cardboard pizza box, half-empty soda cans, and a stained coffee mug. Gritty retro arcade stage aesthetic, 16:9 widescreen, SNES pixel art style."
  
  STAGE 2: "THE EXCHANGE PIT" (Gold / Platinum)
  - 16-Bit New York trading floor: fluttering paper ticker tape, animated silhouette traders in the background waving order sheets, massive LED price boards.
  - Image Prompt: "16-bit retro pixel art background of the bustling New York Stock Exchange trading pit. Massive classical stone arches and neoclassical marble columns in the background. Overhead hangs a giant curved LED ticker marquee board glowing with amber, green, and red stock prices and percentages. The trading floor has dark wooden octagonal broker booths packed with multi-monitor CRT trading terminals. Silhouettes of floor traders in colorful broker jackets waving paper order slips and cheering. Fluttering paper ticker tape confetti and discarded order tickets scattered across the floor. Street Fighter II arcade game background aesthetic, warm dramatic lighting, 16:9 widescreen."
  
  STAGE 3: "THE CYBERPUNK PENTHOUSE" (Diamond / Master)
  - Ultra-luxury high-rise office overlooking a raining pixel neon metropolis: holographic 3D stock tickers, golden bull statue, flying vehicle silhouettes in the sky.
  - Image Prompt: "Luxury high-rise skyscraper penthouse overlooking a raining cyberpunk neon metropolis, glowing cyan building silhouettes, yellow grid window lights, futuristic high-tech trading terminal, 16-bit synthwave aesthetic, 16:9 widescreen."
```

### Layered Background Parallax Structure
Every stage is constructed with **3 distinct canvas layers**:
1. **Background Layer (`z_index = -30`):** Far skyline or wall art (slowest parallax drift).
2. **Midground Layer (`z_index = -20`):** Ambient fixtures (animated flickering neon signs, scrolling LED marquee).
3. **Foreground Frame Layer (`z_index = -10`):** Outer CRT monitor bezel border with subtle glass reflections.

---

## 5. Pixel Art Character & Sprite Technical Specs

* **Spritesheet Grid Standard:** $64 \times 64\text{px}$ per frame.
* **Frame Rate:** $8\text{ FPS}$ or $12\text{ FPS}$ animated pixel loops (gives classic retro arcade cadence).
* **Required Animation State Matrix:**
  1. `idle`: 4-frame breathing / accessory loop (e.g. bubblegum pop, coffee sip).
  2. `draw_prep`: Concentrated / scheming expression while drawing curves.
  3. `turn_profit`: Smug smile, shades shine, diamond sparkles ($+ \text{PnL}$).
  4. `turn_loss`: Sweat drop, coffee spill, steam blowing from ears ($ - \text{PnL}$).
  5. `victory_fanfare`: Trophy pump, confetti shower, gold coin bounce.
  6. `defeat_collapse`: Dizzy swirl eyes, toilet paper roll unspool.
