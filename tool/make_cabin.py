"""The plane cabin: an isometric cut-away of a business-class cabin with
1-2-1 suites (walnut shells, leather seats, side consoles with a lamp,
a table and an ottoman each), oval windows, overhead bins and a little bar.

Usage (Blender 4.x, background):
    Blender -b -P tool/make_cabin.py -- <kenney-dir> <repo-root>
    then tool/make_wardrobe.py for the seated people

Writes into <repo-root>/assets/cabin/:
  room.png      the cabin, with the window panes left see-through
  windows.png   white where the panes are (the app draws moving sky there)
"""

import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_cafe as cafe  # noqa: E402  (shares helpers)
from make_cafe import ball, box, cyl, mat  # noqa: E402

OUT = os.path.join(cafe.ROOT, 'assets/cabin')
SEAT_Z, TABLE_Z = cafe.SEAT_Z, cafe.TABLE_Z
L = 3.4                     # cabin length along y
H2 = L / 2
R, CZ = 1.45, 0.75          # fuselage radius and centre height
FLOOR_X = -math.sqrt(R * R - CZ * CZ)
# 1-2-1: a window suite, a centre pair, and a suite by the cut-away side.
COLS = (-0.86, -0.2, 0.2, 0.86)
SIDE = (-1, -1, 1, 1)       # which side each suite's console is on
ROWS = (-0.82, 0.14, 1.1)     # nearest first
SEATS = [(x, y) for y in ROWS for x in COLS]
WINDOW_Y = (-1.2, -0.7, -0.2, 0.3, 0.8, 1.3)

windows = []


def hull():
    """The left half of the fuselage: an arc of panels from floor to roof."""
    skin, trim = mat('cabinWall', 'F3EEE5'), mat('trim', 'D8CDBD')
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
    tw = math.radians(181)
    wx, wz = R * math.cos(tw), CZ + R * math.sin(tw)
    tilt = (0, math.degrees(math.pi - tw), 0)
    for y in WINDOW_Y:
        box((0.06, 0.3, 0.42), (wx + 0.035, y, wz), trim, 0.11, rot=tilt)
        p = box((0.2, 0.21, 0.32), (wx, y, wz), mat('pane', 'FFFFFF', emit=1.0), 0.09, rot=tilt)
        windows.append(p)
    # A walnut rail along the wall under the windows.
    box((0.05, L, 0.05), (wx + 0.07, 0, wz - 0.3), mat('walnut', '6B4A32', rough=0.45), 0.01)


