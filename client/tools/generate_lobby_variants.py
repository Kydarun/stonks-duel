import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
import generate_audio as g

OUT_DIR = "client/assets/audio/bgm"


def gen_v1_funky() -> None:
    bpm = 124.0
    beat = 60.0 / bpm
    bars = 8
    total = beat * 4.0 * bars
    buf = [0.0] * int(total * g.SAMPLE_RATE)
    rng = random.Random(201)

    # C minor bouncy game-show funk (Sonic 2 Chemical Plant / trading floor vibe)
    roots = [36, 36, 39, 41, 36, 36, 43, 41]
    slap = [
        (0.0, 0), (0.5, 12), (0.75, 10), (1.5, 0), (2.0, 7), (2.5, 10), (3.0, 12), (3.5, 7),
    ]
    chords = [
        (60, 63, 67, 70),
        (60, 63, 67, 70),
        (63, 67, 70, 74),
        (65, 68, 72, 75),
    ]
    hook = [
        (0.0, 0.4, 72), (0.5, 0.4, 75), (1.0, 0.4, 79), (1.5, 0.4, 77), (2.0, 0.8, 75), (3.0, 0.4, 72),
        (4.0, 0.4, 70), (4.5, 0.4, 72), (5.0, 0.8, 75), (6.0, 0.4, 74), (6.5, 0.4, 72), (7.0, 0.8, 67),
    ]

    for bar in range(bars):
        t0 = bar * 4.0 * beat
        root = roots[bar]
        for b in range(4):
            g.add_kick(buf, t0 + b * beat, 0.50)
            g.add_hat(buf, t0 + (b + 0.5) * beat, b == 1 or b == 3, 0.09, rng)
        g.add_snare(buf, t0 + 1.0 * beat, 0.22, rng)
        g.add_snare(buf, t0 + 3.0 * beat, 0.22, rng)
        for off, semi in slap:
            g.add_note(buf, t0 + off * beat, 0.34 * beat, root + semi, lambda p: g.fm_bell(p, 3.0, 1.35) * 0.6 + g.triangle(p) * 0.4, 0.26, 7.2)
        for stab_beat in [0.5, 2.5]:
            for n in chords[bar % 4]:
                g.add_note(buf, t0 + stab_beat * beat, 0.22 * beat, n, lambda p: g.square(p, 0.25), 0.048, 12.0)

    for offset in [4.0 * beat, 20.0 * beat]:
        for b, d, m in hook:
            g.add_note(buf, offset + b * beat, d * beat, m, lambda p: g.fm_bell(p, 2.0, 0.9), 0.14, 4.5)

    g.save_wav(os.path.join(OUT_DIR, "bgm_lobby_prep_v1_funky.wav"), buf)


def gen_v2_terminal() -> None:
    bpm = 114.0
    beat = 60.0 / bpm
    bars = 8
    total = beat * 4.0 * bars
    buf = [0.0] * int(total * g.SAMPLE_RATE)
    rng = random.Random(202)

    # A minor sleek cyberpunk trading terminal
    arps = [
        (57, 60, 64, 67, 71, 67, 64, 60),  # Am9
        (53, 57, 60, 64, 69, 64, 60, 57),  # FMaj9
        (55, 59, 62, 65, 69, 65, 62, 59),  # G9
        (52, 55, 59, 62, 67, 62, 59, 55),  # Em7
    ]
    roots = [33, 29, 31, 28]

    for bar in range(bars):
        t0 = bar * 4.0 * beat
        ci = bar % 4
        root = roots[ci]
        # Minimal crisp tech beat
        g.add_kick(buf, t0, 0.48)
        g.add_kick(buf, t0 + 1.5 * beat, 0.34)
        g.add_kick(buf, t0 + 2.0 * beat, 0.44)
        g.add_snare(buf, t0 + 1.0 * beat, 0.14, rng)
        g.add_snare(buf, t0 + 3.0 * beat, 0.14, rng)
        for step in range(8):
            g.add_hat(buf, t0 + step * 0.5 * beat, step == 7, 0.055 if step % 2 == 1 else 0.03, rng)

        # Warm pulsing sub bass
        for step in range(4):
            g.add_note(buf, t0 + step * beat, 0.85 * beat, root + 12, g.triangle, 0.30, 3.0)

        # Sparkling marimba FM arpeggio
        seq = arps[ci]
        for step in range(8):
            g.add_note(buf, t0 + step * 0.5 * beat, 0.42 * beat, seq[step], lambda p: g.fm_bell(p, 2.0, 0.55), 0.11, 6.2)

        # Subtle rising market-ticker blips on alternate bars
        if bar % 2 == 1:
            for k, m in enumerate([84, 88, 91]):
                g.add_note(buf, t0 + (2.5 + k * 0.25) * beat, 0.12 * beat, m, g.sine, 0.045, 22.0)

    g.save_wav(os.path.join(OUT_DIR, "bgm_lobby_prep_v2_terminal.wav"), buf)


