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


def emblem(size):
    """A stopwatch whose crown is a growing leaf: time that grows."""
    k = 4
    big = size * k
    im = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = (big / 2, big * 0.585)
    r = big * 0.285
    # Stem and two leaves on top, like a stopwatch crown.
    stem_top = c[1] - r - big * 0.075
    d.rounded_rectangle([c[0] - big * 0.022, stem_top, c[0] + big * 0.022, c[1] - r + big * 0.01],
                        radius=big * 0.012, fill=CREAM + (255,))
    _leaf(d, c[0], stem_top + big * 0.01, big * 0.18, big * 0.105, 38, LEAF + (255,), LEAF_DARK + (255,), k)
    _leaf(d, c[0], stem_top + big * 0.02, big * 0.13, big * 0.075, -42, LEAF_DARK + (255,), None, k)
    # Side button.
    a = math.radians(-45)
    bx, by = c[0] + math.sin(a) * (r + big * 0.008), c[1] - math.cos(a) * (r + big * 0.008)
    d.ellipse([bx - big * 0.03, by - big * 0.03, bx + big * 0.03, by + big * 0.03], fill=CREAM + (255,))
    # The case and the face.
    d.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], fill=CREAM + (255,))
    fr = r * 0.84
    d.ellipse([c[0] - fr, c[1] - fr, c[0] + fr, c[1] + fr], fill=(255, 252, 245, 255))
    # Progress: a green sweep for the time already grown (a quarter left).
    pr = r * 0.92
    d.arc([c[0] - pr, c[1] - pr, c[0] + pr, c[1] + pr], start=-90, end=180, fill=LEAF + (255,), width=round(r * 0.1))
    # Ticks at the hours.
    for h in range(12):
        a = math.radians(h * 30)
        long = h % 3 == 0
        r0, r1 = fr * (0.72 if long else 0.78), fr * 0.88
        d.line([(c[0] + math.sin(a) * r0, c[1] - math.cos(a) * r0),
                (c[0] + math.sin(a) * r1, c[1] - math.cos(a) * r1)],
               fill=INK + (255 if long else 150,), width=round((9 if long else 6) * k))
    # Hands: the minute hand is itself a slim leaf.
    _leaf(d, c[0], c[1], fr * 0.7, fr * 0.16, 52, INK + (255,), None, k)
    _leaf(d, c[0], c[1], fr * 0.45, fr * 0.14, -60, INK + (255,), None, k)
    d.ellipse([c[0] - big * 0.022, c[1] - big * 0.022, c[0] + big * 0.022, c[1] + big * 0.022], fill=GOLD + (255,))
    return im.resize((size, size), Image.LANCZOS)


def icon():
    bg = Image.new('RGBA', (S, S))
    px = bg.load()
    for y in range(S):
        for x in range(S):
            t = min(1, max(0, (x * 0.35 + y) / (S * 1.35)))
            px[x, y] = tuple(round(SAGE_TOP[i] + (SAGE_BOTTOM[i] - SAGE_TOP[i]) * t) for i in range(3)) + (255,)
    # A faint light from the top left.
    glow = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([-S * 0.2, -S * 0.3, S * 0.7, S * 0.5], fill=(255, 255, 255, 40))
    bg.alpha_composite(glow.filter(ImageFilter.GaussianBlur(S * 0.08)))
    shadow = emblem(S).getchannel('A').point(lambda a: a * 0.35)
    sh = Image.new('RGBA', (S, S), (20, 40, 28, 0))
    sh.putalpha(shadow)
    bg.alpha_composite(sh.filter(ImageFilter.GaussianBlur(S * 0.02)), (0, round(S * 0.02)))
    bg.alpha_composite(emblem(S))
    return bg


def logo(size=600):
    """Ring and tree on a sage disc, transparent around: for splash screens."""
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    disc = Image.new('RGBA', (size * 4, size * 4), (0, 0, 0, 0))
    ImageDraw.Draw(disc).ellipse([0, 0, size * 4 - 1, size * 4 - 1], fill=SAGE_BOTTOM + (255,))
    im.alpha_composite(disc.resize((size, size), Image.LANCZOS))
    im.alpha_composite(emblem(size))
    return im


def save(im, path, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im.resize((size, size), Image.LANCZOS).save(path, optimize=True)


def main():
    master = icon()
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
