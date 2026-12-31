class_name KeelungHall
extends RefCounted
## WP-221: the West Passenger Terminal's hall, eighty metres square, which was a bare floor under a bare ceiling: the pillars and girders such a ceiling needs, a newsstand,
## and the places of the people who waited here for a number: mats and cases behind screens of cartons, washing between two pillars,
## the water, the kitchen, the children's corner, the wall of names. Ways of three metres stay free: before the doors, the counter, the desks, along the queue
## (BlueLine), round the clinic in the south-west (NightDuty).

const G := KeelungRegion.G
const CLOTH := [Color(0.62, 0.20, 0.18), Color(0.20, 0.32, 0.55), Color(0.75, 0.62, 0.30), Color(0.35, 0.48, 0.38), Color(0.70, 0.44, 0.52), Color(0.16, 0.28, 0.34)]
## The pillars, under two girders along z (x of each) that carry the beams.
const GIRDERS := {-120.0: [-190.5, -176.5, -162.5, -148.5, -136.6], -94.6: [-190.0, -178.0, -164.0, -148.6, -133.0]}


static func build(r: KeelungRegion) -> void:
	_shell(r)
	_pillars(r)
	_kiosk(r)
	_places(r)
	_queue_side(r)


static func _p(r: KeelungRegion, what: String, at: Vector3, yaw := 0.0, own := Color.WHITE, old := 0.35, size := Vector3.ZERO) -> void:
	r.street.part(what, Transform3D(Basis(Vector3.UP, yaw), at), own, old)
	if size != Vector3.ZERO:
		r.furn.solid_box("wood_dark", at + Vector3(0, size.y * 0.5, 0), size, Basis(Vector3.UP, yaw))


## The floor's dark bands from pillar to pillar, a harbour-blue band round the walls over the doors, light boxes with advertisements nobody has changed.
static func _shell(r: KeelungRegion) -> void:
	var t := KeelungRegion.TERMINAL
	var band := StandardMaterial3D.new()
	band.albedo_color = Color(0.045, 0.13, 0.25)
	band.roughness = 0.55
	r.deco.set_material("hall_band", band)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.27, 0.245, 0.215)
	stone.roughness = 0.8
	r.deco.set_material("hall_inlay", stone)
	for x : float in [-145.0, -120.0, -94.6, -75.0]:
		r.deco.box("hall_inlay", Vector3(x, G + 0.021, t.get_center().y), Vector3(1.3 if x in GIRDERS else 0.3, 0.006, t.size.y - (0.7 if x in GIRDERS else 9.7)))
	for z : float in [-195.0, -183.5, -169.5, -155.5, -141.5, -125.0]:
		r.deco.box("hall_inlay", Vector3(-110.0, G + 0.0205, z), Vector3(70.0, 0.006, 0.3))
	for y : Vector2 in [Vector2(4.42, 0.42), Vector2(4.12, 0.07)]:
		for s in [-1.0, 1.0]:
			r.deco.box("hall_band", Vector3(t.get_center().x, y.x, t.get_center().y + s * (t.size.y * 0.5 - 0.325)), Vector3(t.size.x - 0.6, y.y, 0.03))
			r.deco.box("hall_band", Vector3(t.get_center().x + s * (t.size.x * 0.5 - 0.325), y.x, t.get_center().y), Vector3(0.03, y.y, t.size.y - 0.6))
	for v : Array in [["mrt_ad_tea", -190.0], ["mrt_ad_flat", -163.6], ["mrt_ad_clinic", -157.4], ["mrt_ad_tea", -140.4], ["mrt_ad_flat", -131.6]]:
		r.street.part(v[0], Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-70.33, G + 1.75, v[1])), Color.WHITE, 0.2)
	for v : Array in [["mrt_ad_clinic", -98.0], ["mrt_ad_tea", -92.0], ["mrt_ad_flat", -124.0]]:
		r.street.part(v[0], Transform3D(Basis(Vector3.UP, PI), Vector3(v[1], G + 1.75, -120.33)), Color.WHITE, 0.2)


