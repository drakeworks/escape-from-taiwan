class_name WorldEdge
extends Node3D
## The end of a region's world (WP-196, D-268): what keeps the player in it, and gets them back if they leave it.
## The movement sweep found Taipei's ground simply ending (a walk off it fell for good) and all three waterfronts to
## be one-way: railings low enough to vault, quay walls too high to climb.
## - walls: unseen, along a rectangle's sides (layer 1: people and cars alike), with a cordon to be seen where the
##   street would otherwise run out into bare ground: concrete barriers and chain-link, open at the exit roads;
## - water: rectangles with a surface height. In over the knees for WATER_S seconds, the player is brought back to where
##   they last stood on dry ground, out of breath;
## - a fall below floor_y: brought back the same way.
## A car that goes in or off comes back too, to where it last stood on its wheels, its driver out beside it.

signal rescued(why: StringName, from: Vector3, to: Vector3)

const HEIGHT := 60.0
const DEPTH := 6.0
const WATER_S := 0.7
const FADE_S := 0.35
const KEEP_S := 1.0            # a dry spot counts once this old (not the last step over the edge)
const CORDON_IN := 1.6         # the cordon's distance inside the wall
const CHUNK := 100.0
const CORDON_SEEN := 220.0
const HINTS := {&"water": "You drag yourself out of the water, soaked and out of breath.", &"fall": "You find your footing again."}

var area := Rect2()
var water : Array = []         # [Rect2, surface y]
var floor_y := -40.0
var walls : StaticBody3D
var rescues := 0
var _dry : Array = []          # [time, position], oldest first
var _cars := {}                # car -> Array of [time, transform]
var _wet := 0.0
var _busy := false
var _t := 0.0
var _tick := 0
var _fade : ColorRect


## Sets one up in [param region]: [param walled] is the rectangle to close (no area: none), [param sides] which of its
## sides ("n", "e", "s", "w"), [param cordon_gaps] rectangles the cordon leaves open; no cordon when [param cordon] is false.
static func setup(region: Node, walled := Rect2(), sides := "nesw", water_in: Array = [], floor_at := -40.0, cordon := false, cordon_gaps: Array = []) -> WorldEdge:
	var e := WorldEdge.new()
	e.name = "WorldEdge"
	e.area = walled
	e.water = water_in
	e.floor_y = floor_at
	region.add_child(e)
	if walled.has_area():
		e._wall(sides, CORDON_IN + 0.25 if cordon else 0.0)   # at the barriers' face, where there are some
		if cordon:
			e._cordon(sides, cordon_gaps)
	return e


static func find(tree: SceneTree) -> WorldEdge:
	return tree.get_first_node_in_group(&"world_edge") as WorldEdge


func _ready() -> void:
	add_to_group(&"world_edge")


## [centre, along the side, length] of a side.
func _side(s: String) -> Array:
	var c := area.get_center()
	match s:
		"n": return [Vector3(c.x, 0, area.position.y), Vector3.RIGHT, area.size.x]
		"s": return [Vector3(c.x, 0, area.end.y), Vector3.RIGHT, area.size.x]
		"w": return [Vector3(area.position.x, 0, c.y), Vector3.BACK, area.size.y]
	return [Vector3(area.end.x, 0, c.y), Vector3.BACK, area.size.y]


func _wall(sides: String, inside: float) -> void:
	walls = StaticBody3D.new()
	walls.name = "Walls"
	walls.set_meta(&"unseen", true)
	add_child(walls)
	var mid := area.get_center()
	for s in sides:
		var d := _side(s)
		var out := ((d[0] as Vector3) - Vector3(mid.x, 0, mid.y)).normalized()
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(d[2] + 4.0, HEIGHT + DEPTH, 2.0) if d[1] == Vector3.RIGHT else Vector3(2.0, HEIGHT + DEPTH, d[2] + 4.0)
		cs.shape = b
		cs.position = d[0] + out * (1.0 - inside) + Vector3(0, (HEIGHT - DEPTH) * 0.5, 0)
		walls.add_child(cs)


## Barriers and chain-link along the sides, in chunks that go with distance.
func _cordon(sides: String, gaps: Array) -> void:
	var barrier := BoxMesh.new()
	barrier.size = Vector3(1.95, 0.85, 0.5)
	barrier.material = T101Materials.get_material("concrete")
	var panel := QuadMesh.new()
	panel.size = Vector2(4.0, 2.2)
	panel.material = _chain_link()
	var post := BoxMesh.new()
	post.size = Vector3(0.07, 3.1, 0.07)
	post.material = T101Materials.get_material("steel_brushed")
	var mid := area.get_center()
	var root := Node3D.new()
	root.name = "Cordon"
	add_child(root)
	for s in sides:
		var d := _side(s)
		var out := ((d[0] as Vector3) - Vector3(mid.x, 0, mid.y)).normalized()
		var line : Vector3 = d[0] - out * CORDON_IN
		var along : Vector3 = d[1]
		var basis := Basis.IDENTITY if along == Vector3.RIGHT else Basis(Vector3.UP, PI * 0.5)
		var half : float = d[2] * 0.5 - CORDON_IN
		var at := -half
		while at < half:
			var end := minf(at + CHUNK, half)
			var sets := {barrier: [], panel: [], post: []}
			var t := at
			while t < end - 0.5:
				var p := line + along * (t + 2.0)
				if !gaps.any(func(g): return (g as Rect2).has_point(Vector2(p.x, p.z))):
					for k in 2:
						sets[barrier].append(Transform3D(basis, p + along * (k * 2.0 - 1.0) + Vector3(0, 0.425, 0)))
					sets[panel].append(Transform3D(basis, p + Vector3(0, 1.95, 0)))
					sets[post].append(Transform3D(basis, p - along * 2.0 + Vector3(0, 1.55, 0)))
				t += 4.0
			for mesh in sets:
				var xs : Array = sets[mesh]
				if xs.is_empty():
					continue
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = mesh
				mm.instance_count = xs.size()
				var origin := line + along * ((at + end) * 0.5)
				for i in xs.size():
					var x : Transform3D = xs[i]
					x.origin -= origin
					mm.set_instance_transform(i, x)
				var mi := MultiMeshInstance3D.new()
				mi.multimesh = mm
				mi.position = origin
				mi.visibility_range_end = CORDON_SEEN
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if mesh == panel else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				root.add_child(mi)
			at = end


