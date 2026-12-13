"""Grows the town from 9x9 to 13x13 tiles and fills it with life (run once).

    python3 tool/grow_town.py [vehicle-render-dir]

The old town keeps its layout in the middle (every tile moves by +2);
the two streets run on to the new edges, eight new buildings line them,
and cars, a taxi, a bus and more people use the streets.
"""
import json
import random
import sys
from pathlib import Path

from PIL import Image

PATH = 'assets/catalog/catalog.json'
N, D = 13, 2
L = ['tr', 'en', 'de', 'es', 'fr', 'it', 'pt', 'ru', 'ar', 'hi', 'ja', 'ko', 'zh', 'id']

# Vehicles: trimmed, bottom-centred stills in town/ambient.
src = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/town')
VEHICLES = {'car': 120, 'car_2': 120, 'taxi': 120, 'bus': 190}
# `<name>_back` renders (turned 180°) show the front: saved as `<name>_toward`.
for name, w in [*VEHICLES.items(), *((f'{n}_back', w) for n, w in VEHICLES.items())]:
    if (src / f'{name}.png').exists():
        im = Image.open(src / f'{name}.png').convert('RGBA')
        name = name.replace('_back', '_toward')
        im = im.crop(im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox())
        im.resize((w, round(im.height * w / im.width)), Image.LANCZOS).save(
            f'assets/worlds/town/ambient/{name}.png', optimize=True)

data = json.load(open(PATH, encoding='utf-8'))
t = next(t for t in data['themes'] if t['id'] == 'town')
s = t['scene']
if s['grid']['w'] == N:
    raise SystemExit('already grown')
s['grid'] = {'w': N, 'h': N}

for d in s['decorations']:
    if d['type'] == 'path':
        r = d['rect']
        d['rect'] = [0, r[1] + D, N, 1] if r[2] > 1 else [r[0] + D, 0, 1, N]
    elif 'rect' in d:
        d['rect'] = [d['rect'][0] + D, d['rect'][1] + D] + d['rect'][2:]
    else:
        d['x'] += D
        d['y'] += D
for r in s['regions']:
    r['x'] = round(r['x'] + D, 3)
    r['y'] = round(r['y'] + D, 3)
s['paths'] = [[[0, 4 + D], [N - 1, 4 + D]], [[4 + D, 0], [4 + D, N - 1]]]
s['perches'] = [[p[0] + D, p[1] + D] + p[2:] for p in s['perches']]
for l in t['levels']:
    l['tile'] = {'x': l['tile']['x'] + D, 'y': l['tile']['y'] + D}
for a in t['ambient']:
    if 'x' in a:
        a['x'] = round(a['x'] + D, 3)
        a['y'] = round(a['y'] + D, 3)

