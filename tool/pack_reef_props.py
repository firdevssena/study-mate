"""Pack the aquarium reef props (tool/make_reef_props.py) into
assets/worlds/aquarium: trimmed to their pixels, 240 px wide.
Usage: python3 tool/pack_reef_props.py /tmp/reef
"""
import sys
from pathlib import Path
from PIL import Image

NAMES = ['brain_coral', 'sea_fan', 'kelp', 'chest', 'amphora', 'clam', 'sponge', 'table_coral', 'shell_house']
src = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/reef')
for name in NAMES:
    f = src / f'{name}.png'
    if not f.exists():
        continue
    im = Image.open(f).convert('RGBA')
    im = im.crop(im.getchannel('A').getbbox())
    im.resize((240, round(im.height * 240 / im.width)), Image.LANCZOS).save(
        f'assets/worlds/aquarium/{name}.png', optimize=True)
    print(name)
