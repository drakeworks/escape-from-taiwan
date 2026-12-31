extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 600
## WP-223: what the pictures of five powers on the panel are made of (tools/assets/powers/make_emblems.py puts them together): Zhen's hand, one of the hive
## seen through, a head that calls, one on its strings, an arm that mends, each alone on nothing (PNG with alpha, 768 x 768) in OUT (/tmp/emblems).
## xvfb-run godot --path . res://tools/qa/test_runner.tscn -- res://tools/qa/shots/emblem_parts.gd

var vp : SubViewport
var root : Node3D
var cam : Camera3D


func run() -> void:
	RenderingServer.global_shader_parameter_set(&"viewmodel_third", 1.0)
	vp = SubViewport.new()
	vp.size = Vector2i(768, 768)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0, 0, 0, 0)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.62, 0.70, 0.85)
	env.environment.ambient_light_energy = 0.55
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	vp.add_child(env)
	cam = Camera3D.new()
	cam.fov = 28.0
	cam.near = 0.02
	vp.add_child(cam)
	await _shove()
	await _regen()
	await _sense()
	await _puppet()
	await _lure()
	RenderingServer.global_shader_parameter_set(&"viewmodel_third", 0.0)
	check(true, "five parts")


func _stage(key: Color, from: Vector3, energy := 1.5, rim := Color(0.7, 0.85, 1.0)) -> void:
	if root:
		root.queue_free()
		await get_tree().process_frame
	root = Node3D.new()
	vp.add_child(root)
	for l in [[from, key, energy], [Vector3(-from.x, 0.4, -1.0), rim, 1.3]]:
		var d := DirectionalLight3D.new()
		d.light_color = l[1]
		d.light_energy = l[2]
		root.add_child(d)
		d.look_at_from_position(l[0], Vector3.ZERO)


func _take(name_: String) -> void:
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var out := OS.get_environment("OUT") if OS.has_environment("OUT") else "/tmp/emblems"
	DirAccess.make_dir_recursive_absolute(out)
	vp.get_texture().get_image().save_png("%s/%s.png" % [out, name_])


func _hands() -> ZhenArms:
	var a := ZhenArms.new()
	root.add_child(a)
	a.build()
	a.dress()
	(a.arms[-1].root as Node3D).visible = false
	return a


## His palm, coming at whoever looks.
func _shove() -> void:
	await _stage(Color(1.0, 0.90, 0.78), Vector3(-0.6, 0.9, 1.0))
	var a := _hands()
	var b := Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0)).rotated(Vector3.RIGHT, 0.16).rotated(Vector3.BACK, 0.06)
	a._set_arm(1, Vector3(0, -0.09, 0), b, PowerHands.POSES[&"open"], Vector3(0.10, -0.34, -0.42), 0.0)
	cam.look_at_from_position(Vector3(0.0, 0.0, 0.62), Vector3(0.005, 0.0, 0))
	await _take("shove")


## The fist, and the veins in the arm under it.
func _regen() -> void:
	await _stage(Color(0.85, 1.0, 0.80), Vector3(-0.8, 0.7, 1.0), 0.9)
	var a := _hands()
	var b := Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0)).rotated(Vector3.UP, 0.5).rotated(Vector3.BACK, -0.25)
	a._set_arm(1, Vector3(0.015, 0.055, 0), b, PowerHands.POSES[&"fist"], Vector3(-0.055, -0.26, 0.02), 0.0)
	for n in ["Hand", "Forearm"]:
		var mi := a.part(1, n)
		var m := (mi.get_active_material(0) as ShaderMaterial).duplicate() as ShaderMaterial
		m.set_shader_parameter(&"veins", load("res://assets/powers/zhen_veins.png"))
		m.set_shader_parameter(&"glow", Color(0.30, 1.0, 0.26))
		m.set_shader_parameter(&"glow_by", 0.0)
		m.set_shader_parameter(&"alive", 1.6)
		m.set_shader_parameter(&"beat", 1.0)
		m.set_shader_parameter(&"cut", 0.55)
		mi.set_surface_override_material(0, m)
	a.part(1, "Sleeve").visible = false
	cam.look_at_from_position(Vector3(0.0, 0.0, 0.74), Vector3(-0.012, -0.01, 0))
	await _take("regen")


func _body(id: StringName, clip: StringName, at: float) -> HumanoidVisual:
	var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
	v.catalog_id = id
	root.add_child(v)
	await get_tree().process_frame
	for mi : MeshInstance3D in v.find_children("*", "MeshInstance3D", true, false):      # light under the skin is a pass of its own, which knows no alpha
		for i in mi.mesh.get_surface_count() if mi.mesh else 0:
			var m := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if m and m.subsurf_scatter_enabled:
				m = m.duplicate()
				m.subsurf_scatter_enabled = false
				mi.set_surface_override_material(i, m)
	if v.play(clip):
		v.animation_player.seek(at, true)
		v.animation_player.pause()
	await get_tree().process_frame
	return v


