"""Cuts head-and-shoulders avatars from Kenney's Toon Characters (CC0).

Usage:
    python3 tool/build_avatars.py <kenney-dir>

Writes assets/avatars/<id>.png (square, transparent, 192 px).
"""

import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHARS = {
    'female_adventurer': 'Female adventurer',
    'female_person': 'Female person',
    'male_adventurer': 'Male adventurer',
    'male_person': 'Male person',
    'robot': 'Robot',
}


def main(kenney):
    out = os.path.join(ROOT, 'assets/avatars')
    os.makedirs(out, exist_ok=True)
    for cid, folder in CHARS.items():
        poses = os.path.join(kenney, 'kenney_toon-characters', folder, 'PNG', 'Poses HD')
        idle = next(f for f in os.listdir(poses) if f.endswith('_idle.png'))
        im = Image.open(os.path.join(poses, idle)).convert('RGBA')
        box = im.getchannel('A').getbbox()
        im = im.crop(box)
        # Head and shoulders: a square from the top of the figure.
        side = min(im.width, round(im.height * 0.62))
        left = (im.width - side) // 2
        bust = im.crop((left, 0, left + side, side))
        canvas = Image.new('RGBA', (side, side), (0, 0, 0, 0))
        canvas.alpha_composite(bust)
        canvas.resize((192, 192), Image.LANCZOS).save(os.path.join(out, f'{cid}.png'), optimize=True)
        print('wrote avatars/' + cid)


if __name__ == '__main__':
    main(sys.argv[1])
