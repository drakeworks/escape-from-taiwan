extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-197: what else the mission bots found, each held by a check: the prologue's only way out seen and reached; every
## objective's marker points somewhere from every region; a car keeps the player who has just got in; a road refused on
## foot is offered once he drives; the depot's diesel is there after the truck has gone; the journal names the next
## place between the acts; Victor's men are still there after a load; the last night runs its course.

const A2 := ["a1_prologue_done", "a1_home", "a1_fever_done", "a1_morning_done", "a1_kao", "a1_hui_met", "a1_hui_home", "a1_kao_pills_done",
	"a1_rage_done", "a1_tower_done", "a1_radio_done", "a1_done", "a2_daan_done", "a2_studio_done", "a2_market_done", "a2_maya_joined",
	"a2_hospital_done", "a2_lab_done", "a2_lin_protect", "a2_lin_home", "a2_done"]
const A3 := ["a3_temple_in", "a3_gate_open", "a3_wang_met", "a3_incense", "a3_rested", "a3_first_trade", "a3_trade_done", "a3_fireworks_done", "a3_amy_met", "a3_night_held",
	"a3_hives_lit", "a3_dusk"]

var mm : Node


func _go(scene: String, scene_name: String, flags: Array) -> void:
	CogitoSceneManager.start_new_game(scene)
	await wait_for_scene(scene_name, 200.0)
	mm.reset()
	for f in flags:
		mm.set_flag(f, true)
	await seconds(1.0)


func run() -> void:
	mm = get_node(^"/root/MissionManager")
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.switch_active_slot_to("qa_finds")
	CogitoSceneManager.saving_enabled = false
	await _prologue()
	await _markers()
	await _new_taipei()
	await _keelung()


func _prologue() -> void:
	CogitoSceneManager.start_new_game("res://game/story/prologue/famiway_prologue.tscn")
	await wait_for_scene("FamiWayPrologue", 60.0)
	await seconds(1.0)
	var s := get_tree().current_scene as FamiWayPrologue
	var door : Node3D = s.back_door
	var seen := 0
	for x in [-0.8, 0.0, 0.8]:
		var from := door.global_position + Vector3(x, 0.45, 1.4)
		var q := PhysicsRayQueryParameters3D.create(from, door.global_position)
		q.collision_mask = 7
		var hit := s.get_world_3d().direct_space_state.intersect_ray(q)
		if !hit.is_empty() and hit.collider == door:
			seen += 1
	check(seen == 3, "the shop's back door, the only way out, is in plain sight (%d of 3 views; it stood behind the stock racks)" % seen)


func _markers() -> void:
	await _go("res://game/world/regions/taipei/taipei_region.tscn", "TaipeiRegion", A2)
	# What each region's story places itself is the bots' matter; from Taipei, the rest must point along a road.
	var lost := []
	var keys := 0
	for id in mm.definitions:
		var def : MissionDefinition = mm.definition(id)
		if !(String(id).begins_with("a3_") or String(id).begins_with("a4_")):
			continue
		for o in def.objectives:
			var k : StringName = o.marker_key()
			if k == &"" or k == &"a4_victor":   # he comes to Zhen
				continue
			keys += 1
			if ObjectivePlaces.region_of(k) == &"":
				lost.append("%s/%s (%s)" % [id, o.id, k])
			elif ObjectivePlaces.region_of(k) != &"taipei" and !(ObjectivePlaces.find(get_tree(), k) is TravelExit):
				lost.append("%s/%s: no road from Taipei" % [id, o.id])
	check(keys > 40 and lost.is_empty(), "every objective of Acts 3 and 4 points to its place or the road there (%d; lost: %s)" % [keys, lost])
	var pins := []
	for k in ObjectivePlaces.TAIPEI:
		var n := ObjectivePlaces.find(get_tree(), k)
		if n == null or n.global_position.length() > 1200.0:
			pins.append(k)
	check(pins.is_empty(), "Taipei's own places are all found %s" % [pins])
	check(ObjectivePlaces.next_region(&"tamsui", &"keelung") == &"new_taipei" and ObjectivePlaces.next_region(&"new_taipei", &"keelung") == &"taipei"
		and ObjectivePlaces.next_region(&"taipei", &"keelung") == &"keelung" and ObjectivePlaces.next_region(&"taipei", &"tamsui") == &"new_taipei"
		and ObjectivePlaces.next_region(&"songshan", &"tamsui") == &"taipei", "the way from one region to another goes by the right road")
	# Two missions at once: the journal's choice is the one on the screen, and a save keeps it.
	mm.start(&"a3_trade")
	mm.start(&"a3_roads")
	var j : JournalPanel = null
	for n in get_tree().root.find_children("*", "JournalPanel", true, false):
		j = n
	j.open()
	var row := -1
	for i in j._ids.size():
		if j._ids[i][1] == &"a3_trade":
			row = i
	check(mm.tracked == &"a3_roads" and row >= 0, "the journal lists the missions under way")
	j._list.select(row)
	j._list.item_selected.emit(row)
	check(mm.tracked == &"a3_trade" and j._text.text.contains("Sister Hsu"), "the one chosen is the one on the screen")
	j.close()
	mm.apply_save_data(mm.get_save_data())
	check(mm.tracked == &"a3_trade", "and still is after a save and a load")
	mm.reset()
	# After Act 2 the journal says where to go.
	var d2 : Act2Director = get_tree().get_first_node_in_group(&"act2_director")
	d2.evaluate()
	check(await wait_until(func(): return mm.is_active(&"a3_crossing"), 10.0), "Act 2 over: the journal names the bridge to New Taipei")
	check(ObjectivePlaces.find(get_tree(), &"a3_gate") is TravelExit, "and its marker is the road west")


