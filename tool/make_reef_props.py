"""Reef props for the aquarium, modelled in Blender: brain coral, a sea
fan, tall kelp, a treasure chest, an old amphora, a giant clam, tube
sponges and table coral. Seen from the front, a little above, like the
aquarium's creatures.

    Blender -b -P tool/make_reef_props.py -- <out-dir> [name ...]

Then: python3 tool/pack_reef_props.py <out-dir>
"""

import math
import os
import random
import sys

import bpy
from mathutils import Vector

ARGS = sys.argv[sys.argv.index('--') + 1:]
OUT = ARGS[0]
ONLY = set(ARGS[1:])


def lin(h):
    h = h.lstrip('#')
    return tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)) + (1.0,)


_m = {}


def mat(name, color, rough=0.6, metal=0.0, emit=0.0, noise=0.0, scale=14, sss=0.0):
    if name in _m:
        return _m[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = lin(color)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    if sss:
        b.inputs['Subsurface Weight'].default_value = sss
    if emit:
        b.inputs['Emission Color'].default_value = lin(color)
        b.inputs['Emission Strength'].default_value = emit
    if noise:
        n = nt.nodes.new('ShaderNodeTexNoise')
        n.inputs['Scale'].default_value = scale
        n.inputs['Detail'].default_value = 8
        ramp = nt.nodes.new('ShaderNodeValToRGB')
        c = lin(color)
        ramp.color_ramp.elements[0].color = tuple(x * (1 - noise) for x in c[:3]) + (1,)
        ramp.color_ramp.elements[1].color = c
        nt.links.new(n.outputs['Fac'], ramp.inputs['Fac'])
        nt.links.new(ramp.outputs['Color'], b.inputs['Base Color'])
        bump = nt.nodes.new('ShaderNodeBump')
        bump.inputs['Strength'].default_value = 0.4
        nt.links.new(n.outputs['Fac'], bump.inputs['Height'])
        nt.links.new(bump.outputs['Normal'], b.inputs['Normal'])
    _m[name] = m
    return m


def _fin(o, m, bevel=0.0, smooth=True):
    o.data.materials.append(m)
    if bevel:
        mod = o.modifiers.new('b', 'BEVEL')
        mod.width = bevel
        mod.segments = 3
    if smooth:
        for p in o.data.polygons:
            p.use_smooth = True
    return o


def box(c, s, m, bevel=0.02, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=c, rotation=[math.radians(a) for a in rot])
    o = bpy.context.object
    o.scale = s
    bpy.ops.object.transform_apply(scale=True)
    return _fin(o, m, bevel)


def cyl(c, r, h, m, n=24, r2=None, rot=(0, 0, 0)):
    rr = [math.radians(a) for a in rot]
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=n, radius=r, depth=h, location=c, rotation=rr)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r, radius2=r2, depth=h, location=c, rotation=rr)
    return _fin(bpy.context.object, m)


def ball(c, r, m, s=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=48, ring_count=24, location=c)
    o = bpy.context.object
    o.scale = s
    return _fin(o, m)


def displace(o, kind, scale, strength):
    tex = bpy.data.textures.new('t', kind)
    tex.noise_scale = scale
    mod = o.modifiers.new('d', 'DISPLACE')
    mod.texture = tex
    mod.strength = strength
    return o


def tube(points, r0, r1, m, n=10):
    """A tapered tube through points (a curve with a bevel)."""
    cu = bpy.data.curves.new('c', 'CURVE')
    cu.dimensions = '3D'
    sp = cu.splines.new('BEZIER')
    sp.bezier_points.add(len(points) - 1)
    for bp, p in zip(sp.bezier_points, points):
        bp.co = p
        bp.handle_left_type = bp.handle_right_type = 'AUTO'
    for i, bp in enumerate(sp.bezier_points):
        bp.radius = r0 + (r1 - r0) * i / max(1, len(points) - 1)
    cu.bevel_depth = 1.0
    cu.bevel_resolution = 3
    cu.resolution_u = n
    cu.use_fill_caps = True
    o = bpy.data.objects.new('tube', cu)
    bpy.context.collection.objects.link(o)
    o.data.materials.append(m)
    return o


def rockbase(r=0.6, seed=0):
    o = ball((0, 0, 0.0), r, mat('rock', '#6e7480', 0.9, noise=0.35), (1.3, 1.0, 0.45))
    return displace(o, 'VORONOI', 0.35, 0.12)


# ------------------------------------------------------------------ props

