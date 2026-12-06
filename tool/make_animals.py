"""Our own cube animals in the style of Kenney's Cube Pets (which has no
zebra or flamingo): rounded boxes, big eyes, stubby legs.

Usage (Blender 4.x, background):
    Blender -b -P tool/make_animals.py -- <out-dir>

Writes <out-dir>/zebra.glb and flamingo.glb, facing -Y like the pets, so
tool/build_sprites.py renders them with the same camera and light.
"""

import math
import os
import sys

import bpy

_mats = {}


def mat(name, hexrgb):
    if name not in _mats:
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        bsdf = m.node_tree.nodes['Principled BSDF']
        bsdf.inputs['Base Color'].default_value = (*[(int(hexrgb[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)], 1)
        bsdf.inputs['Roughness'].default_value = 0.8
        _mats[name] = m
    return _mats[name]


def box(name, size, at, color, bevel=0.06, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at, rotation=[math.radians(r) for r in rot])
    o = bpy.context.object
    o.name = name
    o.scale = size
    bpy.ops.object.transform_apply(scale=True)
    if bevel:
        b = o.modifiers.new('bevel', 'BEVEL')
        b.width = bevel
        b.segments = 3
    o.data.materials.append(color)
    return o


def disc(name, r, depth, at, color):
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=depth, location=at, rotation=(math.pi / 2, 0, 0), vertices=24)
    o = bpy.context.object
    o.name = name
    o.data.materials.append(color)
    return o


def eyes(front_y, z, spread, r=0.17):
    white, black = mat('eyeWhite', 'FFFFFF'), mat('eyeBlack', '2B2B33')
    for s in (-1, 1):
        x = s * spread
        disc('eye', r, 0.04, (x, front_y - 0.01, z), white)
        disc('pupil', r * 0.58, 0.04, (x - s * 0.02, front_y - 0.035, z - 0.01), black)
        disc('glint', r * 0.18, 0.04, (x - s * 0.02 + 0.04, front_y - 0.055, z + 0.04), white)


def zebra():
    white, black, grey = mat('zWhite', 'F4F1EA'), mat('zBlack', '2E2E36'), mat('zSnout', '5A5A63')
    # Body: one big cube, the face on its front (-Y) like the pets.
    box('body', (1.3, 1.5, 1.15), (0, 0, 0.3 + 0.575), white, 0.12)
    # Stripes wrap the sides and back; the face stays clear.
    for i, y in enumerate((-0.25, 0.05, 0.35, 0.62)):
        box(f'stripe{i}', (1.34, 0.1 + (i % 2) * 0.03, 1.0), (0, y, 0.3 + 0.62), black, 0.02, rot=(0, 0, 6 if i % 2 else -6))
    # Snout, nostrils, ears, a black brush mane.
    box('snout', (0.7, 0.22, 0.34), (0, -0.82, 0.3 + 0.3), grey, 0.06)
    for s in (-1, 1):
        box('nostril', (0.08, 0.04, 0.06), (s * 0.15, -0.94, 0.3 + 0.34), black, 0.01)
        box('ear', (0.16, 0.12, 0.3), (s * 0.4, -0.45, 0.3 + 1.3), white, 0.04, rot=(0, s * 12, 0))
        box('earTip', (0.12, 0.13, 0.1), (s * 0.42, -0.45, 0.3 + 1.42), black, 0.03, rot=(0, s * 12, 0))
    box('mane', (0.18, 1.1, 0.18), (0, -0.05, 0.3 + 1.2), black, 0.05)
    eyes(-0.75, 0.3 + 0.82, 0.32)
    # Legs with dark hooves; a tail with a tuft.
    for x in (-0.38, 0.38):
        for y in (-0.48, 0.48):
            box('leg', (0.34, 0.34, 0.24), (x, y, 0.18), white, 0.05)
            box('hoof', (0.36, 0.36, 0.1), (x, y, 0.05), black, 0.03)
    box('tail', (0.08, 0.08, 0.5), (0, 0.8, 0.3 + 0.75), white, 0.02, rot=(-25, 0, 0))
    box('tuft', (0.14, 0.14, 0.18), (0, 0.9, 0.3 + 0.48), black, 0.04)


def flamingo():
    pink, deep, legc = mat('fPink', 'F59AB0'), mat('fDeep', 'E06A8C'), mat('fLeg', 'E8849C')
    beak, tip = mat('fBeak', 'F7EFE6'), mat('fTip', '2E2E36')
    # Body raised on long legs.
    box('body', (1.0, 1.3, 0.85), (0, 0.15, 1.35), pink, 0.14)
    for s in (-1, 1):
        box('wing', (0.12, 0.9, 0.55), (s * 0.52, 0.25, 1.4), deep, 0.06)
    box('tailTuft', (0.6, 0.3, 0.3), (0, 0.85, 1.5), deep, 0.08, rot=(20, 0, 0))
    # A curved neck in three segments up to a cube head.
    box('neck1', (0.24, 0.24, 0.5), (0, -0.38, 1.85), pink, 0.06, rot=(-20, 0, 0))
    box('neck2', (0.24, 0.24, 0.5), (0, -0.42, 2.3), pink, 0.06, rot=(15, 0, 0))
    box('head', (0.62, 0.62, 0.6), (0, -0.45, 2.75), pink, 0.1)
    eyes(-0.77, 2.82, 0.17, r=0.12)
    # The bent beak: pale, then a black tip pointing down.
    box('beak', (0.24, 0.32, 0.18), (0, -0.88, 2.66), beak, 0.04, rot=(25, 0, 0))
    box('beakTip', (0.2, 0.16, 0.2), (0, -1.02, 2.52), tip, 0.04, rot=(40, 0, 0))
    # One leg straight, one tucked up with a knee, as flamingos stand.
    box('legA', (0.1, 0.1, 0.95), (0.18, 0.15, 0.48), legc, 0.02)
    box('footA', (0.26, 0.32, 0.06), (0.18, 0.05, 0.03), legc, 0.02)
    box('legB1', (0.1, 0.1, 0.4), (-0.18, 0.15, 0.75), legc, 0.02)
    box('legB2', (0.1, 0.42, 0.1), (-0.18, 0.0, 0.6), legc, 0.02, rot=(-30, 0, 0))


def export(path):
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', export_apply=True)


def main():
    out = sys.argv[sys.argv.index('--') + 1]
    os.makedirs(out, exist_ok=True)
    for name, build in (('zebra', zebra), ('flamingo', flamingo)):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        _mats.clear()
        build()
        export(os.path.join(out, f'{name}.glb'))
        print('made', name)


main()
