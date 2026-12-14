"""The town's small things and ground tiles, in Blender, at the buildings'
scale and camera (tool/make_town.py).

    Blender -b -P tool/make_town_decos.py -- <out-dir> [name ...]

Each render comes with <name>.json: how many metres the picture is wide,
and for tiles where the 10 x 10 m tile's corners land, so
tool/pack_town.py can size decorations true to the buildings and cut
tiles to the grid's diamond.
"""

import json
import math
import os
import random
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(__file__))
import make_town as T  # noqa: E402  (helpers; its main() does not run)

OUT = T.OUT
ONLY = T.ONLY


def leafy(name, color, var):
    """Foliage: noisy colour, soft sheen, a little translucency."""
    if name in T._mats:
        return T._mats[name]
    m, nt, bsdf = T._new(name)
    n = nt.nodes.new('ShaderNodeTexNoise')
    n.inputs['Scale'].default_value = 9
    n.inputs['Detail'].default_value = 6
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].color = T.lin(var)
    ramp.color_ramp.elements[1].color = T.lin(color)
    nt.links.new(n.outputs['Fac'], ramp.inputs['Fac'])
    nt.links.new(ramp.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.85
    bsdf.inputs['Subsurface Weight'].default_value = 0.15
    T._bump(nt, bsdf, n.outputs['Fac'], 0.5)
    T._mats[name] = m
    return m


def blob(parts, mat, voxel=0.12, displace=0.25, scale=1.2, seed=0):
    """Spheres merged into one lumpy shape (a canopy, a rock)."""
    objs = []
    for (c, r, sc) in parts:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=24, ring_count=12, location=c)
        o = bpy.context.object
        o.scale = sc
        objs.append(o)
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    rm = o.modifiers.new('r', 'REMESH')
    rm.mode = 'VOXEL'
    rm.voxel_size = voxel
    bpy.ops.object.modifier_apply(modifier='r')
    tex = bpy.data.textures.new('lumps%d' % seed, 'CLOUDS')
    tex.noise_scale = scale
    tex.noise_depth = 3
    dp = o.modifiers.new('d', 'DISPLACE')
    dp.texture = tex
    dp.strength = displace
    dp.mid_level = 0.5
    bpy.ops.object.modifier_apply(modifier='d')
    sm = o.modifiers.new('s', 'SMOOTH')
    sm.iterations = 3
    bpy.ops.object.modifier_apply(modifier='s')
    for p in o.data.polygons:
        p.use_smooth = True
    o.data.materials.append(mat)
    return o


def branch(a, b, r0, r1, mat):
    a, b = Vector(a), Vector(b)
    d = b - a
    bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=r0, radius2=r1, depth=d.length, location=(a + b) / 2)
    o = bpy.context.object
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


# ------------------------------------------------------------- things


def tree():
    bark = T.brick('barktex', '#5c4433', '#4b372a', mortar='#3d2d22', scale=9, row=0.15, w=0.05)
    branch((0, 0, 0), (0, 0, 3.2), 0.32, 0.22, bark)
    branch((0, 0, 2.4), (-1.1, 0.3, 4.0), 0.16, 0.08, bark)
    branch((0, 0, 2.6), (1.0, -0.4, 4.1), 0.15, 0.08, bark)
    branch((0, 0, 3.0), (0.2, 0.9, 4.4), 0.14, 0.07, bark)
    rnd = random.Random(3)
    parts = [((0, 0, 4.9), 2.0, (1, 1, 0.85))]
    for i in range(9):
        a = i / 9 * math.tau
        parts.append(((math.cos(a) * 1.5, math.sin(a) * 1.5, 4.4 + rnd.uniform(-0.3, 0.6)), rnd.uniform(1.0, 1.4), (1, 1, 0.9)))
    parts.append(((0.2, -0.2, 6.0), 1.4, (1, 1, 0.9)))
    blob(parts, leafy('leaves', '#5f9e3c', '#2f6a27'), voxel=0.14, displace=0.55, scale=0.55, seed=1)


def pine():
    bark = T.plain('pinebark', '#5a3f2c', 0.9)
    T.cyl((0, 0, 0), 0.22, 1.6, bark, 12)
    needles = leafy('needles', '#2f6b3a', '#1c4528')
    for i, (z, r, h) in enumerate([(1.0, 2.0, 2.6), (2.6, 1.6, 2.4), (4.0, 1.15, 2.2), (5.3, 0.7, 1.8)]):
        bpy.ops.mesh.primitive_cone_add(vertices=40, radius1=r, radius2=0.05, depth=h, location=(0, 0, z + h / 2))
        o = bpy.context.object
        sub = o.modifiers.new('sub', 'SUBSURF')
        sub.levels = 2
        bpy.ops.object.modifier_apply(modifier='sub')
        tex = bpy.data.textures.new('pn%d' % i, 'CLOUDS')
        tex.noise_scale = 0.35
        dp = o.modifiers.new('d', 'DISPLACE')
        dp.texture = tex
        dp.strength = 0.25
        bpy.ops.object.modifier_apply(modifier='d')
        for p in o.data.polygons:
            p.use_smooth = True
        o.data.materials.append(needles)


