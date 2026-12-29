import math
import os
import random
import shutil
import struct
import subprocess
import wave

SAMPLE_RATE = 22050
OUT_BGM = "client/assets/audio/bgm"
OUT_SFX = "client/assets/audio/sfx"


def note_freq(midi: float) -> float:
    return 440.0 * (2.0 ** ((midi - 69.0) / 12.0))


def clamp(v: float) -> float:
    return max(-1.0, min(1.0, v))


def square(phase: float, duty: float = 0.5) -> float:
    return 1.0 if (phase % 1.0) < duty else -1.0


def saw(phase: float) -> float:
    return 2.0 * (phase % 1.0) - 1.0


def triangle(phase: float) -> float:
    p = phase % 1.0
    return 4.0 * p - 1.0 if p < 0.5 else 3.0 - 4.0 * p


def sine(phase: float) -> float:
    return math.sin(2.0 * math.pi * phase)


def fm_bell(phase: float, ratio: float = 2.0, index: float = 1.8) -> float:
    return math.sin(2.0 * math.pi * phase + index * math.sin(2.0 * math.pi * phase * ratio))


def save_wav(path: str, samples: list[float]) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.88 / peak if peak > 0.88 else 1.0
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for s in samples:
            val = int(clamp(s * scale) * 32767.0)
            frames.extend(struct.pack("<h", val))
        wf.writeframes(bytes(frames))
    print(f"wrote {path} ({len(samples)/SAMPLE_RATE:.2f}s, {os.path.getsize(path)/1024:.1f} KB)")


def maybe_convert_ogg(wav_path: str) -> None:
    if not shutil.which("ffmpeg"):
        return
    ogg_path = wav_path.rsplit(".", 1)[0] + ".ogg"
    res = subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-i", wav_path, "-c:a", "libvorbis", "-q:a", "4", ogg_path],
        check=False,
    )
    if res.returncode == 0:
        os.remove(wav_path)
        print(f"converted {ogg_path} ({os.path.getsize(ogg_path)/1024:.1f} KB)")


def add_kick(buf: list[float], start: float, amp: float = 0.65) -> None:
    i0 = int(start * SAMPLE_RATE)
    dur = int(0.14 * SAMPLE_RATE)
    phase = 0.0
    for n in range(dur):
        idx = i0 + n
        if idx >= len(buf):
            break
        t = n / SAMPLE_RATE
        freq = 140.0 * math.exp(-t * 24.0) + 42.0
        phase += freq / SAMPLE_RATE
        env = math.exp(-t * 20.0)
        buf[idx] += sine(phase) * env * amp


def add_snare(buf: list[float], start: float, amp: float = 0.30, rng: random.Random | None = None) -> None:
    r = rng or random.Random(7)
    i0 = int(start * SAMPLE_RATE)
    dur = int(0.11 * SAMPLE_RATE)
    phase = 0.0
    for n in range(dur):
        idx = i0 + n
        if idx >= len(buf):
            break
        t = n / SAMPLE_RATE
        phase += 190.0 / SAMPLE_RATE
        env = math.exp(-t * 28.0)
        noise = r.uniform(-1.0, 1.0)
        buf[idx] += (noise * 0.72 + triangle(phase) * 0.28) * env * amp


def add_hat(buf: list[float], start: float, open_hat: bool = False, amp: float = 0.14, rng: random.Random | None = None) -> None:
    r = rng or random.Random(13)
    i0 = int(start * SAMPLE_RATE)
    dur = int((0.12 if open_hat else 0.035) * SAMPLE_RATE)
    decay = 22.0 if open_hat else 78.0
    for n in range(dur):
        idx = i0 + n
        if idx >= len(buf):
            break
        t = n / SAMPLE_RATE
        env = math.exp(-t * decay)
        buf[idx] += r.uniform(-1.0, 1.0) * env * amp


