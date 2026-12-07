"""Trim tool/make_critters.py renders into the zoo and town ambient folders,
keeping each picture's old width.

    python3 tool/pack_critters.py <render-dir>
"""
import os
import sys

from PIL import Image

for d in ('assets/worlds/zoo/ambient', 'assets/worlds/town/ambient'):
    for f in sorted(os.listdir(sys.argv[1])):
        dst = os.path.join(d, f)
        if not f.endswith('.png') or not os.path.exists(dst):
            continue
        w = Image.open(dst).width
        im = Image.open(os.path.join(sys.argv[1], f)).convert('RGBA')
        im = im.crop(im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox())
        im = im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
        im.save(dst, optimize=True)
        print(dst, im.size)
