"""The aquarium's bottom dwellers and big swimmers, modelled in Blender.

    Blender -b -P tool/make_sea.py -- <out-dir> [name ...]

Seen from the side and a little above, heads to the left (-x), like the
fish from tool/make_creatures.py. Packed by tool/pack_sea.py.
"""

import math
import os
import random
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(__file__))
import make_town as T  # noqa: E402
import make_space as S  # noqa: E402

plain, lin, tube = T.plain, T.lin, S.tube


def blob(c, r, mat, scale=(1, 1, 1), rot=(0, 0, 0), seg=48):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=seg, ring_count=seg // 2, location=c)
    o = bpy.context.object
    o.scale = scale
    o.rotation_euler = rot
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def skin(name, c1, c2, scale=6, rough=0.45, spots=False, coat=0.3):
    """Two-tone mottled skin with a soft sheen."""
    if name in T._mats:
        return T._mats[name]
    m, nt, bsdf = T._new(name)
    if spots:
        tex = nt.nodes.new('ShaderNodeTexVoronoi')
        tex.inputs['Scale'].default_value = scale
        fac = tex.outputs['Distance']
    else:
        tex = nt.nodes.new('ShaderNodeTexNoise')
        tex.inputs['Scale'].default_value = scale
        tex.inputs['Detail'].default_value = 6
        fac = tex.outputs['Fac']
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].color = lin(c1)
    ramp.color_ramp.elements[1].color = lin(c2)
    ramp.color_ramp.elements[0].position = 0.3
    ramp.color_ramp.elements[1].position = 0.7
    nt.links.new(fac, ramp.inputs['Fac'])
    nt.links.new(ramp.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Coat Weight'].default_value = coat
    T._bump(nt, bsdf, fac, 0.15)
    T._mats[name] = m
    return m


def belly(name, top, bottom, rough=0.35):
    """Countershading: dark back, pale belly (object z)."""
    if name in T._mats:
        return T._mats[name]
    m, nt, bsdf = T._new(name)
    tc = nt.nodes.new('ShaderNodeTexCoord')
    sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    nt.links.new(tc.outputs['Object'], sep.inputs[0])
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].color = lin(bottom)
    ramp.color_ramp.elements[1].color = lin(top)
    ramp.color_ramp.elements[0].position = 0.35
    ramp.color_ramp.elements[1].position = 0.6
    mp = nt.nodes.new('ShaderNodeMapRange')
    mp.inputs['From Min'].default_value = -1
    nt.links.new(sep.outputs[2], mp.inputs['Value'])
    nt.links.new(mp.outputs[0], ramp.inputs['Fac'])
    nt.links.new(ramp.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Coat Weight'].default_value = 0.5
    T._mats[name] = m
    return m


def eye(c, r, look=(-1, -0.6, 0.1)):
    blob(c, r, plain('eyewhite', '#f4f1e8', 0.2), seg=24)
    d = Vector(look).normalized()
    blob(tuple(Vector(c) + d * r * 0.62), r * 0.58, plain('pupil', '#0d0d10', 0.05, coat=1.0), seg=24)
    blob(tuple(Vector(c) + d * r * 0.95 + Vector((0.1, 0, 0.35)) * r), r * 0.14,
         plain('glint', '#ffffff', 0.1, emit=2.0), seg=12)


def fin(pts, mat, thick=0.03):
    me = bpy.data.meshes.new('fin')
    me.from_pydata(pts, [], [tuple(range(len(pts)))])
    o = bpy.data.objects.new('fin', me)
    bpy.context.collection.objects.link(o)
    o.modifiers.new('t', 'SOLIDIFY').thickness = thick
    o.modifiers.new('s', 'SUBSURF').levels = 2
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def curve_tube(points, r0, r1, mat, res=12):
    """A tapering tube along a smooth path (tentacles, legs, coral)."""
    cu = bpy.data.curves.new('c', 'CURVE')
    cu.dimensions = '3D'
    cu.bevel_depth = 1.0
    cu.bevel_resolution = 4
    cu.use_fill_caps = True
    sp = cu.splines.new('NURBS')
    sp.points.add(len(points) - 1)
    for i, p in enumerate(points):
        t = i / (len(points) - 1)
        sp.points[i].co = (*p, 1)
        sp.points[i].radius = r0 + (r1 - r0) * t
    sp.use_endpoint_u = True
    sp.order_u = 3
    sp.resolution_u = res
    o = bpy.data.objects.new('c', cu)
    bpy.context.collection.objects.link(o)
    o.data.materials.append(mat)
    return o


# ------------------------------------------------------------- creatures


def coral():
    """Branching staghorn coral on a rock, with a pink fan behind."""
    rnd = random.Random(4)
    rock = blob((0, 0, 0.2), 1.0, skin('reefrock', '#6d6458', '#a49a88', 5, 0.9, coat=0), (1.4, 1.0, 0.45))
    tex = bpy.data.textures.new('rk', 'CLOUDS')
    tex.noise_scale = 0.4
    rock.modifiers.new('d', 'DISPLACE').texture = tex
    rock.modifiers['d'].strength = 0.25
    orange = skin('coralor', '#e8673c', '#ffa36b', 14, 0.6, spots=True)

    def branch(p, d, r, depth):
        if depth == 0 or r < 0.04:
            return
        n = Vector(p) + d * (0.7 + rnd.uniform(0, 0.3))
        mid = (Vector(p) + n) / 2 + Vector((rnd.uniform(-.1, .1), rnd.uniform(-.1, .1), 0))
        curve_tube([tuple(p), tuple(mid), tuple(n)], r, r * 0.75, orange)
        blob(tuple(n), r * 0.78, orange, seg=16)
        for k in range(2):
            a = rnd.uniform(0, math.tau)
            nd = (d + Vector((math.cos(a), math.sin(a), 0)) * 0.55).normalized()
            branch(n, nd, r * 0.72, depth - 1)

    for x in (-0.5, 0.15, 0.6):
        branch((x, 0, 0.5), Vector((x * 0.3, 0, 1)).normalized(), 0.2, 3)
    # sea fan behind
    fan = skin('fan', '#b8337a', '#e86aa8', 18, 0.7, spots=True)
    pts = [(math.cos(a) * 1.3, 0.6, 0.6 + math.sin(a) * 1.6) for a in [i / 12 * math.pi for i in range(13)]]
    f = fin([(0, 0.6, 0.4)] + pts, fan, 0.02)
    f.location.x = -0.2
    # anemone tufts
    green = skin('anem', '#2f9e74', '#8be0b5', 10, 0.5)
    for k in range(9):
        a = k / 9 * math.tau
        curve_tube([(1.0, -0.2, 0.45), (1.0 + math.cos(a) * 0.15, -0.2 + math.sin(a) * 0.15, 0.7),
                    (1.0 + math.cos(a) * 0.3, -0.2 + math.sin(a) * 0.3, 0.85)], 0.05, 0.03, green)


def crab():
    red = skin('crabshell', '#c2361f', '#ee6a3a', 9, 0.4, spots=True)
    light = plain('crabbelly', '#f4c9a0', 0.5)
    blob((0, 0, 0.6), 1.0, red, (1.25, 0.95, 0.45))
    blob((0, 0, 0.45), 0.9, light, (1.15, 0.85, 0.3))
    for sx in (-1, 1):
        for k in range(3):
            x = sx * (0.3 + k * 0.35)
            curve_tube([(x, 0.2, 0.5), (x + sx * 0.7, 0.3, 0.75), (x + sx * 1.1, 0.35, 0.0)], 0.09, 0.04, red)
        # claw arm
        curve_tube([(sx * 0.9, -0.5, 0.6), (sx * 1.3, -0.95, 0.9), (sx * 1.25, -1.3, 0.95)], 0.12, 0.1, red)
        blob((sx * 1.25, -1.45, 1.0), 0.32, red, (0.8, 1.1, 0.75))
        blob((sx * 1.18, -1.8, 1.08), 0.15, red, (0.6, 1.3, 0.5), (0.3, 0, 0))
        blob((sx * 1.34, -1.78, 0.9), 0.12, red, (0.6, 1.2, 0.45), (-0.3, 0, 0))
        # eye stalks
        curve_tube([(sx * 0.25, -0.7, 0.75), (sx * 0.3, -0.8, 1.15)], 0.05, 0.05, red)
        eye((sx * 0.3, -0.82, 1.22), 0.13, (sx * 0.2, -1, 0.3))


def octopus():
    body = skin('octo', '#8a3fb0', '#c37be0', 8, 0.35, spots=True)
    sucker = plain('sucker', '#f0c7e8', 0.4)
    blob((0, 0, 2.0), 1.0, body, (1.0, 0.95, 1.2), (0, -0.25, 0))
    eye((-0.42, -0.72, 1.55), 0.22, (-0.2, -1, 0))
    eye((0.42, -0.72, 1.55), 0.22, (0.2, -1, 0))
    rnd = random.Random(2)
    for k in range(8):
        a = k / 8 * math.tau + 0.2
        cx, cy = math.cos(a), math.sin(a)
        pts = [(cx * 0.5, cy * 0.5, 1.2), (cx * 1.1, cy * 1.0, 0.6), (cx * 1.6, cy * 1.4, 0.15),
               (cx * 2.0 + rnd.uniform(-.2, .2), cy * 1.6, 0.35 + rnd.uniform(0, .4))]
        curve_tube(pts, 0.28, 0.04, body)
        if cy < 0.3:
            for t in (0.3, 0.5, 0.7):
                p = Vector(pts[1]) * (1 - t) + Vector(pts[2]) * t
                blob(tuple(p + Vector((0, -0.12, -0.05))), 0.07, sucker, seg=12)


def turtle():
    shell_m = skin('carapace', '#3c5a2a', '#8a7a3a', 7, 0.35, spots=True)
    sk = skin('turtleskin', '#6f8a5a', '#c9cf9a', 12, 0.6, spots=True)
    blob((0, 0, 0.5), 1.4, shell_m, (1.25, 1.0, 0.42))
    blob((0, 0, 0.32), 1.3, plain('plastron', '#d8c690', 0.6), (1.2, 0.95, 0.2))
    # scute ridges
    for x in (-0.7, 0, 0.7):
        blob((x, 0, 1.0), 0.42, shell_m, (1, 1, 0.35))
    blob((-2.0, -0.1, 0.55), 0.52, sk, (1.3, 0.95, 0.85))
    curve_tube([(-1.5, 0, 0.45), (-1.8, -0.05, 0.5)], 0.28, 0.3, sk)
    eye((-2.2, -0.42, 0.7), 0.11, (-0.6, -1, 0.1))
    # flippers
    fin([(-0.9, -0.9, 0.4), (-1.6, -2.3, 0.1), (-0.9, -2.0, 0.15), (-0.4, -1.0, 0.35)], sk, 0.08)
    fin([(-0.9, 0.9, 0.4), (-1.6, 2.3, 0.1), (-0.9, 2.0, 0.15), (-0.4, 1.0, 0.35)], sk, 0.08)
    fin([(1.0, -0.8, 0.35), (1.8, -1.4, 0.2), (1.4, -0.7, 0.3)], sk, 0.08)
    fin([(1.0, 0.8, 0.35), (1.8, 1.4, 0.2), (1.4, 0.7, 0.3)], sk, 0.08)


def blowfish():
    sk = skin('puffer', '#d9b860', '#f3e3a1', 9, 0.4, spots=True)
    blob((0, 0, 1.0), 1.0, belly('pufbelly', '#b89442', '#fbf4dc'), (1.05, 0.95, 0.95))
    spine = plain('spine', '#a88437', 0.5)
    for i in range(70):
        z = 1 - 2 * (i + 0.5) / 70
        r = math.sqrt(1 - z * z)
        a = i * 2.39996
        n = Vector((math.cos(a) * r, math.sin(a) * r, z))
        if n.x < -0.85:
            continue
        p = Vector((0, 0, 1.0)) + Vector((n.x * 1.05, n.y * 0.95, n.z * 0.95))
        bpy.ops.mesh.primitive_cone_add(vertices=8, radius1=0.06, depth=0.26, location=p + n * 0.1)
        c = bpy.context.object
        c.rotation_euler = n.to_track_quat('Z', 'Y').to_euler()
        c.data.materials.append(spine)
    for sy in (-1, 1):
        eye((-0.62, sy * 0.62, 1.3), 0.24, (-0.6, sy * 1, 0.2))
    blob((-1.02, 0, 0.9), 0.13, plain('lips', '#c98a6a', 0.4), (0.6, 1.2, 0.8))
    finm = plain('pufffin', '#e8c870', 0.5)
    finm.blend_method = 'BLEND' if hasattr(finm, 'blend_method') else None
    fin([(1.0, 0, 1.0), (1.6, 0, 1.5), (1.75, 0, 1.0), (1.6, 0, 0.5)], finm)
    fin([(0.1, -0.95, 0.9), (0.5, -1.4, 1.1), (0.6, -1.3, 0.7)], finm)
    del sk


def dolphin():
    m = belly('dolphinskin', '#5a7d9a', '#e6edf2', 0.25)
    blob((0, 0, 0), 1.0, m, (2.4, 0.75, 0.8))
    blob((-2.3, 0, -0.1), 0.5, m, (1.2, 0.55, 0.45))
    blob((-2.9, 0, -0.2), 0.22, m, (1.6, 0.6, 0.45))
    curve_tube([(1.8, 0, 0.05), (2.7, 0, 0.2), (3.3, 0, 0.4)], 0.5, 0.12, m)
    fin([(3.2, 0, 0.35), (3.9, -0.9, 0.8), (3.6, 0, 0.45), (3.9, 0.9, 0.8)], m, 0.06)
    fin([(-0.1, 0, 0.7), (0.6, 0, 1.5), (0.9, 0, 0.6)], m, 0.08)
    fin([(-1.0, -0.5, -0.3), (-0.3, -1.3, -0.9), (-0.4, -0.5, -0.4)], m, 0.06)
    eye((-2.15, -0.4, 0.05), 0.1)
    blob((-2.0, 0, -0.35), 0.4, plain('mouthline', '#3d556a', 0.4), (1.2, 0.55, 0.04))


def shrimp():
    m = skin('shrimp', '#ff7d5a', '#ffc2a6', 10, 0.25)
    pts = [(-1.2, 0, 0.5), (-0.4, 0, 0.75), (0.4, 0, 0.7), (1.0, 0, 0.35), (1.2, 0, -0.1)]
    for i in range(len(pts) - 1):
        a, b = Vector(pts[i]), Vector(pts[i + 1])
        for t in (0.0, 0.5):
            r = 0.42 - (i + t) * 0.07
            blob(tuple(a * (1 - t) + b * t), r, m, (1.1, 0.85, 0.9))
    blob(pts[-1], 0.16, m, (1.1, 0.85, 0.9))
    fin([(1.2, 0, -0.1), (1.35, -0.45, -0.6), (1.2, 0, -0.75), (1.35, 0.45, -0.6)], m, 0.05)
    blob((-1.5, 0, 0.55), 0.38, m, (1.4, 0.8, 0.8))
    eye((-1.75, -0.28, 0.75), 0.1)
    for sy in (-1, 1):
        curve_tube([(-1.8, sy * 0.1, 0.6), (-2.6, sy * 0.3, 1.2), (-3.0, sy * 0.4, 0.8)], 0.025, 0.01, m)
    for k in range(5):
        x = -1.1 + k * 0.4
        curve_tube([(x, -0.1, 0.45), (x - 0.1, -0.25, -0.15)], 0.045, 0.02, m)


def shell():
    """A scallop: a ribbed fan with two ears at the hinge."""
    m = skin('shellm', '#f6dcc8', '#e48c78', 20, 0.3)
    pts = [(0, 0, 0)] + [(math.cos(a) * 1.2, 0, math.sin(a) * 1.0) for a in
                         [math.radians(15 + i * 150 / 16) for i in range(17)]]
    f = fin(pts, m, 0.12)
    f.rotation_euler.x = math.radians(-60)
    rib = skin('rib', '#fbe9dc', '#ef9f8a', 20, 0.3)
    for k in range(9):
        a = math.radians(25 + k * 130 / 8)
        e = Vector((math.cos(a) * 1.12, 0, math.sin(a) * 0.94))
        e.rotate(f.rotation_euler)
        curve_tube([(0, 0, 0), tuple(e * 0.5 + Vector((0, -0.07, 0))), tuple(e)], 0.03, 0.07, rib)
    blob((0, 0, 0), 0.22, m, (1.6, 0.8, 0.5))


def rock():
    """A reef boulder with moss, a few small stones and sponges."""
    m = skin('boulder', '#4d5a66', '#8a98a3', 3, 0.85, coat=0)
    moss = skin('moss', '#3d7a4a', '#7fb86a', 12, 0.8, coat=0)
    parts = [((0, 0, 0.5), 1.0, (1.5, 1.0, 0.85)), ((1.2, 0.2, 0.25), 0.6, (1.1, 0.9, 0.7)),
             ((-1.3, -0.1, 0.2), 0.5, (1.2, 0.9, 0.6))]
    for i, (c, r, sc) in enumerate(parts):
        o = blob(c, r, m, sc)
        tex = bpy.data.textures.new('rb%d' % i, 'CLOUDS')
        tex.noise_scale = 0.5
        dp = o.modifiers.new('d', 'DISPLACE')
        dp.texture = tex
        dp.strength = 0.3
        dp.texture_coords = 'GLOBAL'
    blob((-0.2, 0, 1.15), 0.7, moss, (1.2, 0.8, 0.25))
    for k, (x, y) in enumerate([(0.6, -0.7), (-0.7, -0.6)]):
        for j in range(5):
            a = j / 5 * math.tau
            curve_tube([(x, y, 0.75), (x + math.cos(a) * 0.12, y + math.sin(a) * 0.12, 1.0)], 0.06, 0.04,
                       skin('sponge%d' % k, ['#e8c13a', '#d8507a'][k], '#fff0b0', 20, 0.6, spots=True))


def seal():
    m = belly('sealskin', '#6c6a66', '#c9c2b4', 0.3)
    spots = skin('sealspots', '#5a5854', '#8a867e', 14, 0.35, spots=True)
    blob((0, 0, 0.6), 1.0, m, (2.0, 0.8, 0.75))
    blob((0.4, 0, 0.8), 0.7, spots, (1.4, 0.7, 0.45))
    blob((-1.9, 0, 0.95), 0.55, m, (1.05, 0.85, 0.85))
    blob((-2.4, 0, 0.85), 0.25, m, (1.1, 0.9, 0.7))
    blob((-2.6, 0, 0.88), 0.07, plain('nose', '#2a2826', 0.3), seg=16)
    for sy in (-1, 1):
        eye((-2.15, sy * 0.36, 1.15), 0.12, (-0.7, sy * 1, 0.1))
        for k in range(3):
            curve_tube([(-2.5, sy * 0.15, 0.82 - k * 0.05), (-2.75, sy * (0.45 + k * 0.08), 0.8 - k * 0.1)], 0.01, 0.005,
                       plain('whisker', '#e8e2d6', 0.4))
    fin([(-1.0, -0.6, 0.3), (-0.6, -1.3, 0.0), (-0.3, -0.7, 0.25)], m, 0.08)
    fin([(1.8, 0, 0.5), (2.6, -0.6, 0.6), (2.4, 0, 0.55), (2.6, 0.6, 0.6)], m, 0.08)


def lobster():
    m = skin('lobster', '#b8301f', '#e2603a', 9, 0.3)
    for i in range(6):
        x = -0.2 + i * 0.42
        blob((x, 0, 0.55 - i * 0.03), 0.42 - i * 0.04, m, (0.75, 1.0, 0.7))
    fin([(2.3, 0, 0.4), (2.9, -0.6, 0.25), (2.95, 0, 0.2), (2.9, 0.6, 0.25)], m, 0.06)
    blob((-0.9, 0, 0.65), 0.6, m, (1.4, 0.85, 0.75))
    for sy in (-1, 1):
        eye((-1.55, sy * 0.25, 1.0), 0.09, (-0.6, sy, 0.3))
        curve_tube([(-1.6, sy * 0.15, 0.85), (-2.8, sy * 0.9, 1.6), (-3.4, sy * 0.6, 2.1)], 0.04, 0.01, m)
        curve_tube([(-1.1, sy * 0.45, 0.5), (-1.8, sy * 1.0, 0.45), (-2.2, sy * 1.1, 0.5)], 0.1, 0.12, m)
        blob((-2.6, sy * 1.15, 0.5), 0.35, m, (1.6, 0.7, 0.5))
        for k in range(4):
            x = -0.7 + k * 0.35
            curve_tube([(x, sy * 0.4, 0.4), (x - 0.1, sy * 0.85, 0.15), (x - 0.15, sy * 0.95, -0.15)], 0.04, 0.02, m)


def nautilus():
    stripes = skin('nautshell', '#f3e6d2', '#b8582e', 5, 0.25, spots=False)
    pearl = plain('nautpearl', '#f8f1e6', 0.15, coat=1.0)
    # The spiral shell, from small chambers to the wide opening.
    for i in range(26):
        a = i * 0.32
        r = 0.18 * math.exp(0.13 * i)
        x = math.cos(a) * r * 0.9
        z = 1.0 + math.sin(a) * r * 0.9
        blob((x, 0, z), r * 0.75, stripes if i % 3 else pearl, (1, 0.8, 1))
    tent = plain('nauttent', '#d8b49a', 0.5)
    for k in range(12):
        ang = (k - 5.5) * 0.12
        curve_tube([(-0.9, ang * 1.5, 0.75), (-1.5, ang * 2.5, 0.6 + ang), (-1.9, ang * 3, 0.45 + ang * 1.5)], 0.05, 0.015, tent)
    eye((-0.85, -0.42, 1.0), 0.12)


def moray():
    m = skin('moray', '#3f5a2e', '#c9c24a', 16, 0.3, spots=True)
    pts = [(-2.6, 0, 1.1), (-1.6, 0, 1.0), (-0.6, 0, 0.6), (0.5, 0, 0.3), (1.6, 0, 0.5), (2.6, 0, 0.3), (3.2, 0, 0.1)]
    curve_tube(pts, 0.42, 0.08, m, res=24)
    blob((-2.7, 0, 1.15), 0.5, m, (1.3, 0.8, 0.85))
    blob((-3.15, 0, 1.0), 0.18, plain('morayMouth', '#2d2017', 0.5), (1.2, 0.8, 0.35))
    for sy in (-1, 1):
        eye((-2.9, sy * 0.3, 1.45), 0.1)
    fin([(-1.8, 0, 1.38), (-0.5, 0, 1.05), (1.0, 0, 0.75), (2.8, 0, 0.45), (2.8, 0, 0.4), (1.0, 0, 0.55), (-0.5, 0, 0.8),
         (-1.8, 0, 1.25)], m, 0.03)


def swordfish():
    m = belly('swordskin', '#2f4a7a', '#d9e2ea', 0.2)
    blob((0, 0, 0.5), 1.0, m, (2.6, 0.55, 0.6))
    blob((-2.2, 0, 0.55), 0.45, m, (1.4, 0.5, 0.55))
    curve_tube([(-2.6, 0, 0.6), (-4.6, 0, 0.7)], 0.1, 0.01, plain('sword', '#3a4656', 0.3))
    fin([(-1.2, 0, 1.0), (-0.6, 0, 2.2), (0.2, 0, 1.05)], m, 0.05)
    fin([(2.4, 0, 0.5), (3.4, 0, 1.6), (3.0, 0, 0.5), (3.4, 0, -0.6)], m, 0.05)
    fin([(-0.8, -0.4, 0.2), (-0.2, -1.0, -0.5), (0.0, -0.4, 0.15)], m, 0.04)
    eye((-2.25, -0.3, 0.75), 0.13)


def shark():
    m = belly('sharkskin', '#5f7280', '#eef1f2', 0.35)
    blob((0, 0, 0.5), 1.0, m, (2.8, 0.75, 0.75))
    blob((-2.4, 0, 0.4), 0.55, m, (1.4, 0.6, 0.5))
    curve_tube([(2.2, 0, 0.55), (3.3, 0, 0.75)], 0.42, 0.12, m)
    fin([(3.2, 0, 0.7), (4.2, 0, 2.0), (3.6, 0, 0.7), (4.0, 0, -0.3)], m, 0.07)
    fin([(-0.6, 0, 1.15), (0.1, 0, 2.4), (0.7, 0, 1.15)], m, 0.08)
    fin([(-1.2, -0.5, 0.0), (-0.2, -1.6, -0.8), (-0.3, -0.5, 0.0)], m, 0.06)
    eye((-2.45, -0.4, 0.6), 0.09, (-0.4, -1, 0.0))
    for k in range(5):
        x = -1.7 + k * 0.15
        blob((x, -0.62, 0.45), 0.2, plain('gill', '#4c5c68', 0.5), (0.08, 0.1, 1.0))
    blob((-2.6, 0, 0.15), 0.35, plain('mouth', '#2d3236', 0.4), (1.3, 0.6, 0.06))


def orca():
    black, white = plain('orcablack', '#16181c', 0.25, coat=0.6), plain('orcawhite', '#f4f6f6', 0.3, coat=0.6)
    blob((0, 0, 0.6), 1.0, black, (2.8, 0.9, 0.9))
    blob((-0.4, 0, 0.25), 0.9, white, (2.2, 0.75, 0.45))
    blob((-2.5, 0, 0.55), 0.65, black, (1.2, 0.75, 0.7))
    for sy in (-1, 1):
        blob((-2.2, sy * 0.48, 0.85), 0.25, white, (1.4, 0.25, 0.6))
        fin([(-1.4, sy * 0.6, 0.2), (-0.9, sy * 1.8, -0.4), (-0.5, sy * 0.6, 0.15)], black, 0.08)
    blob((0.4, 0, 1.38), 0.3, plain('saddle', '#a9b0b6', 0.3), (1.6, 0.6, 0.15))
    fin([(-0.2, 0, 1.4), (0.2, 0, 3.0), (0.8, 0, 1.4)], black, 0.12)
    curve_tube([(2.3, 0, 0.6), (3.4, 0, 0.8)], 0.5, 0.15, black)
    fin([(3.3, 0, 0.8), (4.1, -1.0, 1.1), (3.8, 0, 0.85), (4.1, 1.0, 1.1)], black, 0.08)
    eye((-2.2, -0.62, 0.7), 0.07, (-0.4, -1, 0.0))


def whale():
    back = skin('whaleback', '#2e3e52', '#4f6278', 6, 0.4, spots=True)
    throat = plain('whalethroat', '#d9dfe3', 0.4)
    blob((0, 0, 0.7), 1.0, back, (3.4, 1.1, 1.0))
    blob((-1.3, 0, 0.15), 0.85, throat, (2.4, 0.9, 0.4))
    for k in range(7):
        blob((-1.3, 0, 0.08 + k * 0.02), 0.85 - k * 0.02, plain('groove', '#b9c2c8', 0.5), (2.3, 0.92, 0.02))
    blob((-3.0, 0, 0.6), 0.75, back, (1.2, 0.85, 0.7))
    for k in range(6):
        blob((-3.3 + k * 0.25, 0, 1.25), 0.07, plain('tubercle', '#26323f', 0.5), seg=12)
    curve_tube([(3.0, 0, 0.75), (4.4, 0, 1.0)], 0.6, 0.15, back)
    fin([(4.3, 0, 1.0), (5.3, -1.4, 1.5), (5.0, 0, 1.05), (5.3, 1.4, 1.5)], back, 0.1)
    fin([(-1.6, -0.9, 0.2), (-0.2, -3.4, -1.0), (0.2, -3.2, -0.9), (-0.6, -0.9, 0.1)], throat, 0.1)
    fin([(1.2, 0, 1.65), (1.7, 0, 2.1), (2.1, 0, 1.6)], back, 0.1)
    eye((-2.5, -0.85, 0.55), 0.09, (-0.4, -1, 0.0))


THINGS = {'coral': coral, 'crab': crab, 'octopus': octopus, 'turtle': turtle, 'blowfish': blowfish,
          'dolphin': dolphin, 'shrimp': shrimp, 'shell': shell, 'rock': rock, 'seal': seal, 'lobster': lobster,
          'nautilus': nautilus, 'moray': moray, 'swordfish': swordfish, 'shark': shark, 'orca': orca, 'whale': whale}
VIEW = {'shell': (0.2, -1, 0.9)}


def main():
    os.makedirs(T.OUT, exist_ok=True)
    for name, build in THINGS.items():
        if T.ONLY and name not in T.ONLY:
            continue
        S.stage()
        T._mats.clear()
        build()
        bpy.context.view_layer.update()
        S.camera_and_light(name, VIEW.get(name, (0.25, -1, 0.4)))
        sun = bpy.data.objects['sun']
        sun.data.energy = 4.0
        bpy.context.scene.world.node_tree.nodes['Background'].inputs['Strength'].default_value = 0.9
        bpy.context.scene.render.filepath = os.path.join(T.OUT, f'{name}.png')
        bpy.ops.render.render(write_still=True)
        print('thing', name)


if __name__ == '__main__':
    main()
