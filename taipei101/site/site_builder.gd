@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name T101SiteBuilder
extends Node3D
## Streets and grounds around Taipei 101: asphalt, raised pavements with kerbs, lane markings, zebra
## crossings, the tower's entrance plazas, planters, street trees, lamps, benches, bollards, bus shelters,
## a metro entrance, traffic-signal poles and the basement vehicle ramp.
## Layout from [T101SiteLayout] (named roads; positions estimated where not published).
##
## Repeated props are MultiMeshes (one draw call per prop type); collision uses simple shapes.

@export var build_on_ready := true
@export var tree_spacing := 9.0
@export var lamp_spacing := 27.0
## No tree closer than this to a street lamp (its head would stand in the canopy).
const LAMP_GAP := 4.5

var stats := {}
## Lamp head positions (used by T101Lighting for night lights).
var lamp_positions : Array[Vector3] = []
## Traffic signal heads: {pos, facing, axis} (used by the traffic system).
var signal_heads : Array = []

var _trees : Array[Transform3D] = []
var _lamps : Array[Transform3D] = []
var _bollards : Array[Transform3D] = []
var _benches : Array[Transform3D] = []
var _hedges : Array[Transform3D] = []
var _props_body : StaticBody3D
## Footprints of buildings that bring their own ground floor at pavement height (set by the region before
## the site builds; WP-140): the block surface is left out there.
static var cap_holes : Array[Rect2] = []
## Openings through the whole block surface, pavement included (WP-072: the MRT entrance stair). When set,
## the decorative metro entrance is left out: the region builds the real one.
static var ground_holes : Array[Rect2] = []
## Pavement kept clear of street trees and lamps (WP-073: the night market's gate and its lane's mouth).
static var prop_clear : Array[Rect2] = []
## What the ground inside the blocks is made of, and the parts of it that are paved instead (WP-208: the game's city has lanes there).
static var inner_key := "concrete"
static var inner_paved : Array[Rect2] = []


func _ready() -> void:
	if build_on_ready:
		build()


func build() -> void:
	var t0 := Time.get_ticks_msec()
	for c in get_children():
		c.queue_free()
	_props_body = StaticBody3D.new()
	_props_body.name = "PropColliders"
	add_child(_props_body)

	var ground := MeshKit.new()
	T101Materials.apply(ground, ["asphalt", "paving", "paving_dark", "curb", "road_marking", "road_marking_yellow", "black_metal",
		"grass", "soil", "concrete", "concrete_dark", "granite_dark", "stone_beige", "water"])
	if !inner_paved.is_empty():
		ground.set_material("granite_walk", StreetKit.room_tiles(Color(0.36, 0.35, 0.325), 0.6, Color(0.22, 0.215, 0.20), 1.0, 0.0))
		ground.set_material("paving", StreetKit.room_tiles(Color(0.47, 0.44, 0.385), 0.6, Color(0.30, 0.285, 0.255), 0.9, 0.0))
	var e := T101SiteLayout.EXTENT
	# Roads only (WP-140): under the blocks this plane lay exactly in the plane of the Taipei 101 lobby and
	# mall floors (hidden, but a z-fight waiting to happen).
	for r in T101Rects.subtract(Rect2(-e, -e, 2.0 * e, 2.0 * e), T101SiteLayout.blocks()):
		ground.quad("asphalt", Vector3(r.position.x, 0, r.position.y), Vector3(r.end.x, 0, r.position.y), Vector3(r.end.x, 0, r.end.y), Vector3(r.position.x, 0, r.end.y), Vector3.UP)
	for block in T101SiteLayout.blocks():
		_block(ground, block)
	_markings(ground)
	_ramp(ground)
	ground.build_into(self, "Ground", true, 1)

	var props := MeshKit.new()
	props.collide = false
	T101Materials.apply(props, ["steel_brushed", "black_metal", "glass_clear", "emissive_warm", "emissive_sign_red",
		"emissive_sign_green", "emissive_amber", "wood_dark", "stone_beige", "granite_dark", "foliage", "soil",
		"emissive_sign_blue", "white_paint", "frame_metal"])
	_bus_shelters(props)
	_metro_entrance(props)
	_traffic_signals(props)
	_plaza_features(props)
	props.build_into(self, "StreetProps", false)

	_multimesh("Trees", _tree_mesh(), _trees, _tree_mesh("tree_camphor_far"), _tree_mesh("tree_camphor_dot"))
	_multimesh("Lamps", _lamp_mesh(), _lamps)
	_multimesh("Bollards", _bollard_mesh(), _bollards)
	_multimesh("Benches", _bench_mesh(), _benches)
	_multimesh("Hedges", StreetKit.part_mesh("hedge"), _hedges)
	stats = {"trees": _trees.size(), "lamps": _lamps.size(), "bollards": _bollards.size(),
		"benches": _benches.size(), "build_ms": Time.get_ticks_msec() - t0}


