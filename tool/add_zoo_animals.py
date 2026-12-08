"""Adds eight more animals and greenery to the zoo (run once).

    python3 tool/add_zoo_animals.py
"""
import json

PATH = 'assets/catalog/catalog.json'
L = ['tr', 'en', 'de', 'es', 'fr', 'it', 'pt', 'ru', 'ar', 'hi', 'ja', 'ko', 'zh', 'id']

NEW = [
    ('monkey', '🐒', 120, 100, 'trees', 2, 0.04, 0.016, (0.24, 0.4),
     ['Maymun', 'Monkey', 'Affe', 'Mono', 'Singe', 'Scimmia', 'Macaco', 'Обезьяна', 'قرد', 'बंदर', 'サル', '원숭이', '猴子', 'Monyet']),
    ('kangaroo', '🦘', 270, 220, 'meadow', 2, 0.055, 0.02, (0.48, 0.66),
     ['Kanguru', 'Kangaroo', 'Känguru', 'Canguro', 'Kangourou', 'Canguro', 'Canguru', 'Кенгуру', 'كنغر', 'कंगारू', 'カンガルー', '캥거루', '袋鼠', 'Kanguru']),
    ('crocodile', '🐊', 480, 400, 'waterhole', 1, 0.09, 0.006, (0.74, 0.6),
     ['Timsah', 'Crocodile', 'Krokodil', 'Cocodrilo', 'Crocodile', 'Coccodrillo', 'Crocodilo', 'Крокодил', 'تمساح', 'मगरमच्छ', 'ワニ', '악어', '鳄鱼', 'Buaya']),
    ('hippo', '🦛', 750, 620, 'waterhole', 1, 0.11, 0.008, (0.68, 0.58),
     ['Su Aygırı', 'Hippo', 'Flusspferd', 'Hipopótamo', 'Hippopotame', 'Ippopotamo', 'Hipopótamo', 'Бегемот', 'فرس النهر', 'दरियाई घोड़ा', 'カバ', '하마', '河马', 'Kuda nil']),
    ('bear', '🐻', 1050, 850, 'trees', 1, 0.085, 0.01, (0.16, 0.38),
     ['Boz Ayı', 'Brown Bear', 'Braunbär', 'Oso pardo', 'Ours brun', 'Orso bruno', 'Urso-pardo', 'Бурый медведь', 'دب بني', 'भूरा भालू', 'ヒグマ', '불곰', '棕熊', 'Beruang cokelat']),
    ('rhino', '🦏', 1200, 950, 'savanna', 1, 0.11, 0.012, (0.42, 0.47),
     ['Gergedan', 'Rhino', 'Nashorn', 'Rinoceronte', 'Rhinocéros', 'Rinoceronte', 'Rinoceronte', 'Носорог', 'وحيد القرن', 'गैंडा', 'サイ', '코뿔소', '犀牛', 'Badak']),
    ('tiger', '🐅', 1800, 1450, 'bamboo', 1, 0.085, 0.014, (0.64, 0.35),
     ['Kaplan', 'Tiger', 'Tiger', 'Tigre', 'Tigre', 'Tigre', 'Tigre', 'Тигр', 'نمر', 'बाघ', 'トラ', '호랑이', '老虎', 'Harimau']),
    ('polar_bear', '🐻‍❄️', 3000, 2400, 'rocks', 1, 0.085, 0.01, (0.72, 0.32),
     ['Kutup Ayısı', 'Polar Bear', 'Eisbär', 'Oso polar', 'Ours polaire', 'Orso polare', 'Urso-polar', 'Белый медведь', 'دب قطبي', 'ध्रुवीय भालू', 'ホッキョクグマ', '북극곰', '北极熊', 'Beruang kutub']),
]

data = json.load(open(PATH, encoding='utf-8'))
t = next(t for t in data['themes'] if t['id'] == 'zoo')
if any(l['id'] == 'zoo.tiger' for l in t['levels']):
    raise SystemExit('already added')
for i, (name, emoji, mins, price, region, herd, size, speed, (x, y), names) in enumerate(NEW):
    t['levels'].append({'id': 'zoo.' + name, 'order': 0, 'emoji': emoji, 'name': dict(zip(L, names)),
                        'requiredMinutes': mins, 'coinPrice': price, 'adUnlockable': True,
                        'place': {'motion': 'roam', 'region': region, 'herd': herd, 'size': size,
                                  'speed': speed, 'seed': 240 + i * 17, 'x': x, 'y': y},
                        'sprite': name})
t['levels'].sort(key=lambda l: l['requiredMinutes'])
for i, l in enumerate(t['levels']):
    l['order'] = i

# A fuller, wilder landscape: trees and pines along the edges, flowers in the meadows.
tree = {'type': 'bush', 'emoji': '🌳', 'sprite': 'tree'}
pine = {'type': 'bush', 'emoji': '🌲', 'sprite': 'pine'}
fl = {'type': 'flowers', 'emoji': '🌼', 'sprite': 'flowers', 'size': 0.03}
t['scene']['decorations'] += [
    {**tree, 'x': 0.03, 'y': 0.33, 'size': 0.055}, {**tree, 'x': 0.28, 'y': 0.3, 'size': 0.05},
    {**pine, 'x': 0.31, 'y': 0.33, 'size': 0.045}, {**tree, 'x': 0.55, 'y': 0.31, 'size': 0.05},
    {**pine, 'x': 0.58, 'y': 0.33, 'size': 0.045}, {**tree, 'x': 0.78, 'y': 0.3, 'size': 0.05},
    {**pine, 'x': 0.99, 'y': 0.36, 'size': 0.05}, {**tree, 'x': 0.6, 'y': 0.72, 'size': 0.045},
    {**tree, 'x': 0.3, 'y': 0.72, 'size': 0.045}, {**pine, 'x': 0.02, 'y': 0.62, 'size': 0.05},
    {**fl, 'x': 0.25, 'y': 0.7}, {**fl, 'x': 0.38, 'y': 0.74}, {**fl, 'x': 0.63, 'y': 0.69},
    {**fl, 'x': 0.84, 'y': 0.73}, {**fl, 'x': 0.97, 'y': 0.7},
]

json.dump(data, open(PATH, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
open(PATH, 'a', encoding='utf-8').write('\n')
print('zoo', len(t['levels']), 'levels')
