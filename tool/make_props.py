"""Small landmarks for the World Tour map, the map plane, and orchard
props (bucket, fruit basket), in the same low-poly style as the kits.

Usage (Blender 4.x, background):
    Blender -b -P tool/make_props.py -- <out-dir>
"""

import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_animals import _mats, box, export, mat  # noqa: E402
from make_creatures import ball, cone, torus  # noqa: E402


def cyl(name, r, depth, at, color, verts=16, rot=(0, 0, 0), r2=None):
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=depth, location=at, vertices=verts,
                                            rotation=[math.radians(a) for a in rot])
    else:
        bpy.ops.mesh.primitive_cone_add(radius1=r, radius2=r2, depth=depth, location=at, vertices=verts,
                                        rotation=[math.radians(a) for a in rot])
    o = bpy.context.object
    o.name = name
    o.data.materials.append(color)
    return o


def dome(name, r, at, color):
    o = ball(name, r, at, color)
    # Keep the top half only.
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='DESELECT')
    bpy.ops.object.mode_set(mode='OBJECT')
    for v in o.data.vertices:
        v.select = v.co.z < -0.001
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.delete(type='VERT')
    bpy.ops.object.mode_set(mode='OBJECT')
    return o


def base(color='D9CBB0'):
    cyl('base', 1.1, 0.12, (0, 0, 0.06), mat('base', color), verts=24)


# ---------------------------------------------------------------- landmarks

def istanbul():
    stone, lead = mat('ayaStone', 'E7B9A0'), mat('ayaDome', '8C9AA6')
    base()
    box('hall', (1.2, 1.2, 0.6), (0, 0, 0.42), stone, 0.04)
    cyl('drum', 0.45, 0.2, (0, 0, 0.82), stone, 24)
    dome('dome', 0.48, (0, 0, 0.92), lead)
    for s in (-1, 1):
        dome('half', 0.3, (s * 0.5, 0, 0.72), lead)
    for (x, y) in ((-0.75, -0.75), (0.75, -0.75), (-0.75, 0.75), (0.75, 0.75)):
        cyl('minaret', 0.07, 1.5, (x, y, 0.85), mat('minaret', 'F0E2D0'), 12)
        cyl('balcony', 0.11, 0.05, (x, y, 1.25), mat('minaret', 'F0E2D0'), 12)
        cone('cap', 0.08, 0.3, (x, y, 1.75), lead, verts=12)


def paris():
    iron = mat('eiffel', '8A6E4E')
    base('C9D8B0')
    for (x, y) in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        box('leg', (0.14, 0.14, 1.0), (x * 0.42, y * 0.42, 0.55), iron, 0.02,
            rot=(y * 20, x * -20, 0))
    box('deck1', (0.8, 0.8, 0.08), (0, 0, 1.02), iron, 0.02)
    cyl('mid', 0.22, 1.0, (0, 0, 1.55), iron, 4, r2=0.1, rot=(0, 0, 45))
    box('deck2', (0.36, 0.36, 0.06), (0, 0, 2.05), iron, 0.01)
    cyl('top', 0.1, 0.8, (0, 0, 2.45), iron, 4, r2=0.02, rot=(0, 0, 45))


def rome():
    stone, dark = mat('colo', 'D9B98A'), mat('coloArch', '7A5E40')
    base()
    n = 24
    for i in range(n):
        a = i * 2 * math.pi / n
        if 0.6 < a < 2.0:
            h = 0.5  # the broken side is lower
        else:
            h = 0.95
        box('wall', (0.28, 0.12, h), (math.cos(a) * 0.85, math.sin(a) * 0.65, 0.12 + h / 2), stone, 0.01,
            rot=(0, 0, math.degrees(a) + 90))
        for z in (0.3, 0.62):
            if z < h:
                box('arch', (0.14, 0.13, 0.18), (math.cos(a) * 0.86, math.sin(a) * 0.66, 0.12 + z), dark, 0.01,
                    rot=(0, 0, math.degrees(a) + 90))
    box('arena', (1.1, 0.75, 0.04), (0, 0, 0.14), mat('sand', 'E8D2A0'), 0.1)


