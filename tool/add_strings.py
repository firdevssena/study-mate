"""Adds strings to every .arb file from a JSON spec:

    {"key": {"en": "...", "tr": "...", ..., "@": {placeholders}}}

Usage (from the repo root): python3 tool/add_strings.py spec.json
Keys already present in a file are left alone; a language missing from the
spec gets the English text."""
import json
import pathlib
import sys

spec = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding='utf-8'))
for path in sorted(pathlib.Path('lib/l10n').glob('app_*.arb')):
    lang = path.stem.split('_', 1)[1]
    data = json.loads(path.read_text(encoding='utf-8'))
    for key, texts in spec.items():
        if key in data:
            continue
        data[key] = texts.get(lang, texts['en'])
        if lang == 'en' and '@' in texts:
            data['@' + key] = {'placeholders': texts['@']}
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
print('ok')
