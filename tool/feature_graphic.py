"""Builds the Google Play feature graphic (1024x500).

    python3 tool/feature_graphic.py <lang> <out.png>

Uses the app icon and two world scenes from docs/store/raw.
"""
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 1024, 500
BOLD = '/System/Library/Fonts/Supplemental/Arial Bold.ttf'
REG = '/System/Library/Fonts/Supplemental/Arial.ttf'
TAG = {
    'tr': 'Odaklan, dünyan büyüsün',
    'en': 'Focus and watch your world grow',
}


def card(path, box, size):
    im = Image.open(path).convert('RGB').crop(box).resize(size, Image.LANCZOS)
    mask = Image.new('L', size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *size), 28, fill=255)
    return im, mask


def main(lang, out):
    o = Image.new('RGB', (W, H))
    d = ImageDraw.Draw(o)
    top, bottom = (36, 98, 170), (18, 50, 110)
    for y in range(H):
        t = y / H
        d.line([(0, y), (W, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(top, bottom)))

    # Two world scenes on the right, the back one a little higher.
    size = (250, 400)
    for path, box, x, y in [
        (('docs/store/raw_en/3.png' if lang == 'en' else 'docs/store/raw/4.png'), (60, 700, 1260, 2620), 735, 40),
        (('docs/store/raw_en/1.png' if lang == 'en' else 'docs/store/raw/1.png'), (60, 600, 1260, 2520), 520, 80),
    ]:
        im, mask = card(path, box, size)
        sh = Image.new('L', (W, H), 0)
        sh.paste(mask, (x + 8, y + 14))
        o.paste((10, 30, 50), (0, 0), sh.filter(ImageFilter.GaussianBlur(14)))
        o.paste(im, (x, y), mask)

    icon = Image.open('assets/branding/icon.png').convert('RGBA').resize((132, 132), Image.LANCZOS)
    m = Image.new('L', icon.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, *icon.size), 30, fill=255)
    o.paste(icon, (60, 92), m)

    d.text((60, 258), 'Focus: Study Mate', font=ImageFont.truetype(BOLD, 48), fill='white')
    f = ImageFont.truetype(REG, 30)
    words, line, y = TAG[lang].split(), '', 340
    for w in words:  # wrap to the left column
        test = (line + ' ' + w).strip()
        if d.textlength(test, font=f) > 420 and line:
            d.text((62, y), line, font=f, fill=(225, 238, 247))
            line, y = w, y + 40
        else:
            line = test
    d.text((62, y), line, font=f, fill=(225, 238, 247))
    o.save(out)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
