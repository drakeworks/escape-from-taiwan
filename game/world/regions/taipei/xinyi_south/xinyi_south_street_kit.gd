class_name XinyiSouthStreetKit
extends Node3D
## What makes Xinyi South a Taipei street (WP-133, D-093; rebuilt with StreetKit in WP-208): the walk-ups' faces hung before the building
## shells (whose rooms stay as they are), tiled, with balconies closed in, iron cages, washing, signs, air conditioners and cables; closed ground
## floors along the lanes; the shutters under Xinyi Road's arcades; power poles, road paint, drains; sheds and tanks on the roofs; an Earth God
## shrine at the end of Lane A, post boxes, mirrors at the blind corners.
## Character: the first day of the outbreak in a well-kept part of the city: light behind many windows, half the shops only just shut.
## Solid (and in the district's navmesh, this node sits under its navigation region): the closed ground floors, poles, shrine, post boxes, and the
## sheds and tanks on the walk-up's roof, which the player can reach.

const GROUND := XinyiSouthBuilder.GROUND
const OVER := 1.02                    # how far the upper storeys stand out over the lanes
## Rooftop sheds: [building, centre (x, z), size (x, y, z), colour]. Clear of the walk-up's stairhead (x -92..-88, z 155..161.5).
const SHEDS := [["commercial", Vector2(-100.0, 132.0), Vector3(6.0, 2.4, 4.0), Color(0.25, 0.40, 0.55)],
	["store", Vector2(-55.0, 126.0), Vector3(5.0, 2.3, 3.5), Color(0.62, 0.64, 0.62)],
	["apartment", Vector2(-56.0, 177.0), Vector3(6.5, 2.4, 4.5), Color(0.25, 0.40, 0.55)],
	["apartment", Vector2(-75.0, 180.0), Vector3(4.0, 2.2, 3.0), Color(0.50, 0.17, 0.13)]]
## Water tanks: [building, centre (x, z)].
const TANKS := [["commercial", Vector2(-92.0, 106.0)], ["commercial", Vector2(-89.5, 106.0)],
	["store", Vector2(-70.0, 140.0)], ["store", Vector2(-48.0, 104.0)],
	["apartment", Vector2(-100.0, 184.0)], ["apartment", Vector2(-66.0, 184.5)], ["apartment", Vector2(-50.0, 160.0)]]
const LANTERNS_AT := [Vector3(-106.5, 0.0, 99.15), Vector3(-104.8, 0.0, 99.15), Vector3(-103.1, 0.0, 99.15), Vector3(-101.4, 0.0, 99.15)]
const SHRINE := Vector3(-45.3, 0.0, 186.0)          # base centre; faces +x (Lane A)
const MAILBOXES := Vector3(-47.4, 0.0, 97.4)        # the green one; the red one 0.75 m east; faces -z (Xinyi Rd)
const MIRRORS := [[Vector3(-35.4, 0.0, 146.4), Vector3(-1, 0, 1)], [Vector3(-78.6, 0.0, 146.4), Vector3(-1, 0, 1)]]
## Green pedestrian strips (x/z rects), inside the white edge lines.
const GREEN_LANES := [Rect2(-43.75, 104.0, 0.8, 42.5), Rect2(-37.05, 104.0, 0.8, 42.5), Rect2(-43.75, 153.5, 0.8, 36.0),
	Rect2(-37.05, 153.5, 0.8, 36.0), Rect2(-109.0, 147.3, 26.0, 0.8), Rect2(-78.5, 147.3, 34.0, 0.8),
	Rect2(-109.0, 151.9, 64.5, 0.8), Rect2(-35.5, 151.9, 25.0, 0.8), Rect2(-35.5, 147.3, 25.0, 0.8)]
## How far out from its pole or wall a street lamp's light is (XinyiSouthDressing.LAMPS).
const LAMP_REACH := 1.48

var street : StreetKit
var fronts := 0
var _solid := MeshKit.new()


static func lamp_y(lamp: Array) -> float:
	return 5.5 if lamp.size() < 4 else (4.1 if lamp[3] == "wall" else 5.0)


