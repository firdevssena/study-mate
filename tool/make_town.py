"""Models the town's buildings in Blender and renders isometric sprites.

    Blender -b -P tool/make_town.py -- <out-dir> [name ...]

Each building is rendered facing four ways: <name>.png as designed and
<name>_r1/_r2/_r3.png turned a further 90 degrees each (clockwise seen
from above), so the player can turn a building in the town builder.

Every building stands on a square 10 x 10 plot (x right, y back, z up),
seen from the front-right at 30 degrees like the rest of the isometric
world, so the trimmed render is as wide as the plot's diamond. The
pictures are packed into assets/worlds/town by tool/pack_town.py.
Materials are procedural (brick, plaster, roof tiles, stone, wood, glass).
"""

import json
import math
import os
import sys

import bmesh
import bpy
from mathutils import Vector

ARGS = sys.argv[sys.argv.index('--') + 1:]
OUT = ARGS[0]
ONLY = set(ARGS[1:])

# ------------------------------------------------------------- materials


def lin(h):
    h = h.lstrip('#')
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c) + (1,)


_mats = {}


def _new(name):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes['Principled BSDF']
    return m, nt, bsdf


def _wall_coords(nt, sx=1.0, sz=1.0):
    """(x + y, z): runs along both visible walls."""
    tc = nt.nodes.new('ShaderNodeTexCoord')
    sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    nt.links.new(tc.outputs['Object'], sep.inputs[0])
    add = nt.nodes.new('ShaderNodeMath')
    add.operation = 'ADD'
    nt.links.new(sep.outputs[0], add.inputs[0])
    nt.links.new(sep.outputs[1], add.inputs[1])
    mx = nt.nodes.new('ShaderNodeMath')
    mx.operation = 'MULTIPLY'
    mx.inputs[1].default_value = sx
    nt.links.new(add.outputs[0], mx.inputs[0])
    mz = nt.nodes.new('ShaderNodeMath')
    mz.operation = 'MULTIPLY'
    mz.inputs[1].default_value = sz
    nt.links.new(sep.outputs[2], mz.inputs[0])
    comb = nt.nodes.new('ShaderNodeCombineXYZ')
    nt.links.new(mx.outputs[0], comb.inputs[0])
    nt.links.new(mz.outputs[0], comb.inputs[1])
    return comb.outputs[0]


def _bump(nt, bsdf, height, strength):
    b = nt.nodes.new('ShaderNodeBump')
    b.inputs['Strength'].default_value = strength
    nt.links.new(height, b.inputs['Height'])
    nt.links.new(b.outputs['Normal'], bsdf.inputs['Normal'])