# ---------------------------------------------------------------------------------------------- ground

func _block(kit: MeshKit, r: Rect2) -> void:
	var h := T101SiteLayout.SIDEWALK_HEIGHT
	var outline := T101Plan.rect(r.get_center(), r.size * 0.5)
	# Kerb faces around the block.
	kit.loft("curb", outline, 0.0, outline, h)
	var is_101 := r.has_point(Vector2(0, 0))
	var walk := 6.0
	var inner := Rect2(r.position + Vector2(walk, walk), r.size - Vector2(walk, walk) * 2.0)
	if is_101:
		# Taipei 101 block: everything is paved plaza; ramp cut out of the surface.
		var poly := T101Plan.rect(r.get_center(), r.size * 0.5)
		var ramp := T101SiteLayout.RAMP
		var cut := Geometry2D.clip_polygons(poly, T101Plan.rect(ramp.get_center(), ramp.size * 0.5))
		for p in cut:
			if !Geometry2D.is_polygon_clockwise(p):
				kit.cap("paving", p, h, Vector3.UP)
		_plaza_pattern(kit, r, h)
		_edge_trees_and_lamps(r, h, [Rect2(T101SiteLayout.RAMP.position.x - 4, r.position.y - 1, 17, 8)])
		return
	# Other blocks: pavement ring + inner surface (buildings are placed by T101Neighbours).
	var cuts := ground_holes.filter(func(x: Rect2): return r.intersects(x))
	if cuts.is_empty():
		kit.ring_cap("paving_dark", T101Plan.rect(r.get_center(), r.size * 0.5), T101Plan.rect(inner.get_center(), inner.size * 0.5), h, Vector3.UP)
	else:   # WP-072: the ring in pieces, around the openings
		for q in T101Rects.subtract(r, [inner] + cuts):
			kit.cap("paving_dark", T101Plan.rect(q.get_center(), q.size * 0.5), h, Vector3.UP)
	# WP-140: no surface under the footprints of buildings with their own ground floor (cap_holes): it lay
	# in the plane of their floors and flickered through them.
	var holes := (cap_holes + ground_holes).filter(func(x: Rect2): return inner.intersects(x))
	var paved := inner_paved.filter(func(x: Rect2): return inner.intersects(x))
	if holes.is_empty() and paved.is_empty():
		kit.cap(inner_key, T101Plan.rect(inner.get_center(), inner.size * 0.5), h, Vector3.UP)
	else:
		for q in T101Rects.subtract(inner, holes + paved):
			kit.cap(inner_key, T101Plan.rect(q.get_center(), q.size * 0.5), h, Vector3.UP)
		for g in paved:
			for q in T101Rects.subtract((g as Rect2).intersection(inner), holes):
				kit.cap("granite_walk", T101Plan.rect(q.get_center(), q.size * 0.5), h, Vector3.UP)
	_edge_trees_and_lamps(r, h, prop_clear)


## Paving pattern of the tower plazas: granite bands radiating from the tower (E).
func _plaza_pattern(kit: MeshKit, r: Rect2, h: float) -> void:
	kit.collide = false
	# WP-139: 1 cm above the paving, and the cross bands another 1.2 cm up (they were coplanar and 5 mm up:
	# they flickered where they cross and from afar).
	var y := h + 0.01
	var y2 := h + 0.022
	for i in range(-8, 9):
		var x := i * 7.0
		kit.quad("granite_dark", Vector3(x - 0.3, y, 36), Vector3(x + 0.3, y, 36), Vector3(x + 0.3, y, r.end.y - 0.5), Vector3(x - 0.3, y, r.end.y - 0.5), Vector3.UP)
	for j in range(-10, 11):
		var z := j * 7.0
		if z < r.position.y + 0.5 or z > r.end.y - 0.8:   # inside the block (three bands lay across Xinyi Road until WP-208)
			continue
		kit.quad("granite_dark", Vector3(36, y2, z - 0.3), Vector3(r.end.x - 0.5, y2, z - 0.3), Vector3(r.end.x - 0.5, y2, z + 0.3), Vector3(36, y2, z + 0.3), Vector3.UP)
	kit.collide = true


