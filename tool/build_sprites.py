"""Builds world sprites from Kenney CC0 3D kits (kenney.nl) with Blender.

Usage:
    python3 tool/build_sprites.py <kenney-dir> [only-prefix]

<kenney-dir> holds the unzipped kits (kenney_city-kit-suburban_20, ...).
Each sprite is rendered by tool/render_kenney.py, then trimmed to its
pixels and scaled to the width the scene expects, into assets/worlds/.
Licence: every kit used here is CC0 (see assets/LICENSES.md).
"""

import json
import os
import subprocess
import sys
import tempfile

from PIL import Image

BLENDER = '/Applications/Blender.app/Contents/MacOS/Blender'
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

CITY = 'kenney_city-kit-suburban_20/Models/GLB format/'
NATURE = 'kenney_nature-kit/Models/GLTF format/'
FOREST = 'kenney_mini-forest_1.0/Models/GLB format/'
PETS = 'kenney_cube-pets_1.0/Models/GLB format/'
SPACE = 'kenney_space-kit/Models/GLTF format/'
FURN = 'kenney_furniture-kit/Models/GLTF format/'


# Kenney's nature palette is teal and salmon; nudge it to leaf green and bark brown.
NAT = {}  # recolouring now happens by material name in render_kenney.py


def p(path, at=(0, 0, 0), rot=0, scale=1):
    return {'in': path, 'at': list(at), 'rot': rot, 'scale': scale}


def flowers(cx, cy):
    return [p(NATURE + 'flower_redA.glb', (cx, cy, 0)), p(NATURE + 'flower_yellowA.glb', (cx + 0.18, cy - 0.12, 0)),
            p(NATURE + 'flower_purpleA.glb', (cx - 0.15, cy - 0.2, 0))]


