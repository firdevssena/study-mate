"""The space station world's objects, modelled and rendered in Blender.

    Blender -b -P tool/make_space.py -- <out-dir> [name ...]

Hard sunlight from one side and almost no fill, as in orbit. Pictures are
packed into assets/worlds/space_station by tool/pack_space.py.
"""

import math
import os
import random
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(__file__))
import make_town as T  # noqa: E402  (material and shape helpers)

OUT = T.OUT
ONLY = T.ONLY
plain, box, cyl, sphere, lin = T.plain, T.box, T.cyl, T.sphere, T.lin


def panel_cells(name='cells'):
    """Solar panel: dark blue cells on a silver grid."""
    if name in T._mats:
        return T._mats[name]
    m, nt, bsdf = T._new(name)
    br = nt.nodes.new('ShaderNodeTexBrick')
    br.inputs['Color1'].default_value = lin('#2a4fae')
    br.inputs['Color2'].default_value = lin('#3561c4')
    br.inputs['Mortar'].default_value = lin('#c9ccd2')
    br.inputs['Scale'].default_value = 3.0
    br.inputs['Mortar Size'].default_value = 0.012
    br.inputs['Brick Width'].default_value = 0.5
    br.inputs['Row Height'].default_value = 0.5
    br.offset = 0.0
    tc = nt.nodes.new('ShaderNodeTexCoord')
    sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    nt.links.new(tc.outputs['Object'], sep.inputs[0])
    comb = nt.nodes.new('ShaderNodeCombineXYZ')
    nt.links.new(sep.outputs[0], comb.inputs[0])
    nt.links.new(sep.outputs[2], comb.inputs[1])
    nt.links.new(comb.outputs[0], br.inputs['Vector'])
    nt.links.new(br.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Metallic'].default_value = 0.6
    bsdf.inputs['Roughness'].default_value = 0.25
    T._mats[name] = m
    return m


def foil(name='foil'):
    """Crinkled gold insulation."""
    if name in T._mats:
        return T._mats[name]
    m, nt, bsdf = T._new(name)
    n = nt.nodes.new('ShaderNodeTexNoise')
    n.inputs['Scale'].default_value = 12
    n.inputs['Detail'].default_value = 10
    bsdf.inputs['Base Color'].default_value = lin('#d9a53a')
    bsdf.inputs['Metallic'].default_value = 1.0
    bsdf.inputs['Roughness'].default_value = 0.3
    T._bump(nt, bsdf, n.outputs['Fac'], 0.7)
    T._mats[name] = m
    return m


def planet_mat(name, c1, c2, scale=3.0, bump=0.4, bands=False, cap=None):
    if name in T._mats:
        return T._mats[name]
    m, nt, bsdf = T._new(name)
    tc = nt.nodes.new('ShaderNodeTexCoord')
    if bands:
        tex = nt.nodes.new('ShaderNodeTexWave')
        tex.bands_direction = 'Z'
        tex.inputs['Scale'].default_value = scale
        tex.inputs['Distortion'].default_value = 3
        tex.inputs['Detail'].default_value = 4
        fac = tex.outputs['Fac']
    else:
        tex = nt.nodes.new('ShaderNodeTexNoise')
        tex.inputs['Scale'].default_value = scale
        tex.inputs['Detail'].default_value = 12
        tex.inputs['Roughness'].default_value = 0.6
        fac = tex.outputs['Fac']
    nt.links.new(tc.outputs['Object'], tex.inputs['Vector'])
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].color = lin(c1)
    ramp.color_ramp.elements[1].color = lin(c2)
    if not bands:
        ramp.color_ramp.elements[0].position = 0.35
        ramp.color_ramp.elements[1].position = 0.65
    nt.links.new(fac, ramp.inputs['Fac'])
    col = ramp.outputs['Color']
    if cap:
        # white polar caps
        sep = nt.nodes.new('ShaderNodeSeparateXYZ')
        nt.links.new(tc.outputs['Object'], sep.inputs[0])
        ab = nt.nodes.new('ShaderNodeMath')
        ab.operation = 'ABSOLUTE'
        nt.links.new(sep.outputs[2], ab.inputs[0])
        gt = nt.nodes.new('ShaderNodeMath')
        gt.operation = 'GREATER_THAN'
        gt.inputs[1].default_value = cap
        nt.links.new(ab.outputs[0], gt.inputs[0])
        mix = nt.nodes.new('ShaderNodeMix')
        mix.data_type = 'RGBA'
        nt.links.new(gt.outputs[0], mix.inputs[0])
        nt.links.new(col, mix.inputs[6])
        mix.inputs[7].default_value = lin('#f4f1ec')
        col = mix.outputs[2]
    nt.links.new(col, bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.9
    if bump:
        vor = nt.nodes.new('ShaderNodeTexVoronoi')
        vor.inputs['Scale'].default_value = scale * 2.5
        nt.links.new(tc.outputs['Object'], vor.inputs['Vector'])
        add = nt.nodes.new('ShaderNodeMath')
        add.operation = 'ADD'
        nt.links.new(vor.outputs['Distance'], add.inputs[0])
        nt.links.new(fac, add.inputs[1])
        T._bump(nt, bsdf, add.outputs[0], bump)
    T._mats[name] = m
    return m


def ball(r, mat, seg=96):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=seg, ring_count=seg // 2, location=(0, 0, 0))
    o = bpy.context.object
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def tube(a, b, r, mat, n=32):
    a, b = Vector(a), Vector(b)
    d = b - a
    bpy.ops.mesh.primitive_cylinder_add(vertices=n, radius=r, depth=d.length, location=(a + b) / 2)
    o = bpy.context.object
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = len(p.vertices) == 4
    return o


# ------------------------------------------------------------- objects


def module():
    hull = plain('hull', '#e9e9e4', 0.45)
    band = plain('band', '#b9bcc2', 0.35, 0.8)
    win = plain('window', '#9fd8ff', 0.1, emit=1.2)
    # three pressurised modules along x, a node in the middle
    for (x0, x1, r) in [(-4.2, -1.0, 0.9), (1.0, 4.4, 0.85)]:
        tube((x0, 0, 0), (x1, 0, 0), r, hull)
        for k in range(4):
            x = x0 + (x1 - x0) * (k + 0.5) / 4
            tube((x - 0.06, 0, 0), (x + 0.06, 0, 0), r + 0.04, band)
        for k in range(3):
            x = x0 + 0.6 + k * 0.9
            sphere((x, -r + 0.02, 0.25), 0.13, win, (1, 0.4, 1))
    sphere((0, 0, 0), 1.15, hull)
    tube((0, 0, 0), (0, 0, 2.0), 0.6, hull)
    tube((0, 0, 2.0), (0, 0, 2.25), 0.45, band)
    sphere((0, -1.1, 0.0), 0.3, win, (1, 0.3, 1))
    # truss and the big solar wings
    truss = plain('truss', '#9a9ea6', 0.4, 0.9)
    tube((0, 0, -1.1), (0, 0, -2.2), 0.18, truss, 12)
    tube((-6.5, 0, -2.2), (6.5, 0, -2.2), 0.22, truss, 12)
    for sx in (-1, 1):
        for x in (4.0, 6.0):
            for sz in (-1, 1):
                p = box((sx * x, 0, -2.2 + sz * 2.4), (1.6, 0.06, 4.0), panel_cells(), 0.01)
                p.rotation_euler.x = math.radians(18)
            tube((sx * x, 0, -4.6), (sx * x, 0, 0.2), 0.05, truss, 8)
    # radiators
    for sx in (-1, 1):
        box((sx * 2.4, 0.1, -3.4), (1.2, 0.04, 1.6), plain('radiator', '#f2f2ef', 0.3), 0.01)
    # docked capsule on top
    cyl((0, 0, 2.25), 0.5, 0.9, plain('capsule', '#d9d9d4', 0.4, 0.3), 32, r2=0.25)
    foil_box = box((-4.6, 0, 0), (0.5, 1.2, 1.2), foil(), 0.05)
    return foil_box


def rocket():
    white = plain('rocketwhite', '#f1f1ee', 0.4)
    black = plain('rocketblack', '#22252a', 0.4)
    red = plain('rocketred', '#d7322d', 0.4)
    metal = plain('nozzle', '#8d9097', 0.3, 1.0)
    cyl((0, 0, 0.6), 0.75, 7.0, white, 64)
    for z in (2.0, 4.6):
        cyl((0, 0, z), 0.76, 0.45, black, 64)
    # nose cone
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.75, segments=64, ring_count=32, location=(0, 0, 7.6))
    o = bpy.context.object
    o.scale = (1, 1, 2.2)
    o.data.materials.append(red)
    for p in o.data.polygons:
        p.use_smooth = True
    cyl((0, 0, 9.1), 0.04, 0.8, metal, 8)
    # window and flag stripe
    sphere((0, -0.72, 5.8), 0.24, plain('porthole', '#9fd8ff', 0.1, emit=0.8), (1, 0.4, 1))
    bpy.ops.mesh.primitive_torus_add(major_radius=0.25, minor_radius=0.05, location=(0, -0.74, 5.8), rotation=(math.pi / 2, 0, 0))
    bpy.context.object.data.materials.append(metal)
    # fins
    for k in range(4):
        a = k * math.pi / 2 + math.pi / 4
        v = [(0.7, 0, 0.4), (1.7, 0, -0.1), (1.6, 0, 0.6), (0.7, 0, 2.2)]
        me = bpy.data.meshes.new('fin')
        me.from_pydata(v, [], [(0, 1, 2, 3)])
        f = bpy.data.objects.new('fin', me)
        bpy.context.collection.objects.link(f)
        f.rotation_euler.z = a
        f.modifiers.new('t', 'SOLIDIFY').thickness = 0.1
        f.data.materials.append(red)
    # engines
    cyl((0, 0, -0.2), 0.45, 0.8, metal, 32, r2=0.6)
    for k in range(3):
        a = k * math.tau / 3
        cyl((math.cos(a) * 0.45, math.sin(a) * 0.45, -0.35), 0.18, 0.5, metal, 20, r2=0.26)
    # launch clamp ring
    bpy.ops.mesh.primitive_torus_add(major_radius=0.8, minor_radius=0.06, location=(0, 0, 0.6))
    bpy.context.object.data.materials.append(black)