NEW = [
    ('cafe', '☕', (1, 5), 120, 100, ['Kafe', 'Café', 'Café', 'Cafetería', 'Café', 'Caffè', 'Café', 'Кафе', 'مقهى', 'कैफ़े', 'カフェ', '카페', '咖啡馆', 'Kafe']),
    ('post_office', '📮', (1, 7), 270, 220, ['Postane', 'Post Office', 'Postamt', 'Correos', 'Bureau de poste', 'Ufficio postale', 'Correios', 'Почта', 'مكتب البريد', 'डाकघर', '郵便局', '우체국', '邮局', 'Kantor pos']),
    ('fire_station', '🚒', (11, 5), 480, 400, ['İtfaiye', 'Fire Station', 'Feuerwache', 'Estación de bomberos', 'Caserne de pompiers', 'Caserma dei pompieri', 'Quartel de bombeiros', 'Пожарная часть', 'محطة إطفاء', 'दमकल केंद्र', '消防署', '소방서', '消防站', 'Pemadam kebakaran']),
    ('cinema', '🎬', (11, 7), 750, 620, ['Sinema', 'Cinema', 'Kino', 'Cine', 'Cinéma', 'Cinema', 'Cinema', 'Кинотеатр', 'سينما', 'सिनेमाघर', '映画館', '영화관', '电影院', 'Bioskop']),
    ('hospital', '🏥', (7, 11), 1050, 850, ['Hastane', 'Hospital', 'Krankenhaus', 'Hospital', 'Hôpital', 'Ospedale', 'Hospital', 'Больница', 'مستشفى', 'अस्पताल', '病院', '병원', '医院', 'Rumah sakit']),
    ('hotel', '🏨', (5, 11), 1200, 950, ['Otel', 'Hotel', 'Hotel', 'Hotel', 'Hôtel', 'Albergo', 'Hotel', 'Отель', 'فندق', 'होटल', 'ホテル', '호텔', '酒店', 'Hotel']),
    ('museum', '🏛️', (5, 1), 1800, 1450, ['Müze', 'Museum', 'Museum', 'Museo', 'Musée', 'Museo', 'Museu', 'Музей', 'متحف', 'संग्रहालय', '博物館', '박물관', '博物馆', 'Museum']),
    ('town_hall', '🏛', (7, 1), 3000, 2400, ['Belediye Binası', 'Town Hall', 'Rathaus', 'Ayuntamiento', 'Hôtel de ville', 'Municipio', 'Prefeitura', 'Ратуша', 'دار البلدية', 'नगर भवन', '市役所', '시청', '市政厅', 'Balai kota']),
]
for name, emoji, (x, y), mins, price, names in NEW:
    t['levels'].append({'id': 'town.' + name, 'order': 0, 'emoji': emoji,
                        'name': dict(zip(L, names)), 'requiredMinutes': mins,
                        'coinPrice': price, 'adUnlockable': True,
                        'tile': {'x': x, 'y': y}, 'sprite': name})
t['levels'].sort(key=lambda l: l['requiredMinutes'])
for i, l in enumerate(t['levels']):
    l['order'] = i

# Greenery on the new outer ring, away from streets and buildings.
used = {(l['tile']['x'], l['tile']['y']) for l in t['levels']}
used |= {(d['x'], d['y']) for d in s['decorations'] if 'x' in d}
rnd = random.Random(13)
ring = [(x, y) for x in range(N) for y in range(N)
        if (x < D or y < D or x >= N - D or y >= N - D) and x != 4 + D and y != 4 + D
        and (x, y) not in used]
rnd.shuffle(ring)
kinds = ['tree', 'tree', 'pine', 'tree', 'flowers', 'pine', 'rock', 'tree']
for i, (x, y) in enumerate(ring[:26]):
    s['decorations'].append({'type': kinds[i % len(kinds)], 'x': x, 'y': y})

# Town life: traffic and more people on the longer streets.
street = {'night': 'hide', 'react': 'ring', 'motion': 'path', 'count': 1}
t['ambient'] += [
    {'id': 'car_a', 'kind': 'car', 'emoji': '🚗', 'sprite': ['car', 'car_2'], 'path': 0, 'speed': 1.2, 'size': 0.3, 'seed': 31, **street, 'count': 2},
    {'id': 'taxi', 'kind': 'car', 'emoji': '🚕', 'sprite': 'taxi', 'path': 1, 'speed': 1.0, 'size': 0.3, 'seed': 32, **street},
    {'id': 'bus', 'kind': 'bus', 'emoji': '🚌', 'sprite': 'bus', 'path': 1, 'speed': 0.7, 'size': 0.45, 'seed': 33, **street, 'requires': 'town.post_office'},
    {'id': 'villager_c', 'kind': 'villager', 'motion': 'path', 'emoji': ['🚶', '🚶‍♀️'], 'sprite': ['villager_2', 'villager_3', 'villager'],
     'count': 3, 'path': 1, 'speed': 0.42, 'size': 0.2, 'seed': 34, 'night': 'hide', 'react': 'wave', 'requires': 'town.cafe'},
    {'id': 'villager_d', 'kind': 'villager', 'motion': 'path', 'emoji': ['🚶'], 'sprite': ['villager', 'villager_3'],
     'count': 2, 'path': 0, 'speed': 0.5, 'size': 0.2, 'seed': 35, 'night': 'hide', 'react': 'wave', 'requires': 'town.market'},
]

json.dump(data, open(PATH, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
open(PATH, 'a', encoding='utf-8').write('\n')
print('town', N, 'x', N, len(t['levels']), 'levels', len(s['decorations']), 'decorations')