def brick(name, c1, c2, mortar='#d9d2c5', scale=3.2, row=0.5, w=0.5):
    """Brick courses; scale is bricks per metre along the wall."""
    if name in _mats:
        return _mats[name]
    m, nt, bsdf = _new(name)
    br = nt.nodes.new('ShaderNodeTexBrick')
    br.inputs['Color1'].default_value = lin(c1)
    br.inputs['Color2'].default_value = lin(c2)
    br.inputs['Mortar'].default_value = lin(mortar)
    br.inputs['Scale'].default_value = 1.0
    br.inputs['Mortar Size'].default_value = 0.012
    br.inputs['Brick Width'].default_value = w
    br.inputs['Row Height'].default_value = row * 0.5
    nt.links.new(_wall_coords(nt, scale / 2, scale / 2), br.inputs['Vector'])
    nt.links.new(br.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.85
    _bump(nt, bsdf, br.outputs['Fac'], 0.35)
    _mats[name] = m
    return m


def plaster(name, color, var=0.06):
    if name in _mats:
        return _mats[name]
    m, nt, bsdf = _new(name)
    n = nt.nodes.new('ShaderNodeTexNoise')
    n.inputs['Scale'].default_value = 6
    n.inputs['Detail'].default_value = 8
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    base = lin(color)
    ramp.color_ramp.elements[0].color = tuple(max(0, c * (1 - var)) for c in base[:3]) + (1,)
    ramp.color_ramp.elements[1].color = tuple(min(1, c * (1 + var)) for c in base[:3]) + (1,)
    nt.links.new(n.outputs['Fac'], ramp.inputs['Fac'])
    nt.links.new(ramp.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.9
    _bump(nt, bsdf, n.outputs['Fac'], 0.08)
    _mats[name] = m
    return m


def tiles(name, c1, c2):
    """Roof tiles: staggered rows with a strong shadow line."""
    if name in _mats:
        return _mats[name]
    m, nt, bsdf = _new(name)
    br = nt.nodes.new('ShaderNodeTexBrick')
    br.inputs['Color1'].default_value = lin(c1)
    br.inputs['Color2'].default_value = lin(c2)
    br.inputs['Mortar'].default_value = tuple(c * 0.45 for c in lin(c1)[:3]) + (1,)
    br.inputs['Scale'].default_value = 1.0
    br.inputs['Mortar Size'].default_value = 0.02
    br.inputs['Brick Width'].default_value = 0.32
    br.inputs['Row Height'].default_value = 0.22
    br.offset = 0.5
    nt.links.new(_wall_coords(nt, 1.0, 1.25), br.inputs['Vector'])
    nt.links.new(br.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.7
    _bump(nt, bsdf, br.outputs['Fac'], 0.6)
    _mats[name] = m
    return m


def stone(name, c1, c2):
    return brick(name, c1, c2, mortar='#bdb5a6', scale=1.4, row=0.9, w=0.9)


def plain(name, color, rough=0.6, metal=0.0, emit=0.0, coat=0.0):
    if name in _mats:
        return _mats[name]
    m, nt, bsdf = _new(name)
    bsdf.inputs['Base Color'].default_value = lin(color)
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Metallic'].default_value = metal
    if coat:
        bsdf.inputs['Coat Weight'].default_value = coat
    if emit:
        bsdf.inputs['Emission Color'].default_value = lin(color)
        bsdf.inputs['Emission Strength'].default_value = emit
    _mats[name] = m
    return m


def stripes(name, c1, c2, n=8):
    """Awning stripes, across x + y."""
    if name in _mats:
        return _mats[name]
    m, nt, bsdf = _new(name)
    wave = nt.nodes.new('ShaderNodeTexWave')
    wave.wave_profile = 'SIN'
    wave.inputs['Scale'].default_value = 1
    wave.inputs['Distortion'].default_value = 0
    sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    nt.links.new(_wall_coords(nt, n / 10, 0), sep.inputs[0])
    st = nt.nodes.new('ShaderNodeMath')
    st.operation = 'SINE'
    mul = nt.nodes.new('ShaderNodeMath')
    mul.operation = 'MULTIPLY'
    mul.inputs[1].default_value = math.pi * 2
    nt.links.new(sep.outputs[0], mul.inputs[0])
    nt.links.new(mul.outputs[0], st.inputs[0])
    gt = nt.nodes.new('ShaderNodeMath')
    gt.operation = 'GREATER_THAN'
    gt.inputs[1].default_value = 0
    nt.links.new(st.outputs[0], gt.inputs[0])
    mix = nt.nodes.new('ShaderNodeMix')
    mix.data_type = 'RGBA'
    mix.inputs[6].default_value = lin(c1)
    mix.inputs[7].default_value = lin(c2)
    nt.links.new(gt.outputs[0], mix.inputs[0])
    nt.links.new(mix.outputs[2], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.8
    _mats[name] = m
    return m


def grass():
    if 'grass' in _mats:
        return _mats['grass']
    m, nt, bsdf = _new('grass')
    n = nt.nodes.new('ShaderNodeTexNoise')
    n.inputs['Scale'].default_value = 40
    n.inputs['Detail'].default_value = 10
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].color = lin('#5f9a3c')
    ramp.color_ramp.elements[1].color = lin('#86bd55')
    nt.links.new(n.outputs['Fac'], ramp.inputs['Fac'])
    nt.links.new(ramp.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.95
    _bump(nt, bsdf, n.outputs['Fac'], 0.3)
    _mats['grass'] = m
    return m


def paving():
    if 'paving' in _mats:
        return _mats['paving']
    m, nt, bsdf = _new('paving')
    br = nt.nodes.new('ShaderNodeTexBrick')
    br.inputs['Color1'].default_value = lin('#c9c2b6')
    br.inputs['Color2'].default_value = lin('#b3ab9e')
    br.inputs['Mortar'].default_value = lin('#8d867c')
    br.inputs['Scale'].default_value = 1.4
    br.inputs['Mortar Size'].default_value = 0.015
    tc = nt.nodes.new('ShaderNodeTexCoord')
    nt.links.new(tc.outputs['Object'], br.inputs['Vector'])
    nt.links.new(br.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.9
    _bump(nt, bsdf, br.outputs['Fac'], 0.3)
    _mats['paving'] = m
    return m


# ------------------------------------------------------------- geometry


def _finish(o, mat, bevel=0.0):
    o.data.materials.append(mat)
    if bevel:
        b = o.modifiers.new('bevel', 'BEVEL')
        b.width = bevel
        b.segments = 2
    for p in o.data.polygons:
        p.use_smooth = False
    return o


def box(c, s, mat, bevel=0.02, rot=0.0):
    """Box centred on c with full size s."""
    bpy.ops.mesh.primitive_cube_add(size=1, location=c, rotation=(0, 0, rot))
    o = bpy.context.object
    o.scale = s
    bpy.ops.object.transform_apply(scale=True)
    return _finish(o, mat, bevel)


def cyl(c, r, h, mat, n=24, r2=None, bevel=0.0):
    """Cylinder (cone with r2) standing on c."""
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=n, radius=r, depth=h, location=(c[0], c[1], c[2] + h / 2))
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r, radius2=r2, depth=h, location=(c[0], c[1], c[2] + h / 2))
    o = bpy.context.object
    _finish(o, mat, bevel)
    for p in o.data.polygons:
        p.use_smooth = len(p.vertices) == 4
    return o


def sphere(c, r, mat, scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=24, ring_count=12, location=c)
    o = bpy.context.object
    o.scale = scale
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def mesh(verts, faces, mat):
    me = bpy.data.meshes.new('m')
    me.from_pydata(verts, [], faces)
    me.update()
    o = bpy.data.objects.new('o', me)
    bpy.context.collection.objects.link(o)
    o.data.materials.append(mat)
    return o


def gable(x0, x1, y0, y1, z, rise, mat, over=0.35, along='x', thick=0.18):
    """A gable roof over [x0,x1]×[y0,y1] at height z; ridge runs [along]."""
    x0, x1, y0, y1 = x0 - over, x1 + over, y0 - over, y1 + over
    if along == 'x':
        ym = (y0 + y1) / 2
        v = [(x0, y0, z), (x1, y0, z), (x1, ym, z + rise), (x0, ym, z + rise),
             (x0, y1, z), (x1, y1, z)]
        top = mesh(v, [(0, 1, 2, 3), (3, 2, 5, 4)], mat)
    else:
        xm = (x0 + x1) / 2
        v = [(x0, y0, z), (xm, y0, z + rise), (xm, y1, z + rise), (x0, y1, z),
             (x1, y0, z), (x1, y1, z)]
        top = mesh(v, [(0, 1, 2, 3), (1, 4, 5, 2)], mat)
    sol = top.modifiers.new('thick', 'SOLIDIFY')
    sol.thickness = thick
    sol.offset = 1
    return top


def gable_ends(x0, x1, y0, y1, z, rise, mat, along='x'):
    """The triangular wall under each end of a gable roof."""
    if along == 'x':
        ym = (y0 + y1) / 2
        for x in (x0, x1):
            mesh([(x, y0, z), (x, y1, z), (x, ym, z + rise)], [(0, 1, 2)], mat)
    else:
        xm = (x0 + x1) / 2
        for y in (y0, y1):
            mesh([(x0, y, z), (x1, y, z), (xm, y, z + rise)], [(0, 1, 2)], mat)


def hip(x0, x1, y0, y1, z, rise, mat, over=0.35):
    """A pyramid / hip roof."""
    x0, x1, y0, y1 = x0 - over, x1 + over, y0 - over, y1 + over
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    dx = max(0.0, (x1 - x0) - (y1 - y0)) / 2
    v = [(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z), (cx - dx, cy, z + rise), (cx + dx, cy, z + rise)]
    o = mesh(v, [(0, 1, 5, 4), (1, 2, 5), (2, 3, 4, 5), (3, 0, 4)], mat)
    sol = o.modifiers.new('thick', 'SOLIDIFY')
    sol.thickness = 0.15
    sol.offset = 1
    return o


GLASS = None
FRAME = None


def window(face, u, z, w=1.0, h=1.3, frame=None, shutters=None, sill=True):
    REC.append(('window', face, u, z, dict(w=w, h=h, frame=frame, shutters=shutters, sill=sill)))
    """A window on a wall: face is ('front', y) or ('right', x); u is the
    position along the wall, z the sill height."""
    frame = frame or FRAME
    side, at = face
    d = 0.12

    def put(du, dz, sw, sh, depth, mat, out=0.0):
        if side in ('front', 'back'):
            k = -1 if side == 'front' else 1
            return box((u + du, at + k * out, z + dz), (sw, depth, sh), mat, 0.01)
        k = 1 if side == 'right' else -1
        return box((at + k * out, u + du, z + dz), (depth, sw, sh), mat, 0.01)

    put(0, h / 2, w + 0.16, h + 0.16, d, frame, 0.02)
    put(0, h / 2, w - 0.04, h - 0.04, d, GLASS, 0.05)
    # mullions
    put(0, h / 2, 0.07, h, d, frame, 0.07)
    put(0, h * 0.62, w, 0.07, d, frame, 0.07)
    if sill:
        put(0, -0.04, w + 0.35, 0.1, 0.3, frame, 0.12)
    if shutters:
        for s in (-1, 1):
            put(s * (w / 2 + 0.28), h / 2, 0.42, h + 0.1, 0.07, shutters, 0.06)


def door(face, u, w=1.2, h=2.2, mat=None, z=0.0, glass=False):
    REC.append(('door', face, u, z, dict(w=w, h=h, mat=mat, glass=glass)))
    side, at = face
    mat = mat or plain('door', '#6b3f22', 0.5)

    def put(du, dz, sw, sh, depth, m, out=0.0):
        if side in ('front', 'back'):
            k = -1 if side == 'front' else 1
            return box((u + du, at + k * out, z + dz), (sw, depth, sh), m, 0.01)
        k = 1 if side == 'right' else -1
        return box((at + k * out, u + du, z + dz), (depth, sw, sh), m, 0.01)

    put(0, h / 2 + 0.08, w + 0.3, h + 0.2, 0.14, FRAME, 0.02)
    put(0, h / 2, w, h, 0.14, GLASS if glass else mat, 0.05)
    if not glass:
        for k in (0.3, 0.72):
            put(0, h * k, w * 0.7, h * 0.3, 0.05, mat, 0.1)
    put(w * 0.32, h * 0.48, 0.08, 0.08, 0.06, plain('brass', '#d4a84a', 0.3, 1.0), 0.13)


REC = []


def _wall_at(side, u, z0, z1, w):
    """Where the far wall is: a ray from behind (side 'back') or from the
    left, straight at the building. The wall must be flat across the whole
    opening, or nothing goes there."""
    sc = bpy.context.scene
    dg = bpy.context.evaluated_depsgraph_get()
    hits = []
    for du in (-w / 2 - 0.1, 0, w / 2 + 0.1):
        for z in (z0 + 0.05, z1 - 0.05):
            if side == 'back':
                o, d = Vector((u + du, 40, z)), Vector((0, -1, 0))
            else:
                o, d = Vector((-40, u + du, z)), Vector((1, 0, 0))
            ok, loc, n, _i, ob, _m = sc.ray_cast(dg, o, d)
            if not ok or n.dot(d) > -0.9 or min(ob.dimensions) < 0.25 or max(ob.dimensions) < 2.5:
                return None
            hits.append(loc.y if side == 'back' else loc.x)
    if max(hits) - min(hits) > 0.05:
        return None
    return hits[0]


def back_sides():
    """Gives the back and left walls the windows and a door like the front
    and right ones, so a building looks lived-in from every side."""
    made = list(REC)
    bpy.context.view_layer.update()
    plans = []
    doors = 0
    for kind, (side, _at), u, z, kw in made:
        if side not in ('front', 'right'):
            continue
        if kind == 'door':
            if side != 'front' or doors:
                continue
            doors += 1
        far = 'back' if side == 'front' else 'left'
        w = kw['w']
        lo = z + (0.6 if kind == 'door' else 0)  # skip the plinth
        at = _wall_at(far, u, lo, z + kw['h'], w + 0.3)
        if at is not None:
            plans.append((kind, (far, at), u, z, kw))
    for kind, face, u, z, kw in plans:
        if kind == 'window':
            window(face, u, z, **kw)
        else:
            door(face, u, z=z, **kw)
            # steps down to the ground in front of it
            side, at = face
            box((u, at + 0.45, max(z, 0.3) / 2), (kw['w'] + 0.6, 0.9, max(z, 0.3)), FRAME, 0.02)


def plot_base(kind='grass', path=True):
    """The 10 x 10 plot: a low kerb, grass or paving, and a path to the door."""
    box((0, 0, -0.12), (10, 10, 0.24), plain('kerb', '#a8a092', 0.9), 0.04)
    box((0, 0, 0.0), (9.7, 9.7, 0.04), grass() if kind == 'grass' else paving(), 0)
    if path and kind == 'grass':
        box((0, -3.6, 0.03), (1.6, 2.6, 0.04), paving(), 0)


def hedge(c, s):
    m = plain('hedge', '#3f7a32', 0.95)
    o = box(c, s, m, 0.12)
    return o


def bush(c, r):
    sphere(c, r, plain('bush', '#4c8a38', 0.95), (1, 1, 0.8))


def flowers(c, n=8, spread=0.8, seed=1):
    import random
    rnd = random.Random(seed)
    cols = ['#e8505b', '#f9c74f', '#ffffff', '#c77dff', '#ff8fab']
    for i in range(n):
        p = (c[0] + rnd.uniform(-spread, spread), c[1] + rnd.uniform(-spread * 0.4, spread * 0.4), c[2] + 0.1)
        sphere(p, 0.12, plain('fl%d' % (i % 5), cols[i % 5], 0.6))


def tree(c, h=4.0, r=1.5, seed=0):
    cyl(c, 0.16, h * 0.55, plain('bark', '#5a4030', 0.9), 12)
    leaf = plain('leaf', '#3f7f35', 0.9)
    import random
    rnd = random.Random(seed)
    for i in range(6):
        sphere((c[0] + rnd.uniform(-0.5, 0.5) * r, c[1] + rnd.uniform(-0.5, 0.5) * r,
                c[2] + h * 0.6 + rnd.uniform(-0.2, 0.5) * r), r * rnd.uniform(0.55, 0.8), leaf)


def bench(c, rot=0.0):
    wood = plain('benchwood', '#8a5a33', 0.7)
    iron = plain('iron', '#2f3336', 0.4, 0.8)
    bpy.ops.object.select_all(action='DESELECT')
    parts = [box((c[0], c[1], c[2] + 0.45), (1.6, 0.45, 0.07), wood),
             box((c[0], c[1] + 0.22, c[2] + 0.75), (1.6, 0.06, 0.35), wood)]
    for s in (-0.7, 0.7):
        parts.append(box((c[0] + s, c[1], c[2] + 0.22), (0.06, 0.45, 0.45), iron))
    return parts


def lamp(c):
    iron = plain('iron', '#2f3336', 0.4, 0.8)
    cyl(c, 0.06, 2.6, iron, 10)
    box((c[0], c[1], c[2] + 2.75), (0.3, 0.3, 0.35), plain('lampglass', '#fff2c4', 0.2, emit=1.5), 0.02)
    cyl((c[0], c[1], c[2] + 2.92), 0.22, 0.12, iron, 4, r2=0.02)


def chimney(c, h, mat):
    box((c[0], c[1], c[2] + h / 2), (0.7, 0.7, h), mat, 0.02)
    box((c[0], c[1], c[2] + h + 0.06), (0.85, 0.85, 0.12), plain('cap', '#5a5450', 0.8), 0.02)


def clock(face, u, z, r=0.7):
    side, at = face
    white = plain('clockface', '#f7f3e8', 0.4)
    black = plain('hands', '#1d1d1d', 0.4)
    if side == 'front':
        bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=r, depth=0.1, location=(u, at - 0.05, z), rotation=(math.pi / 2, 0, 0))
        o = bpy.context.object
        o.data.materials.append(white)
        bpy.ops.mesh.primitive_torus_add(major_radius=r, minor_radius=0.07, location=(u, at - 0.08, z), rotation=(math.pi / 2, 0, 0))
        bpy.context.object.data.materials.append(plain('gold', '#c9a13b', 0.3, 1.0))
        box((u, at - 0.12, z + r * 0.3), (0.07, 0.04, r * 0.6), black, 0)
        box((u + r * 0.22, at - 0.12, z), (r * 0.45, 0.04, 0.07), black, 0)
    else:
        bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=r, depth=0.1, location=(at + 0.05, u, z), rotation=(0, math.pi / 2, 0))
        bpy.context.object.data.materials.append(white)
        bpy.ops.mesh.primitive_torus_add(major_radius=r, minor_radius=0.07, location=(at + 0.08, u, z), rotation=(0, math.pi / 2, 0))
        bpy.context.object.data.materials.append(plain('gold', '#c9a13b', 0.3, 1.0))
        box((at + 0.12, u, z + r * 0.3), (0.04, 0.07, r * 0.6), black, 0)
        box((at + 0.12, u - r * 0.22, z), (0.04, r * 0.45, 0.07), black, 0)


# ------------------------------------------------------------- buildings


def house():
    plot_base()
    walls = plaster('cream', '#efe3c8')
    roof = tiles('redtiles', '#b5482f', '#9e3c27')
    trim = FRAME
    x0, x1, y0, y1 = -3.4, 3.4, -2.4, 3.2
    box((0, (y0 + y1) / 2, 0.25), (x1 - x0 + 0.3, y1 - y0 + 0.3, 0.5), stone('plinth', '#9a8f80', '#8a8072'), 0.02)
    box((0, (y0 + y1) / 2, 0.5 + 2.6), (x1 - x0, y1 - y0, 5.2), walls, 0.03)
    box((0, (y0 + y1) / 2, 3.05), (x1 - x0 + 0.06, y1 - y0 + 0.06, 0.16), trim, 0.01)
    gable_ends(x0, x1, y0, y1, 5.7, 2.6, walls)
    gable(x0, x1, y0, y1, 5.7, 2.6, roof)
    chimney((2.0, 1.8, 6.6), 2.4, brick('chimbrick', '#9b4a35', '#86402e'))
    shut = plain('shutter', '#3f6b4f', 0.6)
    front = ('front', y0)
    door(front, 0)
    box((0, y0 - 0.45, 0.62), (2.2, 0.9, 0.14), stone('step', '#b8b0a2', '#aaa294'), 0.02)
    box((0, y0 - 0.55, 2.95), (2.2, 1.1, 0.12), roof, 0.02)
    for u in (-2.2, 2.2):
        window(front, u, 1.3, shutters=shut)
    for u in (-2.2, 0, 2.2):
        window(front, u, 3.7, h=1.2, shutters=shut)
    right = ('right', x1)
    for u in (-1.0, 1.8):
        window(right, u, 1.3, shutters=shut)
        window(right, u, 3.7, h=1.2, shutters=shut)
    # garden
    hedge((-3.9, -1.0, 0.45), (0.8, 6.0, 0.9))
    hedge((3.9 + 0.2, -3.0, 0.45), (0.8, 3.4, 0.9))
    bush((-2.4, -3.4, 0.4), 0.55)
    bush((2.5, -3.5, 0.4), 0.5)
    flowers((-2.0, -4.2, 0.0), 10, 1.2, 2)
    flowers((2.0, -4.2, 0.0), 10, 1.2, 3)
    tree((3.8, 3.8, 0), 5.0, 1.6, 4)


def bakery():
    plot_base('paving')
    up = plaster('peach', '#f2c9a0')
    low = brick('bakbrick', '#a65a3e', '#8f4c34')
    roof = tiles('orangetiles', '#d07a3a', '#bb6a2e')
    x0, x1, y0, y1 = -3.6, 3.6, -2.0, 3.4
    box((0, (y0 + y1) / 2, 1.6), (x1 - x0, y1 - y0, 3.2), low, 0.03)
    box((0, (y0 + y1) / 2, 4.6), (x1 - x0, y1 - y0, 2.8), up, 0.03)
    box((0, (y0 + y1) / 2, 3.25), (x1 - x0 + 0.1, y1 - y0 + 0.1, 0.2), FRAME, 0.01)
    gable_ends(x0, x1, y0, y1, 6.0, 2.2, up, along='y')
    gable(x0, x1, y0, y1, 6.0, 2.2, roof, along='y')
    chimney((-2.2, 2.0, 6.4), 2.2, low)
    front = ('front', y0)
    # shop window and glass door
    box((-1.4, y0 - 0.05, 1.55), (3.6, 0.12, 2.1), FRAME, 0.01)
    box((-1.4, y0 - 0.09, 1.55), (3.4, 0.1, 1.9), GLASS, 0.0)
    # bread on the shelf behind the glass
    loaf = plain('loaf', '#c98a3f', 0.6)
    for i in range(5):
        sphere((-2.8 + i * 0.7, y0 + 0.2, 1.0), 0.28, loaf, (1.2, 0.8, 0.7))
    door(front, 2.2, glass=True)
    # striped awning
    aw = stripes('awning', '#c8312f', '#fbf3e6', 9)
    o = mesh([(x0 - 0.1, y0, 3.0), (x1 + 0.1, y0, 3.0), (x1 + 0.1, y0 - 1.5, 2.45), (x0 - 0.1, y0 - 1.5, 2.45)], [(0, 1, 2, 3)], aw)
    o.modifiers.new('t', 'SOLIDIFY').thickness = 0.06
    for i in range(14):
        x = x0 + 0.25 + i * (x1 - x0 - 0.5) / 13
        sphere((x, y0 - 1.5, 2.42), 0.14, aw, (1, 0.4, 0.8))
    # sign: a big golden pretzel-ish loaf on a board
    box((0, y0 - 0.12, 5.4), (3.0, 0.12, 0.9), plain('signboard', '#3b2a20', 0.5), 0.03)
    sphere((0, y0 - 0.22, 5.4), 0.32, plain('signloaf', '#e0a845', 0.35, 0.5), (2.2, 0.4, 1))
    for u in (-2.2, 0.0, 2.2):
        if u != 0.0:
            window(front, u, 4.0, h=1.2, shutters=plain('shutter2', '#5b8bb0', 0.6))
    right = ('right', x1)
    for u in (-0.6, 1.9):
        window(right, u, 1.2)
        window(right, u, 4.0, h=1.2, shutters=plain('shutter2', '#5b8bb0', 0.6))
    # tables outside
    for x in (-2.6, 1.0):
        cyl((x, -3.6, 0), 0.05, 1.0, plain('iron', '#2f3336', 0.4, 0.8), 8)
        cyl((x, -3.6, 1.0), 0.45, 0.05, plain('tabletop', '#f4f1ea', 0.4), 20)
    lamp((3.8, -3.9, 0))
    bush((-4.1, -4.0, 0.4), 0.45)


def library():
    plot_base('paving')
    walls = stone('limestone', '#e3d8c1', '#d6c9ae')
    roof = tiles('slate', '#5b6470', '#4e5661')
    x0, x1, y0, y1 = -3.8, 3.8, -1.4, 3.6
    # stepped base
    for i in range(3):
        box((0, (y0 + y1) / 2 - 0.4 - i * 0.35, 0.15 + i * 0.3), (x1 - x0 + 1.4 - i * 0.5, y1 - y0 + 1.6 - i * 0.6, 0.3), stone('stepstone', '#cfc6b4', '#c4bba8'), 0.02)
    box((0, (y0 + y1) / 2, 3.4), (x1 - x0, y1 - y0, 5.0), walls, 0.03)
    box((0, (y0 + y1) / 2, 6.0), (x1 - x0 + 0.4, y1 - y0 + 0.4, 0.35), walls, 0.03)
    hip(x0, x1, y0, y1, 6.15, 1.6, roof, over=0.25)
    # portico with columns and pediment
    col = plaster('column', '#f1ebde', 0.03)
    for x in (-2.4, -0.8, 0.8, 2.4):
        cyl((x, y0 - 1.1, 0.9), 0.32, 4.6, col, 24)
        box((x, y0 - 1.1, 0.95), (0.8, 0.8, 0.1), col, 0.02)
        box((x, y0 - 1.1, 5.45), (0.8, 0.8, 0.14), col, 0.02)
    box((0, y0 - 0.7, 5.75), (6.0, 1.6, 0.5), walls, 0.02)
    gable_ends(-3.0, 3.0, y0 - 1.5, y0 + 0.1, 6.0, 1.3, walls, along='y')
    v = [(-3.0, y0 - 1.6, 6.0), (3.0, y0 - 1.6, 6.0), (0, y0 - 1.6, 7.3)]
    mesh(v, [(0, 1, 2)], walls)
    o = mesh([(-3.3, y0 - 1.7, 5.95), (0, y0 - 1.7, 7.45), (0, y0 + 0.2, 7.45), (-3.3, y0 + 0.2, 5.95)], [(0, 1, 2, 3)], roof)
    o.modifiers.new('t', 'SOLIDIFY').thickness = 0.12
    o = mesh([(0, y0 - 1.7, 7.45), (3.3, y0 - 1.7, 5.95), (3.3, y0 + 0.2, 5.95), (0, y0 + 0.2, 7.45)], [(0, 1, 2, 3)], roof)
    o.modifiers.new('t', 'SOLIDIFY').thickness = 0.12
    # round window in the pediment
    clock(('front', y0 - 1.6), 0, 6.55, 0.35)
    front = ('front', y0)
    door(front, 0, w=1.6, h=2.8, z=0.9, mat=plain('libdoor', '#4a2f1f', 0.5))
    for u in (-2.6, 2.6):
        window(front, u, 1.9, w=1.0, h=2.4)
    right = ('right', x1)
    for u in (-0.4, 1.4, 3.0):
        window(right, u, 1.9, w=1.0, h=2.4)
    for x in (-4.4, 4.4):
        bush((x, -4.2, 0.4), 0.55)
    lamp((-3.6, -4.4, 0))
    lamp((3.6, -4.4, 0))


def market():
    plot_base('paving', path=False)
    wood = plain('beam', '#7a5132', 0.7)
    roof = tiles('greentiles', '#4f7f5a', '#456f4f')
    x0, x1, y0, y1 = -4.0, 4.0, -3.2, 3.6
    # open hall: posts, beams, roof
    for x in (x0, 0, x1):
        for y in (y0, (y0 + y1) / 2, y1):
            box((x, y, 2.0), (0.35, 0.35, 4.0), wood, 0.03)
            box((x, y, 0.1), (0.6, 0.6, 0.2), stone('postbase', '#a39a8a', '#958c7d'), 0.02)
    for y in (y0, (y0 + y1) / 2, y1):
        box((0, y, 4.05), (x1 - x0 + 0.4, 0.3, 0.3), wood, 0.02)
    for x in (x0, 0, x1):
        box((x, (y0 + y1) / 2, 4.05), (0.3, y1 - y0 + 0.4, 0.3), wood, 0.02)
    gable(x0, x1, y0, y1, 4.2, 2.0, roof, over=0.6)
    gable_ends(x0, x1, y0, y1, 4.2, 2.0, plain('hallgable', '#e8dcc2', 0.9))
    # stalls with awnings and produce
    produce = [('#e63946', 0.14), ('#f4a261', 0.15), ('#90be6d', 0.13), ('#f9c74f', 0.12), ('#7b2cbf', 0.1), ('#2a9d8f', 0.13)]
    cloth = [('#e76f51', '#fff4e0'), ('#2a9d8f', '#fff4e0'), ('#e9c46a', '#fff4e0'), ('#457b9d', '#fff4e0')]
    import random
    rnd = random.Random(5)
    for i, (sx, sy) in enumerate([(-2.0, -1.9), (2.0, -1.9), (-2.0, 1.9), (2.0, 1.9)]):
        box((sx, sy, 0.5), (2.6, 1.3, 1.0), plain('stall', '#9b6a43', 0.7), 0.03)
        box((sx, sy - 0.1, 1.05), (2.7, 1.4, 0.1), plain('stalltop', '#b98656', 0.7), 0.02)
        for k in range(3):
            cx = sx - 0.85 + k * 0.85
            box((cx, sy - 0.15, 1.22), (0.75, 0.9, 0.25), plain('crate', '#c59a63', 0.8), 0.02)
            col, r = produce[(i * 3 + k) % len(produce)]
            m = plain('fruit%d' % ((i * 3 + k) % len(produce)), col, 0.45)
            for j in range(7):
                sphere((cx + rnd.uniform(-0.25, 0.25), sy - 0.15 + rnd.uniform(-0.3, 0.3), 1.42 + rnd.uniform(0, 0.12)), r, m)
        c1, c2 = cloth[i]
        aw = stripes('stallaw%d' % i, c1, c2, 7)
        o = mesh([(sx - 1.5, sy + 0.6, 2.6), (sx + 1.5, sy + 0.6, 2.6), (sx + 1.5, sy - 1.1, 2.1), (sx - 1.5, sy - 1.1, 2.1)], [(0, 1, 2, 3)], aw)
        o.modifiers.new('t', 'SOLIDIFY').thickness = 0.05
        for s in (-1.4, 1.4):
            box((sx + s, sy - 1.05, 1.05), (0.07, 0.07, 2.1), wood, 0)
    # baskets and a cart outside
    for x in (-3.6, -2.8):
        cyl((x, -4.3, 0), 0.38, 0.45, plain('basket', '#b88a4e', 0.9), 16, r2=0.45)
        for j in range(5):
            sphere((x + rnd.uniform(-0.2, 0.2), -4.3 + rnd.uniform(-0.2, 0.2), 0.55), 0.13, plain('fruit0', '#e63946', 0.45))
    lamp((3.9, -4.3, 0))


def school():
    plot_base()
    walls = brick('schoolbrick', '#b4543f', '#9e4836', scale=3.6)
    roof = tiles('greytiles', '#6d6a66', '#5f5c58')
    trim = plain('trim', '#f4efe4', 0.6)
    x0, x1, y0, y1 = -4.0, 4.0, -1.6, 3.4
    box((0, (y0 + y1) / 2, 3.0), (x1 - x0, y1 - y0, 6.0), walls, 0.03)
    for z in (0.3, 3.05, 6.0):
        box((0, (y0 + y1) / 2, z), (x1 - x0 + 0.08, y1 - y0 + 0.08, 0.2), trim, 0.01)
    gable(x0, x1, y0, y1, 6.1, 2.0, roof, over=0.3)
    gable_ends(x0, x1, y0, y1, 6.1, 2.0, walls)
    # central front gable with clock
    box((0, y0 - 0.3, 3.4), (2.6, 0.6, 6.8), walls, 0.03)
    gable_ends(-1.3, 1.3, y0 - 0.6, y0 + 0.4, 6.8, 1.4, walls, along='y')
    gable(-1.3, 1.3, y0 - 0.6, y0 + 1.4, 6.8, 1.4, roof, over=0.2, along='y')
    clock(('front', y0 - 0.6), 0, 5.6, 0.6)
    front = ('front', y0 - 0.6)
    door(front, 0, w=1.6, h=2.4, mat=plain('schooldoor', '#2f5f8a', 0.5))
    box((0, y0 - 1.1, 0.12), (2.8, 1.0, 0.24), stone('step', '#b8b0a2', '#aaa294'), 0.02)
    for u in (-3.0, -1.9, 1.9, 3.0):
        for z in (1.0, 3.8):
            window(('front', y0), u, z, w=0.8, h=1.6, frame=trim)
    for u in (-0.6, 0.8, 2.2):
        for z in (1.0, 3.8):
            window(('right', x1), u, z, w=0.8, h=1.6, frame=trim)
    # flagpole and a playground corner
    cyl((-4.3, -4.2, 0), 0.06, 6.5, plain('pole', '#d9dcdf', 0.3, 0.9), 10)
    o = mesh([(-4.25, -4.2, 6.3), (-4.25 + 1.4, -4.2, 6.0), (-4.25, -4.2, 5.4)], [(0, 1, 2)], plain('flag', '#d62828', 0.6))
    o.modifiers.new('t', 'SOLIDIFY').thickness = 0.02
    box((3.6, -3.8, 0.04), (2.2, 1.6, 0.04), plain('sand', '#e8d39a', 0.95), 0)
    for x in (2.8, 4.2):
        box((x, -3.4, 1.0), (0.1, 0.1, 2.0), plain('swing', '#e07a2f', 0.5), 0)
    box((3.5, -3.4, 2.0), (1.6, 0.12, 0.12), plain('swing', '#e07a2f', 0.5), 0)
    tree((-3.8, 3.9, 0), 5.0, 1.5, 7)
    bush((2.0, -4.3, 0.4), 0.5)


def park():
    plot_base(path=False)
    # paths cross in the middle around a fountain
    box((0, 0, 0.03), (9.6, 1.4, 0.04), paving(), 0)
    box((0, 0, 0.03), (1.4, 9.6, 0.04), paving(), 0)
    st = stone('fountain', '#cfc6b4', '#c2b9a6')
    cyl((0, 0, 0), 1.7, 0.6, st, 40)
    cyl((0, 0, 0.45), 1.45, 0.2, plain('water', '#4f9fd1', 0.05, coat=1.0), 40)
    cyl((0, 0, 0.5), 0.3, 1.4, st, 20)
    cyl((0, 0, 1.9), 0.75, 0.2, st, 30)
    cyl((0, 0, 2.0), 0.6, 0.12, plain('water', '#4f9fd1', 0.05, coat=1.0), 30)
    sphere((0, 0, 2.5), 0.25, plain('spray', '#cfeaff', 0.1, emit=0.3), (1, 1, 1.8))
    for (x, y, s) in [(-3.3, 3.2, 1), (3.3, 3.4, 2), (-3.5, -3.3, 3), (0.2, 3.8, 4)]:
        tree((x, y, 0), 4.6 + s * 0.3, 1.5, s)
    for (x, y) in [(-2.4, -1.4), (2.4, -1.4)]:
        bench((x, y, 0))
    for (x, y, s) in [(-1.8, 2.3, 5), (1.9, 2.4, 6), (-1.6, -2.6, 7), (1.9, -2.6, 8)]:
        flowers((x, y, 0), 9, 0.7, s)
    lamp((1.1, -1.1, 0))
    lamp((-1.1, 1.1, 0))
    hedge((-4.4, 0.0, 0.35), (0.6, 7.0, 0.7))


def tower():
    plot_base('paving', path=False)
    walls = stone('towerstone', '#c9bca2', '#b9ab8f')
    roof = tiles('darkslate', '#3f4752', '#363d47')
    s = 3.2
    box((0, 0, 0.3), (s + 1.0, s + 1.0, 0.6), stone('plinth', '#9a8f80', '#8a8072'), 0.03)
    box((0, 0, 6.0), (s, s, 11.4), walls, 0.03)
    for z in (4.0, 8.0, 11.7):
        box((0, 0, z), (s + 0.3, s + 0.3, 0.3), walls, 0.02)
    # belfry: open arches (dark recesses) and corner pillars
    box((0, 0, 13.3), (s - 0.2, s - 0.2, 3.0), plain('belfrydark', '#2a2622', 0.9), 0)
    for x in (-1, 1):
        for y in (-1, 1):
            box((x * (s / 2 - 0.25), y * (s / 2 - 0.25), 13.3), (0.5, 0.5, 3.0), walls, 0.02)
    box((0, 0, 14.95), (s + 0.4, s + 0.4, 0.35), walls, 0.02)
    sphere((0, 0, 13.1), 0.7, plain('bell', '#b7892e', 0.3, 1.0), (1, 1, 1.1))
    hip(-s / 2, s / 2, -s / 2, s / 2, 15.1, 3.6, roof, over=0.35)
    cyl((0, 0, 18.6), 0.05, 1.2, plain('gold', '#c9a13b', 0.3, 1.0), 8)
    clock(('front', -s / 2), 0, 9.9, 1.05)
    clock(('right', s / 2), 0, 9.9, 1.05)
    door(('front', -s / 2), 0, w=1.3, h=2.4, z=0.6, mat=plain('libdoor', '#4a2f1f', 0.5))
    for z in (4.9, 6.9):
        window(('front', -s / 2), 0, z, w=0.6, h=1.2, sill=False)
        window(('right', s / 2), 0, z, w=0.6, h=1.2, sill=False)
    for (x, y) in [(-3.5, -3.5), (3.5, -3.5), (3.5, 3.5), (-3.5, 3.5)]:
        bush((x, y, 0.45), 0.6)
    lamp((-2.6, -3.6, 0))


def stadium():
    plot_base('grass', path=False)
    pitch = plain('pitch', '#4e9a3a', 0.9)
    line = plain('line', '#f6f6f2', 0.5)
    # field
    box((0, 0, 0.05), (6.0, 4.0, 0.06), pitch, 0)
    for i in range(6):
        box((-2.5 + i, 0, 0.085), (0.5, 3.9, 0.01), plain('pitch2', '#5aa845', 0.9), 0)
    for (c, s) in [((0, -1.95, 0.1), (6, 0.06, 0.02)), ((0, 1.95, 0.1), (6, 0.06, 0.02)),
                   ((-2.97, 0, 0.1), (0.06, 3.9, 0.02)), ((2.97, 0, 0.1), (0.06, 3.9, 0.02)),
                   ((0, 0, 0.1), (0.06, 3.9, 0.02))]:
        box(c, s, line, 0)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.7, minor_radius=0.03, location=(0, 0, 0.1))
    bpy.context.object.data.materials.append(line)
    for x in (-3.0, 3.0):
        g = plain('goal', '#ffffff', 0.4)
        box((x, -0.6, 0.5), (0.08, 0.08, 1.0), g, 0)
        box((x, 0.6, 0.5), (0.08, 0.08, 1.0), g, 0)
        box((x, 0, 1.0), (0.08, 1.28, 0.08), g, 0)
    # stands: stepped seating on the back and left, low wall at the front
    seats = [plain('seatred', '#c0392b', 0.5), plain('seatblue', '#2e6fb8', 0.5)]
    conc = plain('concrete', '#c7c3bb', 0.9)
    for i in range(5):
        box((0, 2.6 + i * 0.45, 0.25 + i * 0.4), (7.6, 0.45, 0.5 + i * 0.8), conc, 0.01)
        box((0, 2.5 + i * 0.45, 0.52 + i * 0.4 + i * 0.4), (7.4, 0.3, 0.12), seats[i % 2], 0.01)
        box((-3.6 - i * 0.45, 0, 0.25 + i * 0.4), (0.45, 5.2, 0.5 + i * 0.8), conc, 0.01)
        box((-3.5 - i * 0.45, 0, 0.52 + i * 0.4 + i * 0.4), (0.3, 5.0, 0.12), seats[(i + 1) % 2], 0.01)
    # roof over the back stand
    box((0, 3.6, 4.6), (8.4, 2.8, 0.15), plain('canopy', '#e8e8e8', 0.5, 0.2), 0.02)
    for x in (-3.8, 0, 3.8):
        box((x, 4.7, 2.3), (0.15, 0.15, 4.6), plain('pole', '#d9dcdf', 0.3, 0.9), 0)
    box((3.4, -2.6, 0.35), (2.4, 0.15, 0.7), plain('boards', '#1f5f9e', 0.5), 0.01)
    box((-0.4, -2.6, 0.35), (2.4, 0.15, 0.7), plain('boards2', '#f2b632', 0.5), 0.01)
    # floodlights
    for (x, y) in [(-4.4, -4.4), (4.4, 4.4), (-4.4, 4.4)]:
        cyl((x, y, 0), 0.1, 6.5, plain('pole', '#d9dcdf', 0.3, 0.9), 10)
        box((x, y, 6.7), (1.0, 0.25, 0.6), plain('floods', '#fffbe6', 0.3, emit=2.0), 0.02)
    flowers((3.5, -4.3, 0), 8, 0.8, 9)


