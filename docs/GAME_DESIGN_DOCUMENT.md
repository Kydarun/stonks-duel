# Stonks Duel - Game Design Document (GDD)

**Project Codename:** Stonks Duel  
**Genre:** 1v1 Real-Time Competitive Strategy / Financial Arcade Duel  
**Target Platform:** Mobile (iOS / Android), Web (HTML5 / Wasm), Desktop  
**Target Audience:** Casual-to-Midcore gamers, Finance enthusiasts, Meme stock / Crypto culture fans (Ages 16–35)  
**Session Length:** 2.5 to 3 minutes per match  

---

## 1. High Concept & Player Fantasy

**"Draw the market. Trade the chaos. Bankrupt your rival."**

In **Stonks Duel**, two players enter a 1v1 battle of trading wits. The twist: **players draw the price charts that their opponents must trade against**. 

Players step into the shoes of iconic retro Wall Street archetypes (from bubblegum-chewing bull traders to caffeine-addled short-sellers), manipulating market volatility during the **Preparation Phase**, then executing high-leverage Long/Short trades in a rapid-fire **20-turn Trading Duel**.

---

## 2. Core Game Loops

```
                           THE STONKS DUEL CORE LOOP
                           
   ┌──────────────────────────────────────────────────────────────────────┐
   │                        30-SECOND TURN LOOP                           │
   │                                                                      │
   │   [ Observe Price ] ──► [ Choose Long/Short ] ──► [ Lock In Turn ]   │
   │          ▲                                               │           │
   │          └─────────────── [ Watch Advance ] ◄────────────┘           │
   └──────────────────────────────────────────────────────────────────────┘
                                      │
                                      ▼
   ┌──────────────────────────────────────────────────────────────────────┐
   │                        3-MINUTE MATCH LOOP                           │
   │                                                                      │
   │   [ Matchmaking ] ──► [ Draw 4 Charts ] ──► [ 20-Turn Duel ] ──►     │
   │          ▲                                               │           │
   │          │                                               ▼           │
   │   [ Rank Promotion ] ◄── [ Rewards / XP ] ◄── [ Best 2-of-3 Verdict] │
   └──────────────────────────────────────────────────────────────────────┘
```

### A. The 30-Second Micro Loop (Moment-to-Moment)
1. **Analyze:** Inspect the active asset's candlestick/line point, technical indicator overlays (SMA, RSI), and current unrealized PnL.
2. **Asset Navigation:** Navigate between the 4 match assets using the selected view mode (e.g. Card-Swipe, Mini-Chart previews, or Tab Bar).
3. **Decide & Allocate:**
   - Select order action: **Long (Buy)**, **Short (Sell)**, **Close Position**, or **Hold**.
   - Adjust capital allocation using a stepped slider configured in **$10\%$ increments** ($0\%, 10\%, 20\%, \dots, 100\%$).
   - Configure leverage multiplier ($1\times$ to $5\times$).
4. **Commit & Timeout Rule:**
   - Hit the **Lock Turn** button to confirm the turn action.
   - **Turn Timeout Rule:** If the 30-second timer expires without player input, the system treats the turn as a **Hold** (no new orders executed) and automatically locks the turn.
5. **Resolution:** Turn advances simultaneously once both players lock in; live portfolio NAV counters bounce, avatars react, and telemetry syncs.

### B. The 3-Minute Match Loop (Session Loop)
1. **Queue & Match:** Fast matchmaking (< 15s) against a ranked human opponent or instant AI bot.
2. **VS Screen:** Dramatic 5-second reveal showing opponent rank, trophy count, and avatar.
3. **Preparation Phase (30s):**
   - Both players configure 20-step trajectories across the 4 assigned assets.
   - **Card-Swipe Presentation:** Assets are displayed one at a time on full-width swipeable cards; swiping left or right navigates between the 4 assets.
   - **Dual Drawing Modes:**
     - *1-Tap Preset Templates:* Instant baseline shapes ("Bull Run", "Dump", "Sawtooth", "Reversal") that can be loaded with one touch.
     - *Interactive Anchor Control:* Players drag **3 to 5 anchor handles** (configurable in backend `config/duels.php`) with smooth cosine interpolation generating the continuous 20-point trajectory.
   - **Anti-Flatline Validation:** Real-time Coefficient of Variation ($\text{CV} \ge 0.05$) budget gauge provides immediate feedback before submission.
4. **Trading Board (20 Turns):** Trade against opponent-drawn curves with real-time HUD scoreboard.
5. **Match Resolution:** 3-category evaluation (ROI, Max Drawdown, Sharpe Ratio).
6. **Rewards & Progression:** Trophy gains, character XP, unlockable indicators, coin burst celebration.

---

## 3. Match Resolution & Win Conditions (Best 2-out-of-3)

To prevent purely reckless "all-in" gambling from dominating strategic play, matches evaluate **three distinct performance pillars**:

| Category | Formula / Criteria | Strategic Goal | Weight |
| :--- | :--- | :--- | :---: |
| **1. Primary Yield (ROI)** | $\text{ROI} = \frac{\text{Ending NAV} - \text{Starting Cash}}{\text{Starting Cash}} \times 100$ | Maximizing profit on executed trades | 1 Point |
| **2. Risk Management (Max Drawdown)** | $\text{MDD} = \max_{t} \left(\frac{\text{Peak NAV} - \text{NAV}_t}{\text{Peak NAV}}\right) \times 100$ | Avoiding catastrophic capital loss (Lowest wins) | 1 Point |
| **3. Performance Balance (Sharpe Ratio)** | $\text{Sharpe} = \frac{E[R_p - R_f]}{\sigma_p}$ | Consistent, low-volatility returns | 1 Point |

* **Victory:** Securing $\ge 2$ of the 3 points awards $+25$ Trophies.
* **Defeat:** Losing $\ge 2$ categories deducts $-15$ Trophies.

---

## 4. Player Archetypes & Personalities

```
  [Bully the Bull]          [Bearly Solvent]        [Diamond Hands Dave]     [Paper Hands Pete]
   Trend Momentum           Contrarian Reversal      High-Conviction HODL     Panic Scalper
```

1. **Bully the Bull**: Loves upward breakouts, high leverage, aggressive momentum plays.
2. **Bearly Solvent**: Thrives in overbought markets, patient short-seller looking for RSI breakdowns.
3. **Diamond Hands Dave**: Gains bonus prestige badges for holding through heavy drawdowns to achieve $> 25\%$ profit.
4. **Paper Hands Pete**: Comic relief avatar that triggers panic animations when closing positions at small losses within 2 turns.

---

## 5. Progression & Meta-Game Systems

1. **Trophy Road (Ranked Seasons):**
   * *Bronze Desk* ($0 - 499$ 🏆)
   * *Silver Floor* ($500 - 999$ 🏆)
   * *Gold Exchange* ($1000 - 1499$ 🏆)
   * *Diamond Penthouse* ($1500 - 1999$ 🏆)
   * *Master Syndicate* ($2000+$ 🏆)
2. **Indicator Perk Tree:**
   * Leveling unlocks advanced indicators: SMA (Default) $\rightarrow$ RSI (Level 2) $\rightarrow$ MACD (Level 4) $\rightarrow$ Bollinger Bands (Level 6).
3. **Cosmetics & Collectibles:**
   * Custom animated pixel avatars, holographic CRT screen filters, neon chart glow colors, and meme sticker packs.