def brain_coral():
    rockbase(0.7)
    o = ball((0, 0, 0.3), 0.55, mat('brain', '#e3a35a', 0.7, sss=0.2), (1.1, 1.0, 0.75))
    tex = bpy.data.textures.new('w', 'WOOD')
    tex.wood_type = 'RINGNOISE'
    tex.noise_scale = 0.08
    tex.turbulence = 6
    mod = o.modifiers.new('d', 'DISPLACE')
    mod.texture = tex
    mod.strength = 0.05
    sub = o.modifiers.new('s', 'SUBSURF')
    sub.levels = sub.render_levels = 2
    o.modifiers.move(1, 0)


def sea_fan():
    rockbase(0.45)
    rnd = random.Random(4)
    fan = mat('fan', '#c8406a', 0.6, sss=0.3)

    def branch(p, d, length, r, depth):
        end = p + d * length
        mid = (p + end) / 2 + Vector((rnd.uniform(-0.05, 0.05), 0, rnd.uniform(-0.03, 0.03)))
        tube([p, mid, end], r, r * 0.6, fan, 6)
        if depth == 0:
            return
        for s in (-1, 1):
            a = math.radians(rnd.uniform(18, 34)) * s
            nd = Vector((d.x * math.cos(a) - d.z * math.sin(a), 0, d.x * math.sin(a) + d.z * math.cos(a)))
            branch(end, nd.normalized(), length * 0.78, r * 0.7, depth - 1)

    branch(Vector((0, 0, 0.15)), Vector((0, 0, 1)), 0.5, 0.06, 6)


def kelp():
    rnd = random.Random(2)
    stem = mat('kelpstem', '#5f7d2e', 0.6)
    leaf = mat('kelpleaf', '#7fa83a', 0.5, sss=0.4)
    rockbase(0.35)
    for k, x in enumerate((-0.12, 0.05, 0.18)):
        h = 3.0 + k * 0.6
        pts = [Vector((x + 0.15 * math.sin(i * 0.9 + k), 0, i * h / 6)) for i in range(7)]
        tube(pts, 0.035, 0.02, stem, 8)
        for i in range(1, 12):
            z = i * h / 12
            px = x + 0.15 * math.sin(z / h * 6 * 0.9 + k)
            s = 1 if i % 2 else -1
            o = ball((px + s * 0.17, 0, z), 0.2, leaf, (1.0, 0.08, 0.32))
            o.rotation_euler = (0, math.radians(-s * 35 + rnd.uniform(-10, 10)), 0)
        ball((pts[-1].x, 0, h + 0.05), 0.07, mat('bladder', '#8a9a3a', 0.4))


def chest():
    wood = mat('chestwood', '#7a4a26', 0.7, noise=0.4)
    iron = mat('band', '#3d3a35', 0.4, 0.8)
    gold = mat('coin', '#e8b93a', 0.25, 1.0)
    box((0, 0, 0.3), (1.1, 0.7, 0.6), wood, 0.03)
    for x in (-0.45, 0.45):
        box((x, 0, 0.3), (0.08, 0.74, 0.64), iron, 0.01)
    # lid tipped open
    # lid standing open, leaning back on its hinge
    box((0, 0.45, 0.95), (1.1, 0.16, 0.7), wood, 0.05, rot=(-18, 0, 0))
    for x in (-0.45, 0.45):
        box((x, 0.43, 0.95), (0.08, 0.2, 0.72), iron, 0.01, rot=(-18, 0, 0))
    for i in range(40):
        rnd = random.Random(i)
        cyl((rnd.uniform(-0.45, 0.45), rnd.uniform(-0.25, 0.25), 0.6 + rnd.uniform(0, 0.12)),
            0.06, 0.015, gold, 16, rot=(rnd.uniform(-40, 40), rnd.uniform(-40, 40), 0))
    for i in range(10):
        rnd = random.Random(100 + i)
        cyl((rnd.uniform(-0.8, 0.8), rnd.uniform(-0.6, -0.4), 0.01), 0.06, 0.015, gold, 16)
    ball((0.2, -0.05, 0.75), 0.07, mat('gem', '#2fbf8f', 0.1, emit=0.4))
    ball((-0.15, 0.05, 0.73), 0.06, mat('gem2', '#d0306a', 0.1, emit=0.4))
    box((0, -0.36, 0.42), (0.14, 0.04, 0.16), gold, 0.01)
    o = ball((0, 0, -0.05), 1.0, mat('sandpile', '#d8c08a', 0.9), (1.2, 0.8, 0.12))