def _block(x0, x1, y0, y1, h, mat, z=0.0):
    box(((x0 + x1) / 2, (y0 + y1) / 2, z + h / 2), (x1 - x0, y1 - y0, h), mat, 0.03)


def _flat_roof(x0, x1, y0, y1, z, mat=None):
    mat = mat or plain('flatroof', '#7d7f84', 0.9)
    _block(x0 - 0.15, x1 + 0.15, y0 - 0.15, y1 + 0.15, 0.3, mat, z)


def _awning(x0, x1, y, z, c1, c2, depth=1.4):
    aw = stripes('aw' + c1, c1, c2, 9)
    o = mesh([(x0, y, z), (x1, y, z), (x1, y - depth, z - 0.5), (x0, y - depth, z - 0.5)], [(0, 1, 2, 3)], aw)
    o.modifiers.new('t', 'SOLIDIFY').thickness = 0.06


def _sign(x, y, z, w, color, h=0.8):
    box((x, y - 0.1, z), (w, 0.14, h), plain('sign' + color, color, 0.4), 0.03)
    box((x, y - 0.19, z), (w * 0.8, 0.04, h * 0.35), plain('signtext', '#f8f4ea', 0.4, emit=0.4), 0.0)


def cafe():
    plot_base('paving')
    walls = plaster('mint', '#bfe3cf')
    x0, x1, y0, y1 = -3.4, 3.4, -1.6, 3.4
    _block(x0, x1, y0, y1, 4.4, walls)
    gable_ends(x0, x1, y0, y1, 4.4, 1.8, walls)
    gable(x0, x1, y0, y1, 4.4, 1.8, tiles('cafetiles', '#4f6d7a', '#445f6a'))
    front = ('front', y0)
    box((-1.2, y0 - 0.05, 1.5), (3.8, 0.12, 2.2), FRAME, 0.01)
    box((-1.2, y0 - 0.09, 1.5), (3.6, 0.1, 2.0), GLASS, 0.0)
    door(front, 2.2, glass=True)
    _awning(x0 - 0.1, x1 + 0.1, y0, 3.1, '#2f6e57', '#f3efe4')
    _sign(0, y0, 3.7, 3.2, '#2f2a26')
    sphere((-1.4, y0 - 0.32, 3.7), 0.28, plain('cup', '#f4f1ea', 0.3), (1, 0.6, 0.8))
    for u in (-0.8, 1.8):
        window(('right', x1), u, 1.4)
    umb = stripes('umb', '#e76f51', '#fff6e8', 8)
    for x in (-2.6, 0.0, 2.6):
        cyl((x, -3.5, 0), 0.06, 2.4, plain('iron', '#2f3336', 0.4, 0.8), 8)
        cyl((x, -3.5, 2.3), 1.1, 0.5, umb, 16, r2=0.05)
        cyl((x, -3.5, 0.95), 0.5, 0.06, plain('tabletop', '#f4f1ea', 0.4), 20)
        for s in (-0.8, 0.8):
            cyl((x + s, -3.5, 0), 0.25, 0.55, plain('chair', '#2f6e57', 0.5), 12)
    bush((-4.1, 3.6, 0.4), 0.55)
    bush((4.1, 3.6, 0.4), 0.55)


