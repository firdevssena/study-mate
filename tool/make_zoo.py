"""Our own life-like zoo animals, sculpted from soft shapes in Blender.

Usage (Blender 4.x, background):
    Blender -b -P tool/make_zoo.py -- <out-dir> [name ...]

Each animal is a few groups of ellipsoids and tapered limbs; every group
is fused into one smooth skin (voxel remesh + smoothing) and coloured by
a procedural coat: fur with a soft sheen, zebra stripes, giraffe patches,
wrinkled elephant skin. Animals face left (-x), seen from the front-left
and a little above, like the rest of the zoo, and are written as
<out-dir>/<name>.png. tool/pack_zoo.py trims them into assets/worlds/zoo/.
"""

import math
import os
import sys

import bpy
from mathutils import Euler, Vector

ARGS = sys.argv[sys.argv.index('--') + 1:]
OUT = ARGS[0]
ONLY = set(ARGS[1:])


def lin(h):
    h = h.lstrip('#')
    return tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)) + (1.0,)


# ---------------------------------------------------------------- materials


def _base(name):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    return m, nt, nt.nodes['Principled BSDF']


def _coord(nt):
    tc = nt.nodes.new('ShaderNodeTexCoord')
    return tc.outputs['Object']


def _bump(nt, bsdf, height_socket, strength):
    b = nt.nodes.new('ShaderNodeBump')
    b.inputs['Strength'].default_value = strength
    b.inputs['Distance'].default_value = 0.02
    nt.links.new(height_socket, b.inputs['Height'])
    nt.links.new(b.outputs['Normal'], bsdf.inputs['Normal'])


def _noise(nt, scale, detail=6):
    n = nt.nodes.new('ShaderNodeTexNoise')
    n.inputs['Scale'].default_value = scale
    n.inputs['Detail'].default_value = detail
    nt.links.new(_coord(nt), n.inputs['Vector'])
    return n


def _mixc(nt, a, b, fac_socket):
    mx = nt.nodes.new('ShaderNodeMix')
    mx.data_type = 'RGBA'
    nt.links.new(fac_socket, mx.inputs['Factor'])
    for sock, c in ((mx.inputs[6], a), (mx.inputs[7], b)):
        if isinstance(c, tuple):
            sock.default_value = c
        else:
            nt.links.new(c, sock)
    return mx.outputs[2]


