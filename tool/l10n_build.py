"""Builds lib/l10n/app_<lang>.arb from tool/l10n_src/<lang>.txt (key=value per
line) and checks each value keeps the English placeholders.

    python3 tool/l10n_build.py            # every tool/l10n_src/*.txt
"""

import glob
import json
import os
import re
import sys

EN = json.load(open('lib/l10n/app_en.arb'))
KEYS = [k for k in EN if not k.startswith('@')]


def holders(s):
    # top-level {name} and {name, plural, ...}
    return set(re.findall(r'\{(\w+)[,}]', s))


def build(src):
    lang = os.path.basename(src)[:-4]
    out = {'@@locale': lang}
    errors = []
    for line in open(src, encoding='utf-8'):
        line = line.rstrip('\n')
        if not line.strip() or line.startswith('#'):
            continue
        k, v = line.split('=', 1)
        if k not in EN:
            errors.append(f'unknown key {k}')
            continue
        if "plural," not in v and holders(v) != holders(EN[k]):
            errors.append(f'{k}: placeholders {holders(v)} != {holders(EN[k])}')
        out[k] = v
    missing = [k for k in KEYS if k not in out and k != 'appTitle']
    out.setdefault('appTitle', EN['appTitle'])
    for e in errors:
        print(f'{lang}: {e}')
    print(f'{lang}: {len(out) - 1} strings, {len(missing)} missing'
          + (f' ({", ".join(missing[:8])})' if missing else ''))
    json.dump(out, open(f'lib/l10n/app_{lang}.arb', 'w', encoding='utf-8'),
              ensure_ascii=False, indent=2)
    return not errors


if __name__ == '__main__':
    ok = all([build(p) for p in sorted(glob.glob('tool/l10n_src/*.txt'))])
    sys.exit(0 if ok else 1)
