class_name RouteDressing
extends Node3D
## WP-169 stage 1 (D-245): outbreak dressing along a region's main roads, by rules, with the props the game
## already has (stage 2 swaps in the style sheet's materials, WP-167/WP-179). Seeded, so a region looks the
## same every visit. Placed under the region's navigation geometry before the bake, so the navmesh steps
## around the cars.
##
## Rules, per road (a Rect2 in x/z, its long side the direction of travel):
## - cars abandoned against the kerbs, never in the middle: a clear corridor of at least [member clear_width]
##   stays open down every road (a narrow road gets cars on one side, or none);
## - scooters knocked over at the kerb, litter (bags, boxes, paper) along both edges;
## - nothing within an exclusion rect (doors, stalls, store fronts, spawn points, exits).
## Cars and scooters have colliders; litter has none.

## Each road: {"rect": Rect2, "y": road surface height, "cars": 0..1 density (default 0.4),
## "scooters": 0..1 (default 0.4), "litter": 0..1 (default 1)}.
var roads : Array = []
var exclusions : Array[Rect2] = []
var seed_value := 169
## The width kept clear down the middle of every road (m).
var clear_width := 6.0

const CAR_W := 1.8
const CAR_L := 4.5
const KERB_GAP := 0.5

var car_transforms : Array[Transform3D] = []
var scooter_transforms : Array[Transform3D] = []
var litter_count := 0
var skipped_blocked := 0
var _rng := RandomNumberGenerator.new()
var _colliders : StaticBody3D


## A square exclusion of half-size [param r] round [param p] (an arrival, an exit, a pump, a parked truck).
static func around(p: Vector3, r := 20.0) -> Rect2:
	return Rect2(p.x - r, p.z - r, r * 2.0, r * 2.0)


## Builds the dressing as a child of [param parent] (put it under the navigation geometry to carve the
## navmesh). Returns the node.
static func build(parent: Node, road_list: Array, exclusion_rects: Array = [], seed_v := 169) -> RouteDressing:
	var d := RouteDressing.new()
	d.name = "RouteDressing"
	d.roads = road_list
	for e in exclusion_rects:
		d.exclusions.append(e)
	d.seed_value = seed_v
	parent.add_child(d)
	return d


