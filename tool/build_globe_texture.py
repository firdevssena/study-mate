"""The World Tour globe's texture: an equirectangular picture of the Earth
built from the app's own Natural Earth map (assets/worlds/countries/map.json).

    python3 tool/build_globe_texture.py

RGB is the day side: biome colours by latitude, deserts, mountains, ice,
lakes, a turquoise shelf along the coasts and deeper water further out.
Alpha is the night side's city lights (scattered over land, denser in the
temperate belt). Writes assets/worlds/countries/earth.png (2048×1024).
"""

import json
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
J = json.load(open(os.path.join(ROOT, 'assets/worlds/countries/map.json')))
Q = J['q']
W, H = 2048, 1024

# Must match TourRules.project (Miller, north edge 84°, 2400×1350).
ASPECT = 2400 / 1350
mill = lambda lat: 1.25 * math.log(math.tan(math.pi / 4 + 0.4 * lat * math.pi / 180))
YTOP = mill(84)
YSPAN = 2 * math.pi / ASPECT


def unproject(x, y):
    m = YTOP - y * YSPAN
    lat = (math.atan(math.exp(m / 1.25)) - math.pi / 4) / 0.4 * 180 / math.pi
    return x * 360 - 180, lat


def px(lon, lat):
    return (lon + 180) / 360 * W, (90 - lat) / 180 * H


def shapes(key):
    return [[px(*unproject(s[i] / Q, s[i + 1] / Q)) for i in range(0, len(s) - 1, 2)] for s in J[key]]


def mask(key, blur=0):
    im = Image.new('L', (W, H), 0)
    d = ImageDraw.Draw(im)
    for s in shapes(key):
        if len(s) >= 3:
            d.polygon(s, fill=255)
    if blur:
        im = im.filter(ImageFilter.GaussianBlur(blur))
    return np.asarray(im).astype(float) / 255


def hexc(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255


BIOMES = [(90, '#F4F7F6'), (84, '#F4F7F6'), (70, '#B9CC98'), (58, '#4E8F45'), (45, '#6FA84E'),
          (34, '#C9B56A'), (22, '#D9BF78'), (10, '#3F9038'), (-8, '#2F8530'), (-22, '#C6B26A'),
          (-36, '#7DAF58'), (-52, '#98B88A'), (-64, '#F1F5F4'), (-90, '#F1F5F4')]


def by_latitude(stops):
    lats = 90 - (np.arange(H) + 0.5) / H * 180
    out = np.zeros((H, 3))
    for i, lat in enumerate(lats):
        for (a, ca), (b, cb) in zip(stops, stops[1:]):
            if b <= lat <= a:
                t = (a - lat) / (a - b) if a != b else 0
                out[i] = hexc(ca) * (1 - t) + hexc(cb) * t
                break
    return out[:, None, :]


def main():
    land = mask('land')
    lakes = mask('lakes')
    desert = mask('deserts', 3)
    mount = mask('mountains', 2)
    ice = mask('glaciers', 1)
    shelf = mask('land', 14)
    rnd = np.random.default_rng(4)
    noise = Image.fromarray((rnd.random((H // 8, W // 8)) * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)
    noise = np.asarray(noise.filter(ImageFilter.GaussianBlur(6))).astype(float) / 255 - 0.5

    # Water: deep blue, lighter over the shelf, slightly varied.
    deep, mid, shallow = hexc('#123E7A'), hexc('#1D5FA0'), hexc('#3FA6C4')
    w = np.clip(shelf * 1.6, 0, 1)[..., None]
    water = deep * (1 - w) + mid * w
    near = np.clip((shelf - 0.35) * 2.5, 0, 1)[..., None]
    water = water * (1 - near) + shallow * near
    water = water * (1 + noise[..., None] * 0.15)

    # Land: biomes, then deserts, mountains (darker, a little shaded) and ice.
    ground = np.broadcast_to(by_latitude(BIOMES), (H, W, 3)).copy()
    ground *= (1 + noise[..., None] * 0.35)
    ground = ground * (1 - desert[..., None]) + hexc('#DCC08A') * desert[..., None]
    ground = ground * (1 - mount[..., None] * 0.55) + hexc('#7C6A50') * mount[..., None] * 0.55
    ground = ground * (1 - ice[..., None]) + hexc('#F2F6F8') * ice[..., None]

    rgb = water * (1 - land[..., None]) + ground * land[..., None]
    rgb = rgb * (1 - lakes[..., None]) + hexc('#2E78B0') * lakes[..., None]

    # City lights: random sparks on land, weighted to where people live.
    lats = 90 - (np.arange(H) + 0.5) / H * 180
    belt = np.exp(-((lats - 35) / 18) ** 2) + 0.6 * np.exp(-((lats - 5) / 15) ** 2) + 0.3
    sparks = (rnd.random((H, W)) < 0.05 * belt[:, None]) * land * (1 - ice) * (1 - desert * 0.8)
    lights = Image.fromarray((sparks * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))
    lights = np.clip(np.asarray(lights).astype(float) / 255 * 3, 0, 1)

    out = np.dstack([np.clip(rgb, 0, 1), lights])
    Image.fromarray((out * 255).astype(np.uint8), 'RGBA').save(
        os.path.join(ROOT, 'assets/worlds/countries/earth.png'), optimize=True)
    print('earth.png', W, H)


if __name__ == '__main__':
    main()
