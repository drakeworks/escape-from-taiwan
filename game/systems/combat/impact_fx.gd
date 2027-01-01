class_name ImpactFx
extends RefCounted
## WP-093 stage 2 (D-180): what a hit looks like. A shot or a blow that lands makes a short burst by what it struck
## and, on the world, a mark that stays:
## - flesh (a hit zone, or anything whose Damageable belongs to a character): a spray of blood along the blow and a
##   splat on the ground under it;
## - the world, by FootstepSurfaces' surface at the point (the face's material key, the overlay, the body):
##   metal throws sparks, wood splinters, water splashes, dirt kicks up, concrete, asphalt, tile and the rest
##   puff dust; a bullet hole stays (a shot only; a blow leaves none).
## Marks are Decals, pooled: past MAX_DECALS the oldest goes. A mark on something that moves (a car, a door) is its
## child, so it moves with it. Bursts are one-shot CPU particles, at most MAX_BURSTS alive (more are skipped).
## Pictures: tools/assets/effects/make_fx.py (blood, holes) and Kenney's particle pack (smoke, trails, assets/open/effects). Counts per
## kind are kept for tests.
## WP-206: a burst is made of layers (drops and a mist, sparks and their smoke, chips and a puff); blood reaches a wall close behind and runs
## down it, and gathers under a body ([method pool]); holes differ by what they are in. How much blood is the player's choice
## (Accessibility.gore): &"full", &"less" (no walls, no pools, half the size) or &"none" (a puff of dust says a hit landed).

