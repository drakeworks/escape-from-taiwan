class_name CityStamps
extends RefCounted
## The rows of houses the wide city is made of (WP-208): each stands on its own piece of ground, x 0..length, its front on z 0 looking to +z, its
## back at -depth. tools/assets/city/build_stamps.gd builds each once, keeps it as a [CityStamp] and photographs it for the distance;
## [CityFabric] sets them out along Taipei's streets.
##   a*: an arcaded row on a wide road, 4 to 7 storeys, a shop in every bay
##   m*: an apartment block (華廈) of 8 to 13 storeys on an arcade
##   l*: walk-ups on a lane, 4 or 5 storeys, street doors, cages, a few shops
##   o*: offices and a department store of the new district
const ARCADE := 3.4
const GF := 4.35
const GF_LANE := 3.45
const ST := 3.05
const G := 0.15

## id -> [length, depth, seed, storeys or lots]. A lot: [width, storeys, kind].
const ROWS := {
	"a1": [31.0, 14.0, 11, [[5.2, 5, "closed"], [5.0, 5, "closed"], [5.6, 6, "gate"], [5.0, 4, "closed"], [10.2, 5, "closed"]]],
	"a2": [31.0, 14.0, 27, [[10.4, 7, "gate"], [5.0, 5, "closed"], [5.2, 5, "closed"], [5.4, 4, "closed"], [5.0, 6, "gate"]]],
	"a3": [31.0, 14.0, 39, [[5.2, 4, "closed"], [5.2, 4, "gate"], [10.0, 5, "closed"], [5.4, 7, "gate"], [5.2, 5, "closed"]]],
	"a4": [31.0, 14.0, 58, [[7.6, 5, "gate"], [7.8, 5, "closed"], [7.8, 5, "gate"], [7.8, 5, "closed"]]],
	"a5": [20.0, 14.0, 63, [[5.0, 5, "closed"], [9.6, 6, "gate"], [5.4, 5, "closed"]]],
	"a6": [12.0, 14.0, 74, [[6.2, 5, "gate"], [5.8, 4, "closed"]]],
	"m1": [31.0, 14.0, 83, [[31.0, 12, "gate"]]],
	"m2": [31.0, 14.0, 92, [[15.4, 9, "gate"], [15.6, 10, "gate"]]],
	"m3": [20.0, 14.0, 105, [[20.0, 13, "gate"]]],
	"l1": [31.0, 14.0, 118, [[10.2, 4, "gate"], [10.4, 4, "gate"], [10.4, 5, "gate"]]],
	"l2": [31.0, 14.0, 123, [[7.8, 5, "gate"], [7.6, 4, "closed"], [7.8, 5, "gate"], [7.8, 4, "gate"]]],
	"l3": [31.0, 14.0, 137, [[10.0, 5, "gate"], [5.2, 3, "closed"], [5.4, 4, "closed"], [10.4, 5, "gate"]]],
	"l4": [31.0, 14.0, 141, [[15.4, 4, "gate"], [15.6, 5, "gate"]]],
	"l5": [20.0, 14.0, 156, [[10.0, 5, "gate"], [10.0, 4, "gate"]]],
	"l6": [12.0, 14.0, 169, [[6.0, 4, "gate"], [6.0, 3, "closed"]]],
}
## id -> [length, depth, height, seed]
const TOWERS := {"o1": [44.0, 28.0, 46.0, 201], "o2": [58.0, 40.0, 38.0, 214], "o3": [36.0, 30.0, 74.0, 223], "o4": [31.0, 28.0, 30.0, 236]}


static func ids() -> Array:
	return ROWS.keys() + TOWERS.keys()


static func size_of(id: String) -> Vector2:
	var r : Array = ROWS[id] if ROWS.has(id) else TOWERS[id]
	return Vector2(r[0], r[1])


const SCOOTERS := [Color(0.75, 0.75, 0.74), Color(0.12, 0.12, 0.13), Color(0.50, 0.08, 0.07), Color(0.14, 0.24, 0.42), Color(0.45, 0.46, 0.47), Color(0.72, 0.60, 0.18), Color(0.20, 0.38, 0.34)]
const HEAD := 5.0             # what may stand on a roof (m): sheds, tanks


