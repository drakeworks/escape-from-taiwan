extends Node
## WP-124 stage 1 (D-207): the night market's 7GO from the arcade and from across the street, by day and at night.
## godot --path . --resolution 1280x720 res://tools/qa/shots/store_night_market_shots.tscn -- <out_dir>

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
	var path := "res://game/world/regions/taipei/taipei_region.tscn"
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
	var nm := scene.find_children("*", "NightMarket", true, false)[0] as NightMarket
	var st := nm.store
	p.set_physics_process(false)
	p.global_position = Vector3(0, -200, 0)
	var cam := get_viewport().get_camera_3d()
	cam.global_position = Vector3(-632.0, NightMarket.G + 1.7, -11.5)
	cam.look_at(Vector3(-638.0, NightMarket.G + 2.2, -2.5), Vector3.UP)
	await get_tree().create_timer(1.0).timeout
	await _shot("store_night_market")
	cam.global_position = Vector3(-636.2, NightMarket.G + 1.6, -4.6)
	cam.look_at(Vector3(-638.6, NightMarket.G + 1.9, -2.4), Vector3.UP)
	st.set_power(true)
	await get_tree().create_timer(0.6).timeout
	await _shot("store_night_market_arcade")
	get_tree().quit()