const MAX_DECALS := 64
const MAX_BURSTS := 16
const HOLE_SIZE := 0.12
const BLOOD_SIZE := Vector2(0.55, 1.0)
const SPATTER_REACH := 2.4      # a wall this near behind a wound gets some
const WORLD_MASK := 1
const FX := "res://assets/VFX/fx/"
const KIT := "res://assets/open/effects/"
## Surface -> burst kind.
const SURFACE_KIND := {&"metal": &"sparks", &"wood": &"splinters", &"water": &"splash", &"dirt": &"dirt", &"glass": &"shards"}
## Burst kind -> the mark a shot leaves.
const HOLES := {&"sparks": &"hole_metal", &"splinters": &"hole_wood", &"shards": &"hole_glass"}
## Burst kind -> layers. Of each: [what is thrown ("drop", "streak", "sliver" or a picture), colour, amount, speed from, to, lifetime, gravity,
## size at first, at last (m), spread (degrees), glows].
const LAYERS := {
	&"blood": [["drop", Color(0.34, 0.012, 0.010), 16, 1.0, 3.8, 0.70, 1.0, 0.026, 0.016, 30.0, false], [FX + "smoke_c.png", Color(0.30, 0.012, 0.012, 0.60), 5, 0.3, 1.3, 0.38, 0.12, 0.10, 0.36, 24.0, false]],
	&"sparks": [["streak", Color(1.0, 0.72, 0.32), 14, 2.5, 7.5, 0.30, 0.7, 0.05, 0.02, 48.0, true], [FX + "smoke_a.png", Color(0.62, 0.62, 0.62, 0.22), 3, 0.2, 0.7, 0.60, -0.03, 0.06, 0.26, 40.0, false], [KIT + "circle_05.png", Color(1.0, 0.80, 0.50), 1, 0.0, 0.0, 0.07, 0.0, 0.22, 0.10, 0.0, true]],
	&"dust": [["drop", Color(0.44, 0.42, 0.38), 10, 0.8, 3.4, 0.55, 1.0, 0.020, 0.014, 46.0, false], [FX + "smoke_b.png", Color(0.66, 0.63, 0.57, 0.50), 6, 0.2, 1.3, 0.90, -0.02, 0.08, 0.46, 34.0, false]],
	&"splinters": [["sliver", Color(0.55, 0.38, 0.20), 11, 1.2, 4.0, 0.65, 1.0, 0.05, 0.045, 44.0, false], [FX + "smoke_a.png", Color(0.55, 0.44, 0.30, 0.34), 4, 0.2, 0.9, 0.70, 0.0, 0.06, 0.30, 34.0, false]],
	&"splash": [["drop", Color(0.80, 0.88, 0.92, 0.85), 20, 1.4, 3.6, 0.60, 1.0, 0.022, 0.012, 26.0, false], [FX + "smoke_c.png", Color(0.86, 0.92, 0.95, 0.40), 4, 0.3, 1.0, 0.45, 0.2, 0.10, 0.34, 30.0, false]],
	&"dirt": [[FX + "clods.png", Color(0.20, 0.15, 0.10), 4, 0.6, 2.0, 0.42, 0.7, 0.12, 0.34, 30.0, false], ["drop", Color(0.24, 0.18, 0.12), 12, 1.0, 3.2, 0.60, 1.0, 0.024, 0.018, 40.0, false], [FX + "smoke_b.png", Color(0.42, 0.34, 0.24, 0.42), 4, 0.2, 0.9, 0.85, 0.0, 0.10, 0.44, 34.0, false]],
	# WP-240: a gas canister going up: the flash, the ball of fire, sparks and bits thrown out, black smoke that stays
	&"blast": [[KIT + "circle_05.png", Color(1.0, 0.86, 0.60), 1, 0.0, 0.1, 0.16, 0.0, 3.2, 5.0, 0.0, true], [KIT + "smoke_07.png", Color(1.0, 0.42, 0.12), 12, 1.2, 5.0, 0.55, -0.12, 0.9, 2.5, 180.0, true],
		["streak", Color(1.0, 0.62, 0.22), 26, 4.0, 13.0, 0.75, 0.8, 0.10, 0.03, 85.0, true], ["sliver", Color(0.10, 0.09, 0.08), 12, 3.0, 9.0, 1.1, 1.0, 0.09, 0.08, 70.0, false],
		[FX + "smoke_b.png", Color(0.13, 0.12, 0.11, 0.62), 14, 0.8, 3.4, 2.6, -0.10, 0.9, 3.0, 95.0, false]],
	# one cracker of a string: a small star, a few sparks, shreds of red paper, a wisp
	&"crackle": [[KIT + "scorch_01.png", Color(1.0, 0.80, 0.45), 1, 0.0, 0.1, 0.07, 0.0, 0.30, 0.42, 0.0, true], ["streak", Color(1.0, 0.74, 0.36), 5, 1.5, 4.5, 0.22, 0.6, 0.05, 0.02, 80.0, true],
		["sliver", Color(0.62, 0.04, 0.03), 4, 1.0, 2.8, 0.75, 0.8, 0.030, 0.026, 60.0, false], [FX + "smoke_a.png", Color(0.80, 0.79, 0.76, 0.34), 2, 0.2, 0.8, 0.95, -0.05, 0.12, 0.55, 50.0, false]],
	# what an extinguisher blows out
	&"powder": [[FX + "smoke_b.png", Color(1.45, 1.48, 1.52, 0.42), 30, 3.0, 9.5, 1.5, 0.02, 0.10, 1.15, 11.0, false]],
	&"brick": [["sliver", Color(0.40, 0.13, 0.08), 12, 0.9, 3.2, 0.70, 1.0, 0.045, 0.040, 55.0, false], [FX + "smoke_b.png", Color(0.62, 0.40, 0.32, 0.46), 5, 0.2, 1.0, 0.85, -0.02, 0.08, 0.46, 40.0, false]],
	&"tiles": [["sliver", Color(0.86, 0.84, 0.74), 16, 1.0, 3.4, 0.80, 1.0, 0.050, 0.048, 60.0, false], ["sliver", Color(0.04, 0.30, 0.14), 10, 1.0, 3.2, 0.80, 1.0, 0.046, 0.044, 60.0, false]],
	&"shards": [["sliver", Color(0.82, 0.90, 0.92, 0.80), 14, 1.0, 3.6, 0.65, 1.0, 0.034, 0.030, 50.0, false], [FX + "smoke_c.png", Color(0.90, 0.94, 0.95, 0.24), 3, 0.2, 0.7, 0.40, 0.0, 0.06, 0.22, 34.0, false]],
}
## Mark -> its pictures.
const PICTURES := {&"blood": ["splat_0", "splat_1", "splat_2", "splat_3"], &"spatter": ["spatter_0", "spatter_1", "spatter_2", "spatter_3"], &"pool": ["pool"],
	&"hole": ["hole_concrete"], &"hole_metal": ["hole_metal"], &"hole_wood": ["hole_wood"], &"hole_glass": ["hole_glass"]}

