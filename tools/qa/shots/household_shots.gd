extends Node
## WP-054 (D-196): the household board in the flat (the whiteboard), and its menu with three residents.
## godot --path . --resolution 1280x720 res://tools/qa/shots/household_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _save(name: String) -> void:
	await get_tree().create_timer(1.0).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % name))
	print("shot ", name)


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
	for i in 60:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	p.global_position = Vector3(0, -200, 0)
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(19.0)
	var mm := get_node("/root/MissionManager")
	for f in ["a1_hui_home", "a1_kao", "a2_maya_joined"]:
		mm.set_flag(f, true)
	Household.state().hungry["maya"] = 1
	var interior := scene.find_children("*", "SafehouseInterior", true, false)[0] as SafehouseInterior
	var cam := get_viewport().get_camera_3d()
	cam.global_position = interior.to_global(interior.flat_point(6.0, 3.0, 1.6))
	cam.look_at(interior.to_global(interior.flat_point(6.0, 5.9, 1.5)), Vector3.UP)
	await _save("household_board")
	interior.household.open_menu()
	await _save("household_menu")
	get_tree().quit()
