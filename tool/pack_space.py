"""Trim tool/make_space.py renders into assets/worlds/space_station.

    python3 tool/pack_space.py <render-dir>
"""
import os
import sys

from PIL import Image

SRC = sys.argv[1]
DST = 'assets/worlds/space_station'
WIDTH = {
    'module': 300, 'rocket': 220, 'moon': 300, 'mars': 300, 'saturn': 340,
    'ambient/astronaut': 140, 'ambient/satellite': 180,
    'ambient/asteroid_1': 120, 'ambient/asteroid_2': 120, 'ambient/asteroid_3': 120,
    'jupiter': 340, 'earth': 300, 'neptune': 280, 'telescope': 260,
    'shuttle': 220, 'probe': 240, 'lander': 220, 'black_hole': 360,
}
for name, w in WIDTH.items():
    if not os.path.exists(os.path.join(SRC, os.path.basename(name) + '.png')):
        continue
    im = Image.open(os.path.join(SRC, os.path.basename(name) + '.png')).convert('RGBA')
    im = im.crop(im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox())
    if name == 'rocket':  # drawn by width: pad to the old 1:2 shape
        pad = Image.new('RGBA', (round(im.height / 2.05), im.height))
        pad.alpha_composite(im, ((pad.width - im.width) // 2, 0))
        im = pad
    im = im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
    im.save(os.path.join(DST, name + '.png'), optimize=True)
    print(name, im.size)
