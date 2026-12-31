extends Node3D
## Screenshot driver (WP-004): the catalog's characters (posed with their clips) and improvised weapons.
## godot --path . res://tools/qa/shots/asset_lineup_shots.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.62, 0.68, 0.74)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.7, 0.72, 0.75)
	e.ambient_light_energy = 0.6
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var floor := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(20, 20)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.42, 0.42, 0.4)
	pm.material = fm
	floor.mesh = pm
	add_child(floor)
	var poses := [
		[&"character.survivor_a", &"idle", 0.4], [&"character.survivor_b", &"walk", 0.3], [&"character.survivor_c", &"idle", 0.2],
		[&"character.humanoid_base", &"attack_1", 0.25], [&"character.infected_base", &"shamble", 0.5],
		[&"character.infected_runner", &"run", 0.3], [&"character.infected_brute", &"shamble", 0.6], [&"character.infected_crawler", &"walk", 0.5],
	]
	var x := -4.9
	for p in poses:
		var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
		v.catalog_id = p[0]
		add_child(v)
		v.position = Vector3(x, 0, 0)
		v.rotation.y = PI  # wrappers face -Z (D-041 yaw_deg); turn them to the camera
		v.play(p[1], 0.0)
		v.animation_player.seek(p[2], true)
		v.animation_player.pause()
		x += 1.4
	var wx := 0.0
	for id in [&"weapon.baseball_bat", &"weapon.chef_cleaver", &"weapon.steering_wheel_lock", &"weapon.steel_pipe"]:
		var w := (load("res://game/assets/weapon_visual.tscn") as PackedScene).instantiate() as CatalogVisual
		w.catalog_id = id
		add_child(w)
		w.position = Vector3(-0.4, 0.06, 3.55 + wx)
		w.rotation_degrees = Vector3(0, -90, 0)
		wx += 0.3
	var cam := Camera3D.new()
	add_child(cam)
	for i in 10:
		await get_tree().process_frame
	for s in [["assets_characters", Vector3(0, 1.5, 7.4), Vector3(0, 0.85, 0)], ["assets_weapons", Vector3(0.0, 1.25, 4.6), Vector3(0.0, 0.0, 3.95)]]:
		cam.look_at_from_position(s[1], s[2])
		cam.current = true
		for i in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % s[0]))
	print("asset lineup done")
	get_tree().quit()
