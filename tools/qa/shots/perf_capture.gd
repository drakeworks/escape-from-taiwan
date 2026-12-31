extends Node
## Performance capture in Xinyi South (WP-043): story mode, population filled to its budget, then at each
## viewpoint 2 s of settling and FRAMES rendered frames: mean / 95th percentile frame time, draw calls,
## objects, primitives, physics time. Writes a Markdown table to <out_dir>/perf_xinyi_south.md.
## godot --path . --resolution 1920x1080 res://tools/qa/shots/perf_capture.tscn -- <out_dir>

const FRAMES := 60
const VIEWS := [
	["Safehouse flat (start)", Vector3(-18.0, 10.3, 156.05), Vector3(-30.0, 10.3, 150.0)],
	["Lane A x Lane B", Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.2, 100.0)],
	["FamiWay interior", Vector3(-46.0, 1.2, 110.0), Vector3(-55.0, 1.2, 110.0)],
	["Xinyi Rd, facing Taipei 101", Vector3(-40.0, 1.2, 96.0), Vector3(0.0, 40.0, 0.0)],
	["Alley C", Vector3(-80.5, 1.2, 140.0), Vector3(-80.5, 1.2, 100.0)],
	["Parking lot", Vector3(-25.0, 1.2, 135.0), Vector3(-25.0, 1.2, 105.0)],
	["Clinic (commercial 1F)", Vector3(-84.0, 1.2, 105.0), Vector3(-100.0, 1.2, 115.0)],
]


func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 60:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as EFTPlayer
	var pop := PopulationManager.find(get_tree())
	pop.auto_spawn = true
	p.global_position = Vector3(-40.0, 1.2, 150.0)
	await get_tree().create_timer(12.0).timeout
	var rows := []
	var vp := get_viewport().get_visible_rect().size
	for v in VIEWS:
		p.velocity = Vector3.ZERO
		p.global_position = v[1]
		var look : Vector3 = v[2]
		p.look_at(Vector3(look.x, p.global_position.y, look.z), Vector3.UP)
		var eye := (p.get_node("Neck/Head/Eyes/Camera") as Node3D).global_position
		(p.get_node("Neck/Head") as Node3D).rotation.x = clampf(atan2(look.y - eye.y, Vector2(look.x - eye.x, look.z - eye.z).length()), -0.6, 0.6)
		await get_tree().create_timer(2.0).timeout
		var times := []
		var dc := 0.0
		var obj := 0.0
		var prim := 0.0
		var phys := 0.0
		var last := Time.get_ticks_usec()
		for i in FRAMES:
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			times.append((now - last) / 1000.0)
			last = now
			dc += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			obj += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
			prim += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
			phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		times.sort()
		var mean : float = times.reduce(func(a, b): return a + b, 0.0) / times.size()
		rows.append("| %s | %.1f | %.1f | %.0f | %.0f | %.0f | %.0f | %.2f | %d |" % [v[0], mean, times[int(times.size() * 0.95)], 1000.0 / mean, dc / FRAMES, obj / FRAMES, prim / FRAMES, phys / FRAMES, pop.alive_total])
		get_viewport().get_texture().get_image().save_png(out.path_join("perf_%d.png" % rows.size()))
		print("PERF ROW " + rows[-1])
	var text := "# Performance capture – Xinyi South (WP-043)\n\nRenderer: %s on %s (%s), %dx%d. Population: budget %d.\n\n| View | Frame ms (mean) | Frame ms (p95) | FPS | Draw calls | Objects | Primitives | Physics ms | Infected alive |\n|---|---|---|---|---|---|---|---|---|\n%s\n" % [
		RenderingServer.get_video_adapter_name(), OS.get_name(), RenderingServer.get_video_adapter_vendor(), int(vp.x), int(vp.y), pop.global_budget, "\n".join(rows)]
	var f := FileAccess.open(out.path_join("perf_xinyi_south.md"), FileAccess.WRITE)
	f.store_string(text)
	f.close()
	print(text)
	print("perf capture done")
	get_tree().quit()