def flowers():
    soil = T.plain('soil', '#5a4030', 0.95)
    border = T.stone('border', '#b9b1a3', '#aaa293')
    T.box((0, 0, 0.12), (2.4, 1.4, 0.24), border, 0.04)
    T.box((0, 0, 0.2), (2.2, 1.2, 0.2), soil, 0.02)
    cols = ['#e8505b', '#f9c74f', '#ffffff', '#c77dff', '#ff8fab', '#ff9f1c']
    stem = T.plain('stem', '#3f7f35', 0.8)
    rnd = random.Random(7)
    for i in range(40):
        x, y = rnd.uniform(-1.0, 1.0), rnd.uniform(-0.5, 0.5)
        h = rnd.uniform(0.25, 0.5)
        T.cyl((x, y, 0.3), 0.015, h, stem, 6)
        c = cols[i % len(cols)]
        for k in range(5):
            a = k / 5 * math.tau
            T.sphere((x + math.cos(a) * 0.06, y + math.sin(a) * 0.06, 0.3 + h), 0.05, T.plain('petal%d' % (i % len(cols)), c, 0.5), (1, 1, 0.5))
        T.sphere((x, y, 0.32 + h), 0.035, T.plain('pistil', '#f2b632', 0.5))
    for i in range(10):
        T.sphere((rnd.uniform(-1.0, 1.0), rnd.uniform(-0.5, 0.5), 0.35), rnd.uniform(0.12, 0.18), leafy('leaves', '#5f9e3c', '#2f6a27'))


def rock():
    stone = T.stone('rockstone', '#8d8a84', '#7d7a74')
    parts = [((0, 0, 0.5), 1.0, (1.2, 1, 0.7)), ((0.9, 0.3, 0.3), 0.6, (1, 1, 0.8)), ((-0.6, -0.5, 0.25), 0.45, (1, 1, 0.8))]
    o = blob(parts, T.plain('rock', '#7b766d', 0.8), voxel=0.06, displace=0.35, scale=0.4, seed=4)
    moss = leafy('moss', '#6d9a3c', '#4b7a2a')
    T.sphere((0.1, 0.2, 1.0), 0.45, moss, (1.4, 1, 0.25))
    for (x, y) in [(-1.0, 0.6), (1.4, -0.4)]:
        T.sphere((x, y, 0.1), 0.25, leafy('leaves', '#5f9e3c', '#2f6a27'), (1, 1, 0.7))
    return o, stone


def fence():
    paint = T.plain('picket', '#f3efe6', 0.6)
    for i in range(9):
        x = -2.0 + i * 0.5
        T.box((x, 0, 0.55), (0.14, 0.06, 1.1), paint, 0.01)
        bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.1, radius2=0, depth=0.14, location=(x, 0, 1.17), rotation=(0, 0, math.pi / 4))
        bpy.context.object.data.materials.append(paint)
    for z in (0.35, 0.85):
        T.box((0, 0.05, z), (4.3, 0.05, 0.1), paint, 0.01)
    for x in (-2.0, 2.0):
        T.box((x, 0, 0.6), (0.18, 0.18, 1.2), paint, 0.01)
    for i in range(6):
        T.sphere((-1.8 + i * 0.7, -0.35, 0.2), 0.28, leafy('leaves', '#5f9e3c', '#2f6a27'), (1, 1, 0.8))


def kennel():
    wood = T.plain('kennelwood', '#b5793f', 0.7)
    roof = T.tiles('kennelroof', '#b5482f', '#9e3c27')
    T.box((0, 0, 0.6), (1.4, 1.6, 1.2), wood, 0.03)
    T.gable_ends(-0.7, 0.7, -0.8, 0.8, 1.2, 0.6, wood, along='y')
    T.gable(-0.7, 0.7, -0.8, 0.8, 1.2, 0.6, roof, over=0.15, along='y', thick=0.08)
    bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.32, depth=0.1, location=(0.0, -0.82, 0.55), rotation=(math.pi / 2, 0, 0))
    bpy.context.object.data.materials.append(T.plain('hole', '#2a1d14', 0.9))
    T.box((0.0, -0.84, 0.3), (0.64, 0.1, 0.5), T.plain('hole', '#2a1d14', 0.9), 0)
    bowl = T.plain('bowl', '#d84a3a', 0.4)
    T.cyl((0.9, -1.0, 0), 0.2, 0.12, bowl, 20, r2=0.25)
    T.sphere((0.6, -1.3, 0.06), 0.1, T.plain('bone', '#f2ece0', 0.5), (2.2, 0.7, 0.6))


