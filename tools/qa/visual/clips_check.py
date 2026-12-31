#!/usr/bin/env python3
"""WP-193 stage 3: checks camera-path clips (tools/qa/visual/clips.gd) for faults that only show in motion.

For each pair of frames the previous frame is warped onto the current one with dense optical flow (OpenCV DIS), so
what a smooth camera move explains (the scene sliding, parallax) cancels out; what is left is change the move does
not explain. On 16 x 16 blocks of that residual:
  - pop-in:  a block that changes sharply at frame t (and only then) and stays changed: high residual at t, low at
             t-1 and at t+1 (an object, LOD or shadow appearing; a texture streaming in).
  - flicker: a block whose residual stays high and whose sign alternates frame after frame (z-fighting, shadow acne,
             shimmering thin geometry).
  - global:  most of the frame changes at once (a lighting or exposure jump, a hitch).
  - frozen:  a frame identical to the one before although the camera moved (poses.json), or black frames.
Writes <out>/clips_check.json, clips_check.md, per clip a contact sheet of its worst moments
(<clip>_sheet.jpg) and per event a strip (t-1 | t | t+1 | residual heat) under <out>/events/.

  python3 tools/qa/visual/clips_check.py <clips_dir | clip_dir ...> [--out DIR] [--top 8]
  python3 tools/qa/visual/clips_check.py --selftest <clean_clip_dir> [--out DIR]
The self-test plants a pop-in (a block that appears and then moves with the scene) and a flicker (a block that
alternates every frame) in copies of a clean clip and checks that each plant is found and the clean clip is quiet.
"""
import argparse
import glob
import json
import os
import shutil
import sys

import cv2
import numpy as np

B = 16                  # block size (px)
MARGIN = 10             # px at the frame edge ignored (content entering the view)
POP_HIGH = 10.0         # block mean of excess residual for a sudden change
POP_QUIET = 0.35        # ...and the frames either side must be below this share of it
POP_MIN_SUM = 45.0      # an event's summed block score (one strong block or a few weaker ones)
FLICK_HIGH = 6.0        # residual for a flicker step
FLICK_RUN = 4           # consecutive alternating steps
GLOBAL_SHARE = 0.35     # share of valid blocks changed at once: a global jump
BLACK_MEAN = 6.0
FROZEN_DIFF = 0.25
MAX_FLOW = 28.0         # px per frame beyond which the flow (and so the check) is not trusted
MATCH_ABS = 7.0         # a pop whose content matches t-1 nearby this well (RMS grey) is motion, not a pop
MATCH_REL = 0.3


def load_clip(d):
    files = sorted(glob.glob(os.path.join(d, "f_*.jpg")) + glob.glob(os.path.join(d, "f_*.png")))
    frames = [cv2.imread(f, cv2.IMREAD_COLOR) for f in files]
    if frames and frames[0].shape[1] > 960:   # analysed at 640-ish wide (block size and tolerances are tuned there)
        s = 640.0 / frames[0].shape[1]
        frames = [cv2.resize(f, None, fx=s, fy=s, interpolation=cv2.INTER_AREA) for f in frames]
    poses = None
    pj = os.path.join(d, "poses.json")
    if os.path.exists(pj):
        with open(pj) as f:
            poses = json.load(f)
    return files, frames, poses


