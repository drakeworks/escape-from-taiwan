#!/usr/bin/env python3
"""WP-218 (D-291), WP-223 (D-296): the pictures of the nine powers for the panel (game/systems/powers/icons/<id>.png, 192 x 192): the slipper, the stool and
the rack photographed from their own models, the cup drawn, the five that came with the virus photographed in the game, from Zhen himself and from the
hive (tools/qa/shots/emblem_parts.gd writes the parts to /tmp/emblems first), each with a little of its own effect round it. Original, project-owned.
  python3 tools/assets/powers/make_emblems.py [id...]      (the models must be built first)"""
import json, math, os, struct, sys
import numpy as np, cv2
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))); P = os.path.join(ROOT, "assets/powers/"); OUT = os.path.join(ROOT, "game/systems/powers/icons/"); S = 192


def load(p):
    b = open(p, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); d = b[28 + n:]
    def acc(i): a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; t = {5126: "f4", 5123: "u2", 5121: "u1", 5125: "u4"}[a["componentType"]]; k = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}[a["type"]]; return np.frombuffer(d, t, a["count"] * k, v["byteOffset"]).reshape(-1, k)
    return j, acc


def scene():
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = 96; sc.render.film_transparent = True; sc.render.threads_mode = "FIXED"; sc.render.threads = 1; sc.view_settings.view_transform = "Standard"; sc.render.resolution_x = sc.render.resolution_y = S * 2; sc.render.image_settings.color_mode = "RGBA"
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.7, .78, .9, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .75
    for rot, e in (((40, -30, 20), 4.2), ((70, 60, 0), 1.4)): s = bpy.data.lights.new("s", "SUN"); s.energy = e; s.angle = .3; o = bpy.data.objects.new("s", s); o.rotation_euler = [math.radians(a) for a in rot]; sc.collection.objects.link(o)
    return bpy, sc


