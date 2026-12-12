"""The study café: a large isometric cut-away room with three tables (a
long shared one and two tables for four), and a seated figure for every
seat and every avatar.

Usage (Blender 4.x, background):
    Blender -b -P tool/make_cafe.py -- <kenney-dir> <repo-root>

Writes into <repo-root>/assets/cafe/:
  room.png            the room with empty chairs
  people/<seat>_<avatar>.png  (unused now: the app draws people from
                      tool/make_wardrobe.py layers)
                      one seated person, already cut where the table and
                      chairs hide them (rendered with the room as holdout)
  room.json           image size, seat head points and sprite offsets,
                      all as fractions of the room image

Our own models (CC0 kit pieces for the coffee machine, plants, books).
"""

import json
import math
import os
import sys

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

KENNEY, ROOT = sys.argv[sys.argv.index('--') + 1:][:2]
FURN = os.path.join(KENNEY, 'kenney_furniture-kit/Models/GLTF format/')
OUT = os.path.join(ROOT, 'assets/cafe')
W, H = 1700, 1488

_mats = {}


def mat(name, hexrgb, rough=0.75, emit=0.0):
    key = (name, hexrgb)
    if key not in _mats:
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        b = m.node_tree.nodes['Principled BSDF']
        rgb = [(int(hexrgb[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)]
        b.inputs['Base Color'].default_value = (*rgb, 1)
        b.inputs['Roughness'].default_value = rough
        if emit:
            b.inputs['Emission Color'].default_value = (*rgb, 1)
            b.inputs['Emission Strength'].default_value = emit
        _mats[key] = m
    return _mats[key]


def box(size, at, color, bevel=0.01, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at, rotation=[math.radians(r) for r in rot])
    o = bpy.context.object
    o.scale = size
    bpy.ops.object.transform_apply(scale=True)
    if bevel:
        m = o.modifiers.new('b', 'BEVEL')
        m.width = bevel
        m.segments = 3
    o.data.materials.append(color)
    return o


def cyl(r, depth, at, color, verts=24, r2=None):
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=depth, location=at, vertices=verts)
    else:
        bpy.ops.mesh.primitive_cone_add(radius1=r, radius2=r2, depth=depth, location=at, vertices=verts)
    o = bpy.context.object
    bpy.ops.object.shade_smooth()
    o.data.materials.append(color)
    return o


def ball(r, at, color, scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=at, segments=20, ring_count=10)
    o = bpy.context.object
    o.scale = scale
    bpy.ops.object.transform_apply(scale=True)
    bpy.ops.object.shade_smooth()
    o.data.materials.append(color)
    return o


def kit(name, at, rot=0, scale=1.0):
    before = set(bpy.context.scene.objects)
    bpy.ops.import_scene.gltf(filepath=FURN + name + '.glb')
    new = [o for o in bpy.context.scene.objects if o not in before]
    for o in new:
        if o.parent is None:
            o.location = Vector(at)
            o.rotation_euler.z = math.radians(rot)
            o.scale = (scale, scale, scale)
        if o.type == 'MESH':
            for s in o.material_slots:
                if s.material:
                    b = s.material.node_tree.nodes['Principled BSDF']
                    b.inputs['Metallic'].default_value = 0
                    r, g, bl, _ = b.inputs['Base Color'].default_value
                    if g > r * 1.3 and bl > r * 1.3:  # Kenney's teal leaves
                        b.inputs['Base Color'].default_value = (0.16, 0.33, 0.13, 1)
    return new


# ------------------------------------------------------------------ room

ROOM = 5.0      # floor is ROOM x ROOM, from (-ROOM/2, -ROOM/2)
WALL_H = 1.9
SEAT_Z = 0.24   # seat height
TABLE_Z = 0.42

H2 = ROOM / 2
# Tables: (centre x, centre y, seat x offsets). Seats sit 0.47 in front of
# and behind each table; near ones have their backs to us.
TABLES = [
    (0.5, 0.6, (-0.45, 0.0, 0.45)),   # the long shared table
    (-0.6, -1.3, (-0.225, 0.225)),    # a table for four
    (1.45, -1.3, (-0.225, 0.225)),    # another table for four
]
SEATS = []      # (x, y, facing +1 = towards +y)
for cx, cy, xs in TABLES:
    for dx in xs:
        SEATS.append((cx + dx, cy - 0.47, +1))
    for dx in xs:
        SEATS.append((cx + dx, cy + 0.47, -1))
# Where the pendant lamps hang (and warm light pools).
LAMPS = [(0.15, 0.6), (0.85, 0.6), (-0.6, -1.3), (1.45, -1.3)]
# What can be on the table in front of a seat (rendered as layers).
DESKS = ['laptop', 'notebook', 'tablet', 'book']


def room():
    plaster, pink, cream = mat('plaster', 'EDE3D8'), mat('pinkWall', 'E5CBBF'), mat('cream', 'F6EEE2')
    terrazzo, wood = mat('terrazzo', 'EFE6DA'), mat('oak', 'D8B98E')
    # Floor slab with a thick cut edge, like a diorama, laid with oak planks.
    box((ROOM, ROOM, 0.12), (0, 0, -0.06), terrazzo, 0.004)
    box((ROOM + 0.02, ROOM + 0.02, 0.1), (0, 0, -0.17), mat('slabEdge', 'B59A7C'), 0.004)
    planks = [mat('plank%d' % k, c) for k, c in enumerate(('C9A27A', 'BF9670', 'D1AC84', 'C49C74'))]
    n = int(ROOM / 0.2)
    for i in range(n):
        x = -H2 + 0.1 + i * 0.2
        y0 = -H2
        k = 0
        while y0 < H2 - 0.01:
            length = min(H2 - y0, 0.9 + ((i * 7 + k * 3) % 5) * 0.25)
            box((0.195, length - 0.006, 0.006), (x, y0 + length / 2, 0.003), planks[(i + k) % 4], 0.002)
            y0 += length
            k += 1
    # Back walls (left = -x, back = +y), thick so the cut reads.
    box((0.12, ROOM, WALL_H), (-H2 - 0.06, 0, WALL_H / 2 - 0.12), plaster, 0.004)
    box((ROOM + 0.12, 0.12, WALL_H), (-0.06, H2 + 0.06, WALL_H / 2 - 0.12), pink, 0.004)
    # Wainscot and tiles behind the counter.
    for i in range(16):
        for j in range(7):
            box((0.005, 0.19, 0.09), (-H2 + 0.003, -H2 + 0.12 + i * 0.2, 0.06 + j * 0.1), mat('tile', 'F8F6F2'), 0.003)
    # Neon sign.
    bpy.ops.object.text_add(location=(-H2 + 0.01, -1.0, 0.82), rotation=(math.pi / 2, 0, math.pi / 2))
    t = bpy.context.object
    t.data.body = 'COFFEE'
    t.data.size = 0.22
    t.data.extrude = 0.01
    t.data.materials.append(mat('neon', 'FFFFFF', emit=2.0))
    # Vertical slats on the back wall, with planters.
    for i in range(5):
        box((0.02, 0.02, 1.2), (-0.2 + i * 0.35, H2 - 0.01, 0.95), mat('slat', 'BFA58A'), 0)
    for x in (0.1, 0.85):
        box((0.5, 0.14, 0.06), (x, H2 - 0.08, 1.2), mat('planter', '3E3A36'), 0.004)
        for k in range(4):
            kit('plantSmall1', (x - 0.18 + k * 0.12, H2 - 0.1, 1.23), rot=k * 40, scale=1.4)
    # Bench along the right part of the back wall, with round tables.
    box((1.2, 0.3, 0.06), (0.95, H2 - 0.18, SEAT_Z), wood, 0.01)
    for x in (0.55, 1.2):
        cyl(0.04, TABLE_Z, (x, H2 - 0.55, TABLE_Z / 2), mat('plum', '7A4A5E'))
        cyl(0.2, 0.03, (x, H2 - 0.55, TABLE_Z), mat('terracotta', 'C98A5E'))
        candle(x, H2 - 0.55, TABLE_Z + 0.015)
    # Café counter on the left, curved front in pink, display case.
    counter = mat('counter', 'DDB3A6')
    box((0.5, 1.6, 0.5), (-H2 + 0.6, -0.35, 0.25), counter, 0.04)
    box((0.58, 1.68, 0.04), (-H2 + 0.6, -0.35, 0.52), mat('top', 'F2E8DC'), 0.01)
    box((0.3, 0.45, 0.22), (-H2 + 0.58, -0.75, 0.65), mat('glass', 'CFE6EA', rough=0.1), 0.01)
    for k in range(3):
        cyl(0.05, 0.03, (-H2 + 0.58, -0.88 + k * 0.13, 0.6), mat('cake', '7A4E3A'))
    kit('kitchenCoffeeMachine', (-H2 + 0.45, 0.05, 0.54), rot=90, scale=1.2)
    for k in range(4):
        kit('stoolBar', (-H2 + 0.95, -1.0 + k * 0.33, 0), rot=90, scale=1.0)
    # Shelf with cups above the counter.
    box((0.18, 0.9, 0.03), (-H2 + 0.09, -0.3, 1.42), wood, 0.005)
    for k in range(6):
        cyl(0.035, 0.07, (-H2 + 0.09, -0.65 + k * 0.14, 1.47), mat('cup', 'F6F2EA'))
    # Tall plants and a bookcase.
    kit('pottedPlant', (H2 - 0.25, -H2 + 0.3, 0), scale=1.6)
    kit('pottedPlant', (H2 - 0.25, 0.1, 0), scale=1.3)
    kit('pottedPlant', (-H2 + 0.3, H2 - 0.3, 0), scale=1.9)
    kit('bookcaseOpen', (-H2 + 0.1, 0.85, 0), rot=-90, scale=1.0)
    kit('bookcaseOpen', (-H2 + 0.1, 1.45, 0), rot=-90, scale=1.0)
    # Tall windows on the back wall, with daylight.
    frame, sky = mat('frame', '5B4636'), mat('daylight', 'DDEFF7', emit=1.4)
    for x in (-1.6, -0.9):
        box((0.5, 0.02, 1.0), (x, H2 - 0.005, 0.95), sky, 0)
        box((0.56, 0.04, 0.04), (x, H2 - 0.02, 1.47), frame, 0.004)
        box((0.56, 0.04, 0.04), (x, H2 - 0.02, 0.43), frame, 0.004)
        for dx in (-0.27, 0.0, 0.27):
            box((0.03, 0.04, 1.06), (x + dx, H2 - 0.02, 0.95), frame, 0.004)
        box((0.6, 0.12, 0.03), (x, H2 - 0.07, 0.42), frame, 0.006)
        kit('plantSmall2', (x + 0.15, H2 - 0.08, 0.44), scale=1.3)
    # Framed prints on the left wall.
    for y, col in ((1.1, '7FA38C'), (1.7, 'D9A27A')):
        box((0.02, 0.36, 0.46), (-H2 + 0.01, y, 1.15), mat('artFrame', '3A3330'), 0.004)
        box((0.01, 0.3, 0.4), (-H2 + 0.022, y, 1.15), mat('art' + col, col), 0.002)
    # More greenery in the corners and between the tables.
    kit('pottedPlant', (H2 - 0.3, -H2 + 1.2, 0), scale=1.7)
    kit('pottedPlant', (0.45, -H2 + 0.35, 0), scale=1.5)
    kit('pottedPlant', (-H2 + 0.35, -H2 + 0.35, 0), scale=1.4)
    details()


def details():
    """The lived-in touches, all along the walls and in the far corner so
    they never hide a seated person: a chalkboard menu, a wall clock,
    hanging plants, string lights, a reading corner and a pastry case."""
    ink, chalk = mat('chalkboard', '2E3B36', rough=0.9), mat('chalk', 'F4F1E6', emit=0.2)
    wood = mat('oak', 'D8B98E')
    # Chalkboard menu on the left wall, past the counter.
    box((0.03, 0.62, 0.78), (-H2 + 0.02, -1.95, 1.2), mat('boardFrame', '6B4A32'), 0.01)
    box((0.02, 0.54, 0.7), (-H2 + 0.035, -1.95, 1.2), ink, 0.004)
    for k, w in enumerate((0.36, 0.28, 0.4, 0.22, 0.34, 0.3)):
        box((0.005, w, 0.022), (-H2 + 0.05, -1.95 - 0.04 + (0.4 - w) / 2 * 0, 1.46 - k * 0.09), chalk, 0)
    box((0.005, 0.14, 0.14), (-H2 + 0.05, -1.78, 0.95), mat('chalkCup', 'E9C46A', emit=0.2), 0)
    # Wall clock on the pink wall.
    cyl(0.17, 0.04, (1.85, H2 - 0.03, 1.45), mat('clockRim', '3A3330'), 40).rotation_euler.x = math.pi / 2
    cyl(0.15, 0.045, (1.85, H2 - 0.035, 1.45), mat('clockFace', 'F8F4EC'), 40).rotation_euler.x = math.pi / 2
    for (ang, ln) in ((-60, 0.08), (40, 0.12)):
        a = math.radians(ang)
        box((0.012, 0.01, ln), (1.85 + math.sin(a) * ln / 2, H2 - 0.065, 1.45 + math.cos(a) * ln / 2),
            mat('hands', '2A2522'), 0, rot=(0, ang, 0))
    # String lights along the top of both walls.
    bulb = mat('fairy', 'FFE3A0', emit=6.0)
    wire = mat('wire', '3A3330')
    for i in range(22):
        x = -H2 + 0.15 + i * (ROOM - 0.3) / 21
        sag = 0.08 * math.sin(math.pi * ((i % 7) / 6))
        ball(0.022, (x, H2 - 0.06, 1.68 - sag), bulb)
    for i in range(18):
        y = -H2 + 0.25 + i * (ROOM - 0.5) / 17
        sag = 0.08 * math.sin(math.pi * ((i % 6) / 5))
        ball(0.022, (-H2 + 0.06, y, 1.68 - sag), bulb)
    box((ROOM - 0.2, 0.006, 0.006), (0, H2 - 0.06, 1.7), wire, 0)
    box((0.006, ROOM - 0.4, 0.006), (-H2 + 0.06, 0, 1.7), wire, 0)
    # Hanging plants in macramé pots in front of the windows.
    vine = mat('vine', '4E8A3A')
    for x in (-1.6, -0.9):
        box((0.004, 0.004, 0.35), (x, H2 - 0.35, 1.62), wire, 0)
        cyl(0.08, 0.1, (x, H2 - 0.35, 1.4), mat('macrame', 'EADBC4'), 20, r2=0.06)
        for k in range(7):
            a = k * 0.9
            ball(0.035, (x + 0.07 * math.cos(a), H2 - 0.35 + 0.07 * math.sin(a), 1.44 - (k % 3) * 0.07), vine,
                 scale=(1, 1, 1.6))
    # Reading corner at the far right: a lounge chair, floor lamp, rug, books.
    kit('rugRound', (1.95, 1.75, 0.008), scale=1.3)
    kit('loungeChairRelax', (2.02, 1.98, 0.01), rot=-150, scale=0.95)
    kit('lampRoundFloor', (2.3, 2.25, 0), scale=1.3)
    lamp = bpy.data.lights.new('reading', 'POINT')
    lamp.energy = 8
    lamp.color = (1, 0.82, 0.55)
    lo = bpy.data.objects.new('reading', lamp)
    lo.location = (2.3, 2.25, 1.05)
    bpy.context.scene.collection.objects.link(lo)
    kit('books', (1.6, 2.3, 0.0), rot=20, scale=1.4)
    # A layer cake in the display case.
    cyl(0.07, 0.08, (-H2 + 0.62, -0.62, 0.6), mat('sponge', 'F1D6A8'))
    cyl(0.072, 0.02, (-H2 + 0.62, -0.62, 0.65), mat('icing', 'F7D3DC'))
    ball(0.015, (-H2 + 0.62, -0.62, 0.67), mat('cherry', 'C9302C'))
    # A soft daylight spill through the windows.
    for x in (-1.6, -0.9):
        ld = bpy.data.lights.new('window', 'AREA')
        ld.energy = 14
        ld.size = 0.5
        ld.color = (0.9, 0.96, 1.0)
        o = bpy.data.objects.new('window', ld)
        o.location = (x, H2 - 0.15, 1.0)
        o.rotation_euler = (math.radians(-70), 0, 0)
        bpy.context.scene.collection.objects.link(o)


def candle(x, y, z):
    cyl(0.022, 0.05, (x, y, z + 0.025), mat('candleCup', 'E8E0D2'))
    ball(0.016, (x, y, z + 0.065), mat('candle', 'FFE2A0', emit=4.0))


def tables():
    oak, steel = mat('oakTop', 'E3C9A0'), mat('steel', '4A4440')
    rugs = ['CDB79A', 'B7A48E', 'C2A58C']
    for k, (cx, cy, xs) in enumerate(TABLES):
        length = (max(xs) - min(xs)) + 0.7
        box((length, 0.6, 0.04), (cx, cy, TABLE_Z), oak, 0.01)
        box((length + 0.55, 1.5, 0.008), (cx, cy, 0.004), mat('rug%d' % k, rugs[k]), 0.02)
        for x in (cx - length / 2 + 0.15, cx + length / 2 - 0.15):
            cyl(0.05, TABLE_Z - 0.02, (x, cy, (TABLE_Z - 0.02) / 2), mat('stone', 'CFC6BA'), r2=0.03)
        candle(cx, cy, TABLE_Z + 0.02)
    for (x, y) in LAMPS:
        box((0.005, 0.005, 0.7), (x, y, 1.55), steel, 0)
        ball(0.1, (x, y, 1.18), mat('lampShade', 'D9DED8'), scale=(1, 1, 0.8))
        ball(0.08, (x, y, 1.1), mat('bulb', 'FFF1CC', emit=3.0), scale=(1, 1, 0.5))
    # A mug at every seat; the rest of the desk is the player's choice.
    for (x, y, f) in SEATS:
        ty = y + f * 0.2
        cyl(0.03, 0.06, (x + 0.15, ty - f * 0.03, TABLE_Z + 0.05), mat('mug', 'F2EDE4'))


def long_table():
    tables()


def desk(kind, x, y, f):
    """The study things in front of one seat: a laptop, a notebook with a
    pen, a tablet or an open book."""
    ty, z = y + f * 0.2, TABLE_Z + 0.02
    if kind == 'laptop':
        alu = mat('laptop', 'B9C0C6', rough=0.35)
        return [
            box((0.2, 0.14, 0.012), (x, ty, z + 0.006), alu, 0.004),
            box((0.2, 0.012, 0.13), (x, ty + f * 0.07, z + 0.07), alu, 0.004, rot=(-f * 12, 0, 0)),
            box((0.18, 0.004, 0.11), (x, ty + f * 0.063, z + 0.07), mat('screenGlow', 'BFD9F2', emit=0.6), 0.002,
                rot=(-f * 12, 0, 0)),
        ]
    if kind == 'notebook':
        return [
            box((0.17, 0.12, 0.01), (x - 0.02, ty, z + 0.005), mat('notebook', 'F7F3EA'), 0.003),
            box((0.17, 0.004, 0.012), (x - 0.02, ty, z + 0.006), mat('ring', '8A8F96'), 0.001),
            box((0.012, 0.13, 0.012), (x + 0.08, ty, z + 0.012), mat('pen', '2F5D9E'), 0.004, rot=(0, 0, 18)),
        ]
    if kind == 'tablet':
        return [
            box((0.16, 0.12, 0.01), (x, ty, z + 0.005), mat('tabletBody', '2B2D31', rough=0.3), 0.006),
            box((0.145, 0.105, 0.003), (x, ty, z + 0.011), mat('tabletScreen', 'A9C9E8', emit=0.5), 0.002),
            box((0.01, 0.11, 0.01), (x + 0.1, ty, z + 0.006), mat('stylus', 'F1F1F1'), 0.003),
        ]
    if kind == 'book':
        cover = mat('bookCover', 'A8513A')
        return [
            box((0.11, 0.15, 0.012), (x - 0.055, ty, z + 0.006), cover, 0.003, rot=(0, -6, 0)),
            box((0.11, 0.15, 0.012), (x + 0.055, ty, z + 0.006), cover, 0.003, rot=(0, 6, 0)),
            box((0.1, 0.14, 0.006), (x - 0.052, ty, z + 0.016), mat('page', 'FBF6EA'), 0.002, rot=(0, -6, 0)),
            box((0.1, 0.14, 0.006), (x + 0.052, ty, z + 0.016), mat('page', 'FBF6EA'), 0.002, rot=(0, 6, 0)),
        ]
    return []


def chair(x, y, f):
    wood, cane = mat('chairWood', '9A6A44'), mat('cane', 'E4D2B0')
    box((0.26, 0.26, 0.03), (x, y, SEAT_Z), mat('seat', 'B97A4E'), 0.01)
    for dx in (-0.11, 0.11):
        for dy in (-0.11, 0.11):
            box((0.025, 0.025, SEAT_Z), (x + dx, y + dy, SEAT_Z / 2), wood, 0.004)
    by = y - f * 0.12
    box((0.26, 0.025, 0.26), (x, by, SEAT_Z + 0.16), cane, 0.008)
    for dx in (-0.12, 0.12):
        box((0.025, 0.025, 0.3), (x + dx, by, SEAT_Z + 0.15), wood, 0.004)


# ------------------------------------------------------------------ people

LOOKS = {
    # skin, hair, top, trousers, hair style
    'female_adventurer': ('F2C9A5', 'B8562E', '5E9C6A', '6B4A3A', 'long'),
    'female_person': ('C98E6A', '2E2622', 'B06A9A', '3E4A6B', 'bun'),
    'male_adventurer': ('F0C8A0', '6B4428', 'E0904A', '4E5A44', 'short'),
    'male_person': ('8E5A3C', '1E1A18', '4A78B0', '33363E', 'short'),
    'robot': ('C9D0D6', '8A949C', 'A7B0BA', '6E7880', 'robot'),
}


def person(x, y, f, look):
    skin, hair, top, legs, style = LOOKS[look]
    skin, hair, top, legs = mat('skin' + look, skin), mat('hair' + look, hair), mat('top' + look, top), mat('legs' + look, legs)
    made = []
    def add(o):
        made.append(o)
        return o
    hip = SEAT_Z + 0.07
    # Thighs forward under the table, shins down.
    for dx in (-0.055, 0.055):
        add(box((0.08, 0.2, 0.08), (x + dx, y + f * 0.07, hip - 0.02), legs, 0.02))
        add(box((0.075, 0.075, SEAT_Z), (x + dx, y + f * 0.16, SEAT_Z / 2), legs, 0.02))
        add(box((0.08, 0.11, 0.04), (x + dx, y + f * 0.19, 0.02), mat('shoe', '2E2A28'), 0.012))
    # Torso, leaning a little towards the table.
    add(box((0.2, 0.13, 0.24), (x, y - f * 0.01, hip + 0.13), top, 0.03, rot=(f * 8, 0, 0)))
    # Arms resting on the table.
    for dx in (-0.12, 0.12):
        add(box((0.06, 0.06, 0.16), (x + dx, y + f * 0.01, hip + 0.12), top, 0.02))
        add(box((0.06, 0.2, 0.055), (x + dx * 0.8, y + f * 0.12, TABLE_Z + 0.05), top, 0.02))
        add(box((0.055, 0.06, 0.05), (x + dx * 0.6, y + f * 0.24, TABLE_Z + 0.05), skin, 0.02))
    # Head: a rounded cube, a little bowed over the books.
    hz = hip + 0.36
    add(box((0.035, 0.035, 0.04), (x, y + f * 0.01, hz - 0.11), skin, 0.01))
    head = add(box((0.17, 0.16, 0.17), (x, y + f * 0.03, hz), skin, 0.045, rot=(f * 10, 0, 0)))
    if style == 'robot':
        add(box((0.13, 0.01, 0.07), (x, y + f * 0.115, hz + 0.01), mat('screen', '2E3A44'), 0.01))
        for dx in (-0.03, 0.03):
            add(ball(0.013, (x + dx, y + f * 0.12, hz + 0.01), mat('robotEye', '6FE0F0', emit=3.0)))
        add(box((0.01, 0.01, 0.08), (x, y + f * 0.03, hz + 0.12), hair, 0))
        add(ball(0.02, (x, y + f * 0.03, hz + 0.17), mat('robotTip', 'E0533D', emit=1.0)))
        return made
    # Face (only seen from the far side, but cheap): eyes.
    for dx in (-0.035, 0.035):
        add(ball(0.012, (x + dx, y + f * 0.115, hz + 0.01), mat('eye', '2B2B33')))
    # Hair: a cap over the top and back, styled.
    add(box((0.18, 0.17, 0.07), (x, y + f * 0.02, hz + 0.075), hair, 0.03, rot=(f * 10, 0, 0)))
    add(box((0.18, 0.06, 0.15), (x, y - f * 0.06, hz + 0.02), hair, 0.03))
    if style == 'long':
        add(box((0.19, 0.07, 0.24), (x, y - f * 0.07, hz - 0.06), hair, 0.03))
    elif style == 'bun':
        add(ball(0.05, (x, y - f * 0.05, hz + 0.13), hair))
    return made


# ------------------------------------------------------------------ render

def setup():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = 'BLENDER_EEVEE_NEXT'
    s.render.film_transparent = True
    s.render.resolution_x, s.render.resolution_y = W, H
    s.render.image_settings.file_format = 'PNG'
    s.render.image_settings.color_mode = 'RGBA'
    s.view_settings.view_transform = 'Standard'
    w = bpy.data.worlds.new('w')
    w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (1, 0.96, 0.9, 1)
    w.node_tree.nodes['Background'].inputs[1].default_value = 0.38
    s.world = w
    for name, energy, rot in (('key', 2.3, (50, 0, -35)), ('fill', 0.6, (60, 0, 130))):
        ld = bpy.data.lights.new(name, 'SUN')
        ld.energy = energy
        ld.angle = math.radians(10)
        o = bpy.data.objects.new(name, ld)
        o.rotation_euler = [math.radians(a) for a in rot]
        s.collection.objects.link(o)
    # Warm light pooling under the pendants.
    for (x, y) in LAMPS:
        ld = bpy.data.lights.new('pool', 'POINT')
        ld.energy = 10
        ld.color = (1, 0.85, 0.6)
        o = bpy.data.objects.new('pool', ld)
        o.location = (x, y, 1.0)
        s.collection.objects.link(o)
    cam_data = bpy.data.cameras.new('cam')
    cam_data.type = 'ORTHO'
    cam = bpy.data.objects.new('cam', cam_data)
    s.collection.objects.link(cam)
    e, a = math.radians(32), math.radians(45)
    d = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
    centre = Vector((0, 0, 0.6))
    cam.location = centre + d * 10
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    cam_data.ortho_scale = ROOM * 1.5
    s.camera = cam
    return s, cam


def main():
    s, cam = setup()
    room()
    long_table()
    for (x, y, f) in SEATS:
        chair(x, y, f)
    scenery = [o for o in s.objects if o.type in ('MESH', 'FONT')]
    os.makedirs(os.path.join(OUT, 'people'), exist_ok=True)

    s.render.filepath = os.path.join(OUT, 'room.png')
    bpy.ops.render.render(write_still=True)
    if 'room-only' in sys.argv:
        print('CAFE DONE')
        return

    for o in scenery:
        o.is_holdout = True
    meta = {'width': W, 'height': H, 'seats': []}
    for i, (x, y, f) in enumerate(SEATS):
        head = world_to_camera_view(s, cam, Vector((x, y + f * 0.03, SEAT_Z + 0.07 + 0.36 + 0.16)))
        seat = {'head': [round(head.x, 4), round(1 - head.y, 4)], 'near': f > 0, 'sprites': {}}
        for look in LOOKS:
            made = person(x, y, f, look)
            path = os.path.join(OUT, 'people', f'{i}_{look}.png')
            s.render.filepath = path
            bpy.ops.render.render(write_still=True)
            for o in made:
                bpy.data.objects.remove(o, do_unlink=True)
            seat['sprites'][look] = path
        meta['seats'].append(seat)
    with open(os.path.join(OUT, 'room.json'), 'w') as fh:
        json.dump(meta, fh, indent=1)
    print('CAFE DONE')


if __name__ == '__main__':
    main()