def dock():
    plank = T.plain('plank', '#9b7048', 0.8)
    for i in range(10):
        T.box((0, -1.8 + i * 0.4, 0.45), (1.6, 0.36, 0.08), T.plain('plank%d' % (i % 2), ['#9b7048', '#8a6340'][i % 2], 0.8), 0.01)
    for (x, y) in [(-0.75, -1.9), (0.75, -1.9), (-0.75, 1.9), (0.75, 1.9), (-0.75, 0), (0.75, 0)]:
        T.cyl((x, y, -0.4), 0.1, 1.1, T.plain('post', '#6d4c33', 0.9), 10)
    # a small rowing boat tied alongside
    hull = T.plain('hull', '#2e6fb8', 0.5)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1, segments=32, ring_count=16, location=(1.7, 0.4, 0.15))
    o = bpy.context.object
    o.scale = (0.55, 1.5, 0.35)
    bpy.ops.object.transform_apply(scale=True)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='DESELECT')
    bpy.ops.object.mode_set(mode='OBJECT')
    for v in o.data.vertices:
        if v.co.z > 0:
            v.select = True
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.delete(type='VERT')
    bpy.ops.object.mode_set(mode='OBJECT')
    o.location.z = 0.42
    sol = o.modifiers.new('t', 'SOLIDIFY')
    sol.thickness = 0.05
    o.data.materials.append(hull)
    for p in o.data.polygons:
        p.use_smooth = True
    T.box((1.7, 0.4, 0.3), (1.0, 0.2, 0.05), T.plain('seat', '#c9a46b', 0.7), 0.01)
    branch((1.4, -0.2, 0.42), (2.3, 1.1, 0.5), 0.03, 0.03, T.plain('oar', '#c9a46b', 0.7))


def tile(kind):
    """A 10 x 10 ground tile, flush with the plots."""
    if kind == 'grass':
        mat = T.grass()
    elif kind == 'path':
        mat = T.paving()
    else:
        mat = water()
    T.box((0, 0, -0.02), (10, 10, 0.04), mat, 0)
    if kind == 'grass':
        rnd = random.Random(11)
        tuft = leafy('tuft', '#6aa844', '#4d8a35')
        for _ in range(14):
            T.sphere((rnd.uniform(-4.5, 4.5), rnd.uniform(-4.5, 4.5), 0.0), rnd.uniform(0.12, 0.25), tuft, (1, 1, 0.45))
        for i in range(6):
            T.sphere((rnd.uniform(-4.2, 4.2), rnd.uniform(-4.2, 4.2), 0.05), 0.07,
                     T.plain('daisy', ['#ffffff', '#f9c74f'][i % 2], 0.5), (1, 1, 0.5))


def water():
    if 'water' in T._mats:
        return T._mats['water']
    m, nt, bsdf = T._new('water')
    n = nt.nodes.new('ShaderNodeTexNoise')
    n.inputs['Scale'].default_value = 1.2
    n.inputs['Detail'].default_value = 4
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].color = T.lin('#2a7ab3')
    ramp.color_ramp.elements[1].color = T.lin('#4fa6d6')
    nt.links.new(n.outputs['Fac'], ramp.inputs['Fac'])
    nt.links.new(ramp.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.08
    bsdf.inputs['Coat Weight'].default_value = 0.3
    wave = nt.nodes.new('ShaderNodeTexWave')
    wave.inputs['Scale'].default_value = 0.6
    wave.inputs['Distortion'].default_value = 6
    T._bump(nt, bsdf, wave.outputs['Fac'], 0.15)
    T._mats['water'] = m
    return m


def vehicle(body, length=4.2, width=1.9, cab=None, bus=False):
    """A car or bus pointing along -x (the art faces left)."""
    def make():
        paint = T.plain('paint' + body, body, 0.3, 0.3, coat=1.0)
        h = 2.6 if bus else 0.8
        T.box((0, 0, 0.45 + h / 2), (length, width, h), paint, 0.25)
        if bus:
            for i in range(5):
                T.box((-length / 2 + 1.2 + i * 1.6, -width / 2 - 0.02, 2.2), (1.2, 0.06, 0.9), T.GLASS, 0.02)
            T.box((-length / 2 - 0.02, 0, 2.0), (0.06, width * 0.8, 1.2), T.GLASS, 0.02)
            T.box((0, -width / 2 - 0.03, 1.1), (length * 0.9, 0.04, 0.2), T.plain('busstripe', '#ffffff', 0.4), 0)
        else:
            cab_m = T.plain('cab' + body, cab or body, 0.3, 0.3, coat=1.0)
            T.box((0.3, 0, 1.55), (length * 0.55, width * 0.9, 0.75), cab_m, 0.25)
            T.box((0.3, -width * 0.45 - 0.02, 1.55), (length * 0.5, 0.05, 0.5), T.GLASS, 0.02)
            T.box((0.3 - length * 0.275 - 0.02, 0, 1.55), (0.05, width * 0.8, 0.55), T.GLASS, 0.02)
        lamp = T.plain('headlamp', '#fff4c4', 0.2, emit=2.0)
        for s in (-1, 1):
            T.box((-length / 2 - 0.02, s * width * 0.32, 0.8), (0.06, 0.35, 0.22), lamp, 0.02)
        tyre = T.plain('tyre', '#1d1d1f', 0.8)
        hub = T.plain('hub', '#c9ccd2', 0.3, 0.9)
        for x in (-length * 0.32, length * 0.32):
            for y in (-width / 2, width / 2):
                bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.42, depth=0.3, location=(x, y, 0.42), rotation=(math.pi / 2, 0, 0))
                bpy.context.object.data.materials.append(tyre)
                bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=0.2, depth=0.32, location=(x, y, 0.42), rotation=(math.pi / 2, 0, 0))
                bpy.context.object.data.materials.append(hub)
    return make


