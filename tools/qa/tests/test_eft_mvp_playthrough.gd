extends "res://tools/qa/test_case.gd"
## WP-043: MVP playthrough (release criteria 1, 3-11). A new story game in the safehouse starts the Supply
## Run; the player walks Lane A, opens a door, draws the bat, searches FamiWay fridges (timed searches),
## is detected, chased and hit by an infected and kills it with the bat, searches the clinic, bandages up,
## returns to the safehouse (mission complete), stores supplies in the chest, saves at the bed and loads.
## Long distances are teleports; searches, fights, doors, saving and loading use the real mechanics.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_mvp_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var pic : Node
var mm : Node
var xs : XinyiSouth
var cam : Camera3D


func _containers() -> Dictionary:
	var by := {}
	for c in xs.find_children("*", "LootContainer", true, false):
		by[(c as LootContainer).get_container_id()] = c
	return by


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


## Stands in front of a container (on the walkable floor), searches it for real (timed) and takes
## everything. A search interrupted (the player nudged away under load) is started again, as a player would.
func _search(id: String) -> int:
	var c : LootContainer = _containers()[id]
	var map : RID = p.get_world_3d().navigation_map
	for attempt in 3:
		if c.searched:
			break
		var front := c.global_position + c.global_transform.basis.z * 0.9
		var stand := NavigationServer3D.map_get_closest_point(map, Vector3(front.x, c.global_position.y - 0.6, front.z))
		if Vector2(stand.x - front.x, stand.z - front.z).length() > 1.5:
			stand = Vector3(front.x, c.global_position.y - 0.9, front.z)   # off the infected navmesh: stand in front
		place_player(p, stand + Vector3(0, 0.95, 0), c.global_position)
		await frames(5)
		c.interact(pic)
		await wait_until(func(): return c.searched or !c.is_searching, c.search_time + 8.0)
	await frames(2)
	if p.is_showing_ui or p.is_movement_paused:
		# The container screen opened; close it the way the screen does (taking is done below, as the UI would).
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