func _ready() -> void:
	_rng.seed = seed_value
	# Junctions stay clear: where two roads meet, and 6 m round it.
	for i in roads.size():
		for j in range(i + 1, roads.size()):
			var a : Rect2 = roads[i].rect
			var b : Rect2 = roads[j].rect
			if a.intersects(b):
				exclusions.append(a.intersection(b).grow(6.0))
	# Doors, exits and containers already built (a lootable car, a shop door, a gate) stay reachable.
	var top : Node = self
	while top.get_parent() != null and top.get_parent() != get_tree().root:
		top = top.get_parent()
	for n in top.find_children("*", "Node3D", true, false):
		if n is SurvivalDoor or n is TravelExit or n is LootContainer:
			exclusions.append(around((n as Node3D).global_position, 4.5))
	_colliders = StaticBody3D.new()
	_colliders.name = "DressingColliders"
	_colliders.add_to_group(&"route_dressing_colliders")
	add_child(_colliders)
	var per_colour := {}
	for r in roads:
		_cars(r, per_colour)
	if !car_transforms.is_empty():
		ChunkedMultiMesh.build_fields(self, "Abandoned", per_colour, T101Parking.car_mesh, T101Parking.tinted_box_car_mesh(), T101Parking.paint_colour)
	for r in roads:
		_scooters(r)
	if !scooter_transforms.is_empty():
		var colors := []
		for i in scooter_transforms.size():
			colors.append(TaipeiOutbreakDressing.SCOOTER_COLOURS[i % TaipeiOutbreakDressing.SCOOTER_COLOURS.size()])
		ChunkedMultiMesh.build(self, "FallenScooters", TaipeiOutbreakDressing.scooter_mesh(TaipeiOutbreakDressing.scooter_paint()),
			scooter_transforms, TaipeiOutbreakDressing.scooter_far(), 26.0, 150.0, 20.0, colors, GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	_litter()
	_glass()


func excluded(p: Vector3, margin := 0.0) -> bool:
	for e in exclusions:
		if e.grow(margin).has_point(Vector2(p.x, p.z)):
			return true
	return false


## The road's axis ("x" when longer in x), its centre line across, half width, and its extent along.
static func road_frame(rect: Rect2) -> Dictionary:
	var along_x := rect.size.x >= rect.size.y
	return {
		"axis": "x" if along_x else "z",
		"centre": rect.get_center().y if along_x else rect.get_center().x,
		"half": (rect.size.y if along_x else rect.size.x) * 0.5,
		"from": rect.position.x if along_x else rect.position.y,
		"to": rect.end.x if along_x else rect.end.y,
	}


static func _at(f: Dictionary, s: float, across: float, y: float) -> Vector3:
	return Vector3(s, y, across) if f.axis == "x" else Vector3(across, y, s)


## Which kerb sides take cars: both when a car each side still leaves the corridor, one when only one
## does, none on a narrow road.
func car_sides(f: Dictionary) -> Array:
	var width : float = f.half * 2.0
	var car_band := KERB_GAP + CAR_W + 0.4
	if width - 2.0 * car_band >= clear_width:
		return [-1.0, 1.0]
	if width - car_band >= clear_width:
		return [1.0 if _rng.randf() < 0.5 else -1.0]
	return []


func _cars(r: Dictionary, per_colour: Dictionary) -> void:
	var density : float = r.get("cars", 0.4)
	if density <= 0.0:
		return
	var f := road_frame(r.rect)
	var y : float = r.get("y", 0.0)
	for side in car_sides(f):
		var across : float = f.centre + side * (f.half - KERB_GAP - CAR_W * 0.5)
		var s : float = f.from + 6.0
		while s < f.to - 6.0:
			s += _rng.randf_range(10.0, 40.0)
			if _rng.randf() > density or s > f.to - 6.0:
				continue
			var pos := _at(f, s, across, y)
			if excluded(pos, 3.0):
				continue
			# WP-189 (D-257): left in a hurry. Most cars stand along the kerb, nosed in a little; some were
			# abandoned askew, some ride half up on the pavement. An askew car moves out towards the kerb by
			# the width its angle adds, so its inner corner stays where a parallel car's would: the clear
			# corridor is unchanged. If the askew or kerb-mounted car meets something, it parks plainly.
			var base := (0.0 if f.axis == "z" else PI * 0.5) + (PI if _rng.randf() < 0.5 else 0.0)
			var roll := _rng.randf()
			var placed := car_transforms.size()
			if roll < 0.25:
				var ang := _rng.randf_range(0.2, 0.35) * (1.0 if _rng.randf() < 0.5 else -1.0)
				var extra := (CAR_W * cos(ang) + CAR_L * absf(sin(ang)) - CAR_W) * 0.5
				_add_car(per_colour, Transform3D(Basis(Vector3.UP, base + ang), _at(f, s, across + side * extra, y)), &"askew")
			elif roll < 0.37:
				# Rolled about its length so the kerb side rides up (rotating about local Z lifts local +X).
				var yb := Basis(Vector3.UP, base)
				var outer := Vector3(0, 0, side) if f.axis == "x" else Vector3(side, 0, 0)
				var tilt := yb * Basis(Vector3.BACK, 0.07 * signf(yb.x.dot(outer)))
				_add_car(per_colour, Transform3D(tilt, _at(f, s, across + side * 0.9, y + 0.07)), &"kerb")
			if car_transforms.size() == placed:
				_add_car(per_colour, Transform3D(Basis(Vector3.UP, base + _rng.randf_range(-0.12, 0.12)), pos))
			if car_transforms.size() > placed and _rng.randf() < 0.35:
				_glass_by(car_transforms[-1], f, side, y)


## Whether a box at [param xform] (raised off the ground: kerbs and road paint do not count) meets anything
## already built: buildings, stalls, kiosks, the region's own parked cars and props.
func blocked(xform: Transform3D, size: Vector3) -> bool:
	var shape := BoxShape3D.new()
	shape.size = Vector3(size.x + 0.4, maxf(size.y - 0.3, 0.2), size.z + 0.4)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = xform.translated_local(Vector3(0, 0.3 + shape.size.y * 0.5, 0))
	q.collision_mask = 1
	var ex : Array[RID] = []
	for b in get_tree().get_nodes_in_group(&"route_dressing_colliders"):
		ex.append((b as StaticBody3D).get_rid())
	q.exclude = ex
	return !get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Whether a car here would stand in one of Taipei 101's kerb cars (their colliders may not be in the physics
## space yet when the dressing builds; WP-193).
func _on_parked(xform: Transform3D) -> bool:
	for life in get_tree().get_nodes_in_group(&"t101_life"):
		for t in life.get("parked_transforms"):
			if (t as Transform3D).origin.distance_squared_to(xform.origin) < 36.0 and T101Parking.cars_overlap(t, xform):
				return true
	return false


## How each car was left (WP-189): &"parallel", &"askew" or &"kerb", in the order of [member car_transforms].
var car_kinds : Array[StringName] = []
## Broken glass by some cars, on the road side (WP-189).
var glass_transforms : Array[Transform3D] = []


func _add_car(per_colour: Dictionary, xform: Transform3D, kind := &"parallel") -> void:
	for t in car_transforms:
		if t.origin.distance_to(xform.origin) < 5.0:
			return
	if blocked(xform, Vector3(CAR_W, 1.5, CAR_L)) or _on_parked(xform):
		if kind == &"parallel":
			skipped_blocked += 1
		return
	var colour : String = T101Parking.CAR_COLOURS[_rng.randi() % T101Parking.CAR_COLOURS.size()]
	if !per_colour.has(colour):
		per_colour[colour] = []
	per_colour[colour].append(xform)
	car_transforms.append(xform)
	car_kinds.append(kind)
	T101Escalator._add_box(_colliders, xform.translated_local(Vector3(0, 0.75, 0)), Vector3(CAR_W, 1.5, CAR_L))


func _scooters(r: Dictionary) -> void:
	var density : float = r.get("scooters", 0.4)
	if density <= 0.0:
		return
	var f := road_frame(r.rect)
	var y : float = r.get("y", 0.0)
	for side in [-1.0, 1.0]:
		var across : float = f.centre + side * (f.half - 0.6)
		var s : float = f.from + 3.0
		while s < f.to - 3.0:
			s += _rng.randf_range(6.0, 26.0)
			if _rng.randf() > density or s > f.to - 3.0:
				continue
			var pos := _at(f, s, across, y + 0.32)
			if excluded(pos, 1.5) or _near_car(pos, 3.0):
				continue
			var b := Basis(Vector3.UP, _rng.randf() * TAU) * Basis(Vector3.FORWARD, PI * 0.5)
			var t := Transform3D(b, pos)
			if blocked(Transform3D(Basis(), pos - Vector3(0, 0.32, 0)), Vector3(1.7, 0.8, 1.7)):
				skipped_blocked += 1
				continue
			scooter_transforms.append(t)
			T101Escalator._add_box(_colliders, t, Vector3(0.6, 0.5, 1.7))


## A scatter of window glass on the road side of a car, within its own band (never in the corridor).
func _glass_by(car: Transform3D, f: Dictionary, side: float, y: float) -> void:
	for i in _rng.randi_range(5, 12):
		var along := _rng.randf_range(-CAR_L * 0.45, CAR_L * 0.45)
		var out := _rng.randf_range(-0.3, 0.35)   # by the car's inner side, inside its own band
		var p := car.origin + (Vector3(along, 0, -side * (CAR_W * 0.5 + out)) if f.axis == "x" else Vector3(-side * (CAR_W * 0.5 + out), 0, along))
		p.y = y + 0.01
		glass_transforms.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), p))


