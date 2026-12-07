"""Widens the aquarium from 1000 to 1800 units (run once).

    python3 tool/widen_aquarium.py

Positions are normalised, so they spread over the wider tank by
themselves; sizes are a share of the width, so they shrink by the same
factor to keep every creature and rock its old size on screen. The new
stretches of reef get their own rocks, corals, seaweed and shells.
"""

import json

PATH = 'assets/catalog/catalog.json'
NEW_W = 1800

data = json.load(open(PATH, encoding='utf-8'))
theme = next(t for t in data['themes'] if t['id'] == 'aquarium')
scene = theme['scene']
old_w = scene['size']['w']
if old_w == NEW_W:
    raise SystemExit('already wide')
k = old_w / NEW_W
scene['size']['w'] = NEW_W

for d in scene['decorations']:
    d['size'] = round(d['size'] * k, 4)
for lvl in theme['levels']:
    lvl['place']['size'] = round(lvl['place']['size'] * k, 4)
for a in theme['ambient']:
    if 'size' in a:
        a['size'] = round(a['size'] * k, 4)
for r in scene['regions']:
    if r['id'] in ('rock_face',):
        r['rx'] = round(r['rx'] * k, 4)


def deco(kind, x, y, size, **extra):
    return {'type': kind, 'x': x, 'y': y, 'size': round(size * k, 4), **extra}


coral = {'emoji': '🪸', 'sprite': 'coral'}
shell = {'emoji': '🐚', 'sprite': 'shell'}
scene['decorations'] += [
    deco('rock', 0.46, 0.63, 0.2),
    deco('coral', 0.08, 0.67, 0.09, **coral),
    deco('coral', 0.87, 0.67, 0.1, **coral),
    deco('coral', 0.5, 0.7, 0.07, **coral),
    deco('seaweed', 0.25, 0.69, 0.18),
    deco('seaweed', 0.56, 0.67, 0.15),
    deco('seaweed', 0.78, 0.71, 0.19),
    deco('shell', 0.15, 0.76, 0.04, **shell),
    deco('shell', 0.83, 0.77, 0.035, **shell),
    deco('anemone', 0.74, 0.7, 0.08),
]
scene['perches'] += [[0.25, 0.63], [0.56, 0.62], [0.78, 0.65]]

json.dump(data, open(PATH, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
open(PATH, 'a', encoding='utf-8').write('\n')
print('aquarium', old_w, '->', NEW_W)