def tokyo():
    red, white = mat('tkRed', 'E0533D'), mat('tkWhite', 'F4F1EA')
    base()
    for i, (r, h, c) in enumerate(((0.55, 0.5, red), (0.4, 0.4, white), (0.3, 0.45, red), (0.2, 0.4, white),
                                    (0.14, 0.45, red))):
        z = 0.12 + sum(x[1] for x in ((0.55, 0.5), (0.4, 0.4), (0.3, 0.45), (0.2, 0.4), (0.14, 0.45))[:i])
        cyl('seg', r, h, (0, 0, z + h / 2), c, 4, r2=r * 0.7, rot=(0, 0, 45))
    box('deck', (0.5, 0.5, 0.14), (0, 0, 1.05), white, 0.03)
    cyl('antenna', 0.04, 0.7, (0, 0, 2.6), red, 8)


def cairo():
    sand, stone = mat('desert', 'E8C98A'), mat('pyramid', 'D9AE6A')
    cyl('base', 1.15, 0.1, (0, 0, 0.05), sand, 24)
    for (x, y, s) in ((-0.25, 0.1, 1.0), (0.55, 0.45, 0.6), (-0.75, -0.45, 0.45)):
        cyl('pyr', 0.72 * s, 1.0 * s, (x, y, 0.1 + 0.5 * s), stone, 4, r2=0, rot=(0, 0, 45))
    box('sphinx', (0.2, 0.42, 0.18), (0.55, -0.55, 0.19), stone, 0.04)
    box('sphinxHead', (0.14, 0.12, 0.16), (0.55, -0.72, 0.32), stone, 0.03)


def new_york():
    green, dark = mat('liberty', '7FB8A0'), mat('libertyDark', '5E9884')
    stone = mat('plinth', 'B8AE9C')
    cyl('base', 1.0, 0.1, (0, 0, 0.05), mat('island', '9CC27A'), 24)
    box('plinth', (0.55, 0.55, 0.7), (0, 0, 0.45), stone, 0.03)
    cyl('robe', 0.22, 1.0, (0, 0, 1.3), green, 12, r2=0.15)
    ball('head', 0.13, (0, 0, 1.92), green)
    for i in range(7):
        a = math.radians(-90 + i * 30)
        box('ray', (0.03, 0.03, 0.18), (math.cos(a) * 0.12, -0.02, 2.05 + math.sin(a + math.pi / 2) * 0.0), dark, 0,
            rot=(0, -math.degrees(a) - 90, 0))
    box('arm', (0.08, 0.08, 0.6), (0.2, 0, 2.05), green, 0.02, rot=(0, 15, 0))
    cyl('torch', 0.07, 0.12, (0.28, 0, 2.38), mat('gold', 'E0B040'), 10)
    ball('flame', 0.08, (0.28, 0, 2.5), mat('flame', 'F2A03D'), scale=(1, 1, 1.4))
    box('tablet', (0.08, 0.16, 0.25), (-0.2, -0.08, 1.45), dark, 0.02)


def rio():
    rock, white = mat('hill', '6E9A5A'), mat('cristo', 'F2EFE8')
    cyl('base', 1.1, 0.1, (0, 0, 0.05), mat('sea', '5FB4C2'), 24)
    ball('mountain', 0.75, (0, 0.1, 0.1), rock, scale=(1, 0.8, 1.2))
    box('plinth', (0.18, 0.18, 0.15), (0, 0.1, 1.0), white, 0.02)
    box('body', (0.16, 0.12, 0.55), (0, 0.1, 1.35), white, 0.03)
    box('arms', (0.85, 0.08, 0.08), (0, 0.1, 1.52), white, 0.02)
    ball('head', 0.07, (0, 0.1, 1.68), white)
    ball('sugarloaf', 0.3, (0.7, -0.45, 0.4), mat('sugar', '8A8F6A'), scale=(0.8, 0.8, 1.4))


