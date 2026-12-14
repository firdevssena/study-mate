"""Builds App Store screenshots (1320x2868, 6.9") from raw simulator shots.

    python3 tool/store_frames.py <raw_dir> <out_dir>

raw_dir holds 1.png..6.png:
  1 focus screen, 2 world picker, 3 World Tour map, 4 café room,
  5 character editor, 6 passport.
Writes <out_dir>/<lang>/1.png..6.png for every language in TEXT.
"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 1320, 2868
AVENIR = '/System/Library/Fonts/Avenir Next.ttc'
INK = (20, 35, 63)
SUB = (52, 66, 92)


def font(size, weight='heavy'):
    return ImageFont.truetype(AVENIR, size, index={'heavy': 8, 'bold': 0, 'demi': 2, 'medium': 5}[weight])


TEXT = {
    'tr': {
        1: ('Odaklan.\nDünyan büyüsün.', 'Her odak seansı dünyana\nyeni bir şey ekler.'),
        2: ('5 dünya,\ntek hedef', ''),
        3: ('Dünyayı dolaş', ''),
        4: ('Arkadaşlarınla\nçalış', ''),
        5: ('Karakterini\ntasarla', ''),
        6: ('Şehirleri topla', ''),
        'features': ['Odak sayacı', '5 farklı dünya', 'Arkadaşlarla oda', 'Kilit ekranı sayacı', 'Widget'],
        'badges': ('Tamamen\nücretsiz', '17 dil\ndesteği'),
        'city': ('İstanbul', 'Pasaportuna yeni damga · 25 dk odak'),
        'coffee': ('Asude sana kahve yolladı', 'Molada bir kahveye ne dersin?'),
        'cafe': ('Online kafede çalış', 'Arkadaşlarınla aynı masada odaklan'),
        'fly': ('Online birlikte uç', 'Aynı uçakta, aynı rotada çalışın'),
        'moods': ['Gülümseme', 'Kahkaha', 'Göz kırpma'],
        'passport': ('19 şehir · 7 kıta', 'Her seans yeni bir uçuş'),
    },
    'en': {
        1: ('Focus.\nWatch your\nworld grow.', 'Every focus session adds\nsomething new to your world.'),
        2: ('5 worlds,\none goal', ''),
        3: ('Travel the world', ''),
        4: ('Study with\nfriends', ''),
        5: ('Design your\ncharacter', ''),
        6: ('Collect cities', ''),
        'features': ['Focus timer', '5 different worlds', 'Rooms with friends', 'Lock screen timer', 'Widgets'],
        'badges': ('Free\nto use', '17\nlanguages'),
        'city': ('Istanbul', 'New passport stamp · 25 min focus'),
        'coffee': ('Asude sent you a coffee', 'How about a coffee break?'),
        'cafe': ('Study in an online café', 'Focus at the same table as friends'),
        'fly': ('Fly together online', 'Same plane, same route, same focus'),
        'moods': ['Smile', 'Grin', 'Wink'],
        'passport': ('19 cities · 7 continents', 'Every session is a new flight'),
    },
}


def gradient(top, bottom, size=(W, H)):
    im = Image.new('RGB', size)
    d = ImageDraw.Draw(im)
    for y in range(size[1]):
        t = y / size[1]
        d.line([(0, y), (size[0], y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(top, bottom)))
    return im


def aurora(base, blobs):
    """A modern mesh-like background: soft blurred colour blobs on a base."""
    k = 8
    sm = Image.new('RGB', (W // k, H // k), base)
    d = ImageDraw.Draw(sm)
    for (x, y, r, c) in blobs:
        d.ellipse(((x - r) / k, (y - r) / k, (x + r) / k, (y + r) / k), fill=c)
    sm = sm.filter(ImageFilter.GaussianBlur(60))
    return sm.resize((W, H), Image.BICUBIC)


def rounded(im, r):
    m = Image.new('L', im.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, im.width - 1, im.height - 1), r, fill=255)
    out = im.convert('RGBA')
    out.putalpha(m)
    return out


def phone(shot_path, width):
    """A dark-bezel phone with the screenshot inside."""
    shot = Image.open(shot_path).convert('RGB')
    bez = round(width * 0.035)
    sw = width - 2 * bez
    sh = round(shot.height * sw / shot.width)
    screen = rounded(shot.resize((sw, sh), Image.LANCZOS), round(sw * 0.12))
    body = Image.new('RGBA', (width, sh + 2 * bez), (0, 0, 0, 0))
    d = ImageDraw.Draw(body)
    d.rounded_rectangle((0, 0, width - 1, body.height - 1), round(width * 0.14), fill=(22, 24, 30, 255))
    d.rounded_rectangle((3, 3, width - 4, body.height - 4), round(width * 0.14) - 3, outline=(90, 94, 104, 255), width=3)
    body.alpha_composite(screen, (bez, bez))
    return body


def place(canvas, im, x, y, angle=0, shadow=0.35):
    if angle:
        im = im.rotate(angle, resample=Image.BICUBIC, expand=True)
    sh = Image.new('RGBA', canvas.size, (0, 0, 0, 0))
    a = im.getchannel('A').point(lambda v: int(v * shadow))
    blob = Image.new('RGBA', im.size, (10, 20, 45, 0))
    blob.putalpha(a)
    sh.alpha_composite(blob, (int(x + 20), int(y + 40)))
    canvas.alpha_composite(sh.filter(ImageFilter.GaussianBlur(40)))
    canvas.alpha_composite(im, (int(x), int(y)))


def headline(d, text, x, y, size=118, color=INK, center=False, weight='heavy'):
    f = font(size, weight)
    for line in text.split('\n'):
        tw = d.textlength(line, font=f)
        d.text(((W - tw) / 2 if center else x, y), line, font=f, fill=color)
        y += round(size * 1.12)
    return y


def card(canvas, x, y, w, title, body, accent=(36, 98, 170), icon=None):
    """A white rounded card like the app's own sheets."""
    h = 210 if body else 140
    c = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(c)
    d.rounded_rectangle((0, 0, w - 1, h - 1), 44, fill=(255, 255, 255, 250))
    d.ellipse((36, h / 2 - 46, 128, h / 2 + 46), fill=accent)
    if icon:
        icon(d, 82, h / 2, (255, 255, 255))
    d.text((158, 42 if body else 46), title, font=font(50, 'bold'), fill=INK)
    if body:
        d.text((158, 112), body, font=font(40, 'medium'), fill=SUB)
    place(canvas, c, x, y, shadow=0.25)