def moon():
    ball(3.0, planet_mat('moonrock', '#6f6d6a', '#c9c6c0', scale=2.2, bump=1.2))
    o = bpy.context.object
    tex = bpy.data.textures.new('craters', 'VORONOI')
    tex.noise_scale = 0.9
    dp = o.modifiers.new('d', 'DISPLACE')
    dp.texture = tex
    dp.strength = 0.12


def mars():
    ball(3.0, planet_mat('marsrock', '#8e3b1f', '#d9774a', scale=1.8, bump=0.6, cap=2.75))


def saturn():
    ball(2.4, planet_mat('saturnbands', '#c9a46b', '#f2dcae', scale=2.6, bump=0, bands=True))
    o = bpy.context.object
    o.scale.z = 0.92
    # rings: a flat annulus with stripes
    bpy.ops.mesh.primitive_circle_add(vertices=128, radius=4.6, fill_type='NOTHING')
    outer = bpy.context.object
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.extrude_region_shrink_fatten(TRANSFORM_OT_shrink_fatten={'value': 1.6})
    bpy.ops.object.mode_set(mode='OBJECT')
    ring = planet_mat('ringbands', '#8f7a5a', '#e8d6b0', scale=9.0, bump=0, bands=True)
    # stripes must run around the ring: use distance from centre
    nt = ring.node_tree
    wave = [n for n in nt.nodes if n.type == 'TEX_WAVE'][0]
    wave.wave_type = 'RINGS'
    wave.rings_direction = 'SPHERICAL'
    outer.data.materials.append(ring)
    for e in [o, outer]:
        e.rotation_euler = (math.radians(14), math.radians(-16), 0)
    outer.modifiers.new('t', 'SOLIDIFY').thickness = 0.03


