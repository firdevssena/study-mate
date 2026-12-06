"""More of our own cube creatures, for every world that still drew emoji:
park birds and critters, farm birds, sea life and space oddities.

Usage (Blender 4.x, background):
    Blender -b -P tool/make_creatures.py -- <out-dir>

Same style and orientation as tool/make_animals.py (face towards -Y), so
tool/build_sprites.py renders them with the same camera and light.
"""

import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_animals import _mats, box, disc, export, eyes, mat  # noqa: E402


def ball(name, r, at, color, scale=(1, 1, 1), segs=24):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=at, segments=segs, ring_count=segs // 2)
    o = bpy.context.object
    o.name = name
    o.scale = scale
    bpy.ops.object.transform_apply(scale=True)
    bpy.ops.object.shade_smooth()
    o.data.materials.append(color)
    return o


def cone(name, r, depth, at, color, rot=(0, 0, 0), verts=12):
    bpy.ops.mesh.primitive_cone_add(radius1=r, depth=depth, location=at, vertices=verts,
                                    rotation=[math.radians(a) for a in rot])
    o = bpy.context.object
    o.name = name
    o.data.materials.append(color)
    return o


def torus(name, major, minor, at, color, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, location=at,
                                     rotation=[math.radians(a) for a in rot])
    o = bpy.context.object
    o.name = name
    o.data.materials.append(color)
    return o


# ---------------------------------------------------------------- park & farm

def duck():
    white, orange, green = mat('dWhite', 'F6F2E8'), mat('dBill', 'F2A03D'), mat('dHead', '3F7D4E')
    box('body', (0.8, 1.2, 0.6), (0, 0.15, 0.55), white, 0.18)
    box('tail', (0.4, 0.3, 0.3), (0, 0.78, 0.8), white, 0.08, rot=(30, 0, 0))
    box('head', (0.55, 0.55, 0.55), (0, -0.4, 1.1), green, 0.14)
    box('ring', (0.57, 0.57, 0.08), (0, -0.4, 0.84), white, 0.03)
    box('bill', (0.36, 0.3, 0.1), (0, -0.78, 1.02), orange, 0.04)
    eyes(-0.68, 1.2, 0.15, r=0.09)
    for s in (-1, 1):
        box('wing', (0.06, 0.7, 0.35), (s * 0.42, 0.2, 0.6), mat('dWing', 'D9D3C7'), 0.05)
        box('foot', (0.22, 0.3, 0.06), (s * 0.18, -0.05, 0.03), orange, 0.02)
        box('leg', (0.06, 0.06, 0.25), (s * 0.18, 0.05, 0.16), orange, 0)


def hen():
    white, red, yellow = mat('hWhite', 'F7F1E3'), mat('hRed', 'D9443B'), mat('hBeak', 'F2B33D')
    box('body', (0.85, 1.05, 0.8), (0, 0.15, 0.7), white, 0.2)
    box('tail', (0.3, 0.35, 0.5), (0, 0.7, 1.1), white, 0.08, rot=(25, 0, 0))
    box('head', (0.5, 0.5, 0.5), (0, -0.35, 1.25), white, 0.14)
    for i, y in enumerate((-0.45, -0.32, -0.2)):
        box('comb', (0.1, 0.12, 0.18), (0, y, 1.55 + (0.04 if i == 1 else 0)), red, 0.03)
    box('wattle', (0.1, 0.08, 0.16), (0, -0.62, 1.02), red, 0.03)
    box('beak', (0.18, 0.18, 0.12), (0, -0.68, 1.18), yellow, 0.03)
    eyes(-0.6, 1.32, 0.14, r=0.08)
    for s in (-1, 1):
        box('wing', (0.06, 0.6, 0.45), (s * 0.45, 0.2, 0.72), mat('hWing', 'E6DCC8'), 0.06)
        box('leg', (0.06, 0.06, 0.3), (s * 0.18, 0.1, 0.18), yellow, 0)
        box('foot', (0.2, 0.25, 0.05), (s * 0.18, 0.0, 0.03), yellow, 0.01)


