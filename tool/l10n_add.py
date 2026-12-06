"""Adds new strings in every language at once.

    python3 tool/l10n_add.py keys.tsv

keys.tsv: a header row `key<TAB>en<TAB>tr<TAB>de…` then one row per key.
English and Turkish go straight into the ARB files; the other languages
are appended to tool/l10n_src/<lang>.txt. Placeholders are typed from the
optional `ph` column (e.g. `minutes:int,name:String`). Then run
tool/l10n_build.py and `flutter gen-l10n`.
"""

import collections
import json
import sys

rows = [l.rstrip('\n').split('\t') for l in open(sys.argv[1], encoding='utf-8') if l.strip()]
head, rows = rows[0], rows[1:]
col = {h: i for i, h in enumerate(head)}

for lang in ('en', 'tr'):
    path = f'lib/l10n/app_{lang}.arb'
    d = json.load(open(path, encoding='utf-8'), object_pairs_hook=collections.OrderedDict)
    for r in rows:
        k = r[0]
        d[k] = r[col[lang]]
        if lang == 'en' and 'ph' in col and r[col['ph']]:
            d['@' + k] = {'placeholders': {
                n: {'type': t} for n, t in (p.split(':') for p in r[col['ph']].split(','))}}
    open(path, 'w', encoding='utf-8').write(json.dumps(d, ensure_ascii=False, indent=2) + '\n')

for lang in head[1:]:
    if lang in ('en', 'tr', 'ph'):
        continue
    with open(f'tool/l10n_src/{lang}.txt', 'a', encoding='utf-8') as fh:
        for r in rows:
            fh.write(f'{r[0]}={r[col[lang]]}\n')
print('added', len(rows), 'keys')
