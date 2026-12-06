"""Builds assets/worlds/countries/map.json from Natural Earth (public domain).

Usage:
    python3 -I tool/build_world_map.py <natural-earth-geojson-dir> <out.json>

Needs these 1:50m files from github.com/nvkelso/natural-earth-vector/geojson:
ne_50m_land, ne_50m_lakes, ne_50m_admin_0_boundary_lines_land,
ne_50m_geography_regions_polys, ne_50m_glaciated_areas,
ne_50m_rivers_lake_centerlines.

Output: normalised (0-1) Miller-projected coordinates, simplified for a
2400x1350 scene, quantised to integers (value / Q). The projection must match
TourRules.project in lib/features/world/domain/tour.dart.
"""

import json
import math
import os
import sys

NORTH = 84.0  # top edge latitude
ASPECT = 2400 / 1350  # scene width / height
Q = 20000  # quantisation steps per unit
TOL = 0.00045  # Douglas-Peucker tolerance in normalised x units (~1 px)


def miller(lat):
    return 1.25 * math.log(math.tan(math.pi / 4 + 0.4 * math.radians(lat)))


Y_TOP = miller(NORTH)
Y_SPAN = 2 * math.pi / ASPECT  # keep true proportions: x span is 2*pi
Y_BOTTOM = Y_TOP - Y_SPAN
SOUTH = math.degrees((math.atan(math.exp(Y_BOTTOM / 1.25)) - math.pi / 4) / 0.4)


def project(lon, lat):
    lat = max(min(lat, 89.0), -89.0)
    return ((lon + 180) / 360, (Y_TOP - miller(lat)) / Y_SPAN)


def dp(points, tol):
    """Douglas-Peucker, iterative."""
    if len(points) < 3:
        return points
    keep = [False] * len(points)
    keep[0] = keep[-1] = True
    stack = [(0, len(points) - 1)]
    while stack:
        a, b = stack.pop()
        ax, ay = points[a]
        bx, by = points[b]
        dx, dy = bx - ax, by - ay
        norm = math.hypot(dx, dy) or 1e-12
        best, idx = 0.0, -1
        for i in range(a + 1, b):
            px, py = points[i]
            d = abs(dy * px - dx * py + bx * ay - by * ax) / norm
            if d > best:
                best, idx = d, i
        if best > tol and idx > 0:
            keep[idx] = True
            stack += [(a, idx), (idx, b)]
    return [p for p, k in zip(points, keep) if k]


def dp_ring(points, tol):
    """Closed ring: split at the point farthest from the start, then simplify both halves."""
    pts = points[:-1] if len(points) > 1 and points[0] == points[-1] else points
    if len(pts) < 4:
        return pts
    x0, y0 = pts[0]
    far = max(range(len(pts)), key=lambda i: (pts[i][0] - x0) ** 2 + (pts[i][1] - y0) ** 2)
    a = dp(pts[: far + 1], tol)
    b = dp(pts[far:] + [pts[0]], tol)
    return a + b[1:-1]


def area(pts):
    return abs(sum(x1 * y2 - x2 * y1 for (x1, y1), (x2, y2) in zip(pts, pts[1:] + pts[:1]))) / 2


def quant(pts):
    out = []
    for x, y in pts:
        out += [round(x * Q), round(y * Q)]
    return out


def rings(geom):
    t, c = geom['type'], geom['coordinates']
    if t == 'Polygon':
        return [c[0]]
    if t == 'MultiPolygon':
        return [p[0] for p in c]
    return []


def lines(geom):
    t, c = geom['type'], geom['coordinates']
    if t == 'LineString':
        return [c]
    if t == 'MultiLineString':
        return c
    return []


def load(d, name):
    with open(os.path.join(d, name + '.geojson'), encoding='utf-8') as f:
        return json.load(f)['features']


def polys(features, min_area, tol=TOL, keep=lambda p: True):
    out = []
    for f in features:
        if not keep(f['properties']):
            continue
        for ring in rings(f['geometry']):
            pts = dp_ring([project(lon, lat) for lon, lat, *_ in ring], tol)
            if len(pts) >= 3 and area(pts) >= min_area and min(y for _, y in pts) < 1.02:
                out.append(quant(pts))
    return out


def polylines(features, tol=TOL, keep=lambda p: True):
    out = []
    for f in features:
        if not keep(f['properties']):
            continue
        for line in lines(f['geometry']):
            pts = dp([project(lon, lat) for lon, lat, *_ in line], tol)
            if len(pts) >= 2:
                out.append(quant(pts))
    return out


def prop(p, k):
    return p.get(k.upper(), p.get(k.lower()))


def main(src, dst):
    regions = load(src, 'ne_50m_geography_regions_polys')
    cla = lambda c: (lambda p: prop(p, 'featurecla') == c)
    data = {
        'source': 'Natural Earth 1:50m (public domain), naturalearthdata.com',
        'projection': 'miller',
        'north': NORTH,
        'south': round(SOUTH, 4),
        'q': Q,
        'land': polys(load(src, 'ne_50m_land'), 2e-6),
        'lakes': polys(load(src, 'ne_50m_lakes'), 4e-6, keep=lambda p: (prop(p, 'scalerank') or 9) <= 4),
        'glaciers': polys(load(src, 'ne_50m_glaciated_areas'), 4e-6),
        'deserts': polys(regions, 1e-5, tol=TOL * 2, keep=cla('Desert')),
        'mountains': polys(regions, 4e-6, tol=TOL * 2, keep=cla('Range/mtn')),
        'borders': polylines(load(src, 'ne_50m_admin_0_boundary_lines_land')),
        'rivers': polylines(load(src, 'ne_50m_rivers_lake_centerlines'), tol=TOL * 1.5,
                            keep=lambda p: (prop(p, 'scalerank') or 9) <= 4),
    }
    with open(dst, 'w', encoding='utf-8') as f:
        json.dump(data, f, separators=(',', ':'))
    for k, v in data.items():
        if isinstance(v, list):
            print(f'{k}: {len(v)} shapes, {sum(len(s) for s in v) // 2} points')
    print(f'south edge latitude: {SOUTH:.2f}; size: {os.path.getsize(dst) // 1024} KB')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
