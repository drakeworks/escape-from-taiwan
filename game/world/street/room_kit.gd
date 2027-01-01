class_name RoomKit
extends RefCounted
## Fits out the rooms of a big building (a hospital, a laboratory: WP-208) with the street parts: furniture with something solid under it,
## outer walls tiled outside and painted inside with real windows in them, door frames and leaves, handrails, ceilings with their dead lights.

## The room each part takes on the floor (x, height, z), about its own middle.
const TAKES := {"nurse_counter": Vector3(2.5, 1.07, 0.72), "med_cart": Vector3(0.86, 1.0, 0.56), "wheelchair": Vector3(0.62, 0.9, 0.9), "gurney": Vector3(0.68, 0.92, 1.95), "bed_ward": Vector3(0.95, 0.75, 2.05),
	"xray_table": Vector3(0.85, 0.82, 2.3), "lab_bench": Vector3(5.0, 1.0, 1.4), "lab_counter": Vector3(3.0, 0.94, 0.8), "fume_hood": Vector3(1.6, 2.3, 0.9), "server_rack": Vector3(0.8, 2.0, 1.0),
	"control_desk": Vector3(1.4, 1.1, 0.6), "cases_pb": Vector3(1.2, 1.1, 1.0), "desk": Vector3(1.6, 0.76, 0.8), "sofa": Vector3(2.1, 0.7, 0.82), "bookcase": Vector3(1.5, 2.2, 0.4), "file_cabinets": Vector3(1.36, 1.36, 0.62),
	"meeting": Vector3(6.0, 0.76, 1.9), "roof_plant": Vector3(3.8, 2.3, 2.8), "seats": Vector3(2.5, 0.46, 0.5), "cot": Vector3(0.8, 0.45, 1.9), "counter_glass": Vector3(1.8, 1.0, 0.56), "shelf_drug": Vector3(1.22, 1.8, 0.38), "shelf_clinic": Vector3(1.22, 1.8, 0.38), "shelf_herb": Vector3(1.22, 1.8, 0.38), "shelf_tea": Vector3(1.22, 1.8, 0.38), "shelf_drink": Vector3(1.22, 1.8, 0.38), "shelf_incense": Vector3(1.22, 1.8, 0.38), "shelf_grocery": Vector3(1.22, 1.8, 0.38), "shelf_daily": Vector3(1.22, 1.8, 0.38), "shelf_fire": Vector3(1.22, 1.8, 0.38), "shelf_clothes": Vector3(1.22, 1.8, 0.38), "shelf_bowls": Vector3(1.22, 1.8, 0.38), "shelf_store": Vector3(1.22, 1.8, 0.38), "counter_drug": Vector3(1.8, 1.0, 0.56), "counter_tea": Vector3(1.8, 1.0, 0.56), "counter_shrine": Vector3(1.8, 1.0, 0.56), "counter_fire": Vector3(1.8, 1.0, 0.56), "counter_hard": Vector3(1.8, 1.0, 0.56), "counter_clothes": Vector3(1.8, 1.0, 0.56),
	"shelf_tools": Vector3(1.24, 1.9, 0.42), "tree_pot": Vector3(0.6, 0.7, 0.6), "vending": Vector3(1.0, 1.85, 0.8), "crates": Vector3(1.2, 0.85, 0.45), "table_set": Vector3(1.0, 0.74, 0.62), "body_bag": Vector3(0.55, 0.28, 1.85),
	"rack_bay": Vector3(2.7, 3.0, 1.0), "cabinet": Vector3(0.9, 1.36, 0.5)}

var street : StreetKit
var furn : MeshKit      # solid: what the furniture takes
var deco : MeshKit      # not solid
var frame_key := "frame_steel"   # what doorways are lined with

