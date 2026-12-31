extends Node
## WP-078 stage 3: the night of the fireworks (D-134). At 20:00 with Zhen inside the walls: Wang between the
## hives; the hives firing (close and wide); the raid coming down the temple lane (one wave left to run, its
## progress printed); Amy Lo in the camp.
## godot --path . --resolution 1280x720 res://tools/qa/shots/fireworks_shots.tscn -- <out_dir>

const FLAGS := ["a1_done", "a2_done", "a3_wang_met", "a3_has_incense", "a3_incense", "a3_gate_open", "a3_rested", "a3_temple_in", "a3_trade_done"]

var out := "/tmp/shots"
var cam : Camera3D
var p : Node3D


func _ready() -> void:
	_run.call_deferred()


func _place(at: Vector3, look: Vector3) -> void:
	p.global_position = at
	for i in 12:
		await get_tree().physics_frame
	cam.look_at(look, Vector3.UP)


func _snap(view: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("fireworks_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	Act3Director.auto_run = false
	StorySequence.fast = true
	Damageable.god_mode = true
	var scene := (load("res://game/world/regions/new_taipei/new_taipei_landing.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	scene.get_node(^"Lighting").call("set_time_of_day", 20.0)
	p = get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	cam = get_viewport().get_camera_3d()
	var landing := get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	landing.exit.set_physics_process(false)
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var mm := get_node("/root/MissionManager")
	for f in FLAGS:
		mm.set_flag(f, true)
	var d := get_tree().get_first_node_in_group(&"act3_director") as Act3Director
	d._find_world()
	d._place_watch()
	d.wang.global_position = Act3Director.WANG_HIVES
	StoryKit.face(d.wang, Act3Director.WANG_HIVES + Vector3(0, 0, -4))
	await _place(Vector3(-230.0, 1.0, 38.5), Vector3(-230.0, 1.6, 47.0))
	await get_tree().create_timer(0.8).timeout
	await _snap("wang_hives")
	# The hives fire: close on the west hive, then wide from the stage.
	await _place(Vector3(-235.5, 1.0, 41.5), Vector3(-244.0, 1.0, 41.0))   # side-on: the rockets cross the view
	d.fire_hives()
	await get_tree().create_timer(1.6).timeout
	await _snap("hive_close")
	await _place(Vector3(-230.0, STAGE_EYE, 36.4), Vector3(-230.0, 0.8, 46.0))   # the stage's front edge
	d.fire_hives()
	await get_tree().create_timer(1.5).timeout
	await _snap("hives_wide")
	# The raid: one wave left to run.
	await get_tree().create_timer(4.0).timeout
	var raid := TempleRaid.new()
	raid.town = d.town
	d.add_child(raid)
	p.global_position = Vector3(-196.0, 1.0, 48.0)   # holding the gate from inside
	raid.start()
	# Software rendering runs far slower than real time: for the picture, the wave is set down the lane
	# (headless, the test sees one reach the gate in about 13 s).
	await get_tree().create_timer(1.0).timeout
	var k := 0
	for i in raid.alive:
		if is_instance_valid(i):
			(i as Node3D).global_position = Vector3(-172.0 + k * 2.6, 0.1, 46.4 + (k % 2) * 2.6)
			k += 1
	var t0 := Time.get_ticks_msec()
	var best := 999.0
	while Time.get_ticks_msec() - t0 < 30000:
		await get_tree().create_timer(1.0).timeout
		for i in raid.alive:
			if is_instance_valid(i):
				best = minf(best, (i as Node3D).global_position.distance_to(TempleRaid.GOAL))
		if best < 9.0:
			break
	print("raid: wave %d, %d alive, nearest to the gate %.1f m after %.1f s, breach %d" % [raid.wave, raid.alive.size(), best, (Time.get_ticks_msec() - t0) / 1000.0, raid.breach])
	await _place(Vector3(-193.5, 1.0, 48.0), Vector3(-172.0, 1.0, 48.0))
	await _snap("raid_lane")
	raid.stop()
	for i in raid.alive:
		if is_instance_valid(i):
			i.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
	d._place_amy()
	await _place(Vector3(-246.4, 1.0, 35.6), Vector3(-249.6, 1.5, 37.9))
	await get_tree().create_timer(0.8).timeout
	await _snap("amy_camp")
	await _place(Vector3(-240.0, 1.0, 44.0), Vector3(-250.0, 1.2, 38.0))
	await _snap("camp_wide")
	get_tree().quit()


const STAGE_EYE := YongheTown.STAGE_H + 1.0