# Tiny line icons drawn with shapes (no emoji fonts needed).
def i_watch(d, cx, cy, c, s=1.0):
    r = 26 * s
    d.ellipse((cx - r, cy - r + 4, cx + r, cy + r + 4), outline=c, width=round(6 * s))
    d.rectangle((cx - 7 * s, cy - r - 10 * s, cx + 7 * s, cy - r - 2 * s), fill=c)
    d.line((cx, cy + 4, cx + 12 * s, cy - 8 * s), fill=c, width=round(6 * s))


def i_globe(d, cx, cy, c, s=1.0):
    r = 28 * s
    d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=c, width=round(6 * s))
    d.ellipse((cx - r * 0.45, cy - r, cx + r * 0.45, cy + r), outline=c, width=round(5 * s))
    d.line((cx - r, cy, cx + r, cy), fill=c, width=round(5 * s))


def i_people(d, cx, cy, c, s=1.0):
    for dx, k in ((-14, 0.85), (14, 1.0)):
        x = cx + dx * s
        d.ellipse((x - 10 * s * k, cy - 26 * s, x + 10 * s * k, cy - 6 * s), fill=c)
        d.pieslice((x - 20 * s * k, cy - 2 * s, x + 20 * s * k, cy + 34 * s), 180, 360, fill=c)


def i_lock(d, cx, cy, c, s=1.0):
    d.arc((cx - 16 * s, cy - 32 * s, cx + 16 * s, cy), 180, 360, fill=c, width=round(6 * s))
    d.rounded_rectangle((cx - 24 * s, cy - 12 * s, cx + 24 * s, cy + 24 * s), 6 * s, fill=c)


def i_grid(d, cx, cy, c, s=1.0):
    for dx in (-14, 14):
        for dy in (-14, 14):
            d.rounded_rectangle((cx + dx * s - 11 * s, cy + dy * s - 11 * s, cx + dx * s + 11 * s, cy + dy * s + 11 * s), 4 * s, fill=c)