## Key, colour, roughness, metal.
const PLAIN := [["frame_steel", Color(0.46, 0.47, 0.46), 0.45, 0.3], ["rail_wood", Color(0.36, 0.22, 0.13), 0.55, 0.0], ["hole", Color(0.02, 0.02, 0.022), 1.0, 0.0], ["headwall", Color(0.60, 0.61, 0.58), 0.5, 0.0],
			["paper_sheet", Color(0.72, 0.71, 0.67), 0.9, 0.0]]


func _init(street_: StreetKit, furn_: MeshKit, deco_: MeshKit) -> void:
	street = street_
	furn = furn_
	deco = deco_
	for k : Array in PLAIN:
		var m := StreetKit.plain("room_" + k[0], k[1], k[2], k[3])
		deco.set_material(k[0], m)
		furn.set_material(k[0], m)


## Made ready on the main thread, before floors are built on another (StreetKit.plain).
static func prewarm() -> void:
	for k : Array in PLAIN:
		StreetKit.plain("room_" + k[0], k[1], k[2], k[3])


## Puts the part [param what] on the floor at [param at], turned by [param yaw], and what stops the player under it.
func put(what: String, at: Vector3, yaw := 0.0, own := Color.WHITE, old := 0.2, solid := true) -> void:
	var xf := Transform3D(Basis(Vector3.UP, yaw), at)
	street.part(what, xf, own, -absf(old))   # below 0: indoors (part.gdshader)
	if solid and TAKES.has(what):
		var t : Vector3 = TAKES[what]
		furn.solid_box("frame_steel", xf * Vector3(0, t.y * 0.5, 0), t, xf.basis)


## A wall with doorways ([a, b, height] from its start, as InteriorKit.wall), each with a steel frame; a fourth value hangs door leaves,
## folded back against the wall on that side of it (1: towards +x or +z, -1 the other), a fifth says at which end ("a", "b"; both when left out).
func wall(kit: MeshKit, key: String, a: Vector2, b: Vector2, y0: float, y1: float, t := 0.2, doors := []) -> void:
	InteriorKit.wall(kit, key, a, b, y0, y1, t, doors)
	var along := absf(b.x - a.x) > absf(b.y - a.y)
	var fixed := a.y if along else a.x
	var from := a.x if along else a.y
	var way := signf((b.x - a.x) if along else (b.y - a.y))
	for d : Array in doors:
		var p := from + float(d[0]) * way
		var q := from + float(d[1]) * way
		frame(along, fixed, minf(p, q), maxf(p, q), y0, float(d[2]), t)
		if d.size() > 3:
			leaves(along, fixed, minf(p, q), maxf(p, q), y0, t, float(d[3]), String(d[4]) if d.size() > 4 else "ab")


## A steel frame lining a doorway from [param a] to [param b] in a wall [param t] thick.
func frame(along: bool, fixed: float, a: float, b: float, y0: float, high: float, t: float) -> void:
	for s : Array in [[a + 0.02, y0 + high * 0.5, 0.04, high], [b - 0.02, y0 + high * 0.5, 0.04, high], [(a + b) * 0.5, y0 + high - 0.02, b - a - 0.08, 0.04]]:
		deco.box(frame_key, Vector3(s[0], s[1], fixed) if along else Vector3(fixed, s[1], s[0]), Vector3(s[2], s[3], t + 0.05) if along else Vector3(t + 0.05, s[3], s[2]))


func leaves(along: bool, fixed: float, a: float, b: float, y0: float, t: float, side: float, ends := "ab") -> void:
	for e in 2:
		if !ends.contains("ab"[e]):
			continue
		var s := a if e == 0 else b
		var yaw := (PI if e == 0 else 0.0) if along else (PI * 0.5 if e == 0 else -PI * 0.5)
		var off := fixed + side * (t * 0.5 + 0.09)
		street.part("leaf_ward", Transform3D(Basis(Vector3.UP, yaw), Vector3(s, y0, off) if along else Vector3(off, y0, s)), Color.WHITE, -0.3)


