class_name TaipeiOutbreakDressing
extends Node3D
## Outbreak dressing for the Taipei region (WP-047): abandoned and crashed cars on the roads around
## Taipei 101 (with colliders), overturned scooters, litter, police tape and, in story mode, barricades
## on the tower and mall entrances and the car ramp. Deterministic (seeded). Added by TaipeiRegion when
## its `outbreak` flag is on. Street life and lighting switch to the outbreak look in the Taipei 101
## parts themselves (T101World.outbreak).

## Cars, scooters and litter are placed within this distance of the tower.
@export var radius := 450.0
## Story mode seals Taipei 101 until P12 (decision D-023); free roam leaves it open (D-024).
@export var barricades := true
## Entrances left open in story mode (WP-048: the tower lobby, so the streamed floors can be reached).
@export var open_entrances : Array[StringName] = []
@export var seed := 47
## Areas kept clear: the Xinyi South frontage on Xinyi Rd, dressed by the district package (WP-032).
@export var exclusion_rects : Array[Rect2] = [Rect2(-100.0, 55.0, 80.0, 40.0)]

## Entrances sealed in story mode: centre, size of the blocking box, outward normal.
const ENTRANCES := [
	{"id": "tower_east", "pos": Vector3(35.5, 2.0, 0.0), "size": Vector3(0.8, 4.0, 16.0), "out": Vector3(1, 0, 0)},
	{"id": "tower_south", "pos": Vector3(0.0, 2.0, 35.5), "size": Vector3(16.0, 4.0, 0.8), "out": Vector3(0, 0, 1)},
	{"id": "mall_south", "pos": Vector3(-100.0, 2.0, 44.5), "size": Vector3(16.0, 4.0, 0.8), "out": Vector3(0, 0, 1)},
	{"id": "mall_west", "pos": Vector3(-178.5, 2.0, -20.0), "size": Vector3(0.8, 4.0, 16.0), "out": Vector3(-1, 0, 0)},
	{"id": "car_ramp", "pos": Vector3(-135.5, 1.5, -108.0), "size": Vector3(9.56, 3.0, 0.8), "out": Vector3(0, 0, -1)},
]
const BARRICADE_HINT := "Sealed during the evacuation. There must be another way in."

var car_transforms : Array[Transform3D] = []
var barricade_bodies : Array[StaticBody3D] = []
var _rng := RandomNumberGenerator.new()
var _colliders : StaticBody3D
var _mats := {}


func _ready() -> void:
	_rng.seed = seed
	_colliders = StaticBody3D.new()
	_colliders.name = "DressingColliders"
	add_child(_colliders)
	_abandoned_cars()
	_scooters()
	_litter()
	_police_tape()
	if barricades:
		_barricades()


func _excluded(p: Vector3) -> bool:
	for r in exclusion_rects:
		if r.has_point(Vector2(p.x, p.z)):
			return true
	return false


func _mat(key: String, colour: Color) -> StandardMaterial3D:
	if !_mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = colour
		m.roughness = 0.9
		_mats[key] = m
	return _mats[key]


# ------------------------------------------------------------------------------------------- vehicles

## Cars left in their lanes (doors open, nudged sideways) and crash clusters at intersections.
func _abandoned_cars() -> void:
	var per_colour := {}
	for name in T101SiteLayout.ROADS:
		var r : Dictionary = T101SiteLayout.ROADS[name]
		var lane_w : float = r.width / r.lanes
		for k in r.lanes:
			var offset : float = r.centre - r.width * 0.5 + (k + 0.5) * lane_w
			var s := -radius
			while s < radius:
				s += _rng.randf_range(14.0, 55.0)
				if _rng.randf() > 0.45:
					continue
				var pos := Vector3(s, 0.0, offset) if r.axis == "x" else Vector3(offset, 0.0, s)
				if pos.length() > radius or _excluded(pos) or _near_intersection(pos, 16.0):
					continue
				# The car model is long in z: an east-west ("x") road turns it a quarter (until 0224 it stood across the lanes).
				var yaw := (PI * 0.5 if r.axis == "x" else 0.0) + (PI if _rng.randf() < 0.5 else 0.0) + _rng.randf_range(-0.25, 0.25)
				pos += Vector3(_rng.randf_range(-0.6, 0.6), 0, _rng.randf_range(-0.6, 0.6))
				_add_car(per_colour, Transform3D(Basis(Vector3.UP, yaw), pos))
	# Crash clusters: 2-4 cars at odd angles in the middle of junctions near the tower.
	for c in T101SiteLayout.intersections():
		var centre := Vector3(c.x, 0.0, c.y)
		if centre.length() > radius * 0.8 or _excluded(centre) or _rng.randf() < 0.35:
			continue
		var n := _rng.randi_range(2, 4)
		for i in n:
			var off := Vector3(_rng.randf_range(-7.0, 7.0), 0, _rng.randf_range(-7.0, 7.0))
			_add_car(per_colour, Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), centre + off))
	# WP-096 (D-165): in 60 m cells, the full car up to 90 m and a boxy one (all colours in one draw) to 400 m.
	ChunkedMultiMesh.build_fields(self, "Abandoned", per_colour, T101Parking.car_mesh, T101Parking.tinted_box_car_mesh(), T101Parking.paint_colour)


