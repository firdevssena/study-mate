"""Lists real field recordings on Wikimedia Commons for each focus sound,
with licence and length, so we can pick ones free to ship.

    python3 tool/find_sounds.py rain "heavy rain" ...   (category:query pairs)

Only public-domain, CC0 and CC BY / BY-SA licences are printed.
"""
import json
import sys
import urllib.parse
import urllib.request

API = 'https://commons.wikimedia.org/w/api.php'
UA = {'User-Agent': 'StudyMateDev/1.0 (sound sourcing)'}
OK = ('cc0', 'public domain', 'pd', 'cc by 4.0', 'cc by 3.0', 'cc by 2.0', 'cc by-sa 4.0', 'cc by-sa 3.0')


def get(params):
    url = API + '?' + urllib.parse.urlencode({**params, 'format': 'json'})
    with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30) as r:
        return json.load(r)


def search(q, limit=25):
    res = get({
        'action': 'query', 'generator': 'search', 'gsrsearch': f'{q} filetype:audio',
        'gsrnamespace': 6, 'gsrlimit': limit,
        'prop': 'imageinfo', 'iiprop': 'url|size|mediatype|extmetadata|metadata',
    })
    out = []
    for p in (res.get('query') or {}).get('pages', {}).values():
        ii = (p.get('imageinfo') or [{}])[0]
        meta = ii.get('extmetadata') or {}
        lic = (meta.get('LicenseShortName') or {}).get('value', '')
        if not any(lic.lower().startswith(o) for o in OK):
            continue
        length = 0.0
        for m in ii.get('metadata') or []:
            if m.get('name') == 'length':
                length = float(m.get('value') or 0)
        artist = (meta.get('Artist') or {}).get('value', '')
        out.append((p['title'], lic, round(length), ii.get('size', 0) // 1024, ii.get('url'), artist[:60]))
    return out


if __name__ == '__main__':
    for arg in sys.argv[1:]:
        cat, q = arg.split(':', 1)
        print(f'== {cat}: {q}')
        for t, lic, sec, kb, url, artist in sorted(search(q), key=lambda r: -r[2]):
            if sec >= 40:
                print(f'  {sec:5d}s {kb:6d}KB  {lic:14s} {t}  | {artist}')
