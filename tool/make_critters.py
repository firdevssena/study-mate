"""Small ambient animals for the zoo and the town, modelled in Blender.

    Blender -b -P tool/make_critters.py -- <out-dir> [name ...]

Heads to the left (-x), seen three-quarter from the front. Packed by
tool/pack_critters.py.
"""

import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(__file__))
import make_town as T  # noqa: E402
import make_space as S  # noqa: E402
import make_sea as E  # noqa: E402

plain, blob, eye, fin, tube, skin, belly = T.plain, E.blob, E.eye, E.fin, E.curve_tube, E.skin, E.belly


def fur(name, c1, c2, scale=30):
    return skin(name, c1, c2, scale, 0.75, coat=0.0)


def legs(xs, y, top, mat, r=0.1, foot=None):
    for x in xs:
        for sy in (-1, 1):
            tube([(x, sy * y, top), (x, sy * y, 0.1)], r, r * 0.85, mat)
            blob((x - 0.04, sy * y, 0.08), r * 1.15, foot or mat, (1.3, 1, 0.6), seg=16)


def ears(x, z, mat, inner, pointy=True, sy_=0.28):
    for sy in (-1, 1):
        if pointy:
            bpy.ops.mesh.primitive_cone_add(vertices=24, radius1=0.17, depth=0.35, location=(x, sy * sy_, z))
            o = bpy.context.object
            o.rotation_euler = (sy * -0.35, 0, 0)
            o.data.materials.append(mat)
            for p in o.data.polygons:
                p.use_smooth = True
            blob((x - 0.06, sy * sy_, z - 0.02), 0.1, inner, (0.4, 0.8, 1.4))
        else:
            blob((x, sy * sy_, z), 0.22, mat, (0.45, 0.9, 1.4), (sy * -0.4, 0.2, 0))


def cat():
    f = fur('catfur', '#7d7f87', '#a7a9b0')
    pink = plain('pink', '#e89aa8', 0.5)
    blob((0.1, 0, 0.75), 0.6, f, (1.3, 0.75, 0.75))
    blob((-0.75, 0, 1.15), 0.42, f, (1.0, 1.05, 0.95))
    blob((-1.1, 0, 1.05), 0.16, plain('muzzle', '#d8d9dc', 0.7), (0.8, 1.4, 0.8))
    blob((-1.24, 0, 1.1), 0.05, pink)
    ears(-0.72, 1.55, f, pink)
    for sy in (-1, 1):
        E.eye((-1.06, sy * 0.17, 1.26), 0.1, (-1, sy * 0.4, 0.05))
    legs([-0.45, 0.6], 0.22, 0.6, f, 0.1)
    tube([(0.85, 0, 0.9), (1.25, 0, 1.2), (1.3, 0.1, 1.7), (1.1, 0.1, 1.9)], 0.09, 0.07, f)


def dog():
    f = fur('dogfur', '#b06a3a', '#d9995e')
    cream = fur('dogcream', '#f0dcc0', '#fff4e2')
    dark = plain('nose', '#1c1816', 0.3, coat=0.8)
    blob((0.1, 0, 0.85), 0.62, f, (1.4, 0.8, 0.8))
    blob((-0.2, 0, 0.7), 0.5, cream, (1.1, 0.7, 0.55))
    blob((-0.85, 0, 1.3), 0.45, f, (1.0, 0.95, 0.95))
    blob((-1.25, 0, 1.18), 0.24, cream, (1.2, 0.95, 0.75))
    blob((-1.5, 0, 1.25), 0.09, dark)
    ears(-0.8, 1.55, plain('dogear', '#7a4422', 0.7), None, pointy=False, sy_=0.38)
    for sy in (-1, 1):
        E.eye((-1.17, sy * 0.19, 1.43), 0.1, (-1, sy * 0.4, 0.1))
    legs([-0.5, 0.65], 0.25, 0.65, f, 0.12, cream)
    tube([(0.95, 0, 1.0), (1.3, 0, 1.35), (1.35, 0, 1.65)], 0.1, 0.06, f)
    tube([(-0.6, -0.3, 1.0), (-0.6, 0, 0.95), (-0.6, 0.3, 1.0)], 0.06, 0.06, plain('collar', '#d33a3a', 0.4))