func _add_car(per_colour: Dictionary, xform: Transform3D) -> void:
	# Keep cars apart (a crash cluster may overlap a lane car).
	for t in car_transforms:
		if t.origin.distance_to(xform.origin) < 4.2:
			return
	# Not inside one of Taipei 101's kerb cars (47 pairs stood in each other; WP-193 scene audit).
	for life in get_tree().get_nodes_in_group(&"t101_life"):
		for t in life.get("parked_transforms"):
			if (t as Transform3D).origin.distance_squared_to(xform.origin) < 36.0 and T101Parking.cars_overlap(t, xform):
				return
	var colour : String = T101Parking.CAR_COLOURS[_rng.randi() % T101Parking.CAR_COLOURS.size()]
	for r : Rect2 in T101Life.KEEP_CLEAR:   # (asked last: the dice for the other cars fall as before)
		if r.has_point(Vector2(xform.origin.x, xform.origin.z)):
			return
	if !per_colour.has(colour):
		per_colour[colour] = []
	per_colour[colour].append(xform)
	car_transforms.append(xform)
	T101Escalator._add_box(_colliders, xform.translated_local(Vector3(0, 0.75, 0)), Vector3(1.8, 1.5, 4.5))


func _near_intersection(p: Vector3, d: float) -> bool:
	for c in T101SiteLayout.intersections():
		if absf(p.x - c.x) < d and absf(p.z - c.y) < d:
			return true
	return false


## Scooters knocked over along the kerbs (a simple CC0-free placeholder mesh until WP-004).
func _scooters() -> void:
	var mesh := scooter_mesh(scooter_paint())
	var xforms : Array[Transform3D] = []
	for name in T101SiteLayout.ROADS:
		var r : Dictionary = T101SiteLayout.ROADS[name]
		for side in [-1.0, 1.0]:
			var kerb : float = r.centre + side * (r.width * 0.5 + 0.9)
			var s := -radius * 0.7
			while s < radius * 0.7:
				s += _rng.randf_range(6.0, 30.0)
				if _rng.randf() > 0.4:
					continue
				var pos := Vector3(s, T101SiteLayout.SIDEWALK_HEIGHT + 0.32, kerb) if r.axis == "x" else Vector3(kerb, T101SiteLayout.SIDEWALK_HEIGHT + 0.32, s)
				if _excluded(pos) or _near_intersection(pos, 18.0):
					continue
				# Lying on its side (roll 90 degrees), random heading.
				var b := Basis(Vector3.UP, _rng.randf() * TAU) * Basis(Vector3.FORWARD, PI * 0.5)
				xforms.append(Transform3D(b, pos))
	var colors := []
	for i in xforms.size():
		colors.append(SCOOTER_COLOURS[i % SCOOTER_COLOURS.size()])
		T101Escalator._add_box(_colliders, xforms[i], Vector3(0.6, 0.5, 1.7))
	# WP-096 (D-165): in 60 m cells, each culled and faded by its own distance (150 m: scooters are small).
	ChunkedMultiMesh.build(self, "FallenScooters", mesh, xforms, scooter_far(), 26.0, 150.0, 20.0, colors, GeometryInstance3D.SHADOW_CASTING_SETTING_ON)


## How high a standing scooter's mesh sits: its origin is at the floorboard, its wheels this much lower.
const SCOOTER_STAND := 0.33


## A Taiwanese 125 cc step-through scooter (WP-135, D-097; none of the uploaded packs has one): small
## wheels, a flat floorboard, a leg shield, a long seat over the engine cowl, a handlebar cover with the
## headlight. Built in code; [param material] is the body paint (use scooter_paint() with MultiMesh
## instance colours for a mix of colours). Origin at the body centre, wheels down (ground at y -0.33),
## front towards +z.
static func scooter_mesh(material: Material) -> ArrayMesh:
	# Built by tools/assets/cars/build_scooter.py (WP-208); a copy of the mesh for each body paint, the parts shared.
	var tint : Color = (material as BaseMaterial3D).albedo_color if material is BaseMaterial3D else Color.WHITE
	return _scooter(tint, "scooter")


