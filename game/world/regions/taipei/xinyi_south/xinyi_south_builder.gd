class_name XinyiSouthBuilder
extends Node3D
## Builds the Xinyi South district blockout (WP-032; layout in PLAN.md next to this file): lanes, qilou
## arcades, four building shells with door openings, a fenced parking lot, scooter parking, perimeter
## walls and wrecks. Procedural with MeshKit and the Taipei 101 materials; blockout quality.
## Interiors: WP-033 (FamiWay store), WP-034 (apartment, commercial); safehouse unit: WP-035.

const GROUND := T101SiteLayout.SIDEWALK_HEIGHT
const DISTRICT := Rect2(-110.0, 95.0, 100.0, 95.0)
const LANE_A := Rect2(-44.0, 95.0, 8.0, 95.0)
const LANE_B := Rect2(-110.0, 147.0, 100.0, 6.0)
const ALLEY_C := Rect2(-82.0, 99.0, 3.0, 46.0)
const LOT := Rect2(-36.0, 99.0, 26.0, 46.0)
const START := Vector3(-40.0, GROUND, 150.0)
const ARCADE_DEPTH := 3.5
const WALL := 0.25

## Building shells. Doors: side (n/s/e/w), t = centre along the side (x for n/s, z for e/w), w, h.
const BUILDINGS := {
	"commercial": {"rect": Rect2(-108.0, 99.0, 26.0, 46.0), "storeys": 4, "storey_h": 3.3, "mat": "xs_tile_cream", "arcade": true,
		"doors": [{"side": "n", "t": -95.0, "w": 1.6, "h": 2.4}, {"side": "e", "t": 128.0, "w": 1.2, "h": 2.2}]},
	"store": {"rect": Rect2(-79.0, 99.0, 35.0, 46.0), "storeys": 3, "storey_h": 3.3, "mat": "xs_plaster", "arcade": true,
		# Shop fronts the store kit fills: 7GO on Xinyi Rd under the arcade (WP-114), FamiWay on Lane A (WP-033b).
		"doors": [{"side": "n", "t": -67.5, "w": 11.0, "h": 3.25}, {"side": "e", "t": 110.0, "w": 9.0, "h": 3.25}],
		# Over the FamiWay the house front stands back, clear of the store's sign: the street kit builds it (WP-208).
		"openings": [{"side": "e", "storey": 1, "t0": 105.0, "t1": 115.0, "y0": 0.015, "y1": 6.6}]},
	"apartment": {"rect": Rect2(-108.0, 155.0, 62.0, 33.0), "storeys": 5, "storey_h": 3.0, "mat": "xs_tile_red", "arcade": false,
		"doors": [{"side": "n", "t": -90.0, "w": 1.2, "h": 2.2}, {"side": "n", "t": -62.0, "w": 1.2, "h": 2.2}],
		"roof_holes": [Rect2(-91.8, 155.0, 3.6, 6.45)]},  # west stairwell to the roof (WP-034, ApartmentInterior)
	"safehouse": {"rect": Rect2(-34.0, 155.0, 22.0, 21.0), "storeys": 4, "storey_h": 3.0, "mat": "xs_mosaic", "arcade": false,
		"doors": [{"side": "w", "t": 160.0, "w": 1.2, "h": 2.2}], "roof_access": true,
		# Open 4F balcony of the safehouse flat facing Taipei 101 (WP-035, SafehouseInterior): storey-relative heights.
		"openings": [{"side": "n", "storey": 3, "t0": -23.4, "t1": -12.55, "y0": 1.0, "y1": 3.0}]},
}

var _kit : MeshKit
var _visual : MeshKit
var _body : StaticBody3D
var door_points : Dictionary = {} ## "building:i" -> door centre on the ground (outside face)


func _ready() -> void:
	build()