def astronaut():
    suit = plain('suit', '#f2f2ee', 0.6)
    grey = plain('suitgrey', '#a7abb2', 0.5)
    visor = plain('visor', '#d9a53a', 0.05, 1.0)
    # torso, pack, helmet
    box((0, 0, 1.4), (0.9, 0.6, 1.0), suit, 0.25)
    box((0, 0.45, 1.5), (0.8, 0.4, 1.1), grey, 0.12)
    sphere((0, 0, 2.25), 0.5, suit)
    sphere((0, -0.3, 2.27), 0.36, visor, (1, 0.7, 0.9))
    box((0, -0.32, 1.5), (0.45, 0.08, 0.35), plain('chestpanel', '#2e6fb8', 0.5), 0.03)
    for k, c in enumerate(['#d7322d', '#f2b632', '#29bf12']):
        sphere((-0.12 + k * 0.12, -0.37, 1.52), 0.04, plain('btn%d' % k, c, 0.3, emit=0.5))
    # arms: one waving
    T_ = __import__('make_town_decos') if False else None  # noqa
    tube((-0.5, 0, 1.75), (-0.95, -0.05, 1.15), 0.17, suit)
    sphere((-0.98, -0.05, 1.05), 0.17, grey)
    tube((0.5, 0, 1.75), (0.95, -0.05, 2.35), 0.17, suit)
    sphere((1.0, -0.05, 2.45), 0.17, grey)
    # legs, slightly bent (floating)
    tube((-0.22, 0, 0.95), (-0.32, -0.1, 0.25), 0.2, suit)
    tube((0.22, 0, 0.95), (0.4, 0.15, 0.35), 0.2, suit)
    sphere((-0.34, -0.15, 0.15), 0.22, grey, (1, 1.3, 0.8))
    sphere((0.42, 0.1, 0.25), 0.22, grey, (1, 1.3, 0.8))
    for z in (1.0, 1.85):
        box((0, 0, z), (0.95, 0.65, 0.07), grey, 0.03)