def peacock():
    blue, teal, gold = mat('pBlue', '2E6FB7'), mat('pTeal', '2F9C8A'), mat('pGold', 'D9B44A')
    box('body', (0.7, 1.0, 0.75), (0, 0.1, 0.75), blue, 0.18)
    box('neck', (0.3, 0.3, 0.55), (0, -0.3, 1.25), blue, 0.08, rot=(-10, 0, 0))
    box('head', (0.42, 0.45, 0.42), (0, -0.38, 1.6), blue, 0.12)
    for i in range(3):
        box('crest', (0.04, 0.04, 0.22), (-0.08 + i * 0.08, -0.36, 1.92), teal, 0)
        ball('crestTip', 0.05, (-0.08 + i * 0.08, -0.36, 2.05), blue, segs=10)
    box('beak', (0.12, 0.18, 0.1), (0, -0.66, 1.56), mat('pBeak', 'B8A68A'), 0.02)
    eyes(-0.6, 1.66, 0.11, r=0.07)
    # The fan: a half circle of feathers with eyespots, behind the body.
    for i in range(11):
        a = math.radians(-75 + i * 15)
        x, z = math.sin(a) * 1.25, math.cos(a) * 1.25 + 0.75
        f = box('feather', (0.3, 0.05, 1.0), (x * 0.9, 0.62, (z + 0.75) / 2 + 0.25), teal, 0.04, rot=(0, math.degrees(a), 0))
        ball('eyespot', 0.1, (x * 1.15, 0.58, z * 1.05 + 0.1), gold, scale=(1, 0.3, 1.2), segs=12)
        ball('eyespotIn', 0.055, (x * 1.15, 0.55, z * 1.05 + 0.1), blue, scale=(1, 0.3, 1.2), segs=12)
    for s in (-1, 1):
        box('leg', (0.06, 0.06, 0.4), (s * 0.15, 0.1, 0.2), mat('pLeg', '8A7A66'), 0)


def squirrel():
    fur, light = mat('sqFur', 'B5643A'), mat('sqBelly', 'EFD3B0')
    box('body', (0.6, 0.75, 0.75), (0, 0.05, 0.5), fur, 0.18)
    box('belly', (0.4, 0.06, 0.5), (0, -0.33, 0.45), light, 0.05)
    box('head', (0.55, 0.5, 0.5), (0, -0.2, 1.05), fur, 0.15)
    box('snout', (0.28, 0.14, 0.18), (0, -0.5, 0.98), light, 0.05)
    box('nose', (0.08, 0.04, 0.06), (0, -0.58, 1.04), mat('sqNose', '3A2A22'), 0.02)
    eyes(-0.46, 1.13, 0.15, r=0.09)
    for s in (-1, 1):
        box('ear', (0.1, 0.08, 0.2), (s * 0.18, -0.15, 1.38), fur, 0.03)
        box('paw', (0.12, 0.14, 0.12), (s * 0.15, -0.42, 0.62), light, 0.04)
        box('foot', (0.16, 0.3, 0.1), (s * 0.2, -0.05, 0.05), fur, 0.04)
    # The big bushy tail, curling up the back.
    box('tail1', (0.45, 0.4, 0.6), (0, 0.55, 0.5), fur, 0.18, rot=(-20, 0, 0))
    box('tail2', (0.5, 0.45, 0.65), (0, 0.72, 1.05), fur, 0.2, rot=(15, 0, 0))
    box('tailTip', (0.42, 0.38, 0.35), (0, 0.55, 1.45), light, 0.15, rot=(40, 0, 0))