func build(_builder: XinyiSouthBuilder, signs: Array = []) -> void:
	name = "StreetKit"
	street = StreetKit.new(_solid, 208)
	street.plates = "wx"
	street.ground = GROUND
	street.homes_lit = 0.34
	street.glass_share = 0.28
	street.lit_share = 0.75
	street.lanterns_lit = 0.6
	_xinyi_road(signs)
	_lanes()
	_side_walls()
	_shutters()
	_claw_row()
	_rooftops()
	_poles()
	_road()
	_shrine()
	_corner()
	_yards()
	street.build_into(self, "Street")
	_solid.build_into(self, "KitSolid", true, 1)


func _storeys(sh: float) -> void:
	street.gf = GROUND + sh
	street.st = sh


## A front on the x axis, x0..x1 at [param z], looking to [param out].
func _front_x(x0: float, x1: float, z: float, out: float, n: int, style: int, opt := {}) -> void:
	fronts += 1
	street.over_wall(StreetKit.along_x(x0, x1, z, out), x1 - x0, n, style, opt.get("over", OVER), opt)


func _front_z(z0: float, z1: float, x: float, out: float, n: int, style: int, opt := {}) -> void:
	fronts += 1
	street.over_wall(StreetKit.along_z(z0, z1, x, out), z1 - z0, n, style, opt.get("over", OVER), opt)


## Xinyi Road: two rows over arcades, each shop with its board and its upright sign.
func _xinyi_road(signs: Array) -> void:
	_storeys(3.3)
	var has := {}
	for s in signs:
		has[String(s.id)] = true
	for p : Array in [[-108.0, -99.3, 4, 2, "noodles", ["dentist"]], [-99.3, -90.7, 4, 9, "clinic", ["cram_school"]], [-90.7, -82.0, 4, 1, "lottery", ["hotel"]],
			[-79.0, -73.0, 3, 0, "soymilk", []], [-73.0, -62.0, 3, 8, "", ["pawn"]], [-62.0, -53.0, 3, 3, "", ["massage"]], [-53.0, -44.0, 3, 6, "scooters", ["karaoke"]]]:
		street.upright = (p[5] as Array).filter(func(id: String) -> bool: return has.has(id)).map(func(id: String) -> String: return "xinyi:" + id)
		_front_x(p[0], p[1], 99.0, -1.0, p[2], p[3], {"shop": "xinyi:" + p[4] if p[4] != "" and has.has(p[4]) else "", "row": false, "kind": "gate" if p[0] == -73.0 else "closed"})
	var x := -104.0
	while x < -45.0:   # tubes under the arcade
		if absf(x + 80.5) > 2.5:
			street.tubes.append(Transform3D(Basis.IDENTITY, Vector3(x, street.gf - 0.38, 100.8)))
			street._light(Vector3(x, street.gf - 0.8, 100.8), Color(0.80, 0.93, 1.0), 8.5, 1.8, 7.0)
		x += 7.3
	for l : Vector3 in LANTERNS_AT:   # the noodle shop's row
		street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 1.25), Vector3(l.x, street.gf - 0.36, l.z)), 1.0)
	for row : Array in [[-108.0, -82.0, [Vector2(-96.4, -93.6), Vector2(-107.6, -97.0), Vector2(-93.2, -82.4)]], [-79.0, -44.0, [Vector2(-78.6, -49.6)]]]:
		var at := StreetKit.along_x(row[0], row[1], 102.5, -1.0)
		street.clutter(at, row[1] - row[0], (row[2] as Array).map(func(d: Vector2) -> Vector2: return Vector2(row[1] - d.y, row[1] - d.x)), 0.7)


