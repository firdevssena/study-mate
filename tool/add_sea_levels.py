"""Adds the deep-sea aquarium levels to the catalog (idempotent)."""
import json

P = 'assets/catalog/catalog.json'
L = ['tr', 'en', 'de', 'es', 'fr', 'it', 'pt', 'ru', 'ar', 'hi', 'ja', 'ko', 'zh', 'id']
NEW = [
    ('seal', '🦭', 120, 100, ['Fok', 'Seal', 'Robbe', 'Foca', 'Phoque', 'Foca', 'Foca', 'Тюлень', 'فقمة', 'सील', 'アザラシ', '물범', '海豹', 'Anjing laut'],
     {'motion': 'cruise', 'size': 0.0722, 'zone': [0.1, 0.9, 0.18, 0.4], 'seed': 41}),
    ('lobster', '🦞', 270, 220, ['Istakoz', 'Lobster', 'Hummer', 'Langosta', 'Homard', 'Aragosta', 'Lagosta', 'Омар', 'كركند', 'लॉबस्टर', 'ロブスター', '바닷가재', '龙虾', 'Lobster'],
     {'motion': 'crawl', 'size': 0.0444, 'zone': [0.3, 0.8, 0.7, 0.7], 'speed': 0.02, 'seed': 42}),
    ('nautilus', '🐚', 480, 400, ['Nautilus', 'Nautilus', 'Nautilus', 'Nautilo', 'Nautile', 'Nautilo', 'Náutilo', 'Наутилус', 'نوتيلوس', 'नॉटिलस', 'オウムガイ', '앵무조개', '鹦鹉螺', 'Nautilus'],
     {'motion': 'cruise', 'size': 0.0444, 'zone': [0.15, 0.85, 0.3, 0.55], 'seed': 43}),
    ('moray', '🐍', 750, 620, ['Müren', 'Moray Eel', 'Muräne', 'Morena', 'Murène', 'Murena', 'Moreia', 'Мурена', 'ثعبان البحر', 'मोरे ईल', 'ウツボ', '곰치', '海鳝', 'Belut moray'],
     {'motion': 'perch', 'x': 0.14, 'y': 0.6, 'size': 0.0667, 'period': 14}),
    ('swordfish', '🗡️', 1050, 850, ['Kılıç Balığı', 'Swordfish', 'Schwertfisch', 'Pez espada', 'Espadon', 'Pesce spada', 'Peixe-espada', 'Рыба-меч', 'سمك أبو سيف', 'स्वोर्डफ़िश', 'メカジキ', '황새치', '剑鱼', 'Ikan todak'],
     {'motion': 'dash', 'size': 0.0833, 'zone': [0, 1, 0.22, 0.34], 'period': 22, 'duration': 3, 'seed': 44}),
    ('shark', '🦈', 1200, 950, ['Köpek Balığı', 'Shark', 'Hai', 'Tiburón', 'Requin', 'Squalo', 'Tubarão', 'Акула', 'قرش', 'शार्क', 'サメ', '상어', '鲨鱼', 'Hiu'],
     {'motion': 'pass', 'size': 0.1, 'zone': [0, 1, 0.3, 0.45], 'period': 34, 'duration': 14, 'seed': 45}),
    ('orca', '🐋', 1800, 1450, ['Katil Balina', 'Orca', 'Schwertwal', 'Orca', 'Orque', 'Orca', 'Orca', 'Косатка', 'حوت قاتل', 'ओर्का', 'シャチ', '범고래', '虎鲸', 'Paus pembunuh'],
     {'motion': 'pass', 'size': 0.1222, 'zone': [0, 1, 0.12, 0.28], 'period': 46, 'duration': 16, 'seed': 46}),
    ('whale', '🐳', 3000, 2400, ['Balina', 'Whale', 'Wal', 'Ballena', 'Baleine', 'Balena', 'Baleia', 'Кит', 'حوت', 'व्हेल', 'クジラ', '고래', '鲸鱼', 'Paus'],
     {'motion': 'pass', 'size': 0.1667, 'zone': [0, 1, 0.08, 0.2], 'period': 60, 'duration': 24, 'seed': 47}),
]

c = json.load(open(P, encoding='utf-8'))
t = next(t for t in c['themes'] if t['id'] == 'aquarium')
lv = [l for l in t['levels'] if l['id'].split('.')[1] not in {n[0] for n in NEW}]
for name, emoji, mins, price, names, place in NEW:
    lv.append({'id': 'aquarium.' + name, 'order': 0, 'emoji': emoji,
               'name': dict(zip(L, names)), 'requiredMinutes': mins,
               'coinPrice': price, 'adUnlockable': True, 'place': place,
               'sprite': name})
lv.sort(key=lambda l: l['requiredMinutes'])
# locked-preview slots: three rows across the sand
for i, l in enumerate(lv):
    l['order'] = i
    if l['place']['motion'] == 'perch':
        continue
    row, col = divmod(i, 6)
    l['place']['x'] = round(0.15 + col * 0.14, 3)
    l['place']['y'] = [0.72, 0.765, 0.81][row % 3]
t['levels'] = lv
json.dump(c, open(P, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
open(P, 'a').write('\n')
print(len(lv), 'levels')
