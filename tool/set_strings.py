"""Overwrites existing strings in some languages from a JSON spec:

    {"key": {"tr": "...", "en": "..."}}

Usage (from the repo root): python3 tool/set_strings.py spec.json"""
import json
import pathlib
import sys

spec = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding='utf-8'))
for path in sorted(pathlib.Path('lib/l10n').glob('app_*.arb')):
    lang = path.stem.split('_', 1)[1]
    data = json.loads(path.read_text(encoding='utf-8'))
    for key, texts in spec.items():
        if lang in texts and key in data:
            data[key] = texts[lang]
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
print('ok')