def i_cup(d, cx, cy, c, s=1.0):
    d.rounded_rectangle((cx - 22 * s, cy - 16 * s, cx + 14 * s, cy + 22 * s), 8 * s, fill=c)
    d.arc((cx + 4 * s, cy - 8 * s, cx + 30 * s, cy + 14 * s), 270, 90, fill=c, width=round(6 * s))


def i_plane(d, cx, cy, c, s=1.0):
    d.polygon([(cx - 30 * s, cy + 4 * s), (cx + 30 * s, cy - 4 * s), (cx + 30 * s, cy + 4 * s)], fill=c)
    d.polygon([(cx - 4 * s, cy), (cx + 10 * s, cy - 26 * s), (cx + 16 * s, cy)], fill=c)
    d.polygon([(cx - 4 * s, cy + 2 * s), (cx + 10 * s, cy + 26 * s), (cx + 16 * s, cy + 2 * s)], fill=c)


def laurel(im, cx, cy, side, c):
    """One laurel branch curving up beside a badge (side -1 left, 1 right)."""
    R = 175
    d = ImageDraw.Draw(im)
    pts = []
    for i in range(8):
        t = i / 7
        th = math.radians(115 + 130 * t)  # bottom round to top, on the left
        x = cx + side * -math.cos(th) * R * -1 if False else cx + (R * math.cos(th)) * (1 if side < 0 else -1)
        y = cy - R * math.sin(th) * -1
        pts.append((x, y, th))
    d.line([(x, y) for x, y, _ in pts], fill=c, width=6)
    for k, (x, y, th) in enumerate(pts[1:]):
        for flip in (1, -1):
            leaf = Image.new('RGBA', (40, 80), (0, 0, 0, 0))
            ImageDraw.Draw(leaf).ellipse((8, 10, 32, 70), fill=c)
            ang = math.degrees(th) * (1 if side < 0 else -1) + (0 if side < 0 else 180) - 90 + flip * 35
            lr = leaf.rotate(ang, expand=True, resample=Image.BICUBIC)
            off = 22
            nx, ny = math.cos(th) * (1 if side < 0 else -1), math.sin(th)
            px, py = x + nx * off * flip, y + ny * off * flip
            im.alpha_composite(lr, (int(px - lr.width / 2), int(py - lr.height / 2)))


def f1(raw, tx):
    im = aurora((12, 22, 52), [(1100, 300, 700, (40, 90, 200)), (200, 2400, 800, (30, 120, 170)), (1200, 2500, 600, (90, 60, 190))]).convert('RGBA')
    d = ImageDraw.Draw(im)
    y = headline(d, tx[1][0], 90, 170, 124, color=(255, 255, 255))
    f = font(56, 'medium')
    for line in tx[1][1].split('\n'):
        d.text((92, y + 30), line, font=f, fill=(190, 206, 236))
        y += 72
    place(im, phone(f'{raw}/1.png', 900), 660, 800, angle=-12)
    icons = [i_watch, i_globe, i_people, i_lock, i_grid]
    y = 1500
    for ic, label in zip(icons, tx['features']):
        d = ImageDraw.Draw(im)
        d.ellipse((90, y, 220, y + 130), fill=(255, 255, 255, 235))
        ic(d, 155, y + 65, (36, 98, 170), 1.25)
        d.text((250, y + 30), label, font=font(52, 'demi'), fill=(255, 255, 255))
        y += 190
    return im


def f2(raw, tx):
    im = aurora((244, 248, 252), [(150, 300, 650, (178, 236, 226)), (1250, 900, 700, (190, 214, 255)), (300, 2500, 800, (206, 240, 232)), (1200, 2700, 600, (214, 206, 255))]).convert('RGBA')
    d = ImageDraw.Draw(im)
    headline(d, tx[2][0], 0, 160, 124, center=True)
    for k, label in enumerate(tx['badges']):
        cx = W / 2 + (-300 if k == 0 else 300)
        laurel(im, cx, 720, -1, INK + (255,))
        laurel(im, cx, 720, 1, INK + (255,))
        d = ImageDraw.Draw(im)
        f = font(48, 'bold')
        lines = label.split('\n')
        yy = 720 - len(lines) * 34
        for line in lines:
            tw = d.textlength(line, font=f)
            d.text((cx - tw / 2, yy), line, font=f, fill=INK)
            yy += 68
    place(im, phone(f'{raw}/2.png', 900), 240, 1000, angle=8)
    return im


