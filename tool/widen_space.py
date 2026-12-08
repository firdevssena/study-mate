"""Grows the space station world to 1800x1700 and adds the deep-space levels (run once).

    python3 tool/widen_space.py

Positions are normalised; sizes are a share of the width. Things tied to
the station (its ring, docked rocket, tethers) keep their size and offset
on screen; planets, belts and far objects spread over the bigger sky.
"""
import json

PATH = 'assets/catalog/catalog.json'
W, H = 1800, 1700
L = ['tr', 'en', 'de', 'es', 'fr', 'it', 'pt', 'ru', 'ar', 'hi', 'ja', 'ko', 'zh', 'id']

data = json.load(open(PATH, encoding='utf-8'))
t = next(t for t in data['themes'] if t['id'] == 'space_station')
s = t['scene']
if s['size']['w'] == W:
    raise SystemExit('already wide')
kx, ky = s['size']['w'] / W, s['size']['h'] / H
s['size'] = {'w': W, 'h': H}
CX, CY = 0.5, 0.47


def near(x, y):
    return round(CX + (x - CX) * kx, 4), round(CY + (y - CY) * ky, 4)


for r in s['regions']:
    if r['type'] == 'orbit':
        r['rx'], r['ry'] = round(r['rx'] * kx, 4), round(r['ry'] * ky, 4)
s['perches'] = [list(near(x, y)) for x, y in s['perches']]
for a in t['ambient']:
    if 'size' in a and a['kind'] != 'whale':
        a['size'] = round(a['size'] * kx, 4)
    if 'reach' in a:
        a['reach'] = round(a['reach'] * kx, 4)
    if a['kind'] == 'drone':
        a['x'], a['y'] = near(a['x'], a['y'])
for l in t['levels']:
    p = l['place']
    p['size'] = round(p['size'] * kx, 4)
    if p['motion'] == 'docked':
        p['x'], p['y'] = near(p['x'], p['y'])
    if 'orbit' in p:  # tighter around the station, ellipses keep their shape
        p['orbit']['ry'] = round(p['orbit']['ry'] * ky / kx * 0.8, 4)

NEW = [
    ('telescope', '🔭', 120, 100, ['Uzay Teleskobu', 'Space Telescope', 'Weltraumteleskop', 'Telescopio espacial', 'Télescope spatial', 'Telescopio spaziale', 'Telescópio espacial', 'Космический телескоп', 'تلسكوب فضائي', 'अंतरिक्ष दूरबीन', '宇宙望遠鏡', '우주 망원경', '太空望远镜', 'Teleskop luar angkasa'],
     {'motion': 'float', 'x': 0.13, 'y': 0.4, 'size': 0.055}),
    ('earth', '🌍', 270, 220, ['Dünya', 'Earth', 'Erde', 'Tierra', 'Terre', 'Terra', 'Terra', 'Земля', 'الأرض', 'पृथ्वी', '地球', '지구', '地球', 'Bumi'],
     {'motion': 'orbit', 'size': 0.065, 'orbit': {'center': [CX, CY], 'rx': 0.3, 'ry': 0.2, 'period': 120, 'phase': 0.4}}),
    ('probe', '📡', 480, 400, ['Uzay Sondası', 'Space Probe', 'Raumsonde', 'Sonda espacial', 'Sonde spatiale', 'Sonda spaziale', 'Sonda espacial', 'Космический зонд', 'مسبار فضائي', 'अंतरिक्ष यान', '宇宙探査機', '우주 탐사선', '太空探测器', 'Wahana antariksa'],
     {'motion': 'float', 'x': 0.88, 'y': 0.62, 'size': 0.05}),
    ('jupiter', '🪐', 750, 620, ['Jüpiter', 'Jupiter', 'Jupiter', 'Júpiter', 'Jupiter', 'Giove', 'Júpiter', 'Юпитер', 'المشتري', 'बृहस्पति', '木星', '목성', '木星', 'Jupiter'],
     {'motion': 'orbit', 'size': 0.11, 'orbit': {'center': [CX, CY], 'rx': 0.44, 'ry': 0.33, 'period': 190, 'phase': 0.3}}),
    ('shuttle', '🚀', 1050, 850, ['Uzay Mekiği', 'Space Shuttle', 'Raumfähre', 'Transbordador', 'Navette spatiale', 'Space Shuttle', 'Ônibus espacial', 'Шаттл', 'مكوك فضائي', 'अंतरिक्ष शटल', 'スペースシャトル', '우주 왕복선', '航天飞机', 'Pesawat ulang-alik'],
     {'motion': 'float', 'x': 0.3, 'y': 0.22, 'size': 0.05}),
    ('lander', '🛸', 1200, 950, ['Ay Modülü', 'Lunar Lander', 'Mondlandefähre', 'Módulo lunar', 'Module lunaire', 'Modulo lunare', 'Módulo lunar', 'Лунный модуль', 'مركبة هبوط قمرية', 'चंद्र लैंडर', '月着陸船', '달 착륙선', '登月舱', 'Pendarat bulan'],
     {'motion': 'float', 'x': 0.16, 'y': 0.86, 'size': 0.045}),
    ('neptune', '🔵', 1800, 1450, ['Neptün', 'Neptune', 'Neptun', 'Neptuno', 'Neptune', 'Nettuno', 'Netuno', 'Нептун', 'نبتون', 'वरुण', '海王星', '해왕성', '海王星', 'Neptunus'],
     {'motion': 'orbit', 'size': 0.06, 'orbit': {'center': [CX, CY], 'rx': 0.47, 'ry': 0.4, 'period': 240, 'phase': 0.58}}),
    ('black_hole', '🕳️', 3000, 2400, ['Kara Delik', 'Black Hole', 'Schwarzes Loch', 'Agujero negro', 'Trou noir', 'Buco nero', 'Buraco negro', 'Чёрная дыра', 'ثقب أسود', 'ब्लैक होल', 'ブラックホール', '블랙홀', '黑洞', 'Lubang hitam'],
     {'motion': 'float', 'x': 0.72, 'y': 0.9, 'size': 0.12}),
]
for name, emoji, mins, price, names, place in NEW:
    t['levels'].append({'id': 'space_station.' + name, 'order': 0, 'emoji': emoji,
                        'name': dict(zip(L, names)), 'requiredMinutes': mins,
                        'coinPrice': price, 'adUnlockable': True, 'place': place,
                        'sprite': name})
t['levels'].sort(key=lambda l: l['requiredMinutes'])
for i, l in enumerate(t['levels']):
    l['order'] = i

json.dump(data, open(PATH, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
open(PATH, 'a', encoding='utf-8').write('\n')
print('space', len(t['levels']), 'levels')
