#!/usr/bin/env python3
"""WP-194 coverage map: what a player can meet, and which checks cover it.

Inputs: the census JSON per region (census.tscn), the project's tests (tools/qa/tests/*.gd), the mission data
(game/missions/**/*.tres), the item definitions, the asset catalog, the UI scripts, and the last visual runs
(tools/qa/coverage/last_runs/: the shot grid's views, the turntable subjects, the UI-size screens).

Usage: python3 tools/qa/coverage/coverage_map.py <census_dir> [--out documentation/development]
Writes COVERAGE_MAP.md (the summary and the gaps) and coverage.tsv (one row per thing) in --out.

How a thing counts as covered (stated in the report too):
- named by a test: a test file contains its node name (names Godot made up, "@...", and generic names are skipped),
  its mission or objective id, or its item id;
- its kind tested: a test names its class (for example SurvivalDoor), so the class's code is exercised somewhere,
  though maybe not on this one;
- pictured: a shot-grid view of the same region has its eye within 25 m and the thing within 50 degrees of the
  view direction (and in the 75-degree frame);
- the scene audit covers every region's geometry, so it is not a column.
Matching by name undercounts tests that reach things through helpers; the report says so.
"""
import csv, glob, json, math, os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
GENERIC = {'body', 'mesh', 'shape', 'collision', 'interaction', 'root', 'model', 'door', 'container', 'crate',
           'box', 'basicinteraction', 'leaf', 'button', 'control', 'panel', 'sign', 'light', 'area'}


def read(p):
    return open(p, encoding='utf-8', errors='replace').read()


def tests_text():
    out = {}
    for f in sorted(glob.glob(os.path.join(ROOT, 'tools/qa/tests/*.gd'))):
        out[os.path.basename(f)[:-3]] = read(f)
    return out


def tests_naming(tests, token):
    """Tests whose text contains token as a whole word (quoted or as an identifier)."""
    if not token or len(token) < 4:
        return []
    pat = re.compile(r'(?<![A-Za-z0-9_])' + re.escape(token) + r'(?![A-Za-z0-9_])')
    return [t for t, s in tests.items() if pat.search(s)]


def missions():
    out = []
    for f in sorted(glob.glob(os.path.join(ROOT, 'game/missions/**/*.tres'), recursive=True)):
        s = read(f)
        mid = re.search(r'^id = &?"([^"]+)"', s.split('[resource]')[-1], re.M)
        title = re.search(r'^title = "([^"]+)"', s, re.M)
        objs = []
        for blk in re.split(r'\n\[sub_resource', s):
            oid = re.search(r'^id = &?"([^"]+)"', blk, re.M)
            txt = re.search(r'^text = "([^"]+)"', blk, re.M)
            if oid and txt:
                objs.append((oid.group(1), txt.group(1)))
        out.append({'file': os.path.relpath(f, ROOT), 'id': mid.group(1) if mid else os.path.basename(f)[:-5],
                    'title': title.group(1) if title else '', 'objectives': objs})
    return out


def items():
    out = []
    for f in sorted(glob.glob(os.path.join(ROOT, 'game/items/definitions/**/*.tres'), recursive=True)):
        m = re.search(r'^id = &?"([^"]+)"', read(f), re.M)
        if m:
            out.append({'id': m.group(1), 'file': os.path.relpath(f, ROOT)})
    return out


def catalog():
    s = read(os.path.join(ROOT, 'game/assets/asset_catalog.tres'))
    return sorted(set(re.findall(r'"((?:character|weapon|arms|vehicle|prop)\.[a-z_0-9]+)": \{', s)))


def ui_scripts():
    out = []
    for f in sorted(glob.glob(os.path.join(ROOT, 'game/ui/**/*.gd'), recursive=True)):
        s = read(f)
        if re.search(r'^extends (CanvasLayer|Control|PanelContainer|MarginContainer)', s, re.M):
            out.append(os.path.relpath(f, ROOT))
    return out


def pictured(thing, views):
    p = thing['position']
    for v in views:
        e, l = v['eye'], v['look']
        dx, dz = p[0] - e[0], p[2] - e[2]
        d = math.hypot(dx, dz)
        if d > 25.0:
            continue
        if d < 1.0:
            return v['file']
        lx, lz = l[0] - e[0], l[2] - e[2]
        ln = math.hypot(lx, lz) or 1.0
        cos = (dx * lx + dz * lz) / (d * ln)
        if cos > math.cos(math.radians(50)):
            return v['file']
    return ''