Z = lambda v: np.c_[v[:, 0], -v[:, 2], v[:, 1]]
def put(bpy, sc, j, acc, only=None, at=(0, 0, 0), scale=1.0):
    pts = []
    for me0 in j["meshes"]:
        for pr in me0["primitives"]:
            a = pr["attributes"]; V = acc(a["POSITION"]) * scale + np.array(at); N = acc(a["NORMAL"]); F = acc(pr["indices"]).reshape(-1, 3); mn = j["materials"][pr["material"]]["name"]; m = bpy.data.materials.new(mn); m.use_nodes = True; n = m.node_tree; b = n.nodes["Principled BSDF"]
            f = P + {"paper": "paper"}.get(mn, mn) + ".png"
            if os.path.exists(f): t = n.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(f, check_existing=True); n.links.new(t.outputs[0], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = .4
            else: c = n.nodes.new("ShaderNodeAttribute"); c.attribute_name = "Col"; n.links.new(c.outputs[0], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = .7
            me = bpy.data.meshes.new("m"); me.from_pydata(Z(V).tolist(), [], F.tolist()); me.materials.append(m); u = me.uv_layers.new(); U = acc(a["TEXCOORD_0"])[F.ravel()]; u.data.foreach_set("uv", np.c_[U[:, 0], 1 - U[:, 1]].astype("f4").ravel())
            if "COLOR_0" in a: c = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT"); c.data.foreach_set("color", acc(a["COLOR_0"]).astype("f4").ravel())
            me.polygons.foreach_set("use_smooth", np.ones(len(F), bool)); me.normals_split_custom_set_from_vertices(Z(N).tolist()); sc.collection.objects.link(bpy.data.objects.new("o", me)); pts.append(Z(V))
    return np.concatenate(pts)


def shoot(bpy, sc, pts, yaw, pitch, roll, zoom, name):
    cam = bpy.data.cameras.new("c"); cam.type = "ORTHO"; o = bpy.data.objects.new("c", cam); sc.collection.objects.link(o); sc.camera = o; c = (pts.min(0) + pts.max(0)) / 2; y, p = math.radians(yaw), math.radians(pitch); import mathutils
    o.rotation_euler = (math.pi / 2 - p, 0, y); R = o.rotation_euler.to_matrix() @ mathutils.Matrix.Rotation(math.radians(roll), 3, "Z"); o.rotation_euler = R.to_euler(); q = (pts - c) @ np.array(R); ex = q[:, :2]; mid = (ex.min(0) + ex.max(0)) / 2; cam.ortho_scale = (ex.max(0) - ex.min(0)).max() * 1.06 / zoom; cam.clip_end = 50
    o.location = mathutils.Vector(c) + R @ mathutils.Vector((mid[0], mid[1], 10)); sc.render.filepath = "/tmp/emblem.png"; bpy.ops.render.render(write_still=True); im = cv2.imread("/tmp/emblem.png", -1); save(name, im)


def save(name, im):
    im = cv2.resize(im, (S, S), interpolation=cv2.INTER_AREA).astype(np.float32); a = im[..., 3] / 255; d = cv2.dilate(a, np.ones((5, 5))); e = cv2.GaussianBlur(d, (0, 0), 1.6) * .85; o = a + e * (1 - a); im[..., :3] = im[..., :3] * (a / np.maximum(o, 1e-4))[..., None]; im[..., 3] = o * 255; os.makedirs(OUT, exist_ok=True); cv2.imwrite(OUT + name + ".png", np.clip(im, 0, 255).astype(np.uint8)); print(name)


def divine_slipper(): bpy, sc = scene(); j, a = load(P + "slipper.glb"); shoot(bpy, sc, put(bpy, sc, j, a), 0, 64, -24, 1.0, "divine_slipper")
def uncle_rage(): bpy, sc = scene(); j, a = load(P + "stool.glb"); shoot(bpy, sc, put(bpy, sc, j, a), 22, 24, 14, 1.0, "uncle_rage")
def beehive_blast():
    bpy, sc = scene(); f = bpy.data.lights.new("f", "SUN"); f.energy = 5; fo = bpy.data.objects.new("f", f); fo.rotation_euler = (math.radians(-68), 0, math.radians(12)); sc.collection.objects.link(fo); j, a = load(P + "rack.glb"); p = put(bpy, sc, j, a); k, b = load(P + "rocket.glb"); col = ((.72, .05, .04), (.90, .62, .10), (.80, .16, .10))
    pr = k["meshes"][0]["primitives"][0]["attributes"]; V, N, C, U = (b(pr[x]) for x in ("POSITION", "NORMAL", "COLOR_0", "TEXCOORD_0")); F = b(k["meshes"][0]["primitives"][0]["indices"]).reshape(-1, 3); vs, fs, cs, ns = [], [], [], []
    for r in range(12):
        for c in range(22): vs.append(V + np.array((-1.218 + c * .116, .585 + r * .172, -.13))); fs.append(F + len(V) * (r * 22 + c)); q = C.copy(); q[(U[:, 0] > .5) | (V[:, 2] < -.05), :3] = np.array(col[r % 3]) ** 2.2; cs.append(q); ns.append(N)
    me = bpy.data.meshes.new("r"); me.from_pydata(Z(np.concatenate(vs)).tolist(), [], np.concatenate(fs).tolist()); m = bpy.data.materials.new("r"); m.use_nodes = True; n = m.node_tree; t = n.nodes.new("ShaderNodeAttribute"); t.attribute_name = "Col"; n.links.new(t.outputs[0], n.nodes["Principled BSDF"].inputs["Base Color"]); me.materials.append(m); c = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT"); c.data.foreach_set("color", np.concatenate(cs).astype("f4").ravel()); sc.collection.objects.link(bpy.data.objects.new("r", me)); shoot(bpy, sc, p, 180, 6, 0, 1.0, "beehive_blast")


def draw(name, fn):
    import cairocffi as cairo
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, S * 2, S * 2); c = cairo.Context(s); c.scale(S / 50.0, S / 50.0); c.set_line_cap(cairo.LINE_CAP_ROUND); c.set_line_join(cairo.LINE_JOIN_ROUND); fn(c); s.flush(); im = np.frombuffer(s.get_data(), "u1").reshape(S * 2, S * 2, 4).astype(np.float32).copy(); a = im[..., 3:] / 255; im[..., :3] = np.where(a > 0, im[..., :3] / np.maximum(a, 1e-4), 0); save(name, im)
def tapioca(c):
    """A sealed cup of it, seen a little from above, a whirl where the drink is."""
    import cairocffi as cairo
    c.move_to(27, 30); c.line_to(34, 90); c.curve_to(36, 96, 64, 96, 66, 90); c.line_to(73, 30); c.close_path(); g = cairo.LinearGradient(26, 0, 74, 0); g.add_color_stop_rgb(0, .62, .40, .24); g.add_color_stop_rgb(.35, .88, .68, .48); g.add_color_stop_rgb(1, .58, .36, .20); c.set_source(g); c.fill_preserve(); c.save(); c.clip()
    c.set_source_rgba(.30, .12, .04, .85); c.set_line_width(4)
    for k in range(4): c.move_to(24, 44 + k * 11); c.curve_to(40, 54 + k * 11, 56, 34 + k * 11, 78, 46 + k * 11); c.stroke()
    g2 = np.random.default_rng(4)
    for k in range(17): x, y = 36 + (k * 7.3) % 29, 90 - (k // 5) * 6.0 - g2.uniform(0, 3); c.arc(x, y, 3.6, 0, 7); c.set_source_rgb(.07, .03, .02); c.fill(); c.arc(x - 1.1, y - 1.2, .9, 0, 7); c.set_source_rgba(1, .9, .8, .75); c.fill()
    c.restore(); c.save(); c.translate(50, 29); c.scale(1, .36)
    for r, col in ((25.5, (.94, .88, .78)), (22.5, (.86, .64, .44)), (17, (.50, .26, .11)), (13, (.86, .64, .44)), (8.5, (.32, .13, .05)), (5, (.03, .01, .01))): c.arc(0, 0, r, 0, 7); c.set_source_rgb(*col); c.fill()
    c.restore(); c.set_line_width(7.5); c.move_to(54, 28); c.line_to(66, 3); c.set_source_rgb(.93, .90, .86); c.stroke(); c.set_line_width(7.5); c.set_source_rgb(.80, .06, .05); c.set_line_cap(cairo.LINE_CAP_BUTT)
    for k in range(4): a = .06 + k * .25; c.move_to(54 + 12 * a, 28 - 25 * a); c.line_to(54 + 12 * (a + .12), 28 - 25 * (a + .12)); c.stroke()
# ---------------------------------------------------------------- the five that came with the virus
PARTS = os.environ.get("EMBLEM_PARTS", "/tmp/emblems/"); M = S * 2
def part(name, box=None, pad=.02):
    """A part as light (premultiplied, 0..1), cut to [box] (x0, y0, x1, y1 of the picture; else to what is there) and laid in a square of M."""
    im = cv2.imread(PARTS + name + ".png", -1).astype(np.float32) / 255; h, w = im.shape[:2]
    if box: x0, y0, x1, y1 = [int(v * w) for v in box]
    else: ys, xs = np.where(im[..., 3] > .05); x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    im = im[max(y0, 0):y1, max(x0, 0):x1]; im[..., :3] *= im[..., 3:]; k = M * (1 - 2 * pad) / max(im.shape[:2]); im = cv2.resize(im, None, fx=k, fy=k, interpolation=cv2.INTER_AREA if k < 1 else cv2.INTER_CUBIC); o = np.zeros((M, M, 4), np.float32); y, x = (M - im.shape[0]) // 2, (M - im.shape[1]) // 2; o[y:y + im.shape[0], x:x + im.shape[1]] = im; return np.clip(o, 0, 1)
def light(shape, colour, much=1.0): """A picture of light as something that lies on glass."""; a = np.clip(shape * much, 0, 1)[..., None]; return np.concatenate([a * np.array(colour[::-1], np.float32), a], 2).astype(np.float32)
def cell(n, size, turn=0.0): im = cv2.imread(P + "fx/sheet_glow.png", 0).astype(np.float32) / 255; c = im.shape[0] // 4; r, k = divmod(n, 4); t = cv2.getRotationMatrix2D((c / 2, c / 2), turn, size * M / c); t[:, 2] += M / 2 - c / 2; return cv2.warpAffine(im[r * c:(r + 1) * c, k * c:(k + 1) * c], t, (M, M))
def over(*layers):
    o = np.zeros((M, M, 4), np.float32)
    for l in layers: o = l + o * (1 - l[..., 3:])
    return o
def ship(name, im): x, y = field(); im = im * np.clip((1.10 - np.hypot(x, y)) / .10, 0, 1)[..., None].astype(np.float32); a = im[..., 3:]; im = np.dstack([np.where(a > 0, im[..., :3] / np.maximum(a, 1e-4), 0), a]); save(name, np.clip(im, 0, 1) * 255)
def field(): y, x = np.mgrid[0:M, 0:M] / (M / 2) - 1; return x, y
def bright(im, k): o = np.clip(im * k, 0, 1); return o
def tight(im, k): t = cv2.getRotationMatrix2D((M / 2, M / 2), 0, k); return cv2.warpAffine(im, t, (M, M))
def lure():
    x, y = field(); r = np.hypot(x + .10, y - .06); a = np.arctan2(y - .06, x + .10); w = np.zeros_like(r)
    for k in range(3): q = .52 + .17 * k; w = np.maximum(w, np.exp(-((r - q) / .034) ** 4) * np.clip((.62 - .05 * k - np.abs(a - .02)) / .10, 0, 1) * (1 - .18 * k))
    head = part("lure", (.12, .16, .92, .96)); m = np.float32([[1, 0, -M * .16], [0, 1, M * .03]]); ship("lure_scream", over(light(np.exp(-(np.hypot(x - .3, y) / .6) ** 2), (.45, .85, .20), .45), cv2.warpAffine(head, m, (M, M)), light(w, (.62, .98, .34))))
def sense():
    x, y = field(); r = np.hypot(x, y - .15); w = np.maximum(np.exp(-((r - .88) / .022) ** 2), np.exp(-((r - .70) / .014) ** 2) * .6) * (y < .55); ship("hive_sense", over(light(np.exp(-(r / .75) ** 2), (.75, .05, .03), .55), light(w, (1, .22, .16)), bright(part("sense", None, .02), 1.5)))
def shove():
    x, y = field(); r = np.hypot(x, y); ship("brute_shove", over(light(np.exp(-(r / .8) ** 2), (.55, .68, .85), .40), light(cell(14, 1.04, 12), (.86, .93, 1), 1.5), light(cell(4, 1.02), (.92, .96, 1), 1.0), tight(part("shove", (.12, .08, .88, .84), 0), .86)))
def puppet(): x, y = field(); ship("puppet", over(light(np.exp(-(np.hypot(x * 1.3, y) / .75) ** 2), (.45, .20, .85), .45), part("puppet", None, .01)))
def regen(): x, y = field(); ship("regenerate", over(light(np.exp(-(np.hypot(x * 1.2, y) / .72) ** 2), (.18, .75, .16), .62), light(cell(15, 1.5, 40), (.6, 1, .5), 1.4), part("regen", (.16, .02, .84, .70), 0)))


ALL = {"divine_slipper": divine_slipper, "uncle_rage": uncle_rage, "beehive_blast": beehive_blast, "tapioca_vortex": lambda: draw("tapioca_vortex", tapioca), "lure_scream": lure, "hive_sense": sense, "brute_shove": shove, "puppet": puppet, "regenerate": regen}
if __name__ == "__main__":
    for n in sys.argv[1:] or ALL: ALL[n]()
