extends Node
## WP-152 stage 1 (D-218): Tamsui's station FamiWay from across the station's plaza, its front up close, and inside.
## godot --path . --resolution 1280x720 res://tools/qa/shots/store_station_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _shot(name: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("shot " + name)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var path := "res://game/world/regions/tamsui/tamsui_region.tscn"
	var scene := (load(path) as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	RegionManager._set_current(RegionManager.region_for_scene(path))
	for i in 90:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as EFTPlayer
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	var k := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	var st := k.store
	p.set_physics_process(false)
	p.global_position = Vector3(0, -200, 0)
	var cam := get_viewport().get_camera_3d()
	cam.global_position = st.to_global(Vector3(9.0, 2.4, 17.0))
	cam.look_at(st.to_global(Vector3(1.0, 3.2, -1.0)), Vector3.UP)
	await get_tree().create_timer(1.0).timeout
	await _shot("store_station")
	cam.global_position = st.to_global(Vector3(-1.0, 1.65, 5.0))
	cam.look_at(st.to_global(Vector3(1.0, 1.5, 0.0)), Vector3.UP)
	st.set_power(true)
	await get_tree().create_timer(0.6).timeout
	await _shot("store_station_front")
	cam.global_position = st.to_global(Vector3(2.0, 1.65, -1.2))
	cam.look_at(st.to_global(Vector3(-1.0, 1.3, -8.0)), Vector3.UP)
	await get_tree().create_timer(0.6).timeout
	await _shot("store_station_inside")
	get_tree().quit()
