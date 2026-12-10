"""Builds App Store screenshots (1320x2868, 6.9") from raw simulator shots.

    python3 tool/store_frames.py <raw_dir> <out_dir>

raw_dir holds 1.png..6.png in the order of SHOTS below.
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 1320, 2868
FONT = '/System/Library/Fonts/Supplemental/Arial Bold.ttf'

# (background, caption per language)
SHOTS = [
    ('#2E7DA6', {'tr': 'Odaklan,\ndünyan büyüsün', 'en': 'Focus and\nwatch your world grow'}),
    ('#2F5D50', {'tr': 'Basit bir sayaç,\nderin odak', 'en': 'A simple timer,\ndeep focus'}),
    ('#A9744F', {'tr': 'Arkadaşlarınla\nkafede çalış', 'en': 'Study with friends\nin a cozy café'}),
    ('#3B6EA5', {'tr': 'Dünyayı dolaş,\nşehirleri topla', 'en': 'Travel the world,\ncollect cities'}),
    ('#5B5B8F', {'tr': 'İlerlemeni\ntakip et', 'en': 'Track your\nprogress'}),
    ('#8A5A7A', {'tr': 'Karakterini\nkendin tasarla', 'en': 'Design your\nown character'}),
]


def frame(raw, bg, text):
    o = Image.new('RGB', (W, H), bg)
    d = ImageDraw.Draw(o)
    f = ImageFont.truetype(FONT, 104)
    y = 170
    for line in text.split('\n'):
        tw = d.textlength(line, font=f)
        d.text(((W - tw) / 2, y), line, font=f, fill='white')
        y += 128
    s = 0.78
    shot = Image.open(raw).convert('RGB').resize((int(W * s), int(H * s)), Image.LANCZOS)
    r = 90
    mask = Image.new('L', shot.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *shot.size), r, fill=255)
    x, top = (W - shot.width) // 2, 520
    shadow = Image.new('L', (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle((x, top + 20, x + shot.width, top + 20 + shot.height), r, fill=110)
    o.paste(Image.new('RGB', (W, H), 'black'), (0, 0), shadow.filter(ImageFilter.GaussianBlur(30)))
    o.paste(shot, (x, top), mask)
    return o


def main():
    raw, out = sys.argv[1], sys.argv[2]
    for lang in ('tr', 'en'):
        os.makedirs(f'{out}/{lang}', exist_ok=True)
        for i, (bg, caps) in enumerate(SHOTS, 1):
            frame(f'{raw}/{i}.png', bg, caps[lang]).save(f'{out}/{lang}/{i}.png')


if __name__ == '__main__':
    main()
