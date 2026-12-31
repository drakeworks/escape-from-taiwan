class_name KeelungYards
extends RefCounted
## WP-221: what stands on Keelung's wide quays, which were bare concrete. West: the lanes where the evacuation ship's passengers queued with their cars, and left them; the
## landing circle before the terminal; the terminal's blind walls and the barracks'. East: the strip under the cliff behind the stacks, where a terminal puts what it has no
## place for. Everything solid keeps lanes of three metres and more between, and stays out of the infected's zones.

const G := KeelungRegion.G
## The car lanes: x of the first line, how many, how wide; z from the head (the ship) to the tail.
const LANE_X := -140.0
const LANES := 8
const LANE_W := 3.6
const HEAD := -322.0
const TAIL := -214.0
const STROKES := {"0": "abcdef", "1": "bc", "2": "abged", "3": "abgcd", "4": "fgbc", "5": "afgcd", "6": "afgedc", "7": "abc", "8": "abcdefg", "9": "gfabcd"}


static func build(r: KeelungRegion) -> void:
	_waiting_lanes(r)
	_landing_circle(r)
	_west_foot(r)
	_blind_walls(r)
	_cliff_strip(r)


static func _box(r: KeelungRegion, at: Vector3, size: Vector3, yaw := 0.0) -> void:
	r.furn.solid_box("wood_dark", at + Vector3(0, size.y * 0.5, 0), size, Basis(Vector3.UP, yaw))


## A figure as a stencil paints it on the ground, [param high] tall, read by whoever walks towards -z; [param at] its middle.
static func _figure(r: KeelungRegion, n: int, at: Vector3, high: float) -> void:
	var w := high * 0.52
	var t := high * 0.13
	var bars := {"a": [0.0, -0.5, w, t], "g": [0.0, 0.0, w, t], "d": [0.0, 0.5, w, t], "f": [-0.5, -0.25, t, high * 0.42], "b": [0.5, -0.25, t, high * 0.42], "e": [-0.5, 0.25, t, high * 0.42], "c": [0.5, 0.25, t, high * 0.42]}
	for s in String(STROKES[str(n)]):
		var b : Array = bars[s]
		r.street.mark("", at + Vector3(b[0] * (w - t), 0, b[1] * (high - t)), 0.0, Color(0.84, 0.83, 0.78), Vector2(b[2] - t * 0.3, b[3] - t * 0.3), 0.8)