# (out path relative to assets/worlds, width px, job)
SPRITES = [
    # Town: suburban houses with recoloured roofs, plus composed lots.
    ('town/house.png', 320, {'in': CITY + 'building-type-a.glb', 'hue': 0.08}),
    ('town/bakery.png', 320, {'in': CITY + 'building-type-g.glb', 'hue': 0.15}),
    ('town/library.png', 320, {'in': CITY + 'building-type-h.glb', 'hue': 0.68}),
    ('town/school.png', 320, {'in': CITY + 'building-type-e.glb', 'hue': 0.22}),
    ('town/market.png', 320, {'in': CITY + 'building-type-q.glb'}),
    ('town/park.png', 320, {**NAT, 'parts': [
        p(FOREST + 'patch-grass.glb', scale=2.2),
        p(CITY + 'tree-large.glb', (-0.35, 0.35, 0)),
        p(CITY + 'tree-small.glb', (0.45, 0.3, 0)),
        p(NATURE + 'plant_bushLarge.glb', (0.4, -0.4, 0)),
        p(CITY + 'planter.glb', (-0.3, -0.3, 0)),
        *flowers(0.05, -0.05)]}),
    ('town/tower.png', 300, {**NAT, 'parts': [
        p(FOREST + 'building-structure.glb'),
        p(FOREST + 'building-roof.glb', (0, 0, 1.0)),
        p(FOREST + 'flag.glb', (0.35, 0.35, 0))]}),
    ('town/stadium.png', 340, {**NAT, 'parts': [
        p(FOREST + 'patch-grass.glb', scale=3.2),
        p(NATURE + 'fence_planks.glb', (0, 1.25, 0)), p(NATURE + 'fence_planks.glb', (0, -1.25, 0)),
        p(NATURE + 'fence_planks.glb', (1.25, 0, 0), 90), p(NATURE + 'fence_planks.glb', (-1.25, 0, 0), 90),
        p(FOREST + 'flag.glb', (-1.1, 1.1, 0)), p(FOREST + 'flag.glb', (1.1, -1.1, 0)),
        p(FOREST + 'target.glb', (0, 0.9, 0))]}),
    ('town/tree.png', 200, {**NAT, 'in': NATURE + 'tree_oak.glb'}),
    ('town/pine.png', 180, {**NAT, 'in': NATURE + 'tree_pineTallA_detailed.glb'}),
    ('town/rock.png', 160, {**NAT, 'in': NATURE + 'rock_largeA.glb'}),
    ('town/fence.png', 180, {**NAT, 'in': NATURE + 'fence_simple.glb'}),
    ('town/flowers.png', 140, {'parts': flowers(0, 0)}),
    ('town/plot_locked.png', 150, {**NAT, 'in': NATURE + 'sign.glb'}),

    # Zoo: cube animals, low 3/4 view facing left.
    *[(f'zoo/{name}.png', 260, {'in': PETS + f'animal-{pet}.glb', 'view': 'side'})
      for name, pet in [('rabbit', 'bunny'), ('penguin', 'penguin'),
                        ('elephant', 'elephant'), ('lion', 'lion'), ('panda', 'panda')]],
    ('zoo/giraffe.png', 220, {'in': 'custom/giraffe.glb', 'view': 'side'}),
    # Wanderers in the park.
    ('zoo/ambient/cat.png', 140, {'in': PETS + 'animal-cat.glb', 'view': 'side'}),
    ('zoo/ambient/dog.png', 150, {'in': PETS + 'animal-dog.glb', 'view': 'side'}),
    ('zoo/ambient/mouse.png', 100, {'in': 'custom/mouse.glb', 'view': 'side'}),
    ('zoo/ambient/sloth.png', 130, {'in': 'custom/sloth.glb', 'view': 'front'}),
    # Not in Cube Pets: modelled by tool/make_animals.py into <kenney-dir>/custom/.
    ('zoo/zebra.png', 260, {'in': 'custom/zebra.glb', 'view': 'side'}),
    ('zoo/flamingo.png', 200, {'in': 'custom/flamingo.glb', 'view': 'side'}),
    ('zoo/ambient/bird.png', 120, {'in': PETS + 'animal-parrot.glb', 'view': 'side'}),

    # Space station: a glass dome module and a stacked rocket.
    ('space_station/rocket.png', 220, {'stack': True, 'parts': [
        p(SPACE + 'rocket_finsA.glb'), p(SPACE + 'rocket_fuelA.glb'), p(SPACE + 'rocket_topA.glb')]}),
    # Café room props (seen from the front, a little above).
    ('../cafe/plant.png', 160, {'in': FURN + 'pottedPlant.glb', 'view': 'front'}),
    ('../cafe/bookcase.png', 200, {'in': FURN + 'bookcaseOpen.glb', 'view': 'front'}),
    ('../cafe/lamp.png', 120, {'in': FURN + 'lampRoundFloor.glb', 'view': 'front'}),
    ('../cafe/coffee.png', 140, {'in': FURN + 'kitchenCoffeeMachine.glb', 'view': 'front'}),
    ('space_station/ambient/astronaut.png', 140, {'in': SPACE + 'astronautA.glb'}),
    ('space_station/ambient/satellite.png', 160, {'in': SPACE + 'satelliteDish_detailed.glb'}),
    # Our own creatures (tool/make_creatures.py) and kit pieces for the
    # worlds that still drew emoji.
    *[(f'zoo/ambient/{n}.png', w, {'in': f'custom/{n}.glb', 'view': 'side'})
      for n, w in [('duck', 130), ('peacock', 170), ('squirrel', 120), ('turtle', 130)]],
    ('zoo/ambient/butterfly.png', 90, {'in': 'custom/butterfly.glb', 'view': 'front'}),
    ('zoo/tree.png', 200, {'in': NATURE + 'tree_oak.glb'}),
    ('zoo/pine.png', 180, {'in': NATURE + 'tree_pineTallA_detailed.glb'}),
    ('zoo/flowers.png', 140, {'parts': flowers(0, 0)}),
    *[(f'town/ambient/{n}.png', w, {'in': f'custom/{n}.glb', 'view': 'side'})
      for n, w in [('duck', 130), ('hen', 130), ('chick', 90)]],
    ('town/ambient/cat.png', 140, {'in': PETS + 'animal-cat.glb', 'view': 'side'}),
    ('town/ambient/dog.png', 150, {'in': PETS + 'animal-dog.glb', 'view': 'side'}),
    ('town/ambient/bird.png', 120, {'in': PETS + 'animal-parrot.glb', 'view': 'side'}),
    *[(f'aquarium/{n}.png', 240, {'in': f'custom/{src}.glb', 'view': 'side'})
      for n, src in [('goldfish', 'goldfish'), ('tropical', 'tropical'), ('blowfish', 'blowfish'),
                     ('shrimp', 'shrimp'), ('octopus', 'octopus'), ('turtle', 'sea_turtle'), ('dolphin', 'dolphin')]],
    ('aquarium/crab.png', 240, {'in': PETS + 'animal-crab.glb', 'view': 'side'}),
    *[(f'aquarium/ambient/{n}.png', w, {'in': f'custom/{n}.glb', 'view': 'side'})
      for n, w in [('school_fish', 90), ('clownfish', 130), ('jellyfish', 150), ('seahorse', 120),
                   ('ray', 200), ('starfish', 110), ('urchin', 110)]],
    ('aquarium/coral.png', 180, {'in': 'custom/coral.glb', 'view': 'side'}),
    ('aquarium/shell.png', 120, {'in': 'custom/shell.glb'}),
    ('space_station/module.png', 300, {'in': 'custom/module.glb'}),
    ('space_station/ambient/drone.png', 130, {'in': 'custom/drone.glb'}),
    ('space_station/ambient/ufo.png', 180, {'in': 'custom/ufo.glb'}),
    ('space_station/ambient/space_whale.png', 260, {'in': 'custom/space_whale.glb', 'view': 'side'}),
    ('space_station/ambient/asteroid_1.png', 120, {'in': SPACE + 'meteor_detailed.glb', 'mono': ('3B3633', 'B3A89C')}),
    ('space_station/ambient/asteroid_2.png', 110, {'in': SPACE + 'meteor.glb', 'mono': ('3B3633', 'B3A89C')}),
    ('space_station/ambient/asteroid_3.png', 130, {'in': SPACE + 'rock_largeA.glb', 'mono': ('3B3633', 'B3A89C')}),
    *[(f'countries/landmark_{c}.png', 200, {'in': f'custom/landmark_{c}.glb'})
      for c in ['istanbul', 'paris', 'rome', 'tokyo', 'cairo', 'new_york', 'rio', 'sydney', 'london', 'moscow',
                'dubai', 'agra', 'beijing', 'cape_town', 'antarctica', 'machu_picchu', 'mexico', 'san_francisco',
                'mecca']],
    ('countries/plane.png', 160, {'in': 'custom/plane.glb', 'view': 'top', 'turn': 135}),
    ('fruit_garden/sign.png', 120, {'in': NATURE + 'sign.glb'}),
    ('fruit_garden/sprout.png', 90, {'in': NATURE + 'crops_leafsStageA.glb'}),
    ('fruit_garden/bucket.png', 80, {'in': 'custom/bucket.glb'}),
    ('fruit_garden/basket.png', 100, {'in': 'custom/basket.glb'}),
]


