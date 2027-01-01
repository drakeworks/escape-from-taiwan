extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## Frame times on a real graphics chip (WP-239, KI-004): at each place the time of a frame without v-sync: median, the slowest one in a hundred, and the CPU's part.
##   LEVELS=low,medium,high,ultra SCALES=1.0,0.5 PLACES=street_day,crowd_12 [REGIONS=tamsui,keelung] [PARTS=1] FT_OUT=<folder> tools/qa/visual/drawn.sh 1280x800 <godot> --path . res://tools/qa/test_runner.tscn -- res://tools/qa/perf/frame_times.gd
## 1280x800 at 1.0 costs the 3D what a Retina screen of 2560x1600 costs at the default sharpness of 50 %.
const SECONDS := 4.0
## name: [feet, look at, hour, what is added]
const PLACES := {
	"street_day": [Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.5, 100.0), 14.0, ""],
	"street_night": [Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.5, 100.0), 21.5, ""],
	"xinyi_rd_day": [Vector3(-40.0, 1.2, 96.0), Vector3(0.0, 40.0, 0.0), 14.0, ""],
	"trees_day": [Vector3(-60.0, 1.2, 90.0), Vector3(-200.0, 3.0, 90.0), 14.0, ""],
	"crowd_12": [Vector3(-40.0, 1.2, 165.0), Vector3(-40.0, 1.2, 140.0), 14.0, "crowd"],
	"fires_night": [Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.0, 138.0), 21.5, "fires"],
	"market_night": [Vector3(-660.0, 1.0, -10.0), Vector3(-700.0, 1.5, -10.0), 21.5, ""],
	"rain_night": [Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.5, 100.0), 21.5, "rain"],
	"tower_top": [Vector3(0.0, 393.2, -30.0), Vector3(0.0, 385.0, -60.0), 14.0, ""],
	"street_torch": [Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.5, 100.0), 21.5, "torch"],
	"station": [Vector3(-160.0, -4.1, 76.0), Vector3(-220.0, -3.6, 78.0), 21.5, ""],
	"station_torch": [Vector3(-160.0, -4.1, 76.0), Vector3(-220.0, -3.6, 78.0), 21.5, "torch"],
	"hospital": [Vector3(-149.0, 1.0, 218.0), Vector3(-166.0, 1.5, 223.0), 14.0, ""],
}


func _frames_for(sec: float) -> Dictionary:
	var times : Array[float] = []
	var cpu := 0.0
	var gpu := 0.0
	var vp := get_viewport().get_viewport_rid()
	var start := Time.get_ticks_usec()
	var last := start
	while Time.get_ticks_usec() - start < sec * 1e6:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
	var n := times.size()
	times.sort()
	return {"n": n, "median": times[n / 2], "p99": times[int(n * 0.99)], "cpu": cpu / n, "gpu": gpu / n,
		"process": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, "physics": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
		"draws": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "prims": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)}


## What each effect of the level costs here: it is taken away alone and the frame measured again (PARTS=1).
func _parts(level: String, whole: float) -> void:
	var env : Environment = get_viewport().get_camera_3d().environment if get_viewport().get_camera_3d().environment else get_viewport().find_world_3d().environment
	var vp := get_viewport()
	var suns := get_tree().root.find_children("*", "DirectionalLight3D", true, false).filter(func(l): return l.visible and l.shadow_enabled)
	var lamps := get_tree().root.find_children("*", "Light3D", true, false).filter(func(l): return !(l is DirectionalLight3D) and l.visible)
	var dark := lamps.filter(func(l): return l.shadow_enabled)
	var line := []
	for part in ["ssao_enabled", "ssil_enabled", "ssr_enabled", "volumetric_fog_enabled", "sdfgi_enabled", "glow_enabled", "fxaa", "msaa", "sun shadow", "lamps' shadows", "lamps"]:
		var was = null
		if part.ends_with("_enabled"):
			was = env.get(part)
			if !was:
				continue
			env.set(part, false)
		elif part == "fxaa":
			was = vp.screen_space_aa
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		elif part == "msaa":
			was = vp.msaa_3d
			vp.msaa_3d = Viewport.MSAA_DISABLED
		else:
			for l in (suns if part == "sun shadow" else dark if part == "lamps' shadows" else lamps):
				l.set("visible" if part == "lamps" else "shadow_enabled", false)
		await seconds(0.6)
		var r := await _frames_for(1.5)
		line.append("%s %.1f" % [part, whole - r.median])
		if part.ends_with("_enabled"):
			env.set(part, was)
		elif part == "fxaa":
			vp.screen_space_aa = was
		elif part == "msaa":
			vp.msaa_3d = was
		else:
			for l in (suns if part == "sun shadow" else dark if part == "lamps' shadows" else lamps):
				l.set("visible" if part == "lamps" else "shadow_enabled", true)
		await seconds(0.3)
	print("FT   parts of %s (ms saved without): %s" % [level, ", ".join(line)])