func _near_car(p: Vector3, d: float) -> bool:
	for t in car_transforms:
		if Vector2(t.origin.x - p.x, t.origin.z - p.z).length() < d:
			return true
	return false


## Whether litter at [param p] would lie in a car, a fallen scooter or other litter ([param lying]: where some lies).
func _in_something(p: Vector3, lying: Array, paper: bool) -> bool:
	for t in car_transforms:
		if t.origin.distance_squared_to(p) < 9.0:
			var q := t.affine_inverse() * p
			if absf(q.x) < CAR_W * 0.5 + 0.15 and absf(q.z) < CAR_L * 0.5 + 0.15:
				return true
	for t in scooter_transforms:
		if Vector2(t.origin.x - p.x, t.origin.z - p.z).length_squared() < (0.5 if paper else 1.45):
			return true
	return !paper and lying.any(func(o: Vector3) -> bool: return o.distance_squared_to(p) < 0.72)


func _litter() -> void:
	var lying : Array = []
	# WP-208: bags, burst suitcases, parcels, papers (tools/assets/street); one in five boxes' places a suitcase.
	var kinds := [["LitterBags", "litter_bag", 1.0], ["LitterBoxes", "litter_box", 0.8], ["LitterCases", "litter_case", 0.45], ["LitterPaper", "litter_paper", 1.3]]
	const CASES := [Color(0.10, 0.12, 0.16), Color(0.36, 0.08, 0.09), Color(0.16, 0.28, 0.34), Color(0.52, 0.50, 0.46), Color(0.42, 0.26, 0.10)]
	for k : Array in kinds:
		var list := []
		for r in roads:
			var density : float = r.get("litter", 1.0)
			var f := road_frame(r.rect)
			var y : float = r.get("y", 0.0)
			var n := int((f.to - f.from) / 12.0 * density * float(k[2]))
			for i in n:
				var s := _rng.randf_range(f.from + 1.0, f.to - 1.0)
				var side := -1.0 if _rng.randf() < 0.5 else 1.0
				var across : float = f.centre + side * (f.half - _rng.randf_range(0.3, 1.6))
				var pos := _at(f, s, across, y + 0.02)
				if excluded(pos, 0.5) or _in_something(pos, lying, k[1] == "litter_paper"):
					continue
				if k[1] != "litter_paper":
					lying.append(pos)
				var c := (CASES[_rng.randi() % CASES.size()] as Color).srgb_to_linear()
				list.append([Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.85, 1.15)), pos), Color.WHITE, Color(c.r, c.g, c.b, 0.4)])
		litter_count += list.size()
		if list.is_empty():
			continue
		if ResourceLoader.exists(StreetKit.DIR + String(k[1]) + "_far.gltf"):
			StreetKit._copies(self, k[0], StreetKit.part_mesh(k[1]), list, 30.0, false)
			StreetKit._copies(self, String(k[0]) + "Far", StreetKit.part_mesh(String(k[1]) + "_far"), list, 90.0, false, 30.0)
		else:
			StreetKit._copies(self, k[0], StreetKit.part_mesh(k[1]), list, 60.0, false)