def fur(name, base, var, scale=18.0, bump=0.25, rough=0.8, sheen=0.6):
    m, nt, bsdf = _base(name)
    n = _noise(nt, scale)
    fine = _noise(nt, scale * 9, 3)
    col = _mixc(nt, lin(base), lin(var), n.outputs['Fac'])
    nt.links.new(col, bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Sheen Weight'].default_value = sheen
    bsdf.inputs['Sheen Roughness'].default_value = 0.4
    _bump(nt, bsdf, fine.outputs['Fac'], bump)
    return m


def skin(name, base, var):
    """Elephant: grey, wrinkled."""
    m, nt, bsdf = _base(name)
    n = _noise(nt, 6)
    w = nt.nodes.new('ShaderNodeTexWave')
    w.inputs['Scale'].default_value = 22
    w.inputs['Distortion'].default_value = 9
    w.inputs['Detail'].default_value = 4
    nt.links.new(_coord(nt), w.inputs['Vector'])
    col = _mixc(nt, lin(base), lin(var), n.outputs['Fac'])
    nt.links.new(col, bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.85
    _bump(nt, bsdf, w.outputs['Fac'], 0.45)
    return m


def stripes(name, light, dark, freq=11.0, along='x'):
    """Zebra: wavy dark stripes across the body (along x) or round the legs (z)."""
    m, nt, bsdf = _base(name)
    sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    nt.links.new(_coord(nt), sep.inputs['Vector'])
    n = _noise(nt, 3, 2)
    math_ = nt.nodes.new('ShaderNodeMath')
    math_.operation = 'MULTIPLY_ADD'
    nt.links.new(n.outputs['Fac'], math_.inputs[0])
    math_.inputs[1].default_value = 0.35
    nt.links.new(sep.outputs['X' if along == 'x' else 'Z'], math_.inputs[2])
    sw = nt.nodes.new('ShaderNodeMath')
    sw.operation = 'SINE'
    mul = nt.nodes.new('ShaderNodeMath')
    mul.operation = 'MULTIPLY'
    mul.inputs[1].default_value = freq * 2 * math.pi
    nt.links.new(math_.outputs[0], mul.inputs[0])
    nt.links.new(mul.outputs[0], sw.inputs[0])
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].position = 0.42
    ramp.color_ramp.elements[0].color = lin(light)
    ramp.color_ramp.elements[1].position = 0.5
    ramp.color_ramp.elements[1].color = lin(dark)
    mr = nt.nodes.new('ShaderNodeMapRange')
    mr.inputs['From Min'].default_value = -1
    nt.links.new(sw.outputs[0], mr.inputs['Value'])
    nt.links.new(mr.outputs[0], ramp.inputs['Fac'])
    nt.links.new(ramp.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.75
    bsdf.inputs['Sheen Weight'].default_value = 0.4
    fine = _noise(nt, 160, 3)
    _bump(nt, bsdf, fine.outputs['Fac'], 0.2)
    return m


def patches(name, patch, line, scale=7.0):
    """Giraffe: brown patches parted by cream lines."""
    m, nt, bsdf = _base(name)
    v = nt.nodes.new('ShaderNodeTexVoronoi')
    v.feature = 'DISTANCE_TO_EDGE'
    v.inputs['Scale'].default_value = scale
    v.inputs['Randomness'].default_value = 0.9
    nt.links.new(_coord(nt), v.inputs['Vector'])
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].position = 0.05
    ramp.color_ramp.elements[0].color = lin(line)
    ramp.color_ramp.elements[1].position = 0.08
    ramp.color_ramp.elements[1].color = lin(patch)
    nt.links.new(v.outputs['Distance'], ramp.inputs['Fac'])
    n = _noise(nt, 25, 4)
    col = _mixc(nt, ramp.outputs['Color'], lin(line), n.outputs['Fac'])
    mx = nt.nodes.new('ShaderNodeMix')
    mx.data_type = 'RGBA'
    mx.inputs['Factor'].default_value = 0.12
    nt.links.new(ramp.outputs['Color'], mx.inputs[6])
    nt.links.new(col, mx.inputs[7])
    nt.links.new(mx.outputs[2], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.8
    bsdf.inputs['Sheen Weight'].default_value = 0.5
    fine = _noise(nt, 160, 3)
    _bump(nt, bsdf, fine.outputs['Fac'], 0.2)
    return m


def plain(name, color, rough=0.5, coat=0.0, emit=0.0):
    m, nt, bsdf = _base(name)
    bsdf.inputs['Base Color'].default_value = lin(color)
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Coat Weight'].default_value = coat
    if emit:
        bsdf.inputs['Emission Color'].default_value = lin(color)
        bsdf.inputs['Emission Strength'].default_value = emit
    return m


# ------------------------------------------------------------------ shapes


# Walk cycle: None = standing; 0..3 = frame of a diagonal-pair trot.
PHASE = None
STRIDE = 0.0


def _step(x, y):
    """How far a foot at (x, y) is swung forward in this frame (−x is ahead)."""
    if PHASE is None or not STRIDE:
        return 0.0
    pair = (y > 0) == (x < 0.2)  # front-left with back-right
    k = math.sin(PHASE * math.pi / 2 + (0 if pair else math.pi))
    return -k * STRIDE


def _lift(x, y):
    if PHASE is None or not STRIDE:
        return 0.0
    pair = (y > 0) == (x < 0.2)
    k = math.cos(PHASE * math.pi / 2 + (0 if pair else math.pi))
    return max(0.0, k) * STRIDE * 0.35


def E(c, s, rot=(0, 0, 0)):
    """Ellipsoid: centre, semi-axes, rotation in degrees."""
    return ('e', c, s, rot)


def L(a, b, r0, r1=None):
    """Tapered limb from a to b."""
    return ('l', a, b, r0, r1 if r1 is not None else r0)


def _walk(p):
    """The part in this walk frame: feet and legs reaching the ground swing."""
    if p[0] == 'e':
        c = p[1]
        if c[2] < 0.12 and c[1] != 0:
            c = (c[0] + _step(c[0], c[1]), c[1], c[2] + _lift(c[0], c[1]))
        return ('e', c, *p[2:])
    a, b = p[1], p[2]
    if b[2] < 0.15 and a[2] > b[2] and b[1] != 0:
        b = (b[0] + _step(b[0], b[1]), b[1], b[2] + _lift(b[0], b[1]))
    elif b[2] < 0.7 and a[2] > b[2] + 0.3 and b[1] != 0 and abs(a[0] - b[0]) < 0.2:
        b = (b[0] + _step(b[0], b[1]) * 0.5, b[1], b[2])  # knee of a two-part leg
    if a[2] < 0.7 and a[2] > 0.3 and a[1] != 0 and abs(a[0] - b[0]) < 0.2 and b[2] < 0.15:
        a = (a[0] + _step(a[0], a[1]) * 0.5, a[1], a[2])  # shin starts at the knee
    return ('l', a, b, *p[3:])


def mirror(parts):
    """Each part with y on both sides."""
    out = []
    for p in parts:
        if p[0] == 'e':
            c = p[1]
            out += [E(c, p[2], p[3]), E((c[0], -c[1], c[2]), p[2], (-p[3][0], p[3][1], -p[3][2]))]
        else:
            a, b = p[1], p[2]
            out += [p, L((a[0], -a[1], a[2]), (b[0], -b[1], b[2]), p[3], p[4])]
    return out


def _ellipsoid(c, s, rot):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1, segments=32, ring_count=16, location=c)
    o = bpy.context.object
    o.scale = s
    o.rotation_euler = Euler([math.radians(a) for a in rot])
    return o


def _limb(a, b, r0, r1):
    a, b = Vector(a), Vector(b)
    d = b - a
    n = max(3, int(d.length / (min(r0, r1) * 0.6)))
    objs = []
    for i in range(n + 1):
        k = i / n
        r = r0 + (r1 - r0) * k
        bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=20, ring_count=10, location=a + d * k)
        objs.append(bpy.context.object)
    return objs