func _edge_trees_and_lamps(r: Rect2, h: float, exclusions: Array) -> void:
	# Trees 2 m in from the kerb, lamps 0.8 m in, along all four edges.
	var edges := [
		[Vector2(r.position.x, r.position.y + 2.0), Vector2(r.end.x, r.position.y + 2.0), 0.0],
		[Vector2(r.position.x, r.end.y - 2.0), Vector2(r.end.x, r.end.y - 2.0), PI],
		[Vector2(r.position.x + 2.0, r.position.y), Vector2(r.position.x + 2.0, r.end.y), PI * 0.5],
		[Vector2(r.end.x - 2.0, r.position.y), Vector2(r.end.x - 2.0, r.end.y), -PI * 0.5]]
	for e in edges:
		var a : Vector2 = e[0]
		var b : Vector2 = e[1]
		var len_ := a.distance_to(b)
		var dir := (b - a).normalized()
		# The lamps stand in the tree line: a tree within LAMP_GAP of one leaves its place (the lamp heads stood in
		# 304 canopies; WP-193 scene audit).
		var lamp_pts := []
		var lm := int(len_ / lamp_spacing)
		for k in range(1, lm):
			lamp_pts.append(a + dir * (k * len_ / lm + 4.0))
		var n := int(len_ / tree_spacing)
		for k in range(1, n):
			var p := a + dir * (k * len_ / n)
			if _excluded(p, exclusions) or _near_door(p) or lamp_pts.any(func(q): return (q as Vector2).distance_to(p) < LAMP_GAP):
				continue
			var tr := Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * randf_range(0.85, 1.15)), Vector3(p.x, h, p.y))
			_trees.append(tr)
			_collider_box(Vector3(p.x, h + 0.2, p.y), Vector3(1.6, 0.4, 1.6))
			_collider_cylinder(Vector3(p.x, h, p.y), 0.18, 3.5)
		var m := int(len_ / lamp_spacing)
		for k in range(1, m):
			var p := a + dir * (k * len_ / m + 4.0)
			var kerb := p
			if _excluded(p, exclusions):
				continue
			var tr := Transform3D(Basis(Vector3.UP, -e[2]), Vector3(kerb.x, h, kerb.y))
			_lamps.append(tr)
			lamp_positions.append(tr * Vector3(0, 7.6, 1.6))
			_collider_cylinder(Vector3(kerb.x, h, kerb.y), 0.12, 7.8)


func _excluded(p: Vector2, exclusions: Array) -> bool:
	for x in exclusions:
		if (x as Rect2).has_point(p):
			return true
	# Keep corners (crossings) clear.
	for c in T101SiteLayout.intersections():
		if absf(p.x - c.x) < 24.0 and absf(p.y - c.y) < 26.0:
			return true
	return false


func _near_door(p: Vector2) -> bool:
	for d in [T101SiteLayout.MALL_SOUTH_ENTRANCE, T101SiteLayout.MALL_WEST_ENTRANCE, T101SiteLayout.TOWER_SOUTH_DOOR]:
		if Vector2(d.x, d.z).distance_to(p) < 14.0:
			return true
	return false


