"""Life-like orchard trees: Poly Haven's scanned trees (CC0) with our own
fruit, in every season.

Usage (Blender 4.x, background):
    Blender -b -P tool/make_orchard.py -- <polyhaven-dir> <out-dir> [kind ...]

<polyhaven-dir> holds the 1k glTF downloads of tree_small_02,
island_tree_01, food_apple_01 and planter_pot_clay (polyhaven.com,
CC0). For each fruit tree it renders, from the orchard's camera:
    tree_<kind>          summer, with fruit
    tree_<kind>_leaf     summer, without fruit
    tree_<kind>_spring   in blossom
    tree_<kind>_autumn   turned leaves
    tree_<kind>_winter   bare
tool/pack_orchard.py trims and scales them into assets/worlds/fruit_garden/.
"""

import math
import os
import random
import sys

import bpy
import numpy as np
from mathutils import Vector

ARGS = sys.argv[sys.argv.index('--') + 1:]
PH, OUT = ARGS[0], ARGS[1]
ONLY = set(ARGS[2:])

# kind: model, z-rotation, (sx, sz), leaf hue shift/sat/value, fruit, pot
KINDS = {
    'apple': ('tree_small_02', 0, (1.0, 1.0), (0.0, 1.05, 1.0), 'apple', False),
    'orange': ('tree_small_02', 120, (1.15, 0.85), (0.02, 1.15, 0.85), 'orange', False),
    'cherry': ('tree_small_02', 240, (1.05, 1.05), (-0.01, 1.0, 1.05), 'cherry', False),
    'pear': ('tree_small_02', 60, (0.85, 1.15), (0.01, 0.95, 1.0), 'pear', False),
    'peach': ('tree_small_02', 180, (1.1, 0.95), (0.0, 1.1, 1.05), 'peach', False),
    'lemon': ('tree_small_02', 300, (0.9, 0.75), (0.02, 1.2, 0.95), 'lemon', True),
    'mango': ('tree_small_02', 30, (1.25, 0.9), (0.04, 1.3, 0.7), 'mango', False),
    'coconut': ('island_tree_01', 0, (1.0, 1.0), (0.0, 1.0, 1.0), 'coconut', False),
    'apricot': ('tree_small_02', 90, (1.05, 0.95), (0.01, 1.1, 1.05), 'apricot', False),
    'plum': ('tree_small_02', 210, (0.95, 1.05), (-0.01, 1.0, 0.95), 'plum', False),
    'fig': ('tree_small_02', 150, (1.25, 0.85), (0.03, 1.2, 0.85), 'fig', False),
    'pomegranate': ('tree_small_02', 330, (1.0, 0.9), (0.02, 1.15, 0.9), 'pomegranate', False),
    'mandarin': ('tree_small_02', 270, (1.1, 0.85), (0.02, 1.2, 0.85), 'mandarin', True),
}
SEASONS = ['', '_leaf', '_spring', '_autumn', '_winter', '_harvest']


def lin(h):
    h = h.lstrip('#')
    return tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)) + (1.0,)


def clear():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)


def stage():
    sc = bpy.context.scene
    sc.render.engine = 'BLENDER_EEVEE_NEXT'
    sc.eevee.taa_render_samples = 48
    sc.render.film_transparent = True
    sc.render.resolution_x = 760
    sc.render.resolution_y = 860
    sc.view_settings.view_transform = 'AgX'
    sc.view_settings.look = 'AgX - Medium High Contrast'
    w = sc.world or bpy.data.worlds.new('w')
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes['Background']
    bg.inputs['Color'].default_value = (0.62, 0.75, 0.95, 1)
    bg.inputs['Strength'].default_value = 1.1


