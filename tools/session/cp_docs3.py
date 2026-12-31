"""Common checkpoint doc updates: python3 cp_docs.py <json spec>. Spec keys: cp, prev_cp, wp, title, d, d_row, d_sec,
changelog, devlog, state_line, state_bullet, handover_stop, handover_next (list), completed, tests_total, manifest_changes, next_rec,
roadmap_complete_add (wp id), wp_entry (python source), phase_row (old,new) optional, ki (list of [id, status, resolution])."""
import json, sys, re
R = '/home/claude/ckpt/EscapeFromTaiwan/'
D = R + 'documentation/'
sp = json.load(open(sys.argv[1]))
def edit(p, pairs):
    s = open(p).read()
    for a, b in pairs:
        assert a in s, (p, a[:80]); s = s.replace(a, b, 1)
    open(p, 'w').write(s)
cp, prev = sp['cp'], sp['prev_cp']
# wpgen: complete the packages in sp['wps'] ([{wp, evidence, testing}])
s = open(R + 'tools/wpgen/wp_data_c.py').read()
was = {}
for q in sp['wps']:
    i = s.index('wp(id="%s"' % q['wp']); j = s.find('\nwp(id=', i + 5); j = len(s) if j < 0 else j
    blk = s[i:j]
    was[q['wp']] = re.search(r'status="([A-Z ]+)"', blk).group(1)
    blk = re.sub(r', completed_in="[^"]*"', '', blk)
    blk = re.sub(r'status="[A-Z ]+"', 'status="%s", completed_in="%s"' % (q.get('status', 'COMPLETE'), cp), blk, count=1)
    _ev = 'evidence=' + json.dumps(q['evidence'], ensure_ascii=False)
    blk = re.sub(r'evidence="[^"]*"', lambda m: _ev, blk, count=1)
    if q.get('testing'):
        a = blk.index('testing=['); b = blk.index('],\n   risks=', a)
        blk = blk[:a] + 'testing=' + json.dumps(q['testing'], ensure_ascii=False) + blk[b + 1:]
    s = s[:i] + blk + s[j:]
open(R + 'tools/wpgen/wp_data_c.py', 'w').write(s)
# decisions
s = open(D + 'project/PROJECT_DECISIONS.md').read()
last = sorted(re.findall(r'^\| (D-\d+) \|', s, re.M), key=lambda x: int(x[2:]))[-1]
row = [l for l in s.split('\n') if l.startswith('| %s |' % last)][0]
s = s.replace(row, row + '\n' + sp['d_row'], 1)
m = re.search(r'^### %s ' % last, s, re.M)
s = s[:m.start()] + sp['d_sec'].rstrip('\n') + '\n\n' + s[m.start():]
open(D + 'project/PROJECT_DECISIONS.md', 'w').write(s)
# known issues
if sp.get('ki'):
    lines = open(D + 'progress/KNOWN_ISSUES.md').read().split('\n')
    for kid, st, res in sp['ki']:
        for i, l in enumerate(lines):
            if l.startswith('| %s |' % kid):
                c = l.split('|'); c[4] = ' ' + st + ' '; c[6] = ' ' + res + ' '; lines[i] = '|'.join(c)
    open(D + 'progress/KNOWN_ISSUES.md', 'w').write('\n'.join(lines))
# changelog, devlog
s = open(D + 'progress/CHANGELOG.md').read(); i = s.index('## Checkpoint %s' % prev)
open(D + 'progress/CHANGELOG.md', 'w').write(s[:i] + sp['changelog'].rstrip('\n') + '\n\n' + s[i:])
s = open(D + 'progress/DEVELOPMENT_LOG.md').read(); i = s.index('## Checkpoint %s' % prev)
open(D + 'progress/DEVELOPMENT_LOG.md', 'w').write(s[:i] + sp['devlog'].rstrip('\n') + '\n\n' + s[i:])
# state
s = open(D + 'project/CURRENT_PROJECT_STATE.md').read()
s = re.sub(r'\*\*Checkpoint:\*\* \d+ · \*\*Date:\*\* [\d-]+ · \*\*Last work packages:\*\* ', '**Checkpoint:** %s · **Date:** 2026-12-26 · **Last work packages:** %s, ' % (cp, sp['state_line']), s, count=1)
i = s.index('- **The records (WP-154')
s = s[:i] + sp['state_bullet'] + '\n' + s[i:]
open(D + 'project/CURRENT_PROJECT_STATE.md', 'w').write(s)
# roadmap
s = open(D + 'roadmap/MASTER_ROADMAP.md').read()
N = len(sp['wps']); ids = ', '.join(q['wp'] for q in sp['wps'])
c = int(re.search(r'\*\*(\d+) COMPLETE\*\*', s).group(1))
s = s.replace('**%d COMPLETE**' % c, '**%d COMPLETE**' % (c + N), 1)
s = re.sub(r'(WP-\d+)\), 3 TESTED', r'\1, %s), 3 TESTED' % ids, s, count=1)
s = re.sub(r'(WP-\d+)\), 4 TESTED', r'\1, %s), 4 TESTED' % ids, s, count=1)
m = re.search(r'(\d+) detailed and planned and (\d+) BLOCKED', s)
if m:
    r_, b_ = int(m.group(1)), int(m.group(2))
    for q in was.values():
        if q == 'NOT STARTED': r_ -= 1
        else: b_ -= 1
    s = s.replace(m.group(0), '%d detailed and planned and %d BLOCKED' % (r_, b_), 1)
