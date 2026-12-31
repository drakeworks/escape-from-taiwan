import re, collections, json
def sub(f,pairs):
    s=open(f).read()
    for a,b in pairs:
        n=s; s=re.sub(a,lambda m,b=b: m.expand(b) if '\\' in b else b,s,count=1,flags=re.M); print('ok ' if n!=s else 'NOT',f.split('/')[-1],a[:70])
    open(f,'w').write(s)
D='documentation/'; H=D+'progress/NEXT_SESSION_HANDOVER.md'; R=D+'roadmap/MASTER_ROADMAP.md'
reg=open(D+'roadmap/WORK_PACKAGE_REGISTER.md').read()
st=collections.Counter(re.findall(r'^\| WP-\d+ \| [^|]*(?:\[[^\]]*\]\([^)]*\))?[^|]*\| P\d \| ([A-Z ]+?) \|',reg,re.M)); N=sum(st.values()); print(st,N); C=st['COMPLETE']
sub(H,[(r'^- \*\*Work packages:\*\* \d+, of which .*?1 an outline \(WP-101\)\.',f"- **Work packages:** {N}, of which {C} are complete, {st['TESTED']} tested, {st['CANCELLED']} cancelled, {st['BLOCKED']} blocked (on the owner's playthrough) and {st['NOT STARTED']} not started, 1 an outline (WP-101).")])
sub(R,[(r'^\| Work packages \| \d+ total \(5 CANCELLED: WP-083-087, D-104\) – \*\*\d+ COMPLETE\*\*',f"| Work packages | {N} total (5 CANCELLED: WP-083-087, D-104) – **{C} COMPLETE**"),
 (r'^\| Next recommended \| .*$',"| Next recommended | The owner's playthrough on his Mac (WP-165, WP-166, WP-174 and WP-185 wait for it), and his word on the menus, the city, the faces, the powers, the Golden Harvest and the night of the fireworks. |"),
 ])
p=D+'project/CURRENT_PROJECT_STATE.md'; t=open(p).read()
m=re.search(r'\*\*Checkpoint:\*\* 0264 \(',t); print('state',bool(m))
t=t.replace('**Checkpoint:** 0264 (','**Checkpoint:** 0265 (how things move, the tower\'s top and the city from above, the test menu, D-300 to D-302; at 0264 ',1)
t,n=re.subn(r'\*\*Date:\*\* 2026-12-30 · \*\*Last work packages:\*\* ','**Date:** 2026-12-30 · **Last work packages:** '+json.load(open('/tmp/spec_265.json'))['state_line']+', ',t,count=1); print('last',n); open(p,'w').write(t)
