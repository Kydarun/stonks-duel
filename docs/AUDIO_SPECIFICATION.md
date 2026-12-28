# Stonks Duel - Audio Direction & Soundscape Architecture

**Style:** 16-Bit FM Synthwave & Chiptune  
**Inspirations:** *Mega Man X*, *Street Fighter II*, *Sonic 2 Chemical Plant*, *Crypt of the NecroDancer*  
**Aural Mood:** Energetic, rhythmic, arcade suspense with punchy, satisfying trading clicks and fanfare.

---

## 1. Adaptive / Dynamic Music Layers

Rather than a looping static MP3, **Stonks Duel** uses an **adaptive 3-stage dynamic soundtrack** that builds suspense as the 20-turn match nears its climax:

```
  TURNS 01 - 10 (EARLY MATCH)    ──►   TURNS 11 - 18 (MID MATCH)    ──►   TURNS 19 - 20 (CLIMAX DUEL)
  - Lo-Fi Chiptune Drum Beat          - Driving Bassline & FM Synth       - Frantic Arpeggios & Clock Tick
  - Relaxed, analytical groove         - High-energy trading tempo          - Maximum tension before finish
```

### Godot Audio Implementation (`ChiptuneAudioManager.gd`)
* All 3 music stems (Drums, Bass, Lead Arpeggio) play simultaneously in sync, routed to separate audio buses.
* The game smoothly fades their volume (`linear_to_db`) as `current_turn` advances:
  * **Turns 1–10:** Drums ($0\text{dB}$), Bass ($-60\text{dB}$), Arpeggios ($-60\text{dB}$).
  * **Turns 11–18:** Drums ($0\text{dB}$), Bass ($0\text{dB}$), Arpeggios ($-60\text{dB}$).
  * **Turns 19–20:** Drums ($0\text{dB}$), Bass ($0\text{dB}$), Arpeggios ($0\text{dB}$).

---

## 2. Audio Bus Routing & Sidechain Ducking

```
  ┌─────────────────────────────────────────────────────────────┐
  │                        MASTER BUS                           │
  ├──────────────────────────────┬──────────────────────────────┤
  │          BGM BUS             │           SFX BUS            │
  │     (Dynamic Ducking)        │       (Priority Audio)       │
  ├──────────────┬───────────────┼──────────────┬───────────────┤
  │ BGM: Drums   │ BGM: Synth    │ SFX: UI      │ SFX: Alerts   │
  └──────────────┴───────────────┴──────────────┴───────────────┘
```

### Sidechain Ducking Rule
* When a high-priority alert SFX plays (e.g. `sfx_match_found.wav`, `sfx_elastic_warp.wav`, `sfx_victory_fanfare.wav`), the `BGM BUS` is automatically ducked by **$-8\text{dB}$ for $0.6\text{seconds}$** to guarantee crisp audio readability.

---

## 3. Complete SFX Sound Matrix

| Sound File | Description & Synthesis | Pitch Randomizer Range | Target Vol (dB) |
| :--- | :--- | :---: | :---: |
| `sfx_ui_click.wav` | Crisp 16-bit blip on menu navigation | $0.95 - 1.05$ | $-6\text{dB}$ |
| `sfx_queue_radar.wav` | Ambient submarine chiptune ping (every 3s) | $1.00$ | $-12\text{dB}$ |
| `sfx_match_found.wav` | Explosive arcade brass fanfare with boom | $1.00$ | $0\text{dB}$ |
| `sfx_draw_handle.wav` | Short bubble pop when dragging price handles | $0.90 - 1.10$ | $-8\text{dB}$ |
| `sfx_elastic_warp.wav` | Comical rubber-band twang on flatline rejection | $0.98 - 1.02$ | $-2\text{dB}$ |
| `sfx_trade_buy.wav` | Ascending 3-tone arpeggio chime (C-E-G) | $1.00$ | $-3\text{dB}$ |
| `sfx_trade_short.wav` | Descending 3-tone retro saw pulse (G-Eb-C) | $1.00$ | $-3\text{dB}$ |
| `sfx_turn_ready.wav` | Clean metallic checkmark latch click | $1.00$ | $-4\text{dB}$ |
| `sfx_timer_tick.wav` | Urgent wooden clock tick ($3\text{s}, 2\text{s}, 1\text{s}$) | $1.00 - 1.15$ | $-2\text{dB}$ |
| `sfx_coin_spill.wav` | Rapid succession of 16-bit gold coins landing | $0.85 - 1.20$ | $-4\text{dB}$ |
| `sfx_victory_fanfare.wav`| Full 4-measure victory triumph theme | $1.00$ | $+2\text{dB}$ |
