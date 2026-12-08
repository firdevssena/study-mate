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
         'flamingo': (200, 302), 'rabbit': (260, 368),
         'tiger': (260, 170), 'bear': (260, 200), 'polar_bear': (260, 200), 'hippo': (260, 170),
         'rhino': (260, 190), 'crocodile': (260, 90), 'monkey': (200, 240), 'kangaroo': (200, 270)}
src = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/zoo')
out = Path('assets/worlds/zoo')


def fit(im, box, w, h):
    """Crop [box], pad to w:h (bottom-aligned, centred), scale to w×h."""
    im = im.crop(box)
    cw = max(im.width, round(im.height * w / h))
    ch = max(im.height, round(cw * h / w))
    canvas = Image.new('RGBA', (cw, ch))
    canvas.paste(im, ((cw - im.width) // 2, ch - im.height))
    return canvas.resize((w, h), Image.LANCZOS)


for name, (w, h) in SIZES.items():
    if not (src / f'{name}.png').exists():
        continue
    rest = Image.open(src / f'{name}.png').convert('RGBA')
    walk = [src / f'{name}_walk{i}.png' for i in range(4)]
    walk = [Image.open(f).convert('RGBA') for f in walk] if all(f.exists() for f in walk) else []
    # One box around every pose, so frames line up with the still.
    boxes = [im.getchannel('A').getbbox() for im in [rest, *walk]]
    box = (min(b[0] for b in boxes), min(b[1] for b in boxes),
           max(b[2] for b in boxes), max(b[3] for b in boxes))
    fit(rest, box, w, h).save(out / f'{name}.png', optimize=True)
    if walk:
        strip = Image.new('RGBA', (w * 4, h))
        for i, im in enumerate(walk):
            strip.paste(fit(im, box, w, h), (w * i, 0))
        strip.save(out / f'{name}_walk.png', optimize=True)
    print(name, w, h, 'walk' if walk else '')
