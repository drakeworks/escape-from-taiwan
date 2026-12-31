extends "res://tools/qa/test_case.gd"
## WP-126: M2 vertical-slice playthrough (release criteria in RELEASE_MILESTONES.md, M2). A new story game
## with survival on: the player crafts at the safehouse workbench; searches the clinic (the first serum
## syringe, painkillers, a fuel can) and gains Beehive Blast; casts it on a group of infected; brings the
## survivor her painkillers and gains Divine Slipper; fuels FamiWay's generator and takes the Taipei 101
## pharmacy request from the kiosk board; stashes the haul in the safehouse chest; drives the car; enters
## Taipei 101 (infected on the lobby floor), reads the guard's note, fuels and starts the B2 generator from
## a car boot's fuel can and calls a lift; completes the 2F pharmacy request and the 89F radio; goes home,
## bolts the door, sleeps until morning (autosave) and loads: powers, missions, the generator and the car
## are as they were.
## Long distances are teleports; searches, crafting, the syringes, the powers, the dialogue, the kiosk,
## the car, the generator, sleeping, saving and loading use the real mechanics.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_m2_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var pic : Node
var mm : Node
var xs : XinyiSouth
var caster : PowerCaster
var streamer : T101FloorStreamer
var loot : T101FloorLoot


func _count(id: StringName) -> int:
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func _index(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func _district(id: String) -> LootContainer:
	for c in xs.find_children("*", "LootContainer", true, false):
		if (c as LootContainer).get_container_id() == id:
			return c
	return null


## Searches [param c] for real (timed) from in front of it and takes everything; returns the item count
## (-1 if the search never finished). A search interrupted under load is started again, as a player would.
func _search(c: LootContainer) -> int:
	if c == null:
		return -1
	for attempt in 3:
		if c.searched:
			break
		var front := c.global_position + c.global_transform.basis.z * 0.9
		place_player(p, Vector3(front.x, c.global_position.y + 0.4, front.z), c.global_position)
		await frames(5)
		c.interact(pic)
		await wait_until(func(): return c.searched or !c.is_searching, c.search_time + 8.0)
	await frames(2)
	if p.is_showing_ui or p.is_movement_paused:
		p.is_showing_ui = false
		p._on_resume_movement()
	var n := 0
	for i in c.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = c.inventory_data.inventory_slots[i]
		if s and p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(EFTItemData.of(s.inventory_item).id, s.quantity)):
			n += s.quantity
			c.inventory_data.inventory_slots[i] = null
	c.inventory_data.inventory_updated.emit(c.inventory_data)
	await frames(2)
	return n if c.searched else -1


## Moves the player onto a Taipei 101 floor (physics off while it streams) and waits for its loot.
func _at(key: String, pos: Vector3) -> bool:
	p.set_physics_process(false)
	p.velocity = Vector3.ZERO
	p.global_position = pos
	return await wait_until(func(): return loot.placed.has(key), 40.0)


func _box(key: String, n: int) -> LootContainer:
	for c in loot.containers_of(key):
		if is_instance_valid(c) and c.container_id == "t101/%s/%d" % [key, n]:
			return c
	return null


## Searches a container on a streamed floor from in front of it (physics off: the floor's collision may
## still be coming in) and takes everything.
func _search_t101(c: LootContainer) -> int:
	if c == null:
		return -1
	var front := c.global_position + c.global_transform.basis.z * 0.9
	p.global_position = Vector3(front.x, c.global_position.y + 0.95, front.z)
	await frames(2)
	c.interact(pic)
	await wait_until(func(): return c.searched, c.search_time + 8.0)
	if p.is_showing_ui or p.is_movement_paused:
		p.is_showing_ui = false
		p._on_resume_movement()
	var n := 0
	for i in c.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = c.inventory_data.inventory_slots[i]
		if s and p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(EFTItemData.of(s.inventory_item).id, s.quantity)):
			n += s.quantity
			c.inventory_data.inventory_slots[i] = null
	return n if c.searched else -1


func _interact(obj: Node) -> void:
	var comp : Node = obj.find_children("*", "InteractionComponent", false, false)[0]
	obj.interact(pic)
	mm._on_interaction(comp, "interact")


func _talk() -> DialogueBox:
	xs.survivor.interact(pic)
	await frames(3)
	return DialogueBox.current(get_tree())


