extends Node
## WP-082 stage 1: Act 3 ends (D-146). Story mode at Keelung, both missions done: the mission panel with "Every
## Route in Sight" after the harbour speakers; the "too soon" hint at the freighter's post; Boss Fei's price;
## the four heard: Act 3's end and the route choice offered.
## godot --path . --resolution 1280x720 res://tools/qa/shots/lastship_shots.tscn -- <out_dir>

var out := "/tmp/shots"
var scene : Node


func _ready() -> void:
	_run.call_deferred()


func _shot(view: String, at: Vector3, look: Vector3) -> void:
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	if p:
		p.set_physics_process(false)
		p.global_position = at
		for i in 12:
			await get_tree().physics_frame
		get_viewport().get_camera_3d().look_at(look, Vector3.UP)
	await get_tree().create_timer(0.8).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("lastship_%s.png" % view))
	print("shot ", view)


func _region(path: String, hour: float) -> void:
	if scene:
		scene.queue_free()
		await get_tree().process_frame
	scene = (load(path) as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 60:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env:
		env.set_time_of_day(hour)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	var mm := get_node(^"/root/MissionManager")
	for f in ["a1_done", "a2_done", "a3_road_seen", "a3_road_harbour", "a3_road_done", "a3_keelung_reached", "a3_ho_met", "a3_ho_pass", "a3_berth_seen",
			"a3_authority_done", "a3_fei_met", "a3_victor_met", "a3_victor_escaped", "a3_crew_done", "a3_route_boat"]:
		mm.set_flag(f, true)
	await _region("res://game/world/regions/keelung/keelung_region.tscn", 15.0)
	while !mm.get_flag("a3_ho_announce", false):
		await get_tree().process_frame
	await _shot("announced", Vector3(70.0, 1.0, -216.0), KeelungRegion.FREIGHTER_DEPARTURE + Vector3(0, 1.0, 0))
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	k.departures[1].use()
	await _shot("too_soon", Vector3(64.0, 1.0, -219.0), KeelungRegion.FREIGHTER_DEPARTURE + Vector3(0, 1.1, 0))
	await _shot("fei", Act3Keelung.FEI_SPOT + Vector3(-3.0, 1.0, 0.5), Act3Keelung.FEI_SPOT + Vector3(0, 1.4, 0))
	await get_tree().create_timer(2.0).timeout
	for f in ["a3_chen_pump", "a3_amy_runway"]:
		mm.set_flag(f, true)
	await get_tree().create_timer(1.0).timeout
	await _shot("act3_over", Vector3(64.0, 1.0, -219.0), KeelungRegion.FREIGHTER_DEPARTURE + Vector3(0, 1.1, 0))
	k.departures[1].use()
	await _shot("choice", Vector3(64.0, 1.0, -219.0), KeelungRegion.FREIGHTER_DEPARTURE + Vector3(0, 1.1, 0))
	get_tree().quit()