## The queue for the ship: eight lanes with their numbers, a stop line, the head's booth and boom; cars and two coaches left where they stood when it sailed, and between
## them what their people could not carry.
static func _waiting_lanes(r: KeelungRegion) -> void:
	var y := G + 0.014
	var white := Color(0.84, 0.83, 0.78)
	for i in LANES + 1:
		var x := LANE_X + i * LANE_W
		for k in 12:
			r.street.mark("", Vector3(x, y, HEAD + 4.5 + k * 9.0), 0.0, white, Vector2(0.14, 8.2 if i in [0, LANES] else 4.6), 0.75)
	r.street.mark("", Vector3(LANE_X + LANES * LANE_W * 0.5, y, HEAD - 0.6), PI * 0.5, white, Vector2(0.40, LANES * LANE_W), 0.8)
	for i in LANES:
		var x := LANE_X + (i + 0.5) * LANE_W
		_figure(r, i + 1, Vector3(x, y, TAIL + 5.0), 2.6)
		_figure(r, i + 1, Vector3(x, y, HEAD + 3.2), 1.8)
		r.street.mark("arrow", Vector3(x, y, TAIL - 5.0), 0.0, white, Vector2.ZERO, 0.75)
	var kinds := ["car_paint_white", "car_paint_silver", "black_metal", "car_paint_red", "car_paint_white", "car_paint_silver", "car_paint_blue", "steel_brushed", "car_paint_yellow"]
	var n := 0
	for i in LANES:
		if i in [2, 5]:
			continue                                                   # the coaches' lanes
		var z := HEAD + 8.5 + 1.8 * KeelungRegion._rand(Vector3(i, 0, 0), 91)
		var many := 3 + int(KeelungRegion._rand(Vector3(i, 1, 0), 92) * 3.0)
		for k in many:
			var u := KeelungRegion._rand(Vector3(i, k, 2), 93)
			if u > 0.86:                                               # one that got away
				z += 6.0
				continue
			var turn := (u - 0.43) * 0.12 + (0.28 if (i * 5 + k) % 11 == 6 else 0.0)
			var at := Transform3D(Basis(Vector3.UP, PI + turn), Vector3(LANE_X + (i + 0.5) * LANE_W + (u - 0.4) * 0.35, G, z))
			var how := "boot" if (i * 3 + k) % 7 == 2 else ("burnt" if i == 6 and k == 1 else "")
			VehicleModels.leave(r, r.furn, at, kinds[(i * 4 + k * 3) % kinds.size()], how)
			if u < 0.55:                                               # bags beside the open doors
				var p := at * Vector3(1.35, 0, -0.6 + u * 3.0)
				r.street.part(["litter_case", "litter_bag", "suitcase_red", "litter_box"][n % 4], Transform3D(Basis(Vector3.UP, u * 9.0), p), [Color(0.10, 0.12, 0.16), Color(0.36, 0.08, 0.09), Color.WHITE, Color(0.16, 0.28, 0.34)][n % 4], 0.35)
			n += 1
			z += 5.9 + u * 1.6
	VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, PI + 0.015), Vector3(LANE_X + 2.5 * LANE_W, G, HEAD + 13.0)), "bus")
	VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, PI - 0.03), Vector3(LANE_X + 2.55 * LANE_W, G, HEAD + 28.0)), "bus")
	VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, PI + 0.06), Vector3(LANE_X + 5.5 * LANE_W, G, HEAD + 12.0)), "lorry", "", Color(0.70, 0.70, 0.66))
	VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, PI), Vector3(LANE_X + 5.45 * LANE_W, G, HEAD + 24.0)), "ambulance")
	# the head: a booth, booms, a floodlight, barriers pushed aside
	var hx := LANE_X + LANES * LANE_W + 3.0
	r.street.part("guard_booth", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(hx, G, HEAD - 2.0)), Color.WHITE, 0.45)
	_box(r, Vector3(hx, G, HEAD - 2.0), Vector3(2.9, 2.5, 2.9))
	for i in [0, 3, 6]:
		r.street.part("barrier_arm", Transform3D(Basis(Vector3.UP, 0.0), Vector3(LANE_X + i * LANE_W, G, HEAD - 1.2)), Color.WHITE, 0.4)
	for k in 7:
		var at := Vector3(LANE_X + 2.0 + k * 4.1, G, HEAD - 6.0 - 2.0 * KeelungRegion._rand(Vector3(k, 4, 4), 95))
		var yaw := (KeelungRegion._rand(Vector3(k, 5, 4), 95) - 0.5) * 1.4
		r.street.part("barricade", Transform3D(Basis(Vector3.UP, yaw), at), Color.WHITE, 0.5)
		_box(r, at, Vector3(2.4, 1.0, 0.35), yaw)
	for k in 14:                                                        # cones along the way they walked to the pen
		r.street.part("cone", Transform3D(Basis(Vector3.UP, k * 1.3) if k % 5 else Basis(Vector3.RIGHT, PI * 0.5).rotated(Vector3.UP, k), Vector3(-104.0 + k * 0.85, G + (0.0 if k % 5 else 0.17), HEAD - 4.0 + k * 1.9 + sin(k * 2.0) * 0.4)), Color.WHITE, 0.4)
	for k in 9:                                                         # and what they dropped on it
		var at := Vector3(-108.0 + KeelungRegion._rand(Vector3(k, 8, 1), 96) * 13.0, G + 0.01, HEAD - 8.0 + KeelungRegion._rand(Vector3(k, 8, 2), 96) * 96.0)
		r.street.part(["litter_paper", "litter_case", "litter_bag"][k % 3], Transform3D(Basis(Vector3.UP, k * 2.1), at), [Color(0.16, 0.28, 0.34), Color(0.10, 0.12, 0.16), Color(0.36, 0.08, 0.09)][k % 3], 0.4)
	r._light(Vector3(hx, 4.0, HEAD + 6.0), Color(1.0, 0.92, 0.76), 0.9, 16.0)