func _markings(kit: MeshKit) -> void:
	kit.collide = false
	var y := 0.01
	for name in T101SiteLayout.ROADS:
		var r : Dictionary = T101SiteLayout.ROADS[name]
		var w : float = r["width"]
		var lanes : int = r["lanes"]
		var c : float = r["centre"]
		var lane_w := w / lanes
		var e := T101SiteLayout.EXTENT
		var s := -e
		while s < e:
			var s1 := s + 3.0
			if !_in_intersection(r, s) and !_in_intersection(r, s1):
				for l in range(1, lanes):
					var off := -w * 0.5 + l * lane_w
					if l == lanes / 2:
						# Double yellow centre line (continuous).
						_mark(kit, "road_marking_yellow", r["axis"], c + off - 0.15, s, s + 6.0, 0.12, y)
						_mark(kit, "road_marking_yellow", r["axis"], c + off + 0.15, s, s + 6.0, 0.12, y)
					else:
						_mark(kit, "road_marking", r["axis"], c + off, s, s1, 0.12, y)
			s += 6.0
	# Zebra crossings + stop lines at every intersection.
	for name_a in T101SiteLayout.ROADS:
		var ra : Dictionary = T101SiteLayout.ROADS[name_a]
		if ra["axis"] != "z":
			continue
		for name_b in T101SiteLayout.ROADS:
			var rb : Dictionary = T101SiteLayout.ROADS[name_b]
			if rb["axis"] != "x":
				continue
			var cx : float = ra["centre"]
			var cz : float = rb["centre"]
			var hx : float = ra["width"] * 0.5
			var hz : float = rb["width"] * 0.5
			# Crossings over road A (north and south of the junction) and road B (east and west).
			for side in [-1, 1]:
				var zc : float = cz + side * (hz + 3.0)
				for k in range(int(ra["width"] / 1.0)):
					var x := cx - hx + 0.5 + k
					if k % 2 == 0:
						kit.quad("road_marking", Vector3(x - 0.25, y, zc - 2.0), Vector3(x + 0.25, y, zc - 2.0), Vector3(x + 0.25, y, zc + 2.0), Vector3(x - 0.25, y, zc + 2.0), Vector3.UP)
				var xc : float = cx + side * (hx + 3.0)
				for k in range(int(rb["width"] / 1.0)):
					var z := cz - hz + 0.5 + k
					if k % 2 == 0:
						kit.quad("road_marking", Vector3(xc - 2.0, y, z - 0.25), Vector3(xc + 2.0, y, z - 0.25), Vector3(xc + 2.0, y, z + 0.25), Vector3(xc - 2.0, y, z + 0.25), Vector3.UP)
	kit.collide = true


func _in_intersection(road: Dictionary, s: float) -> bool:
	for name in T101SiteLayout.ROADS:
		var other : Dictionary = T101SiteLayout.ROADS[name]
		if other["axis"] == road["axis"]:
			continue
		if absf(s - other["centre"]) < other["width"] * 0.5 + 6.0:
			return true
	return false


func _mark(kit: MeshKit, key: String, axis: String, across: float, s0: float, s1: float, w: float, y: float) -> void:
	if axis == "x":
		kit.quad(key, Vector3(s0, y, across - w * 0.5), Vector3(s1, y, across - w * 0.5), Vector3(s1, y, across + w * 0.5), Vector3(s0, y, across + w * 0.5), Vector3.UP)
	else:
		kit.quad(key, Vector3(across - w * 0.5, y, s0), Vector3(across + w * 0.5, y, s0), Vector3(across + w * 0.5, y, s1), Vector3(across - w * 0.5, y, s1), Vector3.UP)


## Basement vehicle ramp: open trench from the Songshou Rd edge down to B2 under the podium.
func _ramp(kit: MeshKit) -> void:
	var r := T101SiteLayout.RAMP
	var h := T101SiteLayout.SIDEWALK_HEIGHT
	var x0 := r.position.x
	var x1 := r.end.x
	var z_top := r.position.y
	var z_bot := r.end.y
	var y_bot := T101Spec.elevation(-2)
	kit.quad("concrete_dark", Vector3(x0, 0.0, z_top), Vector3(x1, 0.0, z_top), Vector3(x1, y_bot, z_bot), Vector3(x0, y_bot, z_bot), Vector3(0, 1, (0.0 - y_bot) / (z_bot - z_top)).normalized())
	# Side walls of the trench.
	for x in [x0, x1]:
		var n := Vector3.RIGHT if x == x0 else Vector3.LEFT
		kit.quad("concrete", Vector3(x, h, z_top), Vector3(x, h, z_bot), Vector3(x, y_bot, z_bot), Vector3(x, 0.0, z_top), n)
		# Low parapet along the trench at street level.
		kit.box("concrete", Vector3(x - n.x * 0.15, h + 0.5, (z_top + z_bot) * 0.5), Vector3(0.3, 1.0, z_bot - z_top))
	# Ramp entry signage frame + height bar.
	kit.box("black_metal", Vector3((x0 + x1) * 0.5, 2.6, z_top + 0.5), Vector3(x1 - x0, 0.25, 0.25))
	kit.box("concrete", Vector3(x0 - 0.3, 1.4, z_top + 0.5), Vector3(0.3, 2.8, 0.3))
	kit.box("concrete", Vector3(x1 + 0.3, 1.4, z_top + 0.5), Vector3(0.3, 2.8, 0.3))


