"""Pack the zoo visitor props (tool/make_zoo_props.py) into assets/worlds/zoo.

Each render is trimmed to its pixels and scaled to 220 px wide.
Usage: python3 tool/pack_zoo_props.py /tmp/zprops
"""
import sys
from pathlib import Path
from PIL import Image

NAMES = {'bench': 'bench', 'lamp': 'lamp', 'kiosk': 'kiosk', 'gate': 'gate', 'board': 'board', 'rocks': 'boulders'}
src = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/zprops')
for name, out in NAMES.items():
    f = src / f'{name}.png'
    if not f.exists():
        continue
    im = Image.open(f).convert('RGBA')
    im = im.crop(im.getchannel('A').getbbox())
    im.resize((220, round(im.height * 220 / im.width)), Image.LANCZOS).save(
        f'assets/worlds/zoo/{out}.png', optimize=True)
    print(out)