## A landing circle before the terminal, painted in a hurry: its ring, the H, lamps round it; the fuel trolley and the wind-sock beside it.
static func _landing_circle(r: KeelungRegion) -> void:
	var c := Vector3(-94.0, G + 0.014, -92.0)
	var paint := Color(0.88, 0.70, 0.16)
	for k in 36:
		var a := TAU * k / 36.0
		r.street.mark("", c + Vector3(cos(a), 0, sin(a)) * 9.0, -a, paint, Vector2(0.42, 1.62), 0.85)
	for b : Array in [[-1.9, 0.0, 0.75, 7.0], [1.9, 0.0, 0.75, 7.0], [0.0, 0.0, 3.2, 0.75]]:
		r.street.mark("", c + Vector3(b[0], 0, b[1]), 0.0, Color(0.86, 0.85, 0.80), Vector2(b[2], b[3]), 0.85)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		r.street.part("lamp_wharf", Transform3D(Basis.from_scale(Vector3.ONE * 1.3), c + Vector3(cos(a), 0, sin(a)) * 10.4), Color.WHITE, 0.3)
	r.street.part("windsock", Transform3D(Basis(Vector3.UP, 0.7), Vector3(-79.0, G, -104.0)), Color.WHITE, 0.4)
	r.furn.solid_box("steel_brushed", Vector3(-79.0, 1.5, -104.0), Vector3(0.3, 3.0, 0.3))
	r.street.part("hand_pump", Transform3D(Basis(Vector3.UP, 0.4), Vector3(-81.0, G, -100.8)), Color.WHITE, 0.4)
	for k in 5:
		r.street.part("drum", Transform3D(Basis(Vector3.UP, k * 1.1), Vector3(-80.6 + (k % 3) * 0.68, G, -99.0 + (k / 3) * 0.7)), Color(0.20, 0.27, 0.16) if k % 2 else Color(0.52, 0.12, 0.08), 0.5)
	_box(r, Vector3(-79.9, G, -98.6), Vector3(2.1, 0.9, 1.5))


## Along the foot of the west cliff, north of the barracks: relief goods that came by sea and were never given out, a workshop's corner, two containers.
static func _west_foot(r: KeelungRegion) -> void:
	for k in 3:
		var z := -226.0 - k * 7.5
		r._container(Vector3(-186.6, G, z), PI * 0.5 + 0.02 * k, 6.06, k * 5 + 2)
		_box(r, Vector3(-186.6, G, z), Vector3(2.5, 2.6, 6.1))
	r._container(Vector3(-186.6, G + 2.6, -226.0), PI * 0.5, 6.06, 9)
	for k in 14:                                                        # pallets in two rows, some under tarpaulins
		var at := Vector3(-184.5 + (k % 2) * 2.2, G, -254.0 - (k / 2) * 2.5)
		var what : String = ["cases_pb", "pallet", "cargo_tarp", "cases_pb", "crate_wood"][(k * 7) % 5]
		r.street.part(what, Transform3D(Basis(Vector3.UP, 0.12 * sin(k * 3.0)) * Basis.from_scale(Vector3.ONE * (0.72 if what == "cargo_tarp" else 1.0)), at), Color(0.13, 0.22, 0.36) if what == "cargo_tarp" else Color.WHITE, 0.45)
		_box(r, at, Vector3(1.5, 1.1, 1.3))
	r.street.part("forklift", Transform3D(Basis(Vector3.UP, 1.9), Vector3(-178.0, G, -262.0)), Color.WHITE, 0.5)
	_box(r, Vector3(-178.0, G, -262.0), Vector3(2.4, 2.0, 1.2), 1.9)
	r.street.part("scrap_heap", Transform3D(Basis(Vector3.UP, 0.4), Vector3(-184.0, G, -290.0)), Color.WHITE, 0.6)
	_box(r, Vector3(-184.0, G, -290.0), Vector3(4.0, 1.6, 2.8), 0.4)
	for k in 4:
		r.street.part("tyres", Transform3D(Basis(Vector3.UP, k * 0.9), Vector3(-186.0 + (k % 2) * 0.9, G, -300.0 - (k / 2) * 0.9)), Color.WHITE, 0.6)
	_box(r, Vector3(-185.6, G, -300.4), Vector3(1.8, 1.0, 1.8))
	r.street.part("genset", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-185.0, G, -310.0)), Color.WHITE, 0.5)
	_box(r, Vector3(-185.0, G, -310.0), Vector3(1.6, 2.0, 2.8))
	VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, 0.04), Vector3(-164.0, G, -236.0)), "semi", "", Color(0.52, 0.13, 0.09))
	VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, 0.02), Vector3(-158.5, G, -240.0)), "lorry", "", Color(0.12, 0.24, 0.42))