## Chain-link: a small drawn mesh pattern, cut out.
static func _chain_link() -> Material:
	var n := 64
	var img := Image.create(n, n, true, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var on : bool = (x + y) % 32 < 3 or (x - y + n) % 32 < 3
			img.set_pixel(x, y, Color(0.62, 0.64, 0.65, 1.0 if on else 0.0))
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA   # blends to a haze with distance (a cut-out would vanish)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.metallic = 0.4
	m.roughness = 0.6
	m.uv1_scale = Vector3(16.0, 8.8, 1.0)
	return m


## Why a body with its middle at [param at] cannot stay there: &"water", &"fall", or &"" when it can.
func lost(at: Vector3) -> StringName:
	if at.y < floor_y:
		return &"fall"
	for w in water:
		if (w[0] as Rect2).has_point(Vector2(at.x, at.z)) and at.y - 0.8 < float(w[1]) - 0.45:
			return &"water"
	return &""


func _physics_process(delta: float) -> void:
	_t += delta
	_tick += 1
	if _busy or _tick % 6 != 0:
		return
	var p := get_tree().get_first_node_in_group(&"Player") as CharacterBody3D
	if p == null or p.get("is_dead"):
		return
	_cars_tick()
	if p.has_meta(&"in_vehicle"):
		_wet = 0.0
		return
	var why := lost(p.global_position)
	if why == &"":
		_wet = 0.0
		if p.is_on_floor():
			_dry.append([_t, p.global_position])
			while _dry.size() > 2 and _dry[1][0] < _t - KEEP_S:
				_dry.remove_at(0)
		return
	_wet += delta * 6.0
	if why == &"water" and _wet < WATER_S:
		return
	_rescue(p, why)


## The last dry spot at least KEEP_S old (else the oldest there is; else the region's default arrival).
func safe_spot() -> Vector3:
	if !_dry.is_empty():
		return _dry[0][1]
	var rm := get_node_or_null(^"/root/RegionManager")
	var def : RegionDefinition = rm.current() if rm else null
	var c := get_parent().find_child(String(def.default_connector), true, false) as Node3D if def else null
	return c.global_position + Vector3(0, 0.9, 0) if c else Vector3(0, 1.0, 0)


func _rescue(p: CharacterBody3D, why: StringName) -> void:
	_busy = true
	_wet = 0.0
	var from := p.global_position
	await _dim(1.0)
	if !is_instance_valid(p):
		_busy = false
		return
	var to := safe_spot()
	p.velocity = Vector3.ZERO
	p.set("last_velocity", Vector3.ZERO)
	p.set("_was_on_floor", true)   # no landing (nor its damage) for the way down
	# The server sweeps a teleported kinematic body along the way: without its collision (as in DrivableCar.exit).
	var layer := p.collision_layer
	var mask := p.collision_mask
	p.collision_layer = 0
	p.collision_mask = 0
	p.set_physics_process(false)
	p.global_position = to + Vector3(0, 0.05, 0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if !is_instance_valid(p):
		_busy = false
		return
	p.collision_layer = layer
	p.collision_mask = mask
	p.set_physics_process(true)
	if why == &"water":
		var st = p.get("stamina_attribute")
		if st:
			st.set_attribute(0.0, st.value_max)
	rescues += 1
	var pic = p.get("player_interaction_component")
	if pic:
		pic.send_hint(null, HINTS[why])
	rescued.emit(why, from, to)
	await _dim(0.0)
	_busy = false


func _dim(to: float) -> void:
	if _fade == null:
		var layer := CanvasLayer.new()
		layer.layer = 60
		add_child(layer)
		_fade = ColorRect.new()
		_fade.color = Color(0, 0, 0, 0)
		_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
		layer.add_child(_fade)
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", to, FADE_S)
	await tw.finished


## Cars: where each last stood on its wheels; one in the water or off the world goes back there.
func _cars_tick() -> void:
	for c in get_tree().get_nodes_in_group(&"drivable_cars"):
		var car := c as DrivableCar
		if car == null or car.stowed or car.freeze and car.driver == null:
			continue
		var at := car.global_position
		if lost(at + Vector3(0, 0.8, 0)) == &"":
			if car.global_basis.y.y > 0.8 and car.linear_velocity.y > -1.0:
				var h : Array = _cars.get(car, [])
				h.append([_t, car.global_transform])
				while h.size() > 2 and h[1][0] < _t - KEEP_S * 2.0:
					h.remove_at(0)
				_cars[car] = h
			continue
		if !_cars.has(car):
			continue
		var x : Transform3D = _cars[car][0][1]
		car.linear_velocity = Vector3.ZERO
		car.angular_velocity = Vector3.ZERO
		car.global_transform = x.translated(Vector3(0, 0.15, 0))
		PhysicsServer3D.body_set_state(car.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, car.global_transform)
		car.throttle_input = 0.0
		car.engine_on = false
		rescues += 1
		rescued.emit(&"car", at, x.origin)
		if car.driver:
			var pic = car.driver.get("player_interaction_component")
			if pic:
				pic.send_hint(null, "The car ends up back on dry ground, stalled.")