def interior():
    carpet, runner = mat('carpet', '6F635A'), mat('runner', '574B43')
    bin_ = mat('bins', 'EFEAE1')
    walnut, brass = mat('walnut', '6B4A32', rough=0.45), mat('brass', 'C9A15A', rough=0.3)
    box((1.2 - FLOOR_X, L, 0.1), ((1.2 + FLOOR_X) / 2, 0, -0.05), carpet, 0.004)
    box((1.22 - FLOOR_X, L + 0.02, 0.16), ((1.2 + FLOOR_X) / 2, 0, -0.18), mat('belly', 'E9ECEF'), 0.004)
    for x in (-0.53, 0.53):
        box((0.26, L, 0.004), (x, 0, 0.002), runner, 0)
        for i in range(14):
            cyl(0.008, 0.006, (x - 0.1, -H2 + 0.12 + i * 0.24, 0.004), mat('aisleLed', 'FFD9A0', emit=3.0), 8)
    # Overhead bins with a wooden lip and warm mood light underneath.
    box((0.5, L, 0.3), (-0.92, 0, 1.78), bin_, 0.03)
    box((0.5, L, 0.03), (-0.92, 0, 1.62), walnut, 0.005)
    box((0.02, L, 0.012), (-0.67, 0, 1.6), mat('mood', 'FFB870', emit=4.0), 0)
    for y in ROWS:
        box((0.005, 0.6, 0.16), (-0.665, y, 1.79), mat('binLine', 'D2C8BA'), 0)
    # Rear bulkhead: walnut panels, a bar counter and a curtain.
    bx = (1.2 + FLOOR_X) / 2
    box((1.2 - FLOOR_X, 0.08, 1.9), (bx, H2 + 0.04, 0.95), mat('bulkhead', 'EDE6DA'), 0.004)
    for i in range(5):
        box((0.36, 0.02, 1.0), (-1.0 + i * 0.45, H2 - 0.01, 0.95), walnut, 0.01)
    box((0.6, 0.3, 0.5), (0.55, H2 - 0.16, 0.25), walnut, 0.02)
    box((0.64, 0.34, 0.03), (0.55, H2 - 0.16, 0.51), mat('marble', 'F4F0EA', rough=0.25), 0.01)
    for k, col in enumerate(('2E5E3A', '8C2F2F', 'D9B860', 'F2EEE6')):
        cyl(0.025, 0.14, (0.38 + k * 0.1, H2 - 0.1, 0.6), mat('bottle' + col, col, rough=0.2))
    box((0.66, 0.02, 0.03), (0.55, H2 - 0.31, 0.5), brass, 0.005)
    box((0.42, 0.03, 1.5), (-0.53, H2 - 0.01, 0.75), mat('curtain', '34435A'), 0.01)
    for i in range(6):
        box((0.012, 0.04, 1.5), (-0.71 + i * 0.07, H2 - 0.03, 0.75), mat('fold', '2B384C'), 0)
    box((0.22, 0.02, 0.07), (0.55, H2 - 0.01, 1.62), mat('exit', '4BBF7A', emit=2.0), 0.01)
    box((0.5, 0.02, 0.3), (0.55, H2 - 0.01, 1.12), mat('screen', '25313D'), 0.01)
    box((0.46, 0.022, 0.05), (0.55, H2 - 0.012, 1.08), mat('route', 'FFC98A', emit=1.5), 0)
    # A low partition in front of the first row.
    box((1.2 - FLOOR_X - 0.1, 0.05, 0.42), (bx, -H2 + 0.04, 0.21), walnut, 0.01)
    box((1.2 - FLOOR_X - 0.1, 0.06, 0.02), (bx, -H2 + 0.04, 0.43), brass, 0.004)