def post_office():
    plot_base('paving')
    walls = brick('postbrick', '#c9a26b', '#b38f5c')
    x0, x1, y0, y1 = -3.6, 3.6, -2.0, 3.4
    _block(x0, x1, y0, y1, 5.4, walls)
    hip(x0, x1, y0, y1, 5.4, 1.8, tiles('posttiles', '#3a5a8c', '#324e7a'))
    front = ('front', y0)
    door(front, 0, w=1.6, glass=True)
    for u in (-2.4, 2.4):
        window(front, u, 1.3)
        window(front, u, 3.6, h=1.1)
    window(front, 0, 3.6, h=1.1)
    for u in (-1.0, 1.8):
        window(('right', x1), u, 1.3)
    _sign(0, y0, 2.9, 2.8, '#f2b632', 0.6)
    # post box and a parked van
    cyl((2.8, -3.6, 0), 0.35, 1.3, plain('postbox', '#d7322d', 0.4), 20)
    sphere((2.8, -3.6, 1.3), 0.35, plain('postbox', '#d7322d', 0.4), (1, 1, 0.5))
    van = plain('van', '#f2b632', 0.4)
    box((-2.2, -3.9, 0.9), (3.0, 1.4, 1.4), van, 0.2)
    box((-0.9, -3.9, 0.7), (0.9, 1.35, 1.0), van, 0.2)
    box((-0.55, -3.9, 1.15), (0.1, 1.2, 0.5), GLASS, 0)
    for x in (-3.2, -1.2):
        for y in (-4.6, -3.2):
            bpy.ops.mesh.primitive_cylinder_add(vertices=20, radius=0.35, depth=0.25, location=(x, y, 0.35), rotation=(math.pi / 2, 0, 0))
            bpy.context.object.data.materials.append(plain('tyre', '#1d1d1f', 0.8))