class Analyser:
    def __init__(self):
        self.dis = cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM)

    def residual(self, prev, cur, gprev, gcur, H=None):
        """Excess residual (per pixel), signed luminance residual, validity mask of cur vs prev warped onto it.
        With [H] (a pure rotation of the camera: the exact homography from cur's pixels to prev's) the warp is
        exact; otherwise dense optical flow."""
        h, w = gcur.shape
        gx, gy = np.meshgrid(np.arange(w, dtype=np.float32), np.arange(h, dtype=np.float32))
        if H is not None:
            q = H @ np.stack([gx.ravel(), gy.ravel(), np.ones(w * h, np.float32)])
            mx = (q[0] / q[2]).reshape(h, w).astype(np.float32)
            my = (q[1] / q[2]).reshape(h, w).astype(np.float32)
            flow = np.dstack([mx - gx, my - gy])
        else:
            flow = self.dis.calc(gcur, gprev, None)          # cur -> prev: where each pixel of cur was
            mx = gx + flow[..., 0]
            my = gy + flow[..., 1]
        warped = cv2.remap(prev, mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
        valid = (mx >= 1) & (mx < w - 2) & (my >= 1) & (my < h - 2)
        if H is None:
            # Optical flow is not trusted for large steps (the near road when driving): judged at a higher fps only.
            valid &= np.hypot(flow[..., 0], flow[..., 1]) < MAX_FLOW
        valid[:MARGIN, :] = False
        valid[-MARGIN:, :] = False
        valid[:, :MARGIN] = False
        valid[:, -MARGIN:] = False
        diff = np.abs(cur.astype(np.int16) - warped.astype(np.int16)).max(axis=2).astype(np.float32)
        # Textured pixels resample with error: tolerate change in proportion to the local gradient.
        sx = cv2.Sobel(gcur, cv2.CV_32F, 1, 0, ksize=3)
        sy = cv2.Sobel(gcur, cv2.CV_32F, 0, 1, ksize=3)
        grad = cv2.blur(cv2.magnitude(sx, sy), (5, 5))
        tol = 8.0 + 0.12 * grad
        excess = np.maximum(0.0, diff - tol)
        excess[~valid] = 0.0
        gw = cv2.cvtColor(warped, cv2.COLOR_BGR2GRAY).astype(np.float32)
        signed = gcur.astype(np.float32) - gw
        signed[~valid] = 0.0
        self.last_warped = warped
        hb, wb = h // B, w // B
        cy = ((np.arange(hb) + 0.5) * B).astype(int)
        cx = ((np.arange(wb) + 0.5) * B).astype(int)
        # Where each block's centre was in the previous frame (block indices), for tracking a place across frames.
        self.last_src = (np.clip((my[np.ix_(cy, cx)] // B).astype(int), 0, hb - 1), np.clip((mx[np.ix_(cy, cx)] // B).astype(int), 0, wb - 1))
        return excess, signed, valid, flow

    @staticmethod
    def blocks(a):
        h, w = a.shape
        hb, wb = h // B, w // B
        return a[:hb * B, :wb * B].reshape(hb, B, wb, B).mean(axis=(1, 3))


def components(mask):
    n, lab, stats, _ = cv2.connectedComponentsWithStats(mask.astype(np.uint8), connectivity=8)
    out = []
    for i in range(1, n):
        x, y, w, h, area = stats[i]
        out.append(((x, y, w, h), lab == i))
    return out


def match_error(prev, cur, bbox, flow_mag):
    """RMS grey difference of the best match of the block's content at t anywhere close by in t-1. Small: the content
    was there (the flow failed on it, e.g. a thin pole in parallax); a sudden change has nothing to match."""
    H, W = cur.shape[:2]
    x, y, w, h = bbox
    x0, y0, x1, y1 = max(0, x - 2), max(0, y - 2), min(W, x + w + 2), min(H, y + h + 2)
    tpl = cur[y0:y1, x0:x1]
    r = int(min(160, flow_mag + 10))
    sx0, sy0, sx1, sy1 = max(0, x0 - r), max(0, y0 - r), min(W, x1 + r), min(H, y1 + r)
    area = prev[sy0:sy1, sx0:sx1]
    if area.shape[0] < tpl.shape[0] or area.shape[1] < tpl.shape[1] or tpl.size == 0:
        return 999.0
    res = cv2.matchTemplate(area.astype(np.float32), tpl.astype(np.float32), cv2.TM_SQDIFF)
    best = float(res.min()) / tpl.size
    return best ** 0.5


def _basis_cv(eye, at):
    """Camera-to-world rotation (x right, y down, z forward) of a camera at eye looking at at (Godot look_at, up Y)."""
    f = np.subtract(at, eye).astype(np.float64)
    f /= np.linalg.norm(f)
    r = np.cross(f, [0.0, 1.0, 0.0])
    r /= np.linalg.norm(r)
    u = np.cross(r, f)
    return np.stack([r, -u, f], axis=1)


def rotation_homography(poses, t, w, h):
    """The homography from frame t's pixels to frame t-1's when the eye did not move (a turn on the spot), from
    poses.json (Godot's fov is vertical); None otherwise."""
    if not poses or t >= len(poses.get("frames", [])):
        return None
    a, b = poses["frames"][t - 1], poses["frames"][t]
    if np.linalg.norm(np.subtract(a["eye"], b["eye"])) > 1e-4:
        return None
    fy = (h / 2.0) / np.tan(np.radians(float(poses.get("fov", 75.0))) / 2.0)
    K = np.array([[fy, 0, w / 2.0], [0, fy, h / 2.0], [0, 0, 1]])
    R0, R1 = _basis_cv(a["eye"], a["at"]), _basis_cv(b["eye"], b["at"])
    return (K @ R0.T @ R1 @ np.linalg.inv(K)).astype(np.float32)


def fast_ground_blocks(poses, t, w, h, eye_height=1.5):
    """Blocks whose ground (a plane eye_height below the eye) moves more than MAX_FLOW px from t-1 to t: the flow
    cannot follow them (the near road when driving), so they are not judged."""
    hb, wb = h // B, w // B
    out = np.zeros((hb, wb), bool)
    if not poses or t >= len(poses.get("frames", [])):
        return out
    a, b = poses["frames"][t - 1], poses["frames"][t]
    if np.linalg.norm(np.subtract(a["eye"], b["eye"])) < 1e-4:
        return out
    fy = (h / 2.0) / np.tan(np.radians(float(poses.get("fov", 75.0))) / 2.0)
    K = np.array([[fy, 0, w / 2.0], [0, fy, h / 2.0], [0, 0, 1]])
    R1, R0 = _basis_cv(b["eye"], b["at"]), _basis_cv(a["eye"], a["at"])
    us, vs = np.meshgrid((np.arange(wb) + 0.5) * B, (np.arange(hb) + 0.5) * B)
    rays = R1 @ np.linalg.inv(K) @ np.stack([us.ravel(), vs.ravel(), np.ones(us.size)])
    down = -rays[1]                          # world y up
    hit = down > 1e-3
    tt = np.where(hit, eye_height / np.maximum(down, 1e-3), 0.0)
    P = np.asarray(b["eye"])[:, None] + rays * tt
    q = K @ (R0.T @ (P - np.asarray(a["eye"])[:, None]))
    ok = q[2] > 0.05
    pu, pv = q[0] / np.where(ok, q[2], 1.0), q[1] / np.where(ok, q[2], 1.0)
    mv = np.hypot(pu - us.ravel(), pv - vs.ravel())
    out = (hit & ((mv > MAX_FLOW) | ~ok)).reshape(hb, wb)
    return out


def merge_flicker(evs):
    """One event per flickering place and time: boxes that touch (within a block) over overlapping frames join."""
    evs = sorted(evs, key=lambda e: e["first"])
    out = []
    for e in evs:
        x, y, w, h = e["bbox"]
        for o in out:
            ox, oy, ow, oh = o["bbox"]
            near = not (x > ox + ow + B or ox > x + w + B or y > oy + oh + B or oy > y + h + B)
            if near and e["first"] <= o["frame"] + 1 and o["first"] <= e["frame"] + 1:
                nx, ny = min(x, ox), min(y, oy)
                o["bbox"] = [nx, ny, max(x + w, ox + ow) - nx, max(y + h, oy + oh) - ny]
                o["first"] = min(o["first"], e["first"])
                o["frame"] = max(o["frame"], e["frame"])
                o["run"] = o["frame"] - o["first"] + 1
                o["score"] += e["score"]
                o["blocks"] += e["blocks"]
                break
        else:
            out.append(dict(e))
    return out


def analyse(frames, poses=None, name="clip"):
    n = len(frames)
    an = Analyser()
    grays = [cv2.cvtColor(f, cv2.COLOR_BGR2GRAY) for f in frames]
    E, D, V = [None] * n, [None] * n, [None] * n
    heat = [None] * n
    flows = [0.0] * n
    warpeds = [None] * n
    srcs = [None] * n
    rawerr = [None] * n
    events = []
    means = [float(g.mean()) for g in grays]
    for t in range(1, n):
        Hm = rotation_homography(poses, t, grays[t].shape[1], grays[t].shape[0])
        ex, sg, valid, fl = an.residual(frames[t - 1], frames[t], grays[t - 1], grays[t], Hm)
        flows[t] = float(np.percentile(np.hypot(fl[..., 0], fl[..., 1]), 95))
        if poses and t < len(poses.get("frames", [])):
            # The near ground moves far more than the flow finds when the eye travels fast (a drive): search wider.
            step = float(np.linalg.norm(np.subtract(poses["frames"][t]["eye"], poses["frames"][t - 1]["eye"])))
            flows[t] = max(min(flows[t], 38.0), 120.0 * step)
        E[t] = an.blocks(ex)
        D[t] = an.blocks(sg)
        V[t] = (an.blocks(valid.astype(np.float32)) > 0.6) & ~fast_ground_blocks(poses, t, grays[t].shape[1], grays[t].shape[0])
        heat[t] = ex
        warpeds[t] = an.last_warped
        srcs[t] = an.last_src
    # Frozen and black frames.
    for t in range(n):
        if means[t] < BLACK_MEAN:
            events.append({"type": "black", "frame": t, "score": 100.0 - means[t], "bbox": [0, 0, frames[t].shape[1], frames[t].shape[0]]})
        if t > 0:
            d = float(np.abs(grays[t].astype(np.int16) - grays[t - 1].astype(np.int16)).mean())
            moved = True
            if poses and t < len(poses.get("frames", [])):
                a, b = poses["frames"][t - 1], poses["frames"][t]
                moved = np.linalg.norm(np.subtract(a["eye"], b["eye"])) > 1e-3 or np.linalg.norm(np.subtract(a["at"], b["at"])) > 1e-3
            if d < FROZEN_DIFF and moved:
                events.append({"type": "frozen", "frame": t, "score": 50.0, "bbox": [0, 0, frames[t].shape[1], frames[t].shape[0]], "diff": d})
    # Pop-in: high at t, quiet at t-1 and t+1 (it came and it stayed).
    for t in range(2, n - 1):
        e, ep, en = E[t], E[t - 1], E[t + 1]
        valid = V[t] & V[t - 1] & V[t + 1]
        cand = (e > POP_HIGH) & (ep < np.maximum(2.5, POP_QUIET * e)) & (en < np.maximum(2.5, POP_QUIET * e)) & valid
        share = cand.sum() / max(1, valid.sum())
        if share > GLOBAL_SHARE:
            events.append({"type": "global", "frame": t, "score": float(e[cand].sum()), "share": float(share),
                           "bbox": [0, 0, frames[t].shape[1], frames[t].shape[0]]})
            continue
        for (x, y, w, h), m in components(cand):
            s = float(e[m].sum())
            if s < POP_MIN_SUM:
                continue
            bbox = (int(x * B), int(y * B), int(w * B), int(h * B))
            mad = match_error(grays[t - 1], grays[t], bbox, flows[t])
            if mad < max(MATCH_ABS, MATCH_REL * (float(e[m].mean()) + 8.0)):
                continue
            events.append({"type": "pop", "frame": t, "score": s, "blocks": int(m.sum()), "match": round(mad, 1),
                           "bbox": [int(x * B), int(y * B), int(w * B), int(h * B)],
                           "signed": float(D[t][m].mean())})
    # Flicker: alternating signed residual, high for FLICK_RUN steps in a row (per block, then joined by place).
    if n > FLICK_RUN + 2:
        hb, wb = E[1].shape
        run = np.zeros((hb, wb), np.int32)
        acc = np.zeros((hb, wb), np.float32)
        found = []
        for t in range(2, n + 1):
            if t < n:
                sy, sx = srcs[t]                       # each block followed back to where it was at t-1
                Ep, Dp, Vp = E[t - 1][sy, sx], D[t - 1][sy, sx], V[t - 1][sy, sx]
                hi = (E[t] > FLICK_HIGH) & (Ep > FLICK_HIGH) & V[t] & Vp
                alt = (np.sign(D[t]) * np.sign(Dp) < 0) & (np.abs(D[t]) > 2.0) & (np.abs(Dp) > 2.0)
                step = hi & alt
                prev_run, prev_acc = run[sy, sx], acc[sy, sx]
            else:
                step = np.zeros((hb, wb), bool)
                prev_run, prev_acc = run, acc
            ended = (~step) & (run + 1 >= FLICK_RUN)
            for by, bx in zip(*np.nonzero(ended)):
                steps = int(run[by, bx]) + 1           # frames that alternated
                found.append({"type": "flicker", "first": t - steps, "frame": t - 1, "run": steps, "score": float(acc[by, bx]),
                              "blocks": 1, "bbox": [int(bx * B), int(by * B), B, B]})
            if t < n:
                acc = np.where(step, prev_acc + E[t], 0.0)
                run = np.where(step, prev_run + 1, 0)
        events += merge_flicker(found)
    # A dead frame explains the jumps either side of it.
    dead = {e["frame"] for e in events if e["type"] in ("black", "frozen")}
    near = dead | {t + 1 for t in dead} | {t - 1 for t in dead}
    events = [e for e in events if e["type"] in ("black", "frozen") or e["frame"] not in near]
    events.sort(key=lambda e: -e["score"])
    return events, (heat, warpeds)


def _crop(img, bbox, pad=24):
    h, w = img.shape[:2]
    x, y, bw, bh = bbox
    x0, y0 = max(0, x - pad), max(0, y - pad)
    x1, y1 = min(w, x + bw + pad), min(h, y + bh + pad)
    return img[y0:y1, x0:x1], (x0, y0)


def _heat(ex):
    v = np.clip(ex * 4.0, 0, 255).astype(np.uint8)
    return cv2.applyColorMap(v, cv2.COLORMAP_INFERNO)


def event_strip(frames, hw, ev):
    heat, warpeds = hw
    t = ev["frame"]
    full = ev["type"] in ("global", "black", "frozen")
    bbox = ev["bbox"]
    tiles = []
    for k, lab in ((t - 1, "prev %d, aligned" % (t - 1)), (t, "frame %d" % t), (t + 1, "next %d" % (t + 1))):
        k = min(max(k, 0), len(frames) - 1)
        im = warpeds[t].copy() if (k == t - 1 and warpeds[t] is not None) else frames[k].copy()
        if not full:
            x, y, w, h = bbox
            cv2.rectangle(im, (x, y), (x + w, y + h), (0, 0, 255), 1)
            im, _ = _crop(im, bbox, 40)
        tiles.append((im, lab))
    hm = heat[t] if t < len(heat) and heat[t] is not None else np.zeros(frames[t].shape[:2], np.float32)
    hm = _heat(hm)
    if not full:
        hm, _ = _crop(hm, bbox, 40)
    tiles.append((hm, "residual"))
    th = 160 if not full else 120
    out = []
    for im, lab in tiles:
        s = th / im.shape[0]
        im = cv2.resize(im, (max(1, int(im.shape[1] * s)), th), interpolation=cv2.INTER_NEAREST if s > 1 else cv2.INTER_AREA)
        cv2.putText(im, lab, (4, 14), cv2.FONT_HERSHEY_SIMPLEX, 0.45, (0, 0, 0), 3)
        cv2.putText(im, lab, (4, 14), cv2.FONT_HERSHEY_SIMPLEX, 0.45, (255, 255, 255), 1)
        out.append(im)
        out.append(np.full((th, 3, 3), 255, np.uint8))
    return np.hstack(out[:-1])


def contact_sheet(name, frames, events, path, cols=3):
    """Each event's frame, the place boxed, labelled; at most 12."""
    if not events:
        return False
    tiles = []
    for ev in events[:12]:
        im = frames[ev["frame"]].copy()
        x, y, w, h = ev["bbox"]
        col = {"pop": (0, 0, 255), "flicker": (255, 0, 255), "global": (0, 200, 255)}.get(ev["type"], (255, 255, 0))
        cv2.rectangle(im, (x, y), (x + w - 1, y + h - 1), col, 2)
        lab = "%s f%d %s %.0f" % (name, ev["frame"], ev["type"], ev["score"])
        im = cv2.resize(im, (640, int(im.shape[0] * 640 / im.shape[1])))
        bar = np.zeros((22, im.shape[1], 3), np.uint8)
        cv2.putText(bar, lab, (6, 16), cv2.FONT_HERSHEY_SIMPLEX, 0.5, (255, 255, 255), 1, cv2.LINE_AA)
        tiles.append(np.vstack([bar, im]))
    h, w = tiles[0].shape[:2]
    rows = (len(tiles) + cols - 1) // cols
    sheet = np.zeros((rows * h, cols * w, 3), np.uint8)
    for i, im in enumerate(tiles):
        im = cv2.resize(im, (w, h))
        sheet[(i // cols) * h:(i // cols + 1) * h, (i % cols) * w:(i % cols + 1) * w] = im
    cv2.imwrite(path, sheet, [cv2.IMWRITE_JPEG_QUALITY, 88])
    return True


def clip_dirs(paths):
    out = []
    for p in paths:
        if glob.glob(os.path.join(p, "f_*.jpg")) or glob.glob(os.path.join(p, "f_*.png")):
            out.append(p)
        else:
            out += sorted(d for d in glob.glob(os.path.join(p, "*")) if os.path.isdir(d) and glob.glob(os.path.join(d, "f_*.*")))
    return out


def check(paths, out, top=8, quiet=False):
    os.makedirs(os.path.join(out, "events"), exist_ok=True)
    report = {"clips": []}
    md = ["# Clip check", "", "Pop-in: a block that changes at one frame and stays; flicker: alternating every frame; global: most of",
          "the frame at once; frozen/black: dead frames. Scores are summed excess residual (higher is worse).", ""]
    for d in clip_dirs(paths):
        name = os.path.basename(os.path.normpath(d))
        files, frames, poses = load_clip(d)
        if len(frames) < 4:
            continue
        events, heat = analyse(frames, poses, name)
        counts = {}
        for e in events:
            counts[e["type"]] = counts.get(e["type"], 0) + 1
        shown = events[:top]
        for i, ev in enumerate(shown):
            p = os.path.join(out, "events", "%s_%02d_%s_f%04d.jpg" % (name, i, ev["type"], ev["frame"]))
            cv2.imwrite(p, event_strip(frames, heat, ev), [cv2.IMWRITE_JPEG_QUALITY, 90])
            ev["strip"] = os.path.relpath(p, out)
        sheet = os.path.join(out, name + "_sheet.jpg")
        has_sheet = contact_sheet(name, frames, shown, sheet)
        report["clips"].append({"clip": name, "dir": d, "frames": len(frames), "counts": counts, "events": events,
                                "sheet": os.path.relpath(sheet, out) if has_sheet else ""})
        md.append("## %s (%d frames): %s" % (name, len(frames), ", ".join("%s %d" % kv for kv in sorted(counts.items())) or "nothing found"))
        for ev in shown:
            md.append("- frame %d: %s, score %.0f, box %s%s -> %s" % (ev["frame"], ev["type"], ev["score"], ev["bbox"],
                      (", run %d" % ev["run"]) if "run" in ev else "", ev.get("strip", "")))
        md.append("")
        if not quiet:
            print("%s: %d frames, %s" % (name, len(frames), counts or "clean"))
    with open(os.path.join(out, "clips_check.json"), "w") as f:
        json.dump(report, f, indent=1)
    with open(os.path.join(out, "clips_check.md"), "w") as f:
        f.write("\n".join(md) + "\n")
    return report


# ---------------------------------------------------------------- self-test

def _track(frames, x, y, w, h, t0, t1, poses=None):
    """Positions of a box that moves with the scene from t0 to t1 (the camera's rotation when it turns on the spot,
    else the median forward flow under it)."""
    dis = cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM)
    pos = {t0: (float(x), float(y))}
    H_, W_ = frames[0].shape[:2]
    for t in range(t0, t1):
        Hm = rotation_homography(poses, t + 1, W_, H_)
        if Hm is not None:
            px, py = pos[t]
            q = np.linalg.inv(Hm) @ np.array([px + w / 2.0, py + h / 2.0, 1.0])
            pos[t + 1] = (q[0] / q[2] - w / 2.0, q[1] / q[2] - h / 2.0)
            continue
        g0 = cv2.cvtColor(frames[t], cv2.COLOR_BGR2GRAY)
        g1 = cv2.cvtColor(frames[t + 1], cv2.COLOR_BGR2GRAY)
        fl = dis.calc(g0, g1, None)
        px, py = pos[t]
        xi, yi = int(round(px)), int(round(py))
        sub = fl[max(0, yi):yi + h, max(0, xi):xi + w].reshape(-1, 2)
        dx, dy = (np.median(sub, axis=0) if len(sub) else (0.0, 0.0))
        pos[t + 1] = (px + float(dx), py + float(dy))
    return pos


def _paste(img, patch, x, y):
    """The patch drawn at a sub-pixel position (as the renderer would draw an object that moves with the scene)."""
    h, w = patch.shape[:2]
    H, W = img.shape[:2]
    if x + w < 0 or y + h < 0 or x > W or y > H:
        return
    M = np.float32([[1, 0, x], [0, 1, y]])
    layer = cv2.warpAffine(patch, M, (W, H), flags=cv2.INTER_LINEAR)
    mask = cv2.warpAffine(np.ones((h, w), np.float32), M, (W, H), flags=cv2.INTER_LINEAR)[..., None]
    img[:] = (img.astype(np.float32) * (1 - mask) + layer.astype(np.float32) * mask).astype(np.uint8)


def _darken(img, x, y, w, h, k):
    """A w x h region at a sub-pixel position darkened by factor k (soft edges)."""
    H, W = img.shape[:2]
    M = np.float32([[1, 0, x], [0, 1, y]])
    mask = cv2.warpAffine(np.ones((h, w), np.float32), M, (W, H), flags=cv2.INTER_LINEAR)[..., None]
    img[:] = (img.astype(np.float32) * (1 - mask * (1 - k))).astype(np.uint8)


def _overlap(b, a):
    ax, ay, aw, ah = a
    bx, by, bw, bh = b
    return not (bx + bw <= ax or ax + aw <= bx or by + bh <= ay or ay + ah <= by)


def selftest(src, out):
    files, frames, poses = load_clip(src)
    n = len(frames)
    if n < 16:
        print("SELFTEST needs a clip of at least 16 frames")
        return 1
    H, W = frames[0].shape[:2]
    os.makedirs(out, exist_ok=True)
    # The pop-in: a 36 x 36 crate (two tones, an edge) appearing at frame k in the lower middle, then moving with it.
    k = n // 2
    pw = 36
    px, py = W * 0.42, H * 0.58
    crate = np.zeros((pw, pw, 3), np.uint8)
    crate[:] = (40, 110, 200)
    crate[4:-4, 4:-4] = (60, 150, 235)
    cv2.line(crate, (4, 4), (pw - 5, pw - 5), (30, 80, 150), 2)
    track = _track(frames, px, py, pw, pw, k, n - 1, poses)
    pop = [f.copy() for f in frames]
    for t in range(k, n):
        _paste(pop[t], crate, *track[t])
    pop_box = [int(px) - 4, int(py) - 4, pw + 8, pw + 8]
    # The flicker: a 32 x 32 region darkened on every other frame for 10 frames, moving with the scene (started
    # where the scene's motion keeps it in view).
    k2 = max(2, n // 4)
    fw, steps = 32, 10
    k2e = min(n - 1, k2 + steps)
    fx, fy = W * 0.5 - fw / 2, H * 0.42
    probe = _track(frames, fx, fy, fw, fw, k2, k2e, poses)
    dx = probe[k2e][0] - fx
    dy = probe[k2e][1] - fy
    fx, fy = fx - dx / 2.0, fy - dy / 2.0
    track2 = _track(frames, fx, fy, fw, fw, k2, k2e, poses)
    fl = [f.copy() for f in frames]
    for t in range(k2, k2e):
        if (t - k2) % 2 == 1:
            _darken(fl[t], track2[t][0], track2[t][1], fw, fw, 0.55)
    xs = [track2[t][0] for t in track2]
    ys = [track2[t][1] for t in track2]
    fl_box = [int(min(xs)) - 4, int(min(ys)) - 4, int(max(xs) - min(xs)) + fw + 8, int(max(ys) - min(ys)) + fw + 8]
    # Dead frames: one repeated (the camera moved, the picture did not) and one black.
    k3, k4 = max(3, n // 3), max(5, (2 * n) // 3)
    dead = [f.copy() for f in frames]
    dead[k3] = dead[k3 - 1].copy()
    dead[k4] = np.zeros_like(dead[k4])
    variants = {"clean": frames, "popin": pop, "flicker": fl, "dead": dead}
    for v, fr in variants.items():
        d = os.path.join(out, "clips", "selftest_" + v)
        shutil.rmtree(d, ignore_errors=True)
        os.makedirs(d)
        for i, im in enumerate(fr):
            cv2.imwrite(os.path.join(d, "f_%04d.jpg" % i), im, [cv2.IMWRITE_JPEG_QUALITY, 92])
        if poses:
            with open(os.path.join(d, "poses.json"), "w") as f:
                json.dump(poses, f)
    rep = check([os.path.join(out, "clips")], os.path.join(out, "report"), top=8, quiet=True)
    by = {c["clip"]: c for c in rep["clips"]}
    ok = True
    lines = []
    clean = by["selftest_clean"]["events"]
    clean_pops = [e for e in clean if e["type"] in ("pop", "flicker")]
    pe = [e for e in by["selftest_popin"]["events"] if e["type"] == "pop" and abs(e["frame"] - k) <= 1 and _overlap(e["bbox"], pop_box)]
    fe = [e for e in by["selftest_flicker"]["events"] if e["type"] == "flicker" and _overlap(e["bbox"], fl_box)]
    # The plants' extra events (beyond the clean clip's) must all be the plants.
    pop_other = [e for e in by["selftest_popin"]["events"] if e["type"] == "pop" and not _overlap(e["bbox"], pop_box)]
    lines.append("clean clip %s: %d frames; pop/flicker events: %d %s" % (src, n, len(clean_pops),
                 ["%s f%d %s %.0f" % (e["type"], e["frame"], e["bbox"], e["score"]) for e in clean_pops]))
    lines.append("planted pop-in at frame %d box %s: found %d %s" % (k, pop_box, len(pe), ["f%d %s %.0f" % (e["frame"], e["bbox"], e["score"]) for e in pe]))
    lines.append("planted flicker frames %d-%d box %s: found %d %s" % (k2, k2e - 1, fl_box, len(fe), ["f%d-%d %s run %d" % (e["first"], e["frame"], e["bbox"], e["run"]) for e in fe]))
    lines.append("pop events elsewhere in the doctored clip (should match the clean clip's): %d" % len(pop_other))
    de = by["selftest_dead"]["events"]
    fz = [e for e in de if e["type"] == "frozen" and e["frame"] == k3]
    bl = [e for e in de if e["type"] == "black" and e["frame"] == k4]
    cd = [e for e in clean if e["type"] in ("frozen", "black")]
    lines.append("planted repeated frame %d: frozen found %d; planted black frame %d: found %d; clean clip dead frames: %d" % (k3, len(fz), k4, len(bl), len(cd)))
    if not fz or not bl or cd:
        ok = False
        lines.append("FAIL: dead frames")
    if not pe:
        ok = False
        lines.append("FAIL: the planted pop-in was not found")
    if not fe:
        ok = False
        lines.append("FAIL: the planted flicker was not found")
    if any(_overlap(e["bbox"], pop_box) and abs(e["frame"] - k) <= 1 for e in clean_pops) or any(_overlap(e["bbox"], fl_box) and e["type"] == "flicker" for e in clean_pops):
        ok = False
        lines.append("FAIL: the clean clip fires where the plants go")
    if clean_pops:
        lines.append("note: the clean clip has %d event(s) of its own (see report/)" % len(clean_pops))
    lines.append("SELFTEST " + ("PASS" if ok else "FAIL"))
    print("\n".join(lines))
    with open(os.path.join(out, "selftest.txt"), "w") as f:
        f.write("\n".join(lines) + "\n")
    return 0 if ok else 1


def main():
    global POP_MIN_SUM, FLICK_RUN
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("paths", nargs="*")
    ap.add_argument("--out", default=None)
    ap.add_argument("--top", type=int, default=8)
    ap.add_argument("--selftest", default=None, metavar="CLEAN_CLIP_DIR")
    ap.add_argument("--pop-min", type=float, default=None, help="summed block score for a pop-in (default 45)")
    ap.add_argument("--flicker-run", type=int, default=None, help="alternating steps for a flicker (default 4)")
    a = ap.parse_args()
    if a.pop_min is not None:
        POP_MIN_SUM = a.pop_min
    if a.flicker_run is not None:
        FLICK_RUN = a.flicker_run
    if a.selftest:
        return selftest(a.selftest, a.out or "/tmp/visual_stage3/clips_selftest")
    if not a.paths:
        ap.error("give a clips directory (or clip directories)")
    out = a.out or os.path.join(a.paths[0], "check")
    rep = check(a.paths, out, a.top)
    tot = {}
    for c in rep["clips"]:
        for k, v in c["counts"].items():
            tot[k] = tot.get(k, 0) + v
    print("CLIPS CHECK %d clips: %s -> %s" % (len(rep["clips"]), tot or "clean", os.path.join(out, "clips_check.md")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
