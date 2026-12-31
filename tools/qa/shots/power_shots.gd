extends Node
## Screenshot driver for the signature powers (WP-106+): story-mode region, infected placed in front of
## the player, the power cast; frames at fixed game times after the cast. Args: <out_dir> <power_id> [times...]
## godot --path . --resolution 1280x720 res://tools/qa/shots/power_shots.tscn -- /tmp/shots beehive_blast 0.6 1.5 2.4

const OPEN := Vector3(-40.0, 1.1, 150.0)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/shots"
	var power := StringName(args[1]) if args.size() > 1 else &"beehive_blast"
	var times : Array = []
	for i in range(2, args.size()):
		times.append(float(args[i]))
	if times.is_empty():
		times = [0.6, 1.5, 2.4]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 90:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.global_position = OPEN
	p.look_at(OPEN + Vector3(0, 0, -10), Vector3.UP)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(19.5)   # dusk: the lights read
	var pop := PopulationManager.find(get_tree())
	var map : RID = p.get_world_3d().navigation_map
	var offs := [Vector3(0, 0, -6), Vector3(-2.5, 0, -8), Vector3(2.5, 0, -9), Vector3(-4.0, 0, -11), Vector3(3.5, 0, -12), Vector3(0.5, 0, -14)]
	if power == &"uncle_rage":   # a close ring: the stool only reaches 4 m
		offs = [Vector3(0, 0, -3.4), Vector3(-2.4, 0, -2.6), Vector3(2.4, 0, -2.6), Vector3(-3.2, 0, 0.3), Vector3(3.2, 0, 0.3), Vector3(0, 0, 3.2)]
	var spawned : Array[Infected] = []
	for off in offs:
		var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + off))
		await get_tree().process_frame
		inf.perception.set_active(false)
		inf.stop()
		spawned.append(inf)
	for i in 30:
		await get_tree().process_frame
	for inf in spawned:   # held where they stand (as in the tests), so they never crowd the camera
		inf.perception.set_active(false)
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
	var caster := p.get_node("PowerCaster") as PowerCaster
	caster.unlock(power)
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	# Times are game time (physics frames), not wall time: the software renderer runs slower than real time.
	var f0 := Engine.get_physics_frames()
	var hz := float(Engine.physics_ticks_per_second)
	caster.cast()
	for k in times.size():
		while (Engine.get_physics_frames() - f0) / hz < float(times[k]):
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("%s_%d.png" % [power, k + 1]))
		print("shot %s %.1f s" % [power, float(times[k])])
	get_tree().quit()
