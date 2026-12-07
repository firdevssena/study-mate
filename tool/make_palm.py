"""The orchard's coconut palm, modelled in Blender: with fruit and without.

    Blender -b -P tool/make_palm.py -- <out-dir>

Writes tree_coconut.png and tree_coconut_leaf.png, trunk base at the
bottom centre like the other orchard trees (tool/make_orchard.py).
"""

import math
import os
import random
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(__file__))
import make_town as T  # noqa: E402
import make_space as S  # noqa: E402
import make_sea as E  # noqa: E402

plain, blob, tube, skin = T.plain, E.blob, E.curve_tube, E.skin


def bark():
    """Ringed palm bark: dark bands around a grey-brown trunk."""
    if 'palmbark' in T._mats:
        return T._mats['palmbark']
    m, nt, bsdf = T._new('palmbark')
    tc = nt.nodes.new('ShaderNodeTexCoord')
    wave = nt.nodes.new('ShaderNodeTexWave')
    wave.bands_direction = 'Z'
    wave.inputs['Scale'].default_value = 3.5
    wave.inputs['Distortion'].default_value = 1.5
    nt.links.new(tc.outputs['Object'], wave.inputs['Vector'])
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].color = T.lin('#5e4a36')
    ramp.color_ramp.elements[1].color = T.lin('#a58a68')
    nt.links.new(wave.outputs['Fac'], ramp.inputs['Fac'])
    nt.links.new(ramp.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.9
    T._bump(nt, bsdf, wave.outputs['Fac'], 0.6)
    T._mats['palmbark'] = m
    return m


def frond(base, yaw, droop, length, rnd, leaf):
    """A long arching rib with paired leaflets hanging from it."""
    d = Vector((math.cos(yaw), math.sin(yaw), 0))
    pts = []
    for i in range(7):
        t = i / 6
        p = Vector(base) + d * length * t + Vector((0, 0, length * (0.45 * t - droop * t * t)))
        pts.append(tuple(p))
    tube(pts, 0.05, 0.015, leaf)
    side = Vector((-d.y, d.x, 0))
    for i in range(2, 24):
        t = i / 24
        k = int(t * 6)
        a, b = Vector(pts[min(k, 5)]), Vector(pts[min(k + 1, 6)])
        p = a + (b - a) * (t * 6 - k)
        ln = length * 0.32 * math.sin(math.pi * min(1, t * 1.1)) + 0.05
        for s in (-1, 1):
            tip = p + side * s * ln * 0.8 + d * ln * 0.25 + Vector((0, 0, -ln * (0.55 + rnd.uniform(0, 0.25))))
            mid = (p + tip) / 2 + Vector((0, 0, ln * 0.08))
            me = bpy.data.meshes.new('lf')
            w = side * s * 0.0 + d * 0.06
            me.from_pydata([tuple(p - w), tuple(mid), tuple(tip), tuple(mid + d * 0.1)], [], [(0, 1, 2, 3)])
            o = bpy.data.objects.new('lf', me)
            bpy.context.collection.objects.link(o)
            o.modifiers.new('t', 'SOLIDIFY').thickness = 0.01
            o.data.materials.append(leaf)


def palm(fruit):
    rnd = random.Random(7)
    # curved, slightly tapering trunk with a swollen foot
    pts = [(0, 0, 0), (0.05, 0, 1.2), (0.2, 0, 2.6), (0.45, 0, 3.8), (0.75, 0, 4.8)]
    tube(pts, 0.32, 0.2, bark(), res=24)
    blob((0, 0, 0.1), 0.42, bark(), (1, 1, 0.4))
    top = Vector(pts[-1])
    blob(tuple(top), 0.3, skin('crown', '#6a7a3a', '#8a9a4a', 8, 0.7, coat=0), (1, 1, 0.8))
    leaf = skin('palmleaf', '#1f5e22', '#4f9a35', 4, 0.5)
    for k in range(9):
        yaw = k / 9 * math.tau + rnd.uniform(-0.15, 0.15)
        frond(top, yaw, 0.95 + rnd.uniform(0, 0.35), 2.4 + rnd.uniform(0, 0.5), rnd, leaf)
    # two young fronds pointing up
    for yaw in (0.6, 2.8):
        frond(top, yaw, 0.2, 1.4, rnd, leaf)
    if fruit:
        nut = skin('coconut', '#5f7a2a', '#a08a3a', 6, 0.45)
        old = skin('coconutold', '#6b4a2a', '#9a6a3a', 10, 0.7, coat=0)
        for k in range(7):
            a = k / 7 * math.tau + 0.3
            # hung in front of the trunk, below the crown, where they show
            p = top + Vector((math.cos(a) * 0.38, math.sin(a) * 0.3 - 0.18, -0.35 - (k % 2) * 0.15))
            blob(tuple(p), 0.26, old if k % 3 == 0 else nut, (1, 1, 1.15))


def main():
    os.makedirs(T.OUT, exist_ok=True)
    for name, fruit in (('tree_coconut', True), ('tree_coconut_leaf', False)):
        S.stage()
        T._mats.clear()
        palm(fruit)
        bpy.context.view_layer.update()
        S.camera_and_light(name, (0.0, -1.0, 0.3))
        sc = bpy.context.scene
        sc.world.node_tree.nodes['Background'].inputs['Color'].default_value = (0.62, 0.75, 0.95, 1)
        sc.world.node_tree.nodes['Background'].inputs['Strength'].default_value = 1.0
        bpy.data.objects['sun'].data.energy = 4.0
        sc.render.filepath = os.path.join(T.OUT, f'{name}.png')
        bpy.ops.render.render(write_still=True)
        print('thing', name)


if __name__ == '__main__':
    main()
