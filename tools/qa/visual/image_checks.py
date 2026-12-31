#!/usr/bin/env python3
"""WP-193 stage 2: automatic image checks over a shot-grid folder (tools/qa/visual/shot_grid.gd).

    python3 tools/qa/visual/image_checks.py <shot_grid_dir> [--previous <older_shot_grid_dir>] [--out <dir>]
    python3 tools/qa/visual/image_checks.py <shot_grid_dir> --self-test [--out <dir>]

Detectors (each gives a score; >= 1 is a flag), see image_checks.md:
  magenta     pure-ish magenta clusters (missing texture / broken shader)
  black       black frame or a large black region (unlit interior, culled geometry); night has its own limits
  washed      blown highlights (clipped white) or a washed-out, contrast-free frame
  flat        large flat uniform patches that are not sky (untextured walls or ground)
  sparkle     pixel-level speckle in the band just below the horizon, against the region's median (missing mipmaps)
  sky_hole    the sky's own colour seen below the horizon (holes in the ground, missing terrain), from the sky probes
  regression  with --previous: SSIM / mean abs diff per matching file name
Writes <out>/flags.json, flags.md, flagged_sheet_<n>.jpg (flagged images ranked, annotated) and sample_sheet.jpg
(a seeded random sample of unflagged images, for checking false negatives). <out> defaults to <dir>/checks.
"""
import argparse
import json
import math
import os
import random
import sys

import cv2
import numpy as np

DETECTORS = ["magenta", "black", "washed", "flat", "sparkle", "sky_hole", "regression"]
JPEG_Q = 90
# --- thresholds (score = measure / limit; see image_checks.md for how they were set) ---
MAGENTA_MIN_AREA = 0.0004       # share of the frame in one cluster (about 90 px at 640x360)
BLACK_LUM = 10                  # grey level counted as black
BLACK_DAY_REGION = 0.30         # largest black region, day (noon, rain)
BLACK_DAY_MEAN = 22.0           # a frame darker than this on average is black
BLACK_NIGHT_REGION = 0.80
BLACK_NIGHT_MEAN = 4.0
WASHED_CLIP = 0.08              # share of clipped pixels (all channels >= 250)
FLAT_BLOCK = 8
FLAT_STD = 1.0                  # grey std inside an 8x8 block counted as flat
FLAT_AREA = 0.04                # largest non-sky flat region (day)
FLAT_AREA_DIM = 0.10            # night and rain: low light and wet roads lose texture contrast legitimately
SPARKLE_RESID = 14              # |grey - median3(grey)| counted as a speckle pixel
SPARKLE_RATIO = 4.0             # band speckle against the region/condition median
SPARKLE_MIN = 0.08              # and at least this share of the band
SPARKLE_FLOOR = 0.008           # the median used is at least this (regions with almost no speckle)
SKY_TOL = 4.5                   # Lab distance to the probe's colour at that elevation
SKY_ELEV = -8.0                 # only rays this far below the horizon (nearer ground; no fog to confuse)
SKY_SMOOTH = 1.3                # grey std (5x5) under which a pixel is as smooth as the sky
SKY_MIN_L = 15.0                # Lab L of the expected sky colour below which the check is not made
SKY_AREA = 0.004                # largest sky-coloured region below the horizon
REG_SSIM = {"rain": 0.55, "default": 0.70}
REG_MAD = 22.0
REG_PIXEL = 25                  # grey levels a pixel must move by (160x90, blurred) to count as changed
REG_AREA = 0.03                 # share of the frame changed


# ----------------------------------------------------------------------------------------------------------- utils
def load_manifest(folder):
    p = os.path.join(folder, "manifest.json")
    if not os.path.exists(p):
        return {}
    with open(p) as f:
        return {r["file"]: r for r in json.load(f)["images"]}


def rec_for(name, man):
    r = dict(man.get(name, {}))
    if not r:   # names are <region>__<condition>__<view>.jpg
        parts = name[:-4].split("__")
        r = {"file": name, "region": parts[0] if len(parts) > 2 else "?", "condition": parts[1] if len(parts) > 2 else "noon",
             "view": parts[-1], "kind": "probe" if "probe_" in name else "grid", "pitch": -3.58, "fov": 75.0}
    r.setdefault("pitch", -3.58)
    r.setdefault("fov", 75.0)
    return r


