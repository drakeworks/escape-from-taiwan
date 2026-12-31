extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## WP-220: everybody's picture as the game shows them, in the light of a clear morning: the whole person and the face. WHO="id,id" (all people otherwise), OUT: the folder
## (/tmp/look/cards). CLIP: what they do. YAWS="0,45": close to, turned so; FOV, DY: how close, how much higher; LAMP=1: indoors. For sheets of before and after.
const WALKS := {"infected_base": &"shamble", "infected_dress": &"shamble", "infected_vendor": &"shamble", "infected_student": &"shamble", "infected_runner": &"run", "infected_brute": &"walk", "infected_patient": &"shamble", "infected_crawler": &"crawl", "infected_ming": &"shamble", "infected_victor": &"shamble"}
var cam : Camera3D


func run() -> void:
	# The game's light of a clear morning (T101Lighting's values) over a grey floor, without the city: light enough to take everybody in one go.
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.30, 0.47, 0.70)
	sm.sky_horizon_color = Color(0.66, 0.71, 0.75)
	sm.ground_bottom_color = Color(0.30, 0.29, 0.27)
	sm.ground_horizon_color = Color(0.60, 0.61, 0.61)
	env.sky.sky_material = sm
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = Color(0.62, 0.56, 0.48)
	env.ambient_light_sky_contribution = 0.42
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.92
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.1
	env.adjustment_saturation = 1.04
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.96, 0.9)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 20.0
	sun.rotation_degrees = Vector3(-46, 42, 0)
	add_child(sun)
	if OS.get_environment("LAMP") == "1":   # indoors: a ceiling lamp, a little daylight from a window
		sun.visible = false
		env.ambient_light_energy = 0.25
		for l: Array in [[Vector3(0.9, 2.6, 0.9), Color(1.0, 0.90, 0.76), 1.6, 7.0], [Vector3(-2.2, 1.7, 1.2), Color(0.72, 0.84, 1.0), 0.8, 6.0]]:
			var o_ := OmniLight3D.new()
			o_.position = l[0]
			o_.light_color = l[1]
			o_.light_energy = l[2]
			o_.omni_range = l[3]
			o_.shadow_enabled = true
			add_child(o_)
	var floor_ := MeshInstance3D.new()
	floor_.mesh = PlaneMesh.new()
	(floor_.mesh as PlaneMesh).size = Vector2(60, 60)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.36, 0.36, 0.35)
	floor_.material_override = fm
	add_child(floor_)
	cam = Camera3D.new()
	add_child(cam)
	cam.make_current()
	var o := Vector3.ZERO
	var out := OS.get_environment("OUT") if OS.has_environment("OUT") else "/tmp/look/cards"
	DirAccess.make_dir_recursive_absolute(out)
	var who : PackedStringArray = OS.get_environment("WHO").split(",", false)
	if who.is_empty():
		for k: String in AssetCatalog.shared().entries:
			if k.begins_with("character."):
				who.append(k.trim_prefix("character."))
	for n in who:
		var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
		v.catalog_id = StringName("character." + n)
		add_child(v)
		v.global_position = o
		v.rotation.y = PI + deg_to_rad(float(OS.get_environment("YAW")) if OS.has_environment("YAW") else 22.0)
		var clip : StringName = StringName(OS.get_environment("CLIP")) if OS.has_environment("CLIP") else WALKS.get(n, &"idle")
		v.play(clip if v.has_clip(clip) else &"idle", 0.0)
		if v.animation_player == null:
			print("no player: ", n)
			v.free()
			continue
		v.animation_player.seek(0.6, true)
		v.animation_player.pause()
		for i in 3:
			await get_tree().process_frame
		var h := (v.socket(&"head") as Node3D).global_position
		await _shot("%s/%s_body.jpg" % [out, n], o + Vector3(0, 0.95, 4.3), o + Vector3(0, minf(0.93, h.y * 0.55 + 0.1), 0), 26.0)
		await _shot("%s/%s_face.jpg" % [out, n], h + Vector3(0, 0.06, 1.5), h + Vector3(0, 0.05, 0), 17.0)
		for y in OS.get_environment("YAWS").split(",", false):   # close to, turned so many degrees
			v.rotation.y = PI + deg_to_rad(float(y))
			await get_tree().process_frame
			h = (v.socket(&"head") as Node3D).global_position + Vector3(0, float(OS.get_environment("DY")), 0)
			await _shot("%s/%s_%s.jpg" % [out, n, y], h + Vector3(0, 0.05, 1.1), h + Vector3(0, 0.045, 0), float(OS.get_environment("FOV")) if OS.has_environment("FOV") else 17.0)
		v.free()
	check(true, "pictured")


func _shot(f: String, from: Vector3, to: Vector3, fov: float) -> void:
	cam.fov = fov
	cam.global_position = from
	cam.look_at(to)
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(f, 0.93)