def group(name, parts, material, voxel, smooth=8, shag=0.0):
    objs = []
    for p in map(_walk, parts):
        if p[0] == 'e':
            objs.append(_ellipsoid(*p[1:]))
        else:
            objs += _limb(*p[1:])
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.object
    o.name = name
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    rm = o.modifiers.new('remesh', 'REMESH')
    rm.mode = 'VOXEL'
    rm.voxel_size = voxel
    sm = o.modifiers.new('smooth', 'LAPLACIANSMOOTH')
    sm.iterations = smooth
    sm.lambda_factor = 0.8
    bpy.ops.object.modifier_apply(modifier='remesh')
    if shag:
        # shaggy fur: push the skin out in uneven tufts
        tex = bpy.data.textures.new(name + '_tufts', 'CLOUDS')
        tex.noise_scale = shag * 1.6
        tex.noise_depth = 2
        dp = o.modifiers.new('tufts', 'DISPLACE')
        dp.texture = tex
        dp.strength = shag
        dp.mid_level = 0.35
        bpy.ops.object.modifier_apply(modifier='tufts')
        sm.iterations = 2
    bpy.ops.object.modifier_apply(modifier='smooth')
    bpy.ops.object.shade_smooth()
    o.data.materials.append(material)
    return o


def eyes(at, r, side=True):
    """Glossy dark eyes with a catch-light, on both sides of the head."""
    dark = plain('eye', '#120d0a', rough=0.05, coat=1.0)
    glint = plain('glint', '#ffffff', emit=4.0)
    for s in ((1, -1) if side else (1,)):
        x, y, z = at
        bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=20, ring_count=10, location=(x, y * s, z))
        e = bpy.context.object
        bpy.ops.object.shade_smooth()
        e.data.materials.append(dark)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=r * 0.28, segments=12, ring_count=6,
                                             location=(x - r * 0.55, y * s - r * 0.55 * s, z + r * 0.45))
        bpy.context.object.data.materials.append(glint)


# ----------------------------------------------------------------- animals


def lion():
    tawny = fur('tawny', '#c99846', '#a9772f')
    mane = fur('mane', '#7a4a1e', '#4f2d10', scale=10, bump=0.6)
    dark = plain('nose', '#3b2620', rough=0.4)
    v = 0.022
    group('body', [
        E((0, 0, 0.92), (0.72, 0.32, 0.34)), E((0.5, 0, 0.95), (0.34, 0.3, 0.35)),
        *mirror([L((-0.45, 0.16, 0.8), (-0.47, 0.16, 0.06), 0.12, 0.09), L((0.52, 0.16, 0.85), (0.56, 0.16, 0.06), 0.15, 0.09),
                 E((-0.5, 0.16, 0.05), (0.12, 0.08, 0.06)), E((0.52, 0.16, 0.05), (0.12, 0.08, 0.06)),
                 E((-0.86, 0.15, 1.37), (0.06, 0.03, 0.07))]),
        E((-1.0, 0, 1.13), (0.28, 0.23, 0.25)), E((-1.22, 0, 1.04), (0.16, 0.14, 0.11)),
        L((0.8, 0, 1.05), (1.15, 0, 0.75), 0.04, 0.03), L((1.15, 0, 0.75), (1.28, 0, 0.5), 0.03, 0.025),
    ], tawny, v)
    group('mane', [E((-0.88, 0, 1.17), (0.26, 0.42, 0.46)), E((-0.7, 0, 1.0), (0.26, 0.36, 0.4)),
                   E((-0.85, 0, 0.82), (0.2, 0.26, 0.2)),
                   E((1.3, 0, 0.46), (0.07, 0.07, 0.1))], mane, v, smooth=4, shag=0.07)
    group("nose", [E((-1.37, 0, 1.09), (0.04, 0.06, 0.035))], dark, 0.008)
    eyes((-1.2, 0.12, 1.22), 0.032)