def butterfly():
    """Wings open flat towards the camera (rendered from the front)."""
    body, wing, spot = mat('bfBody', '3A3036'), mat('bfWing', 'F29E3D'), mat('bfSpot', '2E2A30')
    edge = mat('bfEdge', '3A3036')
    box('body', (0.14, 0.14, 0.8), (0, 0, 0.6), body, 0.06)
    ball('head', 0.11, (0, 0, 1.08), body, segs=12)
    for s in (-1, 1):
        box('antenna', (0.02, 0.02, 0.35), (s * 0.1, 0, 1.3), body, 0, rot=(0, s * 25, 0))
        ball('knob', 0.04, (s * 0.18, 0, 1.46), body, segs=8)
        box('wingFedge', (0.66, 0.03, 0.56), (s * 0.4, 0.01, 0.86), edge, 0.14, rot=(0, s * -10, 0))
        box('wingF', (0.58, 0.04, 0.48), (s * 0.4, -0.01, 0.86), wing, 0.12, rot=(0, s * -10, 0))
        box('wingBedge', (0.46, 0.03, 0.42), (s * 0.3, 0.01, 0.38), edge, 0.12, rot=(0, s * 15, 0))
        box('wingB', (0.38, 0.04, 0.34), (s * 0.3, -0.01, 0.38), wing, 0.1, rot=(0, s * 15, 0))
        ball('spot', 0.07, (s * 0.5, -0.04, 0.95), spot, scale=(1, 0.3, 1), segs=10)
        ball('spotW', 0.035, (s * 0.62, -0.04, 0.78), mat('bfWhite', 'FFF6E0'), scale=(1, 0.3, 1), segs=8)


def turtle(sea=False):
    shell = mat('tShell', '5E7F43' if not sea else '6B8F5A')
    rim, skin = mat('tRim', 'C9A15A'), mat('tSkin', '9BB872' if not sea else 'A8C493')
    ball('shell', 0.6, (0, 0.05, 0.45), shell, scale=(1, 1.2, 0.6))
    for (x, y) in ((0, -0.25), (0, 0.3), (0.3, 0.05), (-0.3, 0.05)):
        ball('scute', 0.16, (x, y, 0.75), mat('tScute', '7A9A55'), scale=(1, 1, 0.3), segs=12)
    box('rim', (1.15, 1.4, 0.1), (0, 0.05, 0.3), rim, 0.08)
    box('head', (0.4, 0.42, 0.36), (0, -0.85, 0.45), skin, 0.12)
    eyes(-1.05, 0.52, 0.11, r=0.08)
    for x in (-0.45, 0.45):
        for y in (-0.45, 0.45):
            if sea:
                box('flipper', (0.5, 0.25, 0.06), (x * 1.3, y, 0.3), skin, 0.05, rot=(0, 0, 25 if x * y > 0 else -25))
            else:
                box('leg', (0.22, 0.22, 0.3), (x, y, 0.15), skin, 0.06)
    box('tail', (0.1, 0.25, 0.1), (0, 0.8, 0.3), skin, 0.03)


def chick():
    yellow, orange = mat('cYellow', 'F7D54A'), mat('cBeak', 'F28C2E')
    box('body', (0.7, 0.75, 0.7), (0, 0.05, 0.45), yellow, 0.25)
    box('beak', (0.16, 0.16, 0.1), (0, -0.4, 0.55), orange, 0.03)
    eyes(-0.33, 0.66, 0.15, r=0.08)
    for s in (-1, 1):
        box('wing', (0.06, 0.35, 0.25), (s * 0.37, 0.1, 0.45), yellow, 0.06)
        box('foot', (0.14, 0.18, 0.05), (s * 0.14, -0.05, 0.03), orange, 0.01)


# ---------------------------------------------------------------- sea

def fish(name, body_hex, fin_hex, stripes=None, scale=1.0):
    b, f = mat(name + 'Body', body_hex), mat(name + 'Fin', fin_hex)
    ball('body', 0.5 * scale, (0, 0, 0.6), b, scale=(0.55, 1.1, 0.85))
    if stripes:
        st = mat(name + 'Stripe', stripes)
        for y in (-0.2, 0.15):
            ball('stripe', 0.5 * scale, (0, y * scale, 0.6), st, scale=(0.57, 0.12, 0.87))
    box('tail', (0.08, 0.4 * scale, 0.6 * scale), (0, 0.62 * scale, 0.6), f, 0.04, rot=(0, 0, 0))
    box('dorsal', (0.06, 0.4 * scale, 0.25 * scale), (0, 0.05, 0.6 + 0.45 * scale), f, 0.03, rot=(-15, 0, 0))
    for s in (-1, 1):
        box('pec', (0.04, 0.2 * scale, 0.14 * scale), (s * 0.28 * scale, -0.1, 0.5), f, 0.02, rot=(30, 0, 0))
    eyes(-0.42 * scale, 0.68, 0.14 * scale, r=0.1 * scale)


