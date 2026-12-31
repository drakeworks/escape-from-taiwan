extends Node
## Screenshot driver for the drivable car (WP-057): the car in the Xinyi South parking lot seen from
## beside it, then from the driver's seat while driving north. Args: <out_dir>
## godot --path . --resolution 1280x720 res://tools/qa/shots/car_shots.tscn -- /tmp/shots


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/shots"
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 90:
		await get_tree().process_frame
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(16.5)   # afternoon: the car reads
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var car := (region.find_child("XinyiSouth", true, false) as XinyiSouth).car
	# Beside the car, looking at it from the front-left.
	var stand := car.global_transform * Vector3(3.5, 0.0, 4.5)
	p.global_position = Vector3(stand.x, car.global_position.y + 0.2, stand.z)
	p.look_at(Vector3(car.global_position.x, p.global_position.y, car.global_position.z), Vector3.UP)
	for i in 40:
		await get_tree().process_frame
	await _shot(out, "car_outside")
	# In the driver's seat, driving north.
	car.use_input_actions = false
	car.enter(p)
	car.throttle_input = 1.0
	var f0 := Engine.get_physics_frames()
	while (Engine.get_physics_frames() - f0) / float(Engine.physics_ticks_per_second) < 1.5:
		await get_tree().process_frame
	await _shot(out, "car_driving")
	get_tree().quit()


func _shot(out: String, name_: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(name_ + ".png"))
	print("shot ", name_)
