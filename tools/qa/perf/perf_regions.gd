extends Node
## Performance capture of every region (WP-095, D-164): a new game in Taipei, then each region in turn by
## RegionManager (story mode, population on). The load time of each region (travel to its scene ready and its
## vehicles placed); then at each view (every connector of the region, looking the way it faces; and the WP-043
## views in Xinyi South) FRAMES rendered frames: draw calls, primitives, objects, node count, static memory,
## frame and physics time; the AI's share of the physics time (the infected's physics turned off for as many
## frames, the difference); a screenshot. Writes perf.md and perf.json to <out_dir>, checks every view against
## tools/qa/perf/budgets.json (PerfBudgets) and prints "PERF: PASS" or "PERF: FAIL <n>"; exits 0 or 1.
## godot --path . --resolution 1920x1080 res://tools/qa/perf/perf_regions.tscn -- <out_dir> [--hardware]
## On the VM run it at 640x360: the counts do not depend on the resolution, and software rendering takes seconds
## a frame at 1080p.
## (--hardware: also check the ms budgets; only meaningful on the target GPU. --only <region>: just that region,
## repeatable. --fov <degrees>: another width of view than a new player's; the saved option is never used, for a wide
## view has up to a quarter more in it.)

const FRAMES := 8
const SETTLE := 2.0
const ORDER := [&"taipei", &"new_taipei", &"tamsui", &"keelung", &"songshan"]
## Extra views by region: [name, position, look at].
const EXTRA := {&"taipei": [
	["Xinyi South: Lane A x Lane B", Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.2, 100.0)],
	["Xinyi South: FamiWay interior", Vector3(-46.0, 1.2, 110.0), Vector3(-55.0, 1.2, 110.0)],
	["Xinyi Rd, facing Taipei 101", Vector3(-40.0, 1.2, 96.0), Vector3(0.0, 40.0, 0.0)],
]}

var out := "/tmp/perf"
var on_hardware := false
var only := []   # --only <region>: just these regions (repeatable)
var fov := OptionsConstants.FOV_DEFAULT
var rows : Array = []


func _ready() -> void:
	preload("res://tools/qa/visual/hands_off.gd").if_asked(get_tree())
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		var a : String = args[i]
		if a == "--hardware":
			on_hardware = true
		elif a == "--only" and i + 1 < args.size():
			only.append(StringName(args[i + 1]))
			i += 1
		elif a == "--fov" and i + 1 < args.size():
			fov = float(args[i + 1])
			i += 1
		elif !a.begins_with("--"):
			out = a
		i += 1
	DirAccess.make_dir_recursive_absolute(out)
	var ph := Node.new()
	ph.name = "Placeholder"
	get_tree().root.add_child.call_deferred(ph)
	await get_tree().process_frame
	get_tree().current_scene = ph
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	StorySequence.fast = true
	EFTSave.autosave_on_region_change = false
	var t0 := Time.get_ticks_msec()
	CogitoSceneManager.start_new_game(RegionManager.get_definition(&"taipei").scene_path)
	await _arrived(&"taipei")
	var load_s := (Time.get_ticks_msec() - t0) / 1000.0   # (Taipei is always loaded first; measured only if listed)
	for id in ORDER:
		if !only.is_empty() and !only.has(id):
			continue
		if id != &"taipei":
			t0 = Time.get_ticks_msec()
			RegionManager.travel_to(id)
			await _arrived(id)
			load_s = (Time.get_ticks_msec() - t0) / 1000.0
		await _region(id, load_s)
	_write()
	var budgets := PerfBudgets.load_budgets()
	var bad := 0
	for r in rows:
		var v := PerfBudgets.violations(r, budgets, on_hardware)
		r["violations"] = v
		if !v.is_empty():
			bad += 1
			print("PERF over budget: %s / %s: %s" % [r.region, r.view, ", ".join(v)])
	_write()
	print("PERF at a field of view of %d degrees" % roundi(fov))
	print("PERF: PASS (%d views)" % rows.size() if bad == 0 else "PERF: FAIL %d of %d views" % [bad, rows.size()])
	get_tree().quit(0 if bad == 0 else 1)


func _arrived(id: StringName) -> void:
	var done := [false]
	var cb := func(_r): done[0] = true
	Vehicles.synced.connect(cb)
	for i in 6000:
		var cs := get_tree().current_scene
		if done[0] and RegionManager.current_id == id and cs and cs.name != "Placeholder":
			break
		await get_tree().process_frame
	Vehicles.synced.disconnect(cb)


