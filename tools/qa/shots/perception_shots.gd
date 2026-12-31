extends Node
## Screenshot driver (WP-022): the F11 AI overlay on infected in Lane A – sight cones and awareness
## labels (one alerted by the player in view, one calm facing away).
## godot --path . res://tools/qa/shots/perception_shots.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 30:
		await get_tree().process_frame
	NoiseSystem.set_overlay(true)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.global_position = Vector3(-40.5, 1.2, 121.0)
	var infs := []
	for c in [[Vector3(-40.5, 0.3, 129.0), 0.0], [Vector3(-38.6, 0.3, 133.0), PI]]:
		var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
		region.add_child(inf)
		inf.global_position = c[0]
		infs.append([inf, c[1]])
	for i in 20:
		await get_tree().physics_frame
	for e in infs:
		e[0].get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
		e[0].stop()
		e[0].facing_node.rotation.y = e[1]
		e[0].perception.light_override = 1.0
	await get_tree().create_timer(1.5).timeout
	var cam := Camera3D.new()
	add_child(cam)
	cam.look_at_from_position(Vector3(-39.6, 9.0, 141.0), Vector3(-40.0, 0.5, 126.0))
	cam.current = true
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("perception_overlay.png"))
	print("perception shots done: ", infs.map(func(e): return Perception.STATE_NAMES[e[0].perception.state]))
	get_tree().quit()
