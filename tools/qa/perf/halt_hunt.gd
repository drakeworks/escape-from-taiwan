extends "res://tools/qa/perf/stutter.gd"
## QA_TIMEOUT: 2400
## Looks for a rare halt (WP-241): Zhen runs the same way through the city again and again, and for every frame whose scripts take longer than LIMIT ms it prints what
## came into the scene in that frame. Scripts' time only, so it also runs without drawing.
##   MINUTES=10 [LIMIT=150] [HOUR=14] <godot> --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/perf/halt_hunt.gd

var _new := []
var _before := []
var _res := 0
var _was := {}


## What a halt without anything new in the scene may come from: the weather, the light, the picture, what is drawn.
func _now() -> Dictionary:
	var d := {"draws": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "drawn": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"graphics MB": snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1), "textures MB": snappedf(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, 0.1),
		"bodies": Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS), "map polygons": Performance.get_monitor(Performance.NAVIGATION_POLYGON_COUNT),
		"map links": Performance.get_monitor(Performance.NAVIGATION_LINK_COUNT), "map regions": Performance.get_monitor(Performance.NAVIGATION_REGION_COUNT),
		"map agents": Performance.get_monitor(Performance.NAVIGATION_AGENT_COUNT), "map edges": Performance.get_monitor(Performance.NAVIGATION_EDGE_COUNT),
		"map ms": snappedf(Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS) * 1000.0, 0.1)}
	var w := Weather.find(get_tree())
	if w:
		for k in ["state", "cloud", "rain", "wetness", "fog", "wind", "indoors", "_hours", "opening"]:
			d["weather " + k] = w.get(k)
	var e := get_tree().get_first_node_in_group(&"environment_controller")
	if e:
		d["hour"] = e.get("time_of_day")
	var sub := Subtitles.find(get_tree())
	d["spoken"] = sub.current_text if sub else ""
	var env := p.get_world_3d().environment if p.is_inside_tree() else null
	if env:
		for q in env.get_property_list():
			if q.usage & PROPERTY_USAGE_STORAGE and q.type in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_COLOR]:
				d["env " + q.name] = env.get(q.name)
	return d


func _came(n: Node) -> void:
	if _new.size() < 4000:
		var s = n.get_script()
		_new.append("%s (%s%s)" % [n.name, n.get_class(), " " + s.resource_path.get_file() if s else ""])


func _process(d: float) -> void:
	super(d)
	if !_on or _rec.is_empty():
		_new.clear()
		return
	var limit := float(OS.get_environment("LIMIT")) if OS.has_environment("LIMIT") else 150.0
	var res := int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	if _rec[-1][0] > limit:
		var seen := {}
		for n in _before + _new:
			seen[n] = int(seen.get(n, 0)) + 1
		print("HALT %.0f ms  %s at %s  resources %+d  came: %s" % [_rec[-1][0], _label, _rec[-1][2].round(), res - _res, str(seen).left(1500)])
		var now := _now()
		for k in now:
			if _was.get(k) != now[k]:
				print("     %s: %s, was %s" % [k, now[k], _was.get(k)])
	_was = _now()
	_res = res
	_before = _new
	_new = []


func run() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	StorySequence.fast = true
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await wait_for_scene("TaipeiRegion", 200.0)
	await seconds(6.0)
	p = find_player() as EFTPlayer
	pop = PopulationManager.find(get_tree())
	p.set_physics_process(false)
	get_tree().node_added.connect(_came)
	Engine.max_fps = 60
	var minutes := float(OS.get_environment("MINUTES")) if OS.has_environment("MINUTES") else 10.0
	var hour := float(OS.get_environment("HOUR")) if OS.has_environment("HOUR") else 14.0
	var began := Time.get_ticks_msec()
	var k := 0
	while Time.get_ticks_msec() - began < minutes * 60000.0:
		k += 1
		get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(hour)
		await _go(RUN, 12.0, "run %d" % k)
	check(true, "%d runs" % k)
