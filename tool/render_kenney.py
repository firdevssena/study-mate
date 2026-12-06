"""Renders Kenney CC0 3D models (GLB/OBJ) to transparent PNG sprites.

Usage (Blender 4.x, background):
    Blender -b -P tool/render_kenney.py -- jobs.json

jobs.json: [{"in": "model.glb", "out": "sprite.png", "view": "iso", "yaw": 45,
             "hue": 0.5 (optional hue shift), "tint": [r, g, b] (optional),
             "parts": [{"in": ..., "at": [x, y, z], "rot": deg, "scale": k}]
             (optional: several models composed into one sprite)}, ...]

Views:
  iso  - 2:1 dimetric (matches the isometric worlds, Kenney's iso sets)
  side - low 3/4 view, for animals in the park scenes
  front- straight-ish front view from slightly above (fruit, furniture)

The camera is orthographic and framed to the model, so sprites can be
trimmed and scaled afterwards (tool/finish_sprites.py).
"""

import json
import math
import sys

import bpy
from mathutils import Vector

VIEWS = {
    # (elevation degrees above the ground plane, default yaw)
    'iso': (30.0, 45.0),
    'side': (14.0, 60.0),
    'front': (22.0, 20.0),
    'top': (89.0, 0.0),  # straight down, for the map plane
}


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = 'BLENDER_EEVEE_NEXT'
    s.render.film_transparent = True
    s.render.resolution_x = s.render.resolution_y = 768
    s.render.image_settings.file_format = 'PNG'
    s.render.image_settings.color_mode = 'RGBA'
    s.view_settings.view_transform = 'Standard'
    world = bpy.data.worlds.new('w')
    world.use_nodes = True
    bg = world.node_tree.nodes['Background']
    bg.inputs[0].default_value = (1, 0.97, 0.92, 1)
    bg.inputs[1].default_value = 0.5
    s.world = world
    try:
        s.eevee.use_shadows = True
    except AttributeError:
        pass


def load(path, at=(0, 0, 0), rot=0.0, scale=1.0):
    before = set(bpy.context.scene.objects)
    if path.endswith('.glb') or path.endswith('.gltf'):
        bpy.ops.import_scene.gltf(filepath=path)
    else:
        bpy.ops.wm.obj_import(filepath=path)
    new = [o for o in bpy.context.scene.objects if o not in before]
    for o in new:
        if o.parent is None:
            o.location = Vector(at) + o.location
            o.rotation_euler.z += math.radians(rot)
            o.scale = o.scale * scale
    bpy.context.view_layer.update()
    return [o for o in new if o.type == 'MESH']


def hue(meshes, value, sat=1.0, val=1.0):
    """Shifts colour hue (0.5 = unchanged); white/grey stay as they are."""
    seen = set()
    for o in meshes:
        for slot in o.material_slots:
            m = slot.material
            if not m or not m.use_nodes or m.name in seen:
                continue
            seen.add(m.name)
            nt = m.node_tree
            for n in list(nt.nodes):
                if n.type != 'BSDF_PRINCIPLED':
                    continue
                inp = n.inputs['Base Color']
                hs = nt.nodes.new('ShaderNodeHueSaturation')
                hs.inputs['Hue'].default_value = value
                hs.inputs['Saturation'].default_value = sat
                hs.inputs['Value'].default_value = val
                if inp.links:
                    src = inp.links[0].from_socket
                    nt.links.new(src, hs.inputs['Color'])
                else:
                    hs.inputs['Color'].default_value = inp.default_value
                nt.links.new(hs.outputs['Color'], inp)


# Kenney's nature palette (teal leaves, salmon wood) recoloured to fit the
# app's sage-and-cream look. sRGB hex by material name.
RECOLOR = {
    'leafsGreen': '6FA35A', 'leafsDark': '4E8150', 'grass': '8CBF6A',
    'dirt': '9C8F80', 'wood': 'B98A5E', 'woodDark': '8D6440',
    'woodBark': '7A5A3E', 'woodBarkDark': '5E4632', '_defaultMat': 'C9A47A',
}