func _views(id: StringName) -> Array:
	var v := []
	var cs := get_tree().current_scene
	for c in (cs.connectors if "connectors" in cs else []):
		if c:
			var n := c as Node3D
			v.append([String(n.name), n.global_position + Vector3(0, 0.2, 0), n.global_position + Vector3(0, 0.2, 0) - n.global_transform.basis.z * 30.0])
	v.append_array(EXTRA.get(id, []))
	return v


func _region(id: StringName, load_s: float) -> void:
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env:
		env.set_time_of_day(14.0)
	await get_tree().create_timer(4.0).timeout   # the population spawns
	get_tree().call_group(&"field_of_view", &"set_fov", fov)
	var first := true
	for v in _views(id):
		p.set_physics_process(false)
		p.global_position = v[1]
		var look : Vector3 = v[2]
		p.look_at(Vector3(look.x, p.global_position.y, look.z), Vector3.UP)
		var head := p.get_node_or_null("Neck/Head") as Node3D
		var cam := get_viewport().get_camera_3d()
		if head and cam:
			head.rotation.x = clampf(atan2(look.y - cam.global_position.y, Vector2(look.x - cam.global_position.x, look.z - cam.global_position.z).length()), -0.6, 0.6)
		await get_tree().create_timer(SETTLE).timeout
		var m := await _measure()
		# The AI's share: the same frames with the infected's physics off.
		var infected := EntityRegistry.get_entities(&"infected").filter(func(n): return n is Node and is_instance_valid(n) and n.is_physics_processing())
		for n in infected:
			n.set_physics_process(false)
		var m_off := await _measure()
		for n in infected:
			n.set_physics_process(true)
		var row := {"region": String(id), "view": v[0], "load_seconds": load_s if first else 0.0,
			"draw_calls": m.draw_calls, "primitives": m.primitives, "objects": m.objects, "nodes": m.nodes,
			"static_memory_mb": m.static_memory_mb, "frame_ms": m.frame_ms, "physics_ms": m.physics_ms,
			"ai_ms": maxf(0.0, m.physics_ms - m_off.physics_ms), "infected_active": infected.size()}
		if !first:
			row.erase("load_seconds")
		first = false
		rows.append(row)
		var img := get_viewport().get_texture().get_image()
		img.save_png(out.path_join("perf_%s_%s.png" % [id, String(v[0]).to_snake_case().replace(":", "").replace(",", "").replace(" ", "_")]))
		print("PERF %s / %s: %d draw calls, %d primitives, %.1f ms" % [id, v[0], m.draw_calls, m.primitives, m.frame_ms])


func _measure() -> Dictionary:
	var dc := 0.0
	var prim := 0.0
	var obj := 0.0
	var phys := 0.0
	var times := []
	var last := Time.get_ticks_usec()
	for i in FRAMES:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
		dc += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		prim += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		obj += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	var mean := 0.0
	for t in times:
		mean += t
	return {"draw_calls": roundi(dc / FRAMES), "primitives": roundi(prim / FRAMES), "objects": roundi(obj / FRAMES),
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"static_memory_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1),
		"frame_ms": snappedf(mean / FRAMES, 0.01), "physics_ms": snappedf(phys / FRAMES, 0.01)}


func _write() -> void:
	var f := FileAccess.open(out.path_join("perf.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(rows, " "))
	f.close()
	var md := ["# Performance capture (WP-095)", "",
		"%s, %s. %d frames a view. Software rendering on a VM gives counts, not times (D-164)." % [Time.get_datetime_string_from_system(), RenderingServer.get_video_adapter_name(), FRAMES], "",
		"| Region | View | Load s | Draw calls | Primitives | Objects | Nodes | Static MB | Frame ms | Physics ms | AI ms (infected) | Over budget |",
		"|---|---|---|---|---|---|---|---|---|---|---|---|"]
	for r in rows:
		md.append("| %s | %s | %s | %d | %d | %d | %d | %.1f | %.2f | %.2f | %.2f (%d) | %s |" % [r.region, r.view, ("%.1f" % r.load_seconds) if r.has("load_seconds") else "", r.draw_calls, r.primitives, r.objects, r.nodes,
			r.static_memory_mb, r.frame_ms, r.physics_ms, r.ai_ms, r.infected_active, ", ".join(r.get("violations", PackedStringArray())) if r.has("violations") else ""])
	var f2 := FileAccess.open(out.path_join("perf.md"), FileAccess.WRITE)
	f2.store_string("\n".join(md) + "\n")
	f2.close()
