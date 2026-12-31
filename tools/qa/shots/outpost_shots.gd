extends Node
## WP-118 stage 1 (D-162): claiming the FamiWay on Lane A as an outpost. The logbook on the dark counter with
## its prompt; the refusal saying what is missing; the smashed front boarded up, from the lane; the claimed
## outpost: lights on, the OUTPOST sign, "Rest (save game)" and "Sleep".
## godot --path . --resolution 1280x720 res://tools/qa/shots/outpost_shots.tscn -- <out_dir>

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _shot(view: String, at: Vector3, look: Vector3) -> void:
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	p.global_position = at
	for i in 12:
		await get_tree().physics_frame
	get_viewport().get_camera_3d().look_at(look, Vector3.UP)
	var pic = p.get("player_interaction_component")
	if pic:
		pic.interactive_object_exit()   # prompts built fresh for what is in view
	await get_tree().create_timer(0.8).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("outpost_%s.png" % view))
	print("shot ", view)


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
	pop.kill_all()
	pop.set_process(false)
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(15.0)
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var st := xs.store
	var o := st.get_node("Outpost") as StoreOutpost
	var power := st.get_node("Power") as StorePower
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var pic = p.get("player_interaction_component")
	var cam_at := st.to_global(Vector3(o.position.x - 1.4, 0.95, o.position.z + 0.3))   # the player's origin: eyes at about 1.6 m
	var look := o.global_position + Vector3(0, 0.1, 0)
	power.door_interact(pic)   # smashed
	await _shot("logbook", cam_at, look)
	o.interact(pic)
	await _shot("refused", cam_at, look)
	get_node("/root/MissionManager").set_flag(StorePower.GRID_FLAG, true)
	power.refresh()
	StoryKit.give(get_tree(), &"wood_planks", 2)
	o.interact(pic)
	await _shot("boarded_front", st.to_global(Vector3(0.0, 0.4, 5.5)), st.to_global(Vector3(0.0, 1.2, 0.0)))
	o.interact(pic)
	await _shot("claimed", cam_at, look + Vector3(0, 0.5, 0))
	get_tree().quit()