def recolor(meshes, table):
    for o in meshes:
        for slot in o.material_slots:
            m = slot.material
            if not m or not m.use_nodes:
                continue
            key = m.name.split('.')[0]
            if key not in table:
                continue
            h = table[key]
            rgb = [(int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)]
            for n in m.node_tree.nodes:
                if n.type == 'BSDF_PRINCIPLED' and not n.inputs['Base Color'].links:
                    n.inputs['Base Color'].default_value = (*rgb, 1)


def tint(meshes, rgb):
    for o in meshes:
        for slot in o.material_slots:
            m = slot.material
            if not m or not m.use_nodes:
                continue
            for n in m.node_tree.nodes:
                if n.type == 'BSDF_PRINCIPLED':
                    c = n.inputs['Base Color'].default_value
                    n.inputs['Base Color'].default_value = (c[0] * rgb[0], c[1] * rgb[1], c[2] * rgb[2], c[3])


def bbox(meshes):
    pts = [o.matrix_world @ Vector(c) for o in meshes for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return pts, lo, hi


def render(job):
    reset()
    if 'parts' in job:
        meshes = []
        top = 0.0
        for part in job['parts']:
            at = list(part.get('at', (0, 0, 0)))
            if job.get('stack'):
                at[2] = top  # each part sits on the one before (rockets)
            new = load(part['in'], at, part.get('rot', 0), part.get('scale', 1))
            if new:
                top = bbox(new)[2].z
            meshes += new
    else:
        meshes = load(job['in'], rot=job.get('rot', 0))
    # Kenney's glTF materials are fully metallic; plain diffuse reads better.
    for o in meshes:
        for slot in o.material_slots:
            if slot.material and slot.material.use_nodes:
                for n in slot.material.node_tree.nodes:
                    if n.type == 'BSDF_PRINCIPLED':
                        n.inputs['Metallic'].default_value = 0.0
                        n.inputs['Roughness'].default_value = 0.85
    recolor(meshes, {**RECOLOR, **job.get('recolor', {})})
    if 'hue' in job or 'sat' in job or 'val' in job:
        hue(meshes, job.get('hue', 0.5), job.get('sat', 1.0), job.get('val', 1.0))
    if job.get('tint'):
        tint(meshes, job['tint'])
    pts, lo, hi = bbox(meshes)
    centre = (lo + hi) / 2
    size = (hi - lo).length

    elev, yaw = VIEWS[job.get('view', 'iso')]
    yaw = job.get('yaw', yaw)
    e, a = math.radians(elev), math.radians(yaw)
    # Kenney models face +Y in glTF (-Z forward after import); look from front-right.
    direction = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
    cam_data = bpy.data.cameras.new('cam')
    cam_data.type = 'ORTHO'
    cam = bpy.data.objects.new('cam', cam_data)
    bpy.context.scene.collection.objects.link(cam)
    cam.location = centre + direction * size * 3
    cam.rotation_euler = (-direction).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = cam
    bpy.context.view_layer.update()

    # Fit: project the bbox corners into camera space.
    inv = cam.matrix_world.inverted()
    xs, ys = [], []
    for p in pts:
        q = inv @ p
        xs.append(q.x)
        ys.append(q.y)
    span = max(max(xs) - min(xs), max(ys) - min(ys))
    cam_data.ortho_scale = span * 1.08
    cam_data.shift_x = (max(xs) + min(xs)) / 2 / cam_data.ortho_scale
    cam_data.shift_y = (max(ys) + min(ys)) / 2 / cam_data.ortho_scale

    # Key light from the upper left, soft fill from the right.
    for name, energy, rot in (('key', 4.0, (math.radians(50), 0, math.radians(-40))),
                              ('fill', 1.2, (math.radians(60), 0, math.radians(120)))):
        ld = bpy.data.lights.new(name, 'SUN')
        ld.energy = energy
        ld.angle = math.radians(8)
        lo_ = bpy.data.objects.new(name, ld)
        lo_.rotation_euler = rot
        bpy.context.scene.collection.objects.link(lo_)

    bpy.context.scene.render.filepath = job['out']
    bpy.ops.render.render(write_still=True)


def main():
    argv = sys.argv[sys.argv.index('--') + 1:]
    with open(argv[0], encoding='utf-8') as f:
        jobs = json.load(f)
    for j in jobs:
        render(j)
        print('rendered', j['out'])


main()