## Lane A and Lane B: faces hung before the shells, closed ground floors, the walk-ups' street doors.
func _lanes() -> void:
	_storeys(3.3)
	# Lane A, west side: the FamiWay's house stands back, clear of its sign
	_front_z(99.0 - OVER, 105.0, -44.0, 1.0, 3, 6, {"clutter": 0.3, "doors": [[105.0 - 102.5, 105.0 - 99.0 + OVER, ""]]})   # the arcade opens on the lane
	_front_z(105.0, 115.0, -43.985, 1.0, 3, 8,   # before the shop's own wall, which goes on up behind its sign
		 {"over": 0.03, "row": false, "kind": "gate", "clear": Vector2(0.4, 9.6)})
	_front_z(115.0, 124.5, -44.0, 1.0, 3, 1, {"clutter": 0.0})
	_front_z(124.5, 134.0, -44.0, 1.0, 3, 2, {"clutter": 0.0})
	_front_z(134.0, 145.0 + OVER, -44.0, 1.0, 3, 7, {"clutter": 0.0, "doors": [[0.0, OVER, ""]]})
	street.corner_post(Vector2(-44.0, 145.0), Vector2(-43.78, 145.22), 7)
	# Lane B, north side: the backs of the houses on Xinyi Road
	for p : Array in [[-108.0, -99.0, 4, 5], [-99.0, -90.5, 4, 0], [-90.5, -82.0, 4, 2], [-79.0, -70.5, 3, 10], [-70.5, -61.5, 3, 3], [-61.5, -52.5, 3, 11], [-52.5, -44.0, 3, 7]]:
		_front_x(p[0], p[1], 145.0, 1.0, p[2], p[3], {"clutter": 0.7})
	_storeys(3.0)
	# Lane B, south side: the walk-up, red tiles, two street doors (x -90, -62)
	for p : Array in [[-108.0, -101.0, 1, []], [-101.0, -94.0, 1, []], [-94.0, -86.0, 1, [-90.0]], [-86.0, -77.0, 4, []], [-77.0, -67.5, 1, []], [-67.5, -56.5, 1, [-62.0]], [-56.5, -46.0, 4, []]]:
		var doors := (p[3] as Array).map(func(d: float) -> Array: return [p[1] - d - 0.95, p[1] - d + 0.95, "gate"])   # local x runs west on a front to the north
		_front_x(p[0], p[1], 155.0, -1.0, 5, p[2], {"bare_roof": true, "doors": doors, "clutter": 0.7})
	# Lane A, west side beyond Lane B: the walk-up's east end, the shrine against it
	_front_z(155.0 - OVER, 165.0, -46.0, 1.0, 5, 1, {"bare_roof": true, "clutter": 0.8, "doors": [[10.0, 10.0 + OVER, ""]]})
	street.corner_post(Vector2(-46.0, 154.78), Vector2(-45.78, 155.0), 1)
	_front_z(165.0, 175.5, -46.0, 1.0, 5, 4, {"bare_roof": true, "clutter": 0.8})
	_front_z(175.5, 188.0, -46.0, 1.0, 5, 1, {"bare_roof": true, "doors": [[188.0 - 187.2, 188.0 - 184.8, ""]], "clutter": 0.4})
	# The safehouse's walk-up: its street door on Lane A (z 160); the flat's open balcony on the fourth floor looks at Taipei 101
	_front_z(155.0 - OVER, 165.0, -34.0, -1.0, 4, 3, {"bare_roof": true, "doors": [[0.0, OVER, ""], [160.0 - 155.0 + OVER - 0.95, 160.0 - 155.0 + OVER + 0.95, "gate"]], "clutter": 0.4})
	street.corner_post(Vector2(-34.22, 154.78), Vector2(-34.0, 155.0), 3)
	_front_z(165.0, 176.0, -34.0, -1.0, 4, 9, {"bare_roof": true, "clutter": 0.7})
	_front_x(-34.0, -23.7, 155.0, -1.0, 4, 3, {"bare_roof": true, "clutter": 0.7})
	_front_x(-23.7, -12.0, 155.0, -1.0, 3, 9, {"bare_roof": true, "clutter": 0.7})


## The walls nobody dressed: the alley's two sides, the backs.
func _side_walls() -> void:
	_storeys(3.3)
	street.gable(StreetKit.along_z(102.5, 145.0, -82.0, 1.0), 42.5, GROUND + 13.2, "", "raw", [Vector2(145.0 - 128.8, 145.0 - 127.2)])
	street.gable(StreetKit.along_z(102.5, 145.0, -79.0, -1.0), 42.5, GROUND + 9.9, "", "tin_green")
	street.gable(StreetKit.along_z(99.0, 145.0, -108.0, -1.0), 46.0, GROUND + 13.2, "w_estate", "paint_cream")
	_storeys(3.0)
	street.gable(StreetKit.along_z(155.0, 188.0, -108.0, -1.0), 33.0, GROUND + 15.0, "", "tin_blue")
	street.gable(StreetKit.along_x(-108.0, -46.0, 188.0, 1.0), 62.0, GROUND + 15.0, "", "raw")
	street.gable(StreetKit.along_x(-34.0, -12.0, 176.0, 1.0), 22.0, GROUND + 12.0, "", "paint_green")
	street.gable(StreetKit.along_z(155.0, 176.0, -12.0, 1.0), 21.0, GROUND + 12.0, "w_thanks", "raw")