## The houses of a row: [x0, x1, height of its parapet].
static func lots(id: String) -> Array:
	if TOWERS.has(id):
		return [[0.0, float(TOWERS[id][0]), float(TOWERS[id][2]) + 1.1]]
	var out := []
	var x := 0.0
	for l : Array in ROWS[id][3]:
		out.append([x, x + float(l[0]), (GF_LANE if id.begins_with("l") else GF) + ST * (int(l[1]) - 1) + 0.9])
		x += float(l[0])
	return out


## The highest of them, and the lowest.
static func height_of(id: String) -> float:
	return lots(id).map(func(l: Array) -> float: return l[2]).max()


static func low_of(id: String) -> float:
	return lots(id).map(func(l: Array) -> float: return l[2]).min()


## How far its upper storeys stand out over the ground floor.
static func over_of(id: String) -> float:
	return 0.0 if TOWERS.has(id) else (0.95 if id.begins_with("l") else ARCADE)


## What of it is solid from afar: the houses' ground floors, the storeys above.
static func masses(id: String) -> Array[AABB]:
	var s := size_of(id)
	var over := over_of(id)
	var gf := GF_LANE if id.begins_with("l") else GF
	var out : Array[AABB] = []
	if over == 0.0:
		out.append(AABB(Vector3(0, 0, -s.y), Vector3(s.x, height_of(id), s.y)))
		return out
	out.append(AABB(Vector3(0, 0, -s.y), Vector3(s.x, gf, s.y - over)))
	for l : Array in lots(id):
		out.append(AABB(Vector3(l[0], gf, -s.y), Vector3(l[1] - l[0], l[2] - gf, s.y)))
	return out


## The arcade's pillars: [centre, size, basis].
static func pillars(id: String) -> Array:
	var out := []
	if over_of(id) < 1.0:
		return out
	for l : Array in lots(id):
		var w : float = l[1] - l[0]
		for x : float in [0.22, w - 0.22] + ([w * 0.5] if w > 8.0 else []):
			out.append([Vector3(l[0] + x, (G + GF) * 0.5, -0.22), Vector3(0.44, GF - G, 0.44), Basis.IDENTITY])
	return out


## Builds the row [param id]: {street, solid, cuts}: the kit with everything in it, what is solid, and how much of its lists belongs to the row itself
## and to its two gables ("a" at x 0, "b" at the far end), which a neighbour may hide.
static func make(id: String) -> Dictionary:
	var solid := MeshKit.new()
	var row : bool = ROWS.has(id)
	var r : Array = ROWS[id] if row else TOWERS[id]
	var street := StreetKit.new(solid, int(r[2] if row else r[3]))
	street.ground = G
	street.gf = GF_LANE if id.begins_with("l") else GF
	street.st = ST
	street.homes_lit = 0.012
	street.lit_share = 0.0
	street.glass_share = 0.10 if id.begins_with("l") else 0.32
	street.plates = "wx"
	var cuts := {}
	var vehicles := []
	if row:
		cuts = _row(street, id, r, vehicles)
	else:
		street.use_storeys()
		cuts = _tower(street, id, r)
	street.lights.clear()
	street.tubes.clear()
	return {"street": street, "solid": solid, "cuts": cuts, "vehicles": vehicles}


## How long the kit's lists are now.
static func _mark(street: StreetKit) -> Dictionary:
	var n := {"signs": street.signs.size(), "marks": street.marks.size()}
	for p : String in street.parts:
		n[p] = (street.parts[p] as Array).size()
	return n


