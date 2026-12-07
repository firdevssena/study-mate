"""Ambient people for the town and the zoo, modelled in Blender in the same
soft style as tool/make_critters.py: a still frame and four walking frames.

    Blender -b -P tool/make_people.py -- <out-dir> [name ...]

Writes <name>.png and <name>_walk0..3.png, facing left (-x), seen three-
quarter from the front. tool/pack_people.py turns them into the app's
still + 4-frame strips.
"""

import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(__file__))
import make_town as T  # noqa: E402
import make_space as S  # noqa: E402
import make_sea as E  # noqa: E402

plain, blob, tube = T.plain, E.blob, E.curve_tube

SKIN = ['#f1c7a3', '#d9a27a', '#a8714e', '#7a4f33']


def cloth(name, color, rough=0.75):
    return E.skin(name, color, color, 40, rough, coat=0.0)


def person(p, phase=None, kid=False):
    """[p]: colours and extras. [phase] 0–1 through a stride, None = standing."""
    k = 0.72 if kid else 1.0
    skin = plain('skin%s' % p['skin'], p['skin'], 0.55, coat=0.2)
    shirt = cloth('shirt', p['shirt'])
    pants = cloth('pants', p['pants'])
    shoe = plain('shoe', p.get('shoes', '#3a2a22'), 0.5)
    hair = plain('hair', p['hair'], 0.6, coat=0.3)
    swing = 0.0 if phase is None else math.sin(phase * math.tau)
    lift = 0.0 if phase is None else max(0.0, math.cos(phase * math.tau))
    hip = 0.95 * k
    # legs: swing forward/back along x, the lifted foot bends up
    for side, sgn in ((-1, 1), (1, -1)):
        s = swing * sgn
        foot_x = -s * 0.32 * k
        foot_z = 0.08 + (lift if sgn > 0 else max(0.0, -math.cos(phase * math.tau)) if phase is not None else 0) * 0.08
        knee = (foot_x * 0.5 - 0.04, side * 0.13 * k, hip * 0.5 + 0.03)
        if p.get('dress'):
            pass
        tube([(0, side * 0.13 * k, hip), knee, (foot_x, side * 0.13 * k, foot_z + 0.06)], 0.1 * k, 0.085 * k, pants)
        blob((foot_x - 0.06, side * 0.13 * k, foot_z), 0.1 * k, shoe, (1.5, 0.9, 0.6))
    # body
    chest = hip + 0.55 * k
    blob((0, 0, (hip + chest) / 2), 0.33 * k, shirt, (0.85, 1.0, 1.15))
    if p.get('dress'):
        bpy.ops.mesh.primitive_cone_add(vertices=40, radius1=0.38 * k, radius2=0.2 * k, depth=0.55 * k,
                                        location=(0, 0, hip - 0.05 * k))
        o = bpy.context.object
        o.data.materials.append(shirt)
        for f in o.data.polygons:
            f.use_smooth = True
    if p.get('apron'):
        blob((-0.2 * k, 0, hip + 0.15 * k), 0.26 * k, plain('apron', '#f6f3ec', 0.7), (0.25, 0.9, 1.3))
    if p.get('pack'):
        blob((0.27 * k, 0, chest - 0.15 * k), 0.2 * k, cloth('pack', p['pack']), (0.6, 0.9, 1.1))
    # arms swing opposite to the legs
    for side, sgn in ((-1, -1), (1, 1)):
        s = swing * sgn
        sh = (0, side * 0.3 * k, chest - 0.05 * k)
        hand = (-s * 0.28 * k, side * 0.34 * k, hip + 0.02)
        el = ((sh[0] + hand[0]) / 2 - 0.03, side * 0.33 * k, (sh[2] + hand[2]) / 2)
        tube([sh, el, hand], 0.08 * k, 0.07 * k, shirt if p.get('sleeves', True) else skin)
        blob(hand, 0.075 * k, skin)
    # head
    neck = chest + 0.08 * k
    tube([(0, 0, chest - 0.05), (0, 0, neck + 0.05)], 0.08 * k, 0.08 * k, skin)
    hz = neck + 0.28 * k
    r = 0.31 * (1.05 if kid else 1.0)
    blob((0, 0, hz), r, skin, (0.95, 0.92, 1.0))
    blob((-r * 0.95, 0, hz - 0.03), 0.045, skin)  # nose
    for side in (-1, 1):
        E.eye((-r * 0.82, side * 0.11, hz + 0.03), 0.06, (-1, side * 0.3, 0.05))
        blob((0.0, side * r * 0.95, hz), 0.05, skin)  # ears
    blob((-r * 0.82, 0, hz - 0.11), 0.05, plain('mouth', '#b04a4a', 0.5), (0.5, 1.4, 0.35))
    # hair: a cap of hair over the back and top, longer for some
    blob((0.1, 0, hz + 0.08), r * 1.0, hair, (0.9, 1.03, 0.88))
    if p.get('long'):
        blob((0.12, 0, hz - 0.18), r * 0.9, hair, (0.6, 1.0, 1.2))
    if p.get('hat') == 'chef':
        tube([(0, 0, hz + r * 0.7), (0, 0, hz + r * 1.6)], r * 0.75, r * 0.85, plain('chef', '#ffffff', 0.6))
        blob((0, 0, hz + r * 1.7), r * 0.95, plain('chef', '#ffffff', 0.6), (1, 1, 0.6))
    elif p.get('hat') == 'cap':
        blob((0, 0, hz + r * 0.45), r * 1.02, cloth('cap', p['capc']), (1, 1, 0.6))
        blob((-r * 0.9, 0, hz + r * 0.5), r * 0.55, cloth('cap', p['capc']), (1, 0.9, 0.12))
    elif p.get('hat') == 'safari':
        hatm = cloth('safari', '#c9b27a')
        blob((0, 0, hz + r * 0.55), r * 0.95, hatm, (1, 1, 0.65))
        bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=r * 1.6, depth=0.03, location=(0, 0, hz + r * 0.4))
        o = bpy.context.object
        o.data.materials.append(hatm)
        blob((0, 0, hz + r * 0.62), r * 0.97, cloth('band', '#6b4a2a'), (1, 1, 0.15))