## An outer wall from [param s0] to [param s1] at [param fixed], looking out to [param out]: [param key] outside, [param inner] inside. [param holes]:
## [a, b, bottom, top] (sorted, apart); one that starts above the floor is a window with its frame and glass.
func outer_wall(kit: MeshKit, along: bool, fixed: float, s0: float, s1: float, y0: float, y1: float, out: float, holes: Array, key: String, inner: String, t := 0.3) -> void:
	var piece := func(a: float, b: float, lo: float, hi: float) -> void:
		if b - a < 0.01 or hi - lo < 0.01:
			return
		for l : Array in [[key, out * 0.04, t - 0.08], [inner, -out * (t * 0.5 - 0.04), 0.08]]:
			var f := fixed + float(l[1])
			kit.box(l[0], Vector3((a + b) * 0.5, (lo + hi) * 0.5, f) if along else Vector3(f, (lo + hi) * 0.5, (a + b) * 0.5), Vector3(b - a, hi - lo, l[2]) if along else Vector3(l[2], hi - lo, b - a))
	var x := s0
	for h : Array in holes:
		piece.call(x, h[0], y0, y1)
		piece.call(h[0], h[1], y0, h[2])
		piece.call(h[0], h[1], h[3], y1)
		if h[2] > y0 + 0.3:
			var c : float = (h[0] + h[1]) * 0.5
			var yaw := (0.0 if out > 0.0 else PI) if along else out * PI * 0.5
			var at := Vector3(c, h[2], fixed) if along else Vector3(fixed, h[2], c)
			street.part("win_frame", Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3((h[1] - h[0]) / 2.0, (h[3] - h[2]) / 1.6, 1.0)), at), Color.WHITE, 0.4)
			var mid := Vector3(0, (h[3] - h[2]) * 0.5, 0)
			furn.box("glass_clear", at + mid, Vector3(h[1] - h[0] - 0.06, h[3] - h[2] - 0.06, 0.016) if along else Vector3(0.016, h[3] - h[2] - 0.06, h[1] - h[0] - 0.06))
		x = h[1]
	piece.call(x, s1, y0, y1)


## A handrail and a bumper along a corridor's wall ([param a] to [param b] along it, [param face] its surface), left out at [param gaps] (Vector2).
func handrail(along: bool, a: float, b: float, face: float, out: float, y0: float, gaps := []) -> void:
	var x := a
	var cuts := gaps.duplicate()
	cuts.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
	cuts.append(Vector2(b, b))
	for g : Vector2 in cuts:
		var end := minf(g.x, b)
		if end - x > 0.5:
			var c := (x + end) * 0.5
			for r : Array in [["rail_wood", 0.86, 0.10, 0.05, 0.075], ["frame_steel", 0.30, 0.14, 0.02, 0.012]]:
				deco.box(r[0], Vector3(c, y0 + r[1], face + out * r[4]) if along else Vector3(face + out * r[4], y0 + r[1], c), Vector3(end - x - 0.1, r[2], r[3]) if along else Vector3(r[3], r[2], end - x - 0.1))
			var n := maxi(int((end - x) / 1.6), 1)
			for k in n:
				var s := x + (end - x) * (k + 0.5) / n
				deco.box("frame_steel", Vector3(s, y0 + 0.83, face + out * 0.03) if along else Vector3(face + out * 0.03, y0 + 0.83, s), Vector3(0.03, 0.03, 0.06) if along else Vector3(0.06, 0.03, 0.03))
		x = maxf(x, g.y)


