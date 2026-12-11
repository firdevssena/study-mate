"""Dress-up characters: every seat (café and plane) and a portrait, rendered
as separate layers the app tints and stacks, so any mix of skin, hair,
clothes and accessories looks right in place.

Usage (Blender 4.x, background), after make_cafe.py and make_cabin.py:
    Blender -b -P tool/make_wardrobe.py -- <kenney-dir> <repo-root>
    python3 tool/pack_wardrobe.py

Layers (white ones are tinted in the app, the rest keep their colours):
  base        eyes, mouth and shoes           fixed
  skin        head, neck, hands               skin colour
  top, legs   clothes                         chosen colours
  hair_<s>    short, long, bun, curly, bob, ponytail     hair colour
  head_<a>    cap, beanie, headphones, bow    accessory colour
  face_<a>    glasses (tinted), sunglasses (fixed), beard (hair colour)

Each layer is rendered with the room and the rest of the body as holdout,
so it is already cut where something in front hides it.
"""

import json
import math
import os
import sys

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_cafe as cafe  # noqa: E402
import make_cabin as cabin  # noqa: E402
from make_cafe import ball, box, cyl, mat  # noqa: E402

OUT = os.path.join(cafe.ROOT, 'assets/wardrobe')
SEAT_Z, TABLE_Z = cafe.SEAT_Z, cafe.TABLE_Z
HAIRS = ['short', 'long', 'bun', 'curly', 'bob', 'ponytail']
HEADS = ['cap', 'beanie', 'headphones', 'bow']
FACES = ['glasses', 'sunglasses', 'beard']


def white():
    return mat('tintable', 'E6E6E6', rough=0.8)


def person_parts(x, y, f, table=True):
    """The body, split into named groups of objects."""
    w = white()
    parts = {'base': [], 'skin': [], 'top': [], 'legs': []}

    def add(group, o):
        parts[group].append(o)
        return o

    hip = SEAT_Z + 0.07
    for dx in (-0.055, 0.055):
        add('legs', box((0.08, 0.2, 0.08), (x + dx, y + f * 0.07, hip - 0.02), w, 0.02))
        add('legs', box((0.075, 0.075, SEAT_Z), (x + dx, y + f * 0.16, SEAT_Z / 2), w, 0.02))
        add('base', box((0.08, 0.11, 0.04), (x + dx, y + f * 0.19, 0.02), mat('shoe', '2E2A28'), 0.012))
    add('top', box((0.2, 0.13, 0.24), (x, y - f * 0.01, hip + 0.13), w, 0.03, rot=(f * 8, 0, 0)))
    for dx in (-0.12, 0.12):
        add('top', box((0.06, 0.06, 0.16), (x + dx, y + f * 0.01, hip + 0.12), w, 0.02))
        if table:
            add('top', box((0.06, 0.2, 0.055), (x + dx * 0.8, y + f * 0.12, TABLE_Z + 0.05), w, 0.02))
            add('skin', box((0.055, 0.06, 0.05), (x + dx * 0.6, y + f * 0.24, TABLE_Z + 0.05), w, 0.02))
        else:
            add('skin', box((0.055, 0.06, 0.05), (x + dx, y + f * 0.02, hip + 0.02), w, 0.02))
    hz = hip + 0.36
    add('skin', box((0.035, 0.035, 0.04), (x, y + f * 0.01, hz - 0.11), w, 0.01))
    add('skin', box((0.17, 0.16, 0.17), (x, y + f * 0.03, hz), w, 0.045, rot=(f * 10, 0, 0)))
    eye = mat('eye', '2B2B33')
    for dx in (-0.035, 0.035):
        add('base', ball(0.012, (x + dx, y + f * 0.115, hz + 0.01), eye))
    add('base', box((0.04, 0.008, 0.008), (x, y + f * 0.113, hz - 0.035), mat('mouth', 'A8564A'), 0.003))
    return parts, hz


