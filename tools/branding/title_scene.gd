extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## WP-230: takes the pictures the main menu's backdrop is made of (make_menu_backdrop.py): the game's own Taipei from a lookout on the hill over Xinyi, Zhen at its
## railing. From one place: by day without haze, at dusk, at night (its lights), how far everything is, and the lookout alone. Into TITLE_OUT (/tmp/title).
const EYE := Vector3(405.0, 150.0, 425.0)
const YAW := 61.0
const PITCH := 1.6
const FAR_SHADER := """shader_type spatial; render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled;
uniform sampler2D depth : hint_depth_texture, filter_nearest;
void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); }
void fragment() { float d = texture(depth, SCREEN_UV).r; vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0); float z = -v.z / v.w; float g = clamp(log(max(z, 1.0)) / log(5000.0), 0.0, 1.0); ALBEDO = pow(vec3(g), vec3(2.2)); }"""
var cam : Camera3D
var env : Environment
var place : Node3D


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.switch_active_slot_to("qa_title")
	CogitoSceneManager.saving_enabled = false
	var scene_path : String = get_node("/root/RegionManager").get_definition(&"taipei").scene_path
	CogitoSceneManager.start_new_game(scene_path)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == scene_path, 300.0)
	await seconds(3.0)
	var out := OS.get_environment("TITLE_OUT") if OS.has_environment("TITLE_OUT") else "/tmp/title"
	DirAccess.make_dir_recursive_absolute(out)
	var p := find_player()
	p.set_physics_process(false)
	p.global_position = EYE
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false) + get_tree().root.find_children("Player_HUD", "", true, false):
		c.visible = false
	cam = Camera3D.new()
	cam.fov = 66.0
	cam.far = 6000.0
	get_tree().current_scene.add_child(cam)
	cam.global_position = EYE
	cam.rotation = Vector3(deg_to_rad(PITCH), deg_to_rad(YAW), 0)
	cam.make_current()
	get_viewport().msaa_3d = Viewport.MSAA_4X
	place = _lookout()
	await seconds(1.0)
	for f in get_tree().root.find_children("CityFabric", "", true, false):
		f.settle(Vector3(EYE.x - 60, 2, EYE.z - 60))
	env = cam.get_world_3d().environment
	for shot : Array in [["day", 16.4], ["dusk", 18.3], ["night", 20.0]]:
		for l in get_tree().get_nodes_in_group(&"t101_lighting") + get_tree().root.find_children("*", "T101Lighting", true, false):
			l.set_time_of_day(shot[1])
			l.set_process(false)
		await frames(3)
		for q in 2:
			env.fog_enabled = false
			env.volumetric_fog_enabled = false
			env.sdfgi_enabled = false
			env.glow_enabled = shot[0] == "night"
			cam.make_current()
			await frames(4)
		await _take(out + "/%s.png" % shot[0])
	# What is sky, what is the lookout: the same on black and on white, first all of it, then the lookout alone; then how far everything is.
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	env.adjustment_enabled = false
	env.ssao_enabled = false
	env.ssr_enabled = false
	env.glow_enabled = false
	for alone in [false, true]:
		if alone:
			for c in get_tree().current_scene.get_children():
				if c is Node3D and c != place and c != cam and !(c is Light3D):
					c.visible = false
		for white in [false, true]:
			env.background_color = Color.WHITE if white else Color.BLACK
			await frames(5)
			await _take(out + "/%s_%s.png" % ["lookout" if alone else "all", "w" if white else "b"])
	for c in get_tree().current_scene.get_children():
		if c is Node3D:
			c.visible = true
	env.background_color = Color.BLACK
	var quad := MeshInstance3D.new()
	var qm := QuadMesh.new()
	quad.mesh = qm
	quad.extra_cull_margin = 16000.0
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = FAR_SHADER
	m.render_priority = 100
	quad.material_override = m
	cam.add_child(quad)
	quad.position = Vector3(0, 0, -1)
	await frames(4)
	await _take(out + "/far.png")
	print("TITLE done ", out)
	check(true, "taken")


func _take(path: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)


## The lookout: a wooden deck with a railing, ferns and grass before it, Zhen with his bag, looking down at the city.
func _lookout() -> Node3D:
	var n := Node3D.new()
	get_tree().current_scene.add_child(n)
	n.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(YAW)), EYE - Vector3(0, 1.72, 0))     # -z: into the picture
	var k := MeshKit.new()
	k.collide = false
	k.set_material("wood", _mat(Color(0.20, 0.15, 0.11), 0.8))
	k.set_material("steel", _mat(Color(0.22, 0.23, 0.24), 0.45, 0.6))
	k.set_material("earth", _mat(Color(0.10, 0.09, 0.07), 1.0))
	for i in 34:
		k.box("wood", Vector3(-3.4 + i * 0.30, -0.03, -2.1), Vector3(0.27, 0.05, 4.4))
	for i in 7:
		k.box("steel", Vector3(-3.6 + i * 1.75, 0.55, -4.25), Vector3(0.06, 1.1, 0.06))
	for y : float in [1.08, 0.80, 0.52, 0.24]:
		k.box("steel", Vector3(1.6, y, -4.25), Vector3(10.6, 0.055 if y > 1.0 else 0.03, 0.055 if y > 1.0 else 0.03))
	k.build_into(n, "Deck", false)
	var kit := StreetKit.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 230
	for i in 90:
		var x := rng.randf_range(-8.0, 9.5)
		var near : bool = x < -4.0 or x > 7.2
		var z := rng.randf_range(-4.4, -1.8) if near else rng.randf_range(-6.4, -4.6)
		kit.part(["fern_tuft", "grass_tuft", "fern_tuft", "taro_tuft"][rng.randi() % 4], Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.25)), Vector3(x, -0.62 if !near else -0.25, z)))
	kit.part("scrub", Transform3D(Basis(Vector3.UP, 0.7), Vector3(-6.6, -0.5, -4.2)))
	kit.part("bush", Transform3D(Basis(Vector3.UP, 1.9), Vector3(9.4, -0.6, -4.6)))
	kit.build_rooms(n, "Green")
	for v : Array in [["zhen", Vector3(2.15, 0, -3.35), 0.28, &"idle"]]:
		var h := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
		h.catalog_id = StringName("character." + v[0])
		n.add_child(h)
		h.position = v[1]
		h.rotation.y = v[2]
		h.play(v[3], 0.0)
		if h.animation_player:
			h.animation_player.seek(0.8, true)
			h.animation_player.pause()
		var pack := (load("res://assets/items/backpack.gltf") as PackedScene).instantiate() as Node3D
		h.add_child(pack)
		pack.position = Vector3(0, 0.98, 0.21)
		pack.rotation.x = 0.06
	var bat := (load("res://assets/items/baseball_bat.gltf") as PackedScene).instantiate() as Node3D      # against the railing
	n.add_child(bat)
	bat.position = Vector3(1.36, 0.70, -4.14)
	bat.rotation = Vector3(-PI * 0.5 - 0.46, 0.22, 0)
	return n


func _mat(c: Color, rough: float, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m
