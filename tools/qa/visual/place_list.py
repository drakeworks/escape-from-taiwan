#!/usr/bin/env python3
"""WP-198: the places to photograph, from the coverage map: python3 tools/qa/visual/place_list.py
Everything a player can use (documentation/development/coverage.tsv) is gathered into places, one for every 7 m on the
same floor; shot_grid.gd adds the mission places from the story's own positions. Writes tools/qa/visual/places.json:
region -> [name, x, y, z, how many things], and prints the count."""
import csv, json, os, re
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
R, H = 7.0, 2.2
SKIP = {'T101Button', 'PenglaiGuard', 'Survivor', 'DrivableCar', 'TravelExit'}   # alike floor by floor, or they move
out = {}
rows = [r for r in csv.DictReader(open(ROOT + '/documentation/development/coverage.tsv'), delimiter='\t') if r['kind'] not in SKIP and r['x']]
for r in rows:
    p = (float(r['x']), float(r['y']), float(r['z'])); places = out.setdefault(r['region'], [])
    name = re.sub(r'[^a-z0-9]+', '_', re.sub(r'^@?(Loot_)?', '', r['name']).lower()).strip('_') or r['kind'].lower()
    near = [q for q in places if abs(q['y'] - p[1]) < H and ((q['x'] - p[0]) ** 2 + (q['z'] - p[2]) ** 2) ** 0.5 < R]
    if near:
        q = min(near, key=lambda q: (q['x'] - p[0]) ** 2 + (q['z'] - p[2]) ** 2); q['n'] += 1
    else: places.append({'name': name, 'x': p[0], 'y': p[1], 'z': p[2], 'n': 1})
res = {}
for reg, places in sorted(out.items()):
    seen = {}; L = []
    for q in sorted(places, key=lambda q: (round(q['x'] / 40), q['z'], q['x'], q['y'])):   # along strips, so streaming moves little
        n = q['name']; seen[n] = seen.get(n, 0) + 1
        L.append([n if seen[n] == 1 else '%s_%d' % (n, seen[n]), round(q['x'], 2), round(q['y'], 2), round(q['z'], 2), q['n']])
    res[reg] = L
json.dump(res, open(ROOT + '/tools/qa/visual/places.json', 'w'), indent=0)
print({k: len(v) for k, v in res.items()}, sum(map(len, res.values())), 'places for', len(rows), 'things')
