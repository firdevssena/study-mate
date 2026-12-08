"""Splits the orchard into four seasons, each with its own fruit (run once).

    python3 tool/seasons_orchard.py

Left to right: spring (apricot, plum, cherry), summer (peach, fig, mango,
coconut), autumn (apple, pear, pomegranate) and winter (orange, mandarin,
lemon). Old fruits keep their minutes and prices.
"""
import json

PATH = 'assets/catalog/catalog.json'
L = ['tr', 'en', 'de', 'es', 'fr', 'it', 'pt', 'ru', 'ar', 'hi', 'ja', 'ko', 'zh', 'id']

NEW = {
    'apricot': ('🍑', 120, 100, ['Kayısı', 'Apricot', 'Aprikose', 'Albaricoque', 'Abricot', 'Albicocca', 'Damasco', 'Абрикос', 'مشمش', 'खुबानी', 'アンズ', '살구', '杏', 'Aprikot']),
    'plum': ('🫐', 270, 220, ['Erik', 'Plum', 'Pflaume', 'Ciruela', 'Prune', 'Prugna', 'Ameixa', 'Слива', 'برقوق', 'आलूबुखारा', 'スモモ', '자두', '李子', 'Plum']),
    'mandarin': ('🍊', 480, 400, ['Mandalina', 'Mandarin', 'Mandarine', 'Mandarina', 'Mandarine', 'Mandarino', 'Tangerina', 'Мандарин', 'يوسفي', 'संतरा (मैंडरिन)', 'みかん', '귤', '橘子', 'Jeruk mandarin']),
    'pomegranate': ('❤️', 750, 620, ['Nar', 'Pomegranate', 'Granatapfel', 'Granada', 'Grenade', 'Melograno', 'Romã', 'Гранат', 'رمان', 'अनार', 'ザクロ', '석류', '石榴', 'Delima']),
    'fig': ('🟣', 1050, 850, ['İncir', 'Fig', 'Feige', 'Higo', 'Figue', 'Fico', 'Figo', 'Инжир', 'تين', 'अंजीर', 'イチジク', '무화과', '无花果', 'Ara']),
}
ZONES = {
    'spring': ['apricot', 'plum', 'cherry'],
    'summer': ['peach', 'fig', 'mango', 'coconut'],
    'autumn': ['apple', 'pear', 'pomegranate'],
    'winter': ['orange', 'mandarin', 'lemon'],
}

data = json.load(open(PATH, encoding='utf-8'))
t = next(t for t in data['themes'] if t['id'] == 'fruit_garden')
s = t['scene']
if any(r['id'] == 'spring' for r in s['regions']):
    raise SystemExit('already split')

for name, (emoji, mins, price, names) in NEW.items():
    t['levels'].append({'id': 'fruit_garden.' + name, 'order': 0, 'emoji': emoji,
                        'name': dict(zip(L, names)), 'requiredMinutes': mins,
                        'coinPrice': price, 'adUnlockable': True, 'place': {}, 'sprite': name})

s['regions'] = [{'id': z, 'type': z, 'x': 0.125 + i * 0.25, 'y': 0.5, 'rx': 0.125, 'ry': 0.5}
                for i, z in enumerate(ZONES)]
slots = [(0.018, 0.43), (0.135, 0.43), (0.018, 0.6), (0.135, 0.6)]
by_kind = {l['sprite']: l for l in t['levels']}
for i, (zone, kinds) in enumerate(ZONES.items()):
    for k, (dx, y) in zip(kinds, slots):
        by_kind[k]['place'] = {'motion': 'orchard', 'region': zone, 'x': round(i * 0.25 + dx, 3), 'y': y,
                               'size': 0.03, 'grid': [4, 2, 0.024, 0.085]}
t['levels'].sort(key=lambda l: l['requiredMinutes'])
for i, l in enumerate(t['levels']):
    l['order'] = i

s['decorations'] = [
    {'type': 'windmill', 'x': 0.022, 'y': 0.37, 'size': 0.05},
    {'type': 'hive', 'x': 0.115, 'y': 0.69, 'size': 0.016},
    {'type': 'hive', 'x': 0.135, 'y': 0.7, 'size': 0.016},
    {'type': 'well', 'x': 0.245, 'y': 0.72, 'size': 0.025},
    {'type': 'pot', 'x': 0.36, 'y': 0.7, 'size': 0.015},
    {'type': 'palm', 'x': 0.49, 'y': 0.4, 'size': 0.05},
    {'type': 'hammock', 'x': 0.47, 'y': 0.74, 'size': 0.06},
    {'type': 'barn', 'x': 0.735, 'y': 0.37, 'size': 0.06},
    {'type': 'fence', 'x': 0.63, 'y': 0.72, 'size': 0.1},
    {'type': 'pot', 'x': 0.86, 'y': 0.72, 'size': 0.015},
]
s['lanterns'] = [[0.12, 0.5], [0.37, 0.5], [0.62, 0.51], [0.87, 0.51]]

json.dump(data, open(PATH, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
open(PATH, 'a', encoding='utf-8').write('\n')
print('orchard', len(t['levels']), 'levels in', list(ZONES))