## Under Xinyi Road's arcades: shutters down, one half up (someone ducked under), glass doors where the shop never got to shut.
func _shutters() -> void:
	for i in XinyiSouthDressing.SHUTTERS.size():
		var s : Array = XinyiSouthDressing.SHUTTERS[i]
		var w : float = s[1] - s[0]
		var state : String = XinyiSouthDressing.SHUTTER_STATE[i]
		var at := StreetKit.along_x(s[0], s[1], XinyiSouthDressing.ARCADE_WALL_Z, -1.0)
		var n := maxi(1, roundi(w / 3.2))
		for k in n:
			var mid := w * (k + 0.5) / n
			var wide := w / n / 3.0
			if state != "down":
				street.part("shopfront" if (i + k) % 2 else "shopfront_b", StreetKit.at_wall(at, mid, GROUND, 0.05) * Transform3D(Basis.from_scale(Vector3(wide, 1.0, 1.0)), Vector3.ZERO), Color.WHITE, 0.2)
			if state == "open":   # rolled up: only its box and the edge of the shutter show
				street._box(at, "tin_grey", Vector3(mid - wide * 1.5, GROUND + 2.70, 0.0), Vector3(mid + wide * 1.5, GROUND + 3.02, 0.28))
			else:
				var up := 1.12 if state == "half" else 0.0
				street.part("shutter", StreetKit.at_wall(at, mid, GROUND + up, 0.10) * Transform3D(Basis.from_scale(Vector3(wide, (2.75 - up) / 2.75, 1.0)), Vector3.ZERO), StreetKit.SHUTTER[(i * 2 + k) % StreetKit.SHUTTER.size()], 0.35)
				if state == "down" and k == 0:
					street.sign_at(street.next_sign("poster"), StreetKit.at_wall(at, mid + 0.5, GROUND + 1.55, 0.14), 0.006)


func _roof_y(building: String) -> float:
	var b : Dictionary = XinyiSouthBuilder.BUILDINGS[building]
	return GROUND + b.storeys * b.storey_h + 0.3


func _rooftops() -> void:
	for s : Array in SHEDS:
		var c : Vector2 = s[1]
		var size : Vector3 = s[2]
		var y := _roof_y(s[0])
		street.part("shed_tin", Transform3D(Basis.from_scale(Vector3(size.x / 4.3, size.y / 2.5, size.z / 3.1)), Vector3(c.x, y, c.y + size.z * 0.5)), s[3], 0.5)
		if s[0] == "apartment":
			_solid.solid_box("corrugated_blue", Vector3(c.x, y + size.y * 0.5, c.y), size)
		street.part("pots_row", Transform3D(Basis.IDENTITY, Vector3(c.x - 0.6, y, c.y + size.z * 0.5 + 0.7)), Color.WHITE, 0.4)
		street.part("antenna", Transform3D(Basis(Vector3.UP, c.x), Vector3(c.x + size.x * 0.5 + 0.8, y, c.y - 0.8)), Color.WHITE, 0.5)
	for t : Array in TANKS:
		var c : Vector2 = t[1]
		var y := _roof_y(t[0])
		street.part("tank", Transform3D(Basis(Vector3.UP, c.y), Vector3(c.x, y, c.y)), Color.WHITE, 0.4)
		if t[0] == "apartment":
			_solid.solid_box("steel_brushed", Vector3(c.x, y + 1.15, c.y), Vector3(1.15, 2.3, 1.15))
	# The walk-up's roof garden, by the stairhead
	var ry := _roof_y("apartment")
	for k in 4:
		street.part(["pots_row", "bush", "tree_roof", "pots_row"][k], Transform3D(Basis.IDENTITY, Vector3(-84.0 + k * 2.6, ry, 156.0)), Color.WHITE, 0.4)
	street.part("roof_frame", Transform3D(Basis.IDENTITY, Vector3(-81.0, ry, 160.6)), StreetKit.TIN[0], 0.5)