static func _row(street: StreetKit, id: String, r: Array, vehicles: Array) -> Dictionary:
	street.use_storeys()
	street.walls.set_material("arcade", StreetKit.pavement())
	var lane := id.begins_with("l")
	var over := 0.95 if lane else ARCADE
	var x := 0.0
	var lots : Array = r[3]
	var depth : float = r[1]
	for i in lots.size():
		var l : Array = lots[i]
		var opt := {"kind": l[2], "over": over, "arcade": !lane, "fronts": 1, "rear": ["raw", "paint_white", "paint_cream", "raw", "tin_grey"][(i + int(r[2])) % 5], "clutter": 0.75 if lane else 0.35}
		if id.begins_with("m"):
			opt["old"] = 0.35
			opt["style"] = [8, 2, 11][int(id[1]) - 1]
		if !lane and l[2] == "closed" and street.rng.randf() < 0.85:
			opt["shop"] = street.next_sign("h")
		street.house(0, x, x + float(l[0]), -over, -depth, 1.0, l[1], opt)
		if !lane:   # the arcade's floor, each house's own tiles; scooters by the pillars
			street.walls.quad("arcade", Vector3(x, G + 0.012, -over), Vector3(x + float(l[0]), G + 0.012, -over), Vector3(x + float(l[0]), G + 0.012, 0.0), Vector3(x, G + 0.012, 0.0), Vector3.UP)
			if street.rng.randf() < 0.62:
				var many := mini(int((float(l[0]) - 1.6) / 0.74), street.rng.randi_range(2, 6))
				for k in many:
					if float(l[0]) > 8.0 and absf(0.9 + k * 0.74 - float(l[0]) * 0.5) < 0.6:
						continue
					vehicles.append(["scooter", SCOOTERS[street.rng.randi() % SCOOTERS.size()], Transform3D(Basis(Vector3.UP, PI + 0.42 + street.rng.randf_range(-0.08, 0.08)), Vector3(x + 0.95 + k * 0.74, G + 0.012, -0.95))])
		if !lane:   # shops along the arcade's back wall reach over the pavement line with their goods
			for k in int(l[0] / 5.0):
				if street.rng.randf() < 0.4:
					street.part(["crates", "pots_row", "clutter", "bags", "gas"][street.rng.randi() % 5], Transform3D(Basis.IDENTITY, Vector3(x + 1.6 + k * 4.0, G, -over + 0.36)), Color.WHITE, 0.4)
		x += float(l[0])
	var body := _mark(street)
	var cuts := {"body": body}
	for e in 2:
		var l : Array = lots[0] if e == 0 else lots[lots.size() - 1]
		var top : float = street.gf + ST * (int(l[1]) - 1)
		var banner := street.next_sign("banner") if street.rng.randf() < 0.4 else ""
		street.gable(StreetKit.along_z(-depth, -over - 1.05, 0.0 if e == 0 else float(r[0]), -1.0 if e == 0 else 1.0), depth - over - 1.05, top, banner)
		cuts["ab"[e]] = _mark(street)
	return cuts


#region The new district
static func _tower(street: StreetKit, id: String, r: Array) -> Dictionary:
	var w : float = r[0]
	var d : float = r[1]
	var h : float = r[2]
	var fronts := [[StreetKit.along_x(0.0, w, 0.0, 1.0), w], [StreetKit.along_z(-d, 0.0, w, 1.0), d], [StreetKit.along_x(0.0, w, -d, -1.0), w], [StreetKit.along_z(-d, 0.0, 0.0, -1.0), d]]
	match id:
		"o1":
			for f : Array in fronts:
				_ribbons(street, f[0], f[1], 6.2, h, 3.7, "panel_white", 1.05)
				_lobby(street, f[0], f[1], 6.2, "panel_grey")
		"o2":
			for f : Array in fronts:
				_store(street, f[0], f[1], h)
		"o3":
			for f : Array in fronts:
				_curtain(street, f[0], f[1], 7.0, h, "panel_grey")
				_lobby(street, f[0], f[1], 7.0, "panel_white")
		"o4":
			for f : Array in fronts:
				_ribbons(street, f[0], f[1], 4.9, h, 3.6, "sand_upright", 1.25)
				_lobby(street, f[0], f[1], 4.9, "brown_brick")
	street.solids.solid_box("concrete", Vector3(w * 0.5, (G + h) * 0.5, -d * 0.5), Vector3(w, h - G, d))
	# The roof: a gravelled slab, its parapet, cooling plant, tanks, the lift house.
	var up := Transform3D(Basis.IDENTITY, Vector3(0, 0, 0))
	street.walls.quad(street._m("raw"), Vector3(0, h, 0), Vector3(w, h, 0), Vector3(w, h, -d), Vector3(0, h, -d), Vector3.UP)
	for f : Array in fronts:
		street._box(f[0], "raw", Vector3(0, h, -0.25), Vector3(f[1], h + 1.1, 0.0))
	street._box(up, "raw", Vector3(w * 0.30, h, -d * 0.72), Vector3(w * 0.62, h + 3.4, -d * 0.36))
	for k in int(w / 14.0):
		street.part("roof_plant", Transform3D(Basis(Vector3.UP, PI * 0.5 * (k % 2)), Vector3(6.0 + k * 11.0, h, -d * 0.18)), Color.WHITE, 0.4)
	street.part("tank", Transform3D(Basis.IDENTITY, Vector3(w * 0.75, h, -d * 0.55)), Color.WHITE, 0.4)
	street.part("tank", Transform3D(Basis.IDENTITY, Vector3(w * 0.75 + 2.0, h, -d * 0.55)), Color.WHITE, 0.4)
	return {"body": _mark(street), "a": _mark(street), "b": _mark(street)}


