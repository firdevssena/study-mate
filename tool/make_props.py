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


def london():
    stone, roof, face = mat('bbStone', 'D8C08E'), mat('bbRoof', '5B6A73'), mat('bbFace', 'F4EEDC')
    base('B9CFA0')
    box('parliament', (1.5, 0.45, 0.4), (-0.25, 0.35, 0.32), stone, 0.02)
    for i in range(6):
        cone('spire', 0.06, 0.25, (-0.9 + i * 0.26, 0.35, 0.64), roof, verts=4)
    box('tower', (0.4, 0.4, 1.6), (0.6, -0.2, 0.92), stone, 0.02)
    for s in (-1, 1):
        cyl('clock', 0.15, 0.03, (0.6, -0.2 + s * 0.21, 1.45), face, 20, rot=(90, 0, 0))
        cyl('clockX', 0.15, 0.03, (0.6 + s * 0.21, -0.2, 1.45), face, 20, rot=(0, 90, 0))
    box('belfry', (0.44, 0.44, 0.25), (0.6, -0.2, 1.85), stone, 0.02)
    cone('roof', 0.3, 0.6, (0.6, -0.2, 2.28), roof, verts=4, rot=(0, 0, 45))
    box('redbus', (0.35, 0.16, 0.2), (-0.55, -0.55, 0.24), mat('bus', 'D8342C'), 0.03)
    box('redbus2', (0.35, 0.16, 0.16), (-0.55, -0.55, 0.42), mat('bus', 'D8342C'), 0.03)


def moscow():
    red, white = mat('svRed', 'C9433A'), mat('svWhite', 'F1E6D2')
    domes = [mat('d1', '2F8F5B'), mat('d2', 'E0B040'), mat('d3', '3A6EA5'), mat('d4', 'E0703D'), mat('d5', '9B4FB0')]
    base('D9D2C4')
    box('church', (1.0, 1.0, 0.5), (0, 0, 0.37), red, 0.03)
    cyl('centre', 0.22, 1.1, (0, 0, 1.0), red, 12, r2=0.14)
    ball('cdome', 0.2, (0, 0, 1.62), domes[1], scale=(1, 1, 1.25))
    cone('ctip', 0.08, 0.3, (0, 0, 1.9), domes[1], verts=8)
    for i, (x, y) in enumerate(((-0.45, -0.45), (0.45, -0.45), (-0.45, 0.45), (0.45, 0.45))):
        cyl('tower', 0.14, 0.6, (x, y, 0.85), white if i % 2 else red, 12)
        o = ball('onion', 0.17, (x, y, 1.25), domes[(i + 2) % 5], scale=(1, 1, 1.2))
        cone('tip', 0.07, 0.25, (x, y, 1.48), domes[(i + 2) % 5], verts=8)
        torus('ridge', 0.15, 0.02, (x, y, 1.22), white)


def dubai():
    glass, steel = mat('bkGlass', '8FB6CF'), mat('bkSteel', 'C8D3DC')
    cyl('base', 1.1, 0.1, (0, 0, 0.05), mat('dsand', 'E8D2A0'), 24)
    z = 0.1
    for i, (r, h) in enumerate(((0.42, 0.6), (0.34, 0.55), (0.27, 0.55), (0.2, 0.5), (0.14, 0.45), (0.09, 0.4))):
        for a in range(3):
            ang = math.radians(a * 120 + i * 10)
            cyl('wing', r * 0.55, h, (math.cos(ang) * r * 0.5, math.sin(ang) * r * 0.5, z + h / 2),
                glass if a % 2 else steel, 8)
        cyl('core', r * 0.6, h, (0, 0, z + h / 2), steel, 12)
        z += h
    cyl('spire', 0.04, 0.8, (0, 0, z + 0.4), steel, 8, r2=0.005)
    ball('palm', 0.12, (0.7, -0.5, 0.45), mat('dpalm', '4E9A4A'), scale=(1.4, 1.4, 0.5))
    cyl('palmT', 0.025, 0.35, (0.7, -0.5, 0.28), mat('dtrunk', '9A7045'), 6)