func build() -> void:
	for c in get_children():
		c.queue_free()
	door_points.clear()
	_kit = MeshKit.new()
	_kit.hides = true
	_kit.log_boxes = true   # facades for the interior layout audit (WP-136)
	_visual = MeshKit.new()
	_visual.collide = false
	# Facades: 二丁掛 tiles, mosaic and plaster with grime (WP-132, D-094); the old keys stay for the skyline.
	var keys := ["xs_tile_cream", "xs_plaster", "xs_tile_red", "xs_mosaic", "arcade_tiles", "neighbour_concrete", "stone_beige", "neighbour_tile_red", "neighbour_stone", "neighbour_glass_silver",
		"concrete", "concrete_dark", "asphalt", "paving_dark", "road_marking", "black_metal", "steel_brushed", "structure"]
	T101Materials.apply(_kit, keys)
	T101Materials.apply(_visual, keys)
	# The tiles of the street kit (WP-208), rain-streaked from each building's own storeys.
	for w : Array in [["xs_tile_cream", "cream_long", 3.3], ["xs_plaster", "grey_square", 3.3], ["xs_tile_red", "oxblood", 3.0], ["xs_mosaic", "white_mosaic", 3.0], ["yard_wall", "raw", 3.0], ["hoarding", "tin_green", 3.0]]:
		_kit.set_material(w[0], StreetKit.wall_material(w[1], GROUND + float(w[2]), w[2], GROUND))
	_body = StaticBody3D.new()
	_body.name = "XinyiSouthColliders"
	add_child(_body)
	# Floor at pavement level for the district navmesh (the block pavement is not under this node).
	T101Escalator._add_box(_body, Transform3D(Basis.IDENTITY, Vector3(DISTRICT.get_center().x, GROUND - 0.05, DISTRICT.get_center().y)),
		Vector3(DISTRICT.size.x, 0.1, DISTRICT.size.y))
	_surfaces()
	for id in BUILDINGS:
		_building(id, BUILDINGS[id])
	_parking_lot()
	_perimeter()
	_kit.build_into(self, "XinyiSouthSolid", true, 1)
	_visual.build_into(self, "XinyiSouthDetail", false)
	_scooters()
	_cars()


# ------------------------------------------------------------------------------------------- surfaces

func _overlay(key: String, r: Rect2, y: float) -> void:
	_visual.quad(key, Vector3(r.position.x, y, r.position.y), Vector3(r.end.x, y, r.position.y),
		Vector3(r.end.x, y, r.end.y), Vector3(r.position.x, y, r.end.y), Vector3.UP)


## Heights of the visual ground overlays above the pavement (WP-139). Layers that can overlap are 1.2 cm
## apart: at 1-2 mm (as before) they flickered (z-fighting) beyond about 20 m; 1.2 cm holds to about 90 m.
## Puddles sit just above the lanes; painted strips and lines go over them.
const OVERLAY_Y := 0.012        # lane A, the alley, the lot, the arcade tiles
const OVERLAY_LANE_B_Y := 0.024  # lane B crosses lane A
const PUDDLE_Y := 0.036          # rain puddles (weather)
const OVERLAY_GREEN_Y := 0.048   # green pedestrian strips (street kit)
const OVERLAY_MARKING_Y := 0.06  # painted lines; small spills


func _surfaces() -> void:
	var y := GROUND + OVERLAY_Y
	_overlay("asphalt", LANE_A, y)
	_overlay("asphalt", LANE_B, GROUND + OVERLAY_LANE_B_Y)
	_overlay("concrete_dark", ALLEY_C, y)
	_overlay("asphalt", LOT, y)
	# Parking bays on the east side of the lot (cars perpendicular to the wall).
	for i in 9:
		var z := LOT.position.y + 3.0 + i * 2.7
		_overlay("road_marking", Rect2(LOT.end.x - 5.5, z, 5.3, 0.1), GROUND + OVERLAY_MARKING_Y)


# ------------------------------------------------------------------------------------------- buildings

## Axis-aligned wall piece on one side of [param r]: along t from t0 to t1, height y0..y1.
func _wall(kit: MeshKit, key: String, side: String, r: Rect2, line_offset: float, t0: float, t1: float, y0: float, y1: float) -> void:
	if t1 - t0 < 0.01 or y1 - y0 < 0.01:
		return
	match side:
		"n":
			var z := r.position.y + line_offset + WALL * 0.5
			kit.box(key, Vector3((t0 + t1) * 0.5, (y0 + y1) * 0.5, z), Vector3(t1 - t0, y1 - y0, WALL))
		"s":
			var z := r.end.y - WALL * 0.5
			kit.box(key, Vector3((t0 + t1) * 0.5, (y0 + y1) * 0.5, z), Vector3(t1 - t0, y1 - y0, WALL))
		"w":
			var x := r.position.x + WALL * 0.5
			kit.box(key, Vector3(x, (y0 + y1) * 0.5, (t0 + t1) * 0.5), Vector3(WALL, y1 - y0, t1 - t0))
		"e":
			var x := r.end.x - WALL * 0.5
			kit.box(key, Vector3(x, (y0 + y1) * 0.5, (t0 + t1) * 0.5), Vector3(WALL, y1 - y0, t1 - t0))


