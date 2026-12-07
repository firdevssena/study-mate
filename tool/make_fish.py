"""Our own life-like aquarium fish, built and rendered in Blender.

Usage (Blender 4.x, background):
    Blender -b -P tool/make_fish.py -- <out-dir> [name ...]

Every fish is lofted from a species profile (smooth body, fins with rays,
eyes) and coloured by a painted texture: bands, stripes, spots, wavy
lines and a scale sheen. Each is rendered at rest and in four swimming
frames (the body bends, the tail beats), facing left, as
<out-dir>/<name>_<k>.png (k = rest, 0..3). tool/pack_fish.py trims them
and writes the app's sprites and `_swim` strips.
"""

import math
import os
import sys

import bpy
import numpy as np

ARGS = sys.argv[sys.argv.index('--') + 1:]
OUT = ARGS[0]
ONLY = set(ARGS[1:])

# ------------------------------------------------------------------ colour


def rgb(h):
    h = h.lstrip('#')
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def lin(c):
    return np.power(c, 2.2)


def smooth(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0 + 1e-9), 0, 1)
    return t * t * (3 - 2 * t)


def band(u, a, b, soft=0.012):
    return smooth(a - soft, a + soft, u) * (1 - smooth(b - soft, b + soft, u))


def mix(c0, c1, k):
    k = np.asarray(k)[..., None]
    return c0 * (1 - k) + c1 * k


_rng = np.random.default_rng(7)
_NOISE = _rng.random((64, 64))


def noise(u, v, scale):
    """Smooth value noise, tiling."""
    x = (u * scale) % 64
    y = (v * scale) % 64
    x0 = np.floor(x).astype(int)
    y0 = np.floor(y).astype(int)
    fx = x - x0
    fy = y - y0
    fx = fx * fx * (3 - 2 * fx)
    fy = fy * fy * (3 - 2 * fy)
    x1 = (x0 + 1) % 64
    y1 = (y0 + 1) % 64
    a = _NOISE[y0, x0] * (1 - fx) + _NOISE[y0, x1] * fx
    b = _NOISE[y1, x0] * (1 - fx) + _NOISE[y1, x1] * fx
    return a * (1 - fy) + b * fy


def scales(u, s, n=46):
    """A soft scale pattern: rows of little arcs."""
    a = u * n
    b = s * n * 0.55 + (np.floor(a) % 2) * 0.5
    d = np.hypot(a % 1 - 0.5, (b % 1) - 0.5)
    return smooth(0.32, 0.5, d)


# ---------------------------------------------------------------- species
#
# Body: length 1 along +x (head at 0). ht/hb: height above/below the
# centre line; w: half width; m: where it is tallest; nf/nb: bluntness of
# head and back; pd: tail stem; snout: drops the nose (tangs, idols).
# skin(u, s): colour on the body, u 0 head → 1 tail, s 1 top → -1 belly.
# fin(u, v): colour and alpha of the fins, u along a fin, v across.
# fins: (kind, args) — see _fins.


def sp(**k):
    base = dict(ht=0.2, hb=0.17, w=0.09, m=0.33, nf=1.8, nb=2.0, pd=0.22, snout=0.0,
                eye=(0.11, 0.35), eye_r=0.04, iris='#d9b24a', metal=0.0, rough=0.42,
                swim=0.11, fins=[], width=256)
    base.update(k)
    return base


def fin_rays(col, edge=None, alpha=0.82, rays=16, edge_w=0.12, tip=None):
    col = rgb(col)

    def f(u, v):
        r = 0.9 + 0.1 * np.cos(v * rays * 2 * math.pi) ** 2
        c = col[None, None] * r[..., None]
        if tip is not None:
            c = mix(c, rgb(tip), smooth(0.55, 1.0, u))
        if edge is not None:
            c = mix(c, rgb(edge), smooth(1 - edge_w - 0.04, 1 - edge_w, u))
        a = alpha * (0.85 + 0.15 * r) * (1 - 0.35 * smooth(0.7, 1.0, u))
        return c, a
    return f


def skin_clown(u, s):
    c = mix(rgb('#ff7a12'), rgb('#ff9a3c'), smooth(-0.2, 0.9, s) * 0.0 + 0.3)
    c = mix(c, rgb('#ffb26b'), smooth(0.2, -0.9, s) * 0.4)
    for a, b in [(0.17, 0.27), (0.48, 0.6), (0.86, 0.93)]:
        k = band(u + 0.02 * np.sin(s * 3), a, b, 0.006)
        rim = band(u + 0.02 * np.sin(s * 3), a - 0.022, b + 0.022, 0.006) - k
        c = mix(c, rgb('#1a1410'), rim)
        c = mix(c, rgb('#fbfbf7'), k)
    return c