def add_note(buf: list[float], start: float, dur: float, midi: float, wave_fn, amp: float = 0.25, decay: float = 4.0) -> None:
    i0 = int(start * SAMPLE_RATE)
    length = int(dur * SAMPLE_RATE)
    freq = note_freq(midi)
    phase = 0.0
    for n in range(length):
        idx = i0 + n
        if idx >= len(buf):
            break
        t = n / SAMPLE_RATE
        attack = min(1.0, t / 0.008)
        release = min(1.0, (dur - t) / 0.025) if dur > 0.04 else 1.0
        env = attack * release * math.exp(-t * decay)
        phase += freq / SAMPLE_RATE
        buf[idx] += wave_fn(phase) * env * amp


def gen_lobby_prep() -> None:
    bpm = 120.0
    beat = 60.0 / bpm
    bars = 8
    total = beat * 4.0 * bars
    buf = [0.0] * int(total * SAMPLE_RATE)
    rng = random.Random(42)

    # D minor confident arcade "fighter select / trading terminal" progression
    roots = [38, 38, 41, 43, 38, 38, 45, 43]
    bass_pattern = [
        (0.0, 0), (0.75, 0), (1.5, 12), (2.0, 0), (3.0, 7), (3.5, 10),
    ]
    stabs = [
        [(0.0, 0.35, (62, 65, 69)), (1.5, 0.25, (62, 65, 69))],
        [(0.5, 0.25, (62, 65, 69)), (2.0, 0.40, (64, 67, 72))],
        [(0.0, 0.35, (65, 69, 72)), (2.5, 0.25, (65, 69, 72))],
        [(0.0, 0.35, (67, 70, 74)), (1.5, 0.25, (69, 72, 76))],
    ]
    lead_hook = [
        (0.0, 0.45, 74), (0.5, 0.45, 77), (1.0, 0.90, 79), (2.5, 0.45, 77), (3.0, 0.70, 74),
        (4.0, 0.45, 72), (4.5, 0.45, 74), (5.0, 0.90, 77), (6.5, 0.45, 74), (7.0, 0.70, 72),
    ]

    for bar in range(bars):
        t0 = bar * 4.0 * beat
        root = roots[bar]

        # Tight arcade select beat
        for b in range(4):
            add_kick(buf, t0 + b * beat, 0.50 if b % 2 == 0 else 0.38)
            add_hat(buf, t0 + (b + 0.5) * beat, b == 3, 0.075, rng)
        add_snare(buf, t0 + 1.0 * beat, 0.18, rng)
        add_snare(buf, t0 + 3.0 * beat, 0.18, rng)

        # Subtle market ticker pulse on 8th notes
        for step in range(8):
            tick_pitch = 93 if step % 2 == 0 else 98
            add_note(buf, t0 + step * 0.5 * beat, 0.03, tick_pitch, sine, 0.028, 65.0)

        # Syncopated bassline
        for off, semi in bass_pattern:
            add_note(buf, t0 + off * beat, 0.42 * beat, root + semi, lambda p: triangle(p) * 0.75 + saw(p) * 0.25, 0.28, 5.2)

        # Crisp FM synth chord stabs
        for off, dur, chord in stabs[bar % 4]:
            for n in chord:
                add_note(buf, t0 + off * beat, dur * beat, n, lambda p: fm_bell(p, 2.0, 0.75), 0.055, 6.0)

    # Catchy hook plays on bars 4-7 so intro breathes cleanly
    for rep in [0, 1]:
        offset = (rep * 8.0 + 4.0) * beat if rep == 0 else 20.0 * beat
        if offset + 7.5 * beat <= total:
            for b, d, m in lead_hook:
                add_note(buf, offset + b * beat, d * beat, m, lambda p: fm_bell(p, 1.5, 0.65), 0.13, 3.8)

    path = os.path.join(OUT_BGM, "bgm_lobby_prep.wav")
    save_wav(path, buf)
    maybe_convert_ogg(path)