static var counts := {}
static var decals : Array[Decal] = []
static var bursts : Array[CPUParticles3D] = []
static var _textures := {}
static var _meshes := {}


## The kind of burst for a hit on [param collider] at [param pos] (a ray along [param dir]).
static func kind_for(tree: SceneTree, collider: Object, pos: Vector3, dir: Vector3) -> StringName:
	if is_flesh(collider):
		return &"blood"
	var hit := probe(tree, pos, dir)
	if hit.is_empty():
		hit = {"position": pos, "collider": collider}
	var s := FootstepSurfaces.surface_of(tree, hit)
	if String(s[1]).contains("glass") or (collider is Node and String((collider as Node).name).to_lower().contains("glass")):
		return &"shards"
	return SURFACE_KIND.get(s[0], &"dust")


## True for a character's body or hit zone.
static func is_flesh(collider: Object) -> bool:
	if !(collider is Node):
		return false
	var hz := HitZone.of(collider as Node)
	if hz:
		return true
	var d := Damageable.on(collider as Node)
	return d != null and d.get_parent() is CharacterBody3D or collider is CharacterBody3D


## A short ray through [param pos] along [param dir] against the world: its face, normal and collider ({} none).
static func probe(tree: SceneTree, pos: Vector3, dir: Vector3) -> Dictionary:
	var scene := tree.current_scene as Node3D
	if scene == null or !scene.is_inside_tree():
		return {}
	var d := dir.normalized() if dir.length() > 0.001 else Vector3.DOWN
	var q := PhysicsRayQueryParameters3D.create(pos - d * 0.15, pos + d * 0.15, WORLD_MASK)
	return scene.get_world_3d().direct_space_state.intersect_ray(q)


## The effects of a hit: a burst by what was struck, and a mark (a bullet hole when [param hole], blood on the
## ground for flesh). Returns the burst's kind.
static func impact(tree: SceneTree, collider: Object, pos: Vector3, dir: Vector3, hole := true) -> StringName:
	if collider is Node and (collider as Node).has_meta(&"unseen"):
		return &""   # the world's edge (WorldEdge): nothing there to chip
	var kind := kind_for(tree, collider, pos, dir)
	counts[kind] = int(counts.get(kind, 0)) + 1
	var d := dir.normalized() if dir.length() > 0.001 else Vector3.FORWARD
	if kind == &"blood":
		var much := gore(tree)
		burst(tree, pos, d, kind if much != &"none" else &"dust")
		if much == &"none":
			return kind
		var down := _ray(tree, pos + Vector3(0, 0.2, 0), pos + Vector3(0, -3.0, 0))
		if !down.is_empty():
			var sz := randf_range(BLOOD_SIZE.x, BLOOD_SIZE.y) * (1.0 if much == &"full" else 0.5)
			mark(tree, down.position, down.normal, &"blood", sz, down.collider)
		if much == &"full":
			var wall := _ray(tree, pos, pos + d * SPATTER_REACH)
			if !wall.is_empty() and absf((wall.normal as Vector3).y) < 0.5:
				mark(tree, wall.position, wall.normal, &"spatter", randf_range(0.7, 1.15), wall.collider)
		return kind
	var hit := probe(tree, pos, d)
	var n : Vector3 = hit.normal if !hit.is_empty() else -d
	burst(tree, pos + n * 0.02, (n - d * 0.3).normalized(), kind)
	if hole and !hit.is_empty() and kind != &"splash":
		mark(tree, hit.position, n, HOLES.get(kind, &"hole"), HOLE_SIZE * (2.6 if kind == &"shards" else randf_range(0.9, 1.4)), hit.collider)
	return kind


## How much blood is shown: &"full", &"less" or &"none" (Accessibility.gore).
static func gore(tree: SceneTree) -> StringName:
	var acc := tree.root.get_node_or_null(^"Accessibility") if tree else null
	return StringName(acc.gore) if acc else &"full"