func _building(id: String, b: Dictionary) -> void:
	var r : Rect2 = b.rect
	var n : int = b.storeys
	var sh : float = b.storey_h
	var key : String = b.mat
	var top := GROUND + n * sh
	var arcade : bool = b.arcade
	var g_top := GROUND + sh # ground storey top
	var front_off := ARCADE_DEPTH if arcade else 0.0 # ground-floor north wall set back under the arcade
	for side in ["n", "s", "e", "w"]:
		var along_x : bool = side == "n" or side == "s"
		var t_min : float = r.position.x if along_x else r.position.y + WALL
		var t_max : float = r.end.x if along_x else r.end.y - WALL
		# Ground floor with door openings.
		var gt_min := t_min
		if !along_x and arcade:
			gt_min = r.position.y + front_off + WALL
		var openings : Array = []
		var i := 0
		for d in b.doors:
			if d.side == side:
				openings.append([d.t - d.w * 0.5, d.t + d.w * 0.5, d.h])
				door_points["%s:%d" % [id, i]] = _door_point(r, side, d.t, side == "n" and arcade)
			i += 1
		openings.sort_custom(func(a, c): return a[0] < c[0])
		var cursor := gt_min
		for o in openings:
			_wall(_kit, key, side, r, front_off if side == "n" else 0.0, cursor, o[0], GROUND, g_top)
			_wall(_kit, key, side, r, front_off if side == "n" else 0.0, o[0], o[1], GROUND + o[2], g_top)
			cursor = o[1]
		_wall(_kit, key, side, r, front_off if side == "n" else 0.0, cursor, t_max, GROUND, g_top)
		# Upper storeys: walls on the outer line, around any openings (balconies, WP-035).
		var ups : Array = _openings(b, side, sh)
		var c2 := t_min
		for o in ups:
			_wall(_kit, key, side, r, 0.0, c2, o.t0, g_top, top)
			_wall(_kit, key, side, r, 0.0, o.t0, o.t1, g_top, o.y0)
			_wall(_kit, key, side, r, 0.0, o.t0, o.t1, o.y1, top)
			c2 = o.t1
		_wall(_kit, key, side, r, 0.0, c2, t_max, g_top, top)
	if arcade:
		# Qilou: columns on the outer line and the arcade ceiling (underside of the first floor).
		var x := r.position.x + 0.3
		while x <= r.end.x - 0.3:
			_kit.box(key, Vector3(x, (GROUND + g_top) * 0.5, r.position.y + 0.3), Vector3(0.5, g_top - GROUND, 0.5))
			x += 4.0
		# Its top stays 3 cm under the 2F floor (WP-140: the two were coplanar and flickered inside on 2F).
		_kit.box(key, Vector3(r.get_center().x, g_top - 0.18, r.position.y + front_off * 0.5), Vector3(r.size.x, 0.3, front_off))
		var ay := GROUND + OVERLAY_Y
		_visual.quad("arcade_tiles", Vector3(r.position.x, ay, r.position.y), Vector3(r.end.x, ay, r.position.y),   # tiled qilou floor (WP-132)
			Vector3(r.end.x, ay, r.position.y + front_off), Vector3(r.position.x, ay, r.position.y + front_off), Vector3.UP)
	# Roof slab (around any stair holes) and parapet.
	var holes : Array = b.get("roof_holes", [])
	var rs := r.grow(-0.02)   # WP-140: the slab edge 2 cm inside the facade (it was in its plane)
	if holes.is_empty():
		_kit.box("concrete", Vector3(rs.get_center().x, top + 0.15, rs.get_center().y), Vector3(rs.size.x, 0.3, rs.size.y))
	else:
		var h : Rect2 = holes[0]  # one hole per building is enough for now
		for part in [Rect2(rs.position.x, rs.position.y, h.position.x - rs.position.x, rs.size.y),
				Rect2(h.end.x, rs.position.y, rs.end.x - h.end.x, rs.size.y),
				Rect2(h.position.x, rs.position.y, h.size.x, h.position.y - rs.position.y),
				Rect2(h.position.x, h.end.y, h.size.x, rs.end.y - h.end.y)]:
			if part.size.x > 0.01 and part.size.y > 0.01:
				_kit.box("concrete", Vector3(part.get_center().x, top + 0.15, part.get_center().y), Vector3(part.size.x, 0.3, part.size.y))
	var p_top := top + 0.3 + 1.1
	_kit.box(key, Vector3(r.get_center().x, (top + p_top) * 0.5, r.position.y + 0.1), Vector3(r.size.x, p_top - top, 0.2))
	_kit.box(key, Vector3(r.get_center().x, (top + p_top) * 0.5, r.end.y - 0.1), Vector3(r.size.x, p_top - top, 0.2))
	_kit.box(key, Vector3(r.position.x + 0.1, (top + p_top) * 0.5, r.get_center().y), Vector3(0.2, p_top - top, r.size.y))
	_kit.box(key, Vector3(r.end.x - 0.1, (top + p_top) * 0.5, r.get_center().y), Vector3(0.2, p_top - top, r.size.y))
	if b.get("roof_access", false):
		# Stair bulkhead with a door facing north (towards Taipei 101) and a water tank, as on most walk-ups.
		var bc := Vector3(r.end.x - 3.0, top + 0.3, r.end.y - 3.0)
		_kit.box(key, bc + Vector3(0, 1.3, 0), Vector3(3.2, 2.6, 3.2))
		_visual.box("black_metal", bc + Vector3(0, 1.1, -1.62), Vector3(1.0, 2.1, 0.05))
		_kit.cylinder("steel_brushed", Vector3(r.position.x + 3.0, top + 0.3, r.end.y - 3.0), 1.1, 1.1, 2.2)


