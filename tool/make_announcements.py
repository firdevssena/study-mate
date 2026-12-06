"""Cabin announcements for group flights: a two-tone chime, then a voice
through a little PA speaker. Voices from Google Translate text-to-speech.

    python3 tool/make_announcements.py

Writes assets/audio/rooms/announce/<lang>_<moment>.m4a for moments
takeoff, cruise, layover, landing; the Turkish set also says it in English,
like real bilingual announcements.
"""

import os
import subprocess
import tempfile
import wave

import numpy as np

SR = 22050
OUT = 'assets/audio/rooms/announce'

TEXT = {
    'tr': {
        'takeoff': ('Yelda', 'Sayın yolcularımız, Study Mate Havayolları\'na hoş geldiniz. '
                    'Kemerlerinizi bağlayınız, kalkışa hazırlanıyoruz. Odaklı ve keyifli bir uçuş dileriz.'),
        'cruise': ('Yelda', 'Seyir irtifamıza ulaştık. Kemer işaretleri kapatılmıştır. '
                   'Çalışmalarınızda başarılar dileriz.'),
        'layover': ('Yelda', 'Kısa bir molaya giriyoruz. Ayaklarınızı uzatabilir, biraz su içebilirsiniz.'),
        'landing': ('Yelda', 'İnişe geçiyoruz. Lütfen masalarınızı kapatınız ve koltuk arkalıklarınızı '
                    'dik konuma getiriniz. Bizi tercih ettiğiniz için teşekkür ederiz.'),
    },
    'en': {
        'takeoff': ('Samantha', 'Ladies and gentlemen, welcome aboard Study Mate Airlines. '
                    'Please fasten your seatbelts, we are preparing for take off. Have a focused flight.'),
        'cruise': ('Samantha', 'We have reached our cruising altitude. The seatbelt sign is now off. '
                   'Good luck with your studies.'),
        'layover': ('Samantha', 'We are now taking a short break. Feel free to stretch your legs and have some water.'),
        'landing': ('Samantha', 'We are starting our descent. Please stow your tables and bring your seat '
                    'backs to the upright position. Thank you for flying with us.'),
    },
}


def say(text, voice):
    """Google's neural voice, sentence by sentence (its limit is ~200 chars)."""
    import re
    import urllib.parse
    import urllib.request
    lang = 'tr' if voice == 'Yelda' else 'en-GB'
    out = []
    with tempfile.TemporaryDirectory() as d:
        for i, s in enumerate(re.split(r'(?<=[.!?])\s+', text.strip())):
            url = ('https://translate.google.com/translate_tts?ie=UTF-8&client=tw-ob&tl='
                   + lang + '&q=' + urllib.parse.quote(s))
            req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
            mp3, wav = os.path.join(d, f'{i}.mp3'), os.path.join(d, f'{i}.wav')
            open(mp3, 'wb').write(urllib.request.urlopen(req).read())
            subprocess.run(['ffmpeg', '-loglevel', 'error', '-i', mp3, '-filter:a', 'atempo=0.94',
                            '-ar', str(SR), '-ac', '1', wav], check=True)
            with wave.open(wav) as w:
                out.append(np.frombuffer(w.readframes(w.getnframes()), '<i2') / 32768)
            out.append(np.zeros(int(0.25 * SR)))
    return np.concatenate(out)


def say_mac(text, voice):
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, 'v.wav')
        subprocess.run(['say', '-v', voice, '-r', '165', '-o', p, '--file-format=WAVE',
                        f'--data-format=LEI16@{SR}', text], check=True)
        with wave.open(p) as w:
            return np.frombuffer(w.readframes(w.getnframes()), '<i2') / 32768


def chime():
    """Ding-dong: a high and a lower bell tone."""
    out = []
    for hz, dur in ((659.3, 0.55), (523.3, 1.1)):
        t = np.arange(int(dur * SR)) / SR
        tone = sum(a * np.sin(2 * np.pi * hz * k * t) for k, a in ((1, 1), (2, 0.25), (3, 0.08)))
        out.append(tone * np.exp(-t * 3.2) * np.minimum(1, t / 0.01))
    return np.concatenate(out) * 0.5


def pa(x):
    """A small cabin speaker: band-limited, a touch of drive (gentler)."""
    f = np.fft.rfftfreq(x.size, 1 / SR)
    g = (f / (f + 350)) / (1 + (f / 3400) ** 4)
    y = np.fft.irfft(np.fft.rfft(x) * g, x.size)
    y = np.tanh(y * 1.4) / np.tanh(1.4)
    return y


def write_m4a(path, x):
    x = x / np.max(np.abs(x)) * 0.8
    with tempfile.TemporaryDirectory() as d:
        w = os.path.join(d, 'a.wav')
        with wave.open(w, 'wb') as fh:
            fh.setnchannels(1)
            fh.setsampwidth(2)
            fh.setframerate(SR)
            fh.writeframes((x * 32767).astype('<i2').tobytes())
        subprocess.run(['afconvert', '-f', 'm4af', '-d', 'aac', '-b', '64000', w, path], check=True)
    print(path, os.path.getsize(path) // 1024, 'KB')


def main():
    os.makedirs(OUT, exist_ok=True)
    gap = np.zeros(int(0.35 * SR))
    for lang, moments in TEXT.items():
        for moment, (voice, text) in moments.items():
            parts = [chime(), gap, pa(say(text, voice))]
            if lang == 'tr':  # then in English, as on real flights
                ev, et = TEXT['en'][moment]
                parts += [np.zeros(int(0.6 * SR)), pa(say(et, ev))]
            parts.append(np.zeros(int(0.4 * SR)))
            write_m4a(os.path.join(OUT, f'{lang}_{moment}.m4a'), np.concatenate(parts))


if __name__ == '__main__':
    main()
