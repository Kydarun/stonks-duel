# Stonks Duel - Game Design Workflow & Methodology

This document outlines the standard end-to-end game design process, phases, and deliverables required to design, prototype, validate, and balance **Stonks Duel**.

---

## 1. Game Design Lifecycle Overview

A professional game design pipeline progresses through seven consecutive stages:

```mermaid
flowchart LR
    S1[1. Concept & Pillars] --> S2[2. Systems & Math]
    S2 --> S3[3. Rapid Prototyping]
    S3 --> S4[4. UX & Wireframing]
    S4 --> S5[5. Production & Juice]
    S5 --> S6[6. Playtesting & Tuning]
    S6 --> S7[7. Polish & FTUE]
```

---

## 2. The 7 Stages of Game Design

### Stage 1: Concept, Fantasy & Design Pillars
Define the fundamental creative and strategic identity of the game.

* **High Concept & Core Fantasy**: Identify the player role and emotional fantasy ("What does the player feel like they are doing?"). For *Stonks Duel*, the fantasy is "Draw the market. Trade the chaos. Bankrupt your rival."
* **The Three Design Pillars**: Establish 3 immutable gameplay tenets against which every future feature proposal is evaluated. If a mechanic conflicts with a pillar, it is rejected or revised.
* **Target Audience & Market Positioning**: Platform (Mobile portrait/landscape, Web, Desktop), session duration (2.5–3 minutes), audience age, and gameplay complexity tier (Casual-to-Midcore).
* **Deliverable**: High Concept One-Pager & [docs/GAME_DESIGN_DOCUMENT.md](file:///Users/ken/Documents/Freelance/stonks-duel/docs/GAME_DESIGN_DOCUMENT.md) Section 1.

---

### Stage 2: Systems, Rules & Mathematical Modeling
Formalize how the world works without relying on visual or audio presentation.

* **Loop Architecture**:
  * *Micro Loop (Second-to-Second)*: Read chart -> select Long/Short & leverage -> lock in.
  * *Core Loop (Match / 2–3 minutes)*: Matchmaking -> preparation drawing -> 20 trading turns -> match resolution.
  * *Meta Loop (Hour-to-Month)*: Trophies -> rank promotion -> indicator perk unlocks -> cosmetics.
* **Mechanics & Interaction Rules**:
  * Formal inputs, constraints, and valid state transitions.
  * Turn resolution mechanics, order execution priorities, and liquidation triggers.
* **Economic & Mathematical Balance Models**:
  * Formulas for return on investment ($\text{ROI}$), maximum drawdown ($\text{MDD}$), and risk-adjusted return ($\text{Sharpe}$).
  * Trajectory budget validation formulas ($\text{CV} = \sigma / \mu \ge 0.05$).
  * Spreadsheet simulations of edge cases (e.g. infinite leverage, zero-cash conditions, extreme price drops).
* **Deliverable**: Game Systems Specification & Balance Spreadsheets.

---

### Stage 3: Paper Prototyping & Greybox Validation ("Finding the Fun")
Validate that the core mechanic is inherently fun before writing production game code or commissioning final art.

* **Paper Prototyping / Tabletop Simulation**:
  * Simulate a match using pencil, graph paper, dice, and simple index cards for Long/Short choices.
  * Test whether drawing a price line for an opponent to trade against feels satisfying, deceptive, and strategically engaging.
* **Greybox / Whitebox Prototyping**:
  * Build a throwaway or minimal prototype focusing purely on the input mechanic (drawing a line) and output (calculating profit/loss on simulated turns).
  * Use primitive rectangles, unstyled text, and placeholder assets.
* **Hypothesis Testing**:
  * *Question*: "Does drawing a 20-point curve take too long on mobile?"
  * *Question*: "Can an opponent predict turns too easily without indicators?"
* **Deliverable**: Playable Greybox Prototype & Validation Report.

---

### Stage 4: UX Flows, Wireframes & Information Hierarchy
Map the player journey through screens, menus, and high-frequency in-match controls.

* **Screen Flow Diagrams**: Complete navigation map from App Launch -> Main Lobby -> Matchmaking -> Prep Canvas -> Duel Board -> Post-Match Scoreboard.
* **Information Architecture & HUD Hierarchy**:
  * High-priority telemetry (Current Price, Live PnL, Remaining Time).
  * Secondary context (Opponent NAV, Indicators, Active Orders).
  * Low-priority information (Turn history, Settings toggles).
* **Input Ergonomics & Touch Targets**:
  * Minimum touch target size ($48 \times 48\,\text{dp}$) for mobile thumbs.
  * Safe-area padding for mobile notches and gesture bars.
* **Deliverable**: Screen Flowchart & Low-Fidelity Interactive Wireframes.

---

### Stage 5: Production, Content Design & "Juice"
Transform greybox logic into an engaging, responsive, and aesthetic experience.

* **Art & Asset Production**:
  * Create pixel art sprites, character avatars, and stages according to [docs/ART_BIBLE_AND_STYLE_GUIDE.md](file:///Users/ken/Documents/Freelance/stonks-duel/docs/ART_BIBLE_AND_STYLE_GUIDE.md).
  * Enforce strict resolution scaling and color palette hierarchy.
* **Audio Implementation**:
  * Layer dynamic BGM stems (Early / Mid / Climax) and map sound effects according to [docs/AUDIO_SPECIFICATION.md](file:///Users/ken/Documents/Freelance/stonks-duel/docs/AUDIO_SPECIFICATION.md).
* **Game Feel ("Juice")**:
  * Camera trauma shake on major liquidations or winning streaks.
  * Elastic bounce animations on flatline validation rejections.
  * Particle bursts (gold coins, sparkles) on turn confirmations and victories.
  * Monospace numbers to eliminate horizontal numeric jitter during real-time value updates.
* **Deliverable**: Alpha Game Client Build with Integrated Art and Audio.

---

### Stage 6: Playtesting, Telemetry & Balancing
Systematically gather data and tune parameters to eliminate degenerate strategies.

* **Playtesting Cohorts**:
  1. *Internal Studio Playtests*: Rapid verification of bug fixes and immediate mechanical feel.
  2. *Blind Playtests*: Uninformed players given no verbal instructions to test UI clarity and cognitive load.
  3. *Competitive Stress Tests*: Hardcore players tasked with breaking game math (e.g. spamming extreme drawdowns, exploits).
* **Telemetry Metrics Tracked**:
  * Average match duration (target: 150–180 seconds).
  * Win-rate distribution across player archetypes (target: $48\% - 52\%$ parity).
  * Draw frequency (target: $< 3\%$ of matches).
  * Most frequently used leverage multipliers.
* **Numerical Tuning**:
  * Adjusting volatility thresholds ($\text{CV}$ minimums).
  * Tuning indicator unlock curves and trophy gain/loss equations ($+25 / -15$).
* **Deliverable**: Telemetry Dashboard & Game Balancing Patch Notes.

---

### Stage 7: Onboarding, FTUE & Live Readiness
Prepare the game for first-time players and long-term retention.

* **First-Time User Experience (FTUE)**:
  * Interactive tutorial match against a guided AI bot introducing drawing, Long/Short trading, and the Best 2-of-3 victory rule.
  * Contextual hints ("RSI > 70 indicates overbought conditions").
* **Progression Pacing & Retention Loops**:
  * Trophy road milestones, daily trading challenges, and unlockable badges.
* **Edge-Case Hardening**:
  * Network disconnect handling, reconnection grace periods (15 seconds), and turn timeouts.
* **Deliverable**: Release Candidate (RC) Build & Live-Ops Content Calendar.

---

## 3. Current Project Stage & Next Actions

| Current Status | Next Recommended Action |
| :--- | :--- |
| **Stages 1 & 2 Completed**: Concept, high-level GDD, formulas, art bible, audio spec, and backend logic are complete. | **Execute Stage 3 & 4**: Define detailed wireframes and Godot prototype scene structures (Lobby, Prep Canvas, Duel Board) before final asset assembly. |