def skin_blue_tang(u, s):
    c = mix(rgb('#1f62e0'), rgb('#2f86ff'), smooth(-1, 1, s) * 0.5)
    # the black "palette" mark
    mark = smooth(0.06, 0.0, np.abs(s - (0.45 - 0.9 * (u - 0.15)) * 1.0) - 0.12 - 0.05 * np.sin(u * 9))
    mark *= band(u, 0.13, 0.9, 0.03)
    ring = smooth(0.03, 0.0, np.abs(np.hypot((u - 0.5) * 2.2, s - 0.15) - 0.42) - 0.05) * band(u, 0.25, 0.75)
    c = mix(c, rgb('#0b0f22'), np.clip(mark + ring * 0.9, 0, 1))
    c = mix(c, rgb('#ffd21f'), smooth(0.86, 0.9, u))
    c = mix(c, rgb('#5aa8ff'), smooth(-0.4, -1, s) * 0.5)
    return c


def skin_yellow_tang(u, s):
    c = mix(rgb('#ffd000'), rgb('#ffe766'), smooth(0.5, -1, s) * 0.5)
    c = mix(c, rgb('#ffffff'), band(u, 0.83, 0.86, 0.005) * smooth(-0.1, 0.0, s) * smooth(0.25, 0.1, s))
    return c * (0.94 + 0.06 * noise(u, s, 30))[..., None]


def skin_angel(u, s):
    c = mix(rgb('#c8ccd2'), rgb('#f2f0e6'), smooth(1, -1, s))
    for a, b in [(0.13, 0.17), (0.36, 0.44), (0.62, 0.67)]:
        c = mix(c, rgb('#1c1c22'), band(u + 0.015 * s, a, b, 0.01))
    c = mix(c, rgb('#d8b45a'), smooth(0.6, 1.0, s) * band(u, 0.0, 0.35) * 0.6)
    return c


def skin_idol(u, s):
    c = rgb('#f7f4ea')[None, None] * np.ones_like(u)[..., None]
    c = mix(c, rgb('#ffd200'), band(u, 0.38, 0.75, 0.01) * 0.95)
    c = mix(c, rgb('#121212'), band(u + 0.03 * s, 0.13, 0.33, 0.008))
    c = mix(c, rgb('#121212'), band(u - 0.02 * s, 0.76, 0.86, 0.008))
    c = mix(c, rgb('#ff8a1f'), smooth(0.08, 0.0, np.hypot(u - 0.03, s + 0.1)) * 0.9)
    return c


def skin_mandarin(u, s):
    n = noise(u * 1.3, s, 5) + 0.3 * noise(u, s * 1.4, 9)
    wave = np.sin((u * 4 + s * 1.8 + n * 1.6) * math.pi * 2)
    c = mix(rgb('#1b8cff'), rgb('#ff7b10'), smooth(-0.25, 0.25, wave))
    c = mix(c, rgb('#16c9b5'), smooth(0.65, 0.95, n) * 0.6)
    edge = smooth(0.12, 0.0, np.abs(wave))
    return mix(c, rgb('#162048'), edge * 0.6)


def skin_betta(u, s):
    c = mix(rgb('#b0102a'), rgb('#e3233f'), smooth(-1, 1, s))
    c = mix(c, rgb('#3a2bd1'), smooth(0.45, 1.0, u) * 0.55)
    return c * (0.94 + 0.06 * scales(u, s, 24))[..., None]


def skin_discus(u, s):
    n = noise(u, s, 7)
    wave = np.sin((s * 7 + 0.6 * np.sin(u * 9) + n * 1.5) * math.pi)
    c = mix(rgb('#d9441c'), rgb('#26c2c7'), smooth(-0.2, 0.3, wave))
    c = mix(c, rgb('#8b2a10'), band(u, 0.12, 0.15) * 0.6)
    return c


def skin_tetra(u, s):
    c = mix(rgb('#566a72'), rgb('#e8e8ee'), smooth(0.2, -0.7, s))
    stripe = smooth(0.12, 0.02, np.abs(s - 0.18)) * band(u, 0.08, 0.92, 0.04)
    c = mix(c, rgb('#22e6ff'), stripe)
    c = mix(c, rgb('#ff1e3a'), smooth(0.05, -0.15, s) * smooth(-0.95, -0.75, s) * band(u, 0.45, 0.95, 0.05))
    return c


def skin_lion(u, s):
    n = noise(u, s, 12)
    stripe = np.sin((u * 13 + 0.6 * s * (1 - u) + n * 0.5) * math.pi)
    c = mix(rgb('#f7eadc'), rgb('#a5190f'), smooth(-0.15, 0.25, stripe))
    return mix(c, rgb('#5d0c06'), smooth(0.6, 1.0, stripe) * 0.6)


def skin_butterfly(u, s):
    c = mix(rgb('#fff6da'), rgb('#ffd31a'), smooth(0.1, 0.6, u))
    c = mix(c, rgb('#ffd31a'), smooth(-0.4, -0.9, s))
    for k in range(9):
        c = mix(c, rgb('#d0b07a'), smooth(0.02, 0.0, np.abs((u * 0.7 + s * 0.6) - k * 0.12 + 0.1)) * band(u, 0.05, 0.6) * 0.5)
    c = mix(c, rgb('#151515'), band(u + 0.01 * s, 0.09, 0.15, 0.006))
    spot = smooth(0.1, 0.07, np.hypot((u - 0.72) * 1.4, s - 0.45))
    return mix(c, rgb('#151515'), spot)