def mecca():
    """The Kaaba in its black kiswa with the gold band and door, on the round
    white marble court, ringed by the arcade and the minarets."""
    marble, shade = mat('mecMarble', 'F4F1EA'), mat('mecShade', 'D8D2C4')
    gold, black = mat('mecGold', 'D6A73A'), mat('mecKiswa', '17171A')
    cyl('court', 1.15, 0.12, (0, 0, 0.06), marble, 40)
    cyl('ring', 0.62, 0.005, (0, 0, 0.125), shade, 40)
    # Arcade around the court: a low colonnade with little domes.
    for i in range(16):
        a = math.radians(i * 22.5)
        x, y = math.cos(a) * 1.02, math.sin(a) * 1.02
        box('arch', (0.2, 0.08, 0.2), (x, y, 0.22), shade, 0.01, rot=(0, 0, i * 22.5 + 90))
        ball('adome', 0.05, (x, y, 0.33), marble)
    # Minarets around the arcade, none in front of the Kaaba.
    for i in range(4):
        a = math.radians(i * 90)
        x, y = math.cos(a) * 1.02, math.sin(a) * 1.02
        cyl('minaret', 0.045, 1.0, (x, y, 0.62), marble, 12)
        cyl('balcony', 0.07, 0.04, (x, y, 0.92), shade, 12)
        cone('mtop', 0.05, 0.2, (x, y, 1.22), gold, verts=10)
    # The Kaaba (a little wider than deep), its gold band and door.
    w, d, h = 0.42, 0.36, 0.48
    box('kaaba', (w, d, h), (0, 0, 0.12 + h / 2), black, 0.01)
    box('band', (w + 0.01, d + 0.01, 0.05), (0, 0, 0.12 + h * 0.72), gold, 0.005)
    box('door', (0.09, 0.012, 0.16), (0.08, -d / 2 - 0.004, 0.12 + 0.16), gold, 0.004)
    box('plinth', (w + 0.04, d + 0.04, 0.03), (0, 0, 0.135), shade, 0.005)
    # Pilgrims in white, circling.
    for i in range(14):
        a = math.radians(i * 360 / 14 + 7)
        r = 0.42 + 0.08 * (i % 2)
        cyl('pilgrim', 0.025, 0.08, (math.cos(a) * r, math.sin(a) * r, 0.165), mat('mecWhite', 'FFFFFF'), 8)


def agra():
    marble, shade = mat('tajMarble', 'F7F3EC'), mat('tajShade', 'DCD3C6')
    base('B9D19A')
    box('plinth', (1.6, 1.6, 0.12), (0, 0, 0.18), shade, 0.02)
    box('hall', (0.9, 0.9, 0.6), (0, 0, 0.54), marble, 0.04)
    for (x, y) in ((0, -0.46), (0, 0.46), (-0.46, 0), (0.46, 0)):
        box('iwan', (0.3 if y else 0.04, 0.04 if y else 0.3, 0.4), (x, y, 0.5), shade, 0.01)
    cyl('drum', 0.28, 0.2, (0, 0, 0.94), marble, 24)
    ball('dome', 0.36, (0, 0, 1.2), marble, scale=(1, 1, 1.15))
    cone('finial', 0.04, 0.3, (0, 0, 1.68), mat('tajGold', 'E0B040'), verts=8)
    for (x, y) in ((-0.32, -0.32), (0.32, -0.32), (-0.32, 0.32), (0.32, 0.32)):
        ball('chhatri', 0.1, (x, y, 0.92), marble)
    for (x, y) in ((-0.72, -0.72), (0.72, -0.72), (-0.72, 0.72), (0.72, 0.72)):
        cyl('minaret', 0.06, 1.2, (x, y, 0.84), marble, 12)
        ball('mtop', 0.08, (x, y, 1.48), marble)
    box('pool', (0.18, 0.7, 0.02), (0, -0.85, 0.13), mat('tajPool', '6EC3E0'), 0.01)


def beijing():
    red, blue, gold = mat('thRed', 'B8372E'), mat('thBlue', '2E5C9E'), mat('thGold', 'E0B040')
    white = mat('thWhite', 'EEE8DC')
    base('C9C3B3')
    for i, r in enumerate((0.95, 0.8, 0.65)):
        cyl('terrace', r, 0.1, (0, 0, 0.17 + i * 0.1), white, 24)
    z = 0.42
    for i, (r, h) in enumerate(((0.45, 0.32), (0.36, 0.25), (0.26, 0.22))):
        cyl('hall', r * 0.75, h, (0, 0, z + h / 2), red, 16)
        cyl('roof', r, 0.14, (0, 0, z + h + 0.07), blue, 24, r2=r * 0.55)
        z += h + 0.14
    ball('knob', 0.07, (0, 0, z + 0.05), gold)


