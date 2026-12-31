"""WP-220: python3 pack_source.py <makehuman/data> <system assets> : takes what we use of MakeHuman's data (CC0) into source/makehuman: the body with its targets and weights as one
file, the clothes, hair, brows, shoes, eyes, teeth and skins with their pictures as WebP."""
import sys, os, glob, json, gzip, numpy as np, cv2
MH, SYS = sys.argv[1], sys.argv[2]; os.environ['MH_RAW'] = MH; OUT = os.path.dirname(os.path.abspath(__file__)) + '/source/makehuman'; os.makedirs(OUT, exist_ok=True)
import human as H, cast as C
b = H.base(); names = sorted(set(b[4])); T = {}
def add(n):
    f = '%s/targets/%s.target' % (MH, n)
    if os.path.exists(f) and n not in T: T[n] = H.target(n)
for g in ('male', 'female'):
    for a in ('young', 'old'):
        add('macrodetails/asian-%s-%s' % (g, a))
        for m in ('min', 'average', 'max'):
            for w in ('min', 'average', 'max'): add('macrodetails/universal-%s-%s-%smuscle-%sweight' % (g, a, m, w))
for n in C.CHAR:
    for lo, hi in C.ENDS:
        for e in (lo, hi):
            for s in ('l', 'r'): add((n + e).replace('*', s))
for n in C.OVAL: add(n)
for f in glob.glob(MH + '/targets/expression/units/asian/*.target') + glob.glob(MH + '/targets/mouth/*.target') + glob.glob(MH + '/targets/eyes/*.target') + glob.glob(MH + '/targets/neck/*.target'): add(os.path.relpath(f, MH + '/targets')[:-7])
s, w = H.rig(); wn = sorted(w); wi = np.concatenate([np.array(w[n])[:, 0] for n in wn]).astype(np.uint16); wv = np.concatenate([np.array(w[n])[:, 1] for n in wn]).astype(np.float16); wl = np.array([len(w[n]) for n in wn])
np.savez_compressed(OUT + '/body.npz', v=b[0].astype(np.float32), vt=b[1].astype(np.float32), q=b[2].astype(np.uint16), uq=b[3].astype(np.uint16), g=np.array([names.index(x) for x in b[4]], np.uint8), names=np.array(names), joints=np.array(json.dumps(s['joints'])), wn=np.array(wn), wi=wi, wv=wv, wl=wl,
    tn=np.array(list(T)), tl=np.array([len(T[n][0]) for n in T]), ti=np.concatenate([T[n][0] for n in T]).astype(np.uint16), td=np.concatenate([T[n][1] for n in T]).astype(np.float16))
def unbrand(im, n):
    """Two makers' signs that were in the shoes' photographs: painted out."""
    a = im[:, :, :3].copy(); m = np.zeros(a.shape[:2], np.uint8)
    if n.startswith('shoes06'):
        if 'normal' in n: return im
        cv2.rectangle(m, (468, 808), (545, 850), 255, -1); d = a[860:902, 440:517]; a[808:850, 468:545] = d; return np.dstack([a, im[:, :, 3:]]) if im.shape[2] == 4 else a
    cv2.rectangle(m, (276, 158), (318, 220), 255, -1)
    if 'diffuse' in n:
        dark = (a.max(2) < 120).astype(np.uint8)
        for x0, y0, x1, y1 in ((222, 545, 386, 738), (602, 560, 802, 724)): r = np.zeros_like(m); r[y0:y1, x0:x1] = dark[y0:y1, x0:x1] * 255; m |= cv2.dilate(r, np.ones((9, 9), np.uint8))
    a = cv2.inpaint(a, m, 9, cv2.INPAINT_TELEA); return np.dstack([a, im[:, :, 3:]]) if im.shape[2] == 4 else a
use = ['clothes/' + x for x in ('male_casualsuit02', 'male_casualsuit03', 'male_casualsuit04', 'male_casualsuit06', 'male_elegantsuit01', 'female_casualsuit01', 'female_elegantsuit01', 'female_sportsuit01', 'shoes01', 'shoes02', 'shoes03', 'shoes04', 'shoes05', 'shoes06')] + ['skins/' + x for x in ('young_asian_male', 'middleage_asian_male', 'old_asian_male', 'young_asian_female', 'middleage_asian_female', 'old_asian_female')]
for u in use:
    os.makedirs(OUT + '/' + u, exist_ok=True)
    for f in glob.glob('%s/%s/*' % (SYS, u)):
        n = os.path.basename(f); e = n.rsplit('.', 1)[-1]
        if e in ('mhclo', 'obj'): gzip.GzipFile('%s/%s/%s.gz' % (OUT, u, n), 'wb', 9, mtime=0).write(open(f, 'rb').read())
        elif e == 'png':
            im = cv2.imread(f, cv2.IMREAD_UNCHANGED); im = (im / 257).astype(np.uint8) if im.dtype != np.uint8 else im; size = 1024 if 'shoes' in u or 'ao' in n else 2048
            if im.shape[0] > size: im = cv2.resize(im, (size, size), interpolation=cv2.INTER_AREA)
            if n.startswith(('shoes05', 'shoes06')) and im.ndim == 3: im = unbrand(im, n)
            cv2.imwrite('%s/%s/%s.webp' % (OUT, u, n[:-4]), im, [cv2.IMWRITE_WEBP_QUALITY, 94])
open(OUT + '/README.md', 'w').write("""MakeHuman's base mesh, targets, weights and system assets, released by the MakeHuman team under CC0 1.0 (the asset files say so themselves: "explicitly released as CC0 in september 2020",
copyright holders at that point Data Collection AB, Joel Palmius, Jonas Hauquier). Only what `tools/assets/people` uses, packed by `pack_source.py`: the pictures as WebP, the lists gzipped.
Home: http://www.makehumancommunity.org
""")
