class_name LandingBacks
extends RefCounted
## WP-221: what lies behind the two rows of houses at the foot of the Fuhe Bridge. It was one sheet of paving from their back walls to the hoardings. Now each side has its back lane, the
## yards the ground floors have taken for themselves, and beyond the lane its lots: a neighbourhood park, vegetable beds, a car park, a builder's yard, a recycling yard.
## [method build] is called once with the region; z grows away from Yonghe Road on both sides ([param s] 1 south of it, -1 north).

const LANE := Vector2(37.0, 42.0)          # the back lane, |z|
const EDGE := 69.4
const X := {1.0: Vector2(-73.6, 36.0), -1.0: Vector2(-140.0, 36.0)}      # its ends: Yonghe High's wall closes the south side's west half (YongheHigh.SITE)


static func _p(r: Node3D, what: String, at: Vector3, yaw := 0.0, own := Color.WHITE, old := 0.5, size := Vector3.ZERO, off := Vector3.ZERO) -> void:
	r.street.part(what, Transform3D(Basis(Vector3.UP, yaw), at), own, old)
	if size != Vector3.ZERO:
		var b := Basis(Vector3.UP, yaw)
		r.furn.solid_box("concrete", at + b * (off + Vector3(0, size.y * 0.5, 0)), size, b)


static func _rand(a: float, b: float, salt: int) -> float:
	return float(hash(Vector3i(roundi(a * 10.0), roundi(b * 10.0), salt)) % 10007) / 10007.0


static func build(r: Node3D, north: Array, south: Array) -> void:
	r.deco.set_material("yard", StreetKit.slabs(Color(0.42, 0.415, 0.40), Vector2(3.2, 3.6), 0.35))
	r.deco.set_material("gravel", SurfaceTextures.standard("Gravel022", 2.2, Color(0.62, 0.60, 0.56)) if SurfaceTextures.tex("Gravel022", "Color") else StreetKit.slabs(Color(0.36, 0.35, 0.33), Vector2(40, 40), 0.2))
	for side : Array in [[1.0, north], [-1.0, south]]:
		var s : float = side[0]
		_lane(r, s)
		for b : Array in side[1]:
			_yards(r, s, b)
		_lots(r, s)


## The lane, its poles and wires, its drains, what is parked along it.
static func _lane(r: Node3D, s: float) -> void:
	var ends : Vector2 = X[s]
	var mid := (ends.x + ends.y) * 0.5
	var long := ends.y - ends.x
	var zc := s * (LANE.x + LANE.y) * 0.5
	r.deco.box("asphalt", Vector3(mid, 0.008, zc), Vector3(long, 0.016, LANE.y - LANE.x))
	r.street.road(Rect2(ends.x, minf(s * LANE.x, s * LANE.y), long, LANE.y - LANE.x), 0.02, false, 0.85)
	var feet := []
	for k in 8:
		if -132.0 + k * 22.0 > ends.x + 2.0:
			feet.append(Vector3(-132.0 + k * 22.0, 0.0, s * (LANE.y + 0.35)))
	r.street.side_line(feet, Vector3(0, 0, -s), true, 5.5)
	for f : Vector3 in feet:
		r.furn.solid_box("concrete", f + Vector3(0, 2.0, 0), Vector3(0.36, 4.0, 0.36))
	r.deco.box("yard", Vector3(-52.0, 0.005, s * (36.2 + 27.0) * 0.5), Vector3(176.0, 0.010, 36.2 - 27.0))


