extends "res://tools/qa/test_case.gd"
## WP-118 stage 2 (D-163): fast travel between the safehouse and claimed outposts; the shared locker.
## - Before any claim: the safehouse's route map (its whiteboard) has nothing to offer; the outposts' maps and
##   lockers are hidden.
## - Both stores claimed: the safehouse offers both; an outpost offers the safehouse and the other.
## - Travel: Zhen arrives in front of the counter, facing it; the clock moves by the distance (at least a quarter
##   of an hour); at night infected on the way can hurt (never below 10).
## - The locker shares the safehouse storage chest's contents, also after a save and a load; it stands free in
##   the back room.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_outpost_travel"

var xs : XinyiSouth


func _chest() -> LootContainer:
	for c in get_tree().get_nodes_in_group(&"player_storage"):
		if (c as LootContainer).get_container_id() == "safehouse/storage":
			return c
	return null


func _choose(map: Node3D, label_part: String) -> bool:
	OutpostTravel.offer(map)
	await frames(3)
	var b := DialogueBox.current(get_tree())
	if b == null:
		return false
	var texts := b.choice_texts()
	for i in texts.size():
		if String(texts[i]).contains(label_part):
			b.dialogue.choose(i)
			await wait_until(func(): return !OutpostTravel.last.is_empty() and OutpostTravel.last.get("_seen", false) == false and get_tree().root.get_node_or_null(^"OutpostTravel") == null, 12.0)
			return true
	b.dialogue.end()
	return false


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	StorySequence.fast = true
	EFTSave.autosave_on_region_change = false
	OutpostTravel.force_event = "quiet"
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(TAIPEI)
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	var mm := get_node("/root/MissionManager")
	var p := StoryKit.player(get_tree()) as Node3D
	var pic = p.get("player_interaction_component")
	xs = region.find_child("XinyiSouth", true, false) as XinyiSouth
	var fw := xs.store.get_node("Outpost") as StoreOutpost
	var sg := xs.store_7go.get_node("Outpost") as StoreOutpost
	var home := get_tree().get_nodes_in_group(&"route_map").filter(func(m): return OutpostTravel._here(get_tree(), m) == "safehouse")[0] as RouteMap
	home._sync()
	check(home.interaction_text == "" and !fw.map.visible and !fw.locker.visible and !fw.locker.is_in_group("interactable"),
		"before any claim: the safehouse's route map offers nothing; the outposts' maps and lockers are hidden")

	# Claim both.
	mm.set_flag(StorePower.GRID_FLAG, true)
	for st in [xs.store, xs.store_7go]:
		(st.get_node("Power") as StorePower).refresh()
	await frames(3)
	fw.interact(pic)
	sg.interact(pic)
	home._sync()
	fw.map._sync()
	var from_home := OutpostTravel.destinations(get_tree(), home).map(func(d): return d.id)
	var from_fw := OutpostTravel.destinations(get_tree(), fw.map).map(func(d): return d.id)
	check(fw.is_claimed() and sg.is_claimed() and home.interaction_text == "Travel (outposts, safehouse)" and fw.map.visible and fw.map.interaction_text != ""
			and from_home == ["outpost_famiway_xinyi_south", "outpost_7go_xinyi_rd"] and from_fw == ["safehouse", "outpost_7go_xinyi_rd"],
		"both claimed: the safehouse offers %s; the FamiWay offers %s" % [from_home, from_fw])

	# Travel from the safehouse to the FamiWay.
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set_time_of_day(10.0)
	var h0 := float(env.time_of_day)
	var expect := OutpostTravel.hours_to(p.global_position, fw.arrival())
	OutpostTravel.last = {}
	var went := await _choose(home, "FamiWay")
	await frames(10)
	var facing := (-p.global_transform.basis.z).dot((xs.store.global_transform.basis * Vector3(1, 0, 0)).normalized())
	check(went and OutpostTravel.last.get("to", "") == "outpost_famiway_xinyi_south" and p.global_position.distance_to(fw.arrival()) < 1.0 and facing > 0.9
			and absf(float(env.time_of_day) - h0 - expect) < 0.05 and expect >= OutpostTravel.MIN_HOURS,
		"the safehouse to the FamiWay: in front of its counter, facing it; %.2f h passed" % (float(env.time_of_day) - h0))

	# At night, from the FamiWay to the 7GO: infected on the way.
	env.set_time_of_day(23.0)
	OutpostTravel.force_event = "infected"
	var hp_attr := p.get_attribute("health") as CogitoAttribute
	var hp0 := hp_attr.value_current
	OutpostTravel.last = {}
	went = await _choose(fw.map, "7GO")
	await frames(10)
	var lost := hp0 - hp_attr.value_current
	check(went and OutpostTravel.last.get("to", "") == "outpost_7go_xinyi_rd" and p.global_position.distance_to(sg.arrival()) < 1.0 and lost >= 9.9 and lost <= 20.1 and hp_attr.value_current >= 10.0,
		"at night to the 7GO: infected on the way cost %.0f health" % lost)
	OutpostTravel.force_event = "quiet"

	# The shared locker.
	var chest := _chest()
	fw.locker.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"duct_tape", 3))
	var in_chest := StoryKit.count(get_tree(), &"duct_tape")   # the player's own: none
	var shared := chest.inventory_data == fw.locker.inventory_data and chest.inventory_data == sg.locker.inventory_data
	var counts := 0
	for s in chest.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == &"duct_tape":
			counts += s.quantity
	var space := fw.locker.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.0, 0.5, 0.5)
	q.shape = bs
	q.transform = Transform3D(fw.locker.global_transform.basis, fw.locker.global_position + Vector3(0, 0.35, 0))
	q.exclude = [fw.locker.get_rid()]
	var hits := space.intersect_shape(q, 4).map(func(h): return String(h.collider.name))
	check(shared and counts == 3 and in_chest == 0 and fw.locker.visible and fw.locker.is_in_group("interactable") and hits.is_empty(),
		"the lockers share the safehouse chest: 3 duct tape put in the FamiWay's are in the chest; the locker stands free %s" % [hits])

	# Saved and loaded: still shared.
	CogitoSceneManager.save_game(SLOT)
	CogitoSceneManager.load_game(SLOT)
	await frames(60)
	xs = get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	fw = xs.store.get_node("Outpost") as StoreOutpost
	chest = _chest()
	var c2 := 0
	for s in fw.locker.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == &"duct_tape":
			c2 += s.quantity
	check(fw.is_claimed() and chest.inventory_data == fw.locker.inventory_data and c2 == 3 and fw.map.visible,
		"saved and loaded: the locker shares the chest again (3 duct tape)")

	OutpostTravel.force_event = ""
	StorySequence.fast = false
	EFTSave.autosave_on_region_change = true
	CogitoSceneManager.delete_save_slot(SLOT)