def skin_parrot(u, s):
    base = mix(rgb('#1fb79a'), rgb('#3ad1c3'), smooth(1, -1, s))
    sc = scales(u, s, 26)
    c = mix(base, rgb('#ff8bb0'), (1 - sc) * 0.55)
    c = mix(c, rgb('#ff8bb0'), smooth(0.12, 0.02, u) * 0.7)
    return mix(c, rgb('#f6d24b'), smooth(0.06, 0.0, np.abs(s + 0.2 - 0.6 * u)) * band(u, 0.0, 0.18) * 0.8)


def skin_gold(u, s):
    c = mix(rgb('#ff6a00'), rgb('#ffb21f'), smooth(1, -1, s))
    c = mix(c, rgb('#fff1d1'), smooth(-0.55, -1, s) * 0.6)
    return c * (0.93 + 0.07 * scales(u, s, 22))[..., None]


def skin_gramma(u, s):
    c = mix(rgb('#9b2fdc'), rgb('#ffcd1c'), smooth(0.42, 0.55, u + 0.04 * s))
    c = mix(c, rgb('#2b2b44'), smooth(0.07, 0.0, np.abs(s - 0.25 - 0.6 * u)) * band(u, 0.02, 0.16) * 0.8)
    return c * (0.92 + 0.08 * scales(u, s, 36))[..., None]


def skin_sardine(u, s):
    c = mix(rgb('#2e5f86'), rgb('#e7eef2'), smooth(0.35, -0.1, s))
    c = mix(c, rgb('#9fd9ff'), smooth(0.06, 0.0, np.abs(s - 0.17)) * 0.6)
    for k in range(5):
        c = mix(c, rgb('#1f3550'), smooth(0.035, 0.015, np.hypot((u - 0.2 - k * 0.09) * 1.5, s - 0.3)))
    return c


def skin_koi(u, s):
    c = mix(rgb('#fbf7ef'), rgb('#ffffff'), smooth(0, -1, s))
    n = noise(u, s, 6)
    patch = smooth(0.52, 0.6, n) * smooth(-0.6, 0.1, s)
    c = mix(c, rgb('#e2340f'), patch)
    blk = smooth(0.66, 0.7, noise(u + 3, s, 9)) * smooth(-0.2, 0.4, s)
    c = mix(c, rgb('#151515'), blk * 0.9)
    return c * (0.9 + 0.1 * scales(u, s, 30))[..., None]


def skin_seahorse_dummy(u, s):
    return rgb('#ffffff')[None, None] * np.ones_like(u)[..., None]