## Behind each house: the ground floor's lean-to of tin, washing, water, gas, plants; scooters by the back doors.
static func _yards(r: Node3D, s: float, b: Array) -> void:
	var back := s * (12.0 + float(b[2]))                         # the back wall's line
	var out := 0.0 if s > 0.0 else PI                            # parts look out of the wall
	var w : float = float(b[1]) - float(b[0])
	var n := 3
	for i in n:
		var x0 : float = float(b[0]) + w * i / n
		var u := _rand(x0, back, 3)
		var tin : Color = StreetKit.TIN[int(u * 97.0) % StreetKit.TIN.size()]
		var ww := w / n
		var at := func(x: float, z: float, y := 0.0) -> Vector3: return Vector3(x0 + x, y, back + s * z)
		if u < 0.62 and absf(back) + 3.0 < 35.6:         # a lean-to: posts, a roof, the kitchen's things under it
			r.street.walls.box(r.street._m("tin_green" if int(u * 50.0) % 2 else "tin_grey"), at.call(ww * 0.5, 1.45, 2.52), Vector3(ww - 0.5, 0.05, 3.0), Basis(Vector3.RIGHT, s * 0.10))
			for x : float in [0.45, ww - 0.45]:
				r.deco.box("steel_brushed", at.call(x, 2.75, 1.2), Vector3(0.07, 2.4, 0.07))
			_p(r, "washer", at.call(1.1, 0.45), out, Color.WHITE, 0.5, Vector3(0.75, 1.0, 0.8))
			_p(r, "gas", at.call(2.1, 0.35), out, Color.WHITE, 0.5)
			_p(r, "basin", at.call(3.0, 0.06), out, Color.WHITE, 0.6)
			_p(r, "crates", at.call(ww - 1.6, 0.5), out + 0.1, Color(0.16, 0.34, 0.60), 0.5, Vector3(1.2, 0.85, 0.45))
			r.street.part("laundry", Transform3D(Basis(Vector3.UP, out), at.call(ww * 0.55, 2.7, 2.2)), StreetKit.CLOTH[int(u * 31.0) % 5], 0.2)
		else:
			_p(r, "pots_row", at.call(ww * 0.4, 0.45), out, Color.WHITE, 0.4, Vector3(2.2, 0.6, 0.55))
			_p(r, "water_barrel", at.call(ww * 0.4 + 1.7, 0.5), u * 6.0, Color(0.10, 0.26, 0.50), 0.5, Vector3(0.62, 0.95, 0.62))
			_p(r, "bicycle", at.call(ww - 1.4, 0.55), out + 0.15, StreetKit.CLOTH[int(u * 13.0) % 5], 0.6)
			r.street.part("wash_line", Transform3D(Basis(Vector3.UP, out) * Basis.from_scale(Vector3(1.4, 1, 1)), at.call(ww * 0.5, 1.4, 2.1)), StreetKit.CLOTH[int(u * 57.0) % 5], 0.2)
		for f in 5:                                              # down-pipes and air conditioners up the bare wall
			var y := f * 3.0
			if y + 3.0 < float(b[3]):
				r.street.part("pipe", Transform3D(Basis(Vector3.UP, out), at.call(0.25, 0.0, y)), StreetKit.PVC[i % 4], 0.6)
		_p(r, "clutter", at.call(ww * 0.75, 2.6), out + u, Color.WHITE, 0.6)


## The lots beyond the lane, west to east.
static func _lots(r: Node3D, s: float) -> void:
	var z0 := LANE.y + 0.8
	if s > 0.0:
		_park(r, s, -73.0, -30.0, z0)
		_builders(r, s, -28.0, 2.0, z0)
		_car_park(r, s, 4.0, 35.0, z0)
	else:
		_builders(r, s, -139.0, -112.0, z0)
		_recycling(r, s, -110.0, -80.0, z0)
		_car_park(r, s, -78.0, -40.0, z0)
		_gardens(r, s, -38.0, -12.0, z0)
		_park(r, s, -10.0, 35.0, z0)


static func _wall(r: Node3D, x: float, s: float, z0: float, high := 1.1) -> void:
	r.furn.solid_box("concrete", Vector3(x, high * 0.5, s * (z0 + EDGE) * 0.5), Vector3(0.18, high, EDGE - z0))
	r.street.walls.box(r.street._m("raw"), Vector3(x, high * 0.5, s * (z0 + EDGE) * 0.5), Vector3(0.20, high, EDGE - z0))


