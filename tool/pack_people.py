"""Pack tool/make_people.py renders: a still frame and a 4-frame walking
strip per person, every frame the same size, bottom-centred, at the width
the app already uses.

    python3 tool/pack_people.py <render-dir>
"""
import os
import sys

from PIL import Image

SRC = sys.argv[1]
# (picture, width, height): the size the old pictures had, which the
# scenes are tuned to; the figure is padded sideways to fit it.
OUT = {
    'villager': ('town/ambient/villager', 90, 114), 'villager_2': ('town/ambient/villager_2', 90, 118),
    'villager_3': ('town/ambient/villager_3', 90, 130), 'baker': ('town/ambient/baker', 90, 118),
    'child_bike': ('town/ambient/child_bike', 72, 94), 'keeper': ('zoo/ambient/keeper', 100, 144),
}
for name, (dst, width, height) in OUT.items():
    ims = [Image.open(os.path.join(SRC, f'{name}{s}.png')).convert('RGBA')
           for s in ['', '_walk0', '_walk1', '_walk2', '_walk3']]
    boxes = [im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox() for im in ims]
    cx = ims[0].width / 2
    top, bottom = min(b[1] for b in boxes) - 2, max(b[3] for b in boxes) + 1
    half = max(max(max(cx - b[0], b[2] - cx) for b in boxes) + 2,
               (bottom - top) * width / height / 2)
    box = (round(cx - half), top, round(cx + half), bottom)
    frames = []
    for im in ims:
        c = im.crop(box)  # outside the picture crops as transparent
        frames.append(c.resize((width, round(width * c.height / c.width)), Image.LANCZOS))
    h = frames[0].height
    frames[0].save(f'assets/worlds/{dst}.png', optimize=True)
    strip = Image.new('RGBA', (width * 4, h))
    for i, f in enumerate(frames[1:]):
        strip.alpha_composite(f, (i * width, 0))
    strip.save(f'assets/worlds/{dst}_walk.png', optimize=True)
    print(dst, width, h)