## A hung ceiling over [param r] (x, z) at [param y]: [param key]'s tiles, dead lights in rows [param step] apart; some tiles have come down.
func ceiling(r: Rect2, y: float, key := "ceiling_tile", step := Vector2(3.6, 3.0), fallen := 0.06) -> void:
	deco.box(key, Vector3(r.get_center().x, y + 0.01, r.get_center().y), Vector3(r.size.x, 0.02, r.size.y))
	var nx := maxi(roundi(r.size.x / step.x), 1)
	var nz := maxi(roundi(r.size.y / step.y), 1)
	for i in nx:
		for k in nz:
			var p := Vector3(r.position.x + r.size.x * (i + 0.5) / nx, y, r.position.y + r.size.y * (k + 0.5) / nz)
			var roll := street.rng.randf()
			if roll < 0.10:   # hanging by one end
				street.part("troffer", Transform3D(Basis(Vector3.UP, street.rng.randf_range(-0.3, 0.3)) * Basis(Vector3.BACK, 0.42), p + Vector3(0, -0.27, 0)), Color.WHITE, -0.4)
				deco.box("hole", p + Vector3(0, -0.004, 0), Vector3(1.2, 0.008, 0.6))
			else:
				street.part("troffer", Transform3D(Basis.IDENTITY, p), Color.WHITE, -0.3)
			if street.rng.randf() < fallen * 4.0:
				var q := p + Vector3(1.2 if street.rng.randf() < 0.5 else -1.2, 0, 0.6 * (street.rng.randi() % 3 - 1))
				if r.grow(-0.7).has_point(Vector2(q.x, q.z)):
					deco.box("hole", q + Vector3(0, -0.004, 0), Vector3(0.6, 0.008, 0.6))


## A room's board hung from the ceiling on two rods, or on the wall when [param rods] is 0.
func board(id: String, at: Vector3, n: Vector3, width: float, rods := 0.0, back := true) -> void:
	var size := StreetKit.sign_size(id)
	var k := width / size.x
	var yaw := atan2(n.x, n.z)
	street.sign_at(id, Transform3D(Basis(Vector3.UP, yaw), at + n * 0.03), 0.05, k)
	if rods > 0.0:
		var side := Vector3(n.z, 0, -n.x)
		for s : float in [-0.36, 0.36]:
			deco.box("frame_steel", at + side * width * s + Vector3(0, size.y * k * 0.5 + rods * 0.5, 0), Vector3(0.02, rods, 0.02))
		if back:
			street.sign_at(id, Transform3D(Basis(Vector3.UP, yaw + PI), at - n * 0.03), 0.05, k)


## Papers over the floor of [param r].
func papers(r: Rect2, y: float, n: int) -> void:
	for i in n:
		var p := Vector2(street.rng.randf_range(r.position.x, r.end.x), street.rng.randf_range(r.position.y, r.end.y))
		deco.box("paper_sheet", Vector3(p.x, y + 0.004 + 0.0006 * (i % 5), p.y), Vector3(0.21, 0.002, 0.30), Basis(Vector3.UP, street.rng.randf() * TAU))


