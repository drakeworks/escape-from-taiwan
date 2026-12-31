extends Node
## WP-118 stage 2 (D-163): the safehouse's whiteboard offering travel; the choice of outposts; the card on the
## way; arrival in front of the FamiWay's counter with its route map and logbook; the back-room locker open,
## holding what the safehouse chest holds.
## godot --path . --resolution 1280x720 res://tools/qa/shots/route_shots.tscn -- <out_dir>

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _save(view: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("route_%s.png" % view))
	print("shot ", view)


func _look(view: String, at: Vector3, look: Vector3) -> void:
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	p.global_position = at
	for i in 12:
		await get_tree().physics_frame
	get_viewport().get_camera_3d().look_at(look, Vector3.UP)
	var pic = p.get("player_interaction_component")
	if pic:
		pic.interactive_object_exit()
	await get_tree().create_timer(0.8).timeout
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
	OutpostTravel.force_event = "quiet"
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
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var pic = p.get("player_interaction_component")
	get_node("/root/MissionManager").set_flag(StorePower.GRID_FLAG, true)
	for st in [xs.store, xs.store_7go]:
		(st.get_node("Power") as StorePower).refresh()
	(xs.store.get_node("Outpost") as StoreOutpost).interact(pic)
	(xs.store_7go.get_node("Outpost") as StoreOutpost).interact(pic)
	var fw := xs.store.get_node("Outpost") as StoreOutpost
	for c in get_tree().get_nodes_in_group(&"player_storage"):
		if (c as LootContainer).get_container_id() == "safehouse/storage":
			(c as LootContainer).inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"canned_food", 4))
			(c as LootContainer).inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"bandage", 2))
	var home := get_tree().get_nodes_in_group(&"route_map").filter(func(m): return OutpostTravel._here(get_tree(), m) == "safehouse")[0] as RouteMap
	home._sync()
	var board := home.global_position
	var away := -home.global_transform.basis.z   # the board's writing faces -z (its labels are turned round)
	var spot := board + away * 1.8
	spot.y = board.y - 0.7
	await _look("whiteboard", spot, board)
	OutpostTravel.offer(home)
	await get_tree().create_timer(0.6).timeout
	await _save("choice")
	var b := DialogueBox.current(get_tree())
	if b:
		b.dialogue.choose(0)   # the FamiWay
	await get_tree().create_timer(1.6).timeout
	await _save("on_the_way")
	await get_tree().create_timer(3.0).timeout
	await _look("arrival", fw.arrival(), fw.global_position)
	var lk := fw.locker
	var lp := lk.global_position
	var front := xs.store.global_transform.basis * Vector3(0, 0, 1)
	await _look("locker", lp + front * 1.5 + Vector3(0, 0.95, 0), lp + Vector3(0, 0.3, 0))
	lk.interact(pic)
	await get_tree().create_timer(0.8).timeout
	await _save("locker_open")
	get_tree().quit()
