#!/usr/bin/env python3
"""WP-224: measures what shape_dump.gd wrote.
  python3 tools/qa/visual/shape_report.py <dir> <region> [<region> ...]
For every connected piece of every mesh:
- coarse: how far (mm) its polygon strays from the round shape it stands for (the sagitta: half the width of a side
  times tan of a quarter of the angle between two sides). Over about 4 mm a person sees the corners from 1.5 m;
- box: twelve triangles, every edge square;
- plain: no picture on its material (one flat colour).
Pieces are gathered by the node's name without its numbers and by material. Writes <dir>/<region>_coarse.tsv,
_boxes.tsv and _plain.tsv, worst first."""
import json, re, sys
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components


def pieces(P, T):
    """Welds the points and gives each triangle its piece."""
    q = np.round(P * 5000).astype(np.int64)
    _, inv = np.unique(q, axis=0, return_inverse=True)
    inv = inv.reshape(-1)
    T = inv[T]
    n = inv.max() + 1
    W = np.zeros((n, 3)); W[inv] = P
    ok = (T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])
    r = np.concatenate([T[ok, 0], T[ok, 1]]); c = np.concatenate([T[ok, 1], T[ok, 2]])
    _, lab = connected_components(coo_matrix((np.ones(len(r)), (r, c)), shape=(n, n)), directed=False)
    return W, T[ok], lab[T[ok, 0]], ok


def measure(W, T, lab, k):
    a, b, c = W[T[:, 0]], W[T[:, 1]], W[T[:, 2]]
    N = np.cross(b - a, c - a); A = np.linalg.norm(N, axis=1); good = A > 1e-10
    N[good] /= A[good][:, None]
    nt = len(T)
    lo = np.full((k, 3), 1e9); hi = np.full((k, 3), -1e9)
    for j in range(3):
        np.minimum.at(lo, lab, W[T[:, j]]); np.maximum.at(hi, lab, W[T[:, j]])
    tris = np.bincount(lab, minlength=k); area = np.bincount(lab, A / 2, minlength=k)
    E = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]); f = np.tile(np.arange(nt), 3)
    E = np.sort(E, axis=1); key = E[:, 0].astype(np.int64) * (len(W) + 1) + E[:, 1]
    o = np.argsort(key, kind="stable"); ks = key[o]
    start = np.flatnonzero(np.r_[True, ks[1:] != ks[:-1]]); cnt = np.diff(np.r_[start, len(ks)])
    two = start[cnt == 2]
    f1, f2, e = f[o[two]], f[o[two + 1]], E[o[two]]
    L = np.linalg.norm(W[e[:, 0]] - W[e[:, 1]], axis=1) + 1e-9
    cosv = np.clip((N[f1] * N[f2]).sum(1), -1, 1); th = np.degrees(np.arccos(cosv))
    width = np.minimum(A[f1], A[f2]) / L
    sag = width / 2 * np.tan(np.radians(th) / 4)
    pl = lab[f1]
    bent = th > 5
    rnd = (th > 11) & (th < 63)
    nb = np.bincount(pl, bent, minlength=k); nr = np.bincount(pl, rnd, minlength=k)
    ns = np.bincount(pl, (th > 85) & (th < 95), minlength=k)
    s = np.zeros(k); w = np.zeros(k); sides = np.zeros(k)
    np.add.at(s, pl[rnd], (sag * L)[rnd]); np.add.at(w, pl[rnd], L[rnd])
    np.add.at(sides, pl[rnd], th[rnd] * L[rnd])
    s = np.divide(s, w, out=np.zeros(k), where=w > 0)
    ang = np.divide(sides, w, out=np.zeros(k), where=w > 0)
    round_ = (nr >= 5) & (nr >= 0.35 * nb)
    box = (tris == 12) & (ns == nb) & (nb == 12)
    return lo, hi, tris, area, np.where(round_, s, 0), ang, box


def plainname(p):
    p = re.sub(r"@[A-Za-z0-9_]+@\d+", "*", p)
    p = re.sub(r"\d+", "#", p)
    q = p.split("/")
    return "/".join(q[-3:])