def satellite():
    box((0, 0, 0), (1.2, 1.2, 1.6), foil(), 0.06)
    truss = plain('truss', '#9a9ea6', 0.4, 0.9)
    for sx in (-1, 1):
        tube((sx * 0.6, 0, 0), (sx * 1.3, 0, 0), 0.05, truss, 8)
        box((sx * 2.6, 0, 0), (2.6, 0.05, 1.3), panel_cells(), 0.01)
    # dish
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.8, segments=48, ring_count=24, location=(0, 0, 1.4))
    d = bpy.context.object
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='DESELECT')
    bpy.ops.object.mode_set(mode='OBJECT')
    for v in d.data.vertices:
        v.select = v.co.z > -0.45
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.delete(type='VERT')
    bpy.ops.object.mode_set(mode='OBJECT')
    d.location.z = 1.25
    d.rotation_euler.x = math.radians(150)
    d.modifiers.new('t', 'SOLIDIFY').thickness = 0.04
    d.data.materials.append(plain('dish', '#f2f2ee', 0.3))
    for p in d.data.polygons:
        p.use_smooth = True
    tube((0, 0, 0.8), (0, -0.2, 1.6), 0.04, truss, 8)


def asteroid(seed):
    def make():
        rnd = random.Random(seed)
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=5, radius=1.0)
        o = bpy.context.object
        o.scale = (1.0 + rnd.uniform(0, 0.4), 1.0, 0.8 + rnd.uniform(0, 0.3))
        for i, (kind, sc, st) in enumerate([('CLOUDS', 0.7, 0.35), ('VORONOI', 0.35, 0.12)]):
            tex = bpy.data.textures.new('ast%d%d' % (seed, i), kind)
            tex.noise_scale = sc
            dp = o.modifiers.new('d%d' % i, 'DISPLACE')
            dp.texture = tex
            dp.strength = st
            dp.texture_coords = 'OBJECT'
        o.rotation_euler = (rnd.uniform(0, 3), rnd.uniform(0, 3), rnd.uniform(0, 3))
        o.data.materials.append(planet_mat('astrock%d' % seed, ['#4e4740', '#5a524b', '#463f39'][seed % 3], '#8c8378', scale=4, bump=0.8))
        for p in o.data.polygons:
            p.use_smooth = True
    return make


def jupiter():
    o = ball(3.0, planet_mat('jupiterbands', '#9a6a45', '#efdcc0', scale=0.9, bump=0, bands=True))
    o.scale.z = 0.94
    # the Great Red Spot
    sphere((1.2, -2.55, -0.9), 0.55, plain('redspot', '#b4553a', 0.8), (1.6, 0.35, 0.9))