# ---------------------------------------------------------------------------------------------- props

func _bus_shelters(kit: MeshKit) -> void:
	# Xinyi Rd: north pavement in front of the mall and south pavement opposite (E positions).
	for p in [Vector3(-60, 0.15, 52.5), Vector3(-60, 0.15, 97.5)]:
		var face := 1.0 if p.z < 75 else -1.0
		kit.box("steel_brushed", p + Vector3(0, 2.6, 0), Vector3(9.0, 0.15, 2.4))
		kit.box("glass_clear", p + Vector3(0, 1.3, -face * 1.1), Vector3(9.0, 2.4, 0.05))
		for x in [-4.3, 4.3]:
			kit.box("steel_brushed", p + Vector3(x, 1.3, -face * 1.1), Vector3(0.12, 2.6, 0.12))
		kit.box("wood_dark", p + Vector3(0, 0.45, -face * 0.6), Vector3(6.0, 0.08, 0.5))
		kit.box("emissive_sign_blue", p + Vector3(4.0, 2.9, 0), Vector3(0.9, 0.5, 0.1))
		_collider_box(p + Vector3(0, 1.3, -face * 1.1), Vector3(9.0, 2.6, 0.2))


## Metro station entrance kiosk on Xinyi Rd near Shifu Rd (V: station under Xinyi Rd near Shifu Rd; E:
## kiosk design). Stairs are not modelled: the kiosk is closed by a shutter.
func _metro_entrance(kit: MeshKit) -> void:
	if !ground_holes.is_empty():
		return   # WP-072: the region builds the real entrance (MrtStation)
	var p := Vector3(-185.0, 0.15, 100.0)
	kit.box("frame_metal", p + Vector3(0, 3.2, 0), Vector3(6.0, 0.3, 9.0))
	kit.box("glass_clear", p + Vector3(-2.9, 1.6, 0), Vector3(0.06, 3.0, 9.0))
	kit.box("glass_clear", p + Vector3(2.9, 1.6, 0), Vector3(0.06, 3.0, 9.0))
	kit.box("black_metal", p + Vector3(0, 1.5, 4.4), Vector3(5.6, 3.0, 0.1))
	kit.box("emissive_sign_red", p + Vector3(0, 3.7, -4.5), Vector3(2.4, 0.7, 0.15))
	_collider_box(p + Vector3(0, 1.6, 0), Vector3(6.0, 3.2, 9.0))


func _traffic_signals(kit: MeshKit) -> void:
	for c in T101SiteLayout.intersections():
		var road_a := _road_at(c.x, "z")
		var road_b := _road_at(c.y, "x")
		var hx : float = road_a["width"] * 0.5 + 1.0
		var hz : float = road_b["width"] * 0.5 + 1.0
		for corner in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			var base := Vector3(c.x + corner.x * hx, 0.15, c.y + corner.y * hz)
			kit.tube("black_metal", base, base + Vector3(0, 6.0, 0), 0.12, 6)
			# Mast arm over the road facing approaching traffic.
			var arm := Vector3(-corner.x * 5.0, 0, 0)
			kit.tube("black_metal", base + Vector3(0, 5.8, 0), base + Vector3(0, 5.8, 0) + arm, 0.07, 5)
			var head := base + Vector3(0, 5.3, 0) + arm
			kit.box("black_metal", head, Vector3(0.4, 1.1, 0.4))
			signal_heads.append({"pos": head, "axis": "z" if corner.x * corner.y > 0 else "x"})
			_collider_cylinder(base, 0.15, 6.0)


func _road_at(centre: float, axis: String) -> Dictionary:
	for name in T101SiteLayout.ROADS:
		var r : Dictionary = T101SiteLayout.ROADS[name]
		if r["axis"] == axis and is_equal_approx(r["centre"], centre):
			return r
	return {"width": 20.0}