## Asphalt, bays on both sides of a way, cars in half of them, a pay hut, its sign.
static func _car_park(r: Node3D, s: float, x0: float, x1: float, z0: float) -> void:
	var y := 0.016
	r.deco.box("asphalt", Vector3((x0 + x1) * 0.5, 0.007, s * (z0 + EDGE) * 0.5), Vector3(x1 - x0, 0.014, EDGE - z0))
	_wall(r, x0, s, z0 + 1.0, 0.8)
	_wall(r, x1, s, z0 + 1.0, 0.8)
	const KINDS := ["car_paint_white", "car_paint_silver", "black_metal", "car_paint_red", "car_paint_white", "car_paint_blue", "car_paint_silver"]
	var n := int((x1 - x0 - 3.0) / 2.6)
	for row : Array in [[z0 + 6.0, 1.0], [EDGE - 3.2, -1.0]]:
		for k in n + 1:
			r.street.mark("", Vector3(x0 + 1.5 + k * 2.6, y, s * float(row[0])), 0.0, Color(0.84, 0.83, 0.78), Vector2(0.10, 5.0), 0.7)
		for k in n:
			var x := x0 + 2.8 + k * 2.6
			var u := _rand(x, float(row[0]) * s, 7)
			if u < 0.46:
				VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, (PI if s * float(row[1]) > 0.0 else 0.0) + (u - 0.23) * 0.16), Vector3(x, 0.014, s * (float(row[0]) + (u - 0.2) * 0.7))), KINDS[int(u * 1000.0) % KINDS.size()], "boot" if int(u * 777.0) % 9 == 0 else "")
	r.street.mark("arrow", Vector3((x0 + x1) * 0.5, y, s * (z0 + 13.4)), PI * 0.5, Color(0.84, 0.83, 0.78), Vector2.ZERO, 0.7)
	_p(r, "guard_booth", Vector3(x0 + 2.4, 0.0, s * (z0 + 13.6)), PI * 0.5, Color.WHITE, 0.5, Vector3(2.9, 2.5, 2.9))
	r.street.sign_at("b_parking", Transform3D(Basis(Vector3.UP, PI if s > 0.0 else 0.0), Vector3(x0 + 0.6, 2.7, s * (z0 + 0.9))), 0.14, 1.0)
	r.deco.box("steel_brushed", Vector3(x0 + 0.6, 1.3, s * (z0 + 0.98)), Vector3(0.09, 2.6, 0.09))