## What fills a big room of each kind (WP-229): along the walls what stands high and what stands low (under windows), what hangs on them, what stands in rows in the middle,
## what lies about.
const FILLS := {
	"ward": {"tall": ["shelf_clinic", "s_locker"], "low": ["med_cart", "wheelchair", "seats", "oxygen_bottle", "iv_stand", "gurney"], "hung": ["noticeboard", "calendar", "pictures"], "middle": [], "about": ["litter_paper", "bag_old"]},
	"treatment": {"tall": ["shelf_clinic", "shelf_clinic", "s_locker"], "low": ["lab_counter", "med_cart", "oxygen_bottle", "iv_stand", "gurney", "basin"], "hung": ["calendar", "noticeboard", "whiteboard"], "middle": ["gurney"], "about": ["litter_paper"]},
	"pharmacy": {"tall": ["shelf_drug", "shelf_clinic", "shelf_drug", "shelf_store"], "low": ["lab_counter", "boxes_home", "crates", "cases_pb"], "hung": ["calendar", "noticeboard"], "middle": ["shelf_drug"], "about": ["litter_paper", "litter_box"]},
	"security": {"tall": ["s_locker", "file_cabinets", "bookcase"], "low": ["desk", "office_copier", "tool_chest", "seats"], "hung": ["whiteboard", "noticeboard", "calendar"], "middle": [], "about": ["litter_paper"]},
	"utility": {"tall": ["shelf_store", "shelf_daily", "shelf_store", "s_locker"], "low": ["washer", "crates", "water_jugs", "boxes_home", "basin", "drum"], "hung": ["calendar"], "middle": ["cases_pb"], "about": ["litter_box", "litter_bag"]},
	"records": {"tall": ["bookcase", "file_cabinets", "bookcase"], "low": ["file_cabinets", "boxes_home", "office_copier", "desk"], "hung": ["noticeboard", "calendar"], "middle": ["bookcase"], "about": ["litter_paper", "litter_box"]},
	"staff": {"tall": ["s_locker", "s_locker", "vending"], "low": ["office_cooler", "sofa", "boxes_home", "st_magazines"], "hung": ["calendar", "pictures", "noticeboard"], "middle": ["table_set"], "about": ["litter_paper", "bag_old"]},
	"lobby": {"tall": ["vending", "vending", "st_magazines"], "low": ["office_plant", "seats", "office_cooler", "wheelchair", "lobby_sofa"], "hung": ["noticeboard", "pictures", "mrt_ad_clinic"], "middle": ["seats"], "about": ["litter_paper", "bag_old", "litter_bag"]},
	"meeting": {"tall": ["bookcase", "office_plant"], "low": ["office_cooler", "office_copier", "seats", "office_plant", "sofa"], "hung": ["whiteboard", "pictures", "noticeboard"], "middle": ["meeting"], "about": ["litter_paper"]},
	"office": {"tall": ["bookcase", "file_cabinets", "office_plant"], "low": ["office_copier", "office_cooler", "file_cabinets", "seats"], "hung": ["whiteboard", "noticeboard", "calendar", "pictures"], "middle": ["office_station"], "about": ["litter_paper", "litter_box"]},
	"lab": {"tall": ["shelf_clinic", "server_rack", "s_locker"], "low": ["lab_counter", "med_cart", "oxygen_bottle"], "hung": ["whiteboard", "calendar", "noticeboard"], "middle": ["lab_bench"], "about": ["litter_paper"]},
	"boss": {"tall": ["bookcase", "bookcase", "office_plant"], "low": ["office_plant", "sofa", "office_cooler", "office_plant"], "hung": ["pictures", "pictures", "calendar"], "middle": [], "about": ["litter_paper"]},
	"isolation": {"tall": ["shelf_clinic", "s_locker"], "low": ["med_cart", "oxygen_bottle", "iv_stand", "lab_counter", "wheelchair"], "hung": ["whiteboard", "calendar"], "middle": ["gurney", "gurney", "med_cart"], "about": ["litter_paper"]},
	"garage": {"tall": ["shelf_tools", "shelf_store", "s_locker", "shelf_store"], "low": ["workbench_home", "tyres", "drum", "tool_chest", "crates", "jerrycans", "tyres", "pallet"], "hung": ["calendar", "noticeboard"], "middle": [], "about": ["litter_paper", "litter_paper", "litter_box"]},
	"cold": {"tall": ["shelf_clinic", "server_rack", "shelf_clinic"], "low": ["cases_pb", "crates", "med_cart"], "hung": ["calendar"], "middle": ["cases_pb"], "about": ["litter_box"]},
	"packing": {"tall": ["rack_bay", "shelf_store", "rack_bay"], "low": ["cases_pb", "crates", "pallet", "tool_chest", "desk"], "hung": ["whiteboard", "calendar"], "middle": ["cases_pb", "pallet"], "about": ["litter_box", "litter_paper"]},
}
const HANGS := {"noticeboard": 1.55, "whiteboard": 1.10, "calendar": 1.65, "pictures": 1.70, "mrt_ad_clinic": 1.15}


## The ground a part takes, about its origin when it is not turned.
static func _foot(what: String) -> AABB:
	return StreetKit.part_mesh(what).get_aabb()


static func _flat(b: AABB, xf: Transform3D) -> Rect2:
	var q := xf * b
	return Rect2(q.position.x, q.position.z, q.size.x, q.size.z)