def elevation_map(h, w, pitch, fov):
    """Elevation (degrees) of the ray through every pixel of a camera pitched by `pitch` (vertical fov, no roll)."""
    th = math.tan(math.radians(fov) * 0.5)
    ys = (h * 0.5 - (np.arange(h) + 0.5)) / (h * 0.5) * th
    xs = ((np.arange(w) + 0.5) - w * 0.5) / (h * 0.5) * th
    t, u = np.meshgrid(ys, xs, indexing="ij")
    p = math.radians(pitch)
    y = t * math.cos(p) + math.sin(p)
    z = t * math.sin(p) - math.cos(p)
    return np.degrees(np.arctan2(y, np.sqrt(u * u + z * z)))


def horizon_row(h, pitch, fov):
    return h * 0.5 - math.tan(math.radians(-pitch)) / math.tan(math.radians(fov) * 0.5) * h * 0.5


def lab(img):
    return cv2.cvtColor(img, cv2.COLOR_BGR2LAB).astype(np.float32) * np.array([100.0 / 255.0, 1.0, 1.0], np.float32) \
        - np.array([0.0, 128.0, 128.0], np.float32)


def local_std(grey, k=3):
    g = grey.astype(np.float32)
    m = cv2.blur(g, (k, k))
    return np.sqrt(np.maximum(cv2.blur(g * g, (k, k)) - m * m, 0.0))


def largest_component(mask, conn=8):
    n, lab_, stats, _ = cv2.connectedComponentsWithStats(mask.astype(np.uint8), connectivity=conn)
    if n <= 1:
        return 0, None
    k = 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))
    x, y, w, h, a = stats[k]
    return int(a), (int(x), int(y), int(w), int(h))


def scale_box(box, sx, sy):
    if box is None:
        return None
    x, y, w, h = box
    return (int(x * sx), int(y * sy), int(math.ceil(w * sx)), int(math.ceil(h * sy)))


# ------------------------------------------------------------------------------------------------------- detectors
def d_magenta(img, rec, ctx):
    b, g, r = [img[:, :, k].astype(np.int16) for k in range(3)]
    m = (r > 150) & (b > 150) & (r - g > 90) & (b - g > 90) & (np.abs(r - b) < 50)
    m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    a, box = largest_component(m)
    share = a / m.size
    return share / MAGENTA_MIN_AREA, {"cluster_share": round(share, 5), "box": box}


def d_black(img, rec, ctx):
    small = cv2.resize(cv2.cvtColor(img, cv2.COLOR_BGR2GRAY), (160, 90), interpolation=cv2.INTER_AREA)
    mean = float(small.mean())
    dark = small < BLACK_LUM
    dark = cv2.morphologyEx(dark.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
    a, box = largest_component(dark)
    share = a / dark.size
    night = rec.get("condition") == "night"
    reg_lim, mean_lim = (BLACK_NIGHT_REGION, BLACK_NIGHT_MEAN) if night else (BLACK_DAY_REGION, BLACK_DAY_MEAN)
    score = max(share / reg_lim, mean_lim / max(mean, 0.5))
    return score, {"mean": round(mean, 1), "largest_black": round(share, 3),
                   "box": scale_box(box, img.shape[1] / 160.0, img.shape[0] / 90.0)}


def d_washed(img, rec, ctx):
    clip = (img.min(axis=2) >= 250)
    share = float(clip.mean())
    grey = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    p2, p50 = np.percentile(grey, [2, 50])
    low_contrast = p2 > 95 and p50 > 175
    a, box = largest_component(cv2.resize(clip.astype(np.uint8), (160, 90), interpolation=cv2.INTER_NEAREST))
    score = max(share / WASHED_CLIP, 1.2 if low_contrast else 0.0)
    return score, {"clipped": round(share, 4), "p2": float(p2), "p50": float(p50),
                   "box": scale_box(box, img.shape[1] / 160.0, img.shape[0] / 90.0)}


def flat_regions(flat, means, tol=4.0):
    """Regions of flat blocks joined only where neighbouring blocks have the same colour (so a grey wall in front of
    a flat sky is its own region). Returns a label grid (0 = not flat) and the number of regions."""
    hb, wb = flat.shape
    labels = np.zeros((hb, wb), np.int32)
    n = 0
    for y0 in range(hb):
        for x0 in range(wb):
            if not flat[y0, x0] or labels[y0, x0]:
                continue
            n += 1
            labels[y0, x0] = n
            stack = [(y0, x0)]
            while stack:
                y, x = stack.pop()
                for yy, xx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                    if 0 <= yy < hb and 0 <= xx < wb and flat[yy, xx] and not labels[yy, xx] \
                            and np.abs(means[yy, xx] - means[y, x]).max() < tol:
                        labels[yy, xx] = n
                        stack.append((yy, xx))
    return labels, n


def d_flat(img, rec, ctx):
    grey = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY).astype(np.float32)
    h, w = grey.shape
    B = FLAT_BLOCK
    hb, wb = h // B, w // B
    blocks = grey[:hb * B, :wb * B].reshape(hb, B, wb, B)
    std = blocks.std(axis=(1, 3))
    mean = blocks.mean(axis=(1, 3))
    cmeans = img[:hb * B, :wb * B].astype(np.float32).reshape(hb, B, wb, B, 3).mean(axis=(1, 3))
    flat = (std < FLAT_STD) & (mean > 22) & (mean < 248)
    hr = horizon_row(h, rec["pitch"], rec["fov"]) / B
    labels, n = flat_regions(flat, cmeans)
    best, box = 0, None
    for k in range(1, n + 1):
        ys, xs = np.nonzero(labels == k)
        a = len(ys)
        if a <= best:
            continue
        y, bh, x, bw = ys.min(), ys.max() - ys.min() + 1, xs.min(), xs.max() - xs.min() + 1
        # Sky (and fog that is the sky's colour): a flat region reaching the top edge, mostly above the horizon.
        if y == 0 and np.mean(ys < hr + 1) > 0.6:
            continue
        # Wholly above the horizon (from eye height: the distant backdrop, far hills, sky): not a wall in reach.
        if y + bh <= hr + 1:
            continue
        best, box = a, (int(x * B), int(y * B), int(bw * B), int(bh * B))
    share = best / float(hb * wb)
    lim = FLAT_AREA_DIM if rec.get("condition") in ("night", "rain") else FLAT_AREA
    return share / lim, {"largest_flat": round(share, 4), "box": box}


