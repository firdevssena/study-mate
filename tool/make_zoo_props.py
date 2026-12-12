"""Visitor props for the zoo, modelled in Blender: a park bench, a lamp
post, an ice-cream kiosk, the entrance gate, an info board and a rock
cluster. Seen from the front-left and a little above, like the animals.

    Blender -b -P tool/make_zoo_props.py -- <out-dir> [name ...]

Then: python3 tool/pack_zoo_props.py <out-dir>
"""

import math
import os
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


def mat(name, color, rough=0.6, metal=0.0, emit=0.0, noise=0.0):
    if name in _m:
        return _m[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = lin(color)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    if emit:
        b.inputs['Emission Color'].default_value = lin(color)
        b.inputs['Emission Strength'].default_value = emit
    if noise:
        # wood grain / stone speckle
        n = nt.nodes.new('ShaderNodeTexNoise')
        n.inputs['Scale'].default_value = 14
        n.inputs['Detail'].default_value = 8
        ramp = nt.nodes.new('ShaderNodeValToRGB')
        c = lin(color)
        ramp.color_ramp.elements[0].color = tuple(x * (1 - noise) for x in c[:3]) + (1,)
        ramp.color_ramp.elements[1].color = c
        nt.links.new(n.outputs['Fac'], ramp.inputs['Fac'])
        nt.links.new(ramp.outputs['Color'], b.inputs['Base Color'])
        bump = nt.nodes.new('ShaderNodeBump')
        bump.inputs['Strength'].default_value = 0.25
        nt.links.new(n.outputs['Fac'], bump.inputs['Height'])
        nt.links.new(bump.outputs['Normal'], b.inputs['Normal'])
    _m[name] = m
    return m


def _fin(o, m, bevel):
    o.data.materials.append(m)
    if bevel:
        mod = o.modifiers.new('b', 'BEVEL')
        mod.width = bevel
        mod.segments = 3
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
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=n, radius=r, depth=h, location=c,
                                            rotation=[math.radians(a) for a in rot])
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r, radius2=r2, depth=h, location=c,
                                        rotation=[math.radians(a) for a in rot])
    return _fin(bpy.context.object, m, 0)


def ball(c, r, m, s=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=32, ring_count=16, location=c)
    o = bpy.context.object
    o.scale = s
    return _fin(o, m, 0)


WOOD = lambda: mat('wood', '#9a6a3c', 0.7, noise=0.35)
DARK = lambda: mat('iron', '#2e3236', 0.4, 0.8)
STONE = lambda: mat('stone', '#a7a093', 0.85, noise=0.3)
GREEN = lambda: mat('green', '#3f7a4a', 0.5)


def bench():
    for y in (-0.12, 0.0, 0.12):
        box((0, y, 0.45), (1.6, 0.1, 0.05), WOOD(), 0.015)
    for z in (0.7, 0.85):
        box((0, 0.2, z), (1.6, 0.05, 0.1), WOOD(), 0.015, rot=(-12, 0, 0))
    for x in (-0.7, 0.7):
        box((x, 0.0, 0.22), (0.06, 0.38, 0.44), DARK(), 0.01)
        box((x, 0.2, 0.65), (0.06, 0.05, 0.45), DARK(), 0.01, rot=(-12, 0, 0))
        box((x, -0.02, 0.6), (0.06, 0.34, 0.05), DARK(), 0.01)


def lamp():
    cyl((0, 0, 0.12), 0.16, 0.24, DARK(), r2=0.1)
    cyl((0, 0, 1.4), 0.045, 2.6, DARK())
    for a in (0, 180):
        box((0.22 * math.cos(math.radians(a)), 0, 2.55), (0.44, 0.04, 0.04), DARK(), 0)
    for x in (-0.42, 0.42):
        cyl((x, 0, 2.38), 0.12, 0.3, mat('glow', '#ffe3a0', 0.3, emit=3.0), 6)
        cyl((x, 0, 2.58), 0.15, 0.1, DARK(), 6, r2=0.03)
    ball((0, 0, 2.74), 0.07, DARK())


def kiosk():
    box((0, 0, 0.55), (1.4, 1.0, 1.1), mat('cart', '#f4efe4', 0.5), 0.06)
    box((0, -0.51, 0.55), (1.2, 0.04, 0.8), mat('stripe', '#ef7a8a', 0.5), 0.02)
    box((0, -0.55, 1.13), (1.5, 0.3, 0.08), WOOD(), 0.02)
    for x, c in ((-0.45, '#ffd1dc'), (-0.15, '#fff2b3'), (0.15, '#c8f0d0'), (0.45, '#8a5a3c')):
        cyl((x, -0.55, 1.22), 0.08, 0.1, mat('cone', '#d9a35b', 0.6), 16, r2=0.02, rot=(180, 0, 0))
        ball((x, -0.55, 1.33), 0.085, mat('scoop' + c, c, 0.5))
    for x in (-0.55, 0.55):
        cyl((x, -0.3, -0.0), 0.18, 0.08, DARK(), 20, rot=(0, 90, 0)).location.z = 0.18
    cyl((0, 0.0, 1.9), 0.035, 1.6, DARK())
    for i in range(8):
        a0 = i * math.pi / 4
        verts = [(0, 0, 2.65), (1.05 * math.cos(a0), 1.05 * math.sin(a0), 2.2),
                 (1.05 * math.cos(a0 + math.pi / 4), 1.05 * math.sin(a0 + math.pi / 4), 2.2)]
        me = bpy.data.meshes.new('u')
        me.from_pydata(verts, [], [(0, 1, 2)])
        o = bpy.data.objects.new('u', me)
        bpy.context.collection.objects.link(o)
        sol = o.modifiers.new('s', 'SOLIDIFY')
        sol.thickness = 0.03
        o.data.materials.append(mat('umb%d' % (i % 2), '#ef7a8a' if i % 2 else '#fff7ee', 0.5))