def camera(height):
    cam = bpy.data.cameras.new('cam')
    cam.type = 'ORTHO'
    cam.ortho_scale = height * 1.3
    co = bpy.data.objects.new('cam', cam)
    bpy.context.collection.objects.link(co)
    target = Vector((0, 0, height * 0.5))
    d = Vector((0.0, -1.0, 0.3)).normalized()
    co.location = target + d * 30
    co.rotation_euler = (target - co.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = co
    sun = bpy.data.lights.new('sun', 'SUN')
    sun.energy = 4.0
    sun.angle = math.radians(8)
    sun.color = (1.0, 0.96, 0.88)
    so = bpy.data.objects.new('sun', sun)
    bpy.context.collection.objects.link(so)
    so.rotation_euler = (math.radians(50), math.radians(10), math.radians(-35))


def load_tree(model, rot, scale):
    bpy.ops.import_scene.gltf(filepath=os.path.join(PH, model, f'{model}_1k.gltf'))
    tree = [o for o in bpy.context.selected_objects if o.type == 'MESH'][0]
    tree.rotation_euler = (0, 0, math.radians(rot))
    tree.scale = (scale[0], scale[0], scale[1])
    bpy.context.view_layer.update()
    # stand it on the ground
    zs = [(tree.matrix_world @ Vector(c)).z for c in tree.bound_box]
    tree.location.z -= min(zs)
    bpy.context.view_layer.update()
    return tree


def leaf_slot(tree):
    for i, m in enumerate(tree.data.materials):
        if 'leaves' in m.name or 'leaf' in m.name:
            return i, m
    raise RuntimeError('no leaves')


def tint(mat, hue, sat, val):
    """Puts a hue/saturation node between the leaf texture and the shader."""
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    hs = nt.nodes.get('season') or nt.nodes.new('ShaderNodeHueSaturation')
    if hs.name != 'season':
        hs.name = 'season'
        src = bsdf.inputs['Base Color'].links[0].from_socket
        nt.links.new(src, hs.inputs['Color'])
        nt.links.new(hs.outputs['Color'], bsdf.inputs['Base Color'])
    hs.inputs['Hue'].default_value = 0.5 + hue
    hs.inputs['Saturation'].default_value = sat
    hs.inputs['Value'].default_value = val


def hide_leaves(mat, hidden):
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    a = bsdf.inputs['Alpha']
    if hidden:
        if a.links:
            mat['alpha_from'] = a.links[0].from_node.name
            nt.links.remove(a.links[0])
        a.default_value = 0.0
    elif 'alpha_from' in mat:
        node = nt.nodes[mat['alpha_from']]
        nt.links.new(node.outputs['Alpha'], a)
    else:
        a.default_value = 1.0


def canopy_points(tree, slot, n, seed, front=True):
    """Points spread over the outside of the leaves, facing the camera."""
    me = tree.data
    k = len(me.polygons)
    centers = np.empty(k * 3)
    me.polygons.foreach_get('center', centers)
    mats = np.empty(k, dtype=np.int32)
    me.polygons.foreach_get('material_index', mats)
    pts = centers.reshape(-1, 3)[mats == slot]
    mw = np.array(tree.matrix_world)
    pts = pts @ mw[:3, :3].T + mw[:3, 3]
    c = pts.mean(axis=0)
    d = pts - c
    r = np.linalg.norm(d[:, [0, 2]] * [1, 0.8], axis=1)
    outer = pts[(r > np.percentile(r, 55)) & ((d[:, 1] < 0) if front else True)]
    rng = random.Random(seed)
    chosen = []
    tries = 0
    while len(chosen) < n and tries < 4000:
        p = outer[rng.randrange(len(outer))]
        tries += 1
        if all(np.linalg.norm(p - q) > 0.33 for q in chosen):
            chosen.append(p)
    return chosen


def mat(name, color, rough=0.35, coat=0.3, ramp=None):
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes['Principled BSDF']
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Coat Weight'].default_value = coat
    if ramp:
        tc = nt.nodes.new('ShaderNodeTexCoord')
        sep = nt.nodes.new('ShaderNodeSeparateXYZ')
        cr = nt.nodes.new('ShaderNodeValToRGB')
        nt.links.new(tc.outputs['Object'], sep.inputs['Vector'])
        nt.links.new(sep.outputs['Z'], cr.inputs['Fac'])
        cr.color_ramp.elements[0].position = 0.25
        cr.color_ramp.elements[0].color = lin(ramp[0])
        cr.color_ramp.elements[1].position = 0.75
        cr.color_ramp.elements[1].color = lin(ramp[1])
        nt.links.new(cr.outputs['Color'], bsdf.inputs['Base Color'])
    else:
        bsdf.inputs['Base Color'].default_value = lin(color)
    return m


def sphere(r, m, scale=(1, 1, 1), shape=None):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=20, ring_count=12)
    o = bpy.context.object
    if shape:
        for v in o.data.vertices:
            v.co = shape(v.co, r)
    o.scale = scale
    bpy.ops.object.transform_apply(scale=True)
    bpy.ops.object.shade_smooth()
    o.data.materials.append(m)
    return o