func _plaza_features(kit: MeshKit) -> void:
	var h := T101SiteLayout.SIDEWALK_HEIGHT
	# East plaza: raised planters with shrubs, benches and bollards keeping vehicles off (E layout).
	for z in [-24.0, 24.0]:
		for x in [44.0, 56.0]:
			var c := Vector3(x, h, z)
			kit.box("granite_dark", c + Vector3(0, 0.35, 0), Vector3(8.0, 0.7, 4.0))
			kit.box("soil", c + Vector3(0, 0.72, 0), Vector3(7.4, 0.04, 3.4))
			_collider_box(c + Vector3(0, 0.35, 0), Vector3(8.0, 0.7, 4.0))
			for s in 6:
				_hedges.append(Transform3D(Basis(Vector3.UP, 0.12 * (s % 3 - 1)).scaled(Vector3(0.62, 0.8, 1.5)), c + Vector3(-3.0 + s * 1.2, 0.70, 0.15 * (s % 2))))
			_benches.append(Transform3D(Basis(Vector3.UP, PI * 0.5), c + Vector3(0, 0, 3.0 * signf(-z))))
	for z in range(-12, 13, 3):
		_bollards.append(Transform3D(Basis.IDENTITY, Vector3(63.5, h, float(z))))
	# South plaza (Xinyi Rd side) bollards between the kerb and the tower entrance.
	for x in range(-24, 25, 3):
		_bollards.append(Transform3D(Basis.IDENTITY, Vector3(float(x), h, 52.0)))
	for b in _bollards:
		_collider_cylinder(b.origin, 0.12, 0.9)
	# Taxi lay-by sign on Songzhi Rd side.
	kit.tube("steel_brushed", Vector3(64, h, 30), Vector3(64, h + 3.0, 30), 0.05, 6)
	kit.box("emissive_amber", Vector3(64, h + 3.2, 30), Vector3(0.1, 0.5, 1.2))


# ---------------------------------------------------------------------------------------------- multimesh assets

## A street tree in a granite planter: a camphor (樟樹) of the street parts (WP-208, tools/assets/street), 7 m tall; [param part]: which drawing.
func _tree_mesh(part := "tree_camphor") -> ArrayMesh:
	var k := MeshKit.new()
	k.collide = false
	T101Materials.apply(k, ["granite_dark", "soil"])
	k.box("granite_dark", Vector3(0, 0.2, 0), Vector3(1.6, 0.4, 1.6))
	k.box("soil", Vector3(0, 0.41, 0), Vector3(1.4, 0.02, 1.4))
	var out := ArrayMesh.new()
	for src : Array in [[k.commit(), Transform3D.IDENTITY], [StreetKit.part_mesh(part), Transform3D(Basis.IDENTITY, Vector3(0, 0.4, 0))]]:
		var m := src[0] as ArrayMesh
		for s in m.get_surface_count():
			var st := SurfaceTool.new()
			st.append_from(m, s, src[1])
			st.set_material(m.surface_get_material(s))
			st.commit(out)
	return out


func _lamp_mesh() -> ArrayMesh:
	var k := MeshKit.new()
	k.collide = false
	T101Materials.apply(k, ["black_metal", "emissive_warm"])
	k.cylinder("black_metal", Vector3.ZERO, 0.14, 0.09, 7.6, 8, false)
	k.tube("black_metal", Vector3(0, 7.5, 0), Vector3(0, 7.7, 1.6), 0.05, 5)
	k.box("black_metal", Vector3(0, 7.65, 1.6), Vector3(0.35, 0.12, 0.8))
	k.box("emissive_warm", Vector3(0, 7.58, 1.6), Vector3(0.3, 0.02, 0.7))
	return k.commit()


func _bollard_mesh() -> ArrayMesh:
	var k := MeshKit.new()
	k.collide = false
	T101Materials.apply(k, ["steel_brushed"])
	k.cylinder("steel_brushed", Vector3.ZERO, 0.11, 0.1, 0.9, 10)
	return k.commit()


func _bench_mesh() -> ArrayMesh:
	var k := MeshKit.new()
	k.collide = false
	T101Materials.apply(k, ["wood_dark", "steel_brushed"])
	k.box("wood_dark", Vector3(0, 0.45, 0), Vector3(1.8, 0.06, 0.45))
	k.box("wood_dark", Vector3(0, 0.75, -0.2), Vector3(1.8, 0.4, 0.05))
	for x in [-0.8, 0.8]:
		k.box("steel_brushed", Vector3(x, 0.22, 0), Vector3(0.06, 0.45, 0.45))
	return k.commit()


