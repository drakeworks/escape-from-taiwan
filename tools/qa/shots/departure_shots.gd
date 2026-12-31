extends Node
## WP-088 stage 2: the departure points and the end card (D-145). Story mode: the ship's post by the gangway
## landing, the freighter's on the Orient Star's quay, the choice offered, the Golden Harvest's post on Tamsui's
## beach, the lab's by the bioreactor, and the end card after leaving by the ship.
## godot --path . --resolution 1280x720 res://tools/qa/shots/departure_shots.tscn -- <out_dir>

var out := "/tmp/shots"
var scene : Node


func _ready() -> void:
	EndFilm.enabled = false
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
	get_viewport().get_texture().get_image().save_png(out.path_join("departure_%s.png" % view))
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
	var mm := get_node(^"/root/MissionManager")
	for f in ["a2_lab_done", "a3_route_boat", "a3_authority_done", "a3_fei_met"]:
		mm.set_flag(f, true)
	await _region("res://game/world/regions/keelung/keelung_region.tscn", 15.0)
	await _shot("ship", Vector3(-70.0, 1.0, -288.0), KeelungRegion.SHIP_DEPARTURE + Vector3(0, 1.0, 0))
	await _shot("freighter", Vector3(68.0, 1.0, -216.0), KeelungRegion.FREIGHTER_DEPARTURE + Vector3(0, 1.0, 0))
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	await _shot("near_ship", Vector3(-68.0, 1.0, -291.5), KeelungRegion.SHIP_DEPARTURE + Vector3(0, 1.1, 0))
	k.departures[0].use()
	await _shot("choice", Vector3(-68.0, 1.0, -291.5), KeelungRegion.SHIP_DEPARTURE + Vector3(0, 1.1, 0))
	DialogueBox.current(get_tree()).dialogue.choose(0)
	await get_tree().create_timer(0.5).timeout
	get_node(^"/root/Factions").set_standing(&"port_authority", 30)
	mm.set_flag("a4_ship_papers", true)
	var r := get_node(^"/root/Routes")
	r.depart(&"ship")
	EndCard.show_for(get_tree(), &"ship")
	await get_tree().create_timer(3.0).timeout
	await _shot("end_card", Vector3.ZERO, Vector3.ZERO)
	EndCard.current.close()
	await _region("res://game/world/regions/tamsui/tamsui_region.tscn", 15.0)
	var tm := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	var at := tm.departure.global_position
	await _shot("boat", at + Vector3(-1.0, 1.0, 6.0), at + Vector3(0, 1.0, 0))
	await _region("res://game/world/regions/taipei/taipei_region.tscn", 15.0)
	var lab := NangangLab.PANEL + Vector3(1.5, 0.0, -2.5)
	await _shot("lab", lab + Vector3(4.0, 1.0, 5.0), lab + Vector3(0, 1.0, 0))
	get_tree().quit()