## The upper storeys' windows of the terminal, two rows of glass between its ribs: in the wall itself, so that they are seen from the whole harbour.
static func strips(r: KeelungRegion, at: Transform3D, w: float) -> void:
	var k := 0
	while 4.95 + k * 4.8 + 4.5 < w:
		var x := 4.95 + k * 4.8
		for f in 2:
			var y := KeelungRegion.TERMINAL_H + 1.25 + f * 3.4
			r.street._box(at, "curtain", Vector3(x, y, 0.0), Vector3(x + 4.5, y + 1.7, 0.07))
			r.street._box(at, "raw", Vector3(x, y - 0.12, 0.0), Vector3(x + 4.5, y, 0.16))
		k += 1


## The terminal's west and north walls and the barracks' long east wall had nothing on them.
static func _blind_walls(r: KeelungRegion) -> void:
	var t := KeelungRegion.TERMINAL
	var high := KeelungRegion.TERMINAL_H
	for side : Array in [[StreetKit.along_x(t.position.x, t.end.x, t.position.y, -1.0), t.size.x], [StreetKit.along_z(t.position.y, t.end.y, t.position.x, -1.0), t.size.y]]:
		var at : Transform3D = side[0]
		var w : float = side[1]
		strips(r, at, w)
		for k in 16:
			r.street._box(at, "white_long", Vector3(4.6 + k * 4.8, high + 0.2, 0.0), Vector3(4.9 + k * 4.8, high + 7.6, 0.22))
		r.street._box(at, "white_long", Vector3(0.0, high + 0.05, 0.0), Vector3(w, high + 7.6, 0.035))
		r.street._box(at, "raw", Vector3(0.0, high + 7.6, 0.0), Vector3(w, high + 8.7, 0.35))
		r.street._box(at, "raw", Vector3(0.0, high - 0.35, 0.0), Vector3(w, high + 0.05, 0.30))
		r.street._box(at, "raw", Vector3(0.0, G, 0.0), Vector3(w, 0.9, 0.12))
		for k in 5:                                                     # stores' shutters, their canopy, numbers of rust under each
			var x := 9.0 + k * 15.5
			r.street.part("shutter_roll", StreetKit.at_wall(at, x, G, 0.02), StreetKit.SHUTTER[(k * 2) % StreetKit.SHUTTER.size()], 0.6)
			r.street._box(at, "raw", Vector3(x - 2.8, 4.05, 0.0), Vector3(x + 2.8, 4.2, 1.5))
			r.street.part("lamp_box", StreetKit.at_wall(at, x + 3.1, 3.2, 0.0), Color.WHITE, 0.5)
		for k in 5:
			var x := 2.2 + k * 15.5
			for f in 4:
				r.street.part("pipe", StreetKit.at_wall(at, x, G + f * 3.0 + 0.8, 0.02), StreetKit.PVC[k % 4], 0.6)
			if k % 2:
				r.street.part("ac_split", StreetKit.at_wall(at, x + 1.6, 3.9, 0.0), Color.WHITE, 0.6)
			else:
				r.street.part("breaker_box", StreetKit.at_wall(at, x + 1.4, G, 0.1), Color.WHITE, 0.6)
	# the barracks: doors, canopies, a painted band, pipes and air conditioners
	var b : Rect2 = KeelungRegion.AUTHORITY_BLOCKS[0][0]
	var bh : float = KeelungRegion.AUTHORITY_BLOCKS[0][1]
	var e := StreetKit.along_z(b.position.y, b.end.y, b.end.x, 1.0)
	r.street._box(e, "paint_cream", Vector3(0.0, 1.25, 0.0), Vector3(b.size.y, bh - 0.5, 0.035))
	r.street._box(e, "paint_green", Vector3(0.0, G, 0.0), Vector3(b.size.y, 1.25, 0.05))
	r.street._box(e, "raw", Vector3(0.0, bh - 0.5, 0.0), Vector3(b.size.y, bh + 0.35, 0.45))
	for k in 9:
		var x := 5.0 + k * 10.0
		r.street.part("door_steel" if k % 3 else "door_fire", StreetKit.at_wall(e, x, G + 0.02, 0.08), Color(0.24, 0.34, 0.28), 0.6)
		r.street._box(e, "raw", Vector3(x - 0.5, 2.6, 0.0), Vector3(x + 1.6, 2.72, 1.1))
		for f in 3:
			r.street.part("pipe", StreetKit.at_wall(e, x + 4.6, G + f * 3.0, 0.02), StreetKit.PVC[(k + 1) % 4], 0.6)
		r.street.part("ac_split" if k % 2 else "ac_window", StreetKit.at_wall(e, x + 3.0, 5.6 - (k % 2) * 3.0, 0.0), Color.WHITE, 0.6)
		for f in 3:                                                     # its windows, frames of their own
			r.street._box(e, "curtain", Vector3(x + 5.6, 1.45 + f * 2.9, 0.0), Vector3(x + 8.2, 2.85 + f * 2.9, 0.07))
			r.street._box(e, "raw", Vector3(x + 5.5, 1.33 + f * 2.9, 0.0), Vector3(x + 8.3, 1.45 + f * 2.9, 0.14))
			if f:
				r.street._box(e, "curtain", Vector3(x - 0.2, 1.45 + f * 2.9, 0.0), Vector3(x + 1.6, 2.85 + f * 2.9, 0.07))