def hair(style, x, y, f, hz):
    w = white()
    tilt = (f * 10, 0, 0)
    made = [
        box((0.18, 0.17, 0.07), (x, y + f * 0.02, hz + 0.075), w, 0.03, rot=tilt),
        box((0.18, 0.06, 0.15), (x, y - f * 0.06, hz + 0.02), w, 0.03),
    ]
    if style == 'long':
        made.append(box((0.19, 0.07, 0.26), (x, y - f * 0.07, hz - 0.07), w, 0.03))
        for dx in (-0.095, 0.095):
            made.append(box((0.03, 0.12, 0.22), (x + dx, y + f * 0.0, hz - 0.04), w, 0.012))
    elif style == 'bun':
        made.append(ball(0.055, (x, y - f * 0.04, hz + 0.14), w))
    elif style == 'curly':
        for dx, dy, dz, r in ((0, 0, 0.11, 0.07), (-0.07, -0.02, 0.07, 0.055), (0.07, -0.02, 0.07, 0.055),
                              (-0.06, -0.07, 0.0, 0.055), (0.06, -0.07, 0.0, 0.055), (0, -0.08, 0.06, 0.06),
                              (-0.08, 0.04, 0.09, 0.045), (0.08, 0.04, 0.09, 0.045)):
            made.append(ball(r, (x + dx, y + f * dy, hz + dz), w))
    elif style == 'bob':
        made.append(box((0.19, 0.07, 0.17), (x, y - f * 0.065, hz - 0.03), w, 0.03))
        for dx in (-0.095, 0.095):
            made.append(box((0.035, 0.15, 0.14), (x + dx, y + f * 0.01, hz - 0.015), w, 0.015))
    elif style == 'ponytail':
        made.append(ball(0.035, (x, y - f * 0.11, hz + 0.03), w))
        made.append(box((0.05, 0.05, 0.18), (x, y - f * 0.13, hz - 0.07), w, 0.02, rot=(-f * 12, 0, 0)))
    return made


def head_acc(kind, x, y, f, hz):
    w = white()
    tilt = (f * 10, 0, 0)
    if kind == 'cap':
        return [
            box((0.19, 0.18, 0.07), (x, y + f * 0.02, hz + 0.1), w, 0.035, rot=tilt),
            box((0.16, 0.1, 0.014), (x, y + f * 0.135, hz + 0.08), w, 0.005, rot=tilt),
        ]
    if kind == 'beanie':
        return [
            box((0.2, 0.19, 0.1), (x, y + f * 0.015, hz + 0.09), w, 0.045, rot=tilt),
            box((0.205, 0.195, 0.03), (x, y + f * 0.02, hz + 0.05), w, 0.012, rot=tilt),
            ball(0.03, (x, y, hz + 0.16), w),
        ]
    if kind == 'headphones':
        made = [box((0.2, 0.03, 0.025), (x, y + f * 0.02, hz + 0.135), w, 0.01)]
        for dx in (-1, 1):
            made.append(box((0.025, 0.03, 0.09), (x + dx * 0.105, y + f * 0.02, hz + 0.09), w, 0.01))
            o = cyl(0.04, 0.03, (x + dx * 0.1, y + f * 0.02, hz + 0.01), w)
            o.rotation_euler.y = math.radians(90)
            o.location = (x + dx * 0.1, y + f * 0.02, hz + 0.01)
            made.append(o)
        return made
    if kind == 'bow':
        bx, bz = x + 0.06, hz + 0.115
        return [
            box((0.045, 0.02, 0.04), (bx - 0.03, y + f * 0.02, bz), w, 0.012, rot=(0, 20, 0)),
            box((0.045, 0.02, 0.04), (bx + 0.03, y + f * 0.02, bz), w, 0.012, rot=(0, -20, 0)),
            ball(0.015, (bx, y + f * 0.025, bz), w),
        ]
    return []


def face_acc(kind, x, y, f, hz):
    w = white()
    fy = y + f * 0.122
    if kind in ('glasses', 'sunglasses'):
        frame = w if kind == 'glasses' else mat('shadesFrame', '26262A')
        made = []
        for dx in (-0.038, 0.038):
            cx = x + dx
            made += [
                box((0.05, 0.008, 0.008), (cx, fy, hz + 0.032), frame, 0.002),
                box((0.05, 0.008, 0.008), (cx, fy, hz - 0.01), frame, 0.002),
                box((0.008, 0.008, 0.05), (cx - 0.025, fy, hz + 0.011), frame, 0.002),
                box((0.008, 0.008, 0.05), (cx + 0.025, fy, hz + 0.011), frame, 0.002),
            ]
            if kind == 'sunglasses':
                made.append(box((0.045, 0.004, 0.038), (cx, fy - f * 0.002, hz + 0.011), mat('lens', '1A1C22', rough=0.2), 0.004))
        made.append(box((0.03, 0.008, 0.007), (x, fy, hz + 0.022), frame, 0.002))
        return made
    if kind == 'beard':
        return [
            box((0.16, 0.05, 0.075), (x, y + f * 0.09, hz - 0.055), w, 0.025, rot=(f * 10, 0, 0)),
            box((0.07, 0.015, 0.015), (x, y + f * 0.118, hz - 0.018), w, 0.006),
        ]
    return []


