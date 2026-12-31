extends Node
## WP-088 stage 1: the journal's Routes page and the route hints (D-144). In Taipei: the page with the boat
## known; the hint when its needs are met; all five routes known with their needs part met; the boat chosen.
## godot --path . --resolution 1280x720 res://tools/qa/shots/routes_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _shot(view: String) -> void:
	await get_tree().create_timer(0.6).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("routes_%s.png" % view))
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
	var r := get_node(^"/root/Routes")
	var routes := p.find_child("RoutesPanel", true, false) as RoutesPanel
	mm.set_flag("a3_route_boat", true)
	mm.set_flag("a3_chen_joined", true)
	await get_tree().create_timer(1.5).timeout
	routes.open()
	await _shot("boat_known")
	routes.close()
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	await get_tree().create_timer(1.5).timeout
	await _shot("ready_hint")
	for fl in ["a3_amy_met", "a3_authority_done", "a3_fei_met", "a2_lab_done", "a2_lin_protect", "a4_ship_papers"]:
		mm.set_flag(fl, true)
	f.set_standing(&"port_authority", 30)
	await get_tree().create_timer(1.2).timeout
	routes.open()
	await _shot("all_routes")
	r.commit(&"boat")
	routes.refresh()
	await _shot("boat_chosen")
	get_tree().quit()
