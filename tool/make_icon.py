"""App icon and splash logo: a cream stopwatch whose crown is a growing
leaf and whose minute hand is a leaf too, on a sage background (our own art).

Usage: python3 tool/make_icon.py

Writes:
  assets/branding/icon.png        1024 px, the master icon
  assets/branding/logo.png        transparent ring + tree, for splash screens
  ios/Runner/Assets.xcassets/AppIcon.appiconset/*  every size Contents.json lists
  ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage{,@2x,@3x}.png
  android/app/src/main/res/mipmap-*/ic_launcher.png
  android/app/src/main/res/drawable/splash_logo.png
"""

import json
import math
import os

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S = 1024
SAGE_TOP, SAGE_BOTTOM = (104, 150, 116), (59, 96, 74)
CREAM = (251, 246, 236)


LEAF, LEAF_DARK, GOLD = (126, 186, 108), (74, 134, 84), (242, 185, 59)
INK = (46, 74, 58)


def _leaf(d, cx, cy, length, width, angle, fill, rib=None, k=1):
    """A pointed leaf from (cx, cy) along [angle] degrees (0 = up)."""
    a = math.radians(angle)
    ux, uy = math.sin(a), -math.cos(a)        # along the leaf
    vx, vy = -uy, ux                           # across
    pts = []
    for t in range(0, 41):
        f = t / 40
        w = math.sin(math.pi * f) ** 0.8 * width / 2
        pts.append((cx + ux * length * f + vx * w, cy + uy * length * f + vy * w))
    for t in range(40, -1, -1):
        f = t / 40
        w = math.sin(math.pi * f) ** 0.8 * width / 2
        pts.append((cx + ux * length * f - vx * w, cy + uy * length * f - vy * w))
    d.polygon(pts, fill=fill)
    if rib:
        d.line([(cx, cy), (cx + ux * length * 0.82, cy + uy * length * 0.82)], fill=rib, width=round(6 * k))
        for f, side in ((0.35, 1), (0.5, -1), (0.62, 1)):
            bx, by = cx + ux * length * f, cy + uy * length * f
            ex = bx + (ux * 0.5 + vx * side) * width * 0.32
            ey = by + (uy * 0.5 + vy * side) * width * 0.32
            d.line([(bx, by), (ex, ey)], fill=rib, width=round(4 * k))


RING = [(70, 228, 214), (122, 140, 255), (178, 92, 255), (255, 96, 170)]
NIGHT_TOP, NIGHT_BOTTOM = (58, 36, 128), (12, 14, 38)


def _ramp(t):
    """Colour along the focus ring: teal, blue, violet, pink."""
    t = min(1, max(0, t)) * (len(RING) - 1)
    i = min(int(t), len(RING) - 2)
    f = t - i
    return tuple(round(RING[i][j] + (RING[i + 1][j] - RING[i][j]) * f) for j in range(3))


def emblem(size, glow=True):
    """A neon focus ring that a glowing sprout grows out of."""
    k = 4
    big = size * k
    im = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = (big / 2, big * 0.565)
    r = big * 0.30
    w = round(big * 0.062)
    # The ring: a gradient sweep with a gap at the top for the sprout.
    a0, a1 = -60, 240           # PIL degrees: 0 = 3 o'clock, clockwise
    steps = 240
    for i in range(steps):
        t0 = a0 + (a1 - a0) * i / steps
        t1 = a0 + (a1 - a0) * (i + 1.6) / steps
        d.arc([c[0] - r, c[1] - r, c[0] + r, c[1] + r], start=t0, end=t1,
              fill=_ramp(i / steps) + (255,), width=w)
    # Rounded ends.
    for ang, col in ((a0, _ramp(0)), (a1, _ramp(1))):
        x = c[0] + math.cos(math.radians(ang)) * (r - w / 2)
        y = c[1] + math.sin(math.radians(ang)) * (r - w / 2)
        d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=col + (255,))
    # A spark at the end of the sweep, like time just ticking.
    ex = c[0] + math.cos(math.radians(a1)) * (r - w / 2)
    ey = c[1] + math.sin(math.radians(a1)) * (r - w / 2)
    sr = big * 0.05
    star = [(ex + math.cos(math.radians(45 * j - 90)) * (sr if j % 2 == 0 else sr * 0.32),
             ey + math.sin(math.radians(45 * j - 90)) * (sr if j % 2 == 0 else sr * 0.32)) for j in range(8)]
    d.polygon(star, fill=(255, 244, 214, 255))
    # The sprout: a curved stem and two leaves, rising through the gap.
    mint = (230, 255, 246, 255)
    base = (c[0], c[1] + r * 0.2)
    top = (c[0] + big * 0.005, c[1] - r - big * 0.035)
    pts = []
    for i in range(41):
        f = i / 40
        x = base[0] + (top[0] - base[0]) * f + math.sin(f * math.pi * 1.2) * big * 0.018
        y = base[1] + (top[1] - base[1]) * f
        pts.append((x, y))
    d.line(pts, fill=mint, width=round(big * 0.026), joint='curve')
    d.ellipse([base[0] - big * 0.013, base[1] - big * 0.013, base[0] + big * 0.013, base[1] + big * 0.013], fill=mint)
    _leaf(d, top[0], top[1] + big * 0.02, big * 0.2, big * 0.11, 48, (126, 240, 200, 255), (40, 120, 110, 255), k)
    _leaf(d, top[0], top[1] + big * 0.05, big * 0.15, big * 0.085, -50, (90, 214, 190, 255), None, k)
    _leaf(d, pts[18][0], pts[18][1], big * 0.09, big * 0.05, -70, (160, 250, 220, 255), None, k)
    out = im.resize((size, size), Image.LANCZOS)
    if not glow:
        return out
    halo = out.filter(ImageFilter.GaussianBlur(size * 0.035))
    g = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    g.alpha_composite(halo)
    g.alpha_composite(halo)
    g.alpha_composite(out)
    return g