## The simpler one, for those some way off.
static func scooter_far() -> ArrayMesh:
	return _scooter(Color.WHITE, "scooter_far")


static func _scooter(tint: Color, model: String) -> ArrayMesh:
	var key := model + " " + tint.to_html()
	if !_scooter_mats.has(key):
		var scene := load("res://assets/vehicles/%s.gltf" % model) as PackedScene          # (kept until its copy is gone: KI-099)
		var n := scene.instantiate()
		var mesh : ArrayMesh = null
		for mi : MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			mesh = (mi.mesh as ArrayMesh).duplicate() as ArrayMesh
		n.free()
		var m := ShaderMaterial.new()
		m.resource_name = "scooter"
		m.shader = load("res://assets/vehicles/scooter.gdshader")
		m.set_shader_parameter("skin", load("res://assets/vehicles/scooter.png"))
		m.set_shader_parameter("paint", tint)
		mesh.surface_set_material(0, m)
		_scooter_mats[key] = mesh
	return _scooter_mats[key]


static var _scooter_mats := {}

## Scooter body paint taking MultiMesh instance colours (white when none are set).
static func scooter_paint() -> StandardMaterial3D:
	if !_scooter_mats.has("paint"):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.roughness = 0.35
		m.metallic = 0.15
		_scooter_mats["paint"] = m
	return _scooter_mats["paint"]


## Paint colours of Taipei's scooters: mostly white, silver, black and grey, some red, blue, mint, ivory.
const SCOOTER_COLOURS := [Color(0.9, 0.9, 0.88), Color(0.9, 0.9, 0.88), Color(0.65, 0.67, 0.69), Color(0.1, 0.1, 0.11),
	Color(0.4, 0.42, 0.44), Color(0.72, 0.1, 0.1), Color(0.2, 0.35, 0.65), Color(0.6, 0.82, 0.74), Color(0.9, 0.85, 0.7)]


## Bin bags, cardboard and paper on the pavements around the tower (visual only).
func _litter() -> void:
	# WP-208: bags, burst suitcases, parcels, papers (tools/assets/street), along the blocks' edges.
	const CASES := [Color(0.10, 0.12, 0.16), Color(0.36, 0.08, 0.09), Color(0.16, 0.28, 0.34), Color(0.52, 0.50, 0.46), Color(0.42, 0.26, 0.10)]
	for k : Array in [["LitterBags", "litter_bag", 16], ["LitterBoxes", "litter_box", 14], ["LitterCases", "litter_case", 8], ["LitterPaper", "litter_paper", 22]]:
		var list := []
		for b in T101SiteLayout.blocks():
			if b.get_center().length() > radius * 0.7:
				continue
			for i in int(k[2]):
				# Along the block edge (pavement), not inside buildings.
				var t := _rng.randf()
				var edge := _rng.randi() % 4
				var p2 := b.position
				match edge:
					0: p2 = Vector2(b.position.x + t * b.size.x, b.position.y + 1.5)
					1: p2 = Vector2(b.position.x + t * b.size.x, b.end.y - 1.5)
					2: p2 = Vector2(b.position.x + 1.5, b.position.y + t * b.size.y)
					3: p2 = Vector2(b.end.x - 1.5, b.position.y + t * b.size.y)
				var pos := Vector3(p2.x, T101SiteLayout.SIDEWALK_HEIGHT + 0.005, p2.y)
				if _excluded(pos):
					continue
				var c := (CASES[_rng.randi() % CASES.size()] as Color).srgb_to_linear()
				list.append([Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.85, 1.15)), pos), Color.WHITE, Color(c.r, c.g, c.b, 0.4)])
		StreetKit._copies(self, k[0], StreetKit.part_mesh(k[1]), list, 30.0, false)
		StreetKit._copies(self, String(k[0]) + "Far", StreetKit.part_mesh(String(k[1]) + "_far"), list, 90.0, false, 30.0)