def main():
    args = sys.argv[1:]
    out_dir = os.path.join(ROOT, 'documentation/development')
    if '--out' in args:
        out_dir = args[args.index('--out') + 1]
        del args[args.index('--out'):args.index('--out') + 2]
    census_dir = args[0] if args else '/tmp/coverage'
    os.makedirs(out_dir, exist_ok=True)
    tests = tests_text()
    runs = os.path.join(ROOT, 'tools/qa/coverage/last_runs')
    grid = json.load(open(os.path.join(runs, 'shot_grid.json')))['images']
    turn = json.load(open(os.path.join(runs, 'turntable.json')))['subjects']
    ui = json.load(open(os.path.join(runs, 'ui_sizes.json')))['screens']
    rows, summary, places_out = [], {}, []
    class_tested = {}
    regions = []
    for f in sorted(glob.glob(os.path.join(census_dir, 'census_*.json'))):
        c = json.load(open(f))
        regions.append(c)
        views = [v for v in grid if v['region'] == c['region'] and v['kind'] != 'sky']
        for t in c['things']:
            name = t['name']
            named = [] if name.startswith('@') or name.lower().rstrip('0123456789_#') in GENERIC else tests_naming(tests, name)
            kinds = [k for k in t['kinds'] if not k.startswith('interact:')] or [t['kinds'][0]]
            kind = kinds[0]
            for k in t['kinds']:
                cls = k.split(':', 1)[-1]
                if cls not in class_tested:
                    class_tested[cls] = tests_naming(tests, cls)
            kt = sorted({x for k in t['kinds'] for x in class_tested[k.split(':', 1)[-1]]})
            pic = pictured(t, views)
            rows.append({'region': c['region'], 'kind': kind, 'path': t['path'], 'name': name,
                         'prompts': ' | '.join(t['prompts']), 'x': t['position'][0], 'y': t['position'][1],
                         'z': t['position'][2], 'named_by_tests': ' '.join(named[:5]), 'kind_tested_by': len(kt),
                         'pictured_in': pic})
            s = summary.setdefault((c['region'], kind), {'n': 0, 'named': 0, 'kind_tested': 0, 'pictured': 0})
            s['n'] += 1
            s['named'] += 1 if named else 0
            s['kind_tested'] += 1 if kt else 0
            s['pictured'] += 1 if pic else 0
        for p in c['places']:
            # A place's extent: the things under it (a district's node sits at the origin), else 60 m round its node.
            inside = [t['position'] for t in c['things'] if t['path'].startswith(p['path'] + '/')]
            if inside:
                x0 = min(q[0] for q in inside) - 20; x1 = max(q[0] for q in inside) + 20
                z0 = min(q[2] for q in inside) - 20; z1 = max(q[2] for q in inside) + 20
                views_near = [v for v in views if x0 <= v['eye'][0] <= x1 and z0 <= v['eye'][2] <= z1]
            else:
                views_near = [v for v in views if math.hypot(v['eye'][0] - p['position'][0], v['eye'][2] - p['position'][2]) < 60]
            places_out.append({'region': c['region'], 'kind': p['kind'], 'path': p['path'], 'class': p.get('class', ''),
                               'views_within_60m': len(views_near), 'things': len(inside), 'named_by_tests': len(tests_naming(tests, p['path'].split('/')[-1]))})
    with open(os.path.join(out_dir, 'coverage.tsv'), 'w', newline='') as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0].keys()), delimiter='\t')  # .tsv: Godot would import a .csv as a translation
        w.writeheader()
        w.writerows(rows)
    ms = missions()
    its = items()
    cat = catalog()
    turned = {s['id'] for s in turn}
    uis = ui_scripts()
    md = ['# Coverage map (WP-194, D-262)', '',
          'Generated by `tools/qa/coverage/coverage_map.py` from the census (`census.tscn`), the %d tests, the mission '
          'and item data, the asset catalog, the UI scripts and the last visual runs. One row per thing: `coverage.tsv`.' % len(tests), '',
          '**How coverage is counted.** *Named*: a test names this one (node name, mission or objective id, item id). '
          'A kind with no test naming its class is listed below (every other kind\'s code is exercised somewhere, maybe not on this one). '
          '*Pictured*: a shot-grid view (0241) within 25 m looks at it. Name matching misses tests that reach things '
          'through helpers, so *named* is a floor, not the truth. The scene audit covers every region\'s geometry.', '',
          '## Things a player can meet, by region and kind', '',
          '| region | kind | count | named by a test | pictured |', '|---|---|---|---|---|']
    tot = {'n': 0, 'named': 0, 'kind_tested': 0, 'pictured': 0}
    for (r, k), s in sorted(summary.items(), key=lambda x: (x[0][0], -x[1]['n'])):
        md.append('| %s | %s | %d | %d | %d |' % (r, k, s['n'], s['named'], s['pictured']))
        for key in tot:
            tot[key] += s[key]
    md.append('| **all** | | **%d** | **%d (%d%%)** | **%d (%d%%)** |' % (
        tot['n'], tot['named'], 100 * tot['named'] // max(1, tot['n']), tot['pictured'], 100 * tot['pictured'] // max(1, tot['n'])))
    md += ['', 'Census hand check (the engine\'s own counts against the census): ' + '; '.join(
        '%s %s' % (c['region'], json.dumps(c['hand_count'])) for c in regions), '',
        'Notes: ' + ' '.join(sorted({n for c in regions for n in c['notes']})), '']
    untested_kinds = sorted(k for k, v in class_tested.items() if not v)
    md += ['## Kinds no test names', '', ', '.join(untested_kinds) or 'none', '']
    md += ['## Places', '', '| region | place | kind | things in it | shot-grid views over it | tests naming it |', '|---|---|---|---|---|---|']
    for p in places_out:
        md.append('| %s | %s | %s | %d | %d | %d |' % (p['region'], p['path'], p['kind'], p['things'], p['views_within_60m'], p['named_by_tests']))
    m_rows, m_none, o_tot, o_named = [], [], 0, 0
    for m in ms:
        mt = tests_naming(tests, m['id'])
        on = [o for o in m['objectives'] if tests_naming(tests, o[0])]
        o_tot += len(m['objectives'])
        o_named += len(on)
        if not mt:
            m_none.append(m['id'])
        m_rows.append('| %s | %s | %d | %d/%d |' % (m['id'], m['title'], len(mt), len(on), len(m['objectives'])))
    md += ['', '## Missions (%d, %d objectives; %d objectives named by a test)' % (len(ms), o_tot, o_named), '',
           '| mission | title | tests naming it | objectives named |', '|---|---|---|---|'] + m_rows
    md += ['', 'Missions no test names: ' + (', '.join(m_none) or 'none'), '']
    i_none = [i['id'] for i in its if not tests_naming(tests, i['id'])]
    md += ['## Items (%d)' % len(its), '', '%d named by a test; not named: %s' % (len(its) - len(i_none), ', '.join(i_none) or 'none'), '']
    c_none = [c for c in cat if c.split('.', 1)[1] not in turned and c not in turned]
    md += ['## Catalog models (%d)' % len(cat), '', 'On the 0241 turntables: %d of %d subjects; catalog entries not on them: %s' % (
        len(turned), len(turn), ', '.join(c_none) or 'none'), '']
    ui_none = [u for u in uis if not any(sc.split('_')[0] in u for sc in ui)]
    md += ['## Screens', '', 'UI-size screens (0241): %s.' % ', '.join(ui), '',
           'UI scripts whose folder or name matches no UI-size screen (%d of %d; some are HUD parts, not screens): %s' % (
               len(ui_none), len(uis), ', '.join(os.path.basename(u) for u in ui_none)), '']
    # The gaps, ranked: what the next packages take first.
    gaps = sorted(((s['n'] - s['named'], r, k, s) for (r, k), s in summary.items()), reverse=True)
    md += ['## The gaps, ranked (the next packages\' work list)', '',
           '1. **Interaction sweep (WP-195):** things no test names, by count: ' + '; '.join(
               '%s %s %d of %d' % (r, k, n, s['n']) for n, r, k, s in gaps[:12] if n > 0) + '.',
           '2. **Movement sweep (WP-196):** doors and lifts: ' + '; '.join(
               '%s %s %d' % (r, k, s['n']) for (r, k), s in sorted(summary.items()) if k in ('SurvivalDoor', 'StoreDoorLeaf', 'T101Button')) + '.',
           '3. **Mission bots (WP-197):** %d missions no test names; %d of %d objectives not named.' % (len(m_none), o_tot - o_named, o_tot),
           '4. **Dense visual sweep (WP-198):** %d of %d things not pictured; places with no shot-grid view over them: %s.' % (
               tot['n'] - tot['pictured'], tot['n'], ', '.join('%s/%s' % (p['region'], p['path']) for p in places_out if p['views_within_60m'] == 0) or 'none'),
           '']
    open(os.path.join(out_dir, 'COVERAGE_MAP.md'), 'w').write('\n'.join(md) + '\n')
    print('COVERAGE MAP: %d things, %d named by tests, %d kind tested, %d pictured; %d missions (%d not named); %d items (%d not named)' % (
        tot['n'], tot['named'], tot['kind_tested'], tot['pictured'], len(ms), len(m_none), len(its), len(i_none)))


if __name__ == '__main__':
    main()
