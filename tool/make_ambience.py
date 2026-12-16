"""Room ambience loops, made from scratch so there is no licence to track.

  assets/audio/rooms/cabin.wav  airliner cabin: a broad low roar with a
                                faint engine drone that slowly beats
  assets/audio/rooms/cafe.wav   a busy café: murmured talk (synthesised
                                syllables, no real voice or word), cups,
                                spoons and the odd milk steamer

Both loops are built circularly (noise drawn in the frequency domain,
sounds that run past the end wrap to the start), so they repeat with no
seam.

    python3 tool/make_ambience.py [cafe]
"""

import os
import sys
import wave

import numpy as np

SR = 22050
OUT = 'assets/audio/rooms'
rng = np.random.default_rng(7)


def shaped_noise(seconds, gain_of_freq):
    """Periodic noise with the given magnitude curve (|H(f)|)."""
    n = int(seconds * SR)
    f = np.fft.rfftfreq(n, 1 / SR)
    spec = gain_of_freq(np.maximum(f, 1.0)) * np.exp(2j * np.pi * rng.random(f.size))
    spec[0] = 0
    x = np.fft.irfft(spec, n)
    return x / np.max(np.abs(x))


def circ_filter(x, gain_of_freq):
    f = np.fft.rfftfreq(x.size, 1 / SR)
    return np.fft.irfft(np.fft.rfft(x) * gain_of_freq(np.maximum(f, 1.0)), x.size)


def write(path, x, peak=0.5):
    x = x / np.max(np.abs(x)) * peak
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype('<i2').tobytes())
    print(path, f'{os.path.getsize(path) // 1024} KB')


def cabin(seconds=40):
    n = int(seconds * SR)
    t = np.arange(n) / SR
    # The roar: strongest around 100–400 Hz, falling off steeply above.
    roar = shaped_noise(
        seconds,
        lambda f: 1 / (1 + (f / 350) ** 2.2) * (f / (f + 40)),
    )
    # A little air hiss from the vents.
    hiss = shaped_noise(seconds, lambda f: np.exp(-((np.log(f / 3500)) ** 2) / 0.6))
    # Engine drone: two close tones beat slowly. Whole cycles per loop.
    def tone(hz):
        hz = round(hz * seconds) / seconds
        return np.sin(2 * np.pi * hz * t + rng.random() * 6.28)
    drone = tone(92) + 0.8 * tone(92.4) + 0.35 * tone(184.2) + 0.2 * tone(276)
    swell = 1 + 0.08 * np.sin(2 * np.pi * t * round(seconds / 13) / seconds)
    x = (roar + 0.05 * hiss + 0.06 * drone / 2.4) * swell
    write(f'{OUT}/cabin.wav', x, peak=0.6)


