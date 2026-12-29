# Stonks Duel - Audio Direction & Soundscape Architecture

**Style:** 16-Bit FM Synthwave & Chiptune  
**Inspirations:** *Mega Man X*, *Street Fighter II*, *Sonic 2 Chemical Plant*, *Crypt of the NecroDancer*  
**Aural Mood:** Energetic, rhythmic, arcade suspense with punchy, satisfying trading clicks and fanfare.

---

## 1. Adaptive Music Architecture

**Stonks Duel** uses a lightweight 2-phase music setup with a 2-stem adaptive duel soundtrack:

```text
  MAIN LOBBY & PREP PHASE        ──►  DUEL TURNS 01 - 15            ──►  FINAL 5 TURNS (16 - 20)
  - Shared Lobby/Prep BGM loop        - Duel Stem 1 (Drums/Groove)       - Duel Stem 1 + Stem 2 (Bass/Synth)
  - Chill, analytical synthwave       - Focused trading cadence          - High-energy climax tension
```

### Godot Audio Implementation (`ChiptuneAudioManager.gd`)
* **Shared Lobby & Prep Loop (`bgm_lobby_prep.wav`):** Plays continuously across `MainLobby` and `DuelPrep` without restarting on transition (`114 BPM` A-minor cyberpunk trading terminal style).
* **Duel Stems (`bgm_duel_base.wav` and `bgm_duel_intense.wav`):** Play simultaneously in sync on `DuelBoard`, routed through the `BGM` bus.
* Smooth volume fade (`linear_to_db`) based on remaining turns (`max_turns - current_turn + 1`):
  * **Normal turns (`current_turn < max_turns - 4`, Turns 1–15):** `bgm_duel_base` (`0 dB`), `bgm_duel_intense` (`-60 dB`).
  * **Final 5 turns (`current_turn >= max_turns - 4`, Turns 16–20):** `bgm_duel_base` (`0 dB`), `bgm_duel_intense` (`0 dB`).

---

## 2. Audio Bus Routing & Sidechain Ducking

```text
  ┌─────────────────────────────────────────────────────────────┐
  │                        MASTER BUS                           │
  ├──────────────────────────────┬──────────────────────────────┤
  │          BGM BUS             │           SFX BUS            │
  │     (Dynamic Ducking)        │       (Priority Audio)       │
  ├──────────────┬───────────────┼──────────────┬───────────────┤
  │ BGM: Lobby   │ BGM: Duel     │ SFX: UI      │ SFX: Alerts   │
  └──────────────┴───────────────┴──────────────┴───────────────┘
```

### Sidechain Ducking Rule
* When a high-priority alert SFX plays (`sfx_match_found`, `sfx_elastic_warp`, `sfx_victory_fanfare`, `sfx_defeat`), the `BGM` bus is automatically ducked by **-8 dB for 0.6 seconds** to guarantee crisp audio readability.

---

## 3. Complete SFX Sound Matrix

| Sound File | Trigger | Description & Synthesis | Pitch Randomizer | Target Vol (dB) |
| :--- | :--- | :--- | :---: | :---: |
| `sfx_ui_click.wav` | Menus, tabs, modals, presets | Crisp 16-bit blip | `0.95 - 1.05` | `-6 dB` |
| `sfx_match_found.wav` | `MatchmakingVS` reveal | Explosive arcade brass fanfare with boom | `1.00` | `0 dB` |
| `sfx_turn_ready.wav` | `READY`, rival ready, `LOCK CHARTS`, `LOCK TURN` | Clean metallic latch click | `1.00` | `-4 dB` |
| `sfx_timer_tick.wav` | Countdown from **5** (`5, 4, 3, 2, 1`) on VS, Prep, Duel | Urgent wooden/synth clock tick | `1.00 - 1.15` | `-2 dB` |
| `sfx_draw_handle.wav` | Dragging anchor handles in `DuelPrep` | Short bubble pop | `0.90 - 1.10` | `-8 dB` |
| `sfx_elastic_warp.wav` | Flatline rejection (`CV < 0.05`) | Comical rubber-band twang | `0.98 - 1.02` | `-2 dB` |
| `sfx_carousel_swipe.wav` | Carousel swipe, peek card click, asset chip switch | Soft retro whoosh | `0.95 - 1.05` | `-7 dB` |
| `sfx_slider_tick.wav` | `10%` allocation slider snap | Faint mechanical tick | `0.98 - 1.08` | `-10 dB` |
| `sfx_trade_buy.wav` | `LONG/BUY` order | Ascending 3-tone arpeggio chime (`C-E-G`) | `1.00` | `-3 dB` |
| `sfx_trade_short.wav` | `SHORT/SELL` order | Descending 3-tone retro saw pulse (`G-Eb-C`) | `1.00` | `-3 dB` |
| `sfx_coin_spill.wav` | Profit close (`+$...` popup) & reward burst | Rapid succession of 16-bit gold coin chimes | `0.85 - 1.20` | `-4 dB` |
| `sfx_loss_close.wav` | Loss close (`-$...` popup) | Short muted descending retro thud | `0.95 - 1.05` | `-4 dB` |
| `sfx_victory_fanfare.wav` | Match end `VICTORY!` banner & result screen | 4-measure triumph sting | `1.00` | `+2 dB` |
| `sfx_defeat.wav` | Match end `DEFEAT` banner & result screen | Short descending game-over sting | `1.00` | `0 dB` |
