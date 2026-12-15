# Dev only: builds the marketing screenshots for both stores from the raw
# simulator shots.
#   python3 tool/store_art.py
# Writes docs/store/art/{appstore,play}/{tr,en}/1-6.png
#   appstore: 1290x2796 (iPhone 6.7"), play: 1080x2160 (2:1, Play's limit).
import math, pathlib
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = pathlib.Path(__file__).resolve().parents[1]
FONT = '/System/Library/Fonts/Avenir Next.ttc'
HEAVY, DEMI, MED = 8, 2, 5

def font(size, idx):
    return ImageFont.truetype(FONT, int(size), index=idx)

# (raw shot, top colour, bottom colour, accent, dark text?, angle, tr, en)
SLIDES = [
    (1, '#0E6BA8', '#5BD1D7', '#FFD166', False, 0,
     ('Odaklan.\nDünyanı büyüt.', 'Her odak seansı akvaryumuna\nyeni bir canlı ekler'),
     ('Focus.\nGrow your world.', 'Every focus session adds\na new creature to your aquarium')),
    (2, '#6C4BD8', '#C59BFF', '#FFE08A', False, -7,
     ('5 dünya,\nsonsuz motivasyon', 'Akvaryum, uzay istasyonu, kasaba,\nhayvanat bahçesi ve Dünya Turu'),
     ('5 worlds,\nendless motivation', 'Aquarium, space station, town,\nzoo and a trip around the world')),
    (3, '#103B5C', '#2E86AB', '#FFB347', False, 7,
     ('Çalışırken\ndünyayı gez', 'Her seans seni yeni bir şehre uçurur'),
     ('Travel the world\nwhile you study', 'Every session flies you to a new city')),
    (4, '#F7E3C4', '#F2B880', '#B5542B', True, 0,
     ('Arkadaşlarınla\nbirlikte çalış', 'Sanal kafede aynı masada, aynı anda odaklan'),
     ('Study together\nwith friends', 'Open a room and focus at the same time')),
    (5, '#FFD6E0', '#FF8FAB', '#7A1F3D', True, -7,
     ('Karakterini\ntasarla', 'Saç, kıyafet, aksesuar ve yüz ifadeleri'),
     ('Design your\ncharacter', 'Hair, outfits, accessories and expressions')),
    (6, '#1B2A41', '#3E5C76', '#F4C95D', False, 7,
     ('Pasaportunu\ndamgalarla doldur', 'Gittiğin her şehir bir anı olarak kalır'),
     ('Fill your passport\nwith stamps', 'Every city you visit becomes a memory')),
]
BADGES = {'tr': (('17', 'dil'), ('%100', 'ücretsiz')), 'en': (('17', 'languages'), ('100%', 'free'))}


def hexc(h, a=255):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


def gradient(w, h, top, bot):
    t, b = hexc(top), hexc(bot)
    col = Image.new('RGBA', (1, h))
    for y in range(h):
        k = y / (h - 1)
        col.putpixel((0, y), tuple(int(t[i] + (b[i] - t[i]) * k) for i in range(4)))
    return col.resize((w, h))