def mouse():
    f = fur('mousefur', '#8e8a88', '#b9b4b0')
    pink = plain('pink', '#e89aa8', 0.5)
    blob((0.1, 0, 0.45), 0.5, f, (1.35, 0.8, 0.75))
    blob((-0.55, 0, 0.5), 0.3, f, (1.3, 0.9, 0.9))
    blob((-0.92, 0, 0.47), 0.06, pink)
    for sy in (-1, 1):
        blob((-0.45, sy * 0.26, 0.85), 0.2, f, (0.3, 1, 1), (0, 0, sy * 0.4))
        blob((-0.47, sy * 0.26, 0.85), 0.14, pink, (0.25, 1, 1), (0, 0, sy * 0.4))
        E.eye((-0.72, sy * 0.15, 0.6), 0.07, (-1, sy * 0.5, 0.1))
    legs([-0.3, 0.4], 0.2, 0.25, pink, 0.06)
    tube([(0.7, 0, 0.35), (1.2, 0, 0.15), (1.6, 0.2, 0.35), (1.8, 0.1, 0.6)], 0.05, 0.02, pink)


def squirrel():
    f = fur('squirrel', '#b0582a', '#d8834a')
    cream = fur('sqcream', '#f2dcc0', '#fff2e2')
    blob((0, 0, 0.75), 0.45, f, (0.9, 0.75, 1.2))
    blob((-0.15, 0, 0.7), 0.35, cream, (0.6, 0.6, 1.0))
    blob((-0.2, 0, 1.4), 0.33, f)
    blob((-0.48, 0, 1.35), 0.12, cream, (1, 1.2, 0.9))
    for sy in (-1, 1):
        blob((-0.15, sy * 0.2, 1.72), 0.1, f, (0.6, 0.6, 1.4))
        E.eye((-0.43, sy * 0.15, 1.5), 0.08, (-1, sy * 0.5, 0.1))
    legs([0.05], 0.2, 0.4, f, 0.09)
    tube([(0.35, 0, 0.5), (0.95, 0, 0.8), (1.0, 0, 1.6), (0.6, 0, 1.95)], 0.24, 0.32, f)
    blob((-0.35, 0, 1.0), 0.13, plain('acorn', '#8a5a2b', 0.5), (1, 1, 1.2))


def turtle():
    shell = skin('tshell', '#4f6b2c', '#9a8a42', 7, 0.35, spots=True)
    sk = skin('tskin', '#7b9a5a', '#c9cf9a', 12, 0.6, spots=True)
    blob((0, 0, 0.5), 0.9, shell, (1.2, 0.95, 0.62))
    for x in (-0.45, 0, 0.45):
        blob((x, 0, 0.95), 0.3, shell, (1, 1, 0.45))
    blob((0, 0, 0.25), 0.88, plain('trim', '#c9b27a', 0.6), (1.2, 0.97, 0.15))
    blob((-1.25, 0, 0.55), 0.27, sk, (1.2, 0.95, 0.9))
    tube([(-0.9, 0, 0.4), (-1.15, 0, 0.5)], 0.18, 0.2, sk)
    for sy in (-1, 1):
        E.eye((-1.4, sy * 0.15, 0.68), 0.07, (-1, sy * 0.4, 0.1))
    legs([-0.55, 0.55], 0.55, 0.35, sk, 0.14)


def duck(name='duck'):
    white = belly('duckwhite', '#e8e6e0', '#fbfaf6', 0.6)
    green = plain('duckhead', '#1f6b3a', 0.35, coat=0.6)
    orange = plain('bill', '#f2a23a', 0.4)
    blob((0.1, 0, 0.7), 0.6, white, (1.35, 0.85, 0.75))
    fin([(0.65, 0, 0.75), (1.0, 0, 1.05), (0.95, 0, 0.8)], white, 0.15)
    blob((-0.55, 0, 1.3), 0.34, green if name == 'duck' else white)
    tube([(-0.4, 0, 0.9), (-0.55, 0, 1.15)], 0.2, 0.22, green if name == 'duck' else white)
    blob((-0.9, 0, 1.24), 0.16, orange, (1.4, 0.8, 0.4))
    for sy in (-1, 1):
        E.eye((-0.74, sy * 0.2, 1.42), 0.07, (-1, sy * 0.5, 0.1))
        blob((0.15, sy * 0.45, 0.8), 0.35, white, (1.3, 0.3, 0.7), (0, -0.2, 0))
        tube([(0, sy * 0.18, 0.3), (0, sy * 0.18, 0.08)], 0.04, 0.04, orange)
        fin([(0.1, sy * 0.18, 0.04), (-0.25, sy * 0.35, 0.04), (-0.25, sy * 0.05, 0.04)], orange, 0.03)