def fire_station():
    plot_base('paving')
    walls = brick('firebrick', '#b23b2e', '#9a3327')
    x0, x1, y0, y1 = -3.8, 3.8, -2.2, 3.4
    _block(x0, x1, y0, y1, 5.6, walls)
    _flat_roof(x0, x1, y0, y1, 5.6)
    for u in (-1.8, 1.8):
        box((u, y0 - 0.05, 1.6), (2.8, 0.12, 3.2), plain('garage', '#e9e4da', 0.5), 0.02)
        for k in range(5):
            box((u, y0 - 0.12, 0.4 + k * 0.6), (2.6, 0.04, 0.06), plain('slat', '#bdb7ac', 0.5), 0)
    for u in (-2.4, 0, 2.4):
        window(('front', y0), u, 4.0, h=1.0)
    _sign(0, y0, 3.55, 4.0, '#1f2a44', 0.6)
    # hose tower
    _block(2.6, 3.8, 1.8, 3.4, 8.6, walls)
    hip(2.6, 3.8, 1.8, 3.4, 8.6, 1.0, plain('towerroof', '#3a3d42', 0.6), over=0.15)
    # fire engine
    red = plain('engine', '#d7322d', 0.35, 0.2)
    box((-1.8, -4.1, 0.95), (3.6, 1.4, 1.3), red, 0.15)
    box((-3.3, -4.1, 1.15), (1.0, 1.35, 1.7), red, 0.15)
    box((-3.82, -4.1, 1.5), (0.1, 1.2, 0.6), GLASS, 0)
    box((-1.6, -4.1, 1.75), (3.0, 0.3, 0.12), plain('ladder', '#c9ccd2', 0.3, 0.9), 0)
    box((-3.3, -4.1, 2.08), (0.4, 0.8, 0.14), plain('siren', '#5bb6ff', 0.2, emit=2), 0.02)
    for x in (-3.2, -0.6):
        for y in (-4.8, -3.4):
            bpy.ops.mesh.primitive_cylinder_add(vertices=20, radius=0.38, depth=0.25, location=(x, y, 0.38), rotation=(math.pi / 2, 0, 0))
            bpy.context.object.data.materials.append(plain('tyre', '#1d1d1f', 0.8))
    cyl((3.4, -3.8, 0), 0.22, 0.8, plain('hydrant', '#f2b632', 0.4), 12)
    # side windows (repeated on the left by back_sides) and the crew door
    for u in (-1.2, 0.6):
        window(('right', x1), u, 4.0, h=1.0)
    window(('right', x1), -1.2, 1.3, h=1.3)
    door(('right', x1), 0.6, w=1.1, mat=plain('reddoor', '#a32a22', 0.5))
    # left wall: the station's round badge and a hose reel
    gold = plain('gold', '#e0b040', 0.3, 0.9)
    bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=0.9, depth=0.1, location=(x0 - 0.06, 0.6, 3.9), rotation=(0, math.pi / 2, 0))
    bpy.context.object.data.materials.append(gold)
    bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=0.72, depth=0.1, location=(x0 - 0.12, 0.6, 3.9), rotation=(0, math.pi / 2, 0))
    bpy.context.object.data.materials.append(red)
    # a flame on the badge: an orange teardrop with a yellow heart
    for r, z, c, k in ((0.32, 3.72, '#ff8a1e', 0), (0.2, 4.08, '#ff8a1e', 1), (0.18, 3.7, '#ffd23a', 2)):
        bpy.ops.mesh.primitive_cone_add(vertices=24, radius1=r, radius2=0, depth=r * 3.2,
                                        location=(x0 - 0.2 - k * 0.03, 0.6, z + r * 0.9))
        bpy.context.object.scale.x = 0.25
        bpy.context.object.data.materials.append(plain('flame%d' % k, c, 0.4, emit=0.6))
        sphere((x0 - 0.2 - k * 0.03, 0.6, z), r, plain('flameb%d' % k, c, 0.4, emit=0.6), (0.25, 1, 1))
    box((x0 - 0.15, -0.9, 1.6), (0.2, 1.4, 1.0), plain('hosebox', '#c9ccd2', 0.4, 0.6), 0.05)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.38, minor_radius=0.1, location=(x0 - 0.3, -0.9, 1.6), rotation=(0, math.pi / 2, 0))
    bpy.context.object.data.materials.append(red)
    # back wall: an iron ladder up to the roof
    iron = plain('iron', '#2f3336', 0.4, 0.8)
    for u in (-2.0, -1.3):
        box((u, y1 + 0.2, 3.0), (0.08, 0.08, 6.0), iron, 0)
    for k in range(11):
        box((-1.65, y1 + 0.2, 0.6 + k * 0.5), (0.7, 0.06, 0.06), iron, 0)
    # roof: a beacon and a vent
    box((-1.5, 1.0, 5.9), (1.2, 1.0, 0.5), plain('vent', '#9aa0a6', 0.4, 0.5), 0.05)
    cyl((0.6, 0.6, 5.7), 0.25, 0.35, plain('beacon', '#ff4a3a', 0.2, emit=3), 16)