def murmur(seconds, pitch, formant_scale):
    """A made-up talker: a buzzing voice source shaped by drifting vowels, cut
    into syllables and phrases. No recording or speech synthesiser is used,
    so nobody's voice (or licence) is involved and no word is ever said."""
    n = int(seconds * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    vowels = [(730, 1090, 2440), (530, 1840, 2480), (390, 1990, 2550),
              (570, 840, 2410), (440, 1020, 2240), (300, 870, 2240), (500, 1500, 2500)]
    at = rng.uniform(0, 0.8)
    while at < seconds - 0.4:
        # One phrase: the pitch starts a little high and settles.
        syllables = int(rng.integers(4, 13))
        start = pitch * rng.uniform(1.0, 1.15)
        for k in range(syllables):
            length = rng.uniform(0.11, 0.24)
            m = int(length * SR)
            i = int(at * SR)
            if i + m >= n:
                break
            u = t[:m]
            f0 = start * (1 - 0.18 * k / syllables) * rng.uniform(0.94, 1.07)
            glide = 1 + rng.uniform(-0.06, 0.06) * u / length
            phase = 2 * np.pi * np.cumsum(f0 * glide) / SR
            v, w = (vowels[j] for j in rng.integers(0, len(vowels), 2))
            mix = u / length
            y = np.zeros(m)
            for h in range(1, int(3400 / f0) + 1):
                f = h * f0
                g = np.zeros(m)
                for a, (x0, x1) in enumerate(zip(v, w)):
                    c = (x0 + (x1 - x0) * mix) * formant_scale
                    g += (1.0, 0.55, 0.2)[a] / (1 + ((f - c) / (70 + 25 * a)) ** 2)
                y += (g + 0.02) / h ** 0.6 * np.sin(h * phase)
            # Soft onset and release, and a breath of consonant noise.
            env = np.sin(np.pi * np.minimum(1, u / length)) ** 0.7
            out[i:i + m] += y * env * rng.uniform(0.5, 1)
            if rng.random() < 0.45:
                c = int(0.05 * SR)
                noise = np.diff(rng.standard_normal(c + 1)) * np.hanning(c)
                j = max(0, i - c // 2)
                out[j:j + c] += noise[: n - j] * 0.12
            at += length * rng.uniform(0.85, 1.1)
        at += rng.uniform(0.35, 1.8)  # listening, sipping
    return out / max(1e-9, np.max(np.abs(out)))


def clink(length=0.35, base=None):
    """A cup or spoon: a few inharmonic partials that ring briefly."""
    t = np.arange(int(length * SR)) / SR
    base = base or rng.uniform(1800, 3200)
    y = sum(
        a * np.sin(2 * np.pi * base * r * t) * np.exp(-t * d)
        for r, a, d in [(1, 1, 18), (2.32, 0.5, 26), (3.7, 0.3, 34), (5.1, 0.15, 40)]
    )
    return y * rng.uniform(0.3, 1)


def steamer(length=3.0):
    n = int(length * SR)
    y = shaped_noise(length, lambda f: np.exp(-((np.log(f / 4200)) ** 2) / 0.25))
    env = np.minimum(1, np.arange(n) / (0.3 * SR)) * np.minimum(1, (n - np.arange(n)) / (0.6 * SR))
    return y * env


def add_wrapped(dst, clip, at):
    idx = (np.arange(clip.size) + at) % dst.size
    np.add.at(dst, idx, clip)


def cafe(seconds=48):
    n = int(seconds * SR)
    babble = np.zeros(n)
    # Many overlapping talkers, each with their own voice and distance.
    for k in range(15):
        deep = k % 2 == 0
        y = murmur(
            rng.uniform(22, 34),
            rng.uniform(95, 140) if deep else rng.uniform(170, 235),
            rng.uniform(0.94, 1.04) if deep else rng.uniform(1.08, 1.2),
        )
        add_wrapped(babble, y * rng.uniform(0.12, 0.7), int(rng.random() * n))
    # Blur the talk: soften highs and lows, then a room reverb.
    babble = circ_filter(babble, lambda f: (f / (f + 180)) / (1 + (f / 1300) ** 2.5))
    rt = np.arange(int(1.1 * SR)) / SR
    ir = rng.standard_normal(rt.size) * np.exp(-rt * 5.5)
    ir[0] = 2.5
    ir_full = np.zeros(n)
    ir_full[: ir.size] = ir
    babble = np.fft.irfft(np.fft.rfft(babble) * np.fft.rfft(ir_full), n)
    babble /= np.max(np.abs(babble))

    room = shaped_noise(seconds, lambda f: 1 / (1 + (f / 500) ** 1.5))
    things = np.zeros(n)
    for _ in range(26):
        c = clink()
        if rng.random() < 0.3:  # a spoon stirring: a quick run of clinks
            base = rng.uniform(2400, 3400)
            c = np.concatenate([np.concatenate([clink(0.12, base) * 0.4, np.zeros(int(0.05 * SR))]) for _ in range(5)])
        add_wrapped(things, c, int(rng.random() * n))
    for _ in range(2):
        add_wrapped(things, steamer() * 0.12, int(rng.random() * n))
    things = circ_filter(things, lambda f: 1 / (1 + (f / 6000) ** 2))
    x = babble + 0.08 * room + 0.12 * things / max(1e-9, np.max(np.abs(things)))
    write(f'{OUT}/cafe.wav', x, peak=0.5)


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    if 'cafe' not in sys.argv[1:]:
        cabin()
    cafe()