def gen_duel_stems() -> None:
    bpm = 128.0
    beat = 60.0 / bpm
    bars = 8
    total = beat * 4.0 * bars
    n_samples = int(total * SAMPLE_RATE)
    base_buf = [0.0] * n_samples
    intense_buf = [0.0] * n_samples
    rng = random.Random(101)

    roots = [40, 40, 43, 45, 40, 40, 47, 45]  # E minor driving arcade progression
    motif = [
        (0.0, 0.45, 12), (0.5, 0.45, 15), (1.0, 0.45, 19), (2.0, 0.45, 17), (2.5, 0.45, 15), (3.0, 0.80, 12),
    ]

    for bar in range(bars):
        t0 = bar * 4.0 * beat
        root = roots[bar]

        # Base stem: tight drums + steady pulse
        for b in range(4):
            add_kick(base_buf, t0 + b * beat, 0.58)
            add_hat(base_buf, t0 + (b + 0.5) * beat, b == 3, 0.11, rng)
        add_snare(base_buf, t0 + 1.0 * beat, 0.26, rng)
        add_snare(base_buf, t0 + 3.0 * beat, 0.26, rng)
        for step in range(8):
            add_note(base_buf, t0 + step * 0.5 * beat, 0.36 * beat, root, triangle, 0.28, 5.0)

        # Intense stem (final 5 turns): smooth, groovy FM lift without harsh 16th-note spam
        for step in range(8):
            if step % 2 == 0:
                add_hat(intense_buf, t0 + step * 0.5 * beat, False, 0.055, rng)
            bass_m = root + (12 if step % 2 == 1 else 0)
            add_note(intense_buf, t0 + step * 0.5 * beat, 0.36 * beat, bass_m, lambda p: triangle(p) * 0.7 + fm_bell(p, 2.0, 0.45) * 0.3, 0.15, 5.5)

        if bar % 2 == 1:
            for off, dur, semi in motif:
                add_note(intense_buf, t0 + off * beat, dur * beat, root + 24 + semi, lambda p: fm_bell(p, 2.0, 0.55), 0.10, 4.8)

    p1 = os.path.join(OUT_BGM, "bgm_duel_base.wav")
    p2 = os.path.join(OUT_BGM, "bgm_duel_intense.wav")
    save_wav(p1, base_buf)
    save_wav(p2, intense_buf)
    maybe_convert_ogg(p1)
    maybe_convert_ogg(p2)


