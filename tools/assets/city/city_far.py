"""Puts the photographs of tools/assets/city/photograph.gd ([in], default /tmp/city) on one sheet for the city's far drawing (WP-208):
assets/street/city/city_far.webp, city_far_night.webp (half the size: only what burns) and city_far.json (row -> side -> [x, y, w, h], parts of the sheet)."""
import glob, json, os, sys
import cv2
import numpy as np
SRC = sys.argv[1] if len(sys.argv) > 1 else "/tmp/city"; ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..")); OUT = os.path.join(ROOT, "assets", "street", "city"); SIDE, PAD = 4096, 6


def filled(a):
    """The empty parts take the colour round them, so a card's edges stay clean when it is drawn small."""
    rgb = a[..., :3].astype("f4"); m = (a[..., 3] > 127).astype("f4"); n, w = rgb * m[..., None], m.copy()
    for k in (3, 7, 15, 31): n2, w2 = cv2.blur(n, (k, k)), cv2.blur(w, (k, k)); hole = (w < .01) & (w2 > .001); n[hole] = n2[hole] / w2[hole][:, None]; w[hole] = 1
    n[w < .01] = (110, 115, 118); return np.dstack([np.clip(n, 0, 255).astype("u1"), a[..., 3]])


def shaded(n, a):
    """An arcade lies in its own shade: the ground floor of the wide roads' rows (4.35 m of the picture, 12 dots a metre), darker inwards."""
    if n[0] in "am" and n.endswith("_front"): k = int(4.2 * 12); a = a.copy(); a[-k:, :, :3] = (a[-k:, :, :3] * np.linspace(.42, .62, k)[:, None, None]).astype("u1")
    return a


def burns(n, a):
    """What burns in the row's night picture (black where there is none, and where nothing stands)."""
    b = cv2.imread(os.path.join(SRC, "night", n + ".png"), cv2.IMREAD_COLOR); return np.zeros(a.shape[:2] + (3,), "u1") if b is None else np.where((b.max(2) > 24)[..., None], b, 0)


P = [(os.path.basename(f)[:-4], shaded(os.path.basename(f)[:-4], cv2.imread(f, cv2.IMREAD_UNCHANGED))) for f in sorted(glob.glob(SRC + "/*.png"))]; P.sort(key=lambda p: -p[1].shape[0]); x = y = PAD; row = 0; at = {}
for n, a in P:
    h, w = a.shape[:2]
    if x + w + PAD > SIDE: x, y, row = PAD, y + row + PAD * 2, 0
    at[n] = (x, y, w, h); x += w + PAD * 2; row = max(row, h)
high = (y + row + PAD + 255) // 256 * 256; S = np.zeros((high, SIDE, 4), "u1"); S[..., :3] = 112; N = np.zeros((high, SIDE, 3), "u1"); J = {}
for n, a in P:
    X, Y, w, h = at[n]; b = cv2.copyMakeBorder(filled(a), PAD, PAD, PAD, PAD, cv2.BORDER_REPLICATE); S[Y - PAD:Y + h + PAD, X - PAD:X + w + PAD] = b; i, side = n.rsplit("_", 1); N[Y:Y + h, X:X + w] = burns(n, a); J.setdefault(i, {})[side] = [round(X / SIDE, 6), round(Y / high, 6), round(w / SIDE, 6), round(h / high, 6)]
cv2.imwrite(os.path.join(OUT, "city_far.webp"), S, [cv2.IMWRITE_WEBP_QUALITY, 88]); cv2.imwrite(os.path.join(OUT, "city_far_night.webp"), cv2.resize(N, None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA), [cv2.IMWRITE_WEBP_QUALITY, 85]); json.dump(J, open(os.path.join(OUT, "city_far.json"), "w"), separators=(",", ":")); print(len(P), "pictures on", SIDE, "x", high)
