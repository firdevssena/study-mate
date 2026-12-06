"""Room ambience loops, made from scratch so there is no licence to track.

  assets/audio/rooms/cabin.wav  airliner cabin: a broad low roar with a
                                faint engine drone that slowly beats
  assets/audio/rooms/cafe.wav   a busy café: murmured talk (macOS voices,
                                blurred until no word is clear), cups,
                                spoons and the odd milk steamer

Both loops are built circularly (noise drawn in the frequency domain,
sounds that run past the end wrap to the start), so they repeat with no
seam. macOS only (uses `say`).

    python3 tool/make_ambience.py
"""

import os
import subprocess
import tempfile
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


def say_clip(text, voice, rate):
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, 'v.wav')
        subprocess.run(
            ['say', '-v', voice, '-r', str(rate), '-o', p,
             '--file-format=WAVE', f'--data-format=LEI16@{SR}', text],
            check=True,
        )
        with wave.open(p) as w:
            y = np.frombuffer(w.readframes(w.getnframes()), '<i2') / 32768
    return y


LINES = [
    ('Yelda', 'Bugün sınav nasıl geçti, anlatsana biraz. Bence çok iyi gitti ama son soru zordu.'),
    ('Yelda', 'Bir latte alabilir miyim, yulaf sütüyle lütfen. Yanında da bir kurabiye.'),
    ('Yelda', 'Hafta sonu kampa gidiyoruz, sen de gelsene, çok eğlenceli olacak.'),
    ('Yelda', 'Bu kitabı bitirdim sonunda, gerçekten çok güzeldi, sana da öneririm.'),
    ('Daniel', 'I honestly think we should meet again on Thursday and go through the notes.'),
    ('Samantha', 'Can I get a flat white and a blueberry muffin, please? Thanks so much.'),
    ('Flo (İngilizce (ABD))', 'No way, she actually said that? I would have laughed so hard.'),
    ('Eddy (İngilizce (BK))', 'The train was late again this morning, so I just walked here.'),
    ('Reed (İngilizce (ABD))', 'Yeah, the project is almost done, we only need the slides now.'),
    ('Sandy (İngilizce (ABD))', 'Oh, I love this song, they played it at the wedding last summer.'),
    ('Shelley (İngilizce (BK))', 'Shall we sit by the window? It is lovely and sunny over there.'),
    ('Alice', 'Allora ci vediamo domani mattina al solito posto, va bene?'),
    ('Anna', 'Ich nehme noch einen Cappuccino, der war wirklich sehr lecker.'),
    ('Eddy (Fransızca (Fransa))', 'Tu as vu le film hier soir? Moi je me suis endormi au milieu.'),
    ('Flo (İspanyolca (İspanya))', 'Mañana tengo examen de historia y todavía no he empezado.'),
    ('Grandpa (İngilizce (ABD))', 'Back in my day this place was a little bookshop, you know.'),
]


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
    voices = [None] * len(LINES)
    babble = np.zeros(n)
    # Many overlapping talkers, each at its own distance.
    for k in range(70):
        i = k % len(LINES)
        if voices[i] is None:
            v, text = LINES[i]
            try:
                voices[i] = say_clip(text, v, 175)
            except subprocess.CalledProcessError:
                voices[i] = say_clip(text, 'Samantha', 175)
        y = voices[i]
        # Speed and pitch vary a little: resample.
        r = rng.uniform(0.85, 1.15)
        y = np.interp(np.arange(0, y.size, r), np.arange(y.size), y)
        add_wrapped(babble, y * rng.uniform(0.15, 0.6), int(rng.random() * n))
    # Blur the words: soften highs and lows, then a room reverb.
    babble = circ_filter(babble, lambda f: (f / (f + 180)) / (1 + (f / 1800) ** 2.5))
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
    write(f'{OUT}/cafe.wav', x, peak=0.6)


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    cabin()
    cafe()
