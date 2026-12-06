"""Crops the café people layers to their pixels and records where each
sits on the room image (fractions), so the app can stack them.

Usage: python3 tool/pack_cafe.py [cafe|cabin]
       (after tool/make_cafe.py or tool/make_cabin.py)
"""
import json
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAME = sys.argv[1] if len(sys.argv) > 1 else 'cafe'
CAFE = os.path.join(ROOT, 'assets', NAME)

meta = json.load(open(os.path.join(CAFE, 'room.json')))
W, H = meta['width'], meta['height']
# The room image itself is shrunk for phones; people keep the same scale.
SCALE = 0.75
room = Image.open(os.path.join(CAFE, 'room.png'))
room.resize((round(W * SCALE), round(H * SCALE)), Image.LANCZOS).save(os.path.join(CAFE, 'room.png'), optimize=True)
if os.path.exists(os.path.join(CAFE, 'windows.png')):
    win = Image.open(os.path.join(CAFE, 'windows.png'))
    win.resize((round(W * SCALE), round(H * SCALE)), Image.LANCZOS).save(os.path.join(CAFE, 'windows.png'), optimize=True)
for seat in meta['seats']:
    for look, path in list(seat['sprites'].items()):
        name = os.path.basename(path)
        im = Image.open(os.path.join(CAFE, 'people', name)).convert('RGBA')
        box = im.getchannel('A').point(lambda a: 255 if a > 4 else 0).getbbox()
        im = im.crop(box)
        im = im.resize((max(1, round(im.width * SCALE)), max(1, round(im.height * SCALE))), Image.LANCZOS)
        im.save(os.path.join(CAFE, 'people', name), optimize=True)
        seat['sprites'][look] = {
            'asset': f'assets/{NAME}/people/{name}',
            'rect': [round(box[0] / W, 5), round(box[1] / H, 5),
                     round((box[2] - box[0]) / W, 5), round((box[3] - box[1]) / H, 5)],
        }
meta['aspect'] = round(W / H, 5)
json.dump(meta, open(os.path.join(CAFE, 'room.json'), 'w'), indent=1)
print('packed', sum(len(s['sprites']) for s in meta['seats']), 'people')