def amphora():
    clay = mat('clay', '#b8673a', 0.8, noise=0.3)
    bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=0.45, depth=1.2, location=(0, 0, 0.6))
    o = bpy.context.object
    bm_scale = [(0.0, 0.35), (0.25, 0.95), (0.55, 1.0), (0.8, 0.45), (1.0, 0.35)]
    me = o.data
    for v in me.vertices:
        k = min(1.0, max(0.0, (v.co.z + 0.6) / 1.2))
        s = 1.0
        for (a, sa), (b, sb) in zip(bm_scale, bm_scale[1:]):
            if a <= k <= b:
                s = sa + (sb - sa) * (k - a) / (b - a)
        v.co.x *= s
        v.co.y *= s
    sub = o.modifiers.new('s', 'SUBSURF')
    sub.levels = sub.render_levels = 2
    _fin(o, clay)
    o.rotation_euler = (0, math.radians(68), 0)
    o.location = (0, 0, 0.32)
    for s in (-1, 1):
        tube([Vector((0.45, s * 0.12, 0.55)), Vector((0.55, s * 0.25, 0.6)), Vector((0.62, s * 0.14, 0.42))],
             0.03, 0.03, clay, 6)
    for (x, y) in ((-0.1, -0.2), (0.2, -0.25)):
        ball((x, y, 0.42), 0.06, mat('barnacle', '#e6e2d6', 0.8), (1, 1, 0.6))
    ball((0, 0, -0.03), 0.9, mat('sandpile', '#d8c08a', 0.9), (1.2, 0.8, 0.1))


def clam():
    shell = mat('clamshell', '#a99a86', 0.7, noise=0.3)
    lip = mat('clamlip', '#2f8fbf', 0.4, sss=0.3)
    for s, rot in ((-1, -18), (1, 52)):
        o = ball((0, 0.0, 0.25), 0.6, shell, (1.0, 0.55, 0.35))
        o.rotation_euler = (math.radians(rot if s > 0 else 0), 0, 0)
        if s > 0:
            o.location = (0, 0.18, 0.5)
        tex = bpy.data.textures.new('r', 'WOOD')
        tex.wood_type = 'BANDNOISE'
        tex.noise_scale = 0.1
        mod = o.modifiers.new('d', 'DISPLACE')
        mod.texture = tex
        mod.strength = 0.04
    ball((0, -0.02, 0.38), 0.5, lip, (1.0, 0.45, 0.18))
    ball((0, -0.12, 0.45), 0.11, mat('pearl', '#fbf6ee', 0.15, 0.3, emit=0.15))


def sponge():
    rockbase(0.5)
    cols = ['#f0c53a', '#e8733a', '#9b59b6']
    for i, (x, y, h, r) in enumerate(((-0.2, 0, 0.9, 0.12), (0.05, 0.08, 1.2, 0.14), (0.25, -0.05, 0.75, 0.11), (0.0, -0.15, 0.6, 0.1))):
        m = mat('sponge%d' % i, cols[i % 3], 0.9, noise=0.4, scale=40)
        o = cyl((x, y, h / 2 + 0.1), r, h, m, 24, r2=r * 1.2)
        displace(o, 'CLOUDS', 0.05, 0.015)
        cyl((x, y, h + 0.1), r * 0.85, 0.02, mat('hole', '#3a2a20', 0.9), 24)


def table_coral():
    rockbase(0.55)
    c = mat('tablecoral', '#7fb8a8', 0.7, noise=0.3, sss=0.2)
    cyl((0, 0, 0.35), 0.1, 0.5, c, 16, r2=0.06)
    for (z, r, dx) in ((0.62, 0.75, 0.0), (0.45, 0.45, 0.45)):
        o = ball((dx, 0, z), r, c, (1.0, 0.85, 0.08))
        displace(o, 'CLOUDS', 0.2, 0.03)
    for i in range(16):
        a = i / 16 * math.pi * 2
        ball((0.72 * math.cos(a), 0.6 * math.sin(a), 0.62), 0.04, mat('polyp', '#e8f6d8', 0.5))