def gen_v3_showdown() -> None:
    bpm = 118.0
    beat = 60.0 / bpm
    bars = 8
    total = beat * 4.0 * bars
    buf = [0.0] * int(total * g.SAMPLE_RATE)
    rng = random.Random(203)

    # G minor dramatic arcade pre-duel showdown
    roots = [43, 43, 39, 41, 43, 43, 38, 41]
    brass_hits = [
        (0.0, 0.45, (67, 70, 74)),
        (1.5, 0.30, (67, 70, 74)),
        (3.0, 0.35, (65, 69, 72)),
    ]
    call = [
        (0.0, 0.75, 79), (1.0, 0.35, 77), (1.5, 0.35, 74), (2.0, 1.4, 79),
        (4.0, 0.75, 82), (5.0, 0.35, 79), (5.5, 0.35, 77), (6.0, 1.4, 74),
    ]

    for bar in range(bars):
        t0 = bar * 4.0 * beat
        root = roots[bar]
        # Steady pre-fight heartbeat kick + snare build
        for b in range(4):
            g.add_kick(buf, t0 + b * beat, 0.56 if b == 0 else 0.42)
        g.add_snare(buf, t0 + 1.0 * beat, 0.18, rng)
        g.add_snare(buf, t0 + 3.0 * beat, 0.22, rng)
        if bar % 4 == 3:
            for s in [3.25, 3.5, 3.75]:
                g.add_snare(buf, t0 + s * beat, 0.16, rng)
        for step in range(8):
            g.add_hat(buf, t0 + step * 0.5 * beat, step == 6, 0.065, rng)

        # Driving low octave bass
        for step in range(8):
            m = root if step % 2 == 0 else root + 12
            g.add_note(buf, t0 + step * 0.5 * beat, 0.36 * beat, m, lambda p: g.triangle(p) * 0.7 + g.saw(p) * 0.3, 0.25, 6.0)

        # Punchy brass hits
        if bar % 2 == 0:
            for off, dur, chord in brass_hits:
                for n in chord:
                    g.add_note(buf, t0 + off * beat, dur * beat, n, lambda p: g.fm_bell(p, 1.0, 1.15) * 0.65 + g.saw(p) * 0.35, 0.065, 5.2)

    for offset in [8.0 * beat, 24.0 * beat]:
        for b, d, m in call:
            g.add_note(buf, offset + b * beat, d * beat, m, lambda p: g.fm_bell(p, 2.0, 0.8), 0.14, 3.2)

    g.save_wav(os.path.join(OUT_DIR, "bgm_lobby_prep_v3_showdown.wav"), buf)


if __name__ == "__main__":
    gen_v1_funky()
    gen_v2_terminal()
    gen_v3_showdown()
    print("ALL 3 LOBBY VARIANTS GENERATED")