def earth():
    o = ball(3.0, planet_mat('earthland', '#1d4f9c', '#3f8f3a', scale=1.6, bump=0.15, cap=2.88))
    m = o.data.materials[0]
    nt = m.node_tree
    ramp = [n for n in nt.nodes if n.type == 'VALTORGB'][0]
    ramp.color_ramp.elements[0].position = 0.52
    ramp.color_ramp.elements[1].position = 0.56
    # thin clouds and a blue atmosphere shell
    clouds = T._new('clouds')
    cm, cnt, cb = clouds
    n = cnt.nodes.new('ShaderNodeTexNoise')
    n.inputs['Scale'].default_value = 3.5
    n.inputs['Detail'].default_value = 10
    r = cnt.nodes.new('ShaderNodeValToRGB')
    r.color_ramp.elements[0].position = 0.55
    r.color_ramp.elements[1].position = 0.7
    cnt.links.new(n.outputs['Fac'], r.inputs['Fac'])
    cb.inputs['Base Color'].default_value = (1, 1, 1, 1)
    cnt.links.new(r.outputs['Color'], cb.inputs['Alpha'])
    try:
        cm.surface_render_method = 'BLENDED'
    except AttributeError:
        pass
    ball(3.05, cm)


def neptune():
    ball(2.6, planet_mat('neptuneblue', '#1f3fa8', '#5b8ef0', scale=1.2, bump=0))


def telescope():
    silver = plain('tube', '#c9ccd2', 0.25, 0.9)
    tube((0, 0, -2.6), (0, 0, 2.4), 1.0, foil('tfoil'))
    tube((0, 0, 2.4), (0, 0, 3.6), 1.05, silver)
    cyl((0, 0, 3.6), 1.05, 0.05, plain('aperture', '#111318', 0.4), 48)
    for k in range(4):
        z = -2.4 + k * 1.5
        tube((0, 0, z - 0.05), (0, 0, z + 0.05), 1.04, silver)
    for sx in (-1, 1):
        tube((sx * 1.0, 0, 0), (sx * 1.5, 0, 0), 0.06, silver, 8)
        box((sx * 2.6, 0, 0.2), (2.2, 0.05, 4.6), panel_cells(), 0.01)
    box((0, -1.05, 1.4), (0.8, 0.1, 1.4), plain('door', '#e9e9e4', 0.4), 0.03)


def shuttle():
    white = plain('orb', '#f1f1ee', 0.45)
    black = plain('tiles', '#1f2125', 0.6)
    # fuselage along z, nose up
    tube((0, 0, -2.6), (0, 0, 3.0), 0.9, white)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.9, segments=48, ring_count=24, location=(0, 0, 3.0))
    o = bpy.context.object
    o.scale = (1, 1, 1.6)
    o.data.materials.append(black)
    sphere((0, -0.72, 3.4), 0.42, plain('cockpit', '#2a3442', 0.1, 0.5), (1.1, 0.4, 0.5))
    # delta wings
    me = bpy.data.meshes.new('wing')
    me.from_pydata([(-3.4, 0, -2.6), (3.4, 0, -2.6), (0.9, 0, 1.6), (-0.9, 0, 1.6)], [], [(0, 1, 2, 3)])
    w = bpy.data.objects.new('wing', me)
    bpy.context.collection.objects.link(w)
    w.modifiers.new('t', 'SOLIDIFY').thickness = 0.25
    w.data.materials.append(white)
    # tail fin and engines
    me = bpy.data.meshes.new('tail')
    me.from_pydata([(0, 0.4, -2.6), (0, 2.6, -2.9), (0, 2.4, -1.8), (0, 0.4, -0.6)], [], [(0, 1, 2, 3)])
    t = bpy.data.objects.new('tail', me)
    bpy.context.collection.objects.link(t)
    t.modifiers.new('t', 'SOLIDIFY').thickness = 0.18
    t.data.materials.append(white)
    metal = plain('bell', '#8d9097', 0.3, 1.0)
    for x, y in [(0, 0.35), (-0.4, -0.25), (0.4, -0.25)]:
        cyl((x, y, -3.2), 0.18, 0.6, metal, 24, r2=0.32)
    flame = plain('flame', '#ffb347', 0.5, emit=6)
    for x, y in [(0, 0.35), (-0.4, -0.25), (0.4, -0.25)]:
        cyl((x, y, -4.2), 0.3, 1.0, flame, 24, r2=0.05)