def cinema():
    plot_base('paving')
    walls = plaster('plum', '#5a3d6b')
    x0, x1, y0, y1 = -3.8, 3.8, -1.8, 3.8
    _block(x0, x1, y0, y1, 6.4, walls)
    _flat_roof(x0, x1, y0, y1, 6.4, plain('cinroof', '#3b2847', 0.8))
    # marquee with bulbs
    box((0, y0 - 0.8, 3.4), (6.4, 1.6, 0.6), plain('marquee', '#f4f1ea', 0.4), 0.05)
    bulb = plain('bulb', '#ffe9a8', 0.3, emit=4)
    for i in range(16):
        sphere((-3.0 + i * 0.4, y0 - 1.62, 3.4), 0.08, bulb)
    box((0, y0 - 0.08, 5.1), (2.2, 0.16, 2.0), plain('screenbill', '#d7322d', 0.4, emit=0.3), 0.04)
    box((0, y0 - 0.18, 5.1), (1.8, 0.04, 0.4), plain('billtext', '#ffe9a8', 0.3, emit=1.5), 0)
    door(('front', y0), -1.0, glass=True)
    door(('front', y0), 1.0, glass=True)
    for u in (-2.8, 2.8):
        box((u, y0 - 0.06, 1.5), (1.0, 0.1, 1.6), plain('poster%d' % (u > 0), '#2e86c1' if u > 0 else '#f39c12', 0.4, emit=0.4), 0.02)
    for u in (0.0, 2.2):
        window(('right', x1), u, 4.4, h=1.0)
    for x in (-3.5, 3.5):
        lamp((x, -3.8, 0))
    # film posters on both side walls, lit
    frame = plain('posterframe', '#c9a13b', 0.3, 0.9)
    cols = ['#e74c3c', '#27ae60', '#8e44ad', '#2e86c1', '#f39c12', '#16a085']
    for i, u in enumerate((-0.6, 1.2, 3.0)):
        for side, x, k in (('right', x1, 1), ('left', x0, -1)):
            box((x + k * 0.05, u, 1.7), (0.08, 1.2, 1.8), frame, 0.02)
            c = cols[i + (3 if side == 'left' else 0)]
            box((x + k * 0.1, u, 1.7), (0.04, 1.0, 1.6), plain('film%s%d' % (side, i), c, 0.4, emit=0.5), 0)
    for u in (0.0, 2.2):
        window(('left', x0), u, 4.4, h=1.0)
    # vertical blade sign on the front-left corner
    box((x0 - 0.5, y0 + 0.6, 4.6), (0.9, 0.2, 3.2), plain('blade', '#d7322d', 0.4, emit=0.4), 0.05)
    for i in range(7):
        sphere((x0 - 0.5, y0 + 0.47, 3.3 + i * 0.43), 0.09, bulb)
    # back: fire exit with a green sign and steps
    door(('back', y1), -1.6, w=1.6, mat=plain('exitdoor', '#4a4f57', 0.4, 0.5))
    box((-1.6, y1 + 0.45, 0.15), (2.2, 0.9, 0.3), plain('step', '#cfc8bb', 0.6), 0.02)
    box((-1.6, y1 + 0.06, 2.75), (0.9, 0.08, 0.35), plain('exitsign', '#2ecc71', 0.3, emit=2.5), 0.02)
    box((1.8, y1 + 0.3, 1.0), (1.4, 0.6, 2.0), plain('bins', '#3d6b4a', 0.6), 0.05)
    # roof: air conditioning units
    for x in (-2.0, 1.2):
        box((x, 1.8, 6.85), (1.4, 1.0, 0.8), plain('acunit', '#c7cbd0', 0.4, 0.4), 0.05)
        cyl((x, 1.8, 7.25), 0.35, 0.04, plain('fan', '#555a60', 0.5), 20)