## Blood that gathers on the ground under [param at], where a body lies: it spreads for some seconds.
static func pool(tree: SceneTree, at: Vector3, size := 1.1) -> Decal:
	if gore(tree) != &"full":
		return null
	var down := _ray(tree, at + Vector3(0, 0.4, 0), at + Vector3(0, -1.5, 0))
	if down.is_empty() or (down.normal as Vector3).y < 0.8:
		return null
	var dc := mark(tree, down.position, down.normal, &"pool", size, down.collider)
	if dc:
		var full := dc.size
		dc.size = Vector3(full.x * 0.18, full.y, full.z * 0.18)
		dc.create_tween().tween_property(dc, "size", full, 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	return dc


static func _ray(tree: SceneTree, a: Vector3, b: Vector3) -> Dictionary:
	var scene := tree.current_scene as Node3D
	if scene == null:
		return {}
	return scene.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, WORLD_MASK))


## A one-shot burst of [param kind] at [param pos], thrown along [param dir]. Null when too many are alive. The first layer to end is a child of
## the last.
static func burst(tree: SceneTree, pos: Vector3, dir: Vector3, kind: StringName) -> CPUParticles3D:
	bursts = bursts.filter(func(b): return is_instance_valid(b))
	var scene := tree.current_scene
	if scene == null or bursts.size() >= MAX_BURSTS:
		return null
	var layers := (LAYERS[kind] as Array).duplicate()
	layers.sort_custom(func(a: Array, b: Array) -> bool: return a[5] > b[5])
	var p : CPUParticles3D
	for k in layers.size():
		var l := layer(layers[k])
		lit(l, layers[k], tree)
		if k == 0:
			p = l
		else:
			p.add_child(l)
	p.name = "Impact_%s" % kind
	scene.add_child(p, true)
	p.global_position = pos
	var fwd := dir.normalized() if dir.length() > 0.001 else Vector3.UP
	p.global_basis = Basis.looking_at(fwd, Vector3.UP if absf(fwd.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT)
	p.emitting = true
	for l in p.get_children():
		(l as CPUParticles3D).emitting = true
	p.finished.connect(p.queue_free)
	bursts.append(p)
	return p


## Smoke and mist are drawn without light (a lit sheet seen from its dark side is black): their colour is dimmed by the hour and by a roof.
static func lit(p: CPUParticles3D, cfg: Array, tree: SceneTree) -> void:
	if cfg[10] or cfg[0] in ["drop", "streak", "sliver"]:
		return
	var l := tree.get_first_node_in_group(&"t101_lighting") if tree else null
	var day := 0.62
	if l:
		day = lerpf(0.62, 0.075, clampf(float(l.get("lamps")), 0.0, 1.0)) * (1.0 - 0.7 * clampf(float(l.get("indoor_dim")), 0.0, 1.0))
	var c : Color = cfg[1]
	p.color = Color(c.r * day, c.g * day, c.b * day, c.a)


## Every material the bursts use (for the shader warm-up).
static func materials() -> Array[Material]:
	var out : Array[Material] = []
	for kind : StringName in LAYERS:
		for l : Array in LAYERS[kind]:
			var m := (_thrown(l[0], l[10]) as PrimitiveMesh).material
			if !out.has(m):
				out.append(m)
	return out


## One layer's emitter, thrown along its -z (see [constant LAYERS]).
static func layer(cfg: Array) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.explosiveness = 0.96
	p.amount = cfg[2]
	p.lifetime = cfg[5]
	p.direction = Vector3(0, 0, -1)
	p.spread = cfg[9]
	p.initial_velocity_min = cfg[3]
	p.initial_velocity_max = cfg[4]
	p.gravity = Vector3(0, -9.8 * cfg[6], 0)
	p.local_coords = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var what : String = cfg[0]
	var solid := what in ["drop", "streak", "sliver"]
	var big := maxf(cfg[7], cfg[8])
	p.scale_amount_min = big * 0.65
	p.scale_amount_max = big * 1.2
	var grow := Curve.new()
	grow.add_point(Vector2(0, cfg[7] / big))
	grow.add_point(Vector2(1, cfg[8] / big))
	p.scale_amount_curve = grow
	p.color = cfg[1]
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0) if !solid else Color(1, 1, 1, 1))
	if !solid:
		fade.add_point(0.35, Color(1, 1, 1, 0.8))
		p.damping_min = cfg[4] * 1.2
		p.damping_max = cfg[4] * 1.8
	p.color_ramp = fade
	if what in ["streak", "sliver"]:
		p.particle_flag_align_y = true
	else:
		p.angle_min = 0.0
		p.angle_max = 360.0
	p.mesh = _thrown(what, cfg[10])
	return p