def elephant():
    grey = skin('grey', '#8f8b87', '#6d6965')
    ivory = plain('ivory', '#efe6d2', rough=0.35, coat=0.3)
    v = 0.03
    group('body', [
        E((0, 0, 1.25), (0.85, 0.55, 0.6)),
        *mirror([L((-0.5, 0.3, 1.0), (-0.5, 0.3, 0.06), 0.2, 0.18), L((0.5, 0.3, 1.0), (0.52, 0.3, 0.06), 0.22, 0.18),
                 E((-0.78, 0.45, 1.5), (0.3, 0.06, 0.38), (0, 0, -15))]),
        E((-0.95, 0, 1.55), (0.42, 0.38, 0.42)),
        L((-1.3, 0, 1.45), (-1.45, 0, 0.9), 0.13, 0.09), L((-1.45, 0, 0.9), (-1.37, 0, 0.42), 0.09, 0.06),
        L((0.85, 0, 1.4), (0.97, 0, 0.9), 0.045, 0.02),
    ], grey, v)
    group('tusks', mirror([L((-1.22, 0.15, 1.3), (-1.5, 0.19, 1.12), 0.05, 0.018)]), ivory, 0.01, smooth=3)
    eyes((-1.23, 0.28, 1.66), 0.035)


def giraffe():
    coat = patches('giraffe', '#a8581f', '#f1dcae', scale=6)
    dark = plain('hoof', '#3c2a1c', rough=0.6)
    v = 0.022
    group('body', [
        E((0, 0, 1.75), (0.65, 0.3, 0.38)),
        *mirror([L((-0.4, 0.15, 1.55), (-0.42, 0.15, 0.08), 0.09, 0.055), L((0.45, 0.15, 1.6), (0.49, 0.15, 0.08), 0.11, 0.055),
                 E((-0.83, 0.12, 3.39), (0.08, 0.02, 0.035))]),
        L((-0.42, 0, 1.95), (-0.86, 0, 3.2), 0.17, 0.09),
        E((-0.98, 0, 3.3), (0.22, 0.1, 0.11), (0, 15, 0)), E((-1.16, 0, 3.24), (0.1, 0.08, 0.08)),
        L((0.65, 0, 1.88), (0.8, 0, 1.2), 0.03, 0.02),
    ], coat, v)
    group('dark', [
        *mirror([L((-0.88, 0.05, 3.38), (-0.86, 0.06, 3.55), 0.022, 0.02), E((-0.86, 0.06, 3.57), (0.03, 0.03, 0.03)),
                 E((-0.42, 0.15, 0.06), (0.07, 0.06, 0.06)), E((0.49, 0.15, 0.06), (0.07, 0.06, 0.06))]),
        L((-0.36, 0, 2.15), (-0.77, 0, 3.28), 0.045, 0.035), E((0.82, 0, 1.12), (0.04, 0.04, 0.09)),
    ], dark, 0.012, smooth=4)
    eyes((-1.03, 0.09, 3.36), 0.03)


def zebra():
    body = stripes('zebra', '#f4f1ea', '#161616', freq=10)
    legs = stripes('zebra_legs', '#f4f1ea', '#161616', freq=13, along='z')
    black = plain('black', '#1a1a1a', rough=0.6)
    v = 0.02
    group('body', [
        E((0, 0, 1.05), (0.65, 0.27, 0.32)),
        L((-0.5, 0, 1.2), (-0.78, 0, 1.62), 0.17, 0.11),
        E((-0.95, 0, 1.58), (0.25, 0.1, 0.11), (0, -40, 0)),
        *mirror([E((-0.8, 0.07, 1.8), (0.03, 0.025, 0.09))]),
        L((0.65, 0, 1.15), (0.75, 0, 0.7), 0.03, 0.025),
    ], body, v)
    group('legs', mirror([L((-0.42, 0.13, 0.95), (-0.44, 0.13, 0.08), 0.085, 0.05),
                          L((0.45, 0.13, 1.0), (0.5, 0.13, 0.08), 0.11, 0.05)]), legs, 0.016)
    group('black', [
        E((-1.1, 0, 1.41), (0.075, 0.07, 0.065)),
        L((-0.55, 0, 1.42), (-0.8, 0, 1.8), 0.05, 0.04), E((0.77, 0, 0.6), (0.04, 0.04, 0.12)),
        *mirror([E((-0.44, 0.13, 0.06), (0.06, 0.055, 0.06)), E((0.5, 0.13, 0.06), (0.06, 0.055, 0.06))]),
    ], black, 0.012, smooth=4)
    eyes((-0.98, 0.09, 1.66), 0.026)