PEOPLE = {
    'villager': dict(skin=SKIN[0], shirt='#3f7fd0', pants='#2f3f5e', hair='#5a3a22'),
    'villager_2': dict(skin=SKIN[2], shirt='#d84a5a', pants='#d84a5a', hair='#1e1612', dress=True,
                       long=True, sleeves=False, shoes='#7a2a32'),
    'villager_3': dict(skin=SKIN[1], shirt='#3f8a5a', pants='#6b5a44', hair='#2a1c14', hat='cap',
                       capc='#e0a030', pack='#c2553a'),
    'baker': dict(skin=SKIN[0], shirt='#f2e6d6', pants='#4a4a52', hair='#b07040', hat='chef', apron=True),
    'child_bike': dict(skin=SKIN[3], shirt='#f2c230', pants='#3a6fb0', hair='#120c0a', hat='cap',
                       capc='#d8322a', kid=True),
    'keeper': dict(skin=SKIN[1], shirt='#a8955a', pants='#6b6040', hair='#3a2a1a', hat='safari',
                   shoes='#4a3220'),
}


def main():
    os.makedirs(T.OUT, exist_ok=True)
    for name, p in PEOPLE.items():
        if T.ONLY and name not in T.ONLY:
            continue
        for frame in [None, 0, 1, 2, 3]:
            S.stage()
            T._mats.clear()
            person(p, None if frame is None else frame / 4 + 0.125, kid=p.get('kid', False))
            bpy.context.view_layer.update()
            S.camera_and_light(name, (-0.4, -1, 0.3))
            # a fixed frame so every picture of one person lines up
            cam = bpy.context.scene.camera
            cam.data.ortho_scale = 2.8 * (0.75 if p.get('kid') else 1.0)
            cam.data.shift_x = cam.data.shift_y = 0
            from mathutils import Vector
            d = Vector((-0.4, -1, 0.3)).normalized()
            target = Vector((0, 0, 1.05 * (0.72 if p.get('kid') else 1.0)))
            cam.location = target + d * 60
            bpy.data.objects['sun'].data.energy = 3.5
            sc = bpy.context.scene
            sc.world.node_tree.nodes['Background'].inputs['Color'].default_value = (0.8, 0.85, 1, 1)
            sc.world.node_tree.nodes['Background'].inputs['Strength'].default_value = 0.6
            suffix = '' if frame is None else f'_walk{frame}'
            sc.render.filepath = os.path.join(T.OUT, f'{name}{suffix}.png')
            bpy.ops.render.render(write_still=True)
        print('thing', name)


if __name__ == '__main__':
    main()