## The unit mesh of what a layer throws, its material on it.
static func _thrown(what: String, glow: bool) -> Mesh:
	var key := "%s|%s" % [what, glow]
	if _meshes.has(key):
		return _meshes[key]
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = false
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if glow or !what in ["drop", "streak", "sliver"] else BaseMaterial3D.SHADING_MODE_PER_PIXEL   # smoke: see lit()
	m.roughness = 0.35 if what == "drop" else 0.9
	if glow:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = Color(1.7, 1.5, 1.2)
		m.disable_fog = true
	var mesh : Mesh
	if what in ["streak", "sliver"]:
		var box := BoxMesh.new()
		box.size = Vector3(0.10, 1.0, 0.10) if what == "streak" else Vector3(0.16, 1.0, 0.10)
		mesh = box
		if !glow:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	else:
		mesh = QuadMesh.new()
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.billboard_keep_scale = true
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR if what == "drop" else BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = load(FX + "drop.png" if what == "drop" else what)
		if what != "drop":
			m.proximity_fade_enabled = true
			m.proximity_fade_distance = 0.12
			m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	(mesh as PrimitiveMesh).material = m
	_meshes[key] = mesh
	return mesh


## A mark of [param what] (&"hole", &"blood") at [param pos] on a surface facing [param normal], [param size] m
## across; a child of [param on] when that moves. Returns the Decal.
static func mark(tree: SceneTree, pos: Vector3, normal: Vector3, what: StringName, size: float, on: Object = null) -> Decal:
	var scene := tree.current_scene as Node3D
	if scene == null:
		return null
	decals = decals.filter(func(d): return is_instance_valid(d))
	while decals.size() >= MAX_DECALS:
		var old : Decal = decals.pop_front()
		old.queue_free()
	var dc := Decal.new()
	dc.name = "Mark_%s" % what
	var many : int = (PICTURES.get(what, PICTURES[&"hole"]) as Array).size()
	dc.texture_albedo = texture(what, randi() % many)
	if what in [&"blood", &"spatter", &"pool"]:   # wet: it catches the light
		dc.texture_orm = load(FX + "wet.png")
	dc.size = Vector3(size, 0.12, size)
	dc.normal_fade = 0.35
	dc.distance_fade_enabled = true
	dc.distance_fade_begin = 28.0
	dc.distance_fade_length = 8.0
	dc.upper_fade = 0.2
	dc.lower_fade = 0.2
	dc.cull_mask = 1
	var parent : Node = scene
	if on is Node3D and (on is RigidBody3D or on is CharacterBody3D or on is AnimatableBody3D or on is VehicleBody3D):
		parent = on
	parent.add_child(dc, true)
	var n := normal.normalized() if normal.length() > 0.001 else Vector3.UP
	var side := Vector3.FORWARD if absf(n.dot(Vector3.FORWARD)) < 0.95 else Vector3.RIGHT
	var x := side.cross(n).normalized()
	var z := x.cross(n).normalized()
	var b := Basis(x, n, z).rotated(n, randf() * TAU)   # the decal projects along its -Y: into the surface
	if what == &"spatter":   # its drips run down
		var down := (Vector3.DOWN - n * Vector3.DOWN.dot(n)).normalized()
		b = Basis(n.cross(down).normalized(), n, down)
	dc.global_transform = Transform3D(b, pos)
	decals.append(dc)
	return dc


## A mark's picture, the [param k]th of its kind.
static func texture(what: StringName, k := 0) -> Texture2D:
	var names : Array = PICTURES.get(what, PICTURES[&"hole"])
	var n : String = names[k % names.size()]
	if !_textures.has(n):
		_textures[n] = load(FX + n + ".png")
	return _textures[n]