## The lamps' poles, their wires; brackets on the fronts and in the alley.
func _poles() -> void:
	_storeys(3.3)
	var lines := {}
	for lamp : Array in XinyiSouthDressing.LAMPS:
		var p := Vector3((lamp[0] as Vector2).x, GROUND, (lamp[0] as Vector2).y)
		var arm : Vector3 = lamp[1]
		if lamp.size() > 3:
			street.part("lamp", Transform3D(Basis(Vector3.UP, atan2(arm.x, arm.z)), p + Vector3(0, lamp_y(lamp), 0) + arm * 0.10), Color.WHITE, 0.3)
			continue
		if !lines.has(arm):
			lines[arm] = []
		(lines[arm] as Array).append(p)
	for arm : Vector3 in lines:
		var feet : Array = lines[arm]
		feet.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x + a.z < b.x + b.z)
		street.side_line(feet, arm, true, lamp_y([]))
	for c : Array in [[Vector3(-42.9, 7.4, 104.0), Vector3(-35.6, 7.0, 105.0)], [Vector3(-42.9, 6.9, 128.0), Vector3(-35.6, 7.0, 140.0)], [Vector3(-42.9, 8.2, 138.0), Vector3(-35.6, 7.0, 140.0)],
			[Vector3(-81.9, 9.0, 120.0), Vector3(-79.1, 8.6, 122.0)], [Vector3(-81.9, 7.0, 134.0), Vector3(-79.1, 6.6, 133.0)], [Vector3(-35.1, 8.2, 158.0), Vector3(-44.9, 7.8, 156.0)]]:
		for k in 3:
			street.cable(c[0] + Vector3(0, k * 0.16, 0), c[1] + Vector3(0, k * 0.11, 0), 0.35 + 0.12 * k, 0.010 + 0.004 * k)


## Paint on the lanes, patches, drains.
func _road() -> void:
	var y := GROUND + XinyiSouthBuilder.OVERLAY_MARKING_Y
	var green := Color(0.16, 0.36, 0.25)
	var white := Color(0.80, 0.79, 0.74)
	var yellow := Color(0.86, 0.64, 0.14)
	var red := Color(0.70, 0.16, 0.12)
	for r : Rect2 in GREEN_LANES:   # in lengths, so the wear is not one long picture
		var along_x := r.size.x > r.size.y
		var n := maxi(1, int(maxf(r.size.x, r.size.y) / 6.0))
		for k in n:
			var size := Vector2(r.size.x / n, r.size.y) if along_x else Vector2(r.size.x, r.size.y / n)
			street.mark("", Vector3(r.position.x + size.x * (k + 0.5) if along_x else r.get_center().x, GROUND + XinyiSouthBuilder.OVERLAY_GREEN_Y,
				r.get_center().y if along_x else r.position.y + size.y * (k + 0.5)), 0.0, green, size, 0.93)
	for k in 14:   # Lane A's edge lines
		for x : float in [XinyiSouthBuilder.LANE_A.position.x + 0.15, XinyiSouthBuilder.LANE_A.end.x - 0.15]:
			street.mark("", Vector3(x, y, 102.2 + k * 6.5), 0.0, red if x < -40.0 and (k == 0 or k == 6) else white, Vector2(0.12, 6.4), 0.8)
	for k in 15:   # Lane B's
		for z : float in [XinyiSouthBuilder.LANE_B.position.y + 0.15, XinyiSouthBuilder.LANE_B.end.y - 0.15]:
			var x := -106.5 + k * 6.6
			if absf(x + 40.0) > 7.0:
				street.mark("", Vector3(x, y, z), 0.0, white, Vector2(6.5, 0.12), 0.75)
	for m : Array in [["慢", Vector3(-40.0, y, 108.0), 0.0, white], ["30", Vector3(-41.6, y, 158.5), PI, yellow], ["停", Vector3(-38.3, y, 143.0), 0.0, white], ["慢", Vector3(-58.0, y, 150.0), PI * 0.5, white],
			["停", Vector3(-48.5, y, 151.0), PI * 0.5, white], ["30", Vector3(-96.0, y, 150.0), -PI * 0.5, yellow], ["arrow", Vector3(-38.2, y, 128.0), 0.0, white], ["arrow", Vector3(-23.0, y, 104.5), PI, white]]:
		street.mark(m[0], m[1], m[2], m[3])
	for k in 6:   # the junction's yellow net
		if k < 4:
			street.mark("hatch", Vector3(-41.0 + (k % 2) * 2.0, y, 149.0 + float(k / 2) * 2.0), 0.0, yellow)
	for k in 26:   # where the road was opened and mended
		var a := float(absi(hash(k * 7919 + 5)) % 1000) / 1000.0
		var b := float(absi(hash(k * 104729 + 11)) % 1000) / 1000.0
		var lane_a := k % 2 == 0
		var at := Vector3(lerpf(-42.6, -37.6, a), GROUND + XinyiSouthBuilder.OVERLAY_LANE_B_Y + 0.004, lerpf(104.0, 187.0, b)) if lane_a else Vector3(lerpf(-106.0, -14.0, b), GROUND + XinyiSouthBuilder.OVERLAY_LANE_B_Y + 0.004, lerpf(148.6, 151.4, a))
		var size := Vector2(lerpf(0.8, 1.9, b), lerpf(1.0, 6.0, a))
		street.mark("", at, 0.0, Color(0.055, 0.055, 0.058) if k % 3 else Color(0.15, 0.147, 0.14), size if lane_a else Vector2(size.y, size.x), 0.95)
	for k in 8:
		street.part("drain", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-36.55, GROUND + 0.02, 104.0 + k * 11.0)), Color.WHITE, 0.6)
		street.part("drain", Transform3D(Basis.IDENTITY, Vector3(-104.0 + k * 11.6, GROUND + 0.03, 146.72)), Color.WHITE, 0.6)
	for h : Vector2 in [Vector2(-40.6, 116.0), Vector2(-39.2, 137.0), Vector2(-40.4, 170.0), Vector2(-68.0, 149.4), Vector2(-91.0, 150.6), Vector2(-24.0, 150.2)]:
		street.part("manhole", Transform3D(Basis.IDENTITY, Vector3(h.x, GROUND + 0.034, h.y)), Color.WHITE, 0.6)


