"""Packs the fish rendered by tool/make_fish.py into the app's sprites.

    python3 tool/pack_fish.py <render-dir>

For each fish: the rest pose as <name>.png and the four swimming frames
side by side as <name>_swim.png, all trimmed to one shared box so the
fish does not jump between frames. Level fish go to assets/worlds/aquarium/,
the rest to its ambient/ folder.
"""

import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = sys.argv[1]
LEVELS = {'goldfish': 320, 'tropical': 320}
SMALL = {'neon_tetra': 140, 'school_fish': 150}

names = sorted({f.rsplit('_', 1)[0] for f in os.listdir(SRC) if f.endswith('_rest.png')})
for n in names:
    frames = [Image.open(os.path.join(SRC, f'{n}_{k}.png')).convert('RGBA') for k in ('rest', '0', '1', '2', '3')]
    box = None
    for im in frames:
        b = im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox()
        box = b if box is None else (min(box[0], b[0]), min(box[1], b[1]), max(box[2], b[2]), max(box[3], b[3]))
    box = (box[0] - 2, box[1] - 2, box[2] + 2, box[3] + 2)
    width = LEVELS.get(n) or SMALL.get(n) or 260
    cut = [im.crop(box) for im in frames]
    h = round(width * cut[0].height / cut[0].width)
    cut = [im.resize((width, h), Image.LANCZOS) for im in cut]
    out = os.path.join(ROOT, 'assets/worlds/aquarium', '' if n in LEVELS else 'ambient')
    cut[0].save(os.path.join(out, f'{n}.png'), optimize=True)
    strip = Image.new('RGBA', (width * 4, h))
    for k, im in enumerate(cut[1:]):
        strip.paste(im, (width * k, 0))
    strip.save(os.path.join(out, f'{n}_swim.png'), optimize=True)
    print(n, width, h)
