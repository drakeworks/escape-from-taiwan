extends Node
## WP-058 stage 2 (D-161): vehicle damage and repair. Taipei's car with a bad engine (smoke), a flat rear tyre
## (the rear left) from the side, the dash with the engine and the flat, the repair prompt with a tyre repair kit carried.
## godot --path . --resolution 1280x720 res://tools/qa/shots/damage_shots.tscn -- <out_dir>

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-610.0, 0.9, 75.0)

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _save(view: String) -> void:
	await get_tree().create_timer(0.8).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("damage_%s.png" % view))
	print("shot ", view)


func _shot(view: String, at: Vector3, look: Vector3) -> void:
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	p.global_position = at
	for i in 12:
		await get_tree().physics_frame
	get_viewport().get_camera_3d().look_at(look, Vector3.UP)
	await _save(view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var ph := Node.new()
	ph.name = "Placeholder"
	get_tree().root.add_child.call_deferred(ph)
	await get_tree().process_frame
	get_tree().current_scene = ph
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(TAIPEI)
	for i in 2400:
		if get_tree().current_scene and get_tree().current_scene.name == "TaipeiRegion":
			break
		await get_tree().process_frame
	for i in 60:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(11.0)
	var car := (get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth).car
	car.global_position = SPOT
	car.global_rotation = Vector3(0, PI * 0.5, 0)   # facing east
	car.engine = 30.0
	car.flatten(2)   # the rear left (the side the views see)
	for i in 60:
		await get_tree().physics_frame
	var c := car.global_position
	await _shot("smoke", c + Vector3(9.0, 1.2, -6.0), c + Vector3(0, 1.0, 0))
	await _shot("flat_tyre", c + Vector3(-1.4, -0.2, 3.6), c + Vector3(-1.4, 0.0, 0.9))
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	car.use_input_actions = false
	car.enter(p)
	for i in 10:
		await get_tree().physics_frame
	get_viewport().get_camera_3d().look_at(car.gauge.global_position + Vector3(0, -0.05, 0), Vector3.UP)
	await _save("dash")
	car.exit()
	for i in 10:
		await get_tree().physics_frame
	StoryKit.give(get_tree(), &"tyre_repair_kit", 1)
	await get_tree().create_timer(0.6).timeout
	# The prompts were built while the car was in view without the kit: look away and back (as at 0134).
	var pic = p.get("player_interaction_component")
	if pic:
		pic.interactive_object_exit()
	await _shot("repair_prompt", c + Vector3(-1.0, 0.1, 2.4), c + Vector3(-0.6, 0.5, 0.0))
	get_tree().quit()