func _wear(v: HumanoidVisual, m: Material, over: bool) -> void:
	for mi : MeshInstance3D in v.find_children("*", "MeshInstance3D", true, false):
		if mi.skin == null:
			mi.visible = false
		elif over:
			mi.material_overlay = m
		else:
			mi.material_override = m


func _sense() -> void:
	await _stage(Color.WHITE, Vector3(0, 1, 1))
	var v := await _body(&"character.infected_runner", &"walk", 0.35)
	var m := ShaderMaterial.new()
	m.shader = load("res://game/systems/powers/fx/hive.gdshader")
	m.set_shader_parameter(&"tint", Color(1.0, 0.12, 0.08))
	m.set_shader_parameter(&"shown", 1.0)
	m.set_shader_parameter(&"front", 200.0)
	m.set_shader_parameter(&"beat", 1.0)
	_wear(v, m, false)
	var s := _skel(v)
	var head := s.global_transform * s.get_bone_global_pose(s.find_bone("Head")).origin
	cam.look_at_from_position(Vector3(1.1, 1.35, -4.3), Vector3(head.x, 0.92, head.z))
	await _take("sense")


func _skel(v: Node) -> Skeleton3D:
	return v.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D


func _puppet() -> void:
	await _stage(Color(0.95, 0.90, 1.0), Vector3(-0.6, 1.0, -1.0), 1.3, Color(0.7, 0.5, 1.0))
	var v := await _body(&"character.infected_base", &"walk", 0.35)
	var m := ShaderMaterial.new()
	m.shader = load("res://game/systems/powers/fx/taken.gdshader")
	m.set_shader_parameter(&"shown", 1.0)
	m.set_shader_parameter(&"pull", 0.15)
	_wear(v, m, true)
	var s := _skel(v)
	var top := Vector3(0, 2.32, 0)
	var ends := [Vector3(0.42, 0.10, 0), Vector3(0.18, 0.04, -0.05), Vector3(0, 0, -0.30), Vector3(-0.18, -0.04, -0.05), Vector3(-0.42, -0.10, 0)]
	var bones := ["Wrist.R", "LowerLeg.R", "Head", "LowerLeg.L", "Wrist.L"]
	for i in 5:
		_rod(top + ends[i], s.global_transform * s.get_bone_global_pose(s.find_bone(bones[i])).origin, 0.016, Color(0.92, 0.84, 1.0))
	_rod(top + ends[0] * 1.08, top + ends[4] * 1.08, 0.055, Color(0.66, 0.40, 1.0))
	_rod(top + Vector3(0, 0, -0.40), top + Vector3(0, 0, 0.30), 0.055, Color(0.66, 0.40, 1.0))
	cam.look_at_from_position(Vector3(1.5, 1.7, -4.9), Vector3(0, 1.22, 0))
	await _take("puppet")


func _rod(a: Vector3, b: Vector3, r: float, c: Color) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = a.distance_to(b)
	mi.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c * 0.45
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	root.add_child(mi)
	var y := (b - a).normalized()
	var x := y.cross(Vector3(0.1, 0.2, 1)).normalized()
	mi.global_transform = Transform3D(Basis(x, y, x.cross(y)), (a + b) * 0.5)


## Zhen, seen from the side, his hands at his mouth.
func _lure() -> void:
	await _stage(Color(0.86, 1.0, 0.55), Vector3(1.0, 0.25, -0.9), 1.5, Color(1.0, 0.92, 0.80))
	var v := await _body(&"character.zhen", &"idle", 0.2)
	var s := _skel(v)
	for mi : MeshInstance3D in v.find_children("*", "MeshInstance3D", true, false):
		mi.visible = mi.skin != null
	var arms := ZhenBodyArms.new(s)
	arms._on = {1: 1.0, -1: 1.0}
	var head := s.global_transform * s.get_bone_global_pose(s.find_bone("Head")).origin
	var eye := Transform3D(Basis.IDENTITY, head + Vector3(0, 0.085, -0.09))
	var h := PowerHands._key([Vector3(0.122, -0.225, -0.105), Vector3(66, 30, -78), &"cup"])
	for side in [1, -1]:
		var t := Transform3D(Basis(h.turn), h.at)
		if side < 0:
			t = ZhenArms._mirror(t)
		arms.reach(side, eye * t, h.fingers, Vector3(0.6 * side, -0.8, 0.1))
	cam.look_at_from_position(head + Vector3(1.25, 0.12, -0.55), head + Vector3(0, -0.01, -0.06))
	await _take("lure")
	arms.free()