def main(d, region):
    recs = json.load(open(f"{d}/{region}.json")); buf = np.memmap(f"{d}/{region}.bin", dtype=np.uint8, mode="r")
    C, B, F = {}, {}, {}
    tot = 0
    for r in recs:
        if not r["nodes"]:
            continue
        node, x, far = r["nodes"][0]
        M = np.array(x[:9]).reshape(3, 3); t = np.array(x[9:])
        for s in r["surfaces"]:
            o = s["off"]; V = np.frombuffer(buf[o:o + 12 * s["v"]], np.float32).reshape(-1, 3).astype(float)
            o += 12 * s["v"] + 12 * s["n"]
            I = np.frombuffer(buf[o:o + 4 * s["i"]], np.int32) if s["i"] else np.arange(s["v"], dtype=np.int32)
            I = I[:len(I) // 3 * 3].reshape(-1, 3)
            if len(I) == 0:
                continue
            P = V @ M          # size and turn of its first place
            W, T, lab, _ = pieces(P, I)
            if len(T) == 0:
                continue
            u, lab = np.unique(lab, return_inverse=True); k = len(u)
            lo, hi, tris, area, sag, ang, box = measure(W, T, lab, k)
            size = hi - lo; mid = (lo + hi) / 2 + t
            m = s["mat"]; mat = m.get("name", m["kind"]) or m["kind"]; tex = m.get("tex", "")
            key = (plainname(node), mat); cnt = r["count"]
            tot += k
            for i in np.flatnonzero((sag > 0.002) & (size.max(1) > 0.05)):
                e = C.setdefault(key, {"n": 0, "sag": 0, "score": 0})
                e["n"] += cnt; e["score"] += cnt * min(sag[i], .05)
                if sag[i] > e["sag"]:
                    e.update(sag=sag[i], ang=ang[i], size=size[i], at=mid[i], tris=int(tris[i]), node=node, tex=tex, mesh=r["mesh"] or r["name"])
            bi = np.flatnonzero(box & (size.max(1) > 0.12))
            if len(bi):
                e = B.setdefault(key, {"n": 0, "area": 0, "all": 0})
                e["n"] += cnt * len(bi); e["area"] += cnt * float(area[bi].sum()); e["all"] += cnt * k
                j = bi[np.argmax(area[bi])]; e.update(size=size[j], at=mid[j], node=node, tex=tex)
            if tex == "" and m["kind"] != "none" and not m.get("unshaded"):
                e = F.setdefault(key, {"n": 0, "area": 0, "big": 0})
                e["n"] += cnt; e["area"] += cnt * float(area.sum())
                if area.sum() > e["big"]:
                    j = int(np.argmax(area)); e.update(big=float(area.sum()), size=size[j], at=mid[j], node=node, color=m.get("color", ""), vc=m.get("vc", ""))
    f3 = lambda v: ",".join("%.2f" % a for a in v)
    with open(f"{d}/{region}_coarse.tsv", "w") as f:
        f.write("mm\tangle\tpieces\ttris\tsize\tat\tmaterial\tname\tpicture\tnode\n")
        for k, e in sorted(C.items(), key=lambda z: -z[1]["sag"]):
            f.write(f"{e['sag']*1000:.1f}\t{e['ang']:.0f}\t{e['n']}\t{e['tris']}\t{f3(e['size'])}\t{f3(e['at'])}\t{k[1]}\t{k[0]}\t{e['tex'][-40:]}\t{e['node']}\n")
    with open(f"{d}/{region}_boxes.tsv", "w") as f:
        f.write("boxes\tshare\tarea\tsize\tat\tmaterial\tname\tpicture\n")
        for k, e in sorted(B.items(), key=lambda z: -z[1]["area"]):
            f.write(f"{e['n']}\t{e['n']/max(e['all'],1):.2f}\t{e['area']:.0f}\t{f3(e['size'])}\t{f3(e['at'])}\t{k[1]}\t{k[0]}\t{e['tex'][-40:]}\n")
    with open(f"{d}/{region}_plain.tsv", "w") as f:
        f.write("area\tcount\tsize\tat\tcolor\tvc\tmaterial\tname\n")
        for k, e in sorted(F.items(), key=lambda z: -z[1]["area"]):
            f.write(f"{e['area']:.1f}\t{e['n']}\t{f3(e['size'])}\t{f3(e['at'])}\t{e['color']}\t{e['vc']}\t{k[1]}\t{k[0]}\n")
    print(region, "meshes", len(recs), "pieces", tot, "coarse", len(C), "boxes", sum(e["n"] for e in B.values()), "plain", len(F))


if __name__ == "__main__":
    for reg in sys.argv[2:]:
        main(sys.argv[1], reg)
