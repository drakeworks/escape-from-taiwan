extends Node
## WP-182 (D-253): the look sweep. Fixed views across every region at one hour, with the HUD hidden and no
## infected, written as one contact sheet, so visual faults no test can see (a car across its lane, a black
## interior, a missing texture) are seen at every full QA. Not a pixel diff: the checker compares the sheet
## with the last one by eye and notes what changed or looks wrong (AI_SESSION_PROTOCOL, FULL_GAME_TEST_PLAN).
##   godot --path . --resolution 1280x720 res://tools/qa/shots/look_sweep.tscn -- <out_dir> [hour, default 11]
## Writes <region>_<view>.jpg per view and look_sweep.jpg (three views per row, each labelled by its file name).

const HOUR := 11.0

## Taipei: fixed views (eye, look at). The other regions are framed from their own data (see _views).
const TAIPEI_VIEWS := [
	["lane_a", Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.2, 100.0)],
	["famiway", Vector3(-46.0, 1.2, 110.0), Vector3(-55.0, 1.2, 110.0)],
	["xinyi_rd_101", Vector3(-40.0, 1.2, 96.0), Vector3(0.0, 1.2, 0.0)],
	["east_plaza", Vector3(72.0, 3.5, 8.0), Vector3(30.0, 8.0, 0.0)],   # above the abandoned cars
	["keelung_rd", Vector3(-508.0, 1.2, -300.0), Vector3(-512.0, 1.2, -420.0)],
]
const REGIONS := [
	["res://game/world/regions/taipei/taipei_region.tscn", "taipei"],
	["res://game/world/regions/songshan/songshan_region.tscn", "songshan"],
	["res://game/world/regions/keelung/keelung_region.tscn", "keelung"],
	["res://game/world/regions/tamsui/tamsui_region.tscn", "tamsui"],
	["res://game/world/regions/new_taipei/new_taipei_landing.tscn", "new_taipei"],
]

var out := "/tmp/look_sweep"
var shots : Array = []   # [name, Image]


func _ready() -> void:
	preload("res://tools/qa/visual/hands_off.gd").if_asked(get_tree())
	_run.call_deferred()


## [name, eye, look at] for a region other than Taipei: from its first arrival, looking the way it faces;
## and down its first dressed road (WP-169) from a person's height.
func _views(scene: Node) -> Array:
	var v := []
	var connectors = scene.get("connectors")
	if connectors is Array and !connectors.is_empty():
		var c := connectors[0] as Node3D
		var fwd := -c.global_transform.basis.z
		fwd.y = 0.0
		if fwd.length() < 0.1:
			fwd = Vector3.FORWARD
		var eye := c.global_position + Vector3(0, 1.2, 0)
		v.append(["arrival", eye, eye + fwd.normalized() * 30.0])
	var found := scene.find_children("*", "RouteDressing", true, false)   # under the region, not on the scene's root
	var d : RouteDressing = found[0] if !found.is_empty() else null
	if d != null and !d.roads.is_empty():
		var f := RouteDressing.road_frame(d.roads[0].rect)
		var y : float = d.roads[0].get("y", 0.0)
		var mid : float = lerpf(f.from, f.to, 0.35)
		var at := Vector3(mid, y + 1.7, f.centre + f.half * 0.3) if f.axis == "x" else Vector3(f.centre + f.half * 0.3, y + 1.7, mid)
		var look := Vector3(mid + 40.0, y + 1.2, f.centre) if f.axis == "x" else Vector3(f.centre, y + 1.2, mid + 40.0)
		v.append(["road", at, look])
	return v


func _hide_ui() -> void:
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		(c as CanvasLayer).visible = false
	for c in get_tree().root.find_children("*", "Control", true, false):
		if !((c as Control).get_parent() is Control):
			(c as Control).visible = false


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	var hour := HOUR if args.size() < 2 else args[1].to_float()
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	for reg in REGIONS:
		var scene := (load(reg[0]) as PackedScene).instantiate()
		add_child(scene)
		get_tree().current_scene = scene
		RegionManager._set_current(RegionManager.region_for_scene(reg[0]))
		for i in 60:
			await get_tree().process_frame
		var pop := PopulationManager.find(get_tree())
		if pop:
			pop.kill_all()
			pop.set_process(false)
		var w := Weather.find(get_tree())
		if w:
			w.set_state(Weather.State.CLEAR, true)   # WP-191: the same clear day each sweep, so sheets compare
			w.set_process(false)
		var env := get_tree().get_first_node_in_group(&"environment_controller")
		if env:
			env.set("day_night_cycle", false)
			env.call("set_time_of_day", hour)
		var p := get_tree().get_first_node_in_group("Player") as Node3D
		p.set_physics_process(false)
		var cam := get_viewport().get_camera_3d()
		var views : Array = TAIPEI_VIEWS if scene is TaipeiRegion else _views(scene)
		for v in views:
			p.global_position = v[1] - Vector3(0, 1.0, 0)   # the player follows, so streaming and culling see it here
			cam.global_position = v[1] + Vector3(0, 0.5, 0)
			cam.look_at(v[2], Vector3.UP)
			for i in 45:   # streaming, shadows and SDFGI settle
				await get_tree().process_frame
			cam.global_position = v[1] + Vector3(0, 0.5, 0)
			cam.look_at(v[2], Vector3.UP)
			_hide_ui()
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			var name := "%s_%s" % [reg[1], v[0]]
			img.save_jpg(out.path_join(name + ".jpg"), 0.85)
			shots.append([name, img])
			print("look sweep ", name)
		remove_child(scene)
		scene.queue_free()
		for i in 10:
			await get_tree().process_frame
	_sheet()
	print("LOOK SWEEP %d views -> %s" % [shots.size(), out.path_join("look_sweep.jpg")])
	get_tree().quit()


## Three views per row at a third of their size.
func _sheet() -> void:
	if shots.is_empty():
		return
	var first : Image = shots[0][1]
	var w := first.get_width() / 3
	var h := first.get_height() / 3
	var rows := (shots.size() + 2) / 3
	var sheet := Image.create(w * 3, h * rows, false, Image.FORMAT_RGB8)
	for k in shots.size():
		var s := (shots[k][1] as Image).duplicate() as Image
		s.convert(Image.FORMAT_RGB8)
		s.resize(w, h)
		sheet.blit_rect(s, Rect2i(0, 0, w, h), Vector2i((k % 3) * w, (k / 3) * h))
	sheet.save_jpg(out.path_join("look_sweep.jpg"), 0.85)
	var names := FileAccess.open(out.path_join("look_sweep.txt"), FileAccess.WRITE)
	for k in shots.size():
		names.store_line("%d,%d %s" % [k / 3 + 1, k % 3 + 1, shots[k][0]])