static func _pillars(r: KeelungRegion) -> void:
	var t := KeelungRegion.TERMINAL
	var h := KeelungRegion.TERMINAL_H
	for x : float in GIRDERS:
		r.deco.box("hall_beam", Vector3(x, h - 1.02, t.get_center().y), Vector3(0.62, 0.66, t.size.y - 0.62))
		for z : float in GIRDERS[x]:
			r.furn.solid_box("hall_beam", Vector3(x, (G + h - 1.35) * 0.5, z), Vector3(0.80, h - 1.35 - G, 0.80))
			r.deco.box("hall_beam", Vector3(x, (G + h - 1.35) * 0.5, z), Vector3(0.80, h - 1.35 - G, 0.80))
			r.deco.box("hall_stone", Vector3(x, 1.30, z), Vector3(0.86, 2.6, 0.86))                             # clad in the walls' stone to above a head
			r.deco.box("steel_brushed", Vector3(x, 0.09, z), Vector3(0.90, 0.18, 0.90))
			r.deco.box("steel_brushed", Vector3(x, 2.62, z), Vector3(0.90, 0.05, 0.90))
	# on them: notices, the way to the ships, an extinguisher, a bin at the foot
	for v : Array in [[-120.0, -162.5, "noticeboard", 1.7], [-94.6, -178.0, "noticeboard", 1.7], [-120.0, -148.5, "noticeboard", 1.7]]:
		for side in 2:
			r.street.part(v[2], Transform3D(Basis(Vector3.UP, PI * side), Vector3(v[0], v[3], v[1] + (0.45 if side == 0 else -0.45))), Color.WHITE, 0.2)
	for v : Vector2 in [Vector2(-94.6, -164.0), Vector2(-120.0, -176.5)]:
		_p(r, "mrt_bins", Vector3(v.x, G + 0.02, v.y + 0.72), 0.0, Color.WHITE, 0.2)


## The newsstand in the north-east, its back room behind it, its shutter half down; chilled drinks beside it, cartons it never unpacked.
static func _kiosk(r: KeelungRegion) -> void:
	var y := G + 0.02
	_p(r, "mrt_kiosk", Vector3(-84.0, y, -188.4), 0.0, Color.WHITE, 0.3, Vector3(5.0, 1.1, 0.6))
	r.furn.solid_box("hall_beam", Vector3(-84.0, 1.52, -190.3), Vector3(5.0, 3.0, 3.1))
	r.deco.box("hall_beam", Vector3(-84.0, 1.52, -190.3), Vector3(5.0, 3.0, 3.1))
	r.deco.box("hall_stone", Vector3(-84.0, 0.55, -190.3), Vector3(5.06, 1.1, 3.16))
	r.deco.box("steel_brushed", Vector3(-84.0, 3.05, -190.0), Vector3(5.2, 0.08, 3.9))
	_p(r, "vending", Vector3(-80.5, y, -189.0), 0.0, Color.WHITE, 0.0, Vector3(1.0, 1.9, 0.8))
	_p(r, "vending", Vector3(-79.35, y, -189.0), 0.0, Color.WHITE, 0.0, Vector3(1.0, 1.9, 0.8))
	_p(r, "boxes_home", Vector3(-88.0, y, -189.6), 1.5, Color.WHITE, 0.4, Vector3(2.1, 0.75, 0.8))
	_p(r, "st_magazines", Vector3(-88.2, y, -187.2), 0.35, Color.WHITE, 0.3)
	_p(r, "cakes_box", Vector3(-85.6, y, -186.9), 0.6, Color.WHITE, 0.3)
	_p(r, "litter_box", Vector3(-82.6, y, -186.4), 0.7, Color.WHITE, 0.4)