## Openings in the upper walls on [param side] of building [param b], absolute heights, sorted along the side.
func _openings(b: Dictionary, side: String, sh: float) -> Array:
	var out := []
	for o in b.get("openings", []):
		if o.side == side:
			var base : float = GROUND + o.storey * sh
			out.append({"t0": o.t0, "t1": o.t1, "y0": base + o.y0, "y1": base + o.y1})
	out.sort_custom(func(a, c): return a.t0 < c.t0)
	return out


func _door_point(r: Rect2, side: String, t: float, under_arcade: bool) -> Vector3:
	match side:
		"n":
			return Vector3(t, GROUND, r.position.y - 0.6 + (ARCADE_DEPTH if under_arcade else 0.0))
		"s":
			return Vector3(t, GROUND, r.end.y + 0.6)
		"w":
			return Vector3(r.position.x - 0.6, GROUND, t)
	return Vector3(r.end.x + 0.6, GROUND, t)


# ------------------------------------------------------------------------------------------- lot, walls

## Round the car park: a hoarding of green corrugated sheet (鐵皮圍籬).
func _fence(a: Vector2, b: Vector2) -> void:
	_kit.wall("hoarding", a, b, GROUND, GROUND + 1.85, 0.05)
	var d := a.distance_to(b)
	var steps := int(d / 2.5)
	for i in steps + 1:
		var p := a.lerp(b, float(i) / maxf(steps, 1))
		_kit.box("steel_brushed", Vector3(p.x, GROUND + 0.96, p.y), Vector3(0.07, 1.92, 0.07))


func _parking_lot() -> void:
	var l := LOT
	# North fence with a 6 m gate on Xinyi Rd; west fence along Lane A; south fence along Lane B.
	_fence(Vector2(l.position.x, l.position.y + 0.2), Vector2(-26.0, l.position.y + 0.2))
	_fence(Vector2(-20.0, l.position.y + 0.2), Vector2(l.end.x, l.position.y + 0.2))
	_fence(Vector2(l.position.x + 0.1, l.position.y), Vector2(l.position.x + 0.1, l.end.y))
	_fence(Vector2(l.position.x, l.end.y - 0.2), Vector2(l.end.x, l.end.y - 0.2))


