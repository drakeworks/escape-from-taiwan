extends "res://tools/qa/perf/halt_hunt.gd"
## QA_TIMEOUT: 9000
## A long session (WP-241): the game is played round after round without a restart: running and driving through the city, in and out of places, fights, things
## thrown, powers, the pages opened, a save loaded, a journey to another region and back. After each round he stands at the same spot at the same hour, and what
## a long evening could pile up is written down: the frame time, memory, things and nodes, the graphics memory.
##   MINUTES=120 tools/qa/visual/drawn.sh 1280x800 <godot> --path . res://tools/qa/test_runner.tscn -- res://tools/qa/perf/long_session.gd
## A round is far busier than play: one holds what a player does in a quarter of an hour or more.
const FAR := [[&"keelung", "KeelungRegion"], [&"tamsui", "TamsuiRegion"], [&"new_taipei", ""], [&"songshan", "SongshanRegion"]]
const SPOT := Vector3(-40, 1.2, 150)
const SLOT := "qa_long"

var rows := []


func _rss() -> float:
	var out := []
	OS.execute("ps", ["-o", "rss=", "-p", str(OS.get_process_id())], out)
	return float(String(out[0]).strip_edges()) / 1024.0 if out.size() else 0.0


func _ready_player() -> void:
	p = find_player() as EFTPlayer
	pop = PopulationManager.find(get_tree())
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	p.set_physics_process(false)
	if !get_tree().node_added.is_connected(_came):
		get_tree().node_added.connect(_came)


func _sample(round_: int, began: int) -> void:
	pop.kill_all()
	p.global_position = SPOT
	p.rotation.y = 0.0
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(14.0)
	await seconds(6.0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)   # (the options, read again at every load, turn it back on)
	Engine.max_fps = 0      # (held at 60 while playing, as on a screen; free here, or a slowing down would not show)
	await seconds(0.5)
	_rec.clear()
	_label = "sample"
	_on = true
	await seconds(4.0)
	_on = false
	Engine.max_fps = 60
	var t := _rec.map(func(r): return r[0])
	t.sort()
	var d := {"min": (Time.get_ticks_msec() - began) / 60000.0, "ms": t[t.size() / 2], "worst": t[-1], "rss": _rss(), "static": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		"video": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, "objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)), "nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), "resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), "draws": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))}
	rows.append(d)
	print("LONG round %2d  %5.1f min  frame %5.1f ms (worst %5.1f)  memory %5.0f MB (own count %4.0f, graphics %4.0f)  objects %d  nodes %d  orphans %d  resources %d  draws %d" % [round_, d.min, d.ms, d.worst, d.rss,
		d["static"], d.video, d.objects, d.nodes, d.orphans, d.resources, d.draws])


func _pages() -> void:
	p.set_physics_process(true)
	for act in ["inventory", "journal", "map"]:
		if InputMap.has_action(act):
			await tap(act)
			await seconds(0.8)
			await tap(act)
			await seconds(0.4)
	p.open_pause_menu()
	await seconds(0.5)
	p.get_node(p.pause_menu).close_pause_menu()
	await seconds(0.3)
	p.set_physics_process(false)


func _reload() -> bool:
	CogitoSceneManager.save_game(SLOT)
	await frames(5)
	var id := _scene_id()
	CogitoSceneManager.load_game(SLOT)
	var ok := await wait_until(func(): return _scene_id() != id and find_player() != null and !CogitoSceneManager.is_loading, 200.0)
	await seconds(3.0)
	_ready_player()
	return ok


func _journey(k: int) -> bool:
	for to in [FAR[k % FAR.size()][0], &"taipei"]:
		var id := _scene_id()
		if !RegionManager.travel_to(to):
			return false
		if !await wait_until(func(): return _scene_id() != id and find_player() != null and RegionManager.current_id == to, 200.0):
			return false
		await seconds(6.0)
	_ready_player()
	return true


func run() -> void:
	preload("res://tools/qa/visual/hands_off.gd").if_asked(get_tree())
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	StorySequence.fast = true
	CogitoSceneManager.reload_on_load = true
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await wait_for_scene("TaipeiRegion", 200.0)
	await seconds(6.0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 60
	get_viewport().scaling_3d_scale = 0.5
	GraphicsQuality.set_level(&"medium", false)
	_ready_player()
	var minutes := float(OS.get_environment("MINUTES")) if OS.has_environment("MINUTES") else 120.0
	var began := Time.get_ticks_msec()
	var k := 0
	var ok := true
	await _sample(0, began)
	while ok and Time.get_ticks_msec() - began < minutes * 60000.0:
		k += 1
		await _go(RUN, 12.0, "run %d" % k)
		await _go(DRIVE, 30.0, "drive %d" % k)
		for w in PLACES:
			p.global_position = PLACES[w]
			await seconds(3.0)
		pop.auto_spawn = false
		await _firsts("round %d" % k)
		await _pages()
		ok = await _reload() and ok
		if ok and k % 2 == 0:
			ok = await _journey(k / 2 - 1)
		if ok:
			await _sample(k, began)
	check(ok, "%d rounds in %.0f minutes, with %d saves loaded and %d journeys" % [k, (Time.get_ticks_msec() - began) / 60000.0, k, k / 2])
	# The first rounds fill caches (things seen for the first time: until about round 8); from then on nothing may grow on and on. Rounds with a journey are compared with
	# one that had one too: the other region's things are still held then.
	var from := 10 if rows.size() >= 14 else mini(3, rows.size() - 2)
	from += (rows.size() - 1 - from) % 2
	if from >= 1 and rows.size() - from >= 3:
		var a : Dictionary = rows[from]
		var b : Dictionary = rows[-1]
		check(b.orphans <= a.orphans + 20 and b.nodes < a.nodes * 1.03 and b.objects < a.objects * 1.05 and b.resources < a.resources * 1.05,
			"nothing piles up: objects %d to %d, nodes %d to %d, orphans %d to %d, resources %d to %d" % [a.objects, b.objects, a.nodes, b.nodes, a.orphans, b.orphans, a.resources, b.resources])
		check(b.rss < a.rss * 1.15 and b["static"] < a["static"] * 1.08, "memory holds: %.0f to %.0f MB (own count %.0f to %.0f)" % [a.rss, b.rss, a["static"], b["static"]])
		check(b.ms < a.ms * 1.15, "it stays as quick: %.1f to %.1f ms a frame" % [a.ms, b.ms])
	CogitoSceneManager.delete_save_slot(SLOT)