func run() -> void:
	preload("res://tools/qa/visual/hands_off.gd").if_asked(get_tree())
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	StorySequence.fast = true
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await wait_for_scene("TaipeiRegion", 120.0)
	await seconds(5.0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var p := find_player()
	var pop := PopulationManager.find(get_tree())
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	var out := OS.get_environment("FT_OUT")
	var levels := (OS.get_environment("LEVELS") if OS.has_environment("LEVELS") else "medium").split(",")
	var scales := (OS.get_environment("SCALES") if OS.has_environment("SCALES") else "1.0").split(",")
	var only := Array(OS.get_environment("PLACES").split(",", false))
	p.set_physics_process(false)
	for name_ : String in PLACES:
		if !only.is_empty() and !only.has(name_):
			continue
		var v : Array = PLACES[name_]
		env.set_time_of_day(v[2])
		p.global_position = v[0]
		p.look_at(Vector3(v[1].x, v[0].y, v[1].z), Vector3.UP)
		var cam := get_viewport().get_camera_3d()
		var head := p.get_node_or_null("Neck/Head") as Node3D
		if head:
			head.rotation.x = clampf(atan2(v[1].y - cam.global_position.y, Vector2(v[1].x - cam.global_position.x, v[1].z - cam.global_position.z).length()), -0.6, 0.6)
		await seconds(5.0)
		var fires := []
		Torch.give(p)
		Torch.of(p).switch(v[3] == "torch")      # (WP-246)
		if v[3] == "rain":
			Weather.find(get_tree()).set_state(Weather.State.RAIN, true, 1.0, 48.0)
			await seconds(2.0)
		if v[3] == "crowd":
			pop.auto_spawn = false
			for k in 12:
				var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, v[0] + Vector3(-3.0 + 2.0 * (k % 4), 0, -6.0 - 3.0 * (k / 4))))
				if inf:
					inf.perception.target = p
					inf.perception.last_known_position = p.global_position
					inf.perception.has_last_known = true
					inf._go(&"Chase")
			await seconds(2.0)
		if v[3] == "fires":
			for k in 4:
				fires.append(ThrowEffects.fire(get_tree(), v[0] + Vector3(-3.0 + 2.0 * k, -1.0, -5.0 - 2.0 * (k % 2)), 2.0, 120.0, 0.0))
			await seconds(2.0)
		for level in levels:
			GraphicsQuality.set_level(StringName(level), false)
			for scale in scales:
				get_viewport().scaling_3d_scale = float(scale)
				await seconds(1.5)
				var r := await _frames_for(SECONDS)
				print("FT %-13s %-6s %s: %5.1f fps  median %5.1f  p99 %5.1f ms | render cpu %4.1f gpu %5.1f  process %4.1f  physics %4.1f | %d draws %.2f M" % [name_, level, scale, 1000.0 / r.median, r.median, r.p99, r.cpu, r.gpu, r.process, r.physics, r.draws, r.prims / 1e6])
				if OS.has_environment("PARTS"):
					await _parts(level, r.median)
				if out != "":
					DirAccess.make_dir_recursive_absolute(out)
					get_viewport().get_texture().get_image().save_jpg(out.path_join("%s_%s_%s.jpg" % [name_, level, scale]), 0.85)
		for f in fires:
			if is_instance_valid(f):
				f.queue_free()
		if v[3] == "rain":
			Weather.find(get_tree()).set_state(Weather.State.CLEAR, true, 0.0, 48.0)
		if v[3] == "crowd":
			pop.kill_all()
	# The other regions: where one arrives, to all four sides, by day and by night (REGIONS=tamsui,keelung).
	for id in OS.get_environment("REGIONS").split(",", false):
		RegionManager.travel_to(StringName(id))
		await wait_until(func(): return RegionManager.current_id == StringName(id) and find_player() != null, 120.0)
		await seconds(8.0)
		p = find_player()
		p.set_physics_process(false)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		get_viewport().scaling_3d_scale = float(scales[0])
		GraphicsQuality.set_level(StringName(levels[0]), false)
		for hour in [14.0, 21.5]:
			get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(hour)
			await seconds(2.0)
			for k in 4:
				p.rotation.y = k * PI * 0.5
				await seconds(0.6)
				var r := await _frames_for(1.5)
				print("FT %-13s %-6s %s: %5.1f fps  median %5.1f  p99 %5.1f ms | gpu %5.1f  physics %4.1f | %d draws %.2f M" % ["%s_%d_%d" % [id, hour, k], levels[0], scales[0], 1000.0 / r.median, r.median, r.p99, r.gpu, r.physics, r.draws, r.prims / 1e6])
				if out != "":
					get_viewport().get_texture().get_image().save_jpg(out.path_join("%s_%d_%d.jpg" % [id, hour, k]), 0.85)
	check(true, "measured")