## A park as every neighbourhood has one: a banyan with seats round it, a slide on rubber tiles, the machines the old ones exercise on, lawn, a path, a small pavilion's
## notice board, lamps.
static func _park(r: Node3D, s: float, x0: float, x1: float, z0: float) -> void:
	var c := Vector3((x0 + x1) * 0.5, 0.0, s * (z0 + EDGE) * 0.5)
	r.deco.box("grass", c + Vector3(0, 0.006, 0), Vector3(x1 - x0, 0.012, EDGE - z0))
	r.deco.box("granite_path", c + Vector3(0, 0.012, 0), Vector3(x1 - x0 - 2.0, 0.012, 2.4))
	r.deco.box("granite_path", c + Vector3(0, 0.013, -s * (EDGE - z0) * 0.25), Vector3(2.6, 0.012, (EDGE - z0) * 0.5))
	r.deco.cylinder("granite_path", c, 5.0, 5.0, 0.020, 28)
	_p(r, "banyan", c, 0.8, Color.WHITE, 0.3, Vector3(1.4, 3.0, 1.4))
	r.furn.cylinder("concrete", c, 1.9, 1.9, 0.42, 20)
	r.street.walls.cylinder(r.street._m("paint_stone"), c, 1.95, 1.95, 0.44, 20)
	for k in 5:
		var a := TAU * k / 5.0 + 0.3
		_p(r, "park_bench", c + Vector3(cos(a), 0, sin(a)) * 3.9, -a - PI * 0.5, Color.WHITE, 0.5, Vector3(1.6, 0.45, 0.45))
	var play := c + Vector3(-11.0, 0.0, s * 6.0)
	r.street.lawn(Rect2(x0, minf(s * z0, s * EDGE), x1 - x0, EDGE - z0), 0.012, [Rect2(x0, c.z - 1.2, x1 - x0, 2.4), Rect2(c.x - 1.3, minf(s * z0, c.z), 2.6, absf(c.z - s * z0)), Rect2(c.x - 4.6, c.z - 4.6, 9.2, 9.2),
			Rect2(play.x - 4.0, play.z - 3.5, 8.0, 7.0)], 0.50)
	r.deco.box("rubber_tiles", play + Vector3(0, 0.014, 0), Vector3(8.0, 0.02, 7.0))
	_p(r, "play_slide", play + Vector3(-1.4, 0.02, 0), 0.0, Color.WHITE, 0.45, Vector3(0.7, 1.9, 3.0))
	_p(r, "play_machines", play + Vector3(2.2, 0.02, -s * 1.2), 0.3, Color.WHITE, 0.45, Vector3(2.8, 1.2, 0.8), Vector3(0.1, 0, 0))
	_p(r, "play_machines", c + Vector3(11.0, 0.012, s * 6.4), PI, Color.WHITE, 0.5, Vector3(2.8, 1.2, 0.8), Vector3(0.1, 0, 0))
	_p(r, "rest_table", c + Vector3(9.0, 0.012, -s * 6.6), 0.4, Color.WHITE, 0.5, Vector3(2.0, 0.8, 1.0))
	r.street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI if s > 0.0 else 0.0), Vector3(c.x + 3.2, 1.5, s * (z0 + 0.8))), Color.WHITE, 0.4)
	for x : float in [-0.8, 0.8]:
		r.deco.box("steel_brushed", Vector3(c.x + 3.2 + x, 1.0, s * (z0 + 0.86)), Vector3(0.06, 2.0, 0.06))
	for k in 6:
		var p := Vector3(x0 + 3.0 + k * (x1 - x0 - 6.0) / 5.0, 0.0, s * (EDGE - 2.4 - 1.2 * sin(k * 2.0)))
		_p(r, ["tree_camphor", "tree_slim", "palm"][k % 3], p, k * 1.9, Color.WHITE, 0.3, Vector3(0.5, 3.0, 0.5))
	for k in int((x1 - x0) / 2.6):                               # a hedge along the lane, open at the path
		var x := x0 + 1.3 + k * 2.6
		if absf(x - c.x) > 5.4:
			_p(r, "hedge", Vector3(x, 0.0, s * (z0 + 0.4)), 0.0, Color.WHITE, 0.35, Vector3(2.5, 0.9, 0.8))
	for x : float in [-13.0, 13.0]:
		_p(r, "lamp_river", c + Vector3(x, 0.0, -s * 1.9), 0.0, Color.WHITE, 0.4)
	for k in 5:
		_p(r, "bush", Vector3(x0 + 2.5 + k * 8.0, 0.0, s * (EDGE - 5.5 + sin(k * 3.0))), k, Color.WHITE, 0.4)
	for k in 7:
		_p(r, ["litter_paper", "litter_bag", "leaves"][k % 2], Vector3(x0 + 4.0 + _rand(k, s, 21) * (x1 - x0 - 8.0), 0.016, s * (z0 + 2.0 + _rand(k, s, 22) * 22.0)), k * 2.0, Color(0.12, 0.13, 0.15), 0.5)


