"""Google Play screenshots from the App Store frames: Play allows at most
2:1, so each 1320x2868 frame is scaled into 1080x2160 and the sides are
filled with the frame's own edge colours.

    python3 tool/play_shots.py
-> docs/store/play/<lang>/<n>.png, docs/store/play/icon_512.png
"""
import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[1]
W, H = 1080, 2160

for lang in ('tr', 'en'):
    src = ROOT / 'docs/store/screenshots' / lang
    out = ROOT / 'docs/store/play' / lang
    out.mkdir(parents=True, exist_ok=True)
    for f in sorted(src.glob('[0-9].png')):
        im = Image.open(f).convert('RGB')
        s = H / im.height
        im = im.resize((round(im.width * s), H), Image.LANCZOS)
        canvas = Image.new('RGB', (W, H))
        left = (W - im.width) // 2
        # Stretch the outermost columns to fill the sides.
        lcol = im.crop((0, 0, 1, H)).resize((left, H))
        rcol = im.crop((im.width - 1, 0, im.width, H)).resize((W - left - im.width, H))
        canvas.paste(lcol, (0, 0))
        canvas.paste(rcol, (left + im.width, 0))
        canvas.paste(im, (left, 0))
        canvas.save(out / f.name, optimize=True)
        print(out / f.name)

icon = Image.open(ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png').convert('RGB')
icon.resize((512, 512), Image.LANCZOS).save(ROOT / 'docs/store/play/icon_512.png')
print('icon')