func _glass() -> void:
	if glass_transforms.is_empty():
		return
	var bm := BoxMesh.new()
	bm.size = Vector3(0.09, 0.006, 0.06)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.72, 0.8, 0.82)
	m.roughness = 0.08
	m.metallic_specular = 1.0
	bm.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bm
	mm.instance_count = glass_transforms.size()
	for i in glass_transforms.size():
		mm.set_instance_transform(i, glass_transforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "BrokenGlass"
	mmi.multimesh = mm
	mmi.visibility_range_end = 60.0
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RangeFade.mark(mmi, 4.0)
	add_child(mmi)


## The narrowest clear width across [param rect] at intervals of [param step] m (the middle corridor,
## between the dressing's cars and scooters). Used by the tests.
func min_clear_width(rect: Rect2, step := 2.0) -> float:
	var f := road_frame(rect)
	var best := INF
	var s : float = f.from + 4.0
	while s < f.to - 4.0:
		var lo : float = f.centre - f.half
		var hi : float = f.centre + f.half
		for t in car_transforms + scooter_transforms:
			var a := t.origin.z if f.axis == "x" else t.origin.x
			var along := t.origin.x if f.axis == "x" else t.origin.z
			if absf(along - s) > CAR_L * 0.6:
				continue
			var half_w := CAR_W * 0.6 if car_transforms.has(t) else 0.9
			if a < f.centre:
				lo = maxf(lo, a + half_w)
			else:
				hi = minf(hi, a - half_w)
		best = minf(best, hi - lo)
		s += step
	return best
