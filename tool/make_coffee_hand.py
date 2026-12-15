"""A sleeved arm holding out a cup of coffee on a saucer, for the coffee
animation (lib/features/social/presentation/coffee_hand.dart).

    Blender -b -P tool/make_coffee_hand.py -- assets/social/coffee_hand.png

The arm comes in from the left; the app mirrors it for the other side.
The hand is one metaball surface (palm, fingers, thumb melt together).
"""

import math
import sys

import bpy
from mathutils import Euler, Vector

OUT = sys.argv[sys.argv.index('--') + 1] if '--' in sys.argv else '/tmp/coffee_hand.png'

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 128
scene.cycles.use_denoising = True
scene.render.film_transparent = True
scene.render.resolution_x = 900
scene.render.resolution_y = 640
scene.view_settings.view_transform = 'Standard'
scene.view_settings.look = 'None'


def mat(name, color, rough=0.5, sss=0.0, coat=0.0, sheen=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*color, 1)
    b.inputs['Roughness'].default_value = rough
    if sss:
        b.inputs['Subsurface Weight'].default_value = sss
        b.inputs['Subsurface Radius'].default_value = (1.0, 0.4, 0.25)
        b.inputs['Subsurface Scale'].default_value = 0.08
    if coat:
        b.inputs['Coat Weight'].default_value = coat
    if sheen:
        b.inputs['Sheen Weight'].default_value = sheen
    return m


def srgb(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)


SKIN = mat('skin', srgb('F2B48F'), rough=0.42, sss=0.3)
SLEEVE = mat('sleeve', srgb('4A7BE0'), rough=0.85, sheen=0.4)
CUFF = mat('cuff', srgb('F4F4F6'), rough=0.75, sheen=0.3)
CERAMIC = mat('ceramic', srgb('FBF8F2'), rough=0.12, coat=0.7)
BAND = mat('band', srgb('E0674A'), rough=0.2, coat=0.5)
COFFEE = mat('coffee', srgb('3A1E0E'), rough=0.05)
CREMA = mat('crema', srgb('B07A45'), rough=0.3)


def put(obj, material):
    obj.data.materials.append(material)
    return obj


def bevel(obj, width=0.04, seg=4):
    m = obj.modifiers.new('bevel', 'BEVEL')
    m.width = width
    m.segments = seg
    m.limit_method = 'ANGLE'
    bpy.ops.object.shade_smooth()
    return obj


def tube(r, depth, loc, rot, material, verts=64, b=0.05):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=depth, location=loc, rotation=rot)
    return bevel(put(bpy.context.object, material), b)


# --- Arm: a straight sleeve along +X with a folded white cuff.
tube(0.44, 2.8, (-1.15, 0, 0), (0, math.pi / 2, 0), SLEEVE, b=0.06)
tube(0.47, 0.22, (0.3, 0, 0), (0, math.pi / 2, 0), CUFF, b=0.07)

# --- Hand: metaball capsules, palm up, fingers curling up around the saucer.
mb = bpy.data.metaballs.new('hand')
mb.resolution = 0.03
mb.render_resolution = 0.015
mb.threshold = 0.6
hand = bpy.data.objects.new('hand', mb)
scene.collection.objects.link(hand)
hand.data.materials.append(SKIN)


def blob(kind, co, radius, size=(0, 0, 0), rot=(0, 0, 0)):
    e = mb.elements.new()
    e.type = kind
    e.co = co
    e.radius = radius
    if kind == 'ELLIPSOID':
        e.size_x, e.size_y, e.size_z = size
    if kind == 'CAPSULE':
        e.size_x = size[0]
    e.rotation = Euler(rot).to_quaternion()
    e.stiffness = 2.2


blob('CAPSULE', (0.45, 0, 0.0), 0.3, (0.2,))                        # wrist
blob('ELLIPSOID', (0.95, 0, 0.02), 0.5, (0.85, 0.8, 0.32))           # palm
for y, length in ((-0.3, 0.26), (-0.1, 0.3), (0.1, 0.32), (0.3, 0.27)):
    # Base phalanx pointing out, the next bending up.
    blob('CAPSULE', (1.48, y, 0.07), 0.12, (length,), (0, math.radians(-15), 0))
    blob('CAPSULE', (1.78 + length * 0.2, y, 0.3), 0.11, (length * 0.8,), (0, math.radians(-70), 0))
blob("CAPSULE", (1.0, -0.42, 0.12), 0.12, (0.2,), (0, math.radians(-20), math.radians(-25)))  # thumb

# --- Saucer resting on the palm, cup on top, handle to the right.
cx, cz = 1.05, 0.3
tube(0.66, 0.06, (cx, 0, cz), (0, 0, 0), CERAMIC, b=0.025)
bpy.ops.mesh.primitive_torus_add(major_radius=0.64, minor_radius=0.035, location=(cx, 0, cz + 0.035),
                                 major_segments=96)
put(bpy.context.object, CERAMIC)
bpy.ops.object.shade_smooth()

bpy.ops.mesh.primitive_cone_add(vertices=96, radius1=0.27, radius2=0.38, depth=0.6, location=(cx, 0, cz + 0.33))
cup = bpy.context.object
put(cup, CERAMIC)
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='DESELECT')
bpy.ops.object.mode_set(mode='OBJECT')
for p in cup.data.polygons:
    p.select = p.normal.z > 0.9
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.delete(type='FACE')
bpy.ops.object.mode_set(mode='OBJECT')
s = cup.modifiers.new('shell', 'SOLIDIFY')
s.thickness = 0.035
bevel(cup, 0.015, 3)

bpy.ops.mesh.primitive_cone_add(vertices=96, radius1=0.355, radius2=0.372, depth=0.08, location=(cx, 0, cz + 0.47))
bevel(put(bpy.context.object, BAND), 0.01, 2)

bpy.ops.mesh.primitive_torus_add(major_radius=0.15, minor_radius=0.045, location=(cx + 0.44, 0, cz + 0.36),
                                 rotation=(math.pi / 2, 0, 0), major_segments=48)
put(bpy.context.object, CERAMIC)
bpy.ops.object.shade_smooth()

tube(0.35, 0.01, (cx, 0, cz + 0.56), (0, 0, 0), COFFEE, b=0.0)
bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=0.15, depth=0.012, location=(cx + 0.05, -0.04, cz + 0.566))
put(bpy.context.object, CREMA)
bpy.ops.object.shade_smooth()


# --- Lights and camera: soft key from above left, warm fill, cool rim.
def light(loc, energy, color=(1, 1, 1), size=3):
    bpy.ops.object.light_add(type='AREA', location=loc)
    l = bpy.context.object
    l.data.energy = energy
    l.data.color = color
    l.data.size = size
    l.rotation_euler = (Vector((0.6, 0, 0.3)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()


light((-1.5, -3.5, 5), 420)
light((4, -3, 1.5), 220, (1, 0.88, 0.75))
light((1.5, 4, 3), 300, (0.8, 0.9, 1))

world = bpy.data.worlds.new('w')
scene.world = world
world.use_nodes = True
world.node_tree.nodes['Background'].inputs['Strength'].default_value = 0.35

bpy.ops.object.camera_add(location=(0.4, -6, 3.2))
cam = bpy.context.object
cam.data.type = 'ORTHO'
cam.data.ortho_scale = 3.4
cam.rotation_euler = (Vector((0.4, 0, 0.35)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
scene.camera = cam

scene.render.filepath = OUT
bpy.ops.render.render(write_still=True)
