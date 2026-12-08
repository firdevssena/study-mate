"""The World Tour's realistic map: Natural Earth I shaded relief with
water (public domain), reprojected to the app's Miller map.

    python3 tool/build_world_photo.py /path/to/NE1_LR_LC_SR_W.tif

Download NE1_LR_LC_SR_W.zip from naturalearthdata.com (raster, 1:10m).
Writes assets/worlds/countries/world.jpg (3600×2025), matching
TourRules.project (Miller, north edge 84°, 2400×1350 aspect).
"""

import math
import os
import sys

import numpy as np
from PIL import Image, ImageEnhance

Image.MAX_IMAGE_PIXELS = None
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H = 3600, 2025
ASPECT = 2400 / 1350
mill = lambda lat: 1.25 * np.log(np.tan(math.pi / 4 + 0.4 * lat * math.pi / 180))
YTOP = mill(84.0)
YSPAN = 2 * math.pi / ASPECT

src = Image.open(sys.argv[1]).convert('RGB')
src = src.resize((src.width // 2, src.height // 2), Image.LANCZOS)
a = np.asarray(src)
sh, sw = a.shape[:2]

ys = (np.arange(H) + 0.5) / H
m = YTOP - ys * YSPAN
lat = (np.arctan(np.exp(m / 1.25)) - math.pi / 4) / 0.4 * 180 / math.pi
rows = np.clip(((90 - lat) / 180 * sh).astype(int), 0, sh - 1)
cols = np.clip(((np.arange(W) + 0.5) / W * sw).astype(int), 0, sw - 1)
out = Image.fromarray(a[rows][:, cols])
out = ImageEnhance.Color(out).enhance(1.25)
out = ImageEnhance.Contrast(out).enhance(1.08)
out.save(os.path.join(ROOT, 'assets/worlds/countries/world.jpg'), quality=86, optimize=True)
print('ok', out.size)