def _night(n):
    bg = Image.new('RGBA', (n, n))
    px = bg.load()
    for y in range(n):
        for x in range(n):
            t = min(1, max(0, (x * 0.45 + y) / (n * 1.45)))
            px[x, y] = tuple(round(NIGHT_TOP[i] + (NIGHT_BOTTOM[i] - NIGHT_TOP[i]) * t) for i in range(3)) + (255,)
    glow = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([-n * 0.25, -n * 0.3, n * 0.6, n * 0.45], fill=(90, 220, 255, 60))
    gd.ellipse([n * 0.5, n * 0.55, n * 1.25, n * 1.25], fill=(255, 80, 170, 55))
    bg.alpha_composite(glow.filter(ImageFilter.GaussianBlur(n * 0.12)))
    # A few faint stars.
    sd = ImageDraw.Draw(bg)
    for (fx, fy, fr) in ((0.16, 0.2, 3), (0.82, 0.16, 4), (0.88, 0.42, 2.5), (0.12, 0.72, 2.5), (0.74, 0.86, 3), (0.3, 0.9, 2)):
        rr = fr * n / 1024
        sd.ellipse([fx * n - rr, fy * n - rr, fx * n + rr, fy * n + rr], fill=(255, 255, 255, 150))
    return bg


def icon():
    bg = _night(S)
    bg.alpha_composite(emblem(S))
    return bg


def logo(size=600):
    """The icon's night disc and emblem, transparent around: for splash screens."""
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    mask = Image.new('L', (size * 4, size * 4), 0)
    ImageDraw.Draw(mask).ellipse([0, 0, size * 4 - 1, size * 4 - 1], fill=255)
    disc = _night(size)
    disc.putalpha(mask.resize((size, size), Image.LANCZOS))
    im.alpha_composite(disc)
    im.alpha_composite(emblem(size).resize((size, size)))
    return im


def save(im, path, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im.resize((size, size), Image.LANCZOS).save(path, optimize=True)


def main():
    import sys
    master = icon()
    if '--preview' in sys.argv:
        master.save('/tmp/icon_preview.png')
        logo().save('/tmp/logo_preview.png')
        return
    save(master, os.path.join(ROOT, 'assets/branding/icon.png'), 1024)
    lg = logo()
    lg.save(os.path.join(ROOT, 'assets/branding/logo.png'), optimize=True)

    # iOS: every image Contents.json lists, opaque (App Store refuses alpha).
    ios = os.path.join(ROOT, 'ios/Runner/Assets.xcassets/AppIcon.appiconset')
    flat = master.convert('RGB')
    for img in json.load(open(os.path.join(ios, 'Contents.json')))['images']:
        if 'filename' not in img:
            continue
        pt = float(img['size'].split('x')[0])
        scale = int(img['scale'].rstrip('x'))
        flat.resize((round(pt * scale),) * 2, Image.LANCZOS).save(os.path.join(ios, img['filename']))
    launch = os.path.join(ROOT, 'ios/Runner/Assets.xcassets/LaunchImage.imageset')
    for suffix, px in (('', 120), ('@2x', 240), ('@3x', 360)):
        lg.resize((px, px), Image.LANCZOS).save(os.path.join(launch, f'LaunchImage{suffix}.png'))

    # Android launcher icons, and the splash logo.
    res = os.path.join(ROOT, 'android/app/src/main/res')
    for folder, px in (('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)):
        rounded = Image.new('L', (px * 4, px * 4), 0)
        ImageDraw.Draw(rounded).rounded_rectangle([0, 0, px * 4 - 1, px * 4 - 1], radius=px * 0.9, fill=255)
        ic = master.resize((px, px), Image.LANCZOS)
        ic.putalpha(rounded.resize((px, px), Image.LANCZOS))
        ic.save(os.path.join(res, f'mipmap-{folder}', 'ic_launcher.png'))
    save(lg, os.path.join(res, 'drawable', 'splash_logo.png'), 288)
    print('icons written')


main()