## The ground floor of an office: tall glass between piers, a canopy over the doors.
static func _lobby(street: StreetKit, at: Transform3D, w: float, high: float, key: String) -> void:
	var n := maxi(roundi(w / 4.4), 2)
	for i in n:
		var a := w * i / n
		var b := w * (i + 1) / n
		street._pierced(at, key, a, b, G, high, 0.0, a + 0.35, b - 0.35, G, high - 0.8, 0.5)
		var shut := street.rng.randf() < 0.18
		street.part("glazing_door" if i == n / 2 else "glazing", StreetKit.at_wall(at, (a + b) * 0.5, G, -0.42) * Transform3D(Basis.from_scale(Vector3((b - a - 0.7) / 4.1, (high - 0.8 - G) / 7.0, 0.6)), Vector3.ZERO), Color.WHITE, 0.5 if shut else 0.3)
	street._box(at, "panel_teal" if key == "panel_white" else key, Vector3(w * (n / 2) / n - 1.2, high - 1.5, 0.0), Vector3(w * (n / 2 + 1) / n + 1.2, high - 1.2, 2.6))
	street._box(at, "raw", Vector3(0, high - 0.14, -0.02), Vector3(w, high + 0.06, 0.22))


## Storeys of ribbon windows between bands of cladding, sill [param sill] over each floor.
static func _ribbons(street: StreetKit, at: Transform3D, w: float, y0: float, y1: float, st: float, key: String, sill: float) -> void:
	var floors := int((y1 - y0) / st)
	var n := maxi(roundi(w / 3.4), 2)
	for f in floors:
		var a := y0 + (y1 - y0) * f / floors
		var b := y0 + (y1 - y0) * (f + 1) / floors
		var on := street.rng.randi() % n if street.rng.randf() < 0.2 else 99   # an office where the lights were left on: two or three windows of it
		for i in n:
			var x0 := w * i / n
			var x1 := w * (i + 1) / n
			street._pierced(at, key, x0, x1, a, b, 0.0, x0 + 0.18, x1 - 0.18, a + sill, b - 0.45, 0.22)
			var lit := i >= on and i < on + 3
			street.part("win_strip" if street.rng.randf() < 0.7 else "win_strip_b", StreetKit.at_wall(at, (x0 + x1) * 0.5, a + sill, -0.14) * Transform3D(Basis.from_scale(Vector3((x1 - x0 - 0.36) / 2.6, (b - a - sill - 0.45) / 1.58, 1.0)), Vector3.ZERO), Color(0.80, 0.91, 1.0) if lit else Color.WHITE, 4.4 if lit else 0.4)
		if f % 3 == 1:
			street.part("ac_split", StreetKit.at_wall(at, w * street.rng.randf_range(0.1, 0.9), a + 0.1, 0.0), Color.WHITE, 0.5)
	for i in range(0, n + 1, 3):
		var x := clampf(w * i / n, 0.3, w - 0.3)
		street._box(at, "raw" if key != "panel_white" else "panel_grey", Vector3(x - 0.22, y0, -0.02), Vector3(x + 0.22, y1 + 0.6, 0.30))


## A wall of glass: panes in thin frames, a dark band at each floor, some panes boarded or gone.
static func _curtain(street: StreetKit, at: Transform3D, w: float, y0: float, y1: float, key: String) -> void:
	street._face(at, "curtain", 0.0, w, y0, y1, -0.06)
	var n := maxi(roundi(w / 9.0), 1)
	for i in n + 1:
		var x := clampf(w * i / n, 0.35, w - 0.35)
		street._box(at, key, Vector3(x - 0.35, y0, -0.08), Vector3(x + 0.35, y1 + 0.8, 0.25))
	street._box(at, key, Vector3(0, y1 - 1.6, -0.08), Vector3(w, y1 + 0.02, 0.18))