## The families' places, in three blocks; what holds a camp together between them.
static func _places(r: KeelungRegion) -> void:
	var y := G + 0.02
	var n := 0
	for b : Array in [[Vector2(-132.4, -140.0), 3, 2], [Vector2(-99.6, -137.4), 2, 3], [Vector2(-88.0, -136.6), 4, 3], [Vector2(-89.5, -180.5), 3, 1]]:
		for i : int in b[1]:
			for j : int in b[2]:
				var c := Vector3(b[0].x + i * 4.3, y, b[0].y + j * 4.7)
				var u := KeelungRegion._rand(c, 41)
				n += 1
				if u > 0.90:
					continue
				var turn := 0.12 * sin(n * 2.3)
				_p(r, ["bed_floor", "tent_dome", "cot", "bed_floor", "mattress", "bed_floor"][n % 6], c, turn + (PI * 0.5 if n % 3 == 1 else 0.0), CLOTH[n % 6])
				if n % 6 == 1:
					r.furn.solid_box("wood_dark", c + Vector3(0, 0.6, 0), Vector3(1.7, 1.2, 2.0), Basis(Vector3.UP, turn))
				_p(r, ["litter_case", "suitcase_red", "bags_hang", "litter_case", "box_meals", "litter_bag"][n % 6] if n % 6 != 2 else "litter_case", c + Vector3(1.4, 0, 0.5 - u), u * 6.0, CLOTH[(n + 2) % 6])
				if n % 2:
					_p(r, "blanket_fold", c + Vector3(-1.25, 0, 0.8), u * 3.0, CLOTH[(n + 4) % 6], 0.3)
				if n % 4 == 0:
					_p(r, "water_jugs", c + Vector3(1.4, 0, -1.2), u, Color.WHITE, 0.3)
				if n % 5 == 3:                                       # a wall of cartons against the draught
					_p(r, "boxes_home", c + Vector3(0.0, 0, -1.85), 0.05, Color.WHITE, 0.4, Vector3(2.1, 0.75, 0.8))
	r.street.part("wash_line", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(1.5, 1.1, 1.0)), Vector3(-94.6, 2.35, -129.6)), CLOTH[1], 0.3)
	# the kitchen and the water by the east wall, the children's corner before it
	_p(r, "camp_kitchen", Vector3(-73.4, y, -141.0), -PI * 0.5, Color.WHITE, 0.4)
	for k in 3:
		_p(r, "water_barrel", Vector3(-71.2, y, -136.8 + k * 0.85), k * 0.7, Color.WHITE, 0.4, Vector3(0.7, 0.95, 0.7))
	_p(r, "stores_crew", Vector3(-71.6, y, -132.6), -PI * 0.5, Color.WHITE, 0.4)
	_p(r, "bookcase", Vector3(-70.62, y, -127.6), -PI * 0.5, Color.WHITE, 0.3, Vector3(1.0, 1.8, 0.36))
	_p(r, "seat_things", Vector3(-72.6, y, -125.4), 0.8, Color.WHITE, 0.3)


## Beside the queue: trolleys that never went back, the scales, seats pushed round into circles, the floor of a place where hundreds lived.
static func _queue_side(r: KeelungRegion) -> void:
	var y := G + 0.02
	for v : Array in [[-95.0, -184.0, 0.4], [-97.0, -171.0, 1.9], [-74.6, -181.6, 2.6], [-146.0, -164.6, 1.5]]:
		_p(r, "trolleys", Vector3(v[0], y, v[1]), v[2], Color.WHITE, 0.4)
		r.furn.solid_box("steel_brushed", Transform3D(Basis(Vector3.UP, v[2]), Vector3(v[0], y, v[1])) * Vector3(1.1, 0.45, 0.35), Vector3(3.0, 0.9, 1.1), Basis(Vector3.UP, v[2]))
	for v : Array in [[-145.4, -146.0, 0.3], [-143.6, -143.6, -0.9], [-146.6, -142.4, 1.4]]:
		_p(r, "seats", Vector3(v[0], y, v[1]), v[2], Color(0.10, 0.28, 0.52), -0.1, Vector3(2.5, 0.8, 0.6))
	for v : Array in [[-96.4, -157.6, 0.2], [-98.0, -152.0, 1.1], [-145.2, -153.0, 2.0], [-128.4, -183.4, 0.8], [-112.2, -183.0, 2.2]]:   # cases left standing
		_p(r, "litter_case", Vector3(v[0], y, v[1]), v[2], CLOTH[int(absf(v[0])) % 6])
	for k in 26:
		var at := Vector3(-146.0 + KeelungRegion._rand(Vector3(k, 11, 1), 43) * 72.0, y + 0.012, -194.0 + KeelungRegion._rand(Vector3(k, 12, 1), 43) * 70.0)
		r.street.part("litter_paper", Transform3D(Basis(Vector3.UP, k * 1.9), at), Color.WHITE, 0.5)
	for k in 10:
		var at := Vector3(-144.0 + KeelungRegion._rand(Vector3(k, 13, 1), 43) * 70.0, y + 0.012, -192.0 + KeelungRegion._rand(Vector3(k, 14, 1), 43) * 66.0)
		r.street.mark("splat" if k % 4 == 0 else "", at, k, Color(0.10, 0.045, 0.035) if k % 4 == 0 else Color(0.20, 0.19, 0.18), Vector2.ZERO if k % 4 == 0 else Vector2(1.8, 1.0), 0.55)