func _new_taipei() -> void:
	await _go("res://game/world/regions/new_taipei/new_taipei_landing.tscn", "NewTaipeiLanding", A2 + A3 + ["a3_truck_ready", "a3_truck_started", "a3_industrial_done"])
	var d3 : Act3Director = get_tree().get_first_node_in_group(&"act3_director")
	d3.evaluate()
	await seconds(2.0)
	check(mm.is_completed(&"a3_crossing") or mm.get_flag("a3_crossed", false), "the river is crossed")
	check(d3.pump != null and is_instance_valid(d3.pump), "the depot's diesel is there after the truck is mended (Captain Chen needs it)")
	check(await wait_until(func(): return mm.is_active(&"a3_roads"), 10.0), "the truck runs: the journal names Tamsui and Keelung")
	# The key that opens the door is still down as he sits.
	var truck : DrivableCar = d3.truck
	var p := find_player()
	p.global_position = truck.global_position + truck.global_transform.basis.x * 2.2 + Vector3(0, 0.6, 0)
	await seconds(0.5)
	await get_tree().process_frame
	Input.action_press(&"interact")
	truck.interact(p.player_interaction_component)
	await frames(10)
	check(truck.is_driving(), "the key press that gets into the truck does not get out again")
	Input.action_release(&"interact")
	await frames(4)
	await get_tree().process_frame
	Input.action_press(&"interact")
	await frames(6)
	Input.action_release(&"interact")
	check(!truck.is_driving(), "the next one does")
	# The road north wants a vehicle.
	var x : TravelExit = get_tree().current_scene.find_child("ExitTamsui", true, false)
	Travel.last_refusal = ""
	p.global_position = x.global_position + Vector3(2.0, -0.6, 0)
	await seconds(1.0)
	check(Travel.last_refusal.contains("on foot") and Travel.current == null, "on foot the road to Tamsui is refused")
	truck.global_position = x.global_position + Vector3(0, -0.6, 0)
	PhysicsServer3D.body_set_state(truck.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, truck.global_transform)
	truck.fuel = 60.0
	await seconds(0.3)
	truck.enter(p)
	check(await wait_until(func(): return Travel.current != null, 5.0), "getting into a car parked right there, it is offered")
	if DialogueBox.current(get_tree()):
		DialogueBox.current(get_tree()).dialogue.end()
	await seconds(0.5)


func _keelung() -> void:
	await _go("res://game/world/regions/keelung/keelung_region.tscn", "KeelungRegion", A2 + A3 + ["a3_road_done", "a3_road_seen", "a3_ho_met", "a3_ho_pass", "a3_berth_seen",
		"a3_authority_done", "a3_fei_met", "a3_victor_met"])
	find_player().global_position = Act3Keelung.VICTOR_SPOT + Vector3(12.0, 1.0, 20.0)
	var k : Act3Keelung = get_tree().get_first_node_in_group(&"act3_keelung")
	k.evaluate()
	await seconds(1.5)
	check(k.escort.size() == 3 and k.victor == null, "loaded after Victor went aboard: his %d men are still there" % k.escort.size())
	check(!mm.get_flag("a3_victor_escaped", false) and k.escort.all(func(g): return !g.hold_fire), "and after Zhen: a load does not win the fight")
	# The last night, once begun, goes on.
	var ln := get_node(^"/root/LastNight")
	var routes := get_node(^"/root/Routes")
	for g in k.escort:
		g.queue_free()
	mm.set_flag("a3_done", true)
	mm.set_flag("a4_way_out", true)
	mm.set_flag("a4_last_night_started", true)
	mm.set_flag("penglai_dead_ln_ko", true)
	routes.committed = &"ship"   # its papers not had: not ready
	TimeSkip.skip(get_tree(), TimeSkip.hours_until(k._clock(), 22.0))
	find_player().global_position = Vector3(0.0, 1.0, -22.0)
	await seconds(1.0)
	check(!routes.is_ready(&"ship"), "(the ship's needs are not met)")
	check(await wait_until(func(): return ln.state == "victor", 20.0), "Ko dead and Victor not yet: he comes, whatever has been lost since [%s]" % ln.state)
	routes.reset()