func _face(target: Vector3) -> void:
	var pos := p.global_position
	place_player(p, pos, Vector3(target.x, pos.y, target.z))
	await frames(2)
	var eye := cam.global_position
	(p.get_node("Neck/Head") as Node3D).rotation.x = atan2(target.y - eye.y, Vector2(target.x - eye.x, target.z - eye.z).length())
	await frames(2)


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
	cam = p.get_node("Neck/Head/Eyes/Camera") as Camera3D
	xs = get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	check(SafeZone.player_is_safe(p) and mm.is_active(&"supply_run"), "1. new story game: the player wakes in the safehouse and the Supply Run starts")

	# Walk Lane A (real movement input).
	var lane := Vector3(-40.0, 1.2, 150.0)
	place_player(p, lane, lane + Vector3(0, 0, -10))
	await seconds(0.5)
	var z0 := p.global_position.z
	press("forward")
	await seconds(1.5)
	release("forward")
	await frames(3)
	var walked := z0 - p.global_position.z
	check(walked > 3.0 and absf(p.global_position.x - lane.x) < 0.5 and p.is_on_floor(), "2. walking north on Lane A moves the player %.1f m in 1.5 s, on the ground" % walked)

	# The camera does not clip into walls: walk into the FamiWay building wall and the safehouse corner.
	var clips := []
	for spot in [[Vector3(-41.5, 1.2, 125.0), Vector3(-50.0, 1.2, 125.0)], [Vector3(-36.5, 1.2, 158.0), Vector3(-30.0, 1.2, 163.0)]]:
		place_player(p, spot[0], spot[1])
		await frames(3)
		press("forward")
		await seconds(1.2)
		release("forward")
		await frames(3)
		var sq := PhysicsShapeQueryParameters3D.new()
		var sph := SphereShape3D.new()
		sph.radius = cam.near * 2.0
		sq.shape = sph
		sq.transform = Transform3D(Basis(), cam.global_position)
		sq.collision_mask = 1
		sq.exclude = [p.get_rid()]
		var hits := p.get_world_3d().direct_space_state.intersect_shape(sq, 4)
		if !hits.is_empty():
			clips.append(spot[0])
	check(clips.is_empty(), "2b. pressed against walls, the camera (near plane %.2f m) stays out of the geometry %s" % [cam.near, clips])

	# A door.
	var door : Node = xs.safehouse.doors["street"]
	door.interact(pic)
	await seconds(1.0)
	var opened : bool = door.is_open
	door.interact(pic)
	check(opened, "3. the safehouse street door opens by interaction")

	# Draw the bat.
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"baseball_bat", 1))
	p.inventory_data.use_slot_data(_index(&"baseball_bat"))
	await seconds(1.0)
	var melee := p.get_node("Neck/Head/Wieldables/Melee") as MeleeWieldable
	check(p.equipment.data.get_item(&"melee") != null and pic.equipped_wieldable_node == melee, "4. the bat is equipped and drawn")

	# FamiWay: timed searches complete the first two steps.
	# The loot plan guarantees one water in each of two drinks fridges and two meals in the first fresh
	# fridge (D-053); anything more depends on the save's loot rolls.
	var got := await _search("famiway_xinyi_south/drinks/0")
	got += await _search("famiway_xinyi_south/drinks/2")
	got += await _search("famiway_xinyi_south/fresh/3")
	check(got > 0 and mm.is_objective_done(&"supply_run", &"drinks") and mm.is_objective_done(&"supply_run", &"meals"), "5. searching the FamiWay fridges with guaranteed supplies (%d items) finds the drinks and meals (drinks %d/2, meals %d/2; carrying water %d, food %d; current %s)" % [got, mm.progress(&"supply_run", &"drinks"), mm.progress(&"supply_run", &"meals"), mm.count_category(&"water"), mm.count_category(&"food"), mm.current_objective(&"supply_run").id if mm.current_objective(&"supply_run") else &"-"])

	# Fight: an infected sees the player, chases, attacks, and dies to the bat.
	var pop := xs.population
	var map : RID = p.get_world_3d().navigation_map
	var here := Vector3(-40.0, 1.2, 128.0)
	place_player(p, here, here + Vector3(0, 0, -10))
	await frames(3)
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, here + Vector3(0, -1.0, -9.0)))
	var attacked := []
	inf.attack_landed.connect(func(t, info): attacked.append(info))
	await seconds(1.0)
	# Walk at it (footsteps are noise; it faces away at first) until it notices and lands a hit.
	var t0 := Time.get_ticks_msec()
	var noticed_at := -1.0
	(p.get_node("Neck/Head") as Node3D).rotation.x = 0.0
	var walking := false
	while attacked.is_empty() and Time.get_ticks_msec() - t0 < 20000:
		if noticed_at < 0.0 and inf.perception.state == Perception.Alert.ALERTED:
			noticed_at = (Time.get_ticks_msec() - t0) / 1000.0
		var to := inf.global_position - p.global_position
		to.y = 0.0
		var close := to.length() < 1.8
		if noticed_at < 0.0 and !close:
			p.look_at(p.global_position + to, Vector3.UP)   # steer while walking (keeps the velocity)
			if !walking:
				press("forward")
				walking = true
		elif walking:
			release("forward")
			walking = false
		await frames(2)
	if walking:
		release("forward")
	var was_alerted : bool = inf.perception.state == Perception.Alert.ALERTED
	check(!attacked.is_empty() and was_alerted and noticed_at >= 0.0, "6. walking up to an infected: it notices the player after %.1f s, chases and lands a hit (health %.0f; carry state %d, %.1f kg, walk %.2f m/s)" % [noticed_at, p.get_attribute("health").value_current, p.carry.state, p.carry.current_weight, p.WALKING_SPEED])
	var swings := 0
	while !inf.is_dead and swings < 14:
		var torso := (inf.hit_zones.filter(func(z): return HitZone.of(z).zone == HitZone.TORSO)[0] as Area3D).global_position
		await _face(torso)
		melee.start_swing(false)
		swings += 1
		await wait_until(func(): return melee.state == MeleeWieldable.Mode.IDLE, 2.0)
		await seconds(0.2)
		if p.get_node("StaminaAttribute").value_current < 6.0:
			p.get_node("StaminaAttribute").set_attribute(30, 30)   # the test is about combat, not stamina management
	check(inf.is_dead and swings <= 14, "7. the bat kills it in %d swings" % swings)

	# Clinic, then bandage up.
	got = await _search("commercial/1F/pharmacy_shelf_0")
	got += await _search("commercial/1F/treatment_cabinet")
	var hp0 : float = p.get_attribute("health").value_current
	p.inventory_data.use_slot_data(_index(&"bandage"))
	await frames(2)
	check(mm.is_objective_done(&"supply_run", &"medicine") and p.get_attribute("health").value_current > hp0, "8. the clinic's shelf and cabinet (%d items) complete the medicine step; a bandage heals (%.0f -> %.0f)" % [got, hp0, p.get_attribute("health").value_current])

	# Back to the safehouse.
	place_player(p, xs.safehouse.START, xs.safehouse.START + Vector3(1, 0, 0))
	await wait_until(func(): return mm.is_completed(&"supply_run"), 5.0)
	check(mm.is_completed(&"supply_run") and SafeZone.player_is_safe(p), "9. back in the safehouse the Supply Run is complete")

	# Store supplies in the chest, save at the bed, load.
	var chest : LootContainer = _containers()["safehouse/storage"]
	var water := _count(&"bottled_water")
	var i := _index(&"bottled_water")
	var stored := 0
	if i >= 0:
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		stored = s.quantity
		chest.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"bottled_water", stored))
		p.inventory_data.inventory_slots[i] = null
		p.inventory_data.inventory_updated.emit(p.inventory_data)
	var bed := get_tree().get_first_node_in_group(&"safehouse_bed") as SafehouseBed
	var saved := []
	bed.rested.connect(func(ok): saved.append(ok))
	bed.interact(pic)
	await seconds(0.5)
	check(stored > 0 and saved == [true] and CogitoSceneManager.slot_exists(SLOT), "10. %d water stored in the chest; resting on the bed saves the game" % stored)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): return !is_instance_valid(chest), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	xs = get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var chest2 : LootContainer = _containers()["safehouse/storage"]
	var in_chest := 0
	for s in chest2.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item).id == &"bottled_water":
			in_chest += s.quantity
	check(mm.is_completed(&"supply_run") and mm.has_flag("supply_run_done") and in_chest == stored and SafeZone.player_is_safe(p) and p.equipment.data.get_item(&"melee") != null,
		"11. after loading: mission done, the chest holds the water, the player is in the safehouse with the bat")
	CogitoSceneManager.delete_save_slot(SLOT)
