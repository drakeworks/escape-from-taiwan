extends Node
## WP-060 (D-195): Xinyi South's scooter beside the car, from the side and from behind leaning into a turn.
## godot --path . --resolution 1280x720 res://tools/qa/shots/scooter_shots.tscn -- <out_dir>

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
	for i in 90:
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
		env.set_time_of_day(16.5)
	var s := scene.find_children("Scooter", "DrivableCar", true, false)[0] as DrivableCar
	var at := s.global_position
	cam.global_position = at - s.global_transform.basis.x * 2.6 + s.global_transform.basis.z * 0.6 + Vector3(0, 0.9, 0)
	cam.look_at(at + Vector3(0, 0.2, 0), Vector3.UP)
	await _save("scooter_side")
	s.set_physics_process(false)   # held as if mid-turn
	s.lean_pivot.rotation.z = -0.35
	cam.global_position = at - s.global_transform.basis.z * 3.6 + Vector3(0, 1.1, 0)
	cam.look_at(at + Vector3(0, 0.3, 0), Vector3.UP)
	await _save("scooter_leaning")
	get_tree().quit()
