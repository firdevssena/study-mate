"""App icon and splash logo: a little tree inside a cream timer ring on a
sage background (the app's own art; the tree is from Kenney's CC0 Nature Kit,
rendered by tool/build_sprites.py into assets/branding/tree.png).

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


def ring_layer(size, with_track=True):
    """The timer ring: a faint full track and a 3/4 cream arc with a knob."""
    k = 4  # supersample for smooth edges
    big = size * k
    im = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    pad, w = big * 0.13, big * 0.062
    box = [pad, pad, big - pad, big - pad]
    if with_track:
        d.ellipse(box, outline=CREAM + (70,), width=round(w))
    d.arc(box, start=-90, end=180, fill=CREAM + (255,), width=round(w))
    r = (big - 2 * pad) / 2 - w / 2
    c = big / 2
    for a in (-90, 180):  # round caps
        x, y = c + r * math.cos(math.radians(a)), c + r * math.sin(math.radians(a))
        d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=CREAM + (255,))
    # The knob at the end of the arc.
    x, y = c + r * math.cos(math.radians(180)), c + r * math.sin(math.radians(180))
    d.ellipse([x - w * 0.95, y - w * 0.95, x + w * 0.95, y + w * 0.95], fill=(242, 185, 59, 255))
    return im.resize((size, size), Image.LANCZOS)


def tree_layer(size):
    tree = Image.open(os.path.join(ROOT, 'assets/branding/tree.png')).convert('RGBA')
    h = round(size * 0.5)
    tree = tree.resize((round(tree.width * h / tree.height), h), Image.LANCZOS)
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    # Soft shadow under the trunk.
    sh = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(sh).ellipse([size * 0.36, size * 0.69, size * 0.64, size * 0.75], fill=(30, 50, 38, 90))
    im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(size * 0.012)))
    im.alpha_composite(tree, ((size - tree.width) // 2, round(size * 0.235)))
    return im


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
    bg.alpha_composite(ring_layer(S))
    bg.alpha_composite(tree_layer(S))
    return bg


def logo(size=600):
    """Ring and tree on a sage disc, transparent around: for splash screens."""
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    disc = Image.new('RGBA', (size * 4, size * 4), (0, 0, 0, 0))
    ImageDraw.Draw(disc).ellipse([0, 0, size * 4 - 1, size * 4 - 1], fill=SAGE_BOTTOM + (255,))
    im.alpha_composite(disc.resize((size, size), Image.LANCZOS))
    im.alpha_composite(ring_layer(size))
    im.alpha_composite(tree_layer(size))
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