def panda():
    white = fur('panda_w', '#f2f0ea', '#dcd8cc', bump=0.35)
    black = fur('panda_b', '#1f1d1c', '#2e2b29', bump=0.35)
    v = 0.018
    group('white', [E((0.05, 0, 0.62), (0.55, 0.38, 0.42)), E((-0.58, 0, 0.92), (0.3, 0.29, 0.27)),
                    E((-0.82, 0, 0.84), (0.13, 0.13, 0.1)), E((0.6, 0, 0.7), (0.07, 0.07, 0.07))], white, v)
    group('black', [
        *mirror([L((-0.35, 0.22, 0.62), (-0.4, 0.22, 0.08), 0.15, 0.13), L((0.38, 0.22, 0.6), (0.42, 0.22, 0.08), 0.16, 0.13),
                 E((-0.52, 0.2, 1.17), (0.08, 0.06, 0.08)), E((-0.8, 0.11, 0.98), (0.05, 0.075, 0.065), (25, 0, 0))]),
        E((-0.22, 0, 0.75), (0.17, 0.4, 0.43)), E((-0.95, 0, 0.88), (0.04, 0.05, 0.03)),
    ], black, v)
    eyes((-0.84, 0.12, 0.99), 0.022)


def penguin():
    black = plain('penguin_b', '#1c2230', rough=0.45, coat=0.2)
    white = fur('penguin_w', '#f5f3ee', '#e3dfd4', bump=0.1, rough=0.6, sheen=0.3)
    gold = plain('gold', '#f2b134', rough=0.4)
    orange = plain('feet', '#e48a2e', rough=0.6)
    v = 0.014
    group('black', [E((0, 0, 0.56), (0.27, 0.26, 0.55)), E((-0.02, 0, 1.08), (0.18, 0.17, 0.17)),
                    *mirror([E((0.0, 0.27, 0.62), (0.07, 0.04, 0.28), (15, 10, 0))])], black, v)
    group('white', [E((-0.08, 0, 0.52), (0.22, 0.22, 0.47))], white, v)
    group('gold', mirror([E((-0.1, 0.12, 1.0), (0.06, 0.035, 0.08))]), gold, 0.01, smooth=3)
    group('beak', [L((-0.17, 0, 1.06), (-0.33, 0, 1.01), 0.04, 0.012)], orange, 0.008, smooth=3)
    group('feet', mirror([E((-0.08, 0.08, 0.02), (0.09, 0.05, 0.025))]), orange, 0.01, smooth=3)
    eyes((-0.15, 0.1, 1.13), 0.022)


def flamingo():
    pink = fur('flamingo', '#f590a8', '#e8667f', scale=12, bump=0.15, sheen=0.3)
    leg = plain('leg', '#e0788d', rough=0.5)
    beak = plain('beak', '#f1e6d8', rough=0.4)
    tip = plain('tip', '#151515', rough=0.4)
    v = 0.012
    neck = [(-0.25, 0, 1.28), (-0.36, 0, 1.52), (-0.26, 0, 1.74), (-0.3, 0, 1.94), (-0.42, 0, 2.0)]
    group('body', [E((0, 0, 1.2), (0.32, 0.17, 0.17), (0, -10, 0)), E((0.3, 0, 1.26), (0.13, 0.1, 0.06)),
                   *[L(neck[i], neck[i + 1], 0.05, 0.04) for i in range(4)], E((-0.43, 0, 2.0), (0.07, 0.06, 0.06)),
                   *mirror([E((0.05, 0.13, 1.25), (0.26, 0.04, 0.1), (0, -8, 0))])], pink, v)
    group('legs', mirror([L((0.0, 0.05, 1.1), (0.02, 0.05, 0.62), 0.022, 0.018), L((0.02, 0.05, 0.62), (0.03, 0.05, 0.06), 0.02, 0.016),
                          E((-0.04, 0.05, 0.03), (0.08, 0.04, 0.02))]), leg, 0.008, smooth=3)
    group('beak', [L((-0.48, 0, 1.99), (-0.58, 0, 1.88), 0.03, 0.02)], beak, 0.006, smooth=3)
    group('tip', [L((-0.58, 0, 1.88), (-0.6, 0, 1.8), 0.02, 0.008)], tip, 0.005, smooth=2)
    eyes((-0.47, 0.045, 2.03), 0.014)