def bird():
    blue = belly('birdblue', '#2e6fc4', '#f2e6cf', 0.5)
    blob((0, 0, 0.6), 0.35, blue, (1.25, 0.9, 0.9))
    blob((-0.38, 0, 0.88), 0.24, blue)
    bpy.ops.mesh.primitive_cone_add(vertices=16, radius1=0.07, depth=0.2, location=(-0.66, 0, 0.86), rotation=(0, -math.pi / 2, 0))
    bpy.context.object.data.materials.append(plain('beak', '#f2b23a', 0.4))
    for sy in (-1, 1):
        E.eye((-0.5, sy * 0.15, 0.95), 0.06, (-1, sy * 0.5, 0.1))
        blob((0.05, sy * 0.3, 0.65), 0.25, plain('wing', '#1f4f99', 0.5), (1.3, 0.25, 0.6), (0, -0.25, 0))
        tube([(0, sy * 0.1, 0.35), (0, sy * 0.1, 0.05)], 0.025, 0.025, plain('beak', '#f2b23a', 0.4))
    fin([(0.15, -0.05, 0.6), (0.2, 0.05, 0.6), (0.85, 0.2, 0.9), (0.85, -0.2, 0.9)], plain('wing', '#1f4f99', 0.5), 0.04)


def butterfly():
    wing = skin('bwing', '#f28a1f', '#ffc04d', 4, 0.5, spots=True)
    edge = plain('bedge', '#2a1d14', 0.5)
    body = plain('bbody', '#2a1d14', 0.6)
    tube([(0.4, 0, 1.0), (-0.4, 0, 1.0)], 0.07, 0.05, body)
    blob((-0.48, 0, 1.0), 0.1, body)
    for sy in (-1, 1):
        blob((-0.15, sy * 0.6, 1.3), 0.6, wing, (0.75, 1.0, 0.06), (sy * -0.5, 0, sy * 0.35))
        blob((0.3, sy * 0.45, 1.15), 0.42, wing, (0.7, 1.0, 0.06), (sy * -0.5, 0, sy * -0.4))
        tube([(-0.5, sy * 0.03, 1.05), (-0.8, sy * 0.25, 1.35)], 0.012, 0.012, body)


def peacock():
    blue = plain('pblue', '#1b4fb0', 0.3, coat=0.8)
    tail = skin('ptail', '#1f8a6a', '#5ccf9a', 6, 0.35, spots=True)
    eye_m = plain('peye', '#1a3a8a', 0.3, coat=0.6)
    gold = plain('pgold', '#e0b030', 0.3)
    for k in range(13):
        a = math.radians(-80 + k * 160 / 12)
        tip = (0.55 + 0.2 * math.cos(a) * 0, math.sin(a) * 1.4, 1.0 + math.cos(a) * 1.4)
        fin([(0.5, 0, 0.9), (tip[0], tip[1] - 0.18, tip[2] - 0.1), (tip[0], tip[1], tip[2] + 0.12),
             (tip[0], tip[1] + 0.18, tip[2] - 0.1)], tail, 0.02)
        blob((tip[0] - 0.03, tip[1], tip[2]), 0.12, gold, (0.3, 1, 1))
        blob((tip[0] - 0.05, tip[1], tip[2]), 0.07, eye_m, (0.3, 1, 1))
    blob((0, 0, 0.8), 0.42, blue, (1.2, 0.85, 0.95))
    tube([(-0.25, 0, 1.0), (-0.42, 0, 1.45), (-0.4, 0, 1.75)], 0.17, 0.12, blue)
    blob((-0.42, 0, 1.85), 0.15, blue)
    for k in range(3):
        tube([(-0.42, 0, 1.95), (-0.42 + (k - 1) * 0.05, (k - 1) * 0.08, 2.2)], 0.012, 0.012, blue)
        blob((-0.42 + (k - 1) * 0.05, (k - 1) * 0.08, 2.22), 0.03, blue)
    bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=0.05, depth=0.15, location=(-0.6, 0, 1.83), rotation=(0, -math.pi / 2, 0))
    bpy.context.object.data.materials.append(plain('pbeak', '#cfc6a8', 0.4))
    for sy in (-1, 1):
        E.eye((-0.52, sy * 0.09, 1.9), 0.045, (-1, sy * 0.5, 0.1))
        tube([(0, sy * 0.15, 0.45), (0, sy * 0.15, 0.05)], 0.035, 0.03, plain('pleg', '#8a7a6a', 0.6))


def hen():
    white = fur('henwhite', '#e9e2d4', '#fbf7ee')
    red = plain('comb', '#d8322a', 0.4)
    blob((0.1, 0, 0.7), 0.5, white, (1.2, 0.85, 0.9))
    fin([(0.5, 0, 0.8), (0.85, 0, 1.3), (0.7, 0, 0.75)], white, 0.2)
    blob((-0.35, 0, 1.2), 0.27, white)
    for k in range(3):
        blob((-0.42 + k * 0.1, 0, 1.47), 0.07, red)
    blob((-0.6, 0, 1.05), 0.06, red, (1, 0.8, 1.5))
    bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=0.06, depth=0.15, location=(-0.65, 0, 1.18), rotation=(0, -math.pi / 2, 0))
    bpy.context.object.data.materials.append(plain('bill', '#f2a23a', 0.4))
    for sy in (-1, 1):
        E.eye((-0.52, sy * 0.15, 1.28), 0.055, (-1, sy * 0.5, 0.1))
        tube([(0, sy * 0.15, 0.3), (0, sy * 0.15, 0.05)], 0.035, 0.03, plain('bill', '#f2a23a', 0.4))


