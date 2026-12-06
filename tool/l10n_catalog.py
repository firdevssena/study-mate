"""Adds every language in tool/l10n_src/catalog.tsv to the {en, tr} name
maps of assets/catalog/catalog.json, matching on the English text."""
import json

rows = [l.rstrip('\n').split('\t') for l in open('tool/l10n_src/catalog.tsv', encoding='utf-8')]
langs, table = rows[0], {r[0]: r for r in rows[1:]}
path = 'assets/catalog/catalog.json'
data = json.load(open(path, encoding='utf-8'))
missing = set()


def walk(x):
    if isinstance(x, dict):
        if 'en' in x and 'tr' in x and all(isinstance(v, str) for v in x.values()):
            row = table.get(x['en'])
            if row is None:
                missing.add(x['en'])
            else:
                for i, lang in enumerate(langs[1:], 1):
                    x[lang] = row[i]
            return
        for v in x.values():
            walk(v)
    elif isinstance(x, list):
        for v in x:
            walk(v)


walk(data)
json.dump(data, open(path, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
print('missing:', sorted(missing))