def rabbit():
    coat = fur('rabbit', '#a88f77', '#86705a', scale=24, bump=0.4)
    white = fur('rabbit_w', '#f4f1ea', '#e0dbd0', bump=0.4)
    pink = plain('pink', '#e8a2a6', rough=0.6)
    v = 0.008
    group('coat', [E((0.05, 0, 0.25), (0.3, 0.2, 0.22)), E((-0.25, 0, 0.45), (0.14, 0.13, 0.13)),
                   *mirror([E((0.2, 0.1, 0.2), (0.17, 0.1, 0.17)), E((-0.17, 0.06, 0.72), (0.05, 0.022, 0.18), (8, -12, 0)),
                            L((-0.2, 0.07, 0.15), (-0.22, 0.07, 0.03), 0.04, 0.035), E((0.1, 0.1, 0.03), (0.13, 0.045, 0.03))])],
          coat, v)
    group('white', [E((0.36, 0, 0.3), (0.07, 0.07, 0.07)), E((-0.32, 0, 0.4), (0.07, 0.08, 0.06))], white, v, smooth=4)
    group('pink', [E((-0.39, 0, 0.44), (0.018, 0.022, 0.015)),
                   *mirror([E((-0.19, 0.075, 0.72), (0.03, 0.006, 0.13), (8, -12, 0))])], pink, 0.005, smooth=2)
    eyes((-0.33, 0.075, 0.5), 0.022)


def _quad(body, leg, head, legs, v, tail=None, extra=()):
    """A four-legged animal: body ellipsoids, mirrored legs, head parts."""
    parts = [*body, *mirror(legs), *head]
    if tail:
        parts.append(tail)
    group('body', parts + list(extra), leg, v)


def tiger():
    coat = stripes('tiger', '#e0892c', '#1b1410', freq=12)
    white = fur('tiger_w', '#f4efe4', '#ddd5c4')
    v = 0.02
    group('body', [
        E((0, 0, 0.85), (0.75, 0.29, 0.3)), E((0.45, 0, 0.88), (0.3, 0.28, 0.31)),
        *mirror([L((-0.45, 0.15, 0.75), (-0.47, 0.15, 0.06), 0.11, 0.08), L((0.5, 0.15, 0.8), (0.54, 0.15, 0.06), 0.13, 0.08),
                 E((-0.5, 0.15, 0.05), (0.11, 0.08, 0.05)), E((0.54, 0.15, 0.05), (0.11, 0.08, 0.05)),
                 E((-0.95, 0.13, 1.27), (0.05, 0.03, 0.06))]),
        E((-0.92, 0, 1.06), (0.26, 0.23, 0.23)),
        L((0.8, 0, 0.95), (1.15, 0, 0.7), 0.045, 0.035), L((1.15, 0, 0.7), (1.3, 0, 0.45), 0.035, 0.03),
    ], coat, v)
    group('white', [E((-1.1, 0, 0.98), (0.14, 0.15, 0.1)), E((-0.6, 0, 0.66), (0.22, 0.2, 0.12))], white, v, smooth=4)
    group('nose', [E((-1.24, 0, 1.02), (0.04, 0.05, 0.03))], plain('tnose', '#b5675c', 0.4), 0.008)
    eyes((-1.08, 0.11, 1.14), 0.03)


def bear(name='bear', base='#6b4426', var='#4f301a', snout='#a07a55'):
    def make():
        coat = fur(name, base, var, scale=12, bump=0.5)
        v = 0.022
        group('body', [
            E((0, 0, 0.9), (0.72, 0.42, 0.46)), E((-0.3, 0, 1.12), (0.3, 0.36, 0.3)),
            *mirror([L((-0.42, 0.22, 0.8), (-0.44, 0.22, 0.08), 0.17, 0.14), L((0.42, 0.22, 0.8), (0.46, 0.22, 0.08), 0.19, 0.14),
                     E((-0.47, 0.22, 0.06), (0.16, 0.12, 0.06)), E((0.46, 0.22, 0.06), (0.16, 0.12, 0.06)),
                     E((-0.83, 0.16, 1.4), (0.07, 0.05, 0.07))]),
            E((-0.85, 0, 1.17), (0.28, 0.26, 0.25)), E((0.72, 0, 1.0), (0.08, 0.08, 0.08)),
        ], coat, v, shag=0.03)
        group('snout', [E((-1.08, 0, 1.1), (0.14, 0.13, 0.1))], fur(name + '_s', snout, snout), 0.012, smooth=4)
        group('nose', [E((-1.21, 0, 1.14), (0.045, 0.06, 0.04))], plain('bnose', '#141010', 0.3), 0.008)
        eyes((-1.02, 0.13, 1.27), 0.028)
    return make