def goldfish():
    fish('gold', 'F28A2E', 'F7B25A', scale=1.0)


def tropical():
    fish('trop', '3FA0D9', 'F2D23D', stripes='F2D23D')


def clownfish():
    fish('clown', 'F27A2E', '2E2A30', stripes='FFFFFF', scale=0.9)


def school_fish():
    fish('school', '9FB8C9', '7D97A8', scale=0.8)


def blowfish():
    b, spike = mat('bfSkin', 'E8C978'), mat('bfSpike', 'B89A52')
    ball('body', 0.6, (0, 0, 0.7), b)
    ball('belly', 0.5, (0, -0.1, 0.6), mat('bfBelly', 'F6EBCB'), scale=(1.1, 1, 0.9))
    for i in range(14):
        a, e = i * 2.4, math.radians(-50 + (i * 37) % 100)
        d = (math.cos(e) * math.cos(a), math.cos(e) * math.sin(a), math.sin(e))
        cone('spike', 0.06, 0.25, (d[0] * 0.65, d[1] * 0.65, 0.7 + d[2] * 0.65), spike,
             rot=(math.degrees(-math.asin(d[1])) if False else 0, 0, 0))
    box('tail', (0.06, 0.3, 0.4), (0, 0.7, 0.7), spike, 0.03)
    box('mouth', (0.15, 0.06, 0.1), (0, -0.6, 0.6), mat('bfMouth', 'C46A5A'), 0.03)
    eyes(-0.52, 0.85, 0.22, r=0.13)


def shrimp():
    pink = mat('shBody', 'F28C78')
    for i in range(5):
        box('seg', (0.35 - i * 0.04, 0.26, 0.32 - i * 0.03), (0, -0.3 + i * 0.22, 0.5 + math.sin(i * 0.6) * 0.15),
            pink, 0.08, rot=(-20 + i * 18, 0, 0))
    box('fan', (0.3, 0.12, 0.25), (0, 0.8, 0.45), mat('shFan', 'E8705E'), 0.04, rot=(60, 0, 0))
    eyes(-0.45, 0.62, 0.1, r=0.07)
    for s in (-1, 1):
        box('antenna', (0.02, 0.7, 0.02), (s * 0.08, -0.8, 0.75), pink, 0, rot=(-25, 0, s * 10))
        for i in range(3):
            box('leg', (0.03, 0.03, 0.25), (s * 0.12, -0.2 + i * 0.2, 0.28), pink, 0)


def crab():
    red, light = mat('crRed', 'E0533D'), mat('crLight', 'F29A7E')
    box('body', (1.0, 0.75, 0.45), (0, 0, 0.45), red, 0.18)
    for s in (-1, 1):
        box('eyeStalk', (0.05, 0.05, 0.25), (s * 0.18, -0.3, 0.75), red, 0)
        ball('eyeW', 0.08, (s * 0.18, -0.32, 0.9), mat('eyeWhite', 'FFFFFF'), segs=10)
        ball('eyeB', 0.045, (s * 0.18, -0.38, 0.92), mat('eyeBlack', '2B2B33'), segs=10)
        box('arm', (0.15, 0.4, 0.12), (s * 0.55, -0.35, 0.45), red, 0.04, rot=(0, 0, s * -30))
        box('claw', (0.3, 0.3, 0.25), (s * 0.7, -0.62, 0.55), red, 0.08)
        box('clawIn', (0.1, 0.2, 0.1), (s * 0.58, -0.78, 0.62), light, 0.03)
        for i in range(3):
            box('leg', (0.4, 0.07, 0.07), (s * 0.6, -0.05 + i * 0.2, 0.25), red, 0.02, rot=(0, s * 30, 0))