## A department store: blank panels, a glass corner, great boards, banners down the front.
static func _store(street: StreetKit, at: Transform3D, w: float, h: float) -> void:
	_lobby(street, at, w, 6.6, "panel_grey")
	street._face(at, "panel_white", 0.0, w, 6.6, h, 0.0)
	street._box(at, "panel_grey", Vector3(w * 0.02, 8.4, 0.0), Vector3(w * 0.98, h - 6.0, 0.12))
	var high := h - 7.4 - 9.6
	for i in 3:   # the great boards, on frames before the panels
		street.sign_at(street.next_sign("bb"), StreetKit.at_wall(at, w * (0.18 + 0.27 * i), 9.4 + high * 0.5, 0.36), 0.30, minf(high / 11.0, w * 0.24 / 6.0))
	street._face(at, "curtain", w - w * 0.10, w - 0.3, 6.8, h - 1.0, 0.16)
	street._box(at, "raw", Vector3(0, h - 5.7, -0.02), Vector3(w, h - 5.5, 0.30))
	for x : float in [w * 0.18, w * 0.45, w * 0.72]:
		street.sign_at(street.next_sign("h"), StreetKit.at_wall(at, x, 7.55, 0.22), 0.16, 1.5)
	for i in int(w / 9.0):
		street.sign_at(street.next_sign("v"), StreetKit.at_wall(at, 3.0 + i * 9.0, 11.5, 0.9, PI * 0.5), 0.17, 1.6)
#endregion


#region What stands in the lanes
## 31 m of the pavement between two of the new district's buildings: hedges in stone beds, benches, a row of bicycles or scooters, a kiosk, flags.
static func _plaza(street: StreetKit, k: int, vehicles: Array) -> void:
	if k > 2:   # between the beds and the trees (WP-229): islands of benches round a planter, shared bicycles, parasols, what fled people dropped
		street.scatter(Rect2(0.5, -3.3, 30.0, 6.6), G, "plaza", 4, [], 1.0 + 0.4 * (k - 3), 0.35)
		street.lights.clear()
		street.tubes.clear()
		return
	for i in 3:
		var x := 5.5 + i * 10.0
		street._box(Transform3D.IDENTITY, "panel_grey", Vector3(x - 3.2, G, -1.4), Vector3(x + 3.2, G + 0.45, 1.4))
		for q in 5:
			street.part("hedge" if (q + i + k) % 4 else "bush", Transform3D(Basis(Vector3.UP, 0.1 * (q % 3 - 1)) * Basis.from_scale(Vector3(0.62, 0.62, 0.9)), Vector3(x - 2.4 + q * 1.2, G + 0.38, 0.3 * (q % 2) - 0.15)), Color.WHITE, 0.3)
		if (i + k) % 2 == 0:
			for s : float in [-1.0, 1.0]:
				street.part("park_bench", Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(x, G, s * 1.95)), Color.WHITE, 0.3)
	match k:
		0:
			for i in 7:
				street.part("bicycle", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.1 * sin(i * 2.0)), Vector3(8.6 + i * 0.55, G, 2.6)), Color.WHITE, 0.3)
		1:
			street.part("kiosk", Transform3D(Basis.IDENTITY, Vector3(20.6, G, -0.4)) * Transform3D(Basis.from_scale(Vector3(0.8, 1.0, 0.8)), Vector3.ZERO), Color.WHITE, 0.4)
			for i in 3:
				street.part("flag", Transform3D(Basis(Vector3.UP, 0.3), Vector3(9.4 + i * 1.6, G, -2.6)), Color.WHITE, 0.3)
		2:
			for i in 8:
				vehicles.append(["scooter", [Color(0.75, 0.75, 0.74), Color(0.12, 0.12, 0.13), Color(0.50, 0.08, 0.07), Color(0.14, 0.24, 0.42)][i % 4], Transform3D(Basis(Vector3.UP, 0.2), Vector3(18.0 + i * 0.8, G, 2.6))])
	for i in 4:
		street.part(["litter_bag", "litter_paper", "litter_box", "barricade", "litter_case", "cone"][street.rng.randi() % 6], Transform3D(Basis(Vector3.UP, street.rng.randf() * TAU), Vector3(street.rng.randf_range(1.0, 30.0), G, street.rng.randf_range(2.2, 3.4) * (1.0 if i % 2 else -1.0))), Color.WHITE, 0.4)
	street.lights.clear()
	street.tubes.clear()