def probe():
    gold = foil('pfoil')
    box((0, 0, 0), (1.0, 1.0, 0.5), gold, 0.04)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=2.0, segments=64, ring_count=32, location=(0, 0, 0))
    d = bpy.context.object
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='DESELECT')
    bpy.ops.object.mode_set(mode='OBJECT')
    for v in d.data.vertices:
        v.select = v.co.z < 1.2
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.delete(type='VERT')
    bpy.ops.object.mode_set(mode='OBJECT')
    d.location.z = -1.1
    d.modifiers.new('t', 'SOLIDIFY').thickness = 0.05
    d.data.materials.append(plain('pdish', '#f4f4f0', 0.3))
    for p in d.data.polygons:
        p.use_smooth = True
    rod = plain('boom', '#9a9ea6', 0.4, 0.9)
    tube((0, 0, 0), (3.5, 0, -0.3), 0.05, rod, 8)
    tube((0, 0, 0), (-2.4, 0, -0.5), 0.05, rod, 8)
    cyl((-2.4, 0, -0.9), 0.3, 0.8, plain('rtg', '#5a5e66', 0.5, 0.8), 16)
    sphere((3.5, 0, -0.3), 0.15, rod)
    tube((0, 0, 0.9), (0, 0, 1.6), 0.03, rod, 8)


def lander():
    gold = foil('lfoil')
    grey = plain('ascent', '#c9ccd2', 0.4, 0.7)
    box((0, 0, 0.9), (2.2, 2.2, 1.2), gold, 0.05)
    box((0, 0, 2.1), (1.7, 1.5, 1.2), grey, 0.2)
    sphere((0, -0.75, 2.3), 0.3, plain('lwin', '#1d2430', 0.1, 0.6), (1, 0.4, 1.3))
    leg = plain('leg', '#9a9ea6', 0.4, 0.9)
    for sx, sy in [(-1, -1), (1, -1), (-1, 1), (1, 1)]:
        tube((sx * 1.0, sy * 1.0, 0.6), (sx * 1.9, sy * 1.9, -0.6), 0.07, leg, 10)
        cyl((sx * 1.9, sy * 1.9, -0.66), 0.35, 0.08, leg, 24)
    tube((0, 0, 2.7), (0.6, 0, 3.4), 0.03, leg, 8)
    cyl((0, 0, 0.0), 0.45, 0.6, plain('lbell', '#6f7278', 0.3, 1.0), 24, r2=0.25)


def black_hole():
    ball(1.6, plain('horizon', '#000000', 1.0))
    # glowing accretion disc, hot inside, cooling outwards
    bpy.ops.mesh.primitive_circle_add(vertices=160, radius=5.2, fill_type='NOTHING')
    disc = bpy.context.object
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.extrude_region_shrink_fatten(TRANSFORM_OT_shrink_fatten={'value': 3.2})
    bpy.ops.object.mode_set(mode='OBJECT')
    m, nt, bsdf = T._new('accretion')
    tc = nt.nodes.new('ShaderNodeTexCoord')
    grad = nt.nodes.new('ShaderNodeTexGradient')
    grad.gradient_type = 'SPHERICAL'
    mp = nt.nodes.new('ShaderNodeMapping')
    mp.inputs['Scale'].default_value = (0.19, 0.19, 0.19)
    nt.links.new(tc.outputs['Object'], mp.inputs[0])
    nt.links.new(mp.outputs[0], grad.inputs[0])
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].color = lin('#c43a00')
    ramp.color_ramp.elements[1].color = lin('#fff2c0')
    ramp.color_ramp.elements[1].position = 0.75
    nt.links.new(grad.outputs['Fac'], ramp.inputs['Fac'])
    wave = nt.nodes.new('ShaderNodeTexWave')
    wave.wave_type = 'RINGS'
    wave.rings_direction = 'SPHERICAL'
    wave.inputs['Scale'].default_value = 2.5
    wave.inputs['Distortion'].default_value = 6
    nt.links.new(tc.outputs['Object'], wave.inputs['Vector'])
    mul = nt.nodes.new('ShaderNodeMix')
    mul.data_type = 'RGBA'
    mul.blend_type = 'MULTIPLY'
    mul.inputs[0].default_value = 0.45
    nt.links.new(ramp.outputs['Color'], mul.inputs[6])
    nt.links.new(wave.outputs['Color'], mul.inputs[7])
    nt.links.new(ramp.outputs['Color'], bsdf.inputs['Emission Color'])
    bsdf.inputs['Emission Strength'].default_value = 4.0
    bsdf.inputs['Base Color'].default_value = (0, 0, 0, 1)
    disc.data.materials.append(m)
    disc.rotation_euler = (math.radians(14), 0, math.radians(-8))
    # photon ring
    bpy.ops.mesh.primitive_torus_add(major_radius=1.75, minor_radius=0.06, location=(0, 0, 0), rotation=(math.radians(90), 0, 0))
    bpy.context.object.data.materials.append(plain('photon', '#ffe7a8', 0.5, emit=8))


