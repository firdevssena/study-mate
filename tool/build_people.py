"""Ambient people from Kenney's Toon Characters (CC0): a still frame and
a 4-frame walking strip, facing left, bottom-centred, like every ambient.

Usage:
    python3 tool/build_people.py <kenney-dir>
"""

import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOON = 'kenney_toon-characters'

# (world/ambient/name, character folder, file prefix, width)
PEOPLE = [
    ('town/ambient/villager', 'Male person', 'malePerson', 90),
    ('town/ambient/villager_2', 'Female person', 'femalePerson', 90),
    ('town/ambient/villager_3', 'Male adventurer', 'maleAdventurer', 90),
    ('town/ambient/baker', 'Female adventurer', 'femaleAdventurer', 90),
    ('town/ambient/child_bike', 'Female person', 'femalePerson', 72),
    ('zoo/ambient/keeper', 'Male adventurer', 'maleAdventurer', 100),
]


def frame(kenney, folder, prefix, pose):
    im = Image.open(os.path.join(kenney, TOON, folder, 'PNG', 'Poses',
                                 f'character_{prefix}_{pose}.png')).convert('RGBA')
    return im.transpose(Image.FLIP_LEFT_RIGHT)  # Kenney walks right; ours face left


def main(kenney):
    for out, folder, prefix, width in PEOPLE:
        frames = [frame(kenney, folder, prefix, f'walk{i}') for i in range(4)]
        # One crop box for all frames, so the figure does not jump.
        box = None
        for f in frames:
            b = f.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox()
            box = b if box is None else (min(box[0], b[0]), min(box[1], b[1]), max(box[2], b[2]), max(box[3], b[3]))
        frames = [f.crop(box) for f in frames]
        h = round(frames[0].height * width / frames[0].width)
        frames = [f.resize((width, h), Image.LANCZOS) for f in frames]
        dst = os.path.join(ROOT, 'assets/worlds', out)
        frames[0].save(dst + '.png', optimize=True)
        strip = Image.new('RGBA', (width * 4, h))
        for i, f in enumerate(frames):
            strip.paste(f, (i * width, 0))
        strip.save(dst + '_walk.png', optimize=True)
        print('wrote', out)


if __name__ == '__main__':
    main(sys.argv[1])