def gate():
    for x in (-1.6, 1.6):
        box((x, 0, 1.3), (0.5, 0.5, 2.6), STONE(), 0.05)
        box((x, 0, 2.66), (0.62, 0.62, 0.12), STONE(), 0.03)
        ball((x, 0, 2.86), 0.16, mat('gold', '#d9b04a', 0.3, 0.9))
    # arched sign board
    box((0, 0, 2.95), (3.5, 0.18, 0.7), GREEN(), 0.06)
    box((0, -0.1, 2.95), (3.1, 0.04, 0.48), mat('signcream', '#f6ecd2', 0.5), 0.02)
    # paw prints on the board
    paw = mat('paw', '#5b3a24', 0.5)
    for x in (-1.0, 0.0, 1.0):
        ball((x, -0.13, 2.92), 0.11, paw, (1, 0.3, 0.9))
        for dx in (-0.1, 0.0, 0.1):
            ball((x + dx, -0.13, 3.06), 0.04, paw, (1, 0.4, 1))
    # open iron gates
    for side in (-1, 1):
        for k in range(6):
            x = side * (1.3 - k * 0.2)
            cyl((x, -0.35 - k * 0.07, 1.0), 0.025, 2.0, DARK(), 8)
            ball((x, -0.35 - k * 0.07, 2.02), 0.04, mat('gold', '#d9b04a', 0.3, 0.9))
        for z in (0.2, 1.0, 1.8):
            box((side * 0.8, -0.52, z), (1.05, 0.04, 0.05), DARK(), 0, rot=(0, 0, side * 20))
    for x in (-2.3, 2.3):
        ball((x, 0.1, 0.35), 0.45, mat('hedge', '#4f8a3c', 0.8, noise=0.3), (1.1, 0.8, 0.8))


def board():
    for x in (-0.55, 0.55):
        box((x, 0, 0.75), (0.1, 0.1, 1.5), WOOD(), 0.015)
    box((0, 0, 1.25), (1.4, 0.08, 0.85), WOOD(), 0.02)
    box((0, -0.05, 1.25), (1.24, 0.03, 0.7), mat('map', '#e9f1d8', 0.6), 0.01)
    for (x, z, r, c) in ((-0.35, 1.38, 0.12, '#7fb3d5'), (0.1, 1.2, 0.18, '#e2c46a'),
                         (0.38, 1.4, 0.1, '#9acb72'), (-0.2, 1.08, 0.09, '#b9ae9f')):
        cyl((x, -0.07, z), r, 0.02, mat('blob' + c, c, 0.6), 24, rot=(90, 0, 0))
    box((0, 0.0, 1.73), (1.55, 0.3, 0.07), mat('roofb', '#6b4a2e', 0.7), 0.02, rot=(-10, 0, 0))


def rocks():
    for (x, y, s) in ((0, 0, 0.6), (0.6, -0.1, 0.4), (-0.5, 0.15, 0.45), (0.25, 0.35, 0.35)):
        o = ball((x, y, s * 0.45), s, STONE(), (1.2, 1.0, 0.75))
        mod = o.modifiers.new('d', 'DISPLACE')
        tex = bpy.data.textures.new('t%s' % x, 'VORONOI')
        tex.noise_scale = 0.4
        mod.texture = tex
        mod.strength = 0.12
    for (x, y) in ((-0.8, -0.2), (0.85, 0.2)):
        for k in range(5):
            a = k * 1.25
            cyl((x + 0.05 * math.cos(a), y + 0.05 * math.sin(a), 0.2), 0.02, 0.4, mat('reed', '#7aa850', 0.7), 6,
                rot=(12 * math.sin(a), 12 * math.cos(a), 0))


PROPS = {'bench': bench, 'lamp': lamp, 'kiosk': kiosk, 'gate': gate, 'board': board, 'rocks': rocks}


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
    bg.inputs['Color'].default_value = (0.7, 0.78, 0.9, 1)
    bg.inputs['Strength'].default_value = 1.0


def frame_and_light():
    objs = [o for o in bpy.data.objects if o.type == 'MESH']
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    centre = (lo + hi) / 2
    cam = bpy.data.cameras.new('cam')
    cam.type = 'ORTHO'
    cam.ortho_scale = max(hi.x - lo.x, hi.z - lo.z, hi.y - lo.y) * 1.35
    co = bpy.data.objects.new('cam', cam)
    bpy.context.collection.objects.link(co)
    d = Vector((-0.55, -1.0, 0.5)).normalized()
    co.location = centre + d * 40
    co.rotation_euler = (centre - co.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = co
    sun = bpy.data.lights.new('sun', 'SUN')
    sun.energy = 4.2
    sun.angle = math.radians(10)
    sun.color = (1.0, 0.95, 0.86)
    so = bpy.data.objects.new('sun', sun)
    bpy.context.collection.objects.link(so)
    so.rotation_euler = (math.radians(48), math.radians(12), math.radians(-40))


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
