extends Node
## WP-046 (D-193): the safehouse flat's upgrades: the build sites, then all four built (the balcony's rain collector
## and generator, the hall's barricades, the living room's medical station).
## godot --path . --resolution 1280x720 res://tools/qa/shots/safehouse_upgrades_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _save(name: String) -> void:
	await get_tree().create_timer(1.0).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % name))
	print("shot ", name)


func _view(interior: SafehouseInterior, cam: Camera3D, from: Vector3, to: Vector3) -> void:
	cam.global_position = interior.to_global(interior.flat_point(from.x, from.y, from.z))
	cam.look_at(interior.to_global(interior.flat_point(to.x, to.y, to.z)), Vector3.UP)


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
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	p.global_position = Vector3(0, -200, 0)
	var cam := get_viewport().get_camera_3d()
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(20.5)
	var interior := scene.find_children("*", "SafehouseInterior", true, false)[0] as SafehouseInterior
	_view(interior, cam, Vector3(9.0, 0.75, 1.6), Vector3(13.0, 0.75, 0.3))
	await _save("upgrades_sites_balcony")
	var mm := get_node("/root/MissionManager")
	for id in SafehouseUpgrades.UPGRADES:
		mm.set_flag("upgrade/" + String(id), true)
	interior.upgrades._apply()
	await _save("upgrades_built_balcony")
	_view(interior, cam, Vector3(6.0, 2.6, 1.6), Vector3(3.6, 3.3, 0.3))
	await _save("upgrades_built_medical")
	_view(interior, cam, Vector3(1.6, 2.6, 1.7), Vector3(2.55, 0.3, 1.2))
	await _save("upgrades_built_barricades")
	get_tree().quit()
