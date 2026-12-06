"""Focus sounds and music, all synthesised here (no licences to track).

    python3 tool/make_focus_sounds.py

Writes seamless loops to assets/audio/focus/<id>.m4a:
  nature: rain, forest, ocean, fire, underwater, space, brown
  music:  piano, lofi, pad
"""

import os
import subprocess
import tempfile
import wave

import numpy as np

SR = 32000
OUT = 'assets/audio/focus'
rng = np.random.default_rng(7)


# ---------------------------------------------------------------- helpers
def noise(n):
    return rng.standard_normal(n)


def shape(x, fn):
    """Filters x by a gain curve over frequency (Hz -> gain)."""
    f = np.fft.rfftfreq(x.size, 1 / SR)
    return np.fft.irfft(np.fft.rfft(x) * fn(np.maximum(f, 1)), x.size)


def pink(n):
    return shape(noise(n), lambda f: 1 / np.sqrt(f))


def brown(n):
    return shape(noise(n), lambda f: 1 / f)


def band(x, lo, hi):
    return shape(x, lambda f: (f / (f + lo)) / (1 + (f / hi) ** 4))


def norm(x, peak=0.8):
    return x / (np.max(np.abs(x)) + 1e-9) * peak


def lfo(n, hz, phase=0.0):
    t = np.arange(n) / SR
    return 0.5 + 0.5 * np.sin(2 * np.pi * hz * t + phase)


def env(n, a, d):
    """Attack / exponential decay envelope, in seconds."""
    t = np.arange(n) / SR
    return np.minimum(1, t / max(a, 1e-4)) * np.exp(-t / d)


def add(dst, src, at):
    at = int(at)
    end = min(dst.size, at + src.size)
    if at < dst.size:
        dst[at:end] += src[: end - at]


def loop(x, fade=3.0):
    """Makes the end flow into the start: crossfade the tail over the head."""
    k = int(fade * SR)
    w = np.linspace(0, 1, k)
    head = x[:k] * w + x[-k:] * (1 - w)
    return np.concatenate([head, x[k:-k]])