def speckle_band(img, rec):
    h = img.shape[0]
    hr = horizon_row(h, rec["pitch"], rec["fov"])
    y0, y1 = int(max(0, hr + 2)), int(min(h, hr + 0.10 * h))
    if y1 - y0 < 10:
        return None, (y0, y1), None
    grey = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    band = grey[y0:y1]
    resid = cv2.absdiff(band, cv2.medianBlur(band, 3))
    sp = float((resid > SPARKLE_RESID).mean())
    lapvar = float(cv2.Laplacian(band, cv2.CV_32F).var())
    return sp, (y0, y1), lapvar


def d_sparkle(img, rec, ctx):
    sp, (y0, y1), lapvar = speckle_band(img, rec)
    if sp is None or rec.get("kind") == "interior":
        return 0.0, {"skipped": "no band below the horizon" if sp is None else "interior"}
    med = ctx.get("sparkle_median", {}).get((rec["region"], rec["condition"], rec.get("kind")), None)
    base = max(med if med is not None else SPARKLE_FLOOR, SPARKLE_FLOOR)
    ratio = sp / base
    score = min(ratio / SPARKLE_RATIO, sp / SPARKLE_MIN)
    return score, {"speckle": round(sp, 4), "median": round(base, 4), "ratio": round(ratio, 2),
                   "lap_var": round(lapvar, 1), "band": [y0, y1], "box": (0, y0, img.shape[1], y1 - y0)}


def sky_lut(probe_imgs):
    """Elevation (0.5 degree bins, -89.5..0) -> Lab colour of the bare sky below the horizon, from probe images."""
    acc = {}
    for img, pitch, fov in probe_imgs:
        h, w = img.shape[:2]
        el = elevation_map(h, w, pitch, fov)
        L = lab(img)
        sel = el < -0.25
        bins = np.floor(el[sel] * 2.0).astype(np.int32)
        vals = L[sel]
        for bkey in np.unique(bins):
            acc.setdefault(int(bkey), []).append(np.median(vals[bins == bkey], axis=0))
    return {k: np.median(np.array(v), axis=0) for k, v in acc.items()}


