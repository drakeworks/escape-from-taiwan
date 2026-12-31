extends "res://tools/qa/test_case.gd"
## WP-219: what a mirror sees, six ways, to /tmp/pano: the street at Lane A's corner by day and by night, his own bathroom (tools/assets/street/mirror_world.py makes the
## all-round pictures of them). With a display, --resolution 512x512: res://tools/qa/test_runner.tscn -- res://tools/qa/shots/mirror_panorama.gd
## QA_TIMEOUT: 3000
var n := 0
var cam : Camera3D


func shot(at: Vector3, to: Vector3, fov := 60.0, wait := 4) -> void:
	RenderingServer.render_loop_enabled = true
	cam.global_position = at
	cam.look_at(to, Vector3.UP if absf((to - at).normalized().y) < 0.98 else Vector3.FORWARD)
	cam.fov = fov
	cam.make_current()
	await frames(wait)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("/tmp/look/sd_%02d.jpg" % n, 0.9)
	print("SHOT ", n)
	n += 1
	RenderingServer.render_loop_enabled = false


func _clean(p: Node) -> void:
	cam = Camera3D.new()
	cam.far = 900.0
	add_child(cam)
	for x in p.find_children("*", "CanvasLayer", true, false) + get_tree().get_nodes_in_group(&"hud"):
		x.visible = false
	for x in get_tree().root.find_children("*Hud*", "", true, false) + get_tree().root.find_children("*HUD*", "", true, false):
		if x is CanvasItem or x is CanvasLayer:
			x.visible = false
	StoryKit.hint(get_tree(), "")


func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/look")
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	RenderingServer.render_loop_enabled = false
	await PART()
	RenderingServer.render_loop_enabled = true




func _night(h: float) -> void:
	for l in get_tree().get_nodes_in_group(&"environment_controller"):
		l.set_time_of_day(h)


func _go(name_: String, group: StringName, flags: Array) -> Node3D:
	RenderingServer.render_loop_enabled = false
	CogitoSceneManager.start_new_game("res://game/world/regions/%s.tscn" % name_)
	await seconds(1.0)
	var t0 := Time.get_ticks_msec()
	while (_reg(group) == null or StoryKit.player(get_tree()) == null) and Time.get_ticks_msec() - t0 < 300000:
		OS.delay_msec(10)
		await get_tree().process_frame
	var region := _reg(group)
	await wait_until(func(): return region is TaipeiRegion or region.navigation.navigation_mesh != null and region.navigation.navigation_mesh.get_polygon_count() > 0, 400.0)
	for f in flags:
		get_node("/root/MissionManager").set_flag(f, true)
	await frames(30)
	_clean(StoryKit.player(get_tree()))
	return region




func _reg(group: StringName) -> Node3D:
	if group == &"taipei_region":
		return get_tree().current_scene as TaipeiRegion
	return get_tree().get_first_node_in_group(group) as Node3D



func six(at: Vector3, tag: String) -> void:
	RenderingServer.render_loop_enabled = true
	cam.fov = 90.0
	cam.near = 0.05
	cam.far = 4000.0
	cam.make_current()
	var k := 0
	for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		cam.global_position = at
		cam.look_at(at + d, Vector3.UP if absf(d.y) < 0.5 else Vector3(0, 0, -1))
		await frames(10 if k == 0 else 4)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/pano/%s_%d.png" % [tag, k])
		k += 1
	RenderingServer.render_loop_enabled = false
	print("PANO ", tag, " ", at)


func PART() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/pano")
	var L := await _go("taipei/taipei_region", &"taipei_region", [])
	var p := StoryKit.player(get_tree())
	var w := Weather.find(get_tree())
	if w: w.set_state(Weather.State.OVERCAST, true, 0.0, 50.0)
	p.visible = false
	p.global_position = Vector3(-38, 0.2, 143)
	_night(12.0)
	await seconds(3.0)
	for m in get_tree().root.find_children("Street_mirror*", "MultiMeshInstance3D", true, false):
		m.visible = false
	await six(Vector3(-35.7, 2.72, 146.7), "day")
	_night(21.0)
	await seconds(1.0)
	await six(Vector3(-35.7, 2.72, 146.7), "night")
	_night(12.0)
	var home : SafehouseInterior = get_tree().root.find_children("*", "SafehouseInterior", true, false)[0]
	p.global_position = SafehouseInterior.START + Vector3(-3, 0, 2.6)
	await seconds(3.0)
	await six(home.home.at_(0.40, 7.15, 1.50), "room")