def sydney():
    white, stone = mat('opera', 'F6F4EE'), mat('podium', 'C9A47A')
    cyl('base', 1.1, 0.1, (0, 0, 0.05), mat('harbour', '5FB4C2'), 24)
    box('podium', (1.4, 0.8, 0.2), (0, 0, 0.2), stone, 0.03)
    for row, dx in ((0.18, 0.0), (-0.18, 0.12)):
        for i, (x, s) in enumerate(((-0.45, 0.8), (-0.05, 1.0), (0.35, 0.75))):
            o = cone('shell', 0.3 * s, 0.9 * s, (x + dx, row, 0.3 + 0.32 * s), white, rot=(0, -35, 0), verts=3)
            o.scale = (1, 0.6, 1)


# ---------------------------------------------------------------- plane & orchard

def plane():
    """Seen from straight above, nose towards -Y."""
    white, blue = mat('plWhite', 'F4F1EA'), mat('plBlue', '3A6EA5')
    ball('fuselage', 0.25, (0, 0, 0.3), white, scale=(1, 5, 1))
    box('wing', (2.4, 0.4, 0.06), (0, -0.05, 0.28), white, 0.06)
    box('stripe', (2.4, 0.08, 0.07), (0, -0.2, 0.29), blue, 0.02)
    box('tail', (0.9, 0.22, 0.05), (0, 1.1, 0.3), white, 0.04)
    box('fin', (0.05, 0.3, 0.35), (0, 1.1, 0.5), blue, 0.03)
    for s in (-1, 1):
        cyl('engine', 0.1, 0.35, (s * 0.6, -0.2, 0.18), mat('plGrey', 'A7B0BA'), 12, rot=(90, 0, 0))
    ball('cockpit', 0.15, (0, -1.05, 0.38), mat('plGlass', '5A7A99'), scale=(1, 1.2, 0.6))


def bucket():
    metal = mat('bucket', '9FB2BF')
    cyl('pail', 0.45, 0.6, (0, 0, 0.3), metal, 20, r2=0.55)
    cyl('water', 0.5, 0.02, (0, 0, 0.58), mat('water', '6EC3E0'), 20)
    torus('handle', 0.5, 0.025, (0, 0, 0.6), mat('handle', '6B7A85'), rot=(90, 0, 0))


def basket():
    wicker = mat('wicker', 'C9944F')
    cyl('basket', 0.6, 0.45, (0, 0, 0.22), wicker, 20, r2=0.7)
    torus('rim', 0.68, 0.05, (0, 0, 0.45), mat('rim', 'A9773C'))
    for i, (x, y, c) in enumerate(((-0.25, -0.1, 'D9443B'), (0.2, -0.15, 'F2A03D'), (0.0, 0.2, 'D9443B'),
                                   (0.3, 0.2, '8CC03D'), (-0.3, 0.25, 'F2D23D'))):
        ball('fruit', 0.2, (x, y, 0.55), mat(f'fruit{i}', c))
    torus('handle', 0.6, 0.04, (0, 0, 0.45), mat('rim', 'A9773C'), rot=(90, 0, 0))


BUILDS = {
    'landmark_istanbul': istanbul, 'landmark_paris': paris, 'landmark_rome': rome, 'landmark_tokyo': tokyo,
    'landmark_cairo': cairo, 'landmark_new_york': new_york, 'landmark_rio': rio, 'landmark_sydney': sydney,
    'plane': plane, 'bucket': bucket, 'basket': basket,
}


def main():
    out = sys.argv[sys.argv.index('--') + 1]
    os.makedirs(out, exist_ok=True)
    for name, build in BUILDS.items():
        bpy.ops.wm.read_factory_settings(use_empty=True)
        _mats.clear()
        build()
        export(os.path.join(out, f'{name}.glb'))
        print('made', name)


if __name__ == '__main__' and 'make_props' in ' '.join(sys.argv):
    main()
