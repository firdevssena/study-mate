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
NAMES = ['house', 'bakery', 'library', 'market', 'school', 'park', 'tower', 'stadium',
         'cafe', 'post_office', 'fire_station', 'cinema', 'hospital', 'hotel', 'museum', 'town_hall']
src = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/town')
out = Path('assets/worlds/town')
for name in [n + t for n in NAMES for t in ('', '_r1', '_r2', '_r3')]:
    if not (src / f'{name}.png').exists():
        continue
    im = Image.open(src / f'{name}.png').convert('RGBA')
    c = json.loads((src / f'{name}.json').read_text())
    top = im.getchannel('A').getbbox()[1]
    im = im.crop((round(c['left'][0]), top, round(c['right'][0]), round(c['front'][1])))
    h = round(im.height * WIDTH / im.width)
    im.resize((WIDTH, h), Image.LANCZOS).save(out / f'{name}.png', optimize=True)
    print(name, WIDTH, h)


# Decorations: trimmed, 220 px wide; prints the renderer's size factor
# (picture width over tile width / 1.6) so they match the buildings.
DECOS = ['tree', 'pine', 'flowers', 'rock', 'fence', 'kennel', 'dock']
TILES = ['ground_grass', 'path', 'water']
deco_src = Path(sys.argv[2] if len(sys.argv) > 2 else '/tmp/tdeco')
base_px = {}
for name in [n + t for n in DECOS for t in ('', '_r1', '_r2', '_r3')]:
    if not (deco_src / f'{name}.png').exists():
        continue
    im = Image.open(deco_src / f'{name}.png').convert('RGBA')
    info = json.loads((deco_src / f'{name}.json').read_text())
    box = im.getchannel('A').getbbox()
    im = im.crop(box)
    metres = im.width * info['width_m'] / 1100
    # A plot (14.14 m across its diamond) is drawn 0.98 of a tile wide.
    size = metres * 0.98 / (10 * 2 ** 0.5) / 1.6
    # Turned renders keep the unturned one's pixels per metre (the scene
    # scales them by their width over the base's).
    base = name.split('_r')[0] if '_r' in name else name
    w = 220 if base == name else round(220 * im.width / base_px[base])
    base_px.setdefault(name, im.width)
    im.resize((w, round(im.height * w / im.width)), Image.LANCZOS).save(out / f'{name}.png', optimize=True)
    print(name, f'size {size:.3f}')
for name in TILES:
    if not (deco_src / f'{name}.png').exists():
        continue
    im = Image.open(deco_src / f'{name}.png').convert('RGBA')
    c = json.loads((deco_src / f'{name}.json').read_text())
    im = im.crop((round(c['left'][0]), round(c['back'][1]), round(c['right'][0]), round(c['front'][1])))
    im.resize((256, 128), Image.LANCZOS).save(out / f'{name}.png', optimize=True)
    print(name, 'tile')
