extends Node3D
## Screenshot driver (WP-110): the five new melee placeholder models laid out on a floor, the golf
## umbrella both furled and open.
## godot --path . res://tools/qa/shots/melee_arsenal_shots.tscn -- <out_dir>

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
	sun.rotation_degrees = Vector3(-55, 25, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var floor := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(10, 10)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.42, 0.42, 0.4)
	pm.material = fm
	floor.mesh = pm
	add_child(floor)
	var z := -1.2
	var ids := [&"weapon.wok", &"weapon.bamboo_spear", &"weapon.mrt_hammer", &"weapon.fire_extinguisher", &"weapon.golf_umbrella", &"weapon.golf_umbrella"]
	for k in ids.size():
		var w := (load("res://game/assets/weapon_visual.tscn") as PackedScene).instantiate() as CatalogVisual
		w.catalog_id = ids[k]
		add_child(w)
		w.position = Vector3(0.75, 0.1, z)
		w.rotation_degrees = Vector3(0, -90, 0)
		if k == ids.size() - 1:
			await get_tree().process_frame
			w.model.find_child("Open", true, false).visible = true
			w.model.find_child("Closed", true, false).visible = false
			w.position.y = 0.65
		z += 0.45 if k < ids.size() - 2 else 0.9
	var cam := Camera3D.new()
	add_child(cam)
	for i in 10:
		await get_tree().process_frame
	cam.look_at_from_position(Vector3(0.3, 3.4, 2.6), Vector3(0.3, 0.0, 0.0))
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("melee_arsenal.png"))
	print("shot ", out.path_join("melee_arsenal.png"))
	get_tree().quit()
