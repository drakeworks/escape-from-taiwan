"""Somebody of the cast as one of the dead, without Blender (WP-247): python3 tools/assets/people/turned.py porter
Writes assets/people/inf_<name>.gltf with its own two colour pictures; the body, the relief and the gloss are the living one's files.
The head pictures of the cast share one layout, so what death did to A-Ming's face (a_ming -> inf_ming, painted by skins.py) is done to this one: the
change of colour at each place, not the picture itself, so brows, stubble and scars stay his own. The small pieces (eyes, teeth) lie a little
differently from one to the next and are looked for. On the body whatever is skin goes the same way, and there is blood on the hands, on the bitten arm
and down the front."""
import json, pathlib, sys
import cv2
import numpy as np

DIR = pathlib.Path(__file__).resolve().parents[3] / "assets/people"


def read(n): return cv2.imread(str(DIR / n)).astype(np.float32) / 255.0


def noise(shape, cell, seed):
    g = np.random.default_rng(seed)
    out = np.zeros(shape, np.float32)
    for k, w in ((1, .5), (2, .28), (4, .15), (8, .07)):
        n = max(2, int(max(shape) / cell * k))
        out += w * cv2.resize(g.random((n, n)).astype(np.float32), (shape[1], shape[0]), interpolation=cv2.INTER_CUBIC)
    return (out - out.min()) / (out.max() - out.min())


def skin(im):
    b, g, r = im[..., 0], im[..., 1], im[..., 2]
    m = ((r > g * 1.10) & (g > b * 1.04) & (r - b > .14)).astype(np.float32)
    return cv2.GaussianBlur(cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((9, 9))), (0, 0), 1.6)


def head(name):
    a, d, p = read("a_ming_head_color.jpg"), read("inf_ming_head_color.jpg"), read(f"{name}_head_color.jpg")
    u = p.shape[0] / 640.0
    lit = (skin(a) * np.clip((p.max(-1) - .42) * 8, 0, 1))[..., None]
    way = np.clip((d + .02) / (a + .02), 0, 2.4)
    even = cv2.GaussianBlur(way * lit, (0, 0), 9) / np.maximum(cv2.GaussianBlur(lit, (0, 0), 9), .05)[..., None]      # where his brows are: as the skin round them
    out = np.clip((p + .02) * (way * lit + np.clip(even, 0, 1.2) * (1 - lit)) - .02, 0, 1)
    hair = (p.max(-1) < .24).astype(np.float32)[..., None]
    out = out * (1 - hair) + p * .9 * hair
    mouth = (slice(int(425 * u), int(545 * u)), slice(int(160 * u), int(300 * u)))      # the blood round it as it ran there
    red = np.clip((d[..., 2] - d[..., 1]) * 6 - .25, 0, 1) * (d.max(-1) < .5)
    red = cv2.GaussianBlur(red.astype(np.float32), (0, 0), 1.2)[mouth][..., None]
    out[mouth] = out[mouth] * (1 - red) + d[mouth] * red
    for n, mid in enumerate((496, 572)):      # the eyes, one by one: some stand closer together
        r = int(36 * u)
        cx, cy = int(mid * u), int(419 * u)
        c = int(15 * u)
        y0, x0 = int(385 * u), int((450 if n == 0 else 530) * u)
        hit = cv2.matchTemplate(p[y0:int(465 * u), x0:int((535 if n == 0 else 610) * u)], a[cy - c:cy + c, cx - 2 * c:cx + 2 * c], cv2.TM_CCOEFF_NORMED)
        _, how, _, at = cv2.minMaxLoc(hit)
        X, Y = at[0] + x0 + 2 * c, at[1] + y0 + c
        print(f"{name}: eye {n} at {X / u:.0f}, {Y / u:.0f} ({how:.2f})")
        yy, xx = np.mgrid[-r:r, -r:r]
        round_ = (np.hypot(xx, yy) < r - 2)[..., None]
        out[Y - r:Y + r, X - r:X + r] = np.where(round_, d[cy - r:cy + r, cx - r:cx + r], out[Y - r:Y + r, X - r:X + r])
    return out


def body(name, hands, arm, front):
    p = read(f"{name}_color.jpg")
    h, w = p.shape[:2]
    m = skin(p)[..., None]
    grey = p.mean(-1, keepdims=True) * np.array([.86, .99, 1.02], np.float32) * 1.04
    blot = np.clip((noise((h, w), 90, 3) - .60) * 7, 0, 1)[..., None] * .55
    dead = grey * (1 - blot) + grey * np.array([.92, .70, .86], np.float32) * blot
    out = p * (1 - m) + dead * m
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32) / h
    wet = np.zeros((h, w), np.float32)
    for (x, y, r, most) in hands + arm + front:
        fall = np.clip(1.25 - np.hypot(xx - x, yy - y) / r, 0, 1)
        wet = np.maximum(wet, np.clip((fall * most + noise((h, w), 26, int(x * 977 + y * 131)) * 1.15 - 1.02) * 8, 0, 1))
    blood = np.array([.055, .050, .24], np.float32) * (.75 + .5 * noise((h, w), 30, 8))[..., None]
    wet = (cv2.GaussianBlur(wet, (0, 0), 1.0) * .93)[..., None]
    return np.clip(out * (1 - wet) + blood * wet, 0, 1)


## Where on the body's picture (0..1): each [x, y, radius, how much].
WHO = {"porter": {"hands": [(.110, .33, .075, .95), (.445, .33, .075, .75)], "arm": [(.10, .22, .07, .95), (.655, .10, .05, .8)], "front": [(.83, .72, .11, .80), (.76, .80, .06, .7)]}}


def make(name):
    own = WHO[name]
    for part, im in (("head_color", head(name)), ("color", cv2.resize(body(name, **own), (1024, 1024), interpolation=cv2.INTER_AREA))):
        cv2.imwrite(str(DIR / f"inf_{name}_{part}.jpg"), (im * 255).round().astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 90])
    g = json.loads((DIR / f"{name}.gltf").read_text())
    for i in g["images"]:
        if i["uri"] in (f"{name}_color.jpg", f"{name}_head_color.jpg"):
            i["uri"] = "inf_" + i["uri"]
    (DIR / f"inf_{name}.gltf").write_text(json.dumps(g, separators=(",", ":")))


if __name__ == "__main__":
    for n in sys.argv[1:] or WHO:
        make(n)