## A tiny Earth God shrine against the walk-up's east end, facing Lane A.
func _shrine() -> void:
	var b := Vector3(SHRINE.x, GROUND, SHRINE.z)
	var top := b + Vector3(0, 0.7, 0)
	var turn := Basis(Vector3.UP, PI * 0.5)   # its front to +x
	_solid.set_material("shrine_stone", StreetKit.wall_material("raw"))
	_solid.set_material("shrine_red", StreetKit.wall_material("oxblood"))
	_solid.box("shrine_stone", b + Vector3(0, 0.35, 0), Vector3(1.3, 0.7, 1.4))
	_solid.box("shrine_red", top + Vector3(-0.5, 0.55, 0), Vector3(0.1, 1.1, 1.2))
	for z : float in [-0.55, 0.55]:
		_solid.box("shrine_red", top + Vector3(0, 0.55, z), Vector3(1.1, 1.1, 0.1))
	street.part("temple_roof", Transform3D(turn * Basis.from_scale(Vector3(0.175, 0.24, 0.26)), top + Vector3(0.0, 1.10, 0)), Color.WHITE, 0.25)
	street.part("temple_beam", Transform3D(turn * Basis.from_scale(Vector3(0.12, 0.30, 0.4)), top + Vector3(0.52, 0.96, 0)), Color.WHITE, 0.25)
	street.part("altar", Transform3D(turn * Basis.from_scale(Vector3(0.44, 0.36, 0.5)), top + Vector3(-0.22, 0, 0)), Color.WHITE, 0.2)
	street.part("censer", Transform3D(turn * Basis.from_scale(Vector3.ONE * 0.30), top + Vector3(0.40, 0, 0)), Color.WHITE, 0.3)
	for z : float in [-0.52, 0.52]:
		street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 0.62), top + Vector3(0.66, 1.10, z)), 1.0)
	street.sign_at("p_couplet", Transform3D(turn, top + Vector3(0.56, 0.50, -0.55)), 0.01, 0.55)
	street.sign_at("p_couplet", Transform3D(turn, top + Vector3(0.56, 0.50, 0.55)), 0.01, 0.55)


