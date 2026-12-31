extends "res://tools/qa/test_case.gd"
## WP-049: getting up Taipei 101 in story mode. Lifts are dead until the B2 building generator is fuelled
## and started; the sky-lobby shuttles and the observatory lifts need keycards; the fire-stair doors climb
## or descend one storey, and debris blocks the stairwell above 33F. The power state survives a save and
## load.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_t101_access_%d" % OS.get_process_id()

var p : EFTPlayer
var pic : Node
var access : T101Access
var streamer : T101FloorStreamer
var hints := []


func _give(id: StringName, n := 1) -> void:
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, n))


func _count(id: StringName) -> int:
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func _stair_button(key: String, up: bool) -> T101Button:
	streamer.load_now([key])
	var root : Node = streamer.loaded[key]
	for b in root.find_children("Button_*", "T101Button", true, false):
		var t : String = (b as T101Button)._component.interaction_text
		if t.begins_with("Fire stairs: " + ("up" if up else "down")):
			return b
	return null


func _floor_of_player() -> int:
	return T101Spec.floor_at_height(p.global_position.y - 0.6)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	pic = p.player_interaction_component
	pic.hint_prompt.connect(func(_i, t): hints.append(t))
	access = T101Access.find(get_tree())
	streamer = get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	check(access != null and T101Elevators.access_gate.is_valid() and !access.power, "story mode: Taipei 101 access rules are on and the building has no power")

	# No power: lifts refuse, say where the generator is, and "Restore the Power" becomes a tracked mission.
	var l1 := T101Elevators.get_lift("L1")
	hints.clear()
	var went := l1.player_request(1)
	check(!went and l1.queue.is_empty() and hints.any(func(h): return "no power" in h and "B2" in h), "without power the lift refuses a call and says where the generator is")
	check(MissionManager.is_active(&"t101_power") and MissionManager.tracked == &"t101_power",
		"the first dead lift starts the tracked mission \"Restore the Power\" (marker on the B2 generator)")

	# Generator: needs a fuel can, then powers the lifts.
	access.generator_interact(pic)
	var still_off := !access.power
	_give(&"fuel_can")
	hints.clear()
	access.generator_interact(pic)
	check(still_off and access.power and _count(&"fuel_can") == 0 and access.generator.global_position.y < T101Spec.elevation(-1),
		"the B2 generator is dry without fuel; with a fuel can it starts (can used) and the building has power")
	check(l1.player_request(33) and MissionManager.is_completed(&"t101_power"), "with power the low-zone lift takes a call; the power mission is complete")

	# Keycards.
	var s1 := T101Elevators.get_lift("S1")
	var o1 := T101Elevators.get_lift("O1")
	hints.clear()
	var s_no := s1.player_request(1)
	var o_no := o1.player_request(5)
	var said := hints.any(func(h): return "Sky Lobby keycard" in h) and hints.any(func(h): return "Observatory keycard" in h)
	_give(&"keycard_skylobby")
	var s_yes := s1.player_request(1)
	var o_still := o1.player_request(5)
	_give(&"keycard_observatory")
	var o_yes := o1.player_request(5)
	check(!s_no and !o_no and said and s_yes and !o_still and o_yes,
		"the sky-lobby shuttle needs the Sky Lobby keycard and the observatory lift the Observatory keycard; with them they go")

	# Fire stairs (WP-138: only the story storeys are playable; the doors to the others are welded shut).
	p.set_physics_process(false)
	var up2 := _stair_button("T:2", true)
	check(up2 != null and ItemDatabase.get_item(&"keycard_skylobby") != null, "2F has a fire-stair door going up (%s)" % (up2._component.interaction_text if up2 else "none"))
	if up2 == null:
		return
	up2.press(pic)
	await frames(3)
	var at3 := _floor_of_player()
	var down3 := _stair_button("T:3", false)
	down3.press(pic)
	await frames(3)
	var at2 := _floor_of_player()
	var up33 := _stair_button("T:33", true)
	p.global_position = Vector3(up33.global_position.x, T101Spec.elevation(33) + 1.0, up33.global_position.z) + (up33.global_transform.basis.z) * 0.8
	hints.clear()
	up33.press(pic)
	await frames(3)
	var blocked := _floor_of_player() == 33 and hints.any(func(h): return "33F" in h)
	var up35 := _stair_button("T:35", true)
	p.global_position = Vector3(up35.global_position.x, T101Spec.elevation(35) + 1.0, up35.global_position.z) + (up35.global_transform.basis.z) * 0.8
	hints.clear()
	up35.press(pic)
	await frames(3)
	var sealed := _floor_of_player() == 35 and hints.any(func(h): return "36F" in h) and !streamer.is_loaded("T:36")
	check(at3 == 3 and streamer.is_loaded("T:3") and at2 == 2 and blocked and sealed,
		"the fire stairs take the player from 2F up to 3F and back down; above 33F debris blocks them; the door to sealed 36F is welded shut")
	p.set_physics_process(true)

	# Save / load.
	place_player(p, Vector3(-40.0, 1.2, 140.0), Vector3(-40.0, 1.2, 130.0))
	await frames(5)
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	access.set_power(false)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func():
		var a := T101Access.find(get_tree())
		return a != null and a != access and a.power, 40.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(5)
	var a2 := T101Access.find(get_tree())
	check(a2 != null and a2.power and T101Elevators.access_gate.is_valid(), "the building's power is restored on load")
	CogitoSceneManager.delete_save_slot(SLOT)
	Damageable.god_mode = false
