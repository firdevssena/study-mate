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


def giraffe():
    """Tall: long legs and a long neck with the cube head on top."""
    coat, spot, dark = mat('gCoat', 'F2C15A'), mat('gSpot', 'B8743A'), mat('gDark', '6B4A2E')
    box('body', (0.95, 1.3, 0.75), (0, 0.15, 1.55), coat, 0.12)
    for (x, y, z) in ((0.48, -0.15, 1.6), (0.48, 0.35, 1.45), (-0.48, 0.0, 1.55), (-0.48, 0.45, 1.65),
                      (0.0, 0.2, 1.93), (0.2, 0.8, 1.6)):
        box('spot', (0.04 if abs(x) > 0.3 else 0.3, 0.26, 0.22) if abs(x) > 0.3 else (0.3, 0.3, 0.04),
            (x, y, z), spot, 0.02)
    # Neck rising from the front of the body, with spots and a short mane.
    box('neck', (0.34, 0.34, 1.5), (0, -0.35, 2.45), coat, 0.08, rot=(-12, 0, 0))
    for z in (2.0, 2.45, 2.9):
        for s in (-1, 1):
            box('neckSpot', (0.04, 0.16, 0.16), (s * 0.18, -0.35 - (z - 2.45) * 0.2, z), spot, 0.01)
    box('mane', (0.08, 0.1, 1.2), (0, -0.18, 2.55), dark, 0.02, rot=(-12, 0, 0))
    box('head', (0.62, 0.7, 0.55), (0, -0.62, 3.35), coat, 0.12)
    box('muzzle', (0.46, 0.22, 0.26), (0, -1.0, 3.22), mat('gMuzzle', 'E8B27A'), 0.06)
    eyes(-0.98, 3.42, 0.17, r=0.11)
    for s in (-1, 1):
        box('ossicone', (0.08, 0.08, 0.26), (s * 0.15, -0.55, 3.72), coat, 0.02)
        box('knob', (0.13, 0.13, 0.11), (s * 0.15, -0.55, 3.88), dark, 0.03)
        box('ear', (0.24, 0.08, 0.1), (s * 0.4, -0.5, 3.5), coat, 0.02, rot=(0, s * -20, 0))
    # Long legs with dark hooves, and a tasselled tail.
    for x in (-0.3, 0.3):
        for y in (-0.3, 0.55):
            box('leg', (0.18, 0.18, 1.2), (x, y, 0.65), coat, 0.03)
            box('hoof', (0.2, 0.2, 0.1), (x, y, 0.05), dark, 0.02)
    box('tail', (0.06, 0.06, 0.6), (0, 0.85, 1.4), coat, 0.01, rot=(-20, 0, 0))
    box('tassel', (0.12, 0.12, 0.16), (0, 0.95, 1.1), dark, 0.03)


def mouse():
    """Tiny: grey cube, big round pink-lined ears, a long pink tail."""
    fur, pink, nose = mat('mFur', 'A9A3A8'), mat('mPink', 'F2A8B8'), mat('mNose', 'E07A93')
    box('body', (0.9, 1.1, 0.75), (0, 0.1, 0.5), fur, 0.16)
    for s in (-1, 1):
        disc('ear', 0.26, 0.08, (s * 0.36, -0.2, 1.02), fur)
        disc('earIn', 0.17, 0.08, (s * 0.36, -0.24, 1.02), pink)
        for dz in (-0.04, 0.04):
            box('whisker', (0.3, 0.01, 0.01), (s * 0.42, -0.5, 0.42 + dz), mat('mWhisker', 'EDEDED'), 0, rot=(0, s * dz * 3, 0))
    box('snout', (0.4, 0.22, 0.26), (0, -0.52, 0.42), fur, 0.08)
    box('nose', (0.12, 0.06, 0.1), (0, -0.64, 0.46), nose, 0.03)
    eyes(-0.45, 0.66, 0.22, r=0.11)
    for x in (-0.28, 0.28):
        for y in (-0.25, 0.4):
            box('paw', (0.2, 0.24, 0.12), (x, y, 0.08), pink, 0.04)
    box('tail1', (0.06, 0.5, 0.06), (0, 0.85, 0.25), pink, 0.02, rot=(15, 0, 0))
    box('tail2', (0.06, 0.06, 0.4), (0, 1.1, 0.42), pink, 0.02, rot=(-30, 0, 0))


def sloth():
    """Asleep, hugging a mossy stump: long arms around it, eyes closed in
    dark patches and a little smile."""
    fur, face, patch = mat('sFur', '9A968F'), mat('sFace', 'E4E1DA'), mat('sPatch', '4F4C48')
    wood, moss, ink = mat('sWood', '7A5532'), mat('sMoss', '7FB35A'), mat('sInk', '2B2B33')
    blush = mat('sBlush', 'F2A0A0')
    # The stump it clings to, a little moss on top.
    bpy.ops.mesh.primitive_cylinder_add(radius=0.42, depth=1.9, location=(0, 0.35, 0.95), vertices=20)
    bpy.context.object.data.materials.append(wood)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.45, depth=0.12, location=(0, 0.35, 1.92), vertices=20)
    bpy.context.object.data.materials.append(moss)
    # Round sleepy body pressed to the front of the stump.
    box('body', (0.9, 0.6, 1.0), (0, -0.25, 0.95), fur, 0.25)
    box('head', (0.85, 0.6, 0.7), (0, -0.4, 1.68), fur, 0.25)
    box('face', (0.66, 0.1, 0.5), (0, -0.7, 1.64), face, 0.18)
    for s in (-1, 1):
        # Dark eye patches with closed, downturned eyelids.
        box('patch', (0.22, 0.04, 0.13), (s * 0.17, -0.76, 1.7), patch, 0.05, rot=(0, s * 15, 0))
        box('lid', (0.13, 0.04, 0.025), (s * 0.17, -0.79, 1.69), ink, 0.01, rot=(0, s * -12, 0))
        disc('blush', 0.06, 0.03, (s * 0.25, -0.765, 1.55), blush)
        # Arms wrapped around the stump, claws hooked on its far side.
        box('arm', (0.2, 0.8, 0.22), (s * 0.48, 0.05, 1.3), fur, 0.08, rot=(0, 0, s * -18))
        box('claw', (0.18, 0.12, 0.08), (s * 0.32, 0.55, 1.33), patch, 0.03)
        box('leg', (0.22, 0.75, 0.22), (s * 0.45, 0.05, 0.55), fur, 0.08, rot=(0, 0, s * -14))
        box('toe', (0.18, 0.12, 0.08), (s * 0.3, 0.52, 0.55), patch, 0.03)
    box('nose', (0.16, 0.05, 0.1), (0, -0.77, 1.6), ink, 0.04)
    # Smile: a small curved line under the nose.
    for x, z, r in ((-0.1, 1.52, 35), (-0.035, 1.485, 10), (0.035, 1.485, -10), (0.1, 1.52, -35)):
        box('smile', (0.08, 0.03, 0.03), (x, -0.765, z), ink, 0.01, rot=(0, r, 0))


def export(path):
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', export_apply=True)


def main():
    out = sys.argv[sys.argv.index('--') + 1]
    os.makedirs(out, exist_ok=True)
    for name, build in (('zebra', zebra), ('flamingo', flamingo), ('giraffe', giraffe), ('mouse', mouse), ('sloth', sloth)):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        _mats.clear()
        build()
        export(os.path.join(out, f'{name}.glb'))
        print('made', name)


if __name__ == '__main__' and 'make_animals' in ' '.join(sys.argv):
    main()