SPECIES = {
    # --- ambient ---
    'clownfish': sp(skin=skin_clown, ht=0.22, hb=0.19, w=0.1, m=0.36, nf=1.9, pd=0.3, iris='#e88a2a',
                    fin=fin_rays('#ff8a1f', edge='#151010', edge_w=0.16, alpha=0.95),
                    fins=[('tail', 'round', 0.2, 0.17), ('dorsal', 0.2, 0.47, 0.09, 'spiky'),
                          ('dorsal', 0.5, 0.8, 0.12, 'round'), ('anal', 0.55, 0.78, 0.1, 'round'),
                          ('pelvic', 0.3), ('pectoral', 0.26)]),
    'blue_tang': sp(skin=skin_blue_tang, ht=0.26, hb=0.23, w=0.07, m=0.4, nf=1.6, snout=0.03, pd=0.12,
                    fin=fin_rays('#1e4fd6', edge='#0c0f25', edge_w=0.18),
                    fins=[('tail', 'lunate', 0.22, 0.24, '#ffd21f'), ('dorsal', 0.15, 0.86, 0.07, 'long'),
                          ('anal', 0.42, 0.86, 0.07, 'long'), ('pectoral', 0.28, '#ffd21f')]),
    'yellow_tang': sp(skin=skin_yellow_tang, ht=0.33, hb=0.3, w=0.06, m=0.45, nf=1.3, snout=0.07, pd=0.1,
                      eye=(0.17, 0.33), fin=fin_rays('#ffd200', alpha=0.9),
                      fins=[('tail', 'truncate', 0.16, 0.18), ('dorsal', 0.2, 0.85, 0.16, 'round'),
                            ('anal', 0.4, 0.85, 0.15, 'round'), ('pectoral', 0.3)]),
    'angelfish': sp(skin=skin_angel, ht=0.25, hb=0.22, w=0.05, m=0.38, nf=1.7, pd=0.1, iris='#c43a2b',
                    fin=fin_rays('#d6d8de', tip='#1c1c22', alpha=0.7),
                    fins=[('tail', 'fan', 0.22, 0.25), ('dorsal', 0.32, 0.7, 0.55, 'sail'),
                          ('anal', 0.4, 0.72, 0.58, 'sail'), ('pelvic_long', 0.28)]),
    'moorish_idol': sp(skin=skin_idol, ht=0.3, hb=0.27, w=0.05, m=0.45, nf=1.15, snout=0.1, pd=0.09,
                       eye=(0.2, 0.3), fin=fin_rays('#f7f4ea', alpha=0.85),
                       fins=[('tail', 'lunate', 0.16, 0.2, '#121212'), ('dorsal', 0.28, 0.55, 0.42, 'banner'),
                             ('anal', 0.45, 0.8, 0.2, 'round'), ('pectoral', 0.34)]),
    'mandarinfish': sp(skin=skin_mandarin, ht=0.15, hb=0.14, w=0.11, m=0.3, nf=2.2, pd=0.17, eye=(0.12, 0.45),
                       eye_r=0.04, fin=fin_rays('#ff7b10', edge='#1b8cff', edge_w=0.25),
                       fins=[('tail', 'round', 0.18, 0.15), ('dorsal', 0.18, 0.3, 0.2, 'spiky'),
                             ('dorsal', 0.4, 0.82, 0.12, 'round'), ('anal', 0.45, 0.82, 0.1, 'round'),
                             ('pectoral', 0.24)]),
    'betta': sp(skin=skin_betta, ht=0.16, hb=0.14, w=0.08, m=0.3, nf=2.0, pd=0.3, swim=0.05,
                fin=fin_rays('#c4142f', tip='#3a2bd1', alpha=0.78, rays=24),
                fins=[('tail', 'veil', 0.55, 0.45), ('dorsal', 0.45, 0.82, 0.3, 'veil'),
                      ('anal', 0.28, 0.85, 0.36, 'veil'), ('pelvic_long', 0.3)]),
    'discus': sp(skin=skin_discus, ht=0.36, hb=0.34, w=0.06, m=0.48, nf=1.55, nb=1.7, pd=0.11, iris='#d33b1c',
                 fin=fin_rays('#c9441f', edge='#26c2c7', edge_w=0.25, alpha=0.75),
                 fins=[('tail', 'fan', 0.14, 0.16), ('dorsal', 0.18, 0.88, 0.07, 'long'),
                       ('anal', 0.3, 0.88, 0.07, 'long'), ('pectoral', 0.3)]),
    'neon_tetra': sp(skin=skin_tetra, ht=0.11, hb=0.1, w=0.06, m=0.35, nf=2.0, pd=0.13, eye_r=0.04,
                     fin=fin_rays('#dfe6ee', alpha=0.45), width=128,
                     fins=[('tail', 'fork', 0.2, 0.14), ('dorsal', 0.45, 0.58, 0.1, 'tri'),
                           ('anal', 0.55, 0.78, 0.07, 'long')]),
    'lionfish': sp(skin=skin_lion, ht=0.16, hb=0.15, w=0.1, m=0.32, nf=1.7, pd=0.13, iris='#a5190f',
                   fin=fin_rays('#c0281a', tip='#f7eadc', alpha=0.85, rays=10),
                   fins=[('tail', 'round', 0.2, 0.17), ('dorsal', 0.15, 0.6, 0.55, 'spines'),
                         ('dorsal', 0.62, 0.84, 0.14, 'round'), ('anal', 0.6, 0.82, 0.12, 'round'),
                         ('pectoral_fan', 0.28)]),
    'butterflyfish': sp(skin=skin_butterfly, ht=0.29, hb=0.26, w=0.05, m=0.45, nf=1.3, snout=0.05, pd=0.1,
                        eye=(0.12, 0.3), fin=fin_rays('#ffd31a', edge='#151515', edge_w=0.08, alpha=0.9),
                        fins=[('tail', 'truncate', 0.15, 0.17), ('dorsal', 0.25, 0.85, 0.12, 'round'),
                              ('anal', 0.42, 0.85, 0.12, 'round'), ('pectoral', 0.3)]),
    'parrotfish': sp(skin=skin_parrot, ht=0.2, hb=0.17, w=0.1, m=0.36, nf=2.2, pd=0.15, iris='#ff8bb0', width=300,
                     fin=fin_rays('#1fb79a', edge='#ff8bb0', edge_w=0.2),
                     fins=[('tail', 'lunate', 0.2, 0.2), ('dorsal', 0.2, 0.84, 0.07, 'long'),
                           ('anal', 0.55, 0.84, 0.07, 'long'), ('pectoral', 0.26, '#ff8bb0')]),
    'koi': sp(skin=skin_koi, ht=0.15, hb=0.13, w=0.1, m=0.35, nf=2.2, pd=0.13, metal=0.15, width=300,
              fin=fin_rays('#fbf7ef', alpha=0.7),
              fins=[('tail', 'fork', 0.22, 0.2), ('dorsal', 0.38, 0.7, 0.1, 'round'),
                    ('anal', 0.66, 0.8, 0.07, 'round'), ('pectoral', 0.24), ('pelvic', 0.45)]),
    'school_fish': sp(skin=skin_sardine, ht=0.12, hb=0.11, w=0.07, m=0.35, nf=2.0, pd=0.11, metal=0.35,
                      fin=fin_rays('#c8d6e0', alpha=0.5), width=128,
                      fins=[('tail', 'fork', 0.2, 0.16), ('dorsal', 0.4, 0.55, 0.1, 'tri'),
                            ('anal', 0.68, 0.8, 0.05, 'tri')]),
    # --- levels ---
    'goldfish': sp(skin=skin_gold, ht=0.24, hb=0.24, w=0.13, m=0.4, nf=2.0, nb=1.6, pd=0.13, metal=0.25,
                   fin=fin_rays('#ff8a1f', tip='#ffe6c6', alpha=0.72, rays=22), width=320, swim=0.05,
                   fins=[('tail', 'veil', 0.45, 0.4), ('dorsal', 0.3, 0.68, 0.22, 'round'),
                         ('anal', 0.62, 0.78, 0.14, 'round'), ('pectoral', 0.25), ('pelvic', 0.4)]),
    'tropical': sp(skin=skin_gramma, ht=0.17, hb=0.15, w=0.08, m=0.36, nf=1.9, pd=0.14, width=320,
                   fin=fin_rays('#9b2fdc', tip='#ffcd1c', alpha=0.85),
                   fins=[('tail', 'fork', 0.22, 0.2, '#ffcd1c'), ('dorsal', 0.2, 0.82, 0.1, 'long'),
                         ('anal', 0.5, 0.82, 0.1, 'long'), ('pelvic_long', 0.3)]),
}

