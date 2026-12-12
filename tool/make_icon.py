"""App icon and splash logo: a gold hourglass whose falling sand grows a
tree, on near-black (our own art).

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


GOLD_HI, GOLD_LO = (255, 222, 140), (201, 148, 58)
DARK_TOP, DARK_BOTTOM = (34, 30, 26), (6, 6, 8)


def _gold(y, top, bottom):
    t = min(1, max(0, (y - top) / (bottom - top)))
    t = abs(0.5 - t) * 2          # brightest in the middle, like polished metal
    return tuple(round(GOLD_HI[i] + (GOLD_LO[i] - GOLD_HI[i]) * t) for i in range(3)) + (255,)


def emblem(size, glow=True):
    """A gold hourglass whose falling sand grows a tree: time that grows."""
    k = 4
    big = size * k
    im = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx = big / 2
    top, bot = big * 0.2, big * 0.8
    mid = (top + bot) / 2
    hw = big * 0.2                 # half width of a bulb
    neck = big * 0.022

    def bulb_x(y):
        """Glass outline: wide at the caps, pinched at the neck."""
        f = abs(y - mid) / (mid - top - big * 0.03)
        f = min(1, f)
        return neck + (hw - neck) * math.sin(f * math.pi / 2) ** 0.9

    # Glass: a faint fill and a bright rim.
    ys = [top + big * 0.03 + (bot - top - big * 0.06) * i / 200 for i in range(201)]
    left = [(cx - bulb_x(y), y) for y in ys]
    right = [(cx + bulb_x(y), y) for y in ys]
    d.polygon(left + right[::-1], fill=(255, 240, 210, 26))
    rim = round(big * 0.011)
    d.line(left, fill=(255, 236, 196, 210), width=rim, joint='curve')
    d.line(right, fill=(255, 236, 196, 210), width=rim, joint='curve')
    # Sand left in the top bulb.
    sand_top = top + big * 0.13
    sand = [(cx - bulb_x(y) + rim, y) for y in ys if sand_top <= y <= mid - big * 0.01]
    sand += [(cx + bulb_x(y) - rim, y) for y in ys[::-1] if sand_top <= y <= mid - big * 0.01]
    d.polygon(sand, fill=(240, 190, 90, 255))
    # The falling stream.
    d.line([(cx, mid - big * 0.01), (cx, bot - big * 0.24)], fill=(250, 206, 110, 255), width=round(big * 0.008))
    # A tree in the lower bulb, growing from a small mound of sand.
    ground = bot - big * 0.045
    d.chord([cx - hw * 0.8, ground - big * 0.05, cx + hw * 0.8, ground + big * 0.05], 180, 360, fill=(240, 190, 90, 255))
    d.rectangle([cx - big * 0.011, ground - big * 0.09, cx + big * 0.011, ground - big * 0.01], fill=(190, 130, 60, 255))
    for ox, oy, r, col in ((0, -0.135, 0.055, (104, 196, 120)), (-0.045, -0.105, 0.04, (86, 172, 104)),
                           (0.045, -0.105, 0.04, (86, 172, 104)), (0.012, -0.152, 0.026, (150, 226, 150))):
        x, y, rr = cx + ox * big, ground + oy * big, r * big
        d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=col + (255,))
    # Gold caps and posts.
    cap_h = big * 0.035
    for y0 in (top - cap_h / 2, bot - cap_h / 2):
        for i in range(round(cap_h)):
            y = y0 + i
            d.line([(cx - hw - big * 0.04, y), (cx + hw + big * 0.04, y)], fill=_gold(y, y0, y0 + cap_h))
    for x in (cx - hw - big * 0.02, cx + hw + big * 0.02):
        d.rounded_rectangle([x - big * 0.011, top, x + big * 0.011, bot], radius=big * 0.011, fill=GOLD_LO + (255,))
        d.line([(x - big * 0.004, top), (x - big * 0.004, bot)], fill=GOLD_HI + (200,), width=round(big * 0.005))
    out = im.resize((size, size), Image.LANCZOS)
    if not glow:
        return out
    halo = out.filter(ImageFilter.GaussianBlur(size * 0.03))
    g = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    g.alpha_composite(halo)
    g.alpha_composite(out)
    return g


def _night(n):
    """Near-black with a warm glow behind the glass."""
    bg = Image.new('RGBA', (n, n))
    px = bg.load()
    for y in range(n):
        for x in range(n):
            t = min(1, max(0, (x * 0.3 + y) / (n * 1.3)))
            px[x, y] = tuple(round(DARK_TOP[i] + (DARK_BOTTOM[i] - DARK_TOP[i]) * t) for i in range(3)) + (255,)
    glow = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([n * 0.2, n * 0.2, n * 0.8, n * 0.8], fill=(255, 190, 90, 34))
    bg.alpha_composite(glow.filter(ImageFilter.GaussianBlur(n * 0.1)))
    return bg


def icon():
    bg = _night(S)
    bg.alpha_composite(emblem(S))
    return bg


def logo(size=600):
    """The icon's dark disc and hourglass, transparent around: for splash screens."""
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