def octopus():
    purple, light = mat('ocBody', '9A5BB8'), mat('ocSuck', 'E8B8E0')
    ball('head', 0.6, (0, 0.1, 1.15), purple, scale=(1, 1, 1.15))
    eyes(-0.48, 1.05, 0.22, r=0.13)
    for i in range(8):
        a = i * math.pi / 4
        x, y = math.cos(a) * 0.45, math.sin(a) * 0.45 + 0.1
        box('arm', (0.16, 0.16, 0.7), (x, y, 0.4), purple, 0.06, rot=(math.degrees(math.sin(a)) * -0.5, math.degrees(math.cos(a)) * 0.5, 0))
        box('curl', (0.15, 0.15, 0.2), (x * 1.6, y * 1.4 if y > 0 else y * 1.6, 0.08), purple, 0.06)
        ball('sucker', 0.04, (x * 1.15, y - 0.06, 0.35), light, segs=8)


def dolphin():
    grey, belly = mat('dpGrey', '7E9BB5'), mat('dpBelly', 'DDE6EE')
    ball('body', 0.5, (0, 0.1, 0.7), grey, scale=(0.7, 2.0, 0.75))
    ball('belly', 0.45, (0, 0, 0.6), belly, scale=(0.6, 1.6, 0.5))
    box('snout', (0.22, 0.4, 0.18), (0, -1.05, 0.62), grey, 0.08)
    box('dorsal', (0.08, 0.35, 0.45), (0, 0.1, 1.15), grey, 0.04, rot=(-30, 0, 0))
    box('tail', (0.8, 0.2, 0.08), (0, 1.15, 0.75), grey, 0.06)
    for s in (-1, 1):
        box('flipper', (0.35, 0.2, 0.06), (s * 0.4, -0.3, 0.45), grey, 0.04, rot=(0, s * 30, 0))
    eyes(-0.78, 0.82, 0.25, r=0.08)


def jellyfish():
    bell, tent = mat('jfBell', 'E7A6D9'), mat('jfTent', 'D98AC8')
    ball('bell', 0.6, (0, 0, 1.2), bell, scale=(1, 1, 0.75))
    box('rim', (1.15, 1.15, 0.12), (0, 0, 0.88), tent, 0.06)
    for i in range(6):
        a = i * math.pi / 3
        box('tentacle', (0.06, 0.06, 0.8), (math.cos(a) * 0.35, math.sin(a) * 0.35, 0.45), tent, 0.02,
            rot=(math.sin(a) * 8, math.cos(a) * 8, 0))
    eyes(-0.48, 1.18, 0.18, r=0.09)


def seahorse():
    y, dark = mat('shY', 'F2B84A'), mat('shDark', 'D9913A')
    box('belly', (0.4, 0.5, 0.7), (0, 0.05, 0.9), y, 0.15)
    box('neck', (0.3, 0.3, 0.45), (0, 0.0, 1.4), y, 0.1, rot=(-15, 0, 0))
    box('head', (0.38, 0.5, 0.38), (0, -0.15, 1.75), y, 0.12)
    box('snout', (0.14, 0.4, 0.14), (0, -0.55, 1.68), y, 0.04)
    box('crown', (0.1, 0.12, 0.2), (0, -0.05, 2.0), dark, 0.03)
    box('fin', (0.04, 0.22, 0.3), (0, 0.33, 1.1), dark, 0.03)
    for i, (yy, zz) in enumerate(((0.2, 0.5), (0.3, 0.3), (0.2, 0.12), (0.0, 0.08))):
        box('tail', (0.22 - i * 0.04, 0.18, 0.22), (0, yy, zz), y, 0.06)
    eyes(-0.41, 1.8, 0.12, r=0.08)