def d_sky_hole(img, rec, ctx):
    if rec.get("condition") == "rain":   # wet ground mirrors the sky's own colour: not a hole
        return 0.0, {"skipped": "rain: wet ground reflects the sky"}
    lut = ctx.get("sky_lut", {}).get((rec["region"], rec["condition"]))
    if not lut:
        return 0.0, {"skipped": "no sky probe for this region and condition"}
    h, w = img.shape[:2]
    el = elevation_map(h, w, rec["pitch"], rec["fov"])
    sel = el < SKY_ELEV
    if not sel.any():
        return 0.0, {"skipped": "no view below %g degrees" % SKY_ELEV}
    keys = np.clip(np.floor(el * 2.0).astype(np.int32), min(lut), max(lut))
    lut_arr = np.zeros((max(lut) - min(lut) + 1, 3), np.float32)
    known = np.zeros(len(lut_arr), bool)
    for k, v in lut.items():
        lut_arr[k - min(lut)] = v
        known[k - min(lut)] = True
    # fill gaps by the nearest known bin
    idx = np.arange(len(lut_arr))
    near = np.array([idx[known][np.argmin(np.abs(idx[known] - i))] for i in idx])
    lut_arr = lut_arr[near]
    expect = lut_arr[keys - min(lut)]
    dist = np.linalg.norm(lab(img) - expect, axis=2)
    smooth = local_std(cv2.cvtColor(img, cv2.COLOR_BGR2GRAY), 5) < SKY_SMOOTH
    # A sky darker than SKY_MIN_L (night) cannot be told from dark ground by colour: those rays are left out.
    m = sel & (dist < SKY_TOL) & smooth & (expect[:, :, 0] >= SKY_MIN_L)
    if not (sel & (expect[:, :, 0] >= SKY_MIN_L)).any():
        return 0.0, {"skipped": "the sky below the horizon is too dark to tell from the ground"}
    m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    a, box = largest_component(m)
    share = a / float(h * w)
    return share / SKY_AREA, {"largest_sky_below": round(share, 4), "box": box}


def ssim(a, b):
    a = a.astype(np.float32)
    b = b.astype(np.float32)
    c1, c2 = (0.01 * 255) ** 2, (0.03 * 255) ** 2
    mu_a, mu_b = cv2.GaussianBlur(a, (7, 7), 1.5), cv2.GaussianBlur(b, (7, 7), 1.5)
    saa = cv2.GaussianBlur(a * a, (7, 7), 1.5) - mu_a ** 2
    sbb = cv2.GaussianBlur(b * b, (7, 7), 1.5) - mu_b ** 2
    sab = cv2.GaussianBlur(a * b, (7, 7), 1.5) - mu_a * mu_b
    m = ((2 * mu_a * mu_b + c1) * (2 * sab + c2)) / ((mu_a ** 2 + mu_b ** 2 + c1) * (saa + sbb + c2))
    return float(m.mean()), m


def d_regression(img, rec, ctx, prev):
    if prev is None:
        return 0.0, {"skipped": "no previous image"}
    if prev.shape != img.shape:
        prev = cv2.resize(prev, (img.shape[1], img.shape[0]), interpolation=cv2.INTER_AREA)
    ga = cv2.resize(cv2.cvtColor(img, cv2.COLOR_BGR2GRAY), (320, 180), interpolation=cv2.INTER_AREA)
    gb = cv2.resize(cv2.cvtColor(prev, cv2.COLOR_BGR2GRAY), (320, 180), interpolation=cv2.INTER_AREA)
    s, smap = ssim(ga, gb)
    mad = float(cv2.absdiff(img, prev).mean())
    # Changed area: at 160x90 after a blur (rain streaks and JPEG noise fall away), the share of pixels that moved
    # by more than REG_PIXEL levels in any channel.
    sa = cv2.GaussianBlur(cv2.resize(img, (160, 90), interpolation=cv2.INTER_AREA), (3, 3), 0)
    sb = cv2.GaussianBlur(cv2.resize(prev, (160, 90), interpolation=cv2.INTER_AREA), (3, 3), 0)
    changed = float((cv2.absdiff(sa, sb).max(axis=2) > REG_PIXEL).mean())   # any channel: a colour change counts
    lim = REG_SSIM.get(rec.get("condition"), REG_SSIM["default"])
    score = max((1.0 - s) / (1.0 - lim), mad / REG_MAD, changed / REG_AREA)
    worst = (smap < 0.4).astype(np.uint8)
    a, box = largest_component(cv2.morphologyEx(worst, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)))
    return score, {"ssim": round(s, 3), "mad": round(mad, 1), "changed": round(changed, 4), "box": scale_box(box, img.shape[1] / 320.0, img.shape[0] / 180.0)}


