class_name SongshanLeft
extends RefCounted
## WP-221: the airport's two emptiest places, filled with what they were for in the last days: the terminal's long hall, where people waited weeks for a seat and lived between
## the check-in islands; the apron, where the relief flights were unloaded. Ways of three metres stay free between everything, and before every door.

const G := SongshanRegion.G


static func build(r: SongshanRegion) -> void:
	_camp(r)
	_apron(r)


static func _p(r: SongshanRegion, what: String, at: Vector3, yaw := 0.0, own := Color.WHITE, old := 0.4, size := Vector3.ZERO) -> void:
	r.street.part(what, Transform3D(Basis(Vector3.UP, yaw), at), own, old)
	if size != Vector3.ZERO:
		r.furn.solid_box("wood_dark", at + Vector3(0, size.y * 0.5, 0), size, Basis(Vector3.UP, yaw))


## The hall's middle: a desk that gave out numbers, families' places of mats and cases with screens of cartons between, a line of washing between two columns, water in jugs.
static func _camp(r: SongshanRegion) -> void:
	var y := G + 0.1
	const CLOTH := [Color(0.62, 0.20, 0.18), Color(0.20, 0.32, 0.55), Color(0.75, 0.62, 0.30), Color(0.35, 0.48, 0.38), Color(0.70, 0.44, 0.52), Color(0.16, 0.28, 0.34)]
	# the numbers' desk, before the middle land door, with its barriers
	_p(r, "guard_desk", Vector3(-65.0, y, 15.0), 0.0, Color.WHITE, 0.2, Vector3(2.0, 1.1, 0.9))
	for k in 6:
		_p(r, "belt_hui" if false else "barricade", Vector3(-69.8 + k * 1.95, y, 18.6 + 0.12 * sin(k * 2.0)), 0.04 * sin(k * 3.0), Color.WHITE, 0.35)
	for x : float in [-68.8, -61.6]:
		r.furn.solid_box("wood_dark", Vector3(x, y + 0.5, 18.6), Vector3(3.6, 1.0, 0.35))
	r.street.part("noticeboard", Transform3D(Basis.IDENTITY, Vector3(-75.0 + 0.0, 1.7, 19.47)), Color.WHITE, 0.2)
	# the families' places: [x, z] of each, four rows of them in two blocks
	var n := 0
	for block : Vector2 in [Vector2(-79.0, 4.2), Vector2(-60.5, 4.2), Vector2(-33.5, 17.6), Vector2(-106.0, 17.4)]:
		for i in 3:
			for j in 2:
				var c := Vector3(block.x + i * 4.4, y, block.y + j * 4.6)
				var u := SongshanRegion._rand(c, 41)
				if u > 0.88:
					continue
				var turn := 0.12 * sin(n * 2.3)
				_p(r, ["bed_floor", "mattress", "cot", "bed_floor", "tent_dome", "bed_floor"][n % 6], c, turn + (PI * 0.5 if n % 3 == 1 else 0.0), CLOTH[n % 6], 0.35)
				if n % 6 == 4:
					r.furn.solid_box("wood_dark", c + Vector3(0, 0.6, 0), Vector3(2.0, 1.2, 1.7), Basis(Vector3.UP, turn))
				_p(r, ["litter_case", "suitcase_red", "bags_hang", "litter_case", "box_meals", "litter_bag"][n % 6] if n % 6 != 2 else "litter_case", c + Vector3(1.45, 0, 0.5 - u), u * 6.0, CLOTH[(n + 2) % 6], 0.35)
				if n % 2:
					_p(r, "blanket_fold", c + Vector3(-1.3, 0, 0.8), u * 3.0, CLOTH[(n + 4) % 6], 0.3)
				if n % 4 == 0:
					_p(r, "water_jugs", c + Vector3(1.5, 0, -1.2), u, Color.WHITE, 0.3)
				if n % 5 == 3:                                         # a wall of flattened cartons against the draught
					_p(r, "boxes_home", c + Vector3(0.0, 0, -1.9), 0.05, Color.WHITE, 0.4, Vector3(2.1, 0.75, 0.8))
				n += 1
	for k in 2:                                                         # washing between the columns
		r.street.part("wash_line", Transform3D(Basis.from_scale(Vector3(1.6, 1.1, 1.0)), Vector3(-74.8 + k * 3.6, 2.35, 9.0)), CLOTH[k], 0.3)
	_p(r, "camp_kitchen", Vector3(-52.0, y, 21.4), PI * 0.5, Color.WHITE, 0.4)
	_p(r, "water_barrel", Vector3(-56.6, y, 24.6), 0.0, Color.WHITE, 0.4, Vector3(0.7, 0.95, 0.7))
	_p(r, "water_barrel", Vector3(-55.7, y, 24.9), 0.7, Color.WHITE, 0.4, Vector3(0.7, 0.95, 0.7))
	_p(r, "stores_crew", Vector3(-54.4, y, 24.8), 0.3, Color.WHITE, 0.4)
	# more seats, pushed round into circles, and trolleys that never went back
	for v : Array in [[-104.0, 9.0, 0.6], [-101.6, 11.0, -0.9], [-55.0, 12.0, 1.4], [-24.0, 12.6, 0.3], [-14.0, 14.8, -0.5]]:
		_p(r, "seats", Vector3(v[0], y, v[1]), v[2], Color(0.13, 0.24, 0.46), -0.1, Vector3(2.5, 0.8, 0.6))
	for v : Array in [[-94.0, 21.6, 1.1], [-20.5, 23.6, 2.6]]:
		_p(r, "trolleys", Vector3(v[0], y, v[1]), v[2], Color.WHITE, 0.4)
		r.furn.solid_box("steel_brushed", Transform3D(Basis(Vector3.UP, v[2]), Vector3(v[0], y, v[1])) * Vector3(1.1, 0.45, 0.35), Vector3(3.0, 0.9, 1.1), Basis(Vector3.UP, v[2]))
	for k in 24:                                                        # the floor of a place where hundreds lived
		var at := Vector3(-134.0 + SongshanRegion._rand(Vector3(k, 11, 1), 43) * 138.0, y + 0.012, 3.0 + SongshanRegion._rand(Vector3(k, 12, 1), 43) * 21.0)
		r.street.part("litter_paper", Transform3D(Basis(Vector3.UP, k * 1.9), at), Color.WHITE, 0.5)
	for k in 9:
		var at := Vector3(-128.0 + SongshanRegion._rand(Vector3(k, 13, 1), 43) * 126.0, y + 0.012, 5.0 + SongshanRegion._rand(Vector3(k, 14, 1), 43) * 18.0)
		r.street.mark("splat" if k % 3 == 0 else "", at, k, Color(0.10, 0.045, 0.035) if k % 3 == 0 else Color(0.20, 0.19, 0.18), Vector2.ZERO if k % 3 == 0 else Vector2(1.6, 0.9), 0.55)


