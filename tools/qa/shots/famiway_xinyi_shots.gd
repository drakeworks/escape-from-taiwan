extends Node
## Screenshot driver (WP-033b): the FamiWay store in Xinyi South, outbreak state, story mode.
## godot --path . res://tools/qa/shots/famiway_xinyi_shots.tscn -- <out_dir>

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
	var store : StoreInstance = region.find_child("FamiWayStore", true, false)
	var cam := Camera3D.new()
	add_child(cam)
	# Store-local points (front = +Z) to world.
	var shots := [
		["famiway_xinyi_lane", Vector3(-5.5, 1.7, 6.2), Vector3(1.0, 2.0, 0.0), 70.0],
		["famiway_xinyi_front", Vector3(0.0, 1.6, 4.0), Vector3(0.0, 1.6, -2.0), 70.0],
		["famiway_xinyi_inside", Vector3(-3.6, 1.65, -0.9), Vector3(1.5, 1.0, -7.0), 80.0],
		["famiway_xinyi_aisles", Vector3(2.8, 1.65, -1.6), Vector3(-1.0, 0.8, -7.5), 80.0],
	]
	for s in shots:
		cam.global_position = store.to_global(s[1])
		cam.look_at(store.to_global(s[2]))
		cam.fov = s[3]
		cam.current = true
		for i in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % s[0]))
	print("store: outbreak=%s power=%s door=%.2f containers=%d looted=%d draw_calls=%d" % [store.outbreak, store.power_on, store.door_open,
		store.containers().size(), store.containers().filter(func(c): return c.has_meta(&"looted")).size(), store.draw_call_estimate()])
	get_tree().quit()