FUNCS = {"magenta": d_magenta, "black": d_black, "washed": d_washed, "flat": d_flat, "sparkle": d_sparkle,
         "sky_hole": d_sky_hole}


def check_image(img, rec, ctx, prev=None, previous_given=False):
    res = {}
    for name, fn in FUNCS.items():
        s, det = fn(img, rec, ctx)
        res[name] = (float(s), det)
    if previous_given:
        res["regression"] = (lambda t: (float(t[0]), t[1]))(d_regression(img, rec, ctx, prev))
    return res


# ---------------------------------------------------------------------------------------------------------- context
def build_context(folder, names, man, cache=None):
    """Region/condition references: the median band speckle of each (region, condition, kind), the sky LUTs."""
    ctx = {"sparkle_median": {}, "sky_lut": {}}
    groups, probes = {}, {}
    for n in names:
        rec = rec_for(n, man)
        img = cache[n] if cache and n in cache else cv2.imread(os.path.join(folder, n))
        if img is None:
            continue
        if rec.get("kind") == "probe":
            probes.setdefault((rec["region"], rec["condition"]), []).append((img, rec["pitch"], rec["fov"]))
            continue
        sp, _, _ = speckle_band(img, rec)
        if sp is not None:
            groups.setdefault((rec["region"], rec["condition"], rec.get("kind")), []).append(sp)
    for k, v in groups.items():
        ctx["sparkle_median"][k] = float(np.median(v))
    for k, v in probes.items():
        ctx["sky_lut"][k] = sky_lut(v)
    return ctx


# ------------------------------------------------------------------------------------------------------- reporting
def annotate(img, entry, rank):
    t = img.copy()
    for d in entry["flags"]:
        box = entry["details"][d].get("box")
        if box:
            x, y, w, h = box
            col = {"magenta": (0, 255, 0), "black": (0, 200, 255), "washed": (255, 128, 0), "flat": (255, 0, 255),
                   "sparkle": (0, 0, 255), "sky_hole": (0, 255, 255), "regression": (255, 255, 255)}[d]
            cv2.rectangle(t, (x, y), (x + max(w, 2) - 1, y + max(h, 2) - 1), col, 2)
    th = cv2.resize(t, (320, 180), interpolation=cv2.INTER_AREA)
    cv2.rectangle(th, (0, 0), (320, 28), (0, 0, 0), -1)
    cv2.putText(th, "#%d %s" % (rank, entry["file"][:-4][:46]), (3, 11), cv2.FONT_HERSHEY_SIMPLEX, 0.33, (255, 255, 255), 1,
                cv2.LINE_AA)
    cv2.putText(th, " ".join("%s:%.1f" % (d, entry["scores"][d]) for d in entry["flags"])[:60], (3, 24),
                cv2.FONT_HERSHEY_SIMPLEX, 0.33, (120, 255, 255), 1, cv2.LINE_AA)
    return th


def write_sheet(path, thumbs, cols=4):
    if not thumbs:
        return
    rows = (len(thumbs) + cols - 1) // cols
    sheet = np.zeros((rows * 180, cols * 320, 3), np.uint8)
    for k, t in enumerate(thumbs):
        r, c = divmod(k, cols)
        sheet[r * 180:(r + 1) * 180, c * 320:(c + 1) * 320] = t
    cv2.imwrite(path, sheet, [cv2.IMWRITE_JPEG_QUALITY, 88])