def chick():
    y = fur('chick', '#f6cf3a', '#ffe680')
    blob((0, 0, 0.4), 0.35, y)
    blob((-0.15, 0, 0.75), 0.22, y)
    bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=0.05, depth=0.12, location=(-0.38, 0, 0.73), rotation=(0, -math.pi / 2, 0))
    bpy.context.object.data.materials.append(plain('bill', '#f2a23a', 0.4))
    for sy in (-1, 1):
        E.eye((-0.3, sy * 0.1, 0.82), 0.045, (-1, sy * 0.5, 0.1))
        tube([(0, sy * 0.1, 0.1), (0, sy * 0.1, 0.02)], 0.025, 0.025, plain('bill', '#f2a23a', 0.4))


def sprout():
    soil = skin('soil', '#5a3a22', '#8a5a36', 18, 0.95, coat=0)
    leaf = skin('leaf', '#3f9a3a', '#8fd65a', 8, 0.4)
    blob((0, 0, 0.0), 0.45, soil, (1.2, 1.0, 0.35))
    for k in range(6):
        a = k / 6 * math.tau
        blob((math.cos(a) * 0.42, math.sin(a) * 0.38, 0.04), 0.08, soil)
    tube([(0, 0, 0.1), (0.02, 0, 0.45), (0, 0, 0.7)], 0.04, 0.03, leaf)
    for sy, s_ in ((-1, 1.0), (1, 0.9)):
        blob((0.0, sy * 0.3 * s_, 0.78 + 0.1 * s_), 0.32 * s_, leaf, (0.6, 1.0, 0.1), (sy * -0.35, 0, 0))
    blob((0, 0, 0.75), 0.07, leaf, (0.8, 0.8, 1.6))


def sign():
    wood = skin('signwood', '#8a5a32', '#b9814c', 4, 0.8, coat=0)
    dark = plain('signdark', '#5a3a1e', 0.8)
    T.box((0, 0, 0.75), (0.14, 0.14, 1.5), wood, 0.02)
    T.box((0, -0.09, 1.35), (1.3, 0.08, 0.6), wood, 0.04)
    for z in (1.2, 1.35, 1.5):
        T.box((0, -0.14, z), (1.05, 0.02, 0.03), dark, 0.005)
    blob((-0.45, -0.15, 1.6), 0.03, plain('nail', '#9a9ea6', 0.3, 1.0))
    blob((0.45, -0.15, 1.6), 0.03, plain('nail', '#9a9ea6', 0.3, 1.0))
    # an apple painted on the board, grass tuft at the foot
    blob((0.38, -0.15, 1.33), 0.12, plain('apple', '#d8322a', 0.3, coat=0.6), (1, 0.3, 1))
    grass = skin('grass', '#4f9a3a', '#8fd65a', 8, 0.6)
    for k in range(7):
        a = k / 7 * math.tau
        tube([(math.cos(a) * 0.12, math.sin(a) * 0.12, 0), (math.cos(a) * 0.3, math.sin(a) * 0.3, 0.3)], 0.03, 0.005, grass)


THINGS = {'cat': cat, 'dog': dog, 'mouse': mouse, 'squirrel': squirrel, 'turtle': turtle,
          'duck': duck, 'bird': bird, 'butterfly': butterfly, 'peacock': peacock, 'hen': hen,
          'chick': chick, 'sprout': sprout, 'sign': sign}
VIEW = {'butterfly': (0.3, -0.6, 1.0)}


def main():
    os.makedirs(T.OUT, exist_ok=True)
    for name, build in THINGS.items():
        if T.ONLY and name not in T.ONLY:
            continue
        S.stage()
        T._mats.clear()
        build()
        bpy.context.view_layer.update()
        S.camera_and_light(name, VIEW.get(name, (-0.55, -1, 0.45)))
        bpy.data.objects['sun'].data.energy = 3.5
        bpy.context.scene.world.node_tree.nodes['Background'].inputs['Color'].default_value = (0.8, 0.85, 1, 1)
        bpy.context.scene.world.node_tree.nodes['Background'].inputs['Strength'].default_value = 0.6
        bpy.context.scene.render.filepath = os.path.join(T.OUT, f'{name}.png')
        bpy.ops.render.render(write_still=True)
        print('thing', name)


if __name__ == '__main__':
    main()