const LANES := {"n1": 301, "n2": 314, "n3": 327, "n4": 339, "q1": 351, "q2": 364, "q3": 377, "q4": 392, "q5": 405, "q6": 419}


## What stands along 31 m of a lane 7 m wide (x 0..31, z -3.5..3.5; "q": of a pavement in the new district): poles and their wires, scooters, a car, pots, marks. {street, solid, vehicles:
## [[type or "scooter", colour, Transform3D]...]}.
static func lane(id: String) -> Dictionary:
	var solid := MeshKit.new()
	var street := StreetKit.new(solid, LANES[id])
	street.at_once = true
	street.ground = G - 0.01
	street.gf = GF_LANE
	street.st = ST
	street.use_storeys()
	var vehicles := []
	if id.begins_with("q"):
		_plaza(street, int(id[1]) - 1, vehicles)
		return {"street": street, "solid": solid, "vehicles": vehicles}
	var k : int = ["n1", "n2", "n3", "n4"].find(id)
	var feet := [Vector3(4.0 + k, G, -3.15), Vector3(19.0 + k, G, -3.15)]
	street.side_line(feet + [Vector3(35.0 + k, G, -3.15)], Vector3(0, 0, 1))
	(street.parts["pole_side"] as Array).pop_back()   # the next lane's own
	(street.parts["lamp"] as Array).pop_back()
	var y := G + 0.004
	for s : float in [-1.0, 1.0]:
		street.mark("", Vector3(15.5, y, s * 2.75), 0.0, Color(0.70, 0.10, 0.07) if (k + int(s)) % 3 == 0 else Color(0.80, 0.79, 0.74), Vector2(30.0, 0.10), 0.45)
	if k % 2 == 0:
		street.mark("慢", Vector3(24.0, y, 0.9), PI * 0.5)
	if k == 1:
		for i in 6:
			street.mark("moto", Vector3(8.0 + i * 1.0, y, 2.3), 0.0)
	var x := 7.0 + k * 1.3
	for i in [7, 5, 9, 4][k]:   # scooters, nose to the wall
		if street.rng.randf() < 0.85:
			vehicles.append(["scooter", SCOOTERS[street.rng.randi() % 7], Transform3D(Basis(Vector3.UP, street.rng.randf_range(-0.12, 0.12) + 0.25), Vector3(x, G, 2.55))])
		x += 0.78
	if k == 1:   # one fell and took its neighbour with it
		vehicles.append(["scooter", SCOOTERS[2], Transform3D(Basis(Vector3.UP, 1.2) * Basis(Vector3.BACK, 1.35), Vector3(16.8, G + 0.32, 1.9))])
	if k in [0, 2]:
		var car : Array = [["sedan", Color(0.52, 0.53, 0.54)], [], ["van", Color(0.74, 0.74, 0.72)]][k]
		vehicles.append([car[0], car[1], Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.03), Vector3(24.5, G, 2.35 if k == 0 else -1.9))])
	for i in 3:
		street.part(["litter_bag", "litter_paper", "litter_box", "bags", "litter_case", "cone"][street.rng.randi() % 6], Transform3D(Basis(Vector3.UP, street.rng.randf() * TAU), Vector3(street.rng.randf_range(1.0, 30.0), G, street.rng.randf_range(-1.6, 1.6))), Color.WHITE, 0.4)
	street.part("manhole", Transform3D(Basis.IDENTITY, Vector3(12.0 + k * 3.0, G + 0.002, 0.3)), Color.WHITE, 0.5)
	street.part("drain", Transform3D(Basis.IDENTITY, Vector3(6.0 + k * 5.0, G + 0.002, -2.4)), Color.WHITE, 0.5)
	if k == 3:
		street.part("mirror", Transform3D(Basis(Vector3.UP, 0.6), Vector3(29.6, G, 3.1)), Color.WHITE, 0.4)
	street.lights.clear()
	street.tubes.clear()
	return {"street": street, "solid": solid, "vehicles": vehicles}
#endregion
