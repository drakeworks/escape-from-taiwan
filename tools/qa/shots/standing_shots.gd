extends Node
## WP-055: the Standing screen and the standing hints (D-141). In Taipei (the safehouse's lane): the screen
## at the start of Act 3 (the Temple Watch wary, Penglai hostile); after the Temple Watch's missions (friendly,
## the hint saying so); with every faction met (Keelung reached) at mixed standings.
## godot --path . --resolution 1280x720 res://tools/qa/shots/standing_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _shot(view: String) -> void:
	await get_tree().create_timer(0.6).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("standing_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var scene := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(scene)   # a child: start_new_game would free this node with the scene it replaces
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var f := get_node(^"/root/Factions")
	var mm := get_node(^"/root/MissionManager")
	var p := get_tree().get_first_node_in_group("Player")
	var panel := p.find_child("StandingPanel", true, false) as StandingPanel
	mm.state[&"t101_power"] = {"status": mm.Status.COMPLETED, "progress": {}, "elapsed": 0.0, "completions": 1}
	mm.state[&"a3_temple"] = {"status": mm.Status.ACTIVE, "progress": {}, "elapsed": 0.0, "completions": 0}
	panel.toggle()
	await _shot("act3_start")
	f.change(&"temple_watch", 45, "Incense at the Gate")
	panel.refresh()
	await _shot("temple_friendly")
	mm.state[&"a3_road"] = {"status": mm.Status.COMPLETED, "progress": {}, "elapsed": 0.0, "completions": 1}
	f.set_standing(&"port_authority", 15)
	f.set_standing(&"harbour_crew", -20)
	f.set_standing(&"temple_watch", 64)
	panel.refresh()
	await _shot("all_met")
	panel.toggle()
	f.change(&"harbour_crew", -35, "a guard killed")
	await _shot("hint")
	get_tree().quit()
