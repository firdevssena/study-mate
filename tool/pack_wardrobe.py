"""Crops the character layers from tool/make_wardrobe.py to their pixels and
writes one layout per scene, so the app can tint and stack them.

    python3 tool/pack_wardrobe.py

Reads assets/wardrobe/raw/ (deleted afterwards), writes
assets/wardrobe/<scene>/<seat>_<layer>.png and assets/wardrobe/<scene>.json.
"""
import json
import os
import shutil

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE = os.path.join(ROOT, 'assets/wardrobe')
RAW = os.path.join(BASE, 'raw')
SCALE = {'portrait': 0.5, 'cafe': 0.75, 'cabin': 0.75}

# Runs split with seats=a-b leave one meta file each; merge their seats.
meta = {}
for name in sorted(n for n in os.listdir(RAW) if n.startswith('meta') and n.endswith('.json')):
    for scene, m in json.load(open(os.path.join(RAW, name))).items():
        if scene not in meta:
            meta[scene] = m
        else:
            meta[scene]['seats'] = [a or b for a, b in zip(meta[scene]['seats'], m['seats'])]
count = 0
for scene, m in meta.items():
    W, H = m['width'], m['height']
    os.makedirs(os.path.join(BASE, scene), exist_ok=True)
    out = {'aspect': round(W / H, 5), 'order': m['order'], 'seats': []}
    for i, seat in enumerate(m['seats']):
        layers = {}
        for name, path in seat['layers'].items():
            im = Image.open(os.path.join(RAW, os.path.basename(path))).convert('RGBA')
            box = im.getchannel('A').point(lambda a: 255 if a > 4 else 0).getbbox()
            if box is None:
                continue  # fully hidden here
            k = SCALE[scene]
            im = im.crop(box)
            im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)
            file = f'{i}_{name}.png'
            im.save(os.path.join(BASE, scene, file), optimize=True)
            layers[name] = {
                'asset': f'assets/wardrobe/{scene}/{file}',
                'rect': [round(box[0] / W, 5), round(box[1] / H, 5),
                         round((box[2] - box[0]) / W, 5), round((box[3] - box[1]) / H, 5)],
            }
            count += 1
        out['seats'].append({'head': seat['head'], 'layers': layers})
    json.dump(out, open(os.path.join(BASE, f'{scene}.json'), 'w'), indent=1)
shutil.rmtree(RAW)
print('packed', count, 'layers')