## Beds the neighbours dig on ground nobody has built on yet: vegetables, a tin shed, barrels under a gutter, a scarecrow of old CDs on strings.
static func _gardens(r: Node3D, s: float, x0: float, x1: float, z0: float) -> void:
	r.deco.box("soil", Vector3((x0 + x1) * 0.5, 0.006, s * (z0 + EDGE) * 0.5), Vector3(x1 - x0, 0.012, EDGE - z0))
	var nx := int((x1 - x0 - 8.0) / 2.7)
	for i in nx:
		for j in 4:
			if _rand(i, j * s, 31) > 0.80:
				continue
			_p(r, "veg_bed", Vector3(x0 + 2.0 + i * 2.7, 0.01, s * (z0 + 4.0 + j * 5.6)), PI * ((i + j) % 2), Color.WHITE, 0.35, Vector3(1.6, 0.3, 3.8))
	var sx := x1 - 3.6
	_p(r, "shed_tin", Vector3(sx, 0.0, s * (EDGE - 3.5) + (3.2 if s < 0.0 else 0.0)), 0.0, StreetKit.TIN[2], 0.7, Vector3(4.4, 2.5, 3.4), Vector3(0, 0, -1.5))
	for k in 3:
		_p(r, "water_barrel", Vector3(sx - 1.0 + k * 0.75, 0.01, s * (EDGE - 9.6)), k, Color(0.10, 0.26, 0.50), 0.55, Vector3(0.6, 0.95, 0.6))
	_p(r, "trolley_field", Vector3(sx + 0.6, 0.01, s * (z0 + 8.0)), 0.7, Color.WHITE, 0.6)
	_p(r, "hand_pump", Vector3(sx - 0.8, 0.01, s * (z0 + 11.0)), 0.0, Color.WHITE, 0.6, Vector3(0.4, 1.0, 0.4))
	for k in 7:                                                  # a fence of nets and poles along the lane
		var x := x0 + k * (x1 - x0 - 4.0) / 6.0
		r.deco.box("wood_post", Vector3(x, 0.7, s * z0), Vector3(0.07, 1.4, 0.07))
	r.deco.box("garden_net", Vector3((x0 + x1 - 4.0) * 0.5, 0.65, s * z0), Vector3(x1 - x0 - 4.0, 1.1, 0.02))
	r.furn.solid_box("concrete", Vector3((x0 + x1 - 4.0) * 0.5, 0.6, s * z0), Vector3(x1 - x0 - 4.0, 1.2, 0.08))
	_p(r, "tree_slim", Vector3(x0 + 1.2, 0.0, s * (EDGE - 2.0)), 1.0, Color.WHITE, 0.3)
	_p(r, "palm", Vector3(x1 - 8.4, 0.0, s * (EDGE - 2.2)), 2.0, Color.WHITE, 0.3, Vector3(0.4, 3.0, 0.4))


## A builder's yard: sand and gravel in their bays, pallets, a mixer's drums, a container for an office, a lorry.
static func _builders(r: Node3D, s: float, x0: float, x1: float, z0: float) -> void:
	r.deco.box("yard", Vector3((x0 + x1) * 0.5, 0.007, s * (z0 + EDGE) * 0.5), Vector3(x1 - x0, 0.014, EDGE - z0))
	_wall(r, x0, s, z0 + 1.0, 1.6)
	_wall(r, x1, s, z0 + 1.0, 1.6)
	for k in 3:                                                  # bays of blocks, a heap in each
		var c := Vector3(x0 + 4.0 + k * 5.0, 0.0, s * (EDGE - 3.4))
		for w : Array in [[-2.4, 0.0, 0.3, 5.0], [2.4, 0.0, 0.3, 5.0], [0.0, s * 2.6, 5.1, 0.3]]:
			r.furn.solid_box("concrete", c + Vector3(w[0], 0.6, w[1]), Vector3(w[2], 1.2, w[3]))
			r.street.walls.box(r.street._m("raw"), c + Vector3(w[0], 0.6, w[1]), Vector3(w[2] + 0.02, 1.22, w[3] + 0.02))
		r.deco.cylinder(["sand_heap", "gravel", "sand_heap"][k], c + Vector3(0, 0, s * 0.3), 2.1, 0.25, 1.25 + 0.2 * k, 14)
		r.furn.solid_box("concrete", c + Vector3(0, 0.45, s * 0.3), Vector3(2.8, 0.9, 2.8))
	for k in 6:
		_p(r, ["pallet", "crate_wood", "pallet", "cases_pb", "crate_wood", "pallet"][k], Vector3(x1 - 3.0 - (k % 3) * 1.9, 0.01, s * (EDGE - 3.0 - (k / 3) * 2.0)), 0.1 * sin(k * 2.0), Color.WHITE, 0.6, Vector3(1.2, 0.95, 1.0))
	_p(r, "container_20", Vector3(x1 - 4.4, 0.0, s * (z0 + 11.0)), 0.0, Color(0.42, 0.46, 0.44), 0.6, Vector3(6.1, 2.6, 2.45))
	_p(r, "compressor", Vector3(x0 + 3.0, 0.01, s * (z0 + 6.0)), 0.3, Color.WHITE, 0.6, Vector3(1.3, 0.9, 0.5))
	for k in 4:
		_p(r, "drum", Vector3(x0 + 5.2 + (k % 2) * 0.7, 0.01, s * (z0 + 5.6 + (k / 2) * 0.7)), k, Color(0.55, 0.34, 0.08), 0.6)
	r.furn.solid_box("concrete", Vector3(x0 + 5.55, 0.45, s * (z0 + 5.95)), Vector3(1.3, 0.9, 1.3))
	_p(r, "ladder", Vector3(x1 - 1.4, 0.01, s * (z0 + 6.0)), 0.6, Color.WHITE, 0.6)
	VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, 0.15 if s > 0.0 else PI - 0.15), Vector3((x0 + x1) * 0.5 + 1.0, 0.014, s * (z0 + 8.6))), "car_paint_blue")