## Props are split into 160 m chunks so each chunk can be culled by distance (a single MultiMesh over the
## whole 1.4 km site would always be drawn, and drawn again for every shadow split).
const CHUNK := 240.0
const PROP_RANGE := {"Trees": 520.0, "Lamps": 600.0, "Bollards": 160.0, "Benches": 200.0, "Hedges": 260.0}
const PROP_SHADOW_RANGE := 220.0
## WP-096 (D-165): trees in 120 m cells with the full tree (and its shadow) to 120 m: at 240 m cells a whole
## block of full trees, shadows included, was drawn while its middle was within 220 m (1.5 M primitives at
## Xinyi South's Lane A view).
## WP-219 (KI-053): 40 m cells. The distance is a cell's middle's, not the tree's: in cells of 120 m a tree could turn into its simple self 35 m away.
const PROP_CHUNK := {"Trees": 40.0}
## With 40 m cells: every tree within 62 m is the full one, none beyond 118 m is.
const PROP_NEAR := {"Trees": 90.0}


## From here on (m) the lightest drawing, where there is one (KI-078: fifteen cells of avenue trees were 0.27 M triangles of every view).
const PROP_DOT := 230.0


## [param far_mesh]: a cheaper mesh for the far (shadowless) copy, beyond PROP_SHADOW_RANGE; [param dot_mesh] the cheapest, beyond PROP_DOT.
func _multimesh(node_name: String, mesh: Mesh, transforms: Array[Transform3D], far_mesh: Mesh = null, dot_mesh: Mesh = null) -> void:
	var chunks := {}
	var chunk : float = PROP_CHUNK.get(node_name, CHUNK)
	var near_range : float = PROP_NEAR.get(node_name, PROP_SHADOW_RANGE)
	for t in transforms:
		var key := Vector2i(floori(t.origin.x / chunk), floori(t.origin.z / chunk))
		if !chunks.has(key):
			chunks[key] = []
		chunks[key].append(t)
	var group := Node3D.new()
	group.name = node_name
	add_child(group)
	for key in chunks:
		var list : Array = chunks[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
		# Near copy casts shadows; beyond PROP_SHADOW_RANGE a shadowless copy takes over.
		var far_end : float = PROP_RANGE.get(node_name, 400.0)
		var mm_far := mm
		if far_mesh:
			mm_far = MultiMesh.new()
			mm_far.transform_format = MultiMesh.TRANSFORM_3D
			mm_far.mesh = far_mesh
			mm_far.instance_count = list.size()
			for i in list.size():
				mm_far.set_instance_transform(i, list[i])
		for near in [true, false]:
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_%d_%d_%s" % [node_name, key.x, key.y, "near" if near else "far"]
			mmi.multimesh = mm if near else mm_far
			if near:
				mmi.visibility_range_end = minf(near_range, far_end)
			else:
				mmi.visibility_range_begin = minf(near_range, far_end)
				mmi.visibility_range_end = far_end
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if near and far_end <= near_range:
				mmi.visibility_range_end = far_end
			RangeFade.mark(mmi)   # WP-190: fades on High
			group.add_child(mmi)
			if far_end <= near_range:
				break
			if !near and dot_mesh and far_end > PROP_DOT:
				mmi.visibility_range_end = PROP_DOT
				var mm_dot := MultiMesh.new()
				mm_dot.transform_format = MultiMesh.TRANSFORM_3D
				mm_dot.mesh = dot_mesh
				mm_dot.instance_count = list.size()
				for i in list.size():
					mm_dot.set_instance_transform(i, list[i])
				var dot := MultiMeshInstance3D.new()
				dot.name = "%s_%d_%d_dot" % [node_name, key.x, key.y]
				dot.multimesh = mm_dot
				dot.visibility_range_begin = PROP_DOT
				dot.visibility_range_end = far_end
				dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				RangeFade.mark(dot)
				group.add_child(dot)


func _collider_box(center: Vector3, size: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = center
	_props_body.add_child(cs)


func _collider_cylinder(base: Vector3, radius: float, height: float) -> void:
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = radius
	sh.height = height
	cs.shape = sh
	cs.position = base + Vector3(0, height * 0.5, 0)
	_props_body.add_child(cs)