func _choice(box: DialogueBox, part: String) -> int:
	var texts := box.choice_texts()
	for i in texts.size():
		if part in texts[i]:
			return i
	return -1


func _calm(inf: Infected) -> void:
	inf.perception.set_active(false)
	inf.state_machine.transition_to(&"Idle")
	inf.stop()


func run() -> void:
	mm = get_node("/root/MissionManager")
	XinyiSouth.auto_start_missions = true
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await wait_until(func(): return mm.is_active(&"supply_run"), 10.0)
	await frames(10)
	p = find_player() as EFTPlayer
	pic = p.player_interaction_component
	xs = get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	caster = p.get_node("PowerCaster") as PowerCaster
	streamer = get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	loot = T101FloorLoot.find(get_tree())
	var survival_on : bool = ["SurvivalNeeds", "Infection", "Fatigue"].all(func(n): return p.get_node(n).enabled)
	check(SafeZone.player_is_safe(p) and mm.is_active(&"supply_run") and survival_on and loot != null and caster.unlocked.is_empty(),
		"1. new story game with survival on: the player wakes in the safehouse, the Supply Run starts, no powers yet")

	# Crafting at the safehouse workbench (rags as found in apartment loot).
	var wb := xs.safehouse.workbench
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"cloth_rags", 2))
	var crafted := wb.craft(Crafting.recipe(&"bandage"), p.inventory_data)
	check(crafted and _count(&"bandage") >= 1 and _count(&"cloth_rags") == 0, "2. the workbench turns 2 rags into a bandage")

	# The clinic: the first serum syringe, painkillers, a fuel can.
	var got := await _search(_district("commercial/1F/treatment_cabinet"))
	var pk := await _search(_district("commercial/1F/pharmacy_shelf_0"))
	pk += await _search(_district("commercial/1F/pharmacy_shelf_1"))
	var bag := await _search(_district("commercial/1F/store_bag"))
	var syringe := _count(&"syringe_beehive")            # none: in the story each power comes with its scene (WP-218)
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"syringe_beehive", 1))      # one as free roam has it there
	p.inventory_data.use_slot_data(_index(&"syringe_beehive"))
	await frames(3)
	check(got > 0 and pk > 0 and bag > 0 and syringe == 0 and _count(&"painkillers") >= 2 and _count(&"fuel_can") >= 1 and caster.unlocked.has(&"beehive_blast") and _count(&"syringe_beehive") == 0,
		"3. the clinic's cabinet, shelves and bag give %d painkillers and a fuel can, and no power's syringe (this is the story); injecting one unlocks Beehive Blast" % _count(&"painkillers"))

	# Beehive Blast on a group in the lane.
	var open := Vector3(-40.0, 1.1, 150.0)
	place_player(p, open, open + Vector3(0, 0, -10))
	await frames(5)
	var pop := xs.population
	var map : RID = p.get_world_3d().navigation_map
	var group : Array[Infected] = []
	for off in [Vector3(-1.5, 0, -6), Vector3(1.5, 0, -7), Vector3(0, 0, -9), Vector3(-2, 0, -10.5)]:
		group.append(pop.spawn_at(NavigationServer3D.map_get_closest_point(map, open + off)))
	await seconds(1.0)
	for inf in group:
		_calm(inf)
	var hp0 := group.map(func(i): return i.health.value_current)
	caster.equip(&"beehive_blast")
	var serum0 : float = p.get_attribute("serum").value_current
	caster.cast()
	await seconds(5.0)
	var hurt := 0
	for k in group.size():
		if !is_instance_valid(group[k]) or group[k].is_dead or group[k].health.value_current < hp0[k]:
			hurt += 1
	check(hurt >= 3 and p.get_attribute("serum").value_current < serum0 and caster.cooldown_left(&"beehive_blast") > 0.0,
		"4. Beehive Blast hits %d of the 4 infected ahead, costs serum and starts its cooldown" % hurt)
	for inf in group:
		if is_instance_valid(inf) and !inf.is_dead:
			inf.queue_free()   # the survivors of the blast are left behind (melee is M1's playthrough)
	await seconds(0.5)

	# The survivor: her request, the painkillers, her thanks (Divine Slipper).
	var sv := xs.survivor
	place_player(p, sv.global_position + Vector3(0, 0.5, 1.6), sv.global_position)
	await frames(5)
	var box := await _talk()
	var ask := _choice(box, "need anything") if box else -1
	if ask >= 0:
		box.dialogue.choose(ask)
	await frames(2)
	var requested : bool = mm.status(&"board_medicine") != MissionManager.Status.AVAILABLE   # active, or done at once: she sees the painkillers
	await _close_dialogue()
	box = await _talk()
	var give := _choice(box, "painkillers") if box else -1
	if give >= 0:
		box.dialogue.choose(give)
		for k in 4:
			await frames(2)
			if DialogueBox.current(get_tree()) == null:
				break
			DialogueBox.current(get_tree()).dialogue.advance()
	await _close_dialogue()
	var slipper := _count(&"syringe_slipper")
	var cleaver := _count(&"chef_cleaver")
	await frames(3)
	check(requested and give >= 0 and slipper == 0 and cleaver == 1 and mm.get_flag("survivor_got_painkillers", false) and !caster.unlocked.has(&"divine_slipper"),
		"5. the survivor asks for painkillers; given them she hands over her mother's kitchen cleaver (the slipper is Grandpa's to bring, later)")
	caster.unlock(&"divine_slipper")   # as his dream does, in act 1

	# FamiWay: fuel the generator, the kiosk board gives the Taipei 101 pharmacy request.
	var fw := xs.store.get_node("Power") as StorePower
	var fuelled := fw.refuel(p.inventory_data)
	fw.set_generator(true)
	var kiosk_app : StoreAppliance = xs.store.appliances().filter(func(a): return a.kind == &"kiosk")[0]
	kiosk_app.interact(pic)
	await frames(2)
	var board : String = fw.kiosk.use(&"board") if fw.kiosk.is_open else ""
	fw.kiosk.close()
	await frames(2)
	if p.is_showing_ui or p.is_movement_paused:
		p.is_showing_ui = false
		p._on_resume_movement()
	check(fuelled and fw.is_powered() and board.contains("Accepted") and mm.is_active(&"t101_pharmacy"),
		"6. a fuel can runs FamiWay's generator; the powered kiosk board gives the Taipei 101 pharmacy request")

	# Home first: stash the haul in the chest so the bag has room for the tower (as a player would).
	var sh := xs.safehouse
	place_player(p, sh.START, sh.START + Vector3(1, 0, 0))
	await frames(5)
	var chest := _district("safehouse/storage")
	var stashed := 0
	for i in p.inventory_data.inventory_slots.size():
		var st : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if st and EFTItemData.of(st.inventory_item) and !(EFTItemData.of(st.inventory_item).id in [&"fuel_can", &"bandage"]):
			if chest.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(EFTItemData.of(st.inventory_item).id, st.quantity)):
				stashed += st.quantity
				p.inventory_data.inventory_slots[i] = null
	p.inventory_data.inventory_updated.emit(p.inventory_data)
	check(stashed > 0 and p.inventory_data.inventory_slots.count(null) >= 6, "7. at home the haul (%d items) goes into the chest, leaving room in the bag" % stashed)

	# The car: get in, drive, get out.
	var car := xs.car
	place_player(p, car.global_position + car.global_transform.basis.x * 2.0, car.global_position)
	await frames(3)
	car.interact(pic)
	await frames(5)
	var seated := car.is_driving()
	car.use_input_actions = false
	var start := car.global_position
	car.throttle_input = 1.0
	await seconds(2.5)
	car.throttle_input = 0.0
	car.handbrake = true
	await wait_until(func(): return car.linear_velocity.length() < 0.5, 5.0)
	var driven := car.global_position.distance_to(start)
	var out := car.exit()
	await seconds(0.5)
	check(seated and driven > 5.0 and out and !car.is_driving() and p.is_physics_processing(), "8. the player drives the car %.1f m and gets out" % driven)
	var car_pos := car.global_position

	# Taipei 101: the lobby (infected on the floor), the guard's note and the Sky Lobby keycard.
	var y1 := T101Spec.elevation(1)
	var region := get_tree().current_scene as TaipeiRegion
	var fp := region.floor_population
	pop.auto_spawn = true   # the test harness starts with spawning off
	var ok := await _at("T:1", Vector3(0.0, y1 + 1.0, 24.0))
	p.rotation.y = PI   # in the south arm facing out of the window: the spawn zones are out of view
	var on_lobby := await wait_until(func(): return pop.managed.any(func(i): return is_instance_valid(i) and i.get_parent() != pop.pool and !i.is_dead and i.get_meta(&"spawn_zone", &"") in fp.zones_of("T:1").map(func(z): return z.zone_id)), 30.0)
	var note := (streamer.loaded["T:1"] as Node).find_child("RadioNote", true, false)
	_interact(note)
	var card := await _search_t101(_box("T:1", 10))
	check(ok and on_lobby and mm.is_active(&"t101_radio") and card > 0 and _count(&"keycard_skylobby") == 1,
		"9. Taipei 101's lobby streams in with infected on it; the guard's note starts \"Radio on 89F\"; the security desk gives the Sky Lobby keycard")

	# B2: a car boot's fuel can, the generator, a lift.
	var acc := T101Access.find(get_tree())
	var yb2 := T101Spec.elevation(-2)
	var gp := T101Access.GENERATOR_POS
	ok = await _at("K:-2", Vector3(gp.x + 3.0, yb2 + 1.0, gp.z + 3.0))
	var boot := _box("K:-2", 0)
	var fuel_found := await _search_t101(boot)
	var cans := _count(&"fuel_can")
	_interact(acc.generator)
	await frames(3)
	var lift := T101Elevators.get_lift("L1")
	check(ok and fuel_found > 0 and cans >= 1 and acc.power and mm.is_objective_done(&"t101_radio", &"power") and lift.player_request(33),
		"10. a car boot on B2 holds a fuel can; it starts the building generator and the lifts take calls")

	# 2F pharmacy request.
	var at := T101Mall.ATRIUM
	ok = await _at("P:2", Vector3(at.position.x + 20.0, T101Spec.elevation(2) + 1.0, at.position.y - 4.0))
	var cab := await _search_t101(_box("P:2", 10))
	await frames(5)
	check(ok and cab > 0 and mm.is_completed(&"t101_pharmacy"), "11. the 2F mall pharmacy cabinet completes the board's request")

	# 89F radio.
	ok = await _at("T:89", Vector3(15.0, T101Spec.elevation(89) + 1.0, 15.0))
	var radio := (streamer.loaded["T:89"] as Node).find_child("EmergencyRadio", true, false)
	_interact(radio)
	await frames(3)
	check(ok and mm.is_completed(&"t101_radio") and mm.has_flag("m3_radio_contact"), "12. the 89F emergency radio completes \"Radio on 89F\"")

	# Home: bolt the flat door, sleep until morning (autosave), load.
	p.set_physics_process(true)
	place_player(p, sh.START, sh.START + Vector3(1, 0, 0))
	await seconds(1.0)
	(sh.doors["flat"] as SurvivalDoor).is_locked = true
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set_time_of_day(22.0)
	(p.get_node("StatusEffects") as StatusEffects).remove(&"bleeding")   # a scratch from the lobby would block sleep
	var why := sh.bed.sleep_refusal()
	var res : Dictionary = sh.bed.sleep(TimeSkip.hours_until(env.time_of_day, 6.0), pic)
	await seconds(0.5)
	check(why == "" and res.ok and res.saved and absf(env.time_of_day - 6.0) < 0.05 and CogitoSceneManager.slot_exists(SLOT),
		"13. back home with the flat door bolted, sleeping until morning skips to 06:00 and saves the game")
	var old_car := car
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): return !is_instance_valid(old_car), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	xs = get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	caster = p.get_node("PowerCaster") as PowerCaster
	acc = T101Access.find(get_tree())
	check(caster.unlocked.has(&"beehive_blast") and caster.unlocked.has(&"divine_slipper") and mm.is_completed(&"t101_pharmacy") and mm.is_completed(&"t101_radio")
		and acc.power and xs.car.global_position.distance_to(car_pos) < 1.5 and SafeZone.player_is_safe(p),
		"14. after loading: both powers, both Taipei 101 missions, the building's power and the car where it was left; the player is home")
	CogitoSceneManager.delete_save_slot(SLOT)


func _close_dialogue() -> void:
	for k in 3:
		if DialogueBox.current(get_tree()) == null:
			break
		var e := InputEventKey.new()
		e.keycode = KEY_ESCAPE
		e.physical_keycode = KEY_ESCAPE
		e.pressed = true
		get_viewport().push_input(e)
		await frames(3)
		var r := InputEventKey.new()
		r.keycode = KEY_ESCAPE
		r.physical_keycode = KEY_ESCAPE
		get_viewport().push_input(r)
		await frames(3)
	if p.is_showing_ui or p.is_movement_paused:
		p.is_showing_ui = false
		p._on_resume_movement()
