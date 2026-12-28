# Stonks Duel - Preparation Phase Mobile Portrait UI Prompt

This document records the exact image generation prompt and parameters used for the approved **Preparation Phase (5-Anchor Trajectory Drawing & Spatial Zone Separation)** mobile portrait wireframe.

---

## 1. Reference Image
- **File:** [assets/wireframe_prep_phase.jpg](file:///Users/ken/Documents/Freelance/stonks-duel/assets/wireframe_prep_phase.jpg)
- **Aspect Ratio:** `9:16` (Vertical Mobile Portrait)

---

## 2. Complete AI Prompt

```text
Mobile game UI design mockup in 9:16 vertical portrait orientation for the Preparation Phase of 16-bit retro arcade stock trading game Stonks Duel, matching the exact visual style, colors, and layout structure of the reference image. Dark neon cyber arcade aesthetic (#080A10 void background, #121622 panels, neon cyan #00E5FF, emerald green #00E676, crimson red #FF1744, arcade gold #FFD54F).

TOP HEADER BAR:
Player 1 pixel art avatar in cyan glowing box with 'P1 $14,500' on the left. Glowing neon center title 'STONKS DUEL' with subtitle 'PREPARATION | TIME: 00:28'. Player 2 opponent avatar in pink glowing box with 'P2 $12,800' on the right.

CENTRAL SWIPEABLE CARD (SPATIAL ZONE SEPARATION):
A large rounded rectangular card with glowing neon cyan border. 
- Top Card Header Grip Zone: Displays 'BTC/USD - ASSET 1/4' on the left, and volatility budget 'CV: 0.082 (VALID)' in glowing emerald green on the right.
- Dedicated Internal Drawing Canvas: Framed inside the card, a retro 16-bit grid displaying an interactive trajectory curve passing through exactly 5 circular glowing cyan anchor handles (touch points) distributed evenly across the grid from left to right. Each of the 5 anchors has faint vertical dashed guide lines indicating up/down vertical movement. Horizontal swiping is disabled inside this framed canvas.
- On the left and right outer borders of the card are prominent glowing '<' and '>' chevron grip indicators for swiping cards. On the right screen edge, adjacent card 'TSLA - ASSET 2/4' peeks out.

VALIDATION CHIPS DOCK:
Directly below the central card, 4 tactile asset validation buttons:
- '1. BTC: READY' with active glowing cyan outline and green text
- '2. TSLA: FLAT' with crimson red warning text
- '3. EUR: EMPTY' with neutral slate grey text
- '4. GOLD: READY' with emerald green text

PRESET TEMPLATES RAIL:
In the horizontal slot above the bottom buttons, 4 tactile 1-tap template buttons side by side:
[ BULL RUN ] [ CRASH ] [ SAWTOOTH ] [ REVERSAL ]

BOTTOM ACTION DOCK:
Chunky 3D beveled arcade pixel buttons:
- Left button: 'RESET' in slate/red border
- Right large button: 'LOCK CHARTS' in amber with '30s' countdown icon.

Pure UI layout only, crisp monospace font, no phone bezel, no hands, no extra category text labels.
```
