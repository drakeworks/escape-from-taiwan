extends Node
## WP-152 stage 2 (D-220): Keelung's service area: the green sign from the freeway, the FamiWay across its car park, its front.
## godot --path . --resolution 1280x720 res://tools/qa/shots/store_service_area_shots.tscn -- <out_dir>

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
	var path := "res://game/world/regions/keelung/keelung_region.tscn"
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
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	var st := k.service_store
	p.set_physics_process(false)
	p.global_position = Vector3(0, -200, 0)
	var cam := get_viewport().get_camera_3d()
	cam.global_position = Vector3(-548.0, 1.7, 7.0)
	cam.look_at(Vector3(-505.0, 2.5, 14.0), Vector3.UP)
	await get_tree().create_timer(1.0).timeout
	await _shot("service_area_sign")
	cam.global_position = Vector3(-508.0, 2.0, 14.5)
	cam.look_at(st.to_global(Vector3(0.0, 2.0, 0.0)), Vector3.UP)
	await get_tree().create_timer(0.6).timeout
	await _shot("service_area")
	cam.global_position = st.to_global(Vector3(-3.0, 1.65, 7.0))
	cam.look_at(st.to_global(Vector3(-1.0, 1.4, 0.0)), Vector3.UP)
	st.set_power(true)
	await get_tree().create_timer(0.6).timeout
	await _shot("service_area_front")
	get_tree().quit()