def cape_town():
    rock, green = mat('tmRock', '8C7D6A'), mat('tmGreen', '7FA35E')
    cyl('base', 1.1, 0.1, (0, 0, 0.05), mat('ctSea', '5FB4C2'), 24)
    box('mesa', (1.5, 0.7, 0.75), (0, 0.2, 0.45), rock, 0.15)
    box('slope', (1.7, 0.9, 0.3), (0, 0.15, 0.2), green, 0.15)
    box('cloud', (1.3, 0.5, 0.08), (0, 0.2, 0.86), mat('tmCloud', 'F7F7F5'), 0.04)
    for i, c in enumerate(('E0533D', 'F2C23D', '3A6EA5', '6CBF62')):
        box('house', (0.16, 0.16, 0.16), (-0.6 + i * 0.22, -0.55, 0.18), mat(f'bokaap{i}', c), 0.02)
    cyl('light', 0.06, 0.5, (0.8, -0.6, 0.35), mat('ctLight', 'F2F0EA'), 10)
    cyl('lightTop', 0.07, 0.08, (0.8, -0.6, 0.64), mat('ctLightR', 'D8342C'), 10)


def antarctica():
    ice, snow = mat('anIce', 'CFE6F2'), mat('anSnow', 'F6FAFC')
    cyl('base', 1.1, 0.1, (0, 0, 0.05), mat('anSea', '5E9EC2'), 24)
    ball('floe', 0.95, (0, 0, 0.0), snow, scale=(1, 1, 0.22))
    cyl('berg', 0.35, 0.7, (-0.5, 0.35, 0.4), ice, 5, r2=0.12)
    cyl('berg2', 0.22, 0.45, (0.55, 0.5, 0.3), ice, 5, r2=0.06)
    box('station', (0.7, 0.36, 0.28), (0.15, -0.1, 0.38), mat('anOrange', 'E8743B'), 0.04)
    for s in (-1, 1):
        box('leg', (0.05, 0.05, 0.2), (0.15 + s * 0.28, -0.1, 0.18), mat('anGrey', '8D99A3'), 0)
    box('window', (0.5, 0.02, 0.07), (0.15, -0.29, 0.42), mat('anGlass', '355A7A'), 0)
    cyl('dish', 0.12, 0.03, (0.35, -0.05, 0.62), mat('anGrey', '8D99A3'), 16, rot=(30, 0, 0))
    cyl('pole', 0.015, 0.5, (-0.25, -0.5, 0.35), mat('anGrey', '8D99A3'), 6)
    box('flag', (0.18, 0.01, 0.1), (-0.16, -0.5, 0.55), mat('anFlag', '3A6EA5'), 0)
    black, white, beak = mat('pgBlack', '22262C'), mat('pgWhite', 'F4F4F2'), mat('pgBeak', 'F2A03D')
    for (x, y) in ((-0.55, -0.35), (-0.4, -0.5), (-0.7, -0.15)):
        ball('pbody', 0.09, (x, y, 0.28), black, scale=(1, 0.9, 1.5))
        ball('pbelly', 0.07, (x, y - 0.03, 0.27), white, scale=(1, 0.8, 1.4))
        ball('phead', 0.06, (x, y, 0.44), black)
        cone('pbeak', 0.02, 0.06, (x, y - 0.06, 0.44), beak, rot=(90, 0, 0), verts=6)


