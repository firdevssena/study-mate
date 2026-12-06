"""The plane cabin: an isometric cut-away of an airliner with 2+2 seats,
oval windows and overhead bins, and a seated figure for every seat and
every avatar (the café's people, see tool/make_cafe.py).

Usage (Blender 4.x, background):
    Blender -b -P tool/make_cabin.py -- <kenney-dir> <repo-root>
    python3 tool/pack_cafe.py cabin

Writes into <repo-root>/assets/cabin/:
  room.png      the cabin, with the window panes left see-through
  windows.png   white where the panes are (the app draws moving sky there)
  people/… and room.json (unused now: people come from
                tool/make_wardrobe.py)
"""

import json
import math
import os
import sys

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_cafe as cafe  # noqa: E402  (shares helpers and people)
from make_cafe import ball, box, cyl, mat  # noqa: E402

OUT = os.path.join(cafe.ROOT, 'assets/cabin')
SEAT_Z, TABLE_Z = cafe.SEAT_Z, cafe.TABLE_Z
L = 3.4                     # cabin length along y
H2 = L / 2
R, CZ = 1.45, 0.75          # fuselage radius and centre height
FLOOR_X = -math.sqrt(R * R - CZ * CZ)
COLS = (-0.86, -0.54, 0.46, 0.78)
ROWS = (-0.62, 0.2, 1.02)   # occupied rows, nearest first
EMPTY_ROW = -1.44           # a front row of empty seats
# Seats 0–3 are the nearest row, so the first people are easy to see.
SEATS = [(x, y) for y in ROWS for x in COLS]
WINDOW_Y = (-1.25, -0.42, 0.4, 1.22)

windows = []


def hull():
    """The left half of the fuselage: an arc of panels from floor to roof."""
    skin, trim = mat('cabinWall', 'F4F1EA'), mat('trim', 'DCD6CC')
    a0, a1, n = math.radians(205), math.radians(108), 14
    for i in range(n):
        t0 = a0 + (a1 - a0) * i / n
        t1 = a0 + (a1 - a0) * (i + 1) / n
        tm = (t0 + t1) / 2
        x0, z0 = R * math.cos(t0), CZ + R * math.sin(t0)
        x1, z1 = R * math.cos(t1), CZ + R * math.sin(t1)
        length = math.hypot(x1 - x0, z1 - z0) + 0.01
        box((0.07, L, length), ((x0 + x1) / 2, 0, (z0 + z1) / 2), skin, 0.004,
            rot=(0, math.degrees(math.pi - tm), 0))
    # Windows: a light frame, and a pane that renders as a hole.
    tw = math.radians(181)
    wx, wz = R * math.cos(tw), CZ + R * math.sin(tw)
    tilt = (0, math.degrees(math.pi - tw), 0)
    for y in WINDOW_Y:
        box((0.06, 0.32, 0.44), (wx + 0.035, y, wz), trim, 0.11, rot=tilt)
        p = box((0.2, 0.22, 0.34), (wx, y, wz), mat('pane', 'FFFFFF', emit=1.0), 0.09, rot=tilt)
        windows.append(p)
        # A pulled-up shade above each window.
        box((0.03, 0.22, 0.05), (wx + 0.06, y, wz + 0.21), mat('shade', 'C9C2B6'), 0.01, rot=tilt)


def interior():
    carpet, runner = mat('carpet', '7D889A'), mat('runner', '5D6B84')
    bin_, metal = mat('bins', 'ECE8E0'), mat('metal', 'B8BCC2')
    # Floor slab with a cut edge (the white belly below).
    box((1.2 - FLOOR_X, L, 0.1), ((1.2 + FLOOR_X) / 2, 0, -0.05), carpet, 0.004)
    box((1.22 - FLOOR_X, L + 0.02, 0.16), ((1.2 + FLOOR_X) / 2, 0, -0.18), mat('belly', 'E9ECEF'), 0.004)
    box((0.34, L, 0.004), (-0.04, 0, 0.002), runner, 0)
    for i in range(12):  # little aisle lights
        cyl(0.012, 0.006, (-0.2, -H2 + 0.15 + i * 0.28, 0.004), mat('aisleLed', 'BFE3FF', emit=3.0), 8)
    # Overhead bins along the hull, with a seam per row.
    box((0.5, L, 0.3), (-0.92, 0, 1.78), bin_, 0.03)
    box((0.5, L, 0.02), (-0.92, 0, 1.62), mat('binLip', 'D2CCC0'), 0.005)
    for y in ROWS + (EMPTY_ROW,):
        box((0.005, 0.5, 0.18), (-0.665, y + 0.05, 1.79), mat('binLine', 'C9C2B6'), 0)
    # Rear bulkhead with a galley curtain and a lit sign.
    box((1.2 - FLOOR_X, 0.08, 1.9), ((1.2 + FLOOR_X) / 2, H2 + 0.04, 0.95), mat('bulkhead', 'E8E3DA'), 0.004)
    box((0.42, 0.03, 1.5), (-0.04, H2 - 0.01, 0.75), mat('curtain', '3F5E86'), 0.01)
    for i in range(6):
        box((0.012, 0.04, 1.5), (-0.22 + i * 0.07, H2 - 0.03, 0.75), mat('fold', '36527A'), 0)
    box((0.22, 0.02, 0.08), (0.55, H2 - 0.01, 1.62), mat('exit', '4BBF7A', emit=2.0), 0.01)
    box((0.5, 0.02, 0.32), (0.55, H2 - 0.01, 1.12), mat('screen', '25313D'), 0.01)
    box((0.46, 0.022, 0.06), (0.55, H2 - 0.012, 1.08), mat('route', '7FD0FF', emit=1.5), 0)
    del metal


