extends Node
## WP-169 stage 1 (D-245): each region's main road with its outbreak dressing, from a person's height and
## from above. godot --path . --resolution 1280x720 res://tools/qa/shots/route_dressing_shots.tscn -- <out_dir> [region]
## WP-181: Taipei's roads beyond 450 m too. Shots are JPEG (D-250).

var out := "/tmp/shots"
const REGIONS := [
	["res://game/world/regions/songshan/songshan_region.tscn", &"songshan_region", "songshan"],
	["res://game/world/regions/keelung/keelung_region.tscn", &"keelung_region", "keelung"],
	["res://game/world/regions/tamsui/tamsui_region.tscn", &"tamsui_region", "tamsui"],
	["res://game/world/regions/new_taipei/new_taipei_landing.tscn", &"new_taipei_landing", "new_taipei"],
	["res://game/world/regions/taipei/taipei_region.tscn", &"", "taipei"],
]


func _ready() -> void:
	_run.call_deferred()


func _shot(name: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out.path_join(name + ".jpg"), 0.85)
	print("shot " + name)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	for reg in REGIONS:
		if args.size() > 1 and args[1] != reg[2]:
			continue
		var scene := (load(reg[0]) as PackedScene).instantiate()
		add_child(scene)
		get_tree().current_scene = scene
		RegionManager._set_current(RegionManager.region_for_scene(reg[0]))
		for i in 90:
			await get_tree().process_frame
		for hud in get_tree().root.find_children("Player_HUD", "", true, false):
			(hud as CanvasItem).visible = false
		var w := Weather.find(get_tree())
		if w:
			w.set_state(Weather.State.CLEAR, true)   # the same clear day each time, so renders compare
			w.set_process(false)
		var pop := PopulationManager.find(get_tree())
		if pop:
			pop.kill_all()
			pop.set_process(false)
		var p := get_tree().get_first_node_in_group("Player") as Node3D
		p.set_physics_process(false)
		p.global_position = Vector3(0, -200, 0)
		var region : Node = scene if reg[1] == &"" else get_tree().get_first_node_in_group(reg[1])
		var d : RouteDressing = region.get("route_dressing" if region is TaipeiRegion else "dressing")
		if d == null:
			print("no route dressing in " + reg[2])
			continue
		var cam := get_viewport().get_camera_3d()
		var k := 0
		for r in (d.roads if region is TaipeiRegion else d.roads.slice(0, 3)).slice(0, 4):
			var f := RouteDressing.road_frame(r.rect)
			var y : float = r.get("y", 0.0)
			var mid : float = lerpf(f.from, f.to, 0.35)
			var at := Vector3(mid, y + 1.7, f.centre + f.half * 0.3) if f.axis == "x" else Vector3(f.centre + f.half * 0.3, y + 1.7, mid)
			var look := Vector3(mid + 40.0, y + 0.8, f.centre) if f.axis == "x" else Vector3(f.centre, y + 0.8, mid + 40.0)
			cam.global_position = at
			cam.look_at(look, Vector3.UP)
			await get_tree().create_timer(0.5).timeout
			await _shot("%s_road%d_eye" % [reg[2], k])
			cam.global_position = at + Vector3(0, 30.0, 0) - (look - at).normalized() * 10.0
			cam.look_at(look + (look - at).normalized() * 0.0, Vector3.UP)
			await _shot("%s_road%d_above" % [reg[2], k])
			k += 1
		remove_child(scene)
		scene.queue_free()
		for i in 10:
			await get_tree().process_frame
	get_tree().quit()