def machu_picchu():
    stone, grass, peak = mat('mpStone', 'A9A08E'), mat('mpGrass', '7DAA56'), mat('mpPeak', '5E7F48')
    base('8FB36A')
    for i in range(4):
        box('terrace', (1.6 - i * 0.25, 1.2 - i * 0.18, 0.12), (0.1 * i, 0.1 * i, 0.16 + i * 0.12), grass, 0.03)
    for (x, y) in ((-0.3, -0.2), (0.0, -0.3), (0.25, -0.1), (-0.1, 0.1)):
        box('ruin', (0.22, 0.16, 0.14), (x, y, 0.6), stone, 0.01)
    cone('huayna', 0.55, 1.6, (0.45, 0.45, 0.85), peak, verts=7)
    cone('huaynaTop', 0.18, 0.4, (0.45, 0.45, 1.55), stone, verts=7)
    ball('llama', 0.06, (-0.55, -0.45, 0.32), mat('llama', 'F2EDE4'), scale=(1.6, 1, 1))
    box('llamaNeck', (0.04, 0.04, 0.14), (-0.62, -0.45, 0.42), mat('llama', 'F2EDE4'), 0.01)


def mexico():
    stone, temple = mat('ccStone', 'C8B48A'), mat('ccTemple', 'A8946C')
    base('9CC27A')
    for i in range(6):
        s = 1.3 - i * 0.18
        box('step', (s, s, 0.16), (0, 0, 0.2 + i * 0.16), stone, 0.01)
    box('stair', (0.24, 0.6, 0.9), (0, -0.4, 0.55), temple, 0.01, rot=(-38, 0, 0))
    box('temple', (0.38, 0.38, 0.28), (0, 0, 1.24), temple, 0.02)
    box('door', (0.12, 0.02, 0.16), (0, -0.2, 1.2), mat('ccDark', '3D3226'), 0)
    for (x, y) in ((-0.8, 0.7), (0.85, 0.6), (0.8, -0.7)):
        cyl('trunk', 0.03, 0.3, (x, y, 0.25), mat('ccTrunk', '7A5E40'), 6)
        ball('crown', 0.14, (x, y, 0.44), mat('ccLeaf', '4E8F3E'))


def san_francisco():
    red, sea = mat('ggRed', 'D2553A'), mat('ggSea', '5FB4C2')
    cyl('base', 1.1, 0.1, (0, 0, 0.05), sea, 24)
    for x in (-0.45, 0.45):
        for y in (-0.06, 0.06):
            box('pylon', (0.07, 0.07, 1.3), (x, y, 0.75), red, 0.01)
        for z in (0.7, 1.05, 1.35):
            box('brace', (0.08, 0.16, 0.05), (x, 0, z), red, 0.01)
    box('deck', (2.1, 0.18, 0.06), (0, 0, 0.5), red, 0.01)
    for y in (-0.08, 0.08):
        pts = []
        for i in range(21):
            t = i / 20
            x = -1.05 + 2.1 * t
            if abs(x) <= 0.45:
                z = 0.55 + 0.85 * (x / 0.45) ** 2
            else:
                z = 1.4 - 0.85 * (abs(x) - 0.45) / 0.6
            pts.append((x, y, z))
        for (a, b) in zip(pts, pts[1:]):
            mid = ((a[0] + b[0]) / 2, y, (a[2] + b[2]) / 2)
            ln = math.dist(a, b)
            ang = math.degrees(math.atan2(b[2] - a[2], b[0] - a[0]))
            box('cable', (ln, 0.02, 0.02), mid, red, 0, rot=(0, -ang, 0))
    box('hill', (0.5, 0.6, 0.25), (-0.95, 0.5, 0.15), mat('ggHill', '8FAF6A'), 0.1)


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
    'landmark_london': london, 'landmark_moscow': moscow, 'landmark_dubai': dubai, 'landmark_agra': agra,
    'landmark_beijing': beijing, 'landmark_cape_town': cape_town, 'landmark_antarctica': antarctica,
    'landmark_machu_picchu': machu_picchu, 'landmark_mexico': mexico, 'landmark_san_francisco': san_francisco,
    'landmark_mecca': mecca,
    'plane': plane, 'bucket': bucket, 'basket': basket,
}


def main():
    args = sys.argv[sys.argv.index('--') + 1:]
    out, only = args[0], (args[1] if len(args) > 1 else '')
    os.makedirs(out, exist_ok=True)
    for name, build in BUILDS.items():
        if not name.startswith(only):
            continue
        bpy.ops.wm.read_factory_settings(use_empty=True)
        _mats.clear()
        build()
        export(os.path.join(out, f'{name}.glb'))
        print('made', name)


if __name__ == '__main__' and 'make_props' in ' '.join(sys.argv):
    main()