def hippo():
    hide = skin('hippo', '#8a7480', '#6e5a66')
    v = 0.03
    group('body', [
        E((0, 0, 0.8), (0.85, 0.5, 0.5)),
        *mirror([L((-0.5, 0.3, 0.6), (-0.5, 0.3, 0.06), 0.16, 0.15), L((0.5, 0.3, 0.6), (0.5, 0.3, 0.06), 0.17, 0.15),
                 E((-0.8, 0.18, 1.18), (0.06, 0.05, 0.06)), E((-1.25, 0.16, 1.02), (0.06, 0.05, 0.04))]),
        E((-0.85, 0, 0.92), (0.3, 0.36, 0.3)), E((-1.15, 0, 0.85), (0.25, 0.36, 0.24)),
        E((0.85, 0, 0.85), (0.08, 0.04, 0.05)),
    ], hide, v)
    group('mouth', [E((-1.32, 0, 0.75), (0.1, 0.3, 0.05))], plain('hmouth', '#d995a0', 0.6), 0.01, smooth=3)
    eyes((-0.95, 0.2, 1.12), 0.03)


def rhino():
    hide = skin('rhino', '#8d8a84', '#6f6c66')
    horn = plain('horn', '#c9bfa8', rough=0.5)
    v = 0.028
    group('body', [
        E((0, 0, 1.0), (0.85, 0.45, 0.48)), E((0.4, 0, 1.15), (0.4, 0.42, 0.4)),
        *mirror([L((-0.5, 0.25, 0.8), (-0.5, 0.25, 0.06), 0.16, 0.14), L((0.5, 0.25, 0.85), (0.52, 0.25, 0.06), 0.17, 0.14),
                 E((-0.92, 0.14, 1.3), (0.05, 0.03, 0.09))]),
        E((-0.9, 0, 0.95), (0.35, 0.26, 0.26), (0, 18, 0)), E((-1.22, 0, 0.8), (0.18, 0.2, 0.16)),
        L((0.85, 0, 1.15), (0.95, 0, 0.85), 0.04, 0.02),
    ], hide, v)
    group('horn', [L((-1.3, 0, 0.92), (-1.42, 0, 1.3), 0.09, 0.015), L((-1.1, 0, 1.0), (-1.16, 0, 1.18), 0.06, 0.01)], horn, 0.01, smooth=3)
    eyes((-1.0, 0.22, 1.02), 0.025)


def crocodile():
    hide = skin('croc', '#4d6b35', '#3a5228')
    belly = plain('croc_b', '#b9b77c', rough=0.7)
    v = 0.016
    spine = [(-1.4, 0, 0.18), (-0.9, 0, 0.22), (-0.3, 0, 0.25), (0.3, 0, 0.22), (0.9, 0, 0.17), (1.5, 0, 0.12)]
    group('body', [
        E((-0.3, 0, 0.22), (0.7, 0.26, 0.16)), E((-1.1, 0, 0.2), (0.35, 0.17, 0.1)),
        E((-1.55, 0, 0.16), (0.3, 0.12, 0.07)),
        *[L(spine[i], spine[i + 1], 0.2 - i * 0.035, 0.17 - i * 0.03) for i in range(2, 5)],
        *mirror([L((-0.75, 0.22, 0.18), (-0.85, 0.42, 0.04), 0.06, 0.05), L((0.15, 0.22, 0.18), (0.25, 0.42, 0.04), 0.07, 0.05),
                 E((-1.12, 0.1, 0.32), (0.05, 0.04, 0.04))]),
    ], hide, v)
    group('ridge', [E((-0.6 + i * 0.25, 0, 0.36 - i * 0.012), (0.05, 0.03, 0.04)) for i in range(8)], hide, 0.01, smooth=2)
    group('belly', [E((-0.3, 0, 0.12), (0.6, 0.2, 0.06))], belly, 0.012, smooth=3)
    eyes((-1.12, 0.1, 0.35), 0.02)


def monkey():
    coat = fur('monkey', '#7a5232', '#5e3d23', scale=16, bump=0.4)
    face = fur('monkey_f', '#d9b48c', '#c79e74', bump=0.1)
    v = 0.012
    group('body', [
        E((0, 0, 0.55), (0.2, 0.2, 0.28)), E((-0.05, 0, 0.92), (0.19, 0.18, 0.18)),
        *mirror([L((0.0, 0.17, 0.75), (-0.12, 0.25, 0.4), 0.05, 0.04), L((-0.12, 0.25, 0.4), (-0.15, 0.22, 0.12), 0.04, 0.035),
                 L((0.05, 0.11, 0.35), (0.0, 0.14, 0.04), 0.07, 0.05), E((-0.05, 0.19, 0.95), (0.05, 0.05, 0.06))]),
        L((0.18, 0, 0.35), (0.45, 0, 0.3), 0.03, 0.025), L((0.45, 0, 0.3), (0.55, 0, 0.6), 0.025, 0.02),
        E((0.52, 0, 0.66), (0.035, 0.035, 0.04)),
    ], coat, v)
    group('face', [E((-0.18, 0, 0.9), (0.08, 0.13, 0.12)), E((-0.08, 0, 0.6), (0.1, 0.13, 0.18))], face, 0.008, smooth=4)
    eyes((-0.24, 0.05, 0.95), 0.02)