def ray():
    top, belly = mat('rayTop', '6E8FA6'), mat('rayBelly', 'E4ECF1')
    ball('wing', 0.9, (0, 0, 0.5), top, scale=(1.4, 0.9, 0.18))
    ball('under', 0.8, (0, 0, 0.45), belly, scale=(1.3, 0.8, 0.12))
    box('tail', (0.05, 1.2, 0.05), (0, 1.3, 0.5), top, 0.01)
    eyes(-0.7, 0.62, 0.22, r=0.08)


def starfish():
    o = mat('sfOrange', 'F28A4A')
    ball('center', 0.3, (0, 0, 0.2), o, scale=(1, 1, 0.5))
    for i in range(5):
        a = math.radians(90 + i * 72)
        box('arm', (0.26, 0.55, 0.14), (math.cos(a) * 0.4, math.sin(a) * 0.4, 0.15), o, 0.1, rot=(0, 0, math.degrees(a) - 90))
    for i in range(5):
        a = math.radians(90 + i * 72)
        ball('dot', 0.04, (math.cos(a) * 0.4, math.sin(a) * 0.4, 0.24), mat('sfDot', 'F7C29A'), segs=8)


def urchin():
    p = mat('urPurple', '4A3A6B')
    ball('body', 0.4, (0, 0, 0.35), p)
    for i in range(40):
        z = 1 - (i + 0.5) / 40 * 1.4
        r = math.sqrt(max(0, 1 - z * z))
        a = i * 2.39996
        d = (math.cos(a) * r, math.sin(a) * r, z)
        bpy.ops.mesh.primitive_cone_add(radius1=0.035, depth=0.5, vertices=6,
                                        location=(d[0] * 0.55, d[1] * 0.55, 0.35 + d[2] * 0.55))
        o = bpy.context.object
        o.rotation_mode = 'QUATERNION'
        from mathutils import Vector
        o.rotation_quaternion = Vector(d).to_track_quat('Z', 'Y')
        o.data.materials.append(p)


def coral():
    c = mat('coral', 'F07A7A')
    box('trunk', (0.2, 0.2, 0.8), (0, 0, 0.4), c, 0.08)
    for (x, y, z, r) in ((0.3, 0, 0.8, -30), (-0.3, 0.05, 0.9, 30), (0.1, -0.2, 1.1, -10), (-0.1, 0.2, 1.0, 15)):
        box('branch', (0.16, 0.16, 0.6), (x, y, z), c, 0.07, rot=(0, r, 0))
        ball('tip', 0.1, (x * 1.6, y, z + 0.3), mat('coralTip', 'F7A8A0'), segs=10)


def shell():
    s = mat('shell', 'F2D8C2')
    for i in range(7):
        a = math.radians(-60 + i * 20)
        box('rib', (0.14, 0.7, 0.1), (math.sin(a) * 0.35, math.cos(a) * 0.15, 0.1 + math.cos(a) * 0.05), s, 0.05,
            rot=(0, 0, -math.degrees(a)))
    box('hinge', (0.25, 0.15, 0.12), (0, 0.5, 0.08), mat('shellHinge', 'D9B8A0'), 0.04)


# ---------------------------------------------------------------- space

def ufo():
    metal, glass, light = mat('ufoMetal', 'B9C3CC'), mat('ufoGlass', '9ADBE0'), mat('ufoLight', 'F2D24A')
    ball('saucer', 1.0, (0, 0, 0.5), metal, scale=(1.2, 1.2, 0.28))
    ball('dome', 0.5, (0, 0, 0.75), glass, scale=(1, 1, 0.8))
    ball('alien', 0.22, (0, 0, 0.82), mat('alien', '7FC86E'))
    for i in range(8):
        a = i * math.pi / 4
        ball('light', 0.08, (math.cos(a) * 1.05, math.sin(a) * 1.05, 0.48), light, segs=10)