def trim(src, dst, width, mono=None, turn=0):
    im = Image.open(src).convert('RGBA')
    if turn:  # degrees anticlockwise (the map plane must point north-east)
        im = im.rotate(turn, resample=Image.BICUBIC, expand=True)
    if mono:  # recolour to a dark-to-light ramp, keeping the shading
        from PIL import ImageOps
        alpha = im.getchannel('A')
        im = ImageOps.colorize(im.convert('L'), '#' + mono[0], '#' + mono[1]).convert('RGBA')
        im.putalpha(alpha)
    box = im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox()
    if box:
        im = im.crop(box)
    h = round(im.height * width / im.width)
    im = im.resize((width, h), Image.LANCZOS)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    im.save(dst, optimize=True)


def main(kenney, only=''):
    todo = [s for s in SPRITES if s[0].startswith(only)]
    tmp = tempfile.mkdtemp()
    jobs = []
    for i, (out, _, job) in enumerate(todo):
        j = dict(job)
        if 'in' in j:
            j['in'] = os.path.join(kenney, j['in'])
        if 'parts' in j:
            j['parts'] = [dict(q, **{'in': os.path.join(kenney, q['in'])}) for q in j['parts']]
        j.setdefault('view', 'iso')
        j['out'] = os.path.join(tmp, f'{i}.png')
        jobs.append(j)
    jf = os.path.join(tmp, 'jobs.json')
    with open(jf, 'w') as f:
        json.dump(jobs, f)
    subprocess.run([BLENDER, '-b', '-P', os.path.join(ROOT, 'tool/render_kenney.py'), '--', jf],
                   check=True, stdout=subprocess.DEVNULL)
    for i, (out, width, job) in enumerate(todo):
        trim(os.path.join(tmp, f'{i}.png'), os.path.join(ROOT, 'assets/worlds', out), width, job.get('mono'), job.get('turn', 0))
        print('wrote', out)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else '')