## The yard of the woman who takes cardboard and bottles by the kilo.
static func _recycling(r: Node3D, s: float, x0: float, x1: float, z0: float) -> void:
	r.deco.box("yard", Vector3((x0 + x1) * 0.5, 0.007, s * (z0 + EDGE) * 0.5), Vector3(x1 - x0, 0.014, EDGE - z0))
	_wall(r, x1, s, z0 + 1.0, 1.6)
	for k in 3:
		_p(r, "scrap_heap", Vector3(x0 + 5.0 + k * 6.5, 0.01, s * (EDGE - 3.6)), 0.4 + k * 1.4, Color.WHITE, 0.6, Vector3(3.8, 1.7, 2.7))
	for k in 8:
		_p(r, ["boxes_home", "crates", "bags", "boxes_home"][k % 4], Vector3(x0 + 3.0 + (k % 4) * 3.0, 0.01, s * (z0 + 9.0 + (k / 4) * 4.4)), k * 0.9, Color(0.16, 0.34, 0.60) if k % 4 == 1 else Color.WHITE, 0.6, Vector3(1.9, 0.75, 0.8) if k % 4 in [0, 3] else Vector3(1.1, 0.7, 0.7))
	_p(r, "shed_tin", Vector3(x1 - 4.0, 0.0, s * (EDGE - 4.4) + (3.2 if s < 0.0 else 0.0)), 0.0, StreetKit.TIN[0], 0.7, Vector3(4.4, 2.5, 3.4), Vector3(0, 0, -1.5))
	_p(r, "washer", Vector3(x1 - 8.0, 0.01, s * (EDGE - 5.0)), 0.6, Color.WHITE, 0.7, Vector3(0.75, 1.0, 0.8))
	_p(r, "washer", Vector3(x1 - 9.0, 0.01, s * (EDGE - 4.6)), 2.1, Color.WHITE, 0.7, Vector3(0.75, 1.0, 0.8))
	_p(r, "tyres", Vector3(x1 - 10.4, 0.01, s * (EDGE - 4.0)), 0.0, Color.WHITE, 0.6, Vector3(0.75, 1.0, 0.75))
	_p(r, "bicycle", Vector3(x1 - 2.0, 0.01, s * (z0 + 9.0)), PI * 0.5, Color(0.30, 0.10, 0.08), 0.8)
	VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, 2.9 if s > 0.0 else 0.3), Vector3(x1 - 7.0, 0.014, s * (z0 + 6.5))), "car_paint_blue")