def glow(canvas, xy, r, color, alpha):
    layer = Image.new('RGBA', canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    x, y = xy
    d.ellipse((x - r, y - r, x + r, y + r), fill=hexc(color, alpha))
    canvas.alpha_composite(layer.filter(ImageFilter.GaussianBlur(r * 0.45)))


def phone(shot, width):
    """A modern phone body around the screenshot."""
    s = shot.convert('RGBA')
    sw = int(width * 0.94)
    sh = int(s.height * sw / s.width)
    s = s.resize((sw, sh), Image.LANCZOS)
    bez = (width - sw) // 2
    w, h = width, sh + 2 * bez
    r = int(width * 0.15)
    body = Image.new('RGBA', (w + 12, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(body)
    # side buttons
    d.rounded_rectangle((0, int(h * 0.2), 10, int(h * 0.27)), 4, fill=(40, 40, 46, 255))
    d.rounded_rectangle((0, int(h * 0.29), 10, int(h * 0.36)), 4, fill=(40, 40, 46, 255))
    d.rounded_rectangle((w + 2, int(h * 0.25), w + 12, int(h * 0.34)), 4, fill=(40, 40, 46, 255))
    d.rounded_rectangle((6, 0, w + 6, h), r, fill=(22, 22, 26, 255))
    d.rounded_rectangle((8, 2, w + 4, h - 2), r - 2, outline=(90, 90, 100, 255), width=3)
    mask = Image.new('L', s.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, sw, sh), r - bez, fill=255)
    body.paste(s, (6 + bez, bez), mask)
    return body


def shadowed(img, blur, alpha):
    a = img.split()[3].point(lambda v: v * alpha // 255)
    sh = Image.new('RGBA', (img.width + blur * 4, img.height + blur * 4), (0, 0, 0, 0))
    sh.paste(Image.new('RGBA', img.size, (10, 15, 30, 255)), (blur * 2, blur * 2), a)
    sh = sh.filter(ImageFilter.GaussianBlur(blur))
    sh.alpha_composite(img, (blur * 2, blur * 2 - blur // 2))
    return sh


def laurel(d, cx, cy, size, color, flip):
    """A half wreath: leaves along an arc."""
    sgn = -1 if flip else 1
    for i in range(7):
        a = math.radians(200 - i * 22) if not flip else math.radians(-20 + i * 22)
        x = cx + math.cos(a) * size
        y = cy - math.sin(a) * size * 1.1
        lw, lh = size * 0.16, size * 0.34
        leaf = Image.new('RGBA', (int(lh * 2), int(lh * 2)), (0, 0, 0, 0))
        ImageDraw.Draw(leaf).ellipse((lh - lw / 2, lh * 0.3, lh + lw / 2, lh * 1.0), fill=color)
        rot = math.degrees(a) + (90 if not flip else -90) + sgn * 25
        leaf = leaf.rotate(-rot + 90, resample=Image.BICUBIC)
        d._image.alpha_composite(leaf, (int(x - lh), int(y - lh)))


def badge(canvas, cx, cy, big, small, color, scale):
    d = ImageDraw.Draw(canvas)
    size = 110 * scale
    laurel(d, cx - size * 0.15, cy + size * 0.1, size, color, False)
    laurel(d, cx + size * 0.15, cy + size * 0.1, size, color, True)
    f1, f2 = font(62 * scale, HEAVY), font(30 * scale, DEMI)
    d.text((cx, cy - 8 * scale), big, font=f1, fill=color, anchor='ms')
    d.text((cx, cy + 34 * scale), small, font=f2, fill=color, anchor='ms')


def render(n, W, H, lang):
    raw, top, bot, acc, dark, ang, tr, en = SLIDES[n]
    title, sub = tr if lang == 'tr' else en
    k = W / 1290
    c = gradient(W, H, top, bot)
    glow(c, (int(W * 0.85), int(H * 0.12)), int(W * 0.45), '#FFFFFF', 70)
    glow(c, (int(W * 0.1), int(H * 0.75)), int(W * 0.5), acc, 60)
    ink = (28, 30, 40, 255) if dark else (255, 255, 255, 255)
    d = ImageDraw.Draw(c)
    y = int(150 * k * (H / W) / (2796 / 1290))
    tf = font(118 * k, HEAVY)
    for line in title.split('\n'):
        d.text((W // 2, y), line, font=tf, fill=ink, anchor='mt')
        y += int(132 * k)
    y += int(24 * k)
    sf = font(50 * k, MED)
    for line in sub.split('\n'):
        d.text((W // 2, y), line, font=sf, fill=ink[:3] + (225,), anchor='mt')
        y += int(64 * k)
    if n == 0:
        # honest facts only: language count and price
        pf = font(40 * k, DEMI)
        labels = [f'{b} {s}' for b, s in BADGES[lang]]
        ws = [d.textlength(t, font=pf) + 100 * k for t in labels]
        gap = 28 * k
        x = (W - sum(ws) - gap) / 2
        ph = int(84 * k)
        y += int(20 * k)
        for t, w in zip(labels, ws):
            pill = Image.new('RGBA', (int(w), ph), (0, 0, 0, 0))
            pd = ImageDraw.Draw(pill)
            pd.rounded_rectangle((0, 0, w - 1, ph - 1), ph // 2, fill=(255, 255, 255, 55), outline=(255, 255, 255, 150), width=3)
            pd.ellipse((28 * k, ph / 2 - 9 * k, 46 * k, ph / 2 + 9 * k), fill=hexc(acc))
            pd.text((60 * k, ph / 2), t, font=pf, fill=(255, 255, 255, 255), anchor='lm')
            c.alpha_composite(pill, (int(x), y))
            x += w + gap
        y += ph
    y += int(60 * k)
    shot = Image.open(ROOT / 'docs/store' / ('raw' if lang == 'tr' else 'raw_en') / f'{raw}.png')
    pw = int(W * (0.74 if ang == 0 else 0.78))
    p = shadowed(phone(shot, pw), int(30 * k), 150)
    if ang:
        p = p.rotate(ang, resample=Image.BICUBIC, expand=True)
    px = (W - p.width) // 2 + int((-40 if ang > 0 else 40 if ang < 0 else 0) * k)
    c.alpha_composite(p, (px, y))
    return c.convert('RGB')


for store, (W, H) in {'appstore': (1290, 2796), 'play': (1080, 2160)}.items():
    for lang in ('tr', 'en'):
        out = ROOT / 'docs/store/art' / store / lang
        out.mkdir(parents=True, exist_ok=True)
        for n in range(len(SLIDES)):
            render(n, W, H, lang).save(out / f'{n + 1}.png')
print('done')