## The apron: the relief flights' pallets in rows under nets and tarpaulins, the fork-lift among them, the bus that brought the last ones out, a fuel bowser by the second
## airliner, a medical tent, the west end's containers.
static func _apron(r: SongshanRegion) -> void:
	for k in 15:
		var at := Vector3(-146.0 + (k % 3) * 3.4, G + 0.02, -38.0 + (k / 3) * 3.6)
		if k in [4, 11]:
			continue
		var what : String = ["cargo_tarp", "cases_pb", "pallet", "cargo_tarp", "crate_wood"][(k * 3) % 5]
		_p(r, what, at, 0.08 * sin(k * 2.0), Color(0.28, 0.30, 0.18) if k % 2 else Color(0.13, 0.22, 0.36), 0.45, Vector3(2.3, 2.0, 2.4) if what == "cargo_tarp" else Vector3(1.2, 1.0, 1.0))
	_p(r, "forklift", Vector3(-133.6, G + 0.02, -28.0), 2.4, Color.WHITE, 0.4, Vector3(2.4, 2.0, 1.2))
	VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, 1.35), Vector3(-70.0, G + 0.016, -36.0)), "bus")
	VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, 0.5), Vector3(-10.0, G + 0.016, -34.0)), "lorry", "", Color(0.80, 0.80, 0.77))
	VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, -0.2), Vector3(22.0, G + 0.016, -12.0)), "ambulance")
	_p(r, "bowser", Vector3(4.0, G + 0.02, -22.0), 0.3, Color.WHITE, 0.4)
	r.furn.solid_box("steel_brushed", Vector3(4.0, 1.3, -22.0), _span("bowser"), Basis(Vector3.UP, 0.3))
	for k in 2:                                                         # the medical tents, before the tower
		var at := Vector3(58.0 + k * 9.0, G + 0.02, -14.0)
		_p(r, "tent_army", at, 0.0, Color.WHITE, 0.4, Vector3(6.0, 2.2, 5.6))
	for k in 6:
		_p(r, "cot", Vector3(52.0 + k * 2.6, G + 0.02, -22.4 + 0.3 * sin(k * 2.0)), 0.06 * sin(k * 3.0), Color.WHITE, 0.4)
		r.furn.solid_box("wood_dark", Vector3(52.0 + k * 2.6, 0.25, -22.4), Vector3(0.8, 0.5, 1.9))
	_p(r, "genset", Vector3(78.0, G + 0.02, -15.0), 0.2, Color.WHITE, 0.4, Vector3(2.8, 1.9, 1.5))
	for k in 5:
		_p(r, "drum", Vector3(80.8 + (k % 2) * 0.7, G + 0.02, -16.0 + (k / 2) * 0.75), k, Color(0.20, 0.27, 0.16), 0.5)
	r.furn.solid_box("steel_brushed", Vector3(81.2, 0.5, -15.2), Vector3(1.4, 1.0, 2.2))
	for k in 8:
		_p(r, "cone", Vector3(34.0 + k * 6.0, G + 0.02, -44.6), k, Color.WHITE, 0.4)
	for k in 4:
		var at := Vector3(30.0 + k * 2.35, G, -30.0)
		_p(r, "barricade", at, 0.05 * sin(k * 2.0), Color.WHITE, 0.4)
	r.furn.solid_box("wood_dark", Vector3(33.5, 0.5, -30.0), Vector3(9.0, 1.0, 0.35))


## A part's own size, for its solid box.
static func _span(what: String) -> Vector3:
	var b := StreetKit.part_mesh(what).get_aabb()
	return b.size * Vector3(0.94, 0.96, 0.94)
