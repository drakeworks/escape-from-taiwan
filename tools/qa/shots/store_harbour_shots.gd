extends Node
## WP-124 stage 3 (D-209): Keelung's harbour 7GO from across the harbour road, and its front up close.
## godot --path . --resolution 1280x720 res://tools/qa/shots/store_harbour_shots.tscn -- <out_dir>

var out := "/tmp/shots"
const OPEN := Vector3(-40.0, 1.1, 150.0)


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
	var map : RID = scene.get_world_3d().navigation_map
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	var st := k.store
	p.set_physics_process(false)
	p.global_position = Vector3(0, -200, 0)
	var cam := get_viewport().get_camera_3d()
	cam.global_position = st.to_global(Vector3(7.0, 2.2, 15.0))
	cam.look_at(st.to_global(Vector3(-0.5, 3.0, 0.0)), Vector3.UP)
	await get_tree().create_timer(1.0).timeout
	await _shot("store_harbour")
	cam.global_position = st.to_global(Vector3(-3.4, 1.6, 5.2))
	cam.look_at(st.to_global(Vector3(1.2, 1.2, 0.0)), Vector3.UP)
	st.set_power(true)
	await get_tree().create_timer(0.6).timeout
	await _shot("store_harbour_front")
	get_tree().quit()