def write(name, x):
    x = norm(loop(x), 0.85)
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, f'{name}.m4a')
    with tempfile.TemporaryDirectory() as d:
        w = os.path.join(d, 'a.wav')
        st = np.stack([x, np.roll(x, int(0.011 * SR))], 1) if x.ndim == 1 else x
        with wave.open(w, 'wb') as fh:
            fh.setnchannels(2)
            fh.setsampwidth(2)
            fh.setframerate(SR)
            fh.writeframes((st * 32767).astype('<i2').tobytes())
        subprocess.run(['afconvert', '-f', 'm4af', '-d', 'aac', '-b', '96000', w, path], check=True)
    print(path, os.path.getsize(path) // 1024, 'KB')


# ---------------------------------------------------------------- nature
def rain(sec=63):
    n = sec * SR
    x = band(pink(n), 300, 9000) * 0.5
    x += band(brown(n), 60, 800) * 0.25 * norm(lfo(n, 0.05) + 0.5)
    for _ in range(sec * 40):  # drops on leaves and roof
        d = band(noise(int(0.02 * SR)), 1500, 8000) * env(int(0.02 * SR), 0.0005, 0.004)
        add(x, d * rng.uniform(0.05, 0.25), rng.uniform(0, n - SR))
    return x


def chirp(base):
    """A small bird: a few quick frequency-swept notes."""
    out = []
    for _ in range(rng.integers(2, 6)):
        dur = rng.uniform(0.05, 0.14)
        m = int(dur * SR)
        t = np.arange(m) / SR
        f0 = base * rng.uniform(0.9, 1.3)
        sweep = f0 * (1 + rng.uniform(-0.35, 0.35) * t / dur)
        ph = 2 * np.pi * np.cumsum(sweep) / SR
        out.append(np.sin(ph) * np.sin(np.pi * t / dur) ** 2)
        out.append(np.zeros(int(rng.uniform(0.03, 0.09) * SR)))
    return np.concatenate(out)


def forest(sec=64):
    n = sec * SR
    wind = band(pink(n), 150, 2500) * norm(lfo(n, 0.07) * lfo(n, 0.031, 1) + 0.15) * 0.35
    x = wind
    for _ in range(sec // 2):
        add(x, chirp(rng.choice([2600, 3300, 4100])) * rng.uniform(0.04, 0.12), rng.uniform(0, n - 2 * SR))
    return x


def ocean(sec=64):
    n = sec * SR
    x = np.zeros(n)
    t = 0.0
    while t < sec:
        length = rng.uniform(6, 10)
        m = int(length * SR)
        k = np.linspace(0, 1, m)
        swell = np.sin(np.pi * k) ** 1.5 * (1 + 0.6 * np.exp(-((k - 0.45) / 0.08) ** 2))
        add(x, band(pink(m), 120, 5000) * swell * rng.uniform(0.6, 1), t * SR)
        t += length * 0.7
    return x + band(brown(n), 40, 300) * 0.15


def fire(sec=62):
    n = sec * SR
    x = band(brown(n), 50, 900) * 0.5
    for _ in range(sec * 25):  # crackles
        m = int(rng.uniform(0.002, 0.012) * SR)
        c = band(noise(m), 800, 9000) * env(m, 0.0002, 0.002)
        add(x, c * rng.uniform(0.1, 0.8), rng.uniform(0, n - SR))
    for _ in range(sec // 3):  # pops
        m = int(0.05 * SR)
        add(x, band(noise(m), 300, 3000) * env(m, 0.0005, 0.01) * 1.2, rng.uniform(0, n - SR))
    return x


def underwater(sec=62):
    n = sec * SR
    x = band(brown(n), 30, 400) * 0.6 * norm(lfo(n, 0.06) + 0.6)
    for _ in range(sec * 3):  # bubble streams
        at = rng.uniform(0, n - SR)
        for j in range(rng.integers(2, 7)):
            m = int(0.06 * SR)
            t = np.arange(m) / SR
            f = rng.uniform(500, 1400) * (1 + 3 * t)
            b = np.sin(2 * np.pi * np.cumsum(f) / SR) * env(m, 0.002, 0.018)
            add(x, b * rng.uniform(0.05, 0.15), at + j * rng.uniform(0.05, 0.15) * SR)
    return x


def space(sec=64):
    n = sec * SR
    t = np.arange(n) / SR
    hum = sum(np.sin(2 * np.pi * f * t + p) * a for f, a, p in
              ((55, 1, 0), (82.5, 0.5, 1), (110.3, 0.35, 2), (164.9, 0.15, 3)))
    hum *= 0.25 * (0.7 + 0.3 * lfo(n, 0.05))
    air = band(pink(n), 200, 1500) * 0.15 * lfo(n, 1 / 16)
    return hum + air


def brown_noise(sec=60):
    return band(brown(sec * SR), 25, 1200)


# ---------------------------------------------------------------- music
def note(hz):
    return 440 * 2 ** ((hz - 69) / 12)


def piano_tone(midi, dur, vel=0.5):
    """A soft felt-piano-like tone: a few decaying partials, slightly stretched."""
    m = int(dur * SR)
    t = np.arange(m) / SR
    f = note(midi)
    x = np.zeros(m)
    for k, a in ((1, 1), (2, 0.45), (3, 0.2), (4, 0.12), (5, 0.06)):
        fk = f * k * (1 + 0.0004 * k * k)
        x += a * np.sin(2 * np.pi * fk * t) * np.exp(-t * (0.6 + 0.9 * k))
    hammer = band(noise(m), 1000, 5000) * env(m, 0.0005, 0.006) * 0.05
    return (x + hammer) * np.minimum(1, t / 0.006) * vel


def reverb(x, mix=0.3):
    out = x.copy()
    for d, g in ((0.031, 0.5), (0.047, 0.45), (0.071, 0.4), (0.113, 0.35), (0.173, 0.3), (0.29, 0.22)):
        out[int(d * SR):] += x[: -int(d * SR)] * g * mix * 2
    return out


CHORDS = [  # Cmaj7, Am7, Fmaj7, G6 — warm and unhurried
    (48, [60, 64, 67, 71]),
    (45, [57, 60, 64, 67]),
    (41, [57, 60, 64, 65]),
    (43, [59, 62, 64, 67]),
]


def piano(sec=64):
    bar = 4.0
    n = int(sec * SR)
    x = np.zeros(n + 6 * SR)
    for i in range(int(sec / bar)):
        root, chord = CHORDS[i % 4]
        t0 = i * bar
        add(x, piano_tone(root, 6, 0.35), t0 * SR)
        for j, nt in enumerate(rng.permutation(chord)):  # gently rolled
            add(x, piano_tone(nt, 5, 0.22), (t0 + j * 0.09) * SR)
        for k in range(rng.integers(2, 4)):  # a little melody
            nt = rng.choice(chord) + 12
            add(x, piano_tone(int(nt), 3, 0.18), (t0 + 1 + k * rng.choice([0.5, 1.0])) * SR)
    return reverb(x[:n], 0.45)


def lofi(sec=64):
    bpm = 75
    beat = 60 / bpm
    n = int(sec * SR)
    x = np.zeros(n + 4 * SR)
    bars = int(sec / (4 * beat))
    for i in range(bars):
        root, chord = CHORDS[i % 4]
        t0 = i * 4 * beat
        for nt in chord:
            add(x, piano_tone(nt, 4 * beat, 0.16), t0 * SR)
        add(x, piano_tone(root - 12, 4 * beat, 0.3), t0 * SR)
        for b in range(4):
            tb = t0 + b * beat
            if b in (0, 2):  # soft kick
                m = int(0.25 * SR)
                tt = np.arange(m) / SR
                add(x, np.sin(2 * np.pi * (50 + 60 * np.exp(-tt * 30)) * tt) * np.exp(-tt * 12) * 0.5, tb * SR)
            else:  # brushed snare
                m = int(0.18 * SR)
                add(x, band(noise(m), 1200, 6000) * env(m, 0.002, 0.05) * 0.12, tb * SR)
            for h in (0, 0.5):  # hats, swung
                m = int(0.04 * SR)
                add(x, band(noise(m), 6000, 12000) * env(m, 0.0005, 0.01) * 0.05,
                    (tb + h * beat + (0.04 if h else 0)) * SR)
    x = x[:n]
    vinyl = band(pink(n), 1000, 6000) * 0.012
    for _ in range(sec * 4):
        add(vinyl, noise(40) * 0.08, rng.uniform(0, n - 100))
    return reverb(shape(x, lambda f: 1 / (1 + (f / 4500) ** 2)), 0.3) + vinyl


def pad(sec=64):
    n = int(sec * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    bar = 8.0
    for i in range(int(sec / bar) + 1):
        _, chord = CHORDS[i % 4]
        k = np.clip((t - i * bar) / bar, -0.5, 1.5)
        w = np.where((k > -0.5) & (k < 1.5), np.sin(np.pi * (k + 0.5) / 2) ** 2, 0)
        for nt in chord:
            f = note(nt - 12)
            for det in (-0.12, 0.0, 0.11):
                x += w * np.sin(2 * np.pi * f * (1 + det / 100) * t) * 0.08
    return reverb(shape(x, lambda f: 1 / (1 + (f / 1800) ** 2)), 0.5)


if __name__ == '__main__':
    for name, fn in (('rain', rain), ('forest', forest), ('ocean', ocean), ('fire', fire),
                     ('underwater', underwater), ('space', space), ('brown', brown_noise),
                     ('piano', piano), ('lofi', lofi), ('pad', pad)):
        write(name, fn())
