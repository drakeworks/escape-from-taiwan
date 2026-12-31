extends Node
## Performance capture inside Taipei 101 (WP-051): lobby, an office floor, a sky lobby, the 89F
## observatory and a mall shop row. At each view the floors stream in (threaded), 2 s settle, then FRAMES
## rendered frames: mean / p95 frame time, draw calls, objects, primitives; plus the longest main-thread
## floor step seen. Writes <out_dir>/perf_taipei101.md.
## godot --path . --resolution 1920x1080 res://tools/qa/shots/perf_capture_t101.tscn -- <out_dir>

const FRAMES := 60
const VIEWS := [
	["Lobby 1F", 1, Vector3(20.0, 0.0, 20.0), Vector3(0.0, 0.0, 0.0)],
	["Office 20F", 20, Vector3(24.0, 0.0, 8.0), Vector3(14.0, 0.0, -14.0)],
	["Sky lobby 35F", 35, Vector3(20.0, 0.0, 6.0), Vector3(12.0, 0.0, 0.0)],
	["Observatory 89F", 89, Vector3(15.0, 0.0, 15.0), Vector3(-15.0, 0.0, -15.0)],
	["Mall 1F, west shop row", 1, Vector3(-60.0, 0.0, 8.0), Vector3(-90.0, 0.0, 0.0)],
]


func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var scene := (load("res://taipei101/scenes/taipei101.tscn") as PackedScene).instantiate()
	add_child(scene)
	for i in 60:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	p.set_physics_process(false)
	var rows := []
	for v in VIEWS:
		var y := T101Spec.elevation(v[1]) + 1.7
		var at : Vector3 = v[2] + Vector3(0, y, 0)
		var look : Vector3 = v[3] + Vector3(0, y, 0)
		p.global_position = at - Vector3(0, 0.8, 0)
		p.look_at(Vector3(look.x, p.global_position.y, look.z), Vector3.UP)
		var t_end := Time.get_ticks_msec() + 20000
		streamer.max_main_step_ms = 0.0
		await get_tree().process_frame
		while Time.get_ticks_msec() < t_end and (streamer.is_building() or !streamer._queue.is_empty()):
			await get_tree().process_frame
		await get_tree().create_timer(2.0).timeout
		var times := []
		var dc := 0.0
		var obj := 0.0
		var prim := 0.0
		var last := Time.get_ticks_usec()
		for i in FRAMES:
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			times.append((now - last) / 1000.0)
			last = now
			dc += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			obj += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
			prim += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		times.sort()
		var mean : float = times.reduce(func(a, b): return a + b, 0.0) / times.size()
		rows.append("| %s | %.1f | %.1f | %.0f | %.0f | %.0f | %.1f | %d |" % [v[0], mean, times[int(times.size() * 0.95)], dc / FRAMES, obj / FRAMES, prim / FRAMES, streamer.max_main_step_ms, streamer.loaded.size()])
		get_viewport().get_texture().get_image().save_png(out.path_join("perf_t101_%d.png" % rows.size()))
		print("PERF ROW " + rows[-1])
	var vp := get_viewport().get_visible_rect().size
	var text := "# Performance capture – Taipei 101 (WP-051)\n\nRenderer: %s (%s), %dx%d. Floors stream on a worker thread.\n\n| View | Frame ms (mean) | Frame ms (p95) | Draw calls | Objects | Primitives | Longest floor step on the main thread (ms) | Floors loaded |\n|---|---|---|---|---|---|---|---|\n%s\n" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor(), int(vp.x), int(vp.y), "\n".join(rows)]
	var f := FileAccess.open(out.path_join("perf_taipei101.md"), FileAccess.WRITE)
	f.store_string(text)
	f.close()
	print(text)
	print("perf capture done")
	get_tree().quit()