def seat(x, y, cloth):
    frame = mat('seatFrame', '6E7682')
    head = mat('headrest', 'F3EEE4')
    box((0.28, 0.28, 0.06), (x, y, SEAT_Z), cloth, 0.02)
    box((0.28, 0.06, 0.6), (x, y + 0.15, SEAT_Z + 0.32), cloth, 0.025, rot=(-8, 0, 0))
    box((0.24, 0.02, 0.12), (x, y + 0.115, SEAT_Z + 0.52), head, 0.01, rot=(-8, 0, 0))
    for dx in (-0.15, 0.15):
        box((0.035, 0.26, 0.03), (x + dx, y + 0.01, SEAT_Z + 0.13), frame, 0.008)
        box((0.025, 0.025, SEAT_Z), (x + dx * 0.8, y, SEAT_Z / 2), frame, 0.004)
    # Tray table on the back, unfolded for the person behind.
    box((0.25, 0.36, 0.018), (x, y + 0.38, TABLE_Z), mat('tray', 'A9AFB8'), 0.006)
    for dx in (-0.11, 0.11):
        box((0.012, 0.2, 0.012), (x + dx, y + 0.27, TABLE_Z - 0.01), frame, 0)


def tray_things(x, y, i):
    ty = y - 0.26  # on the tray in front of the person sitting at (x, y)
    z = TABLE_Z + 0.01
    if i % 3 == 0:
        box((0.16, 0.11, 0.01), (x, ty, z + 0.006), mat('laptop', 'B9C0C6'), 0.004)
        box((0.16, 0.01, 0.11), (x, ty - 0.055, z + 0.06), mat('laptop', 'B9C0C6'), 0.004)
    elif i % 3 == 1:
        box((0.15, 0.11, 0.012), (x, ty, z + 0.006), mat('book', ['B8613A', '4A7559', '3A6EA5'][i % 3]), 0.003)
        box((0.14, 0.1, 0.01), (x + 0.005, ty, z + 0.016), mat('paper', 'FBF8F2'), 0.002)
    else:
        box((0.12, 0.09, 0.008), (x - 0.02, ty, z + 0.004), mat('notebook', 'E3C770'), 0.003)
    cyl(0.026, 0.06, (x + 0.09, ty + 0.04, z + 0.03), mat('cupWhite', 'F6F2EA'))


def cabin_lights(s):
    for o in [o for o in s.objects if o.name.startswith('pool')]:
        bpy.data.objects.remove(o, do_unlink=True)
    for y in (-1.0, 0.2, 1.3):
        ld = bpy.data.lights.new('cabinLight', 'POINT')
        ld.energy = 14
        ld.color = (1, 0.93, 0.82)
        o = bpy.data.objects.new('cabinLight', ld)
        o.location = (-0.2, y, 1.35)
        s.collection.objects.link(o)
    # Daylight through the windows.
    ld = bpy.data.lights.new('sky', 'AREA')
    ld.energy = 60
    ld.size = 3.0
    ld.color = (0.85, 0.92, 1.0)
    o = bpy.data.objects.new('sky', ld)
    o.location = (-1.2, 0, 0.95)
    o.rotation_euler = (0, math.radians(-90), 0)
    s.collection.objects.link(o)


def main():
    s, cam = cafe.setup()
    cabin_lights(s)
    hull()
    interior()
    cloths = [mat('seatBlue', '45618A'), mat('seatBlue2', '4C6993')]
    for k, x in enumerate(COLS):
        seat(x, EMPTY_ROW, cloths[k % 2])
    for i, (x, y) in enumerate(SEATS):
        seat(x, y, cloths[i % 2])
        tray_things(x, y, i)
    scenery = [o for o in s.objects if o.type in ('MESH', 'FONT')]
    os.makedirs(os.path.join(OUT, 'people'), exist_ok=True)

    # The cabin, panes cut out.
    for p in windows:
        p.is_holdout = True
    s.render.filepath = os.path.join(OUT, 'room.png')
    bpy.ops.render.render(write_still=True)

    # The window mask: only the panes, unlit white.
    for o in scenery:
        o.is_holdout = o not in windows
    s.view_settings.view_transform = 'Standard'
    s.render.filepath = os.path.join(OUT, 'windows.png')
    bpy.ops.render.render(write_still=True)

    for o in scenery:
        o.is_holdout = True
    meta = {'width': cafe.W, 'height': cafe.H, 'seats': []}
    for i, (x, y) in enumerate(SEATS):
        head = world_to_camera_view(s, cam, Vector((x, y - 0.03, SEAT_Z + 0.07 + 0.36 + 0.16)))
        st = {'head': [round(head.x, 4), round(1 - head.y, 4)], 'near': False, 'sprites': {}}
        for look in cafe.LOOKS:
            made = cafe.person(x, y, -1, look)
            path = os.path.join(OUT, 'people', f'{i}_{look}.png')
            s.render.filepath = path
            bpy.ops.render.render(write_still=True)
            for o in made:
                bpy.data.objects.remove(o, do_unlink=True)
            st['sprites'][look] = path
        meta['seats'].append(st)
    # Far rows first; inside a row the side away from the camera first.
    meta['order'] = sorted(range(len(SEATS)), key=lambda i: (-SEATS[i][1], SEATS[i][0]))
    with open(os.path.join(OUT, 'room.json'), 'w') as fh:
        json.dump(meta, fh, indent=1)
    print('CABIN DONE')


if __name__ == '__main__':
    main()