def stem(length, at_top, parent_mesh_objs):
    bpy.ops.mesh.primitive_cylinder_add(radius=0.012, depth=length, location=(0, 0, at_top + length / 2), vertices=6)
    s = bpy.context.object
    s.data.materials.append(mat('stem', '#4e3a20', rough=0.8, coat=0))
    parent_mesh_objs.append(s)


def fruit_proto(kind):
    """One fruit, as a list of objects around the origin (hung below it)."""
    objs = []
    if kind == 'apple':
        bpy.ops.import_scene.gltf(filepath=os.path.join(PH, 'food_apple_01', 'food_apple_01_1k.gltf'))
        a = [o for o in bpy.context.selected_objects if o.type == 'MESH'][0]
        s = 0.2 / max(a.dimensions)
        a.scale = (s, s, s)
        a.location = (0, 0, -0.1)
        objs.append(a)
    elif kind == 'orange':
        o = sphere(0.1, mat('orange', '#f58a07', rough=0.55), shape=lambda v, r: v * (1 + 0.015 * math.sin(v.x * 140) * math.sin(v.y * 140)))
        o.location.z = -0.1
        objs.append(o)
    elif kind == 'cherry':
        for dx in (-0.05, 0.05):
            o = sphere(0.055, mat('cherry', '#8e0a12', rough=0.15, coat=0.8))
            o.location = (dx, 0, -0.16)
            objs.append(o)
        bpy.ops.mesh.primitive_cylinder_add(radius=0.008, depth=0.16, location=(0, 0, -0.07), vertices=6)
        objs.append(bpy.context.object)
        objs[-1].data.materials.append(mat('stem', '#4e3a20', rough=0.8, coat=0))
    elif kind == 'pear':
        def pearify(v, r):
            k = min(max((v.z / r + 1) / 2, 0.0), 1.0)
            f = 1 - 0.42 * k ** 1.6
            return Vector((v.x * f, v.y * f, v.z * 1.25))
        o = sphere(0.09, mat('pear', '', rough=0.5, ramp=('#c9c23a', '#9bb33a')), shape=pearify)
        o.location.z = -0.13
        objs.append(o)
    elif kind == 'peach':
        o = sphere(0.1, mat('peach', '', rough=0.7, coat=0, ramp=('#f6b04a', '#e2463a')))
        o.location.z = -0.1
        objs.append(o)
    elif kind == 'lemon':
        def lemonify(v, r):
            k = abs(v.z) / r
            return Vector((v.x, v.y, v.z * (1.3 + 0.25 * k ** 6)))
        o = sphere(0.075, mat('lemon', '#f5d90f', rough=0.5), shape=lemonify)
        o.rotation_euler = (0, math.radians(70), 0)
        o.location.z = -0.08
        objs.append(o)
    elif kind == 'mango':
        o = sphere(0.1, mat('mango', '', rough=0.4, ramp=('#4f9a2c', '#e4572e')), scale=(0.85, 0.75, 1.25))
        o.location.z = -0.15
        objs.append(o)
    elif kind == 'apricot':
        o = sphere(0.075, mat('apricot', '', rough=0.65, coat=0, ramp=('#f9b233', '#ee7a2c')))
        o.location.z = -0.08
        objs.append(o)
    elif kind == 'plum':
        o = sphere(0.075, mat('plum', '#4b1f5c', rough=0.35, coat=0.4), scale=(1.0, 0.95, 1.1))
        o.location.z = -0.09
        objs.append(o)
    elif kind == 'fig':
        def figify(v, r):
            k = min(max((v.z / r + 1) / 2, 0.0), 1.0)
            return Vector((v.x * (1 - 0.45 * k ** 2), v.y * (1 - 0.45 * k ** 2), v.z * 1.15))
        o = sphere(0.08, mat('fig', '', rough=0.6, coat=0, ramp=('#5b2d4a', '#7a4a6e')), shape=figify)
        o.location.z = -0.1
        objs.append(o)
    elif kind == 'pomegranate':
        o = sphere(0.11, mat('pomegranate', '', rough=0.45, coat=0.2, ramp=('#9e1b1b', '#d9442e')))
        o.location.z = -0.11
        objs.append(o)
        bpy.ops.mesh.primitive_cone_add(radius1=0.035, radius2=0.015, depth=0.05, vertices=6, location=(0, 0, -0.0))
        objs.append(bpy.context.object)
        objs[-1].data.materials.append(mat('crown', '#7d1717', rough=0.6, coat=0))
    elif kind == 'mandarin':
        o = sphere(0.08, mat('mandarin', '#f77f00', rough=0.55), scale=(1.1, 1.1, 0.85),
                   shape=lambda v, r: v * (1 + 0.015 * math.sin(v.x * 160) * math.sin(v.y * 160)))
        o.location.z = -0.08
        objs.append(o)
    elif kind == 'coconut':
        o = sphere(0.18, mat('coconut', '#6a4a24', rough=0.8, coat=0))
        o.location.z = -0.18
        objs.append(o)
    return objs