s = re.sub(r'counted from the register (at|after) \d+\)', 'counted from the register at %s)' % cp, s, count=1)
open(D + 'roadmap/MASTER_ROADMAP.md', 'w').write(s)
# the release-plan row's status
s = open(D + 'roadmap/MASTER_ROADMAP.md').read()
for q in sp['wps']:
    s = re.sub(r'(\| %s [^\n]*?\| P\d \| )(NOT STARTED|BLOCKED)( \|)' % re.escape(q['wp']), r'\1COMPLETE (%s)\3' % cp, s)
open(D + 'roadmap/MASTER_ROADMAP.md', 'w').write(s)
if sp.get('phase_row'):
    edit(D + 'roadmap/DEVELOPMENT_PHASES.md', [tuple(sp['phase_row'])])
# handover
p = D + 'progress/NEXT_SESSION_HANDOVER.md'; s = open(p).read()
i = s.index('## Stopping point (checkpoint %s)' % prev); j = s.index('- **Last full QA')
s = s[:i] + '## Stopping point (checkpoint %s)\n\n' % cp + sp['handover_stop'].rstrip('\n') + '\n\n' + s[j:]
i = s.index('- **Next packages, by the roadmap\'s priorities:**'); j = s.index('- **New sign text**')
s = s[:i] + "- **Next packages, by the roadmap's priorities:**\n" + '\n'.join(sp['handover_next']) + '\n' + s[j:]
s = re.sub(r'- \*\*Checkpoint:\*\* \d+ \(`EscapeFromTaiwan_Checkpoint_\d+\.zip`\) · \*\*Date:\*\* [\d-]+\.', '- **Checkpoint:** %s (`EscapeFromTaiwan_Checkpoint_%s.zip`) · **Date:** 2026-12-26.' % (cp, cp), s, count=1)
s = re.sub(r'- \*\*Work packages:\*\* (\d+), of which (\d+) are complete', lambda m: '- **Work packages:** %d, of which %d are complete' % (int(m.group(1)), int(m.group(2)) + len(sp['wps'])), s, count=1)
s = s.replace('- **Completed at %s:**' % prev, '- **Completed at %s:** %s\n- **Completed at %s:**' % (cp, sp['completed'], prev), 1)
s = re.sub(r'- \*\*The suite:\*\* \d+ tests', '- **The suite:** %d tests' % sp['tests_total'], s, count=1)
open(p, 'w').write(s)
# manifest
p = R + 'CHECKPOINT_MANIFEST.md'; s = open(p).read()
i = s.index('| Checkpoint number |'); j = s.index('## Documentation included')
s = s[:i] + '''| Checkpoint number | %s |
| Archive | `EscapeFromTaiwan_Checkpoint_%s.zip` |
| Date | 2026-12-26 |
| Work package | %s: %s (%s); COMPLETE |
| Current phase | %s |
| Milestones | M0 reached; M1 candidate (the user's checklist open); M2 signed off (0088); M3 in progress; M4/M5/M6 packages under way |
| Previous checkpoint | %s |
| Godot version | 4.2.2-stable (standard build); export templates 4.2.2 for builds (`tools/build/fetch_templates.py`) |
| Git | Branch `escape-from-taiwan`; commit "%s: %s (checkpoint %s)" (`.git/` is not included in the archive: a new session starts a fresh repository) |

## Important changes in this checkpoint
%s
- %s
- Full list: `documentation/progress/CHANGELOG.md`.

''' % (cp, cp, sp['wp'], sp['title'], sp['d'], sp['phases_line'], prev, sp['wp'], sp['title'], cp, sp['manifest_changes'].rstrip('\n'), sp['qa_line']) + s[j:]
s = re.sub(r'PROJECT_DECISIONS \(to D-\d+\)', 'PROJECT_DECISIONS (to %s)' % sp['d'], s)
i = s.index('## Next recommended work package')
s = s[:i] + '## Next recommended work package\n' + sp['next_rec'].rstrip('\n') + '\n'
open(p, 'w').write(s)
print('docs ok')
