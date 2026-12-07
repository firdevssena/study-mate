"""Pack Blender zoo renders (tool/make_zoo.py) into assets/worlds/zoo.

Each render is trimmed, padded to the old sprite's aspect (bottom-aligned,
centred) and scaled to the old width, so scene layouts stay unchanged.
Usage: python3 tool/pack_zoo.py /tmp/zoo
"""
import sys
from pathlib import Path
from PIL import Image

SIZES = {'lion': (260, 283), 'elephant': (260, 252), 'giraffe': (220, 421),
         'zebra': (260, 261), 'panda': (260, 282), 'penguin': (260, 282),
         'flamingo': (200, 302), 'rabbit': (260, 368)}
src = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/zoo')
out = Path('assets/worlds/zoo')
for name, (w, h) in SIZES.items():
    im = Image.open(src / f'{name}.png').convert('RGBA')
    im = im.crop(im.getchannel('A').getbbox())
    cw = max(im.width, round(im.height * w / h))
    ch = max(im.height, round(cw * h / w))
    canvas = Image.new('RGBA', (cw, ch))
    canvas.paste(im, ((cw - im.width) // 2, ch - im.height))
    canvas.resize((w, h), Image.LANCZOS).save(out / f'{name}.png', optimize=True)
    print(name, w, h)
