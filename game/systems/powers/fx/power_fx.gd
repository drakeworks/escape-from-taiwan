class_name PowerFx
extends RefCounted
## WP-218 (D-291): what the powers share besides their particles (PowerParticles): sounds where they happen, short flashes of light, the shout that is written
## in the air when something lands (啪! 碰!), a wave over the ground, a streak behind what flies.

const FX := "res://assets/powers/fx/"
const SOUNDS := "res://assets/Audio/Powers/"
## Lights alive at once: a storm of rockets lights the street with these, the newest burst taking the oldest's.
const LIGHTS := 5
const TRIM_DB := -2.0               # all of them together (WP-249)
enum Word { SLAP, WHACK }

static var _takes := {}                 # sound -> its takes (kept)
static var played := {}                 # sound -> how often (for the tests)
static var _lights : Array[OmniLight3D] = []
static var _next := 0


## Plays [param n] at [param at] (world). Several takes of one sound are files n_0, n_1...: one of them, by chance.
static func sound(tree: SceneTree, n: StringName, at: Vector3, db := 0.0, pitch := 1.0, reach := 9.0) -> AudioStreamPlayer3D:
	played[n] = int(played.get(n, 0)) + 1
	var of := takes(n)
	if of.is_empty():
		return null
	var a := AudioStreamPlayer3D.new()
	a.stream = of[randi() % of.size()]
	a.bus = &"World"
	a.unit_size = reach
	a.max_distance = reach * 14.0
	a.pitch_scale = pitch
	tree.current_scene.add_child(a)
	a.global_position = at
	Ear.heard(a, db + TRIM_DB)
	a.finished.connect(a.queue_free)
	a.play()
	return a


## The takes of a sound, read once and kept.
static func takes(n: StringName) -> Array:
	if !_takes.has(n):
		var out := []
		var f := "%s%s.ogg" % [SOUNDS, n]
		if ResourceLoader.exists(f):
			out.append(load(f))
		while ResourceLoader.exists("%s%s_%d.ogg" % [SOUNDS, n, out.size()]):
			out.append(load("%s%s_%d.ogg" % [SOUNDS, n, out.size()]))
		_takes[n] = out
	return _takes[n]


## A light at [param at] that dies in [param sec].
static func flash(tree: SceneTree, at: Vector3, c: Color, energy: float, reach: float, sec := 0.25) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_lights = _lights.filter(func(x): return is_instance_valid(x) and x.is_inside_tree())
	var l : OmniLight3D
	if _lights.size() < LIGHTS:
		l = OmniLight3D.new()
		l.shadow_enabled = false
		tree.current_scene.add_child(l)
		_lights.append(l)
	else:
		_next = (_next + 1) % _lights.size()
		l = _lights[_next]
		if l.has_meta(&"tw") and l.get_meta(&"tw"):
			(l.get_meta(&"tw") as Tween).kill()
	l.global_position = at
	l.light_color = c
	l.omni_range = reach
	l.light_energy = energy
	l.visible = true
	var tw := l.create_tween()
	l.set_meta(&"tw", tw)
	tw.tween_property(l, "light_energy", 0.0, sec).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func(): l.visible = false)


## 啪! or 碰! in the air at [param at], [param size] m high (more when it is far off: it must be read): it springs up, hangs a moment and is gone.
static func word(tree: SceneTree, w: Word, at: Vector3, size := 0.6) -> Sprite3D:
	var cam := tree.root.get_viewport().get_camera_3d()
	if cam:
		size = maxf(size, minf(cam.global_position.distance_to(at) * 0.135, 2.4))
	var s := Sprite3D.new()
	s.texture = load(FX + "words.png")
	s.hframes = 2
	s.frame = w
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.no_depth_test = true
	s.render_priority = 3
	s.pixel_size = size / 512.0
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.add_to_group(&"power_words")
	tree.current_scene.add_child(s)
	s.global_position = at
	s.scale = Vector3.ONE * 0.35
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector3.ONE, 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(s, "global_position", at + Vector3(0, 0.12, 0), 0.11)
	tw.tween_interval(0.22)
	tw.tween_property(s, "global_position", at + Vector3(0, 0.40, 0), 0.22).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(s, "modulate:a", 0.0, 0.22)
	tw.tween_callback(s.queue_free)
	return s