def suite(x, y, side):
    """One private suite: a winged leather seat in a curved shell with a
    glowing privacy wall, a walnut console, table, screen and ottoman."""
    leather, accent = mat('leather', '2E3B50', rough=0.45), mat('cognac', 'A8693E', rough=0.4)
    cream, stitch = mat('cushion', 'EFE6D6'), mat('stitch', '445570', rough=0.5)
    walnut, brass = mat('walnut', '6B4A32', rough=0.45), mat('brass', 'C9A15A', rough=0.3)
    shell, glow = mat('shell', 'EFE8DC', rough=0.35), mat('suiteLed', 'FFD29A', emit=3.0)
    # Seat pan with quilted channels and a cognac front roll.
    box((0.34, 0.34, 0.08), (x, y, SEAT_Z), leather, 0.03)
    for dx in (-0.08, 0.0, 0.08):
        box((0.006, 0.3, 0.004), (x + dx, y, SEAT_Z + 0.041), stitch, 0)
    box((0.34, 0.05, 0.06), (x, y - 0.165, SEAT_Z - 0.005), accent, 0.025)
    # Reclined back: quilted, with a cognac lumbar band and a winged headrest.
    tilt = (-12, 0, 0)
    box((0.36, 0.08, 0.7), (x, y + 0.17, SEAT_Z + 0.36), leather, 0.035, rot=tilt)
    for dx in (-0.07, 0.07):
        box((0.006, 0.006, 0.5), (x + dx, y + 0.125, SEAT_Z + 0.3), stitch, 0, rot=tilt)
    box((0.3, 0.02, 0.08), (x, y + 0.14, SEAT_Z + 0.16), accent, 0.01, rot=tilt)
    box((0.28, 0.05, 0.13), (x, y + 0.115, SEAT_Z + 0.6), cream, 0.025, rot=tilt)
    for dx in (-1, 1):
        box((0.04, 0.08, 0.16), (x + dx * 0.165, y + 0.16, SEAT_Z + 0.6), leather, 0.018,
            rot=(-12, 0, dx * 18))
    # Inner armrest in cognac leather.
    box((0.05, 0.3, 0.06), (x - side * 0.19, y + 0.0, SEAT_Z + 0.12), accent, 0.02)
    # Curved shell: a tall back with rounded corners wrapping to the sides.
    box((0.44, 0.05, 0.86), (x, y + 0.28, 0.43), shell, 0.04)
    for dx in (-1, 1):
        box((0.06, 0.12, 0.86), (x + dx * 0.24, y + 0.23, 0.43), shell, 0.03, rot=(0, 0, dx * 35))
    box((0.46, 0.07, 0.025), (x, y + 0.28, 0.87), walnut, 0.01)
    box((0.4, 0.012, 0.012), (x, y + 0.247, 0.84), glow, 0)
    # Privacy wall on the far side, with a light strip along its top.
    box((0.035, 1.0, 0.54), (x - side * 0.26, y - 0.2, 0.27), shell, 0.015)
    box((0.04, 1.0, 0.022), (x - side * 0.26, y - 0.2, 0.545), walnut, 0.006)
    box((0.012, 0.96, 0.01), (x - side * 0.243, y - 0.2, 0.52), glow, 0)
    # Console: walnut and marble, a lamp, a glass and a seat-control pad.
    cx = x + side * 0.27
    box((0.16, 0.62, 0.36), (cx, y - 0.08, 0.18), walnut, 0.015)
    box((0.17, 0.63, 0.02), (cx, y - 0.08, 0.37), mat('marble', 'F4F0EA', rough=0.25), 0.005)
    box((0.004, 0.5, 0.008), (cx - side * 0.083, y - 0.08, 0.3), brass, 0)
    cyl(0.012, 0.16, (cx, y + 0.12, 0.46), brass, 10)
    cyl(0.045, 0.06, (cx, y + 0.12, 0.56), mat('shadeLamp', 'FFE7B8', emit=2.5), 16, r2=0.03)
    cyl(0.016, 0.05, (cx + side * 0.02, y - 0.2, 0.405), mat('glass', 'D9EEF2', rough=0.05), 12)
    cyl(0.014, 0.025, (cx + side * 0.02, y - 0.2, 0.395), mat('wine', '8C2F2F', rough=0.2), 12)
    box((0.07, 0.1, 0.01), (cx - side * 0.02, y + 0.0, 0.385), mat('pad', '1F2328', rough=0.2), 0.004)
    for k in range(3):
        cyl(0.006, 0.003, (cx - side * 0.02, y - 0.03 + k * 0.03, 0.391), mat('padLed', '8FD3FF', emit=3.0), 8)
    # Table in front of the person, from the console.
    box((0.34, 0.28, 0.025), (x, y - 0.29, TABLE_Z), walnut, 0.008)
    box((0.1, 0.08, 0.02), (x + side * 0.15, y - 0.29, TABLE_Z - 0.02), brass, 0.004)
    # Screen facing the seat, on the suite in front (or an arm for row one).
    sy = y - 0.655
    if y == ROWS[0]:
        box((0.04, 0.03, 0.5), (x, sy - 0.02, 0.36), shell, 0.01)
    box((0.32, 0.02, 0.21), (x, sy, 0.63), mat('bezel', '22201F', rough=0.2), 0.012)
    box((0.29, 0.022, 0.18), (x, sy + 0.003, 0.63), mat('ifeScreen', '4E86B5', emit=0.8), 0.006)
    # Ottoman for the feet, with a folded blanket.
    box((0.3, 0.2, 0.18), (x, y - 0.6, 0.09), leather, 0.03)
    box((0.31, 0.21, 0.02), (x, y - 0.6, 0.185), accent, 0.008)
    box((0.22, 0.12, 0.035), (x, y - 0.62, 0.21), mat('blanket', 'C9D3DD'), 0.012)


def table_things(x, y, i):
    """Only a cup stays on the table: what each person studies with (laptop,
    notebook, tablet or book) is a layer of their own, picked in the app."""
    cyl(0.026, 0.05, (x + 0.12, y - 0.24, TABLE_Z + 0.038), mat('cupWhite', 'F6F2EA'))


def desk(kind, x, y):
    """The chosen study thing on the table in front of a suite."""
    return cafe.desk(kind, x - 0.03, y - 0.09, -1)


def build(s):
    """Everything but the people. Shared with tool/make_wardrobe.py."""
    windows.clear()
    cabin_lights(s)
    hull()
    interior()
    for i, (x, y) in enumerate(SEATS):
        suite(x, y, SIDE[i % 4])
        table_things(x, y, i)
    details()


