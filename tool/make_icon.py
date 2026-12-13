"""App icon and splash logo: a coral planet with a sprout inside a focus
ring, a friend planet riding the ring, on ocean blue (our own art).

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


SEA_TOP, SEA_BOTTOM = (40, 150, 220), (20, 50, 140)
ARC0, ARC1 = (255, 230, 140), (255, 255, 255)
CORAL, CORAL_DARK = (255, 140, 110), (235, 105, 90)
MINT = (110, 220, 190)


def emblem(size, glow=True):
    """A coral planet inside a focus ring, a sprout on top and a small friend
    planet travelling along the ring: focusing together."""
    k = 4
    big = size * k
    im = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy = big / 2, big * 0.53
    R, w = big * 0.32, round(big * 0.04)
    d.arc([cx - R, cy - R, cx + R, cy + R], 0, 360, fill=(255, 255, 255, 55), width=w)
    n = 270
    for i in range(n):
        t = i / n
        col = tuple(round(ARC0[j] + (ARC1[j] - ARC0[j]) * t) for j in range(3)) + (255,)
        d.arc([cx - R, cy - R, cx + R, cy + R], -90 + i, -90 + i + 1.5, fill=col, width=w)
    r = big * 0.18
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=CORAL + (255,))
    d.chord([cx - r, cy - r, cx + r, cy + r], 20, 160, fill=CORAL_DARK + (255,))
    # Sprout.
    d.line([(cx, cy - r + big * 0.01), (cx, cy - r - big * 0.06)], fill=(255, 255, 255, 255), width=round(big * 0.018))
    _leaf(d, cx, cy - r - big * 0.05, big * 0.12, big * 0.07, 45, (150, 240, 170, 255), None, k)
    _leaf(d, cx, cy - r - big * 0.04, big * 0.09, big * 0.055, -50, (110, 210, 150, 255), None, k)
    # The friend: a small mint planet riding the ring where the sweep ends.
    a = math.radians(-90 + n)
    x, y = cx + R * math.cos(a), cy + R * math.sin(a)
    fr = big * 0.07
    d.ellipse([x - fr, y - fr, x + fr, y + fr], fill=MINT + (255,), outline=(255, 255, 255, 255), width=round(big * 0.012))
    out = im.resize((size, size), Image.LANCZOS)
    if not glow:
        return out
    sh = Image.new('RGBA', (size, size), (0, 10, 40, 0))
    sh.putalpha(out.getchannel('A').point(lambda v: v * 0.35))
    g = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    g.alpha_composite(sh.filter(ImageFilter.GaussianBlur(size * 0.02)), (0, round(size * 0.02)))
    g.alpha_composite(out)
    return g


def _night(n):
    """Ocean blue, lighter at the top left."""
    bg = Image.new('RGBA', (n, n))
    px = bg.load()
    for y in range(n):
        for x in range(n):
            t = min(1, max(0, (x * 0.5 + y) / (n * 1.5)))
            px[x, y] = tuple(round(SEA_TOP[i] + (SEA_BOTTOM[i] - SEA_TOP[i]) * t) for i in range(3)) + (255,)
    return bg


def icon():
    bg = _night(S)
    bg.alpha_composite(emblem(S))
    return bg


def logo(size=600):
    """The icon's blue disc and emblem, transparent around: for splash screens."""
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    mask = Image.new('L', (size * 4, size * 4), 0)
    ImageDraw.Draw(mask).ellipse([0, 0, size * 4 - 1, size * 4 - 1], fill=255)
    disc = _night(size)
    disc.putalpha(mask.resize((size, size), Image.LANCZOS))
    im.alpha_composite(disc)
    im.alpha_composite(emblem(size))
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
