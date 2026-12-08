"""Trim tool/make_sea.py renders into assets/worlds/aquarium.

    python3 tool/pack_sea.py <render-dir>
"""
import os
import sys

from PIL import Image

WIDTH = {'coral': 220, 'crab': 240, 'octopus': 240, 'turtle': 240, 'blowfish': 240,
         'dolphin': 240, 'shrimp': 240, 'shell': 120, 'rock': 320,
         'seal': 260, 'lobster': 240, 'nautilus': 200, 'moray': 280,
         'swordfish': 300, 'shark': 320, 'orca': 340, 'whale': 380}
for name, w in WIDTH.items():
    if not os.path.exists(os.path.join(sys.argv[1], name + '.png')):
        continue
    im = Image.open(os.path.join(sys.argv[1], name + '.png')).convert('RGBA')
    im = im.crop(im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox())
    im = im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
    im.save(f'assets/worlds/aquarium/{name}.png', optimize=True)
    print(name, im.size)