def details():
    """Finishing touches that leave the seats (and so the people) alone."""
    walnut, brass = mat('walnut', '6B4A32', rough=0.45), mat('brass', 'C9A15A', rough=0.3)
    # Reading-light buttons and row numbers under the bins.
    for k, y in enumerate(ROWS):
        for dy in (-0.12, 0.12):
            cyl(0.018, 0.01, (-0.8, y + dy, 1.6), mat('readLed', 'FFF1D2', emit=3.0), 12)
        box((0.005, 0.1, 0.05), (-0.666, y + 0.25, 1.86), mat('rowPlate', '3A3430'), 0.006)
    # Bin doors: a brass latch on each and a soft cove light above.
    for y in (-1.3, -0.73, -0.16, 0.41, 0.98, 1.55):
        box((0.012, 0.12, 0.025), (-0.665, y, 1.88), brass, 0.006)
        box((0.006, 0.005, 0.3), (-0.666, y + 0.26, 1.78), mat('binSeam', 'CFC4B4'), 0)
    box((0.02, L, 0.012), (-0.67, 0, 1.95), mat('cove', 'FFD9A0', emit=2.5), 0)
    # The bar: an orchid, glasses and a menu card.
    cyl(0.04, 0.08, (0.32, H2 - 0.18, 0.56), mat('pot', 'F2EEE6'), 16)
    cyl(0.006, 0.22, (0.32, H2 - 0.18, 0.71), mat('stem', '4F6B3A'), 6)
    for k in range(4):
        ball(0.025, (0.3 + k * 0.012, H2 - 0.2, 0.74 + k * 0.035), mat('orchid', 'F2C7D9'),
             scale=(1, 0.5, 1))
    for k in range(3):
        cyl(0.018, 0.06, (0.62 + k * 0.06, H2 - 0.26, 0.55), mat('glass', 'D9EEF2', rough=0.05), 12)
    box((0.08, 0.01, 0.12), (0.8, H2 - 0.2, 0.58), mat('menu', 'F7F1E4'), 0.004, rot=(-15, 0, 0))
    # Brass sconces beside the screen and a warm wash on the bulkhead.
    for sx in (0.18, 0.92):
        cyl(0.03, 0.08, (sx, H2 - 0.04, 1.3), mat('sconce', 'FFE0A8', emit=2.5), 12)
        box((0.012, 0.03, 0.05), (sx, H2 - 0.02, 1.24), brass, 0.004)
    ld = bpy.data.lights.new('barWash', 'POINT')
    ld.energy = 6
    ld.color = (1, 0.78, 0.5)
    o = bpy.data.objects.new('barWash', ld)
    o.location = (0.55, H2 - 0.4, 1.2)
    bpy.context.scene.collection.objects.link(o)
    box((0.62, 0.02, 0.025), (0.55, H2 - 0.012, 1.3), walnut, 0.004)


def cabin_lights(s):
    for o in [o for o in s.objects if o.name.startswith('pool')]:
        bpy.data.objects.remove(o, do_unlink=True)
    for y in (-1.0, 0.1, 1.2):
        ld = bpy.data.lights.new('cabinLight', 'POINT')
        ld.energy = 16
        ld.color = (1, 0.86, 0.68)
        o = bpy.data.objects.new('cabinLight', ld)
        o.location = (-0.1, y, 1.35)
        s.collection.objects.link(o)
    ld = bpy.data.lights.new('sky', 'AREA')
    ld.energy = 55
    ld.size = 3.0
    ld.color = (0.88, 0.93, 1.0)
    o = bpy.data.objects.new('sky', ld)
    o.location = (-1.2, 0, 0.95)
    o.rotation_euler = (0, math.radians(-90), 0)
    s.collection.objects.link(o)


def frame():
    """The cabin keeps its own, closer camera (the café grew bigger)."""
    cafe.W, cafe.H, cafe.ROOM = 1200, 1050, 3.4


def main():
    frame()
    s, _ = cafe.setup()
    build(s)
    scenery = [o for o in s.objects if o.type in ('MESH', 'FONT')]
    os.makedirs(OUT, exist_ok=True)
    for p in windows:
        p.is_holdout = True
    s.render.filepath = os.path.join(OUT, 'room.png')
    bpy.ops.render.render(write_still=True)
    for o in scenery:
        o.is_holdout = o not in windows
    s.render.filepath = os.path.join(OUT, 'windows.png')
    bpy.ops.render.render(write_still=True)
    print('CABIN DONE')


if __name__ == '__main__':
    main()