# ------------------------------------------------------------------- shape


def env(sp_, t):
    m, nf, nb, pd = sp_['m'], sp_['nf'], sp_['nb'], sp_['pd']
    tp = 0.89
    t = np.asarray(t, dtype=float)
    out = np.empty_like(t)
    a = t < m
    d = (m - t[a]) / m
    out[a] = np.power(np.clip(1 - np.power(d, nf), 0, 1), 1 / nf)
    b = (t >= m) & (t < tp)
    d = (t[b] - m) / (tp - m)
    out[b] = pd + (1 - pd) * np.power(np.clip(1 - np.power(d, nb), 0, 1), 1 / nb)
    c = t >= tp
    out[c] = pd * (1 + 0.5 * ((t[c] - tp) / (1 - tp)) ** 2)
    return out


def body_at(sp_, t):
    """Top and bottom z and half width at t (0 head → 1 tail)."""
    e = env(sp_, t)
    top = sp_['ht'] * e
    bot = sp_['hb'] * e
    sn = sp_['snout'] * smooth(0.22, 0.0, np.asarray(t))
    return top - sn, -bot - sn * 0.6, sp_['w'] * e * (1 - 0.45 * np.asarray(t))


def bend(sp_, t, phase):
    """Sideways offset of the spine (towards the camera is -y)."""
    if phase is None:
        return np.zeros_like(np.asarray(t, dtype=float))
    t = np.asarray(t, dtype=float)
    amp = sp_['swim']
    return amp * (t ** 2) * np.sin(phase - t * math.pi * 1.2) - amp * 0.15 * np.sin(phase)


# --------------------------------------------------------------- materials


def image(name, fn, w=512, h=256):
    """A texture from fn(u, v) → (rgb, alpha) over the unit square."""
    u, v = np.meshgrid((np.arange(w) + 0.5) / w, (np.arange(h) + 0.5) / h)
    col, a = fn(u, v)
    rgba = np.concatenate([lin(np.clip(col, 0, 1)), np.broadcast_to(a, u.shape)[..., None]], axis=2)
    img = bpy.data.images.new(name, w, h, alpha=True)
    img.pixels.foreach_set(rgba.astype(np.float32).ravel())
    img.pack()
    return img


