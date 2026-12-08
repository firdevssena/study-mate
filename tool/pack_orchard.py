"""Packs the trees rendered by tool/make_orchard.py into the app.

    python3 tool/pack_orchard.py <render-dir>

Every variant of one tree shares one box, cut symmetrically round the
trunk (the middle of the render) and down to its foot, so the app can
stand the image on the tree's spot. Written to assets/worlds/fruit_garden/.
The coconut is left out: its scanned tree is no palm, and the app draws
its own.
"""

import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = sys.argv[1]
WIDTH = 300
KINDS = ['apple', 'orange', 'cherry', 'pear', 'peach', 'lemon', 'mango',
         'apricot', 'plum', 'fig', 'pomegranate', 'mandarin']
SUFFIXES = ['', '_leaf', '_spring', '_autumn', '_winter', '_harvest']

for k in KINDS:
    ims = [Image.open(os.path.join(SRC, f'tree_{k}{s}.png')).convert('RGBA') for s in SUFFIXES]
    cx = ims[0].width / 2
    left = top = 10 ** 6
    right = bottom = 0
    for im in ims:
        b = im.getchannel('A').point(lambda a: 255 if a > 10 else 0).getbbox()
        left, top = min(left, b[0]), min(top, b[1])
        right, bottom = max(right, b[2]), max(bottom, b[3])
    half = max(cx - left, right - cx) + 2
    box = (round(cx - half), top - 2, round(cx + half), bottom + 1)
    for s, im in zip(SUFFIXES, ims):
        c = im.crop(box)
        h = round(WIDTH * c.height / c.width)
        c.resize((WIDTH, h), Image.LANCZOS).save(
            os.path.join(ROOT, 'assets/worlds/fruit_garden', f'tree_{k}{s}.png'), optimize=True)
    print(k, WIDTH, h)