def render_seat(s, cam, scenery, key, x, y, f, table=True, desks=(), desk=None):
    """Every layer of one seat, as <key>_<layer>.png."""
    parts, hz = person_parts(x, y, f, table)
    body = [o for g in parts.values() for o in g]
    layers = {}

    def shoot(name, show, extra=()):
        for o in scenery + body:
            o.is_holdout = o not in show
        for o in extra:
            o.is_holdout = False
        path = os.path.join(OUT, 'raw', f'{key}_{name}.png')
        s.render.filepath = path
        bpy.ops.render.render(write_still=True)
        layers[name] = path

    for g, objs in parts.items():
        shoot(g, set(objs))
    for group, kinds, make in (('hair', HAIRS, hair), ('head', HEADS, head_acc), ('face', FACES, face_acc)):
        for k in kinds:
            made = make(k, x, y, f, hz)
            shoot(f'{group}_{k}', set(made), made)
            for o in made:
                bpy.data.objects.remove(o, do_unlink=True)
    # What lies on the table in front of the seat, cut where the person
    # and the room hide it (drawn after the person).
    for k in desks:
        made = desk(k) if desk else cafe.desk(k, x, y, f)
        shoot(f'desk_{k}', set(made), made)
        for o in made:
            bpy.data.objects.remove(o, do_unlink=True)
    for o in body:
        bpy.data.objects.remove(o, do_unlink=True)
    head = world_to_camera_view(s, cam, Vector((x, y + f * 0.03, hz + 0.16)))
    return {'head': [round(head.x, 4), round(1 - head.y, 4)], 'layers': layers}


def meshes(s):
    return [o for o in s.objects if o.type in ('MESH', 'FONT')]


def fresh():
    cafe._mats.clear()  # materials die with the old scene
    return cafe.setup()


def do_cafe():
    s, cam = fresh()
    cafe.room()
    cafe.tables()
    for (x, y, f) in cafe.SEATS:
        cafe.chair(x, y, f)
    scenery = meshes(s)
    seats = [render_seat(s, cam, scenery, f'cafe{i}', x, y, f, desks=cafe.DESKS)
             for i, (x, y, f) in enumerate(cafe.SEATS)]
    # Back to front: farther from the camera (larger y - x) first.
    order = sorted(range(len(cafe.SEATS)), key=lambda i: -(cafe.SEATS[i][1] - cafe.SEATS[i][0]))
    return {'width': cafe.W, 'height': cafe.H, 'seats': seats, 'order': order}


def do_cabin():
    saved = cafe.W, cafe.H, cafe.ROOM
    cabin.frame()
    s, cam = fresh()
    cabin.build(s)
    scenery = meshes(s)
    for p in cabin.windows:
        p.is_holdout = True
    seats = [render_seat(s, cam, scenery, f'cabin{i}', x, y, -1, desks=cafe.DESKS,
                         desk=lambda k, x=x, y=y: cabin.desk(k, x, y))
             for i, (x, y) in enumerate(cabin.SEATS)]
    order = sorted(range(len(cabin.SEATS)), key=lambda i: (-cabin.SEATS[i][1], cabin.SEATS[i][0]))
    out = {'width': cafe.W, 'height': cafe.H, 'seats': seats, 'order': order}
    cafe.W, cafe.H, cafe.ROOM = saved
    return out


def do_portrait():
    s, _ = fresh()
    for o in [o for o in s.objects if o.name.startswith('pool')]:
        bpy.data.objects.remove(o, do_unlink=True)
    s.render.resolution_x = s.render.resolution_y = 600
    cam_data = bpy.data.cameras.new('portrait')
    cam_data.type = 'ORTHO'
    cam_data.ortho_scale = 0.62
    cam = bpy.data.objects.new('portrait', cam_data)
    s.collection.objects.link(cam)
    e, a = math.radians(12), math.radians(-22)
    d = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
    centre = Vector((0, 0, SEAT_Z + 0.07 + 0.25))
    cam.location = centre + d * 6
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    s.camera = cam
    st = render_seat(s, cam, [], 'portrait', 0, 0, -1, table=False)
    return {'width': 600, 'height': 600, 'seats': [st], 'order': [0]}


def main():
    os.makedirs(os.path.join(OUT, 'raw'), exist_ok=True)
    if 'cafe-only' in sys.argv:
        meta = {'cafe': do_cafe()}
    elif 'cabin-seats-only' in sys.argv:
        meta = {'cabin': do_cabin()}
    else:
        meta = {'portrait': do_portrait()}
        if 'portrait-only' not in sys.argv and 'cabin-only' not in sys.argv:
            meta['cafe'] = do_cafe()
        if 'portrait-only' not in sys.argv:
            meta['cabin'] = do_cabin()
    with open(os.path.join(OUT, 'raw', 'meta.json'), 'w') as fh:
        json.dump(meta, fh, indent=1)
    print('WARDROBE DONE')


if __name__ == '__main__':
    main()