THINGS = {
    'jupiter': jupiter, 'earth': earth, 'neptune': neptune, 'telescope': telescope,
    'shuttle': shuttle, 'probe': probe, 'lander': lander, 'black_hole': black_hole,
    'module': module, 'rocket': rocket, 'moon': moon, 'mars': mars, 'saturn': saturn,
    'astronaut': astronaut, 'satellite': satellite,
    'asteroid_1': asteroid(1), 'asteroid_2': asteroid(2), 'asteroid_3': asteroid(3),
}


def stage():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = 'BLENDER_EEVEE_NEXT'
    sc.eevee.taa_render_samples = 64
    sc.render.film_transparent = True
    sc.render.resolution_x = sc.render.resolution_y = 900
    sc.view_settings.view_transform = 'AgX'
    sc.view_settings.look = 'AgX - Medium High Contrast'
    w = bpy.data.worlds.new('w')
    w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (0.25, 0.3, 0.55, 1)
    w.node_tree.nodes['Background'].inputs['Strength'].default_value = 0.25
    sc.world = w


def camera_and_light(name, view=None):
    objs = [o for o in bpy.data.objects if o.type in ('MESH', 'CURVE')]
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    centre = sum(pts, Vector()) / len(pts)
    planet = name in ('moon', 'mars', 'saturn', 'jupiter', 'earth', 'neptune', 'black_hole')
    d = Vector(view).normalized() if view else Vector((0.0, -1.0, 0.0)) if planet else Vector((0.45, -1.0, 0.35)).normalized()
    cam_data = bpy.data.cameras.new('cam')
    cam_data.type = 'ORTHO'
    cam = bpy.data.objects.new('cam', cam_data)
    bpy.context.scene.collection.objects.link(cam)
    cam.location = centre + d * 60
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam
    bpy.context.view_layer.update()
    inv = cam.matrix_world.inverted()
    xs, ys = [], []
    for p in pts:
        q = inv @ p
        xs.append(q.x)
        ys.append(q.y)
    cam_data.ortho_scale = max(max(xs) - min(xs), max(ys) - min(ys)) * (1.22 if planet else 1.08)
    cam_data.shift_x = (max(xs) + min(xs)) / 2 / cam_data.ortho_scale
    cam_data.shift_y = (max(ys) + min(ys)) / 2 / cam_data.ortho_scale
    cam_data.clip_end = 300
    sun = bpy.data.lights.new('sun', 'SUN')
    sun.energy = 5.5
    sun.angle = math.radians(1)
    so = bpy.data.objects.new('sun', sun)
    # light from the upper left, so planets show a terminator
    so.rotation_euler = Vector((0.75, -0.35, 0.55)).to_track_quat('Z', 'Y').to_euler()
    bpy.context.scene.collection.objects.link(so)
    rim = bpy.data.lights.new('rim', 'SUN')
    rim.energy = 0.6
    rim.color = (0.6, 0.75, 1.0)
    ro = bpy.data.objects.new('rim', rim)
    ro.rotation_euler = Vector((-0.8, 0.5, -0.2)).to_track_quat('Z', 'Y').to_euler()
    bpy.context.scene.collection.objects.link(ro)


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, build in THINGS.items():
        if ONLY and name not in ONLY:
            continue
        stage()
        T._mats.clear()
        build()
        camera_and_light(name)
        bpy.context.scene.render.filepath = os.path.join(OUT, f'{name}.png')
        bpy.ops.render.render(write_still=True)
        print('thing', name)


if __name__ == '__main__':
    main()