def textured(name, img, metal=0.0, rough=0.45, alpha=False, sss=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes['Principled BSDF']
    tex = nt.nodes.new('ShaderNodeTexImage')
    tex.image = img
    tex.interpolation = 'Cubic'
    nt.links.new(tex.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Metallic'].default_value = metal
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Coat Weight'].default_value = 0.35
    bsdf.inputs['Coat Roughness'].default_value = 0.15
    if sss:
        bsdf.inputs['Subsurface Weight'].default_value = sss
    if alpha:
        nt.links.new(tex.outputs['Alpha'], bsdf.inputs['Alpha'])
        m.surface_render_method = 'BLENDED'
        m.use_backface_culling = False
    return m


def plain(name, hexc, rough=0.3, emit=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes['Principled BSDF']
    c = lin(rgb(hexc))
    bsdf.inputs['Base Color'].default_value = (*c, 1)
    bsdf.inputs['Roughness'].default_value = rough
    if emit:
        bsdf.inputs['Emission Color'].default_value = (*c, 1)
        bsdf.inputs['Emission Strength'].default_value = emit
    return m


# ------------------------------------------------------------------ meshes


def mesh(name, verts, faces, uvs, material):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], faces)
    uv = me.uv_layers.new()
    for poly in me.polygons:
        for li, vi in zip(poly.loop_indices, poly.vertices):
            uv.data[li].uv = uvs[vi]
    me.materials.append(material)
    for p in me.polygons:
        p.use_smooth = True
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    return ob


def build_body(sp_, phase, mat):
    N, M = 72, 48
    ts = np.linspace(0, 1, N + 1) ** 1.15
    top, bot, w = body_at(sp_, ts)
    off = bend(sp_, ts, phase)
    verts, uvs = [], []
    for i, t in enumerate(ts):
        c = (top[i] + bot[i]) / 2
        h = (top[i] - bot[i]) / 2
        for j in range(M + 1):
            th = 2 * math.pi * j / M
            verts.append((t, -w[i] * math.sin(th) + off[i], c + h * math.cos(th)))
            uvs.append((t, j / M))
    faces = []
    for i in range(N):
        for j in range(M):
            a = i * (M + 1) + j
            b = a + M + 1
            faces.append((a, b, b + 1, a + 1))
    # cap the tail stem
    ci = len(verts)
    verts.append((1.0, off[-1], (top[-1] + bot[-1]) / 2))
    uvs.append((1.0, 0.5))
    last = N * (M + 1)
    for j in range(M):
        faces.append((last + j, last + j + 1, ci))
    return mesh('body', verts, faces, uvs, mat)


def outline(kind, a, b, h, top):
    """Fin outline as (t, height-from-body) points, from a to b."""
    s = 1 if top else -1
    if kind == 'spiky':
        pts = [(a, 0)]
        n = 5
        for k in range(n):
            x = a + (b - a) * (k + 0.5) / n
            pts += [(x - (b - a) / n * 0.15, h * 0.65), (x, h), (x + (b - a) / n * 0.3, h * 0.6)]
        pts += [(b, 0)]
    elif kind == 'spines':
        pts = [(a, 0)]
        n = 8
        for k in range(n):
            x = a + (b - a) * (k + 0.5) / n
            hh = h * (0.7 + 0.3 * math.sin(math.pi * (k + 0.5) / n))
            pts += [(x - 0.005, hh * 0.35), (x + 0.004, hh), (x + 0.015, hh * 0.3)]
        pts += [(b, 0)]
    elif kind == 'round':
        pts = [(a + (b - a) * k / 16, h * math.sin(math.pi * k / 16) ** 0.7 * (0.6 + 0.4 * k / 16)) for k in range(17)]
    elif kind == 'long':
        pts = [(a, 0), (a + 0.04, h * 0.8)] + [(a + (b - a) * k / 10, h * (0.85 + 0.15 * math.sin(math.pi * k / 10))) for k in range(1, 10)] + [(b, h * 0.6), (b, 0)]
    elif kind == 'tri':
        pts = [(a, 0), (a + (b - a) * 0.25, h), (b, h * 0.25), (b, 0)]
    elif kind == 'sail':
        pts = [(a, 0), (a + 0.08, h * 0.45), (a + 0.22, h * 0.85), (b + 0.28, h), (b + 0.18, h * 0.72), (b + 0.06, h * 0.32), (b, 0)]
    elif kind == 'banner':
        pts = [(a, 0), (a + 0.02, h * 0.35), (a + 0.07, h * 0.75), (a + 0.16, h), (a + 0.45, h * 0.98),
               (a + 0.7, h * 0.92), (a + 0.5, h * 0.86), (a + 0.22, h * 0.62), (b, h * 0.18), (b, 0)]
    elif kind == 'veil':
        pts = [(a, 0)] + [(a + (b - a) * k / 12 + 0.12 * (k / 12) ** 2, h * math.sin(math.pi * 0.5 * k / 12) * (1 + 0.06 * math.sin(k * 2.3))) for k in range(1, 13)] + [(b + 0.16, h * 0.7), (b + 0.08, h * 0.2), (b, 0)]
    else:
        pts = [(a, 0), ((a + b) / 2, h), (b, 0)]
    return [(x, s * y) for x, y in pts]


def tail_outline(kind, size, spread):
    x0 = 0.985
    if kind == 'fork':
        return [(x0, 0.02), (x0 + size * 0.7, spread), (x0 + size, spread * 1.05), (x0 + size * 0.45, 0.0),
                (x0 + size, -spread * 1.05), (x0 + size * 0.7, -spread), (x0, -0.02)]
    if kind == 'lunate':
        return [(x0, 0.03), (x0 + size * 0.6, spread * 0.8), (x0 + size, spread * 1.1), (x0 + size * 0.72, spread * 0.3),
                (x0 + size * 0.66, 0.0), (x0 + size * 0.72, -spread * 0.3), (x0 + size, -spread * 1.1),
                (x0 + size * 0.6, -spread * 0.8), (x0, -0.03)]
    if kind == 'truncate':
        return [(x0, 0.03), (x0 + size * 0.95, spread), (x0 + size, 0), (x0 + size * 0.95, -spread), (x0, -0.03)]
    if kind == 'fan':
        return [(x0, 0.03)] + [(x0 + size * (0.75 + 0.25 * math.cos(a)), spread * math.sin(a) * 1.05)
                                for a in np.linspace(math.pi / 2 * 0.95, -math.pi / 2 * 0.95, 12)] + [(x0, -0.03)]
    if kind == 'veil':
        pts = [(x0, 0.03)]
        for a in np.linspace(0.95, -0.95, 18):
            r = size * (0.85 + 0.15 * math.sin(a * 7))
            pts.append((x0 + r * math.cos(a * 0.9) * 0.9, spread * math.sin(a) * 1.1 - 0.08 * size * (1 - abs(a))))
        return pts + [(x0, -0.03)]
    # round
    return [(x0, 0.03)] + [(x0 + size * math.cos(a), spread * math.sin(a))
                           for a in np.linspace(math.pi / 2 * 0.9, -math.pi / 2 * 0.9, 12)] + [(x0, -0.03)]


def build_fin(name, pts_tz, sp_, phase, mat, base_tz, y_push=0.0, beat=0.0, along_x=True):
    """A flat fin from an outline in (t, z) with a centre fan for UVs."""
    pts = np.array(pts_tz, dtype=float)
    cx = (pts[:, 0].min() + pts[:, 0].max()) / 2 if along_x else pts[0, 0]
    root = np.array(base_tz)
    verts = [(root[0], 0, root[1])]
    uvs = [(0.0, 0.5)]
    n = len(pts)
    dists = np.hypot(pts[:, 0] - root[0], pts[:, 1] - root[1])
    dmax = dists.max() + 1e-6
    # two rings: halfway and the outline, so rays and edges shade nicely
    for k, frac in enumerate((0.5, 1.0)):
        for i, (x, z) in enumerate(pts):
            px = root[0] + (x - root[0]) * frac
            pz = root[1] + (z - root[1]) * frac
            verts.append((px, 0, pz))
            uvs.append((dists[i] * frac / dmax, i / (n - 1)))
    faces = []
    for i in range(n - 1):
        faces.append((0, 1 + i, 2 + i))
        faces.append((1 + i, 1 + n + i, 2 + n + i, 2 + i))
    verts = np.array(verts)
    t = np.clip(verts[:, 0], 0, 1.4)
    off = bend(sp_, np.minimum(t, 1.0), phase)
    # past the tail stem the fin keeps turning with the beat
    extra = np.maximum(t - 1.0, 0) * beat
    verts[:, 1] = off + extra + y_push
    del cx
    return mesh(name, verts, faces, uvs, mat)


def make_fish(name, s, phase):
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    skin = image(f'{name}_skin', lambda u, v: (s['skin'](u, np.cos(2 * math.pi * v)), np.ones_like(u)))
    finimg = image(f'{name}_fin', s['fin'], 256, 256)
    body_mat = textured(f'{name}_body', skin, metal=s['metal'], rough=s['rough'], sss=0.08)
    fin_mat = textured(f'{name}_finm', finimg, alpha=True, rough=0.5)
    build_body(s, phase, body_mat)

    beat = 0.0 if phase is None else s['swim'] * 4.0 * math.cos(phase - math.pi * 1.2)
    for spec in s['fins']:
        kind = spec[0]
        if kind == 'tail':
            _, shape, size, spread, *col = spec
            m = fin_mat
            if col:
                m = textured(f'{name}_tail', image(f'{name}_tailimg', fin_rays(col[0], alpha=0.9), 256, 256), alpha=True)
            top, bot, _ = body_at(s, np.array([0.985]))
            c = float((top[0] + bot[0]) / 2)
            pts = [(x, c + z) for x, z in tail_outline(shape, size, spread)]
            build_fin('tail', pts, s, phase, m, (0.96, c), beat=beat)
        elif kind in ('dorsal', 'anal'):
            _, a, b, h, shape = spec
            top = kind == 'dorsal'
            ts = np.linspace(a, b, 24)
            tp, bt, _ = body_at(s, ts)
            edge = tp if top else bt
            pts = []
            for x, y in outline(shape, a, b, h, top):
                z0 = float(np.interp(min(x, b), ts, edge))
                pts.append((x, z0 + y))
            mid = (a + b) / 2
            z_root = float(np.interp(mid, ts, edge)) - (0.02 if top else -0.02)
            build_fin(kind, pts, s, phase, fin_mat, (mid, z_root), beat=beat * 0.3)
        elif kind in ('pectoral', 'pectoral_fan', 'pelvic', 'pelvic_long'):
            t0 = spec[1]
            m = fin_mat
            if len(spec) > 2:
                m = textured(f'{name}_pec', image(f'{name}_pecimg', fin_rays(spec[2], alpha=0.85), 256, 256), alpha=True)
            tp, bt, w = body_at(s, np.array([t0]))
            c = float((tp[0] + bt[0]) / 2)
            hh = float(tp[0] - bt[0]) / 2
            flap = 0 if phase is None else 0.25 * math.sin(phase * 2)
            if kind == 'pectoral':
                root = (t0, c - hh * 0.2)
                L = hh * 1.0
                ang = -0.35 - 0.25 * flap
                pts = []
                for a in np.linspace(math.pi * 0.95, -math.pi * 0.95, 14):
                    ex, ez = L * 0.5 * (1 + math.cos(a)), L * 0.22 * math.sin(a)
                    pts.append((t0 + ex * math.cos(ang) - ez * math.sin(ang), root[1] + ex * math.sin(ang) + ez * math.cos(ang)))
                push = -float(w[0]) * 0.95
            elif kind == 'pectoral_fan':
                root = (t0, c - hh * 0.2)
                L = hh * 2.6
                pts = []
                for a in np.linspace(-0.2, -2.0, 9):
                    pts += [(t0 + L * math.cos(a) * 0.85, root[1] + L * math.sin(a) * 0.75),
                            (t0 + L * 0.7 * math.cos(a - 0.1), root[1] + L * 0.7 * math.sin(a - 0.1) * 0.75)]
                push = -float(w[0]) * 0.95
            elif kind == 'pelvic':
                root = (t0, bt[0] + 0.01)
                L = hh * 0.6
                pts = [(t0 - 0.01, root[1]), (t0 + L * 0.9, root[1] - L * 0.8), (t0 + L * 1.1, root[1] - L * 0.6), (t0 + L * 0.6, root[1])]
                push = -float(w[0]) * 0.4
            else:
                root = (t0, bt[0] + 0.01)
                L = hh * 2.2
                pts = [(t0 - 0.01, root[1]), (t0 + L * 0.3, root[1] - L * 0.8), (t0 + L * 0.42, root[1] - L),
                       (t0 + L * 0.2, root[1] - L * 0.5), (t0 + 0.03, root[1])]
                push = -float(w[0]) * 0.4
            build_fin(kind, pts, s, phase, m, root, y_push=push)

    # eyes
    et, ez = s['eye']
    tp, bt, w = body_at(s, np.array([et]))
    c = float((tp[0] + bt[0]) / 2) + float(tp[0] - bt[0]) / 2 * ez
    off = float(bend(s, np.array([et]), phase)[0])
    r = s['eye_r']
    for side in (-1, 1):
        y = side * (float(w[0]) * 0.86) + off
        for nm, rr, col, dy, emit in (('iris', r, s['iris'], 0.0, 0), ('pupil', r * 0.62, '#050505', 0.25, 0),
                                      ('glint', r * 0.2, '#ffffff', 0.62, 3.0)):
            bpy.ops.mesh.primitive_uv_sphere_add(radius=rr, segments=24, ring_count=12,
                                                 location=(et - (r * 0.25 if nm == 'glint' else 0), y + side * r * dy,
                                                           c + (r * 0.3 if nm == 'glint' else 0)))
            o = bpy.context.object
            o.scale = (1, 0.45, 1)
            bpy.ops.object.shade_smooth()
            o.data.materials.append(plain(f'{name}_{nm}', col, rough=0.08, emit=emit))


# ------------------------------------------------------------------- stage


def stage():
    sc = bpy.context.scene
    sc.render.engine = 'BLENDER_EEVEE_NEXT'
    sc.eevee.taa_render_samples = 64
    sc.render.film_transparent = True
    sc.render.resolution_x = 900
    sc.render.resolution_y = 700
    sc.view_settings.view_transform = 'Standard'
    sc.view_settings.look = 'Medium High Contrast'
    world = sc.world or bpy.data.worlds.new('w')
    sc.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes['Background']
    bg.inputs['Color'].default_value = (0.55, 0.7, 0.85, 1)
    bg.inputs['Strength'].default_value = 0.7


def camera_and_lights():
    cam = bpy.data.cameras.new('cam')
    cam.type = 'ORTHO'
    cam.ortho_scale = 2.1
    co = bpy.data.objects.new('cam', cam)
    bpy.context.collection.objects.link(co)
    target = np.array([0.6, 0, 0])
    d = np.array([-0.3, -1.0, 0.32])
    d /= np.linalg.norm(d)
    co.location = tuple(target + d * 6)
    direction = target - np.array(co.location)
    from mathutils import Vector
    co.rotation_euler = Vector(direction).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.camera = co

    def light(kind, energy, loc, color=(1, 1, 1), size=1.0):
        ld = bpy.data.lights.new(kind + str(energy), kind)
        ld.energy = energy
        ld.color = color
        if kind == 'AREA':
            ld.size = size
        lo = bpy.data.objects.new(ld.name, ld)
        bpy.context.collection.objects.link(lo)
        lo.location = loc
        lo.rotation_euler = Vector(np.array(target) - np.array(loc)).to_track_quat('-Z', 'Y').to_euler()

    light('SUN', 3.2, (0.2, -1.5, 3.0), (1.0, 0.97, 0.9))
    light('AREA', 120, (-1.5, -2.5, 0.5), (0.8, 0.9, 1.0), 3)
    light('AREA', 160, (1.8, 1.5, 1.6), (0.75, 0.95, 1.0), 2)


def render(name, tag):
    bpy.context.scene.render.filepath = os.path.join(OUT, f'{name}_{tag}.png')
    bpy.ops.render.render(write_still=True)


def main():
    os.makedirs(OUT, exist_ok=True)
    stage()
    for name, s in SPECIES.items():
        if ONLY and name not in ONLY:
            continue
        for tag, phase in [('rest', None)] + [(str(k), k * math.pi / 2) for k in range(4)]:
            make_fish(name, s, phase)
            camera_and_lights()
            render(name, tag)
        print('fish', name)


main()
