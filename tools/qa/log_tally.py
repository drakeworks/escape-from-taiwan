#!/usr/bin/env python3
"""The log tally (D-260): every ERROR / WARNING line in the latest log of each test, with the tests it appears in,
most widespread first. A passing test can still log engine errors; a new line here is a finding.
Usage: python3 tools/qa/log_tally.py [.qa_logs] > tally.txt"""
import collections, glob, os, re, sys

# Exit-time and headless-only noise (as run_checks.sh ignores), and the display server's mouse warning.
IGNORE = re.compile(r'Resources still in use at exit|ObjectDB instances leaked|mesh_get_surface_count|Parameter "m" is null|'
                    r'Custom cursor shape not supported|Blend file import is enabled|Mouse is not supported|'
                    r'RID allocations of type|Pages in use exist at exit')
d = collections.defaultdict(set)
for f in glob.glob(os.path.join(sys.argv[1] if len(sys.argv) > 1 else '.qa_logs', 'test_*.log')):
    lines = open(f, errors='replace').read().split('\n')
    t = os.path.basename(f)[:-4]
    for i, l in enumerate(lines):
        if re.match(r'^(ERROR|WARNING|SCRIPT ERROR|USER ERROR|USER WARNING)', l) and not IGNORE.search(l):
            at = lines[i + 1].strip() if i + 1 < len(lines) else ''
            key = re.sub(r'[0-9]{3,}|Resource#-?\d+', 'N', l.strip())[:160] + '  || ' + re.sub(r'\d{3,}', 'N', at)[:90]
            d[key].add(t)
for k, v in sorted(d.items(), key=lambda x: -len(x[1])):
    print('%3d  %s   e.g. %s' % (len(v), k, ', '.join(sorted(v)[:3])))
print('LOG TALLY: %d distinct lines' % len(d))