## Five claw machines in the arcade, west of the 7GO (WP-216; what is in the one that is still lit is SmallJokes'). Here, so that the walking mesh knows them;
## between the 7GO and Lane A they stood in everybody's way.
func _claw_row() -> void:
	for k in SmallJokes.CLAWS.size():
		var at : Vector3 = SmallJokes.CLAWS[k]
		street.part("claw_machine" if k == SmallJokes.LIT and !GameMode.is_free_roam() else "claw_machine_off", Transform3D(Basis(Vector3.UP, PI), at), Color.WHITE, 0.1)
		_solid.solid_box("steel_brushed", at + Vector3(0, 0.98, 0), Vector3(0.82, 1.96, 0.78))


## Post boxes on Xinyi Road (green: ordinary mail, red: express), a hydrant, the telecom cabinet, mirrors at the blind corners.
func _corner() -> void:
	var to_road := Basis(Vector3.UP, PI)
	for k in 2:
		var b := Vector3(MAILBOXES.x + 0.75 * k, GROUND, MAILBOXES.z)
		street.part("postbox", Transform3D(to_road, b), Color(0.10, 0.38, 0.20) if k == 0 else Color(0.70, 0.11, 0.08), 0.25)
		_solid.solid_box("steel_brushed", b + Vector3(0, 0.58, 0), Vector3(0.55, 1.16, 0.45))
	for m : Array in MIRRORS:
		var d : Vector3 = m[1]
		street.part("mirror", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), Vector3((m[0] as Vector3).x, GROUND, (m[0] as Vector3).z)), Color.WHITE, 0.3)
	street.part("hydrant", Transform3D(Basis(Vector3.UP, PI), Vector3(-83.0, GROUND, 98.4)), Color.WHITE, 0.4)
	street.part("cabinet", Transform3D(Basis(Vector3.UP, PI), Vector3(-77.9, GROUND, 98.5)), Color.WHITE, 0.4)
	_solid.solid_box("steel_brushed", Vector3(-77.9, GROUND + 0.68, 98.5), Vector3(0.9, 1.36, 0.5))


## The car park behind its hoarding, the yard walls at the lanes' ends.
func _yards() -> void:
	var lot := XinyiSouthBuilder.LOT
	# By the gate (x -26..-20): the sign, a drinks machine, what keeps the way free
	street._box(Transform3D.IDENTITY, "tin_grey", Vector3(-26.65, GROUND, 99.45), Vector3(-26.55, 3.9, 99.55))
	street.sign_at("b_parking", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-26.6, 3.4, 99.05)), 0.18, 1.3)
	street.part("vending", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-35.45, GROUND, 101.4)), Color.WHITE, 0.2)
	_solid.solid_box("steel_brushed", Vector3(-35.45, GROUND + 0.95, 101.4), Vector3(0.74, 1.9, 1.0))
	street.part("barricade", Transform3D(Basis(Vector3.UP, 0.3), Vector3(-25.1, GROUND, 100.4)), Color.WHITE, 0.4)
	street.part("cone", Transform3D(Basis.IDENTITY, Vector3(-20.7, GROUND, 100.2)), Color.WHITE, 0.4)
	for k in 6:   # weeds and creepers along the hoardings
		street.part("vine", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(lot.position.x + 0.16, GROUND + 1.9, 106.0 + k * 6.6)), Color.WHITE, 0.5)
		if k % 2 == 0:
			street.part("pots_row", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(lot.position.x + 0.5, GROUND, 109.0 + k * 6.0)), Color.WHITE, 0.5)
	# What hangs over the yard walls: south (z 190), east (x -10), west (x -110.5)
	for k in 9:
		street.part("vine", Transform3D(Basis(Vector3.UP, PI), Vector3(-104.0 + k * 11.3, GROUND + 2.62, 189.98)), Color.WHITE, 0.5)
		street.part("vine", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-10.02, GROUND + 2.62, 104.0 + k * 9.4)), Color.WHITE, 0.5)
	street.gable(StreetKit.along_x(-44.0, -36.0, 189.98, -1.0), 8.0, 2.4, "", "raw")
	for z : float in [148.4, 151.2]:
		street.part("vine", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-110.48, GROUND + 2.62, z)), Color.WHITE, 0.5)
		street.part("vine", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-10.02, GROUND + 2.62, z)), Color.WHITE, 0.5)
	street.sign_at("p_moving", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-110.46, GROUND + 1.6, 150.0)), 0.01)
	street.part("bags", Transform3D(Basis(Vector3.UP, 1.2), Vector3(-109.8, GROUND, 152.4)), Color.WHITE, 0.4)