func _perimeter() -> void:
	var h := GROUND + 2.6
	# West (behind the commercial and apartment buildings), with a short return closing the slot to the sidewalk.
	_kit.box("yard_wall", Vector3(-110.65, (GROUND + h) * 0.5, 144.5), Vector3(0.3, h - GROUND, 91.0))
	_kit.box("yard_wall", Vector3(-109.3, (GROUND + h) * 0.5, 99.15), Vector3(2.6, h - GROUND, 0.3))
	# South.
	_kit.box("yard_wall", Vector3(-60.25, (GROUND + h) * 0.5, 190.15), Vector3(101.1, h - GROUND, 0.3))
	# East.
	_kit.box("yard_wall", Vector3(-9.85, (GROUND + h) * 0.5, 144.5), Vector3(0.3, h - GROUND, 91.0))


# ------------------------------------------------------------------------------------------- props

func _scooters() -> void:
	var mesh := TaipeiOutbreakDressing.scooter_mesh(TaipeiOutbreakDressing.scooter_paint())   # WP-135
	var xforms : Array[Transform3D] = []
	# Along the sidewalk in front of the arcades, noses to the kerb (north).
	var x := -106.0
	while x < -48.4:      # (the post boxes stand from -47.7 on: the last one stood in the green one)
		# x -100.3: a street tree and the gang stash (the scooters stood in both; WP-193 scene audit).
		# The trees' beds at x -108.4, -90, -80.9, -62.5 and -53.3 (0250: a red one stood in the last, the police case in the fourth).
		var skip := absf(x + 95.0) < 1.6 or (x > -63.8 and x < -60.2) or (x > -82.5 and x < -78.5) or absf(x + 100.3) < 1.6 or absf(x + 90.0) < 1.15 or absf(x + 53.3) < 1.15
		if !skip:
			xforms.append(Transform3D(Basis(Vector3.UP, PI), Vector3(x, GROUND + 0.33, 97.2)))
		x += 0.9
	# A row on the west side of Lane A, noses to the east.
	var z := 118.0
	while z < 142.0:
		xforms.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-42.8, GROUND + 0.33, z)))
		z += 0.9
	var colours := []
	for i in xforms.size():
		colours.append(TaipeiOutbreakDressing.SCOOTER_COLOURS[(i * 7 + 3) % TaipeiOutbreakDressing.SCOOTER_COLOURS.size()])
		T101Escalator._add_box(_body, xforms[i].translated_local(Vector3(0, 0.15, 0)), Vector3(0.5, 0.95, 1.7))
	# In cells, simply from 34 m on (0249: all of them were drawn in full from anywhere, 0.4 M triangles).
	ChunkedMultiMesh.build(self, "ParkedScooters", mesh, xforms, TaipeiOutbreakDressing.scooter_far(), 26.0, 130.0, 18.0, colours, GeometryInstance3D.SHADOW_CASTING_SETTING_ON)


func _cars() -> void:
	# Cars in the lot (perpendicular to the east wall) and wrecks closing the lane ends.
	var placed := [
		["car_paint_white", Vector3(LOT.end.x - 2.9, GROUND, 104.3), PI * 0.5],
		["car_paint_silver", Vector3(LOT.end.x - 2.9, GROUND, 109.7), PI * 0.5],
		["car_paint_blue", Vector3(LOT.end.x - 2.9, GROUND, 117.8), PI * 0.5],
		["car_paint_black", Vector3(LOT.end.x - 3.2, GROUND, 126.0), PI * 0.42],
		["car_paint_red", Vector3(-104.0, GROUND, 150.0), 0.35],
		["car_paint_white", Vector3(-16.0, GROUND, 150.2), -0.45],
		["car_paint_yellow", Vector3(-39.5, GROUND, 186.5), 1.25],
	]
	for p in placed:
		var mi := MeshInstance3D.new()
		mi.mesh = T101Parking.car_mesh(p[0])
		mi.transform = Transform3D(Basis(Vector3.UP, p[2]), p[1])
		add_child(mi)
		T101Escalator._add_box(_body, mi.transform.translated_local(Vector3(0, 0.75, 0)), Vector3(1.8, 1.5, 4.5))
