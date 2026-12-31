extends Node
## Renders screenshots of a scene from fixed viewpoints (used for visual inspection).
## godot --path . --rendering-driver opengl3 res://taipei101/tools/shoot.tscn -- <scene> <out_dir> <shots.json>
## shots.json: [{"name": "x", "pos": [x,y,z], "look": [x,y,z], "fov": 60, "night": 0.0, "hour": 10}, ...]

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var scene_path : String = args[0]
	var out_dir : String = args[1]
	var shots : Array = JSON.parse_string(FileAccess.get_file_as_string(args[2]))
	DirAccess.make_dir_recursive_absolute(out_dir)
	var scene : Node = load(scene_path).instantiate()
	get_tree().root.add_child.call_deferred(scene)
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().current_scene = scene
	var cam := Camera3D.new()
	cam.far = 6000.0
	get_tree().root.add_child(cam)
	for i in 30:
		await get_tree().process_frame
	# Hide HUD/menus so shots show the world only.
	for n in scene.find_children("*", "CanvasLayer", true, false):
		n.visible = false
	for n in scene.find_children("*", "Control", true, false):
		if n.get_parent() == scene:
			n.visible = false
	for d in get_tree().get_nodes_in_group(&"t101_damper"):
		d.set_process(false)
		d.visible = true
	for shot in shots:
		if shot.has("hour"):
			for n in get_tree().get_nodes_in_group(&"t101_lighting"):
				n.set_time_of_day(float(shot["hour"]))
		if shot.has("load"):
			for st in get_tree().get_nodes_in_group(&"t101_streamer"):
				st.forced = shot["load"]
				st.load_now(shot["load"])
		for lift_call in shot.get("lift", []):
			var l = T101Elevators.get_lift(lift_call[0])
			if l:
				l.request(int(lift_call[1]))
				for i in 240:
					await get_tree().physics_frame
					if l.landing_open(int(lift_call[1])) > 0.99:
						break
		for st in shot.get("set", []):
			var target := scene.get_node_or_null(NodePath(st[0]))
			if target:
				target.set_indexed(NodePath(st[1]), st[2])
		# "rel": floor number; pos/look y are then relative to that floor's level + eye height.
		var base_y := 0.0
		if shot.has("rel"):
			base_y = T101Spec.elevation(int(shot["rel"])) + 1.7
		cam.global_position = Vector3(shot["pos"][0], shot["pos"][1] + base_y, shot["pos"][2])
		cam.look_at(Vector3(shot["look"][0], shot["look"][1] + base_y, shot["look"][2]))
		cam.fov = shot.get("fov", 60.0)
		cam.make_current()
		for i in int(shot.get("frames", 8)):
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png(out_dir.path_join(shot["name"] + ".png"))
		print("SHOT %s objects=%d draw_calls=%d primitives=%d" % [shot["name"],
			Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
	get_tree().quit()