## A wave over the ground at [param at], out to [param reach] m in [param sec]: dust in a ring, and the air bent above it.
## Puffs of it stand up along its front (WP-223). In a wedge: [param half] (rad) each side of [param ahead].
static func wave(tree: SceneTree, at: Vector3, reach: float, sec: float, c: Color, height := 1.1, bend := 1.0, half := PI, ahead := Vector3.FORWARD) -> Node3D:
	var root := Node3D.new()
	root.name = "PowerWave"
	tree.current_scene.add_child(root)
	root.global_position = at
	var ring := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2.ONE * reach * 2.0
	ring.mesh = pm
	ring.position.y = 0.06
	var m := ShaderMaterial.new()
	m.shader = load("res://game/systems/powers/fx/wave.gdshader")
	m.set_shader_parameter(&"tint", c)
	m.set_shader_parameter(&"half_angle", half + (1.0 if half >= PI else 0.25))
	ring.material_override = m
	ring.rotation.y = atan2(-ahead.x, -ahead.z)
	var fx := PowerParticles.of(tree)
	var n := int(clampf(reach * 9.0, 14.0, 56.0) * maxf(half / PI, 0.45))
	for i in n:
		var d := ahead.rotated(Vector3.UP, lerpf(-half, half, (i + randf()) / n))
		var v := reach * 3.1 / sec * 0.62                    # with this drag they come out where the front does
		fx.puff(randi() % 8, at + d * reach * 0.08 + Vector3(0, 0.12, 0), d * v * randf_range(0.8, 1.05) + Vector3(0, randf_range(0.1, 0.9), 0), Vector2(0.35, randf_range(0.8, 1.6) * height), sec * randf_range(1.2, 2.2), Color(c, c.a * 0.42), 0.0, 3.1 / sec * 0.62, 0.12, 0.0, randf_range(-0.15, 0.15))
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ring)
	var acc := tree.root.get_node_or_null(^"Accessibility")
	if acc and acc.motion() <= 0.0:      # reduced motion: the picture is not bent
		bend = 0.0
	var tw := root.create_tween()
	tw.tween_method(func(k: float): m.set_shader_parameter(&"k", k), 0.0, 1.0, sec).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	if bend > 0.0:
		var wall := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 1.0
		cm.bottom_radius = 1.0
		cm.height = 1.0
		cm.cap_top = false
		cm.cap_bottom = false
		cm.radial_segments = 48
		cm.rings = 1
		wall.mesh = cm
		var b := ShaderMaterial.new()
		b.shader = load("res://game/systems/powers/fx/bend.gdshader")
		b.render_priority = -100
		wall.material_override = b
		wall.position.y = height * 0.5
		wall.scale = Vector3(0.3, height, 0.3)
		wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(wall)
		tw.parallel().tween_property(wall, "scale", Vector3(reach, height, reach), sec).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.parallel().tween_method(func(k: float): b.set_shader_parameter(&"strength", 0.05 * bend * (1.0 - k)), 0.0, 1.0, sec)
	tw.tween_callback(root.queue_free)
	return root