def hang(objs, points):
    made = []
    for p in points:
        for o in objs:
            c = o.copy()
            c.data = o.data
            bpy.context.collection.objects.link(c)
            c.location = Vector(p) + o.location
            c.rotation_euler.z = random.random() * 6.28
            made.append(c)
    for o in objs:
        o.hide_render = True
    return made


def blossoms(points):
    m1 = mat('blossom_w', '#fbf4f6', rough=0.6, coat=0)
    m2 = mat('blossom_p', '#f5a8c4', rough=0.6, coat=0)
    bpy.ops.mesh.primitive_ico_sphere_add(radius=0.07, subdivisions=1)
    w = bpy.context.object
    w.data.materials.append(m1)
    bpy.ops.mesh.primitive_ico_sphere_add(radius=0.07, subdivisions=1)
    p = bpy.context.object
    p.data.materials.append(m2)
    made = hang([w], points[::2]) + hang([p], points[1::2])
    return made


def render(name):
    bpy.context.scene.render.filepath = os.path.join(OUT, f'{name}.png')
    bpy.ops.render.render(write_still=True)


def pot():
    bpy.ops.import_scene.gltf(filepath=os.path.join(PH, 'planter_pot_clay', 'planter_pot_clay_1k.gltf'))
    pt = [o for o in bpy.context.selected_objects if o.type == 'MESH'][0]
    s = 1.05 / max(pt.dimensions.x, pt.dimensions.y)
    pt.scale = (s, s, s)
    bpy.context.view_layer.update()
    zs = [(pt.matrix_world @ Vector(c)).z for c in pt.bound_box]
    pt.location.z -= min(zs)
    bpy.context.view_layer.update()
    return max((pt.matrix_world @ Vector(c)).z for c in pt.bound_box)


def main():
    os.makedirs(OUT, exist_ok=True)
    stage()
    for kind, (model, rot, scale, (hue, sat, val), fruit, potted) in KINDS.items():
        if ONLY and kind not in ONLY:
            continue
        clear()
        lift = pot() * 0.85 if potted else 0
        tree = load_tree(model, rot, scale)
        if potted:
            tree.scale = tuple(v * 0.72 for v in tree.scale)
            bpy.context.view_layer.update()
            zs = [(tree.matrix_world @ Vector(c)).z for c in tree.bound_box]
            tree.location.z += lift - min(zs)
            bpy.context.view_layer.update()
        height = max((tree.matrix_world @ Vector(c)).z for c in tree.bound_box)
        camera(max(height, 4.2))
        slot, leaves = leaf_slot(tree)
        n_fruit = 7 if kind == 'coconut' else (40 if kind == 'cherry' else 26)
        if kind == 'coconut':
            # under the crown, round the top of the trunk
            top = height * 0.84
            pts = [(0.25 * math.cos(a), -0.3 + 0.2 * math.sin(a), top - 0.25 * (i % 2)) for i, a in enumerate(np.linspace(0, 6, n_fruit))]
        else:
            pts = canopy_points(tree, slot, n_fruit, seed=len(kind))
        proto = fruit_proto(fruit)
        fruit_objs = hang(proto, pts)
        bloom = canopy_points(tree, slot, 70, seed=99, front=False) if kind != 'coconut' else []
        bloom_objs = blossoms(bloom) if bloom else []

        for suffix in SEASONS:
            if kind == 'coconut' and suffix in ('_spring', '_autumn', '_winter', '_harvest'):
                continue  # a palm stays the same all year
            leafy = suffix != '_winter'
            hide_leaves(leaves, not leafy)
            if suffix in ('_autumn', '_harvest'):
                tint(leaves, -0.2 + hue, 1.9, 1.35 * val)
            else:
                tint(leaves, hue, sat * 1.45, val * 1.12)
            for o in fruit_objs:
                o.hide_render = suffix not in ('', '_harvest')
            for o in bloom_objs:
                o.hide_render = suffix != '_spring'
            render(f'tree_{kind}{suffix}')
        print('tree', kind)


main()