def hospital():
    plot_base('paving')
    walls = plaster('white', '#f4f4f1', 0.03)
    x0, x1, y0, y1 = -3.8, 3.8, -1.8, 3.6
    _block(x0, x1, y0, y1, 7.6, walls)
    _flat_roof(x0, x1, y0, y1, 7.6)
    for z in (1.4, 3.6, 5.8):
        for u in (-2.6, -1.3, 1.3, 2.6):
            window(('front', y0), u, z, w=0.9, h=1.1, sill=False)
        for u in (-0.8, 0.8, 2.4):
            window(('right', x1), u, z, w=0.9, h=1.1, sill=False)
    door(('front', y0), 0, w=1.8, glass=True)
    box((0, y0 - 1.0, 2.8), (3.0, 2.0, 0.2), walls, 0.03)
    for x in (-1.3, 1.3):
        cyl((x, y0 - 1.8, 0), 0.08, 2.8, walls, 10)
    red = plain('cross', '#e63946', 0.4, emit=0.6)
    box((0, y0 - 0.1, 6.6), (1.4, 0.14, 0.4), red, 0)
    box((0, y0 - 0.1, 6.6), (0.4, 0.14, 1.4), red, 0)
    # ambulance
    amb = plain('ambulance', '#fafafa', 0.35)
    box((2.4, -4.0, 1.0), (2.6, 1.3, 1.5), amb, 0.15)
    box((2.4, -4.66, 1.1), (2.0, 0.04, 0.3), red, 0)
    box((2.4, -4.0, 1.85), (0.5, 0.6, 0.14), plain('siren', '#5bb6ff', 0.2, emit=2), 0.02)
    for x in (1.6, 3.2):
        for y in (-4.6, -3.4):
            bpy.ops.mesh.primitive_cylinder_add(vertices=20, radius=0.32, depth=0.22, location=(x, y, 0.32), rotation=(math.pi / 2, 0, 0))
            bpy.context.object.data.materials.append(plain('tyre', '#1d1d1f', 0.8))
    tree((-3.8, -3.8, 0), 3.5, 1.1, 7)


def hotel():
    plot_base('paving')
    walls = plaster('sand', '#e8d5b0')
    x0, x1, y0, y1 = -3.4, 3.4, -1.6, 3.6
    _block(x0, x1, y0, y1, 10.0, walls)
    _flat_roof(x0, x1, y0, y1, 10.0, plain('hotelroof', '#6b5a48', 0.8))
    rail = plain('rail', '#3b3f45', 0.4, 0.8)
    for z in (2.6, 5.0, 7.4):
        for u in (-2.0, 0.0, 2.0):
            window(('front', y0), u, z, w=1.1, h=1.5, sill=False)
            box((u, y0 - 0.45, z - 0.05), (1.6, 0.8, 0.1), walls, 0.02)
            box((u, y0 - 0.85, z + 0.4), (1.6, 0.04, 0.8), rail, 0)
        for u in (-0.4, 2.0):
            window(('right', x1), u, z, w=1.1, h=1.5, sill=False)
    door(('front', y0), 0, w=1.8, glass=True)
    _awning(-1.6, 1.6, y0, 2.4, '#7b1e2b', '#7b1e2b', 1.8)
    for u in (-2.2, 2.2):
        window(('front', y0), u, 0.8, w=1.2, h=1.4)
    _sign(0, y0, 9.2, 3.4, '#7b1e2b', 0.9)
    for x in (-2.6, 2.6):
        cyl((x, -3.4, 0), 0.4, 0.7, stone('pot', '#b8b0a2', '#aaa294'), 16)
        sphere((x, -3.4, 1.1), 0.55, plain('topiary', '#3f7a32', 0.9))


