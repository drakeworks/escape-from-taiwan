@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name T101BackdropBuilder
extends Node3D
## Distant context beyond the modelled streets: the rest of the Taipei basin as low-detail massing
## (one MultiMesh), a far ground plane, the Four Beasts hills east-south-east of the tower including
## Elephant Mountain (V: position from published coordinates, ~183 m), and the mountains ringing the basin (E).
## No collision: the player cannot reach it.

@export var build_on_ready := true
@export var city_inner := 720.0
@export var city_outer := 2600.0
@export var city_count := 1400
@export var seed_ := 7
## The far city as blocks of flats with windows (StreetKit.block_material, WP-208), as the game shows it, not plain concrete.
@export var street_blocks := false
## Only the blocks of the far city: the ground and the hills are drawn by another ([BasinCity] in the game, WP-232).
@export var blocks_only := false
## The part of the ground (x, z) where one can walk: no block of the far city stands in it (29 did, some in the middle of a road: WP-224).
@export var keep_clear := Rect2()


func _ready() -> void:
	if build_on_ready:
		build()


func build() -> void:
	for c in get_children():
		c.queue_free()
	var kit := MeshKit.new()
	kit.collide = false
	T101Materials.apply(kit, ["neighbour_concrete", "grass", "foliage_dark", "concrete_dark"])
	# Far ground (urban grey), slightly below street level so it never z-fights the modelled area.
	var r := 9000.0
	kit.quad("concrete_dark", Vector3(-r, -0.3, -r), Vector3(r, -0.3, -r), Vector3(r, -0.3, r), Vector3(-r, -0.3, r), Vector3.UP)
	# Four Beasts hills (Elephant Mountain at ~(1160, 700), V position; E shapes) and the basin rim (E).
	_hill(kit, Vector2(1160, 700), 380.0, 183.0, 11)
	_hill(kit, Vector2(1500, 1050), 420.0, 240.0, 12)   # Lion / Leopard (E)
	_hill(kit, Vector2(1900, 650), 520.0, 330.0, 13)    # Tiger (E)
	_hill(kit, Vector2(1650, 1600), 700.0, 370.0, 14)   # Nangang hills (E)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in 26:
		var ang := TAU * i / 26.0 + rng.randf_range(-0.08, 0.08)
		var dist := rng.randf_range(5200, 7800)
		var height := rng.randf_range(350, 900)
		if absf(angle_difference(ang, -PI * 0.5)) < 0.6:
			height *= 1.4 # Yangmingshan to the north (E)
		_hill(kit, Vector2(cos(ang), sin(ang)) * dist, rng.randf_range(1600, 2600), height, 20 + i)
	if !blocks_only:
		var mi := MeshInstance3D.new()
		mi.name = "Terrain"
		mi.mesh = kit.commit()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	_far_city(rng)


func _hill(kit: MeshKit, c: Vector2, radius: float, height: float, s: int) -> void:
	var rings := 6
	var segs := 18
	var n := FastNoiseLite.new()
	n.seed = s
	n.frequency = 0.004
	var prev : Array = []
	for ri in rings + 1:
		var t := float(ri) / rings
		var ring : Array = []
		for si in segs:
			var a := TAU * si / segs
			var rr := radius * (1.0 - t) * (0.85 + 0.3 * n.get_noise_2d(si * 13.0, s))
			var hh := height * (0.5 - 0.5 * cos(t * PI)) * (0.9 + 0.2 * n.get_noise_2d(si * 7.0, ri * 5.0))
			ring.append(Vector3(c.x + cos(a) * rr, hh - 0.3, c.y + sin(a) * rr))
		if ri > 0:
			for si in segs:
				var j := (si + 1) % segs
				var key := "foliage_dark" if t > 0.15 else "grass"
				kit.quad(key, prev[si], prev[j], ring[j], ring[si], Vector3.UP)
		prev = ring


func _far_city(rng: RandomNumberGenerator) -> void:
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	box.material = T101Materials.get_material("neighbour_concrete")
	var transforms : Array[Transform3D] = []
	for i in city_count:
		var ang := rng.randf() * TAU
		var dist := sqrt(rng.randf_range(city_inner * city_inner, city_outer * city_outer))
		var p := Vector2(cos(ang), sin(ang)) * dist
		# Keep the Four Beasts hills free of buildings.
		if p.distance_to(Vector2(1500, 900)) < 900.0:
			continue
		var h := rng.randf_range(12, 45) if rng.randf() < 0.9 else rng.randf_range(60, 140)
		var w := rng.randf_range(18, 45)
		var d := rng.randf_range(18, 45)
		if keep_clear.has_area() and keep_clear.intersects(Rect2(p - Vector2(w, d) * 0.5, Vector2(w, d))):
			continue
		transforms.append(Transform3D(Basis.from_scale(Vector3(w, h, d)), Vector3(p.x, h * 0.5 - 0.3, p.y)))
	var tints := [Color(0.62, 0.60, 0.56), Color(0.70, 0.66, 0.57), Color(0.55, 0.42, 0.36), Color(0.52, 0.55, 0.55)] if street_blocks else [Color.WHITE]
	for t in tints.size():
		var part := transforms.filter(func(x: Transform3D) -> bool: return posmod(int(x.origin.x * 3.0) + int(x.origin.z), tints.size()) == t)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = box if t == 0 else box.duplicate()
		if street_blocks:
			(mm.mesh as BoxMesh).material = StreetKit.block_material(tints[t])
		mm.instance_count = part.size()
		for i in part.size():
			mm.set_instance_transform(i, part[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "FarCity" if t == 0 else "FarCity%d" % t
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)