## Behind the stacks, under the east cliff: single containers, chassis, drums of cable, a workshop's leavings. The lane beside it stays free (x 128 to 139).
static func _cliff_strip(r: KeelungRegion) -> void:
	for k in 22:
		var z := -404.0 + k * 14.6
		if z > -84.0:
			break
		var x := 146.0
		var u := KeelungRegion._rand(Vector3(k, 3, 3), 97)
		match k % 6:
			0:
				r._container(Vector3(x, G, z), PI * 0.5 + (u - 0.5) * 0.12, 6.06, k * 3)
				_box(r, Vector3(x, G, z), Vector3(2.6, 2.6, 6.2), (u - 0.5) * 0.12)
			1:
				for i in 3:
					var what : String = ["pallet", "crate_wood", "cases_pb"][(i + k) % 3]
					r.street.part(what, Transform3D(Basis(Vector3.UP, u + i), Vector3(x - 0.4 + (i % 2) * 1.5, G, z - 1.6 + i * 1.6)), Color.WHITE, 0.6)
				_box(r, Vector3(x + 0.3, G, z), Vector3(2.8, 1.0, 4.6))
			2:
				VehicleModels.leave(r, r.furn, Transform3D(Basis(Vector3.UP, (u - 0.5) * 0.1), Vector3(x - 0.3, G, z)), "lorry", "", [Color(0.70, 0.70, 0.66), Color(0.12, 0.24, 0.42), Color(0.45, 0.10, 0.10)][k / 6 % 3])
			3:
				for i in 6:
					r.street.part("drum", Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(x + 0.2 + (i % 2) * 0.7, G, z - 1.0 + (i / 2) * 0.75)), [Color(0.10, 0.26, 0.50), Color(0.55, 0.14, 0.08), Color(0.24, 0.26, 0.26)][i % 3], 0.6)
				_box(r, Vector3(x + 0.55, G, z - 0.25), Vector3(1.4, 0.9, 2.2))
				r.street.part("compressor", Transform3D(Basis(Vector3.UP, 0.4), Vector3(x, G, z + 2.4)), Color.WHITE, 0.6)
				_box(r, Vector3(x, G, z + 2.4), Vector3(1.3, 0.9, 0.6), 0.4)
			4:
				r.street.part("scrap_heap", Transform3D(Basis(Vector3.UP, PI * 0.5 + u * 0.4), Vector3(x + 0.6, G, z)), Color.WHITE, 0.6)
				_box(r, Vector3(x + 0.6, G, z), Vector3(2.8, 1.6, 4.0))
			5:
				r.street.part("cargo_tarp", Transform3D(Basis(Vector3.UP, u * 0.3), Vector3(x + 0.3, G, z)), Color(0.13, 0.22, 0.36) if u < 0.5 else Color(0.28, 0.30, 0.18), 0.5)
				_box(r, Vector3(x + 0.3, G, z), Vector3(2.4, 2.0, 2.5))
				for i in 3:
					r.street.part("tyres", Transform3D(Basis(Vector3.UP, i), Vector3(x - 0.2 + (i % 2) * 0.8, G, z + 2.6 + (i / 2) * 0.8)), Color.WHITE, 0.6)
				_box(r, Vector3(x + 0.2, G, z + 2.9), Vector3(1.6, 1.0, 1.6))
	for k in 30:                                                        # the lane's edge, and the bays' numbers
		r.street.mark("", Vector3(141.6, G + 0.014, -406.0 + k * 11.0), 0.0, Color(0.86, 0.64, 0.14), Vector2(0.14, 7.5), 0.75)
	for blk in 10:
		var z0 := KeelungRegion.QUAY_N + 20.0 + blk * 34.0
		_figure(r, blk % 10, Vector3(129.6, G + 0.014, z0 + 12.0), 1.7)
		_figure(r, blk % 10, Vector3(81.2, G + 0.014, z0 + 28.5), 1.3)
