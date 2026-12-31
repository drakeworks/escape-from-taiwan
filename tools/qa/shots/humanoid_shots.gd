extends Node
## Screenshot driver (WP-006): humanoid NPCs on Lane A – a survivor walking, an infected shambling,
## one running, one dead. godot --path . res://tools/qa/shots/humanoid_shots.tscn -- <out_dir>

func _npc(region: Node, id: StringName, pos: Vector3) -> AIAgent:
	var npc := (load("res://game/characters/humanoid/humanoid_npc.tscn") as PackedScene).instantiate() as AIAgent
	npc.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	npc.get_node("Model/Humanoid").catalog_id = id
	region.add_child(npc)
	npc.global_position = pos
	return npc


func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 30:
		await get_tree().process_frame
	var walker := _npc(region, &"character.survivor_a", Vector3(-41.5, 0.3, 128.0))
	var runner := _npc(region, &"character.survivor_b", Vector3(-39.0, 0.3, 124.0))
	var shambler := _npc(region, &"character.infected_base", Vector3(-40.5, 0.3, 136.0))
	var dead := _npc(region, &"character.infected_base", Vector3(-38.6, 0.3, 131.5))
	# WP-135: the other zombie variants standing by.
	_npc(region, &"character.infected_brute", Vector3(-42.6, 0.3, 133.5))
	_npc(region, &"character.infected_runner", Vector3(-37.4, 0.3, 134.5))
	shambler.settings = AIBehaviourSettings.new()
	shambler.settings.walk_speed = 0.9
	for i in 10:
		await get_tree().process_frame
	walker.move_to(Vector3(-41.5, 0.3, 140.0))
	runner.move_to(Vector3(-39.0, 0.3, 150.0), true)
	shambler.move_to(Vector3(-40.5, 0.3, 124.0))
	dead.get_node("Model/Humanoid").die(1)
	await get_tree().create_timer(1.6).timeout
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	if p:
		p.global_position = Vector3(-44, 1.15, 160)
	var cam := Camera3D.new()
	add_child(cam)
	cam.look_at_from_position(Vector3(-43.5, 2.2, 142.5), Vector3(-40.0, 0.9, 131.0))
	cam.current = true
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("humanoid_lane_a.png"))
	cam.look_at_from_position(Vector3(-36.6, 1.4, 128.5), Vector3(-40.0, 0.7, 133.0))
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("humanoid_close.png"))
	print("humanoid shots done")
	get_tree().quit()