static var _bowl : ArrayMesh
## A push through the air from [param from] to [param to] in [param sec]: a bowl of thick air, [param r0] m wide at first and [param r1] at last
## (push.gdshader). The colour's alpha: how much is seen of its threads. Nothing under reduced motion but the threads.
static func push(tree: SceneTree, from: Vector3, to: Vector3, r0: float, r1: float, sec: float, c: Color, bend := 0.05, delay := 0.0) -> MeshInstance3D:
	if _bowl == null:
		_bowl = _make_bowl()
	var acc := tree.root.get_node_or_null(^"Accessibility")
	if acc and acc.motion() <= 0.0:
		bend = 0.0
	var mi := MeshInstance3D.new()
	mi.name = "PowerPush"
	mi.mesh = _bowl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = load("res://game/systems/powers/fx/push.gdshader")
	m.render_priority = -99
	m.set_shader_parameter(&"tint", c)
	m.set_shader_parameter(&"bend", bend)
	mi.material_override = m
	mi.visible = false
	tree.current_scene.add_child(mi)
	var d := (to - from).normalized() if from.distance_to(to) > 0.01 else Vector3.FORWARD
	var b := Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT)
	var tw := mi.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_callback(mi.show)
	tw.tween_method(func(k: float):
		var r := lerpf(r0, r1, k)
		mi.global_transform = Transform3D(b * Basis.from_scale(Vector3(r, r, r)), from.lerp(to, k))
		m.set_shader_parameter(&"k", k), 0.0, 1.0, sec).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(mi.queue_free)
	return mi


## A bowl of radius 1, bulging .42 towards -Z; UV.x round it, UV.y from its middle to its rim.
static func _make_bowl() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 64
	var rows := 10
	for i in rows + 1:
		var v := i / float(rows)
		for k in seg + 1:
			var a := TAU * k / seg
			st.set_uv(Vector2(k / float(seg), v))
			st.set_normal(Vector3(cos(a) * v * 0.84, sin(a) * v * 0.84, -1.0).normalized())
			st.add_vertex(Vector3(cos(a) * v, sin(a) * v, -0.42 * (1.0 - v * v)))
	for i in rows:
		for k in seg:
			var a := i * (seg + 1) + k
			for x in [a, a + 1, a + seg + 1, a + 1, a + seg + 2, a + seg + 1]:
				st.add_index(x)
	return st.commit()


## What a power does to his sight, over the whole picture (veil.gdshader). The caller sets "edge", "beat", "front" on the
## material it gets ([code]material_override[/code]) and frees it.
static func veil(at: Node3D, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "Veil"
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	mi.mesh = q
	mi.extra_cull_margin = 16384.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var m := ShaderMaterial.new()
	m.shader = load("res://game/systems/powers/fx/veil.gdshader")
	m.render_priority = 5
	m.set_shader_parameter(&"tint", c)
	mi.material_override = m
	at.add_child(mi)
	return mi


## A heart at [param t] s: two knocks, 0..1, once every [param every] s; even (.5) under reduced motion.
static func heart(tree: SceneTree, t: float, every := 0.95) -> float:
	var acc := tree.root.get_node_or_null(^"Accessibility")
	if acc and acc.motion() <= 0.0:
		return 0.5
	var x := fposmod(t, every)
	return minf(exp(-pow((x - 0.09) / 0.055, 2.0)) + 0.7 * exp(-pow((x - 0.33) / 0.075, 2.0)), 1.0)


## The materials to draw once while the game loads, so that no first cast stops the picture (PowerCaster keeps them in its tree).
static func warm() -> Array[Material]:
	var out : Array[Material] = []
	for f in ["wave", "bend", "trail", "swoosh", "vortex", "mark", "push", "hive", "veil", "taken", "thread"]:
		var m := ShaderMaterial.new()
		m.shader = load("res://game/systems/powers/fx/%s.gdshader" % f)
		out.append(m)
	for k in PowerThings.MATERIALS:
		out.append(PowerThings.material(k))
	# and the rest that would have to be read from the disk at the first cast
	for f in ["slipper", "stool", "rack"]:
		PowerThings.scene(f)
	PowerThings.mesh_of("rocket")
	for f in ["words.png", "sole.png", "tea.png"]:
		_takes["%s" % f] = [load(FX + f)]
	for f in DirAccess.get_files_at(SOUNDS):
		if f.ends_with(".ogg.import"):
			var s := f.trim_suffix(".ogg.import")
			takes(StringName(s if !s.right(1).is_valid_int() else s.left(s.length() - 2)))
	return out