def turned(make):
    """The same vehicle driving the other way: seen from behind."""
    def build():
        make()
        for o in bpy.context.scene.objects:
            if o.type == 'MESH':
                o.select_set(True)
        bpy.ops.transform.rotate(value=math.pi, orient_axis='Z', center_override=(0, 0, 0))
    return build


_CAR, _CAR2 = vehicle('#d7322d'), vehicle('#2e6fb8', cab='#2e6fb8')
_TAXI, _BUS = vehicle('#f2b632'), vehicle('#2f8f5b', length=8.0, width=2.3, bus=True)

THINGS = {
    'car': _CAR, 'car_2': _CAR2, 'taxi': _TAXI, 'bus': _BUS,
    'car_back': turned(_CAR), 'car_2_back': turned(_CAR2),
    'taxi_back': turned(_TAXI), 'bus_back': turned(_BUS),
    'tree': tree, 'pine': pine, 'flowers': flowers, 'rock': rock, 'fence': fence,
    'kennel': kennel, 'dock': dock,
    'ground_grass': lambda: tile('grass'), 'path': lambda: tile('path'), 'water': lambda: tile('water'),
}

TURNABLE = ['tree', 'pine', 'flowers', 'rock', 'fence', 'kennel', 'dock']


def main():
    os.makedirs(OUT, exist_ok=True)
    # Scenery the player can turn also gets <name>_r1.._r3, a further
    # quarter turn each (clockwise from above), like the buildings.
    jobs = [(n, b, 0) for n, b in THINGS.items()]
    jobs += [(n, THINGS[n], k) for n in TURNABLE for k in (1, 2, 3)]
    for base, build, turn in jobs:
        if ONLY and base not in ONLY:
            continue
        name = base if turn == 0 else f'{base}_r{turn}'
        T.stage()
        T._mats.clear()
        T.GLASS = T.plain('glass', '#25364a', 0.08, 0.0, coat=1.0)
        T.FRAME = T.plain('frame', '#f4f1ea', 0.5)
        build()
        if turn:
            from mathutils import Matrix
            rz = Matrix.Rotation(math.radians(-90 * turn), 4, 'Z')
            bpy.context.view_layer.update()
            for o in [o for o in bpy.data.objects if o.parent is None and o.type != 'CAMERA' and o.type != 'LIGHT']:
                o.matrix_world = rz @ o.matrix_world
        T.camera_and_light()
        sc = bpy.context.scene
        sc.render.filepath = os.path.join(OUT, f'{name}.png')
        bpy.ops.render.render(write_still=True)
        from bpy_extras.object_utils import world_to_camera_view
        res = sc.render.resolution_x
        info = {'width_m': sc.camera.data.ortho_scale}
        if name in ('ground_grass', 'path', 'water'):
            for key, (x, y) in {'left': (-5, -5), 'right': (5, 5), 'front': (5, -5), 'back': (-5, 5)}.items():
                v = world_to_camera_view(sc, sc.camera, Vector((x, y, 0)))
                info[key] = (v.x * res, (1 - v.y) * res)
        with open(os.path.join(OUT, f'{name}.json'), 'w') as f:
            json.dump(info, f)
        print('thing', name)


main()
