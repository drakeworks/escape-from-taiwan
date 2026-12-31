extends Node3D
## Screenshot driver (WP-026): walker, runner, brute and crawler side by side (placeholder scale and tint).
## godot --path . res://tools/qa/shots/variant_lineup_shot.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	if OS.get_cmdline_user_args().size() > 0:
		out = OS.get_cmdline_user_args()[0]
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
	var floor := StaticBody3D.new()
	var fcs := CollisionShape3D.new()
	var fb := BoxShape3D.new()
	fb.size = Vector3(20, 0.2, 20)
	fcs.shape = fb
	fcs.position.y = -0.1
	floor.add_child(fcs)
	var fmesh := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(20, 20)
	fmesh.mesh = pm
	floor.add_child(fmesh)
	add_child(floor)
	var x := -2.4
	for id in ["walker", "runner", "brute", "crawler"]:
		var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
		inf.settings = load("res://game/characters/infected/%s.tres" % ("walker" if id == "walker" else "variants/" + id))
		add_child(inf)
		inf.global_position = Vector3(x, 0, 0)
		inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
		inf.perception.set_active(false)
		inf.facing_node.rotation.y = PI
		x += 1.6
	var cam := Camera3D.new()
	add_child(cam)
	cam.position = Vector3(0, 1.3, 5.2)
	cam.look_at(Vector3(0, 0.9, 0))
	cam.current = true
	for i in 40:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/variant_lineup.png")
	print("SHOT DONE")
	get_tree().quit()