def f3(raw, tx):
    shot = Image.open(f'{raw}/3.png').convert('RGB')
    # Zoom into the map around the city so it fills the frame.
    s = H / (shot.height * 0.8)
    big = shot.resize((round(shot.width * s), round(shot.height * s)), Image.LANCZOS)
    ox = (big.width - W) // 2 - round(big.width * 0.04)
    oy = round(big.height * 0.05)
    im = big.crop((ox, oy, ox + W, oy + H)).convert('RGBA')
    top = Image.new('RGBA', (W, 820), (0, 0, 0, 0))
    for y in range(820):
        ImageDraw.Draw(top).line([(0, y), (W, y)], fill=(244, 240, 232, int(255 * min(1, (820 - y) / 260))))
    im.alpha_composite(top)
    d = ImageDraw.Draw(im)
    headline(d, tx[3][0], 0, 190, 124, center=True)
    # A white focus frame around the city, like a camera viewfinder.
    cx, cy, r = W / 2 - 40, 1250, 330
    d.rounded_rectangle((cx - r, cy - r, cx + r, cy + r), 60, outline=(255, 255, 255), width=14)
    card(im, 90, 2300, W - 180, tx['city'][0], tx['city'][1], icon=i_plane)
    return im


def f4(raw, tx):
    im = aurora((252, 248, 244), [(150, 400, 700, (255, 222, 196)), (1250, 1300, 700, (255, 206, 214)), (300, 2600, 800, (255, 236, 200))]).convert('RGBA')
    d = ImageDraw.Draw(im)
    headline(d, tx[4][0], 0, 160, 124, center=True)
    place(im, phone(f'{raw}/4.png', 900), (W - 900) // 2, 620)
    card(im, 70, 2030, W - 140, tx['cafe'][0], tx['cafe'][1], accent=(176, 112, 74), icon=i_cup)
    card(im, 70, 2270, W - 140, tx['fly'][0], tx['fly'][1], accent=(36, 98, 170), icon=i_plane)
    card(im, 70, 1180, W - 140, tx['coffee'][0], tx['coffee'][1], accent=(214, 120, 90), icon=i_people)
    return im


def f5(raw, tx):
    im = aurora((248, 246, 255), [(1200, 300, 700, (222, 208, 255)), (100, 1500, 700, (200, 222, 255)), (1100, 2600, 800, (255, 214, 238))]).convert('RGBA')
    d = ImageDraw.Draw(im)
    headline(d, tx[5][0], 0, 160, 124, center=True)
    place(im, phone(f'{raw}/5.png', 900), (W - 900) // 2, 620)
    x = 70
    for k, m in enumerate(tx['moods']):
        f = font(44, 'demi')
        w = int(d.textlength(m, font=f)) + 80
        c = Image.new('RGBA', (w, 110), (0, 0, 0, 0))
        cd = ImageDraw.Draw(c)
        cd.rounded_rectangle((0, 0, w - 1, 109), 55, fill=(255, 255, 255, 250))
        cd.text((40, 26), m, font=f, fill=(75, 63, 134))
        place(im, c, [80, 760, 140][k], [1650, 1850, 2080][k], shadow=0.2)
    return im


def f6(raw, tx):
    im = aurora((253, 249, 243), [(200, 300, 700, (255, 226, 190)), (1200, 1400, 700, (255, 200, 190)), (400, 2700, 800, (210, 228, 255))]).convert('RGBA')
    d = ImageDraw.Draw(im)
    headline(d, tx[6][0], 0, 200, 124, center=True)
    place(im, phone(f'{raw}/6.png', 900), (W - 900) // 2, 560)
    card(im, 90, 2360, W - 180, tx['passport'][0], tx['passport'][1], accent=(184, 84, 70), icon=i_globe)
    return im


def main():
    raw, out = sys.argv[1], sys.argv[2]
    for lang, tx in TEXT.items():
        os.makedirs(os.path.join(out, lang), exist_ok=True)
        # App screenshots in that language when there are any (raw_en/...).
        shots = f'{raw}_{lang}' if os.path.isdir(f'{raw}_{lang}') else raw
        for n, fn in enumerate((f1, f2, f3, f4, f5, f6), 1):
            fn(shots, tx).convert('RGB').save(os.path.join(out, lang, f'{n}.png'))
    print('frames written')


main()
