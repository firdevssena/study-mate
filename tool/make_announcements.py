"""Cabin announcements for group flights: a two-tone chime, then a voice
through a little PA speaker. Voice: Google AI Studio (Gemini 3.8 Flash TTS,
"Sulafat"), recorded once into tool/announcements_raw/<lang>_<moment>.wav with
the style "Experienced flight attendant on the cabin PA: warm, calm, natural,
gently smiling, unhurried, native pronunciation". To change a line, generate
its TEXT again there and replace the recording.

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

SR = 24000
RAW = 'tool/announcements_raw'
OUT = 'assets/audio/rooms/announce'

TEXT = {
    'tr': {
        'takeoff': ('Sayın yolcularımız, Focus: Study Mate Havayolları\'na hoş geldiniz. '
                    'Kemerlerinizi bağlayınız, kalkışa hazırlanıyoruz. Odaklı ve keyifli bir uçuş dileriz.'),
        'cruise': ('Seyir irtifamıza ulaştık. Kemer işaretleri kapatılmıştır. '
                   'Çalışmalarınızda başarılar dileriz.'),
        'layover': ('Kısa bir molaya giriyoruz. Ayaklarınızı uzatabilir, biraz su içebilirsiniz.'),
        'landing': ('İnişe geçiyoruz. Lütfen masalarınızı kapatınız ve koltuk arkalıklarınızı '
                    'dik konuma getiriniz. Bizi tercih ettiğiniz için teşekkür ederiz.'),
    },
    'en': {
        'takeoff': ('Ladies and gentlemen, welcome aboard Focus: Study Mate Airlines. '
                    'Please fasten your seatbelts, we are preparing for take off. Have a focused flight.'),
        'cruise': ('We have reached our cruising altitude. The seatbelt sign is now off. '
                   'Good luck with your studies.'),
        'layover': ('We are now taking a short break. Feel free to stretch your legs and have some water.'),
        'landing': ('We are starting our descent. Please stow your tables and bring your seat '
                    'backs to the upright position. Thank you for flying with us.'),
    },
}


def voice(lang, moment):
    """The recorded line, without the silence at its ends."""
    path = os.path.join(RAW, f'{lang}_{moment}.wav')
    pcm = subprocess.run(['ffmpeg', '-loglevel', 'error', '-i', path, '-ar', str(SR), '-ac', '1',
                          '-f', 's16le', '-'], check=True, capture_output=True).stdout
    x = np.frombuffer(pcm, '<i2') / 32768
    loud = np.flatnonzero(np.abs(x) > 0.01)
    pad = int(0.08 * SR)
    x = x[max(0, loud[0] - pad):loud[-1] + pad]
    return x / np.max(np.abs(x)) * 0.8


def chime():
    """Ding-dong: a high and a lower bell tone."""
    out = []
    for hz, dur in ((659.3, 0.55), (523.3, 1.1)):
        t = np.arange(int(dur * SR)) / SR
        tone = sum(a * np.sin(2 * np.pi * hz * k * t) for k, a in ((1, 1), (2, 0.25), (3, 0.08)))
        out.append(tone * np.exp(-t * 3.2) * np.minimum(1, t / 0.01))
    return np.concatenate(out) * 0.5


def pa(x):
    """A small cabin speaker: band-limited, barely any drive, so the voice stays natural."""
    f = np.fft.rfftfreq(x.size, 1 / SR)
    g = (f / (f + 180)) / (1 + (f / 6500) ** 4)
    y = np.fft.irfft(np.fft.rfft(x) * g, x.size)
    y = np.tanh(y * 1.1) / np.tanh(1.1)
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
        for moment in moments:
            parts = [chime(), gap, pa(voice(lang, moment))]
            if lang == 'tr':  # then in English, as on real flights
                parts += [np.zeros(int(0.6 * SR)), pa(voice('en', moment))]
            parts.append(np.zeros(int(0.4 * SR)))
            write_m4a(os.path.join(OUT, f'{lang}_{moment}.m4a'), np.concatenate(parts))


if __name__ == '__main__':
    main()