def drone():
    body, dark, eye = mat('drBody', 'E8E6E0'), mat('drDark', '4A5058'), mat('drEye', '5AD1F0')
    box('body', (0.8, 0.8, 0.5), (0, 0, 0.6), body, 0.15)
    box('visor', (0.55, 0.06, 0.2), (0, -0.4, 0.65), dark, 0.04)
    box('eye', (0.18, 0.04, 0.1), (0, -0.44, 0.65), eye, 0.02)
    for (x, y) in ((-0.6, -0.6), (0.6, -0.6), (-0.6, 0.6), (0.6, 0.6)):
        box('armD', (0.6 if x else 0.1, 0.08, 0.06), (x / 2, y / 2, 0.75), dark, 0.02, rot=(0, 0, 45 if x * y > 0 else -45))
        disc('rotor', 0.28, 0.03, (x, y, 0.8), mat('drRotor', 'A7B0BA'))
        o = bpy.context.object
        o.rotation_euler = (0, 0, 0)


def space_whale():
    blue, belly, spot = mat('swBlue', '4B5FA8'), mat('swBelly', 'B9C6E8'), mat('swSpot', 'F2E7A6')
    ball('body', 0.7, (0, 0, 0.8), blue, scale=(0.9, 2.0, 0.85))
    ball('belly', 0.6, (0, -0.1, 0.62), belly, scale=(0.8, 1.7, 0.6))
    box('fluke', (1.2, 0.3, 0.1), (0, 1.5, 1.05), blue, 0.08, rot=(20, 0, 0))
    for s in (-1, 1):
        box('fin', (0.5, 0.3, 0.06), (s * 0.65, -0.2, 0.6), blue, 0.06, rot=(0, s * 25, 0))
    for (x, y, z) in ((0.3, 0.2, 1.35), (-0.25, 0.6, 1.3), (0.1, -0.5, 1.4), (-0.35, -0.1, 1.33)):
        ball('star', 0.06, (x, y, z), spot, segs=8)
    eyes(-1.2, 0.95, 0.35, r=0.1)


def module():
    white, panel, glass = mat('modWhite', 'E9E7E1'), mat('modPanel', '3C5A8C'), mat('modGlass', '8FD3E6')
    bpy.ops.mesh.primitive_cylinder_add(radius=0.55, depth=1.8, location=(0, 0, 0.8), rotation=(0, math.pi / 2, 0), vertices=24)
    o = bpy.context.object
    o.data.materials.append(white)
    bpy.ops.object.shade_smooth()
    for x in (-0.95, 0.95):
        bpy.ops.mesh.primitive_cylinder_add(radius=0.4, depth=0.2, location=(x, 0, 0.8), rotation=(0, math.pi / 2, 0), vertices=24)
        bpy.context.object.data.materials.append(mat('modDock', 'A5ADB5'))
    for s in (-1, 1):
        box('mast', (0.06, 0.06, 0.6), (0, 0, 0.8 + s * 0.85), mat('modMast', '8A939C'), 0)
        box('solar', (1.6, 0.04, 0.55), (0, 0, 0.8 + s * 1.35), panel, 0.02)
    for x in (-0.4, 0, 0.4):
        ball('window', 0.12, (x, -0.52, 0.85), glass, scale=(1, 0.4, 1), segs=12)


BUILDS = {
    'duck': duck, 'hen': hen, 'peacock': peacock, 'squirrel': squirrel, 'butterfly': butterfly,
    'turtle': turtle, 'sea_turtle': lambda: turtle(sea=True), 'chick': chick,
    'goldfish': goldfish, 'tropical': tropical, 'clownfish': clownfish, 'school_fish': school_fish,
    'blowfish': blowfish, 'shrimp': shrimp, 'crab': crab, 'octopus': octopus, 'dolphin': dolphin,
    'jellyfish': jellyfish, 'seahorse': seahorse, 'ray': ray, 'starfish': starfish, 'urchin': urchin,
    'coral': coral, 'shell': shell,
    'ufo': ufo, 'drone': drone, 'space_whale': space_whale, 'module': module,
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


if __name__ == '__main__' and 'make_creatures' in ' '.join(sys.argv):
    main()