def shell_house():
    """A cosy house in a spiral sea shell: whorls rising to a point, a round
    door, porthole windows and a little kelp garden."""
    rockbase(0.7)
    shell = mat('conch', '#f3c9a4', 0.45, noise=0.25, scale=30, sss=0.15)
    stripe = mat('conchband', '#e08c6a', 0.5, noise=0.2)
    n = 9
    for i in range(n):
        t = i / (n - 1)
        r = 0.62 * (1 - t) + 0.08
        a = i * 2.1
        x, y = 0.12 * math.cos(a) * (1 - t), 0.12 * math.sin(a) * (1 - t)
        o = ball((x, y, 0.45 + t * 1.45), r, shell if i % 2 == 0 else stripe, (1.0, 1.0, 0.62))
        displace(o, 'CLOUDS', 0.2, 0.02)
    # Spiral ridge spikes.
    for i in range(14):
        t = i / 13
        a = i * 1.3
        r = 0.6 * (1 - t) + 0.08
        ball((r * math.cos(a), r * math.sin(a), 0.5 + t * 1.3), 0.06, mat('spike', '#fbe6d0', 0.4), (1, 1, 1.6))
    # Door and windows on the front (-Y).
    door = mat('door', '#7a4a2a', 0.6, noise=0.3)
    ball((0, -0.66, 0.45), 0.36, frame_ := mat('doorframe', '#c9a27a', 0.5), (0.75, 0.2, 1.05))
    ball((0, -0.71, 0.45), 0.3, door, (0.75, 0.2, 1.05))
    ball((0.12, -0.78, 0.42), 0.035, mat('knob', '#e8c060', 0.2, 1.0))
    frame = mat('frame', '#c9a27a', 0.5)
    glass = mat('glass', '#9fe6ff', 0.05, emit=0.6)
    for (x, z) in ((-0.32, 0.95), (0.3, 1.15), (0.0, 1.55)):
        ball((x, -0.5 + abs(x) * 0.25 - (z - 0.9) * 0.18, z), 0.12, frame, (1, 0.35, 1))
        ball((x, -0.53 + abs(x) * 0.25 - (z - 0.9) * 0.18, z), 0.085, glass, (1, 0.35, 1))
    # Chimney with a bubble on top.
    cyl((0.0, 0.0, 1.95), 0.07, 0.3, mat('chimney', '#b86a4a', 0.6), 16)
    ball((0.02, 0.0, 2.22), 0.06, mat('bubble', '#dff8ff', 0.05, emit=0.3))
    # A little garden: two kelp blades and pebbles by the door.
    for x in (-0.55, 0.55):
        cyl((x, -0.45, 0.3), 0.03, 0.55, mat('gardenkelp', '#3f9a4a', 0.6), 8)
        ball((x, -0.45, 0.6), 0.09, mat('gardenkelp', '#3f9a4a', 0.6), (0.6, 0.6, 1.3))
    for i in range(6):
        rnd = random.Random(i)
        ball((rnd.uniform(-0.3, 0.3), -0.85 + rnd.uniform(-0.05, 0.05), 0.04), 0.05,
             mat('pebble', '#e9e2d0', 0.8), (1.2, 1, 0.5))


PROPS = {'brain_coral': brain_coral, 'sea_fan': sea_fan, 'kelp': kelp, 'chest': chest,
         'amphora': amphora, 'clam': clam, 'sponge': sponge, 'table_coral': table_coral,
         'shell_house': shell_house}


def stage():
    sc = bpy.context.scene
    sc.render.engine = 'BLENDER_EEVEE_NEXT'
    sc.eevee.taa_render_samples = 64
    sc.render.film_transparent = True
    sc.render.resolution_x = sc.render.resolution_y = 900
    sc.view_settings.view_transform = 'AgX'
    sc.view_settings.look = 'AgX - Medium High Contrast'
    w = sc.world or bpy.data.worlds.new('w')
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes['Background']
    bg.inputs['Color'].default_value = (0.55, 0.8, 0.9, 1)
    bg.inputs['Strength'].default_value = 1.1


def frame_and_light():
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    pts = []
    for o in bpy.data.objects:
        if o.type in ('MESH', 'CURVE'):
            pts += [o.evaluated_get(dg).matrix_world @ Vector(c) for c in o.evaluated_get(dg).bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    centre = (lo + hi) / 2
    cam = bpy.data.cameras.new('cam')
    cam.type = 'ORTHO'
    cam.ortho_scale = max(hi.x - lo.x, hi.z - lo.z, hi.y - lo.y) * 1.3
    co = bpy.data.objects.new('cam', cam)
    bpy.context.collection.objects.link(co)
    d = Vector((-0.3, -1.0, 0.3)).normalized()
    co.location = centre + d * 40
    co.rotation_euler = (centre - co.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = co
    # Light from the surface, a little cool.
    sun = bpy.data.lights.new('sun', 'SUN')
    sun.energy = 4.0
    sun.angle = math.radians(14)
    sun.color = (0.92, 0.98, 1.0)
    so = bpy.data.objects.new('sun', sun)
    bpy.context.collection.objects.link(so)
    so.rotation_euler = (math.radians(25), math.radians(10), math.radians(-30))


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, build in PROPS.items():
        if ONLY and name not in ONLY:
            continue
        bpy.ops.wm.read_factory_settings(use_empty=True)
        _m.clear()
        stage()
        build()
        frame_and_light()
        bpy.context.scene.render.filepath = os.path.join(OUT, f'{name}.png')
        bpy.ops.render.render(write_still=True)
        print('prop', name)


main()