def museum():
    plot_base('paving')
    marble = stone('marble', '#efeae0', '#e2dccd')
    x0, x1, y0, y1 = -3.8, 3.8, -1.0, 3.6
    for k, (dz, w) in enumerate([(0.0, 8.6), (0.3, 8.2), (0.6, 7.8)]):
        box((0, 0.8, dz + 0.15), (w, 6.4 - k * 0.3, 0.3), marble, 0.02)
    _block(x0, x1, y0, y1, 5.0, marble, 0.9)
    for i in range(6):
        x = x0 + 0.5 + i * (x1 - x0 - 1.0) / 5
        cyl((x, y0 - 1.2, 0.9), 0.3, 4.6, marble, 20)
        box((x, y0 - 1.2, 5.6), (0.8, 0.8, 0.3), marble, 0.02)
    box((0, 0.3, 6.1), (x1 - x0 + 0.6, y1 - y0 + 2.6, 0.8), marble, 0.03)
    mesh([(x0 - 0.3, y0 - 2.0, 6.5), (x1 + 0.3, y0 - 2.0, 6.5), (0, y0 - 2.0, 8.2)], [(0, 1, 2)], marble)
    gable(x0, x1, y0 - 1.7, y1, 6.5, 1.7, tiles('museumroof', '#8f9aa3', '#7f8a93'))
    door(('front', y0), 0, w=1.8, h=3.0, z=0.9, mat=plain('bronze', '#7a5a2e', 0.4, 0.8))
    for x in (-3.4, 3.4):
        box((x, -4.0, 0.5), (0.9, 0.9, 1.0), marble, 0.03)
        sphere((x, -4.0, 1.4), 0.4, plain('statue', '#7f9a8a', 0.5, 0.6))


def town_hall():
    plot_base('paving')
    walls = stone('hallstone', '#d9c7a3', '#cbb894')
    roof = tiles('hallroof', '#2f5a46', '#284e3c')
    x0, x1, y0, y1 = -4.0, 4.0, -1.6, 3.6
    _block(x0, x1, y0, y1, 6.0, walls)
    hip(x0, x1, y0, y1, 6.0, 1.8, roof)
    for u in (-3.0, -1.6, 1.6, 3.0):
        window(('front', y0), u, 1.2, w=0.9, h=1.6)
        window(('front', y0), u, 3.8, w=0.9, h=1.4)
    for u in (-0.6, 1.0, 2.6):
        window(('right', x1), u, 1.2, w=0.9, h=1.6)
        window(('right', x1), u, 3.8, w=0.9, h=1.4)
    door(('front', y0), 0, w=1.6, h=2.6)
    box((0, y0 - 0.6, 0.15), (3.2, 1.2, 0.3), walls, 0.02)
    # clock tower and dome
    _block(-1.0, 1.0, -0.2, 1.8, 3.6, walls, 6.0)
    clock(('front', -0.2), 0, 8.0, 0.65)
    cyl((0, 0.8, 9.6), 1.0, 0.4, walls, 32)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1.0, segments=32, ring_count=16, location=(0, 0.8, 10.0))
    o = bpy.context.object
    o.scale.z = 1.2
    o.data.materials.append(plain('dome', '#c9a13b', 0.3, 1.0))
    cyl((0, 0.8, 11.1), 0.04, 1.2, plain('iron', '#2f3336', 0.4, 0.8), 6)
    box((0.35, 0.8, 12.0), (0.6, 0.04, 0.4), plain('hallflag', '#d7322d', 0.6), 0)
    for x in (-3.4, 3.4):
        hedge((x, -3.6, 0.4), (1.6, 0.8, 0.8))
    flowers((-3.4, -4.3, 0), 8, 0.8, 5)
    flowers((3.4, -4.3, 0), 8, 0.8, 6)


BUILDINGS = {
    'cafe': cafe, 'post_office': post_office, 'fire_station': fire_station, 'cinema': cinema,
    'hospital': hospital, 'hotel': hotel, 'museum': museum, 'town_hall': town_hall,
    'house': house, 'bakery': bakery, 'library': library, 'market': market,
    'school': school, 'park': park, 'tower': tower, 'stadium': stadium,
}

# ------------------------------------------------------------- render


def stage():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = 'BLENDER_EEVEE_NEXT'
    sc.eevee.taa_render_samples = 64
    try:
        sc.eevee.use_shadows = True
        sc.eevee.use_raytracing = True
    except AttributeError:
        pass
    sc.render.film_transparent = True
    sc.render.resolution_x = sc.render.resolution_y = 1100
    sc.view_settings.view_transform = 'AgX'
    sc.view_settings.look = 'AgX - Medium High Contrast'
    w = bpy.data.worlds.new('w')
    w.use_nodes = True
    bg = w.node_tree.nodes['Background']
    bg.inputs['Color'].default_value = (0.75, 0.82, 0.95, 1)
    bg.inputs['Strength'].default_value = 0.9
    sc.world = w


def camera_and_light():
    objs = [o for o in bpy.data.objects if o.type == 'MESH']
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    e, a = math.radians(30), math.radians(45)
    d = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
    cam_data = bpy.data.cameras.new('cam')
    cam_data.type = 'ORTHO'
    cam = bpy.data.objects.new('cam', cam_data)
    bpy.context.scene.collection.objects.link(cam)
    cam.location = d * 80
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam
    bpy.context.view_layer.update()
    inv = cam.matrix_world.inverted()
    xs, ys = [], []
    for p in pts:
        q = inv @ p
        xs.append(q.x)
        ys.append(q.y)
    cam_data.ortho_scale = max(max(xs) - min(xs), max(ys) - min(ys)) * 1.06
    cam_data.shift_x = (max(xs) + min(xs)) / 2 / cam_data.ortho_scale
    cam_data.shift_y = (max(ys) + min(ys)) / 2 / cam_data.ortho_scale
    cam_data.clip_end = 300
    sun = bpy.data.lights.new('sun', 'SUN')
    sun.energy = 4.0
    sun.angle = math.radians(6)
    sun.color = (1.0, 0.95, 0.87)
    so = bpy.data.objects.new('sun', sun)
    so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    bpy.context.scene.collection.objects.link(so)
    fill = bpy.data.lights.new('fill', 'SUN')
    fill.energy = 0.8
    fo = bpy.data.objects.new('fill', fill)
    fo.rotation_euler = (math.radians(60), 0, math.radians(130))
    bpy.context.scene.collection.objects.link(fo)


def main():
    global GLASS, FRAME
    os.makedirs(OUT, exist_ok=True)
    jobs = [(n, b, k) for n, b in BUILDINGS.items() for k in range(4)]
    for base, build, turn in jobs:
        if ONLY and base not in ONLY:
            continue
        name = base if turn == 0 else f'{base}_r{turn}'
        stage()
        _mats.clear()
        GLASS = plain('glass', '#25364a', 0.08, 0.0, coat=1.0)
        FRAME = plain('frame', '#f4f1ea', 0.5)
        REC.clear()
        build()
        back_sides()
        if turn:
            from mathutils import Matrix
            rz = Matrix.Rotation(math.radians(-90 * turn), 4, 'Z')
            bpy.context.view_layer.update()
            for o in [o for o in bpy.data.objects if o.parent is None]:
                o.matrix_world = rz @ o.matrix_world
        camera_and_light()
        bpy.context.scene.render.filepath = os.path.join(OUT, f'{name}.png')
        bpy.ops.render.render(write_still=True)
        # Where the plot's corners land in the picture, for tool/pack_town.py.
        from bpy_extras.object_utils import world_to_camera_view
        sc = bpy.context.scene
        res = sc.render.resolution_x
        corners = {}
        for key, (x, y) in {'left': (-5, -5), 'right': (5, 5), 'front': (5, -5), 'back': (-5, 5)}.items():
            v = world_to_camera_view(sc, sc.camera, Vector((x, y, -0.24)))
            corners[key] = (v.x * res, (1 - v.y) * res)
        with open(os.path.join(OUT, f'{name}.json'), 'w') as f:
            json.dump(corners, f)
        print('building', name)


if __name__ == '__main__':
    main()