def run(folder, out, previous=None):
    man = load_manifest(folder)
    names = sorted(n for n in os.listdir(folder) if n.lower().endswith(".jpg"))
    if not names:
        print("no images in", folder)
        return 2
    cache = {}
    for n in names:
        cache[n] = cv2.imread(os.path.join(folder, n))
    ctx = build_context(folder, names, man, cache)
    entries = []
    prev_names = set(os.listdir(previous)) if previous else set()
    prev_man = load_manifest(previous) if previous else {}
    moved = []
    for n in names:
        rec = rec_for(n, man)
        if rec.get("kind") == "probe":
            continue
        img = cache[n]
        prev = cv2.imread(os.path.join(previous, n)) if previous and n in prev_names else None
        pr = prev_man.get(n)
        if prev is not None and pr and rec.get("eye") and pr.get("eye") and \
                (np.linalg.norm(np.array(rec["eye"]) - np.array(pr["eye"])) > 0.5 or
                 np.linalg.norm(np.array(rec["look"]) - np.array(pr["look"])) > 0.5):
            prev = None   # the same name but another view (the grid's spacing changed): not comparable
            moved.append(n)
        res = check_image(img, rec, ctx, prev, previous is not None)
        scores = {d: round(s, 3) for d, (s, _) in res.items()}
        flags = [d for d, s in scores.items() if s >= 1.0 and not res[d][1].get("skipped")]
        entries.append({"file": n, "region": rec["region"], "condition": rec["condition"], "kind": rec.get("kind"),
                        "view": rec.get("view"), "eye": rec.get("eye"), "look": rec.get("look"),
                        "scores": scores, "flags": flags, "details": {d: det for d, (_, det) in res.items()},
                        "max_score": max([scores[d] for d in flags] or [0.0])})
    entries.sort(key=lambda e: (0 if e["flags"] else 1, -e["max_score"], e["file"]))
    flagged = [e for e in entries if e["flags"]]
    clean = [e for e in entries if not e["flags"]]
    os.makedirs(out, exist_ok=True)
    counts = {d: sum(1 for e in flagged if d in e["flags"]) for d in DETECTORS}
    missing = sorted(prev_names - set(names)) if previous else []
    summary = {"folder": folder, "previous": previous, "images": len(entries), "flagged": len(flagged),
               "per_detector": counts, "missing_vs_previous": [m for m in missing if m.endswith(".jpg")],
               "new_vs_previous": sorted(set(names) - prev_names) if previous else [],
               "moved_vs_previous": moved,
               "sparkle_median": {"/".join(str(x) for x in k): v for k, v in ctx["sparkle_median"].items()},
               "sky_probes": sorted("/".join(k) for k in ctx["sky_lut"])}
    with open(os.path.join(out, "flags.json"), "w") as f:
        json.dump({"summary": summary, "images": entries}, f, indent=1, default=lambda o: o.tolist() if hasattr(o, "tolist") else str(o))
    # contact sheets
    for f_ in os.listdir(out):
        if f_.startswith("flagged_sheet_") or f_ == "sample_sheet.jpg":
            os.remove(os.path.join(out, f_))
    per = 24
    sheets = []
    for s in range(0, len(flagged), per):
        p = os.path.join(out, "flagged_sheet_%d.jpg" % (s // per + 1))
        write_sheet(p, [annotate(cache[e["file"]], e, s + k + 1) for k, e in enumerate(flagged[s:s + per])])
        sheets.append(p)
    rng = random.Random(193)
    sample = rng.sample(clean, min(per, len(clean)))
    sample_thumbs = []
    for e in sample:
        th = cv2.resize(cache[e["file"]], (320, 180), interpolation=cv2.INTER_AREA)
        cv2.rectangle(th, (0, 0), (320, 14), (0, 0, 0), -1)
        cv2.putText(th, e["file"][:-4][:50], (3, 11), cv2.FONT_HERSHEY_SIMPLEX, 0.33, (255, 255, 255), 1, cv2.LINE_AA)
        sample_thumbs.append(th)
    write_sheet(os.path.join(out, "sample_sheet.jpg"), sample_thumbs)
    # markdown
    L = ["# Image checks (WP-193)", "", "Folder: `%s`%s" % (folder, ("  \nPrevious: `%s`" % previous) if previous else ""), "",
         "%d images checked (sky probes excluded), %d flagged." % (len(entries), len(flagged)), "",
         "| detector | flagged |", "|---|---|"]
    L += ["| %s | %d |" % (d, counts[d]) for d in DETECTORS]
    if previous:
        L += ["", "Missing against previous: %d; new: %d; same name but another view (not compared): %d." % (
            len(summary["missing_vs_previous"]), len(summary["new_vs_previous"]), len(moved))]
    L += ["", "Sheets: " + ", ".join("`%s`" % os.path.basename(p) for p in sheets) + "; unflagged sample: `sample_sheet.jpg`.", "",
          "## Flagged, ranked by score", "", "| # | file | flags | details |", "|---|---|---|---|"]
    for k, e in enumerate(flagged):
        det = "; ".join("%s %.2f (%s)" % (d, e["scores"][d], ", ".join("%s=%s" % (a, b) for a, b in e["details"][d].items()
                                                                     if a not in ("box", "band"))) for d in e["flags"])
        L.append("| %d | `%s` | %s | %s |" % (k + 1, e["file"], " ".join(e["flags"]), det))
    with open(os.path.join(out, "flags.md"), "w") as f:
        f.write("\n".join(L) + "\n")
    print("image checks: %d images, %d flagged %s -> %s" % (len(entries), len(flagged), counts, out))
    return 0


# -------------------------------------------------------------------------------------------------------- self-test
def jpeg(img):
    ok, buf = cv2.imencode(".jpg", img, [cv2.IMWRITE_JPEG_QUALITY, JPEG_Q])
    return cv2.imdecode(buf, cv2.IMREAD_COLOR)


def plant(kind, img, rec, ctx, rng):
    """A doctored copy of img with one fault of the detector `kind`; the description says where."""
    h, w = img.shape[:2]
    t = img.copy()
    hr = int(horizon_row(h, rec["pitch"], rec["fov"]))
    if kind == "magenta":
        x, y = rng.randint(w // 4, w // 2), rng.randint(h // 3, 2 * h // 3)
        t[y:y + 18, x:x + 24] = (255, 0, 255)
        return t, "magenta 24x18 block at %d,%d" % (x, y)
    if kind == "black":
        t[:, : int(w * 0.6)] = (t[:, : int(w * 0.6)] * 0.03).astype(np.uint8)
        return t, "left 60% darkened to 3% (unlit interior)"
    if kind == "black_frame":
        return (t * 0.05).astype(np.uint8), "whole frame at 5%"
    if kind == "washed":
        return cv2.convertScaleAbs(t, alpha=1.6, beta=90), "exposure x1.6 +90 (blown)"
    if kind == "flat":
        x, y = w // 2 - 70, hr - 50
        t[max(0, y):y + 100, x:x + 140] = (128, 128, 128)
        return t, "flat grey 140x100 wall at %d,%d" % (x, y)
    if kind == "sparkle":
        y0, y1 = hr + 2, int(hr + 0.10 * h)
        band = t[y0:y1].astype(np.float32)
        noise = rng_np(rng).normal(0.0, 16.0, band.shape[:2])
        band = band + noise[:, :, None]
        t[y0:y1] = np.clip(band, 0, 255).astype(np.uint8)
        return t, "grey noise sd 16 per pixel in the far band, rows %d-%d (an unfiltered texture)" % (y0, y1)
    if kind == "sky_hole":
        lut = ctx["sky_lut"].get((rec["region"], rec["condition"]))
        el = elevation_map(h, w, rec["pitch"], rec["fov"])
        cx, cy = w // 2 + rng.randint(-60, 60), int(h * 0.82)
        mask = np.zeros((h, w), np.uint8)
        cv2.ellipse(mask, (cx, cy), (70, 22), 0, 0, 360, 1, -1)
        keys = np.clip(np.floor(el * 2.0).astype(np.int32), min(lut), max(lut))
        L = np.zeros((h, w, 3), np.float32)
        for k in np.unique(keys[mask > 0]):
            kk = min(lut, key=lambda q: abs(q - k))
            L[(keys == k) & (mask > 0)] = lut[kk]
        L8 = np.clip((L + np.array([0, 128, 128], np.float32)) * np.array([255.0 / 100.0, 1, 1], np.float32), 0, 255).astype(np.uint8)
        sky = cv2.cvtColor(L8, cv2.COLOR_LAB2BGR)
        t[mask > 0] = sky[mask > 0]
        return t, "hole: an ellipse 140x44 of the probe's sky colour at %d,%d" % (cx, cy)
    if kind == "regression":
        # Geometry gone or moved: a 160x100 piece of the frame replaced by the corner piece most unlike it.
        x, y = w // 2 - 80, int(h * 0.55)
        target = t[y:y + 100, x:x + 160]
        srcs = [t[0:100, 0:160], t[0:100, w - 160:w], t[h - 100:h, 0:160], t[h - 100:h, w - 160:w]]
        src = max(srcs, key=lambda q: float(cv2.absdiff(q, target).mean())).copy()
        t[y:y + 100, x:x + 160] = src
        return t, "160x100 at the centre replaced by the corner most unlike it (geometry gone)"
    raise ValueError(kind)


def rng_np(rng):
    return np.random.default_rng(rng.randint(0, 1 << 30))


def self_test(folder, out, n_bases=6):
    man = load_manifest(folder)
    names = sorted(n for n in os.listdir(folder) if n.lower().endswith(".jpg"))
    cache = {n: cv2.imread(os.path.join(folder, n)) for n in names}
    ctx = build_context(folder, names, man, cache)
    # Clean bases: noon grid views with a sky probe, a band below the horizon, and no flag from any detector.
    cands = []
    for n in names:
        rec = rec_for(n, man)
        if rec.get("kind") != "grid" or rec["condition"] != "noon" or (rec["region"], "noon") not in ctx["sky_lut"]:
            continue
        res = check_image(cache[n], rec, ctx)
        if all(s < 0.8 for s, _ in res.values()):
            cands.append(n)
    rng = random.Random(193)
    by_region = {}
    for n in cands:
        by_region.setdefault(rec_for(n, man)["region"], []).append(n)
    bases = []
    while len(bases) < n_bases and any(by_region.values()):
        for r in sorted(by_region):
            if by_region[r] and len(bases) < n_bases:
                bases.append(by_region[r].pop(rng.randrange(len(by_region[r]))))
    if not bases:
        print("self-test: no clean noon grid image with a sky probe in", folder)
        return 2
    plants = [("magenta", "magenta"), ("black", "black"), ("black_frame", "black"), ("washed", "washed"), ("flat", "flat"),
              ("sparkle", "sparkle"), ("sky_hole", "sky_hole"), ("regression", "regression")]
    rows, thumbs = [], []
    ok_all = True
    for kind, det in plants:
        fired, clean_fired, scores, clean_scores = 0, 0, [], []
        for b in bases:
            rec = rec_for(b, man)
            base = cache[b]
            doctored, desc = plant(kind, base, rec, ctx, rng)
            doctored = jpeg(doctored)
            if det == "regression":
                s_p = d_regression(doctored, rec, ctx, base)[0]
                s_c = d_regression(jpeg(base), rec, ctx, base)[0]   # a re-encode of the same render
            else:
                s_p = FUNCS[det](doctored, rec, ctx)[0]
                s_c = FUNCS[det](base, rec, ctx)[0]
            scores.append(s_p)
            clean_scores.append(s_c)
            fired += s_p >= 1.0
            clean_fired += s_c >= 1.0
            if b == bases[0]:
                th = cv2.resize(doctored, (320, 180), interpolation=cv2.INTER_AREA)
                cv2.rectangle(th, (0, 0), (320, 28), (0, 0, 0), -1)
                cv2.putText(th, "%s plant -> %s %.2f (clean %.2f)" % (kind, det, s_p, s_c), (3, 11), cv2.FONT_HERSHEY_SIMPLEX, 0.33,
                            (255, 255, 255), 1, cv2.LINE_AA)
                cv2.putText(th, desc[:58], (3, 24), cv2.FONT_HERSHEY_SIMPLEX, 0.3, (120, 255, 255), 1, cv2.LINE_AA)
                thumbs.append(th)
        ok = fired == len(bases) and clean_fired == 0
        ok_all &= ok
        rows.append((kind, det, fired, clean_fired, len(bases), min(scores), max(clean_scores), ok))
    os.makedirs(out, exist_ok=True)
    write_sheet(os.path.join(out, "self_test_sheet.jpg"), thumbs)
    L = ["# Image checks self-test (WP-193)", "", "Bases (clean noon grid views, no detector >= 0.8): " +
         ", ".join("`%s`" % b for b in bases), "",
         "| plant | detector | fired on plant | fired on clean | min plant score | max clean score | pass |", "|---|---|---|---|---|---|---|"]
    for kind, det, f, c, n, mn, mx, ok in rows:
        L.append("| %s | %s | %d/%d | %d/%d | %.2f | %.2f | %s |" % (kind, det, f, n, c, n, mn, mx, "PASS" if ok else "FAIL"))
    L += ["", "Sheet of the plants on the first base: `self_test_sheet.jpg`."]
    with open(os.path.join(out, "self_test.md"), "w") as f:
        f.write("\n".join(L) + "\n")
    print("\n".join(L))
    print("SELF-TEST", "PASS" if ok_all else "FAIL")
    return 0 if ok_all else 1


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("folder")
    ap.add_argument("--previous")
    ap.add_argument("--out")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    out = a.out or os.path.join(a.folder, "checks")
    if a.self_test:
        return self_test(a.folder, out)
    return run(a.folder, out, a.previous)


if __name__ == "__main__":
    sys.exit(main())