def kangaroo():
    coat = fur('roo', '#b9814f', '#9c6a3e', scale=18, bump=0.3)
    light = fur('roo_l', '#e3c6a1', '#d0b089', bump=0.2)
    v = 0.014
    group('body', [
        E((0.05, 0, 0.62), (0.28, 0.24, 0.42), (0, 15, 0)), E((-0.12, 0, 1.12), (0.12, 0.13, 0.18)),
        E((-0.23, 0, 1.35), (0.15, 0.11, 0.1), (0, -10, 0)), E((-0.36, 0, 1.33), (0.1, 0.07, 0.07)),
        *mirror([E((0.12, 0.17, 0.35), (0.22, 0.08, 0.2)), L((0.15, 0.18, 0.2), (-0.15, 0.17, 0.03), 0.06, 0.04),
                 E((-0.2, 0.17, 0.03), (0.16, 0.05, 0.025)),
                 L((-0.18, 0.1, 0.95), (-0.28, 0.13, 0.72), 0.03, 0.025), E((-0.18, 0.06, 1.5), (0.03, 0.03, 0.09), (0, -15, 0))]),
        L((0.3, 0, 0.35), (0.75, 0, 0.08), 0.07, 0.035),
    ], coat, v)
    group('belly', [E((-0.08, 0, 0.6), (0.18, 0.18, 0.3), (0, 15, 0))], light, v, smooth=4)
    group('nose', [E((-0.45, 0, 1.33), (0.025, 0.035, 0.025))], plain('rnose', '#2b1d17', 0.4), 0.005)
    eyes((-0.3, 0.08, 1.4), 0.02)


ANIMALS = {'tiger': tiger, 'bear': bear(), 'polar_bear': bear('polar_bear', '#efece2', '#d8d3c4', '#e8e3d6'),
           'hippo': hippo, 'rhino': rhino, 'crocodile': crocodile, 'monkey': monkey, 'kangaroo': kangaroo,
           'lion': lion, 'elephant': elephant, 'giraffe': giraffe, 'zebra': zebra,
           'panda': panda, 'penguin': penguin, 'flamingo': flamingo, 'rabbit': rabbit}

# ------------------------------------------------------------------- stage


def stage():
    sc = bpy.context.scene
    sc.render.engine = 'BLENDER_EEVEE_NEXT'
    sc.eevee.taa_render_samples = 64
    sc.render.film_transparent = True
    sc.render.resolution_x = 900
    sc.render.resolution_y = 900
    sc.view_settings.view_transform = 'AgX'
    sc.view_settings.look = 'AgX - Medium High Contrast'
    w = sc.world or bpy.data.worlds.new('w')
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes['Background']
    bg.inputs['Color'].default_value = (0.7, 0.78, 0.9, 1)
    bg.inputs['Strength'].default_value = 1.0


def frame_and_light(fit=True):
    if not fit:
        return
    objs = [o for o in bpy.data.objects if o.type == 'MESH']
    pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    centre = (lo + hi) / 2
    span = max(hi.x - lo.x, hi.z - lo.z, hi.y - lo.y) * 1.35
    cam = bpy.data.cameras.new('cam')
    cam.type = 'ORTHO'
    cam.ortho_scale = span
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


# Stride of each walking animal (scene units); penguin and rabbit
# waddle and hop in the app instead.
WALK = {'tiger': 0.14, 'bear': 0.12, 'polar_bear': 0.12, 'hippo': 0.1, 'rhino': 0.12, 'lion': 0.14, 'elephant': 0.12, 'giraffe': 0.14, 'zebra': 0.14, 'panda': 0.1, 'flamingo': 0.1}


def main():
    os.makedirs(OUT, exist_ok=True)
    stage()
    for name, build in ANIMALS.items():
        if ONLY and name not in ONLY:
            continue
        for o in list(bpy.data.objects):
            bpy.data.objects.remove(o)
        for m in list(bpy.data.materials):
            bpy.data.materials.remove(m)
        global PHASE, STRIDE
        PHASE, STRIDE = None, 0.0
        build()
        frame_and_light()
        bpy.context.scene.render.filepath = os.path.join(OUT, f'{name}.png')
        bpy.ops.render.render(write_still=True)
        STRIDE = WALK.get(name, 0.0)
        for phase in range(4) if STRIDE else []:
            PHASE = phase
            for o in [o for o in bpy.data.objects if o.type == 'MESH']:
                bpy.data.objects.remove(o)
            for m in list(bpy.data.materials):
                bpy.data.materials.remove(m)
            build()
            bpy.context.scene.render.filepath = os.path.join(OUT, f'{name}_walk{phase}.png')
            bpy.ops.render.render(write_still=True)
        print('animal', name)


main()