## Fills the room [param r] (x, z; its inner faces) on the floor [param y] with what its [param kind] needs, along its walls first, then in rows, round everything that stands there
## already. [param keep] (Vector3: x, z, how far round) stays free: doors, what one searches, where somebody comes from; [param windows]: the sides ("nswe") with windows,
## where only low things stand; [param open]: sides without a wall. Returns how many it put.
func fill_room(r: Rect2, y: float, kind: String, keep := [], windows := "", open := "", share := 0.8) -> int:
	var f : Dictionary = FILLS[kind]
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(Vector3(r.position.x, r.position.y, y))
	var there := street.taken(r, y)
	var free := func(q: Rect2, gap: float) -> bool:
		if !r.grow(0.01).encloses(q):
			return false
		if there.any(func(t: Rect2) -> bool: return t.grow(gap).intersects(q)):
			return false
		return !keep.any(func(k: Vector3) -> bool: return q.grow(k.z).has_point(Vector2(k.x, k.y)))
	var put_ := func(what: String, xf: Transform3D, old: float) -> void:
		var b := _foot(what)
		street.part(what, xf, Color(0.16, 0.34, 0.42) if what == "seats" else Color.WHITE, -old)
		there.append(_flat(b, xf))
		if b.end.y > 0.35:
			var wide := 0.42 if what in StreetKit.LEAFY else 0.94        # one brushes past leaves, not past a pot
			furn.solid_box("frame_steel", xf * b.get_center(), b.size * Vector3(wide, 1.0, wide), xf.basis)
	var n := 0
	var high := {}                       # side -> stretches along it where something tall stands
	for s in "nswe":
		if open.contains(s):
			continue
		var along := s in "ns"
		var from := r.position.x if along else r.position.y
		var to := r.end.x if along else r.end.y
		var yaw : float = {"n": 0.0, "s": PI, "w": PI * 0.5, "e": -PI * 0.5}[s]
		var low := windows.contains(s)
		high[s] = []
		var x := from + dice.randf_range(0.15, 0.9)
		while x < to - 0.4:
			var tall := !low and dice.randf() < 0.62
			var list : Array = f["tall" if tall else "low"]
			var what : String = list[dice.randi() % list.size()]
			var b := _foot(what)
			var run := dice.randi_range(1, 3) if what.begins_with("shelf") or what in ["s_locker", "file_cabinets", "bookcase", "rack_bay", "seats", "washer"] else 1
			if dice.randf() > share:
				x += dice.randf_range(0.8, 2.2)
				continue
			var placed := false
			for k in run:
				var a := x + b.size.x * 0.5
				if a + b.size.x * 0.5 > to - 0.05:
					break
				var back := -b.position.z + 0.035
				var side := -(b.position.x + b.size.x * 0.5)
				var o := {"n": Vector3(a + side, y, r.position.y + back), "s": Vector3(a - side, y, r.end.y - back), "w": Vector3(r.position.x + back, y, a - side), "e": Vector3(r.end.x - back, y, a + side)}[s] as Vector3
				var turn := dice.randf_range(-0.05, 0.05) if !tall and b.size.x < 1.4 else 0.0
				var xf := Transform3D(Basis(Vector3.UP, yaw), o)
				var q := _flat(b, xf)
				var way := q                   # one can walk past before it
				match s:
					"n": way.size.y += 0.75
					"s": way = Rect2(q.position.x, q.position.y - 0.75, q.size.x, q.size.y + 0.75)
					"w": way.size.x += 0.75
					"e": way = Rect2(q.position.x - 0.75, q.position.y, q.size.x + 0.75, q.size.y)
				if !free.call(q.grow(-0.02), 0.03) or !free.call(way.grow(-0.04), 0.0):
					break
				if turn != 0.0:
					xf.basis = Basis(Vector3.UP, yaw + turn)
				put_.call(what, xf, dice.randf_range(0.15, 0.4))
				if b.end.y > 1.25:
					high[s].append(Vector2(a - b.size.x * 0.5, a + b.size.x * 0.5))
				placed = true
				n += 1
				x += b.size.x + 0.02
			x += dice.randf_range(0.12, 1.1) if placed else 0.35
		if low:
			continue
		x = from + dice.randf_range(0.8, 2.0)
		while x < to - 0.8:                 # what hangs on the wall, where nothing tall hides it
			var h : String = f["hung"][dice.randi() % (f["hung"] as Array).size()]
			var w := _foot(h).size.x * 0.5 + 0.1
			var hidden : bool = (high[s] as Array).any(func(v: Vector2) -> bool: return x + w > v.x and x - w < v.y)
			var o := {"n": Vector3(x, 0, r.position.y + 0.03), "s": Vector3(x, 0, r.end.y - 0.03), "w": Vector3(r.position.x + 0.03, 0, x), "e": Vector3(r.end.x - 0.03, 0, x)}[s] as Vector3
			var door := keep.any(func(k: Vector3) -> bool: return Vector2(o.x, o.z).distance_to(Vector2(k.x, k.y)) < w + 0.9)
			if !hidden and !door and x + w < to and x - w > from:
				street.part(h, Transform3D(Basis(Vector3.UP, yaw), o + Vector3(0, y + float(HANGS[h]), 0)), Color.WHITE, -0.25)
			x += dice.randf_range(2.6, 5.0)
	var rows : Array = f["middle"]
	if !rows.is_empty() and minf(r.size.x, r.size.y) > 5.0:
		var what : String = rows[0]
		var b := _foot(what)
		var twice := what.begins_with("shelf") or what == "bookcase"       # stand back to back
		var step := Vector2(b.size.x + (0.03 if twice else 1.1), b.size.z * (2.0 if twice else 1.0) + 1.5)
		var z := r.position.y + maxf(2.3, 1.75 + b.size.z * 0.5)
		while z < r.end.y - maxf(2.2, 1.5 + b.size.z * 0.5):
			var x := r.position.x + 2.05 + dice.randf_range(0.0, 0.4)       # one gets round both ends of a row, past what stands along the walls
			while x + b.size.x < r.end.x - 1.95:
				var id : String = rows[dice.randi() % rows.size()]
				if dice.randf() < share * (0.95 if twice else 0.7):
					for back : int in ([0, 1] if twice else [0]):
						var xf := Transform3D(Basis(Vector3.UP, PI * back + (0.0 if twice else dice.randf_range(-0.12, 0.12))), Vector3(x + b.size.x * 0.5, y, z + (b.size.z * (0.52 if back == 0 else -0.52) if twice else 0.0)))
						if free.call(_flat(_foot(id), xf), 0.02 if twice else 0.85) if !twice else (free.call(_flat(_foot(id), xf).grow_individual(0.0, 0.0 if back == 0 else 0.8, 0.0, 0.8 if back == 0 else 0.0), 0.0)):
							put_.call(id, xf, dice.randf_range(0.15, 0.4))
							n += 1
				x += step.x
			z += step.y
	for k in int(r.get_area() / 14.0):
		var a := Vector2(dice.randf_range(r.position.x + 0.8, r.end.x - 0.8), dice.randf_range(r.position.y + 0.8, r.end.y - 0.8))
		var what : String = f["about"][dice.randi() % (f["about"] as Array).size()]
		var foot := _foot(what)
		var half := maxf(foot.size.x, foot.size.z) * 0.5
		if there.any(func(t: Rect2) -> bool: return t.grow(maxf(half + 0.04, 0.3)).has_point(a)) or (foot.end.y > 0.2 and keep.any(func(k: Vector3) -> bool: return a.distance_to(Vector2(k.x, k.y)) < k.z + half)):
			continue
		street.part(what, Transform3D(Basis(Vector3.UP, dice.randf() * TAU), Vector3(a.x, y + 0.004, a.y)), Color(0.30, 0.26, 0.22), -0.3)
		if foot.end.y > 0.2:
			there.append(Rect2(a - Vector2(half, half), Vector2(half, half) * 2.0))
	return n
