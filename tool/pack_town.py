"""Pack the town renders (tool/make_town.py) into assets/worlds/town.

Each render is cut so the plot's left and right corners are the picture's
edges and its front corner the bottom (tool/make_town.py writes where the
corners are), then scaled to WIDTH. The scene draws these tile-wide with
the bottom on the tile's front corner (`plotSprites` in the catalog);
anything poking out past the plot's sides is cut.
Usage: python3 tool/pack_town.py /tmp/town
"""
import json
import sys
from pathlib import Path
from PIL import Image

WIDTH = 360
NAMES = ['house', 'bakery', 'library', 'market', 'school', 'park', 'tower', 'stadium']
src = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/town')
out = Path('assets/worlds/town')
for name in NAMES:
    im = Image.open(src / f'{name}.png').convert('RGBA')
    c = json.loads((src / f'{name}.json').read_text())
    top = im.getchannel('A').getbbox()[1]
    im = im.crop((round(c['left'][0]), top, round(c['right'][0]), round(c['front'][1])))
    h = round(im.height * WIDTH / im.width)
    im.resize((WIDTH, h), Image.LANCZOS).save(out / f'{name}.png', optimize=True)
    print(name, WIDTH, h)