## Police tape lines in front of each tower/mall entrance (visual only). One merged mesh (WP-037: a
## node per post cost a draw call each, and another per shadow pass).
func _police_tape() -> void:
	var k := MeshKit.new()
	k.set_material("tape", _mat("tape", Color(1.0, 0.82, 0.05)))
	k.set_material("post", _mat("tape_post", Color(0.15, 0.15, 0.15)))
	for e in ENTRANCES:
		if e.id == "car_ramp" or StringName(e.id) in open_entrances:
			continue
		var out : Vector3 = e.out
		var along := Vector3(-out.z, 0, out.x)
		var centre : Vector3 = Vector3(e.pos.x, 0.0, e.pos.z) + out * 5.0
		var half := 10.0
		for side in [-1.0, 0.0, 1.0]:
			k.box("post", centre + along * half * side + Vector3(0, T101SiteLayout.SIDEWALK_HEIGHT + 0.5, 0), Vector3(0.08, 1.0, 0.08))
		k.box("tape", centre + Vector3(0, T101SiteLayout.SIDEWALK_HEIGHT + 0.9, 0), Vector3(0.02, 0.08, half * 2.0) if out.z == 0.0 else Vector3(half * 2.0, 0.08, 0.02))
	var tm := MeshInstance3D.new()
	tm.name = "PoliceTape"
	tm.mesh = k.commit()
	tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(tm)


# ------------------------------------------------------------------------------------------- barricades

## Solid barricades (crates, plywood, sandbags) sealing Taipei 101 in story mode, each with an
## interaction prompt that explains why it cannot be passed.
func _barricades() -> void:
	var sandbags := []   # copies of the street parts (WP-208): [xform, colour, custom]
	var pallets := []
	var ply := _mat("plywood", Color(0.92, 0.8, 0.58))
	for e in ENTRANCES:
		if StringName(e.id) in open_entrances:
			continue
		var size : Vector3 = e.size
		var out : Vector3 = e.out
		var body := StaticBody3D.new()
		body.name = "Barricade_" + String(e.id)
		body.position = e.pos
		add_child(body)
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		body.add_child(cs)
		barricade_bodies.append(body)
		# Visual: plywood wall, sandbag row and crates stacked against it, merged into one mesh per
		# barricade (one draw per material, WP-037).
		var along := Vector3(-out.z, 0, out.x)
		var length := maxf(size.x, size.z)
		var k := MeshKit.new()
		k.set_material("ply", ply)
		k.box("ply", Vector3.ZERO, size)
		var n := int(length / 1.9)
		var turned := Basis(Vector3.UP, atan2(out.x, out.z))
		for i in n:
			var t := -length * 0.5 + (i + 0.5) * length / n
			var sp : Vector3 = e.pos + along * t + out * (size.x if out.x != 0.0 else size.z) * 0.5 + out * 0.42
			sp.y = T101SiteLayout.SIDEWALK_HEIGHT
			sandbags.append([Transform3D(turned * Basis(Vector3.UP, PI * (i % 2)), sp), Color.WHITE, Color(1, 1, 1, 0.4)])
			if i % 3 == 1:
				pallets.append([Transform3D(turned * Basis(Vector3.UP, _rng.randf_range(-0.3, 0.3)), sp + out * 1.0), Color.WHITE, Color(1, 1, 1, 0.5)])
		var visual := MeshInstance3D.new()
		visual.name = "Visual"
		visual.mesh = k.commit()
		body.add_child(visual)
		# Painted warning (English only until a CJK font is added).
		var sign := Label3D.new()
		sign.text = "CLOSED\nKEEP OUT"
		sign.font_size = 140
		sign.outline_size = 0
		sign.modulate = Color(0.75, 0.05, 0.03)
		sign.shaded = true
		sign.position = out * ((size.x if out.x != 0.0 else size.z) * 0.5 + 0.02) + Vector3(0, 0.6, 0)
		sign.rotation.y = atan2(out.x, out.z)
		body.add_child(sign)
		# Prompt: a thin interactable just outside the blocking box.
		var face := Vector3(size.x, size.y, size.z)
		if out.x != 0.0:
			face.x = 0.05
		else:
			face.z = 0.05
		var depth := (size.x if out.x != 0.0 else size.z) * 0.5 + 0.06
		var b := T101Button.create(self, Transform3D(Basis.IDENTITY, (e.pos as Vector3) + out * depth), face,
			"Barricaded entrance", func(): pass)
		b.name = "BarricadePrompt_" + String(e.id)
		b.hint = BARRICADE_HINT
	for k : Array in [["Sandbags", "sandbags", sandbags], ["BarricadePallets", "pallet", pallets]]:
		StreetKit._copies(self, k[0], StreetKit.part_mesh(k[1]), k[2], 40.0, true)
		StreetKit._copies(self, String(k[0]) + "Far", StreetKit.part_mesh(String(k[1]) + "_far"), k[2], 200.0, false, 40.0)