def gen_sfx() -> None:
    def mk(dur: float) -> list[float]:
        return [0.0] * int(dur * SAMPLE_RATE)

    # 1. UI Click
    b = mk(0.065)
    add_note(b, 0.0, 0.055, 84, lambda p: square(p, 0.5), 0.38, 26.0)
    save_wav(os.path.join(OUT_SFX, "sfx_ui_click.wav"), b)

    # 2. Match Found Fanfare
    b = mk(0.75)
    add_kick(b, 0.0, 0.65)
    for i, m in enumerate([60, 64, 67, 72]):
        add_note(b, i * 0.085, 0.38, m, lambda p: saw(p) * 0.6 + square(p, 0.5) * 0.4, 0.24, 3.2)
    add_note(b, 0.30, 0.42, 79, lambda p: fm_bell(p, 2.0, 1.5), 0.26, 2.8)
    save_wav(os.path.join(OUT_SFX, "sfx_match_found.wav"), b)

    # 3. Turn Ready / Lock Latch
    b = mk(0.16)
    add_note(b, 0.0, 0.06, 72, lambda p: square(p, 0.5), 0.28, 20.0)
    add_note(b, 0.05, 0.10, 84, lambda p: triangle(p) * 0.6 + square(p, 0.25) * 0.4, 0.34, 16.0)
    save_wav(os.path.join(OUT_SFX, "sfx_turn_ready.wav"), b)

    # 4. Timer Tick (5..1 countdown)
    b = mk(0.075)
    add_note(b, 0.0, 0.05, 88, lambda p: triangle(p), 0.42, 34.0)
    add_note(b, 0.0, 0.03, 96, lambda p: square(p, 0.25), 0.18, 45.0)
    save_wav(os.path.join(OUT_SFX, "sfx_timer_tick.wav"), b)

    # 5. Draw Handle Pop
    b = mk(0.08)
    phase = 0.0
    for n in range(len(b)):
        t = n / SAMPLE_RATE
        f = 320.0 + 480.0 * (t / 0.08)
        phase += f / SAMPLE_RATE
        b[n] = sine(phase) * math.exp(-t * 32.0) * 0.42
    save_wav(os.path.join(OUT_SFX, "sfx_draw_handle.wav"), b)

    # 6. Elastic Warp (flatline CV rejection)
    b = mk(0.36)
    phase = 0.0
    for n in range(len(b)):
        t = n / SAMPLE_RATE
        f = 220.0 + math.sin(t * 48.0) * 85.0 * math.exp(-t * 5.0) - t * 140.0
        phase += max(60.0, f) / SAMPLE_RATE
        b[n] = saw(phase) * math.exp(-t * 6.5) * 0.36
    save_wav(os.path.join(OUT_SFX, "sfx_elastic_warp.wav"), b)

    # 7. Carousel Swipe
    b = mk(0.14)
    rng = random.Random(21)
    prev = 0.0
    for n in range(len(b)):
        t = n / SAMPLE_RATE
        env = math.sin(math.pi * (t / 0.14))
        alpha = 0.18 + 0.55 * (t / 0.14)
        raw = rng.uniform(-1.0, 1.0)
        prev = prev + alpha * (raw - prev)
        b[n] = prev * env * 0.38
    save_wav(os.path.join(OUT_SFX, "sfx_carousel_swipe.wav"), b)

    # 8. Slider Tick
    b = mk(0.035)
    add_note(b, 0.0, 0.025, 92, lambda p: square(p, 0.25), 0.22, 55.0)
    save_wav(os.path.join(OUT_SFX, "sfx_slider_tick.wav"), b)

    # 9. Trade Buy (ascending C-E-G)
    b = mk(0.30)
    for i, m in enumerate([72, 76, 79]):
        add_note(b, i * 0.065, 0.15, m, lambda p: fm_bell(p, 2.0, 0.8), 0.32, 9.0)
    save_wav(os.path.join(OUT_SFX, "sfx_trade_buy.wav"), b)

    # 10. Trade Short (descending G-Eb-C)
    b = mk(0.30)
    for i, m in enumerate([67, 63, 60]):
        add_note(b, i * 0.065, 0.15, m, lambda p: saw(p) * 0.55 + square(p, 0.5) * 0.45, 0.25, 10.0)
    save_wav(os.path.join(OUT_SFX, "sfx_trade_short.wav"), b)

    # 11. Coin Spill (profit close / reward burst)
    b = mk(0.46)
    for i, m in enumerate([88, 93, 91, 96, 95, 100]):
        add_note(b, i * 0.055, 0.14, m, lambda p: fm_bell(p, 3.0, 1.0), 0.26, 12.0)
    save_wav(os.path.join(OUT_SFX, "sfx_coin_spill.wav"), b)

    # 12. Loss Close
    b = mk(0.28)
    for i, m in enumerate([55, 50]):
        add_note(b, i * 0.08, 0.16, m, lambda p: saw(p), 0.28, 10.0)
    save_wav(os.path.join(OUT_SFX, "sfx_loss_close.wav"), b)

    # 13. Victory Fanfare
    b = mk(1.15)
    seq = [
        (0.00, 0.14, 72), (0.14, 0.14, 76), (0.28, 0.14, 79),
        (0.42, 0.18, 84), (0.60, 0.12, 79), (0.72, 0.42, 84),
    ]
    for st, dr, m in seq:
        add_note(b, st, dr, m, lambda p: square(p, 0.5) * 0.55 + fm_bell(p, 2.0, 1.0) * 0.45, 0.26, 2.5)
    add_note(b, 0.72, 0.42, 72, triangle, 0.28, 2.0)
    add_note(b, 0.72, 0.42, 76, triangle, 0.22, 2.0)
    save_wav(os.path.join(OUT_SFX, "sfx_victory_fanfare.wav"), b)

    # 14. Defeat Sting
    b = mk(0.95)
    seq = [(0.00, 0.20, 62), (0.20, 0.20, 60), (0.40, 0.20, 58), (0.60, 0.34, 53)]
    for st, dr, m in seq:
        add_note(b, st, dr, m, lambda p: saw(p) * 0.5 + triangle(p) * 0.5, 0.26, 2.4)
    save_wav(os.path.join(OUT_SFX, "sfx_defeat.wav"), b)


if __name__ == "__main__":
    gen_lobby_prep()
    gen_duel_stems()
    gen_sfx()
    print("ALL AUDIO GENERATED")
