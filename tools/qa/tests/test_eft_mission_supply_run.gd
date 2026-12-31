extends "res://tools/qa/test_case.gd"
## WP-040: the first mission, Supply Run. A new story game starts in the safehouse and starts the mission;
## a scripted run (teleport + pickups from the planned containers) completes it: drinks and meals from the
## FamiWay, medicine from the clinic, back to the safehouse; the HUD marker follows the steps; the
## optional key; a save/load mid-mission; rewards and message; no restart; nothing starts in free roam.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_supply_run_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var mm : Node
var xs : XinyiSouth
var hints := []


func _containers() -> Dictionary:
	var by := {}
	for c in xs.find_children("*", "LootContainer", true, false):
		by[(c as LootContainer).get_container_id()] = c
	return by


## Searches [param id] and takes everything (as the inventory UI would).
func _loot(id: String) -> int:
	var c : LootContainer = _containers()[id]
	if !c.searched:
		c.fill()
		c.searched = true
	var n := 0
	for i in c.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = c.inventory_data.inventory_slots[i]
		if s == null:
			continue
		if p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(EFTItemData.of(s.inventory_item).id, s.quantity)):
			n += s.quantity
			c.inventory_data.inventory_slots[i] = null
	c.inventory_data.inventory_updated.emit(c.inventory_data)
	await frames(2)
	return n


## Frees [param n] inventory slots (from the end) so the next loot fits; the earlier objectives are already counted.
func _make_room(n: int) -> void:
	var slots : Array = p.inventory_data.inventory_slots
	var free := slots.count(null)
	for i in range(slots.size() - 1, -1, -1):
		if free >= n:
			break
		if slots[i] != null:
			slots[i] = null
			free += 1
	p.inventory_data.inventory_updated.emit(p.inventory_data)


func _go(pos: Vector3, look: Vector3) -> void:
	place_player(p, pos, look)
	await frames(5)


func _bind() -> void:
	p = find_player() as EFTPlayer
	xs = get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	p.get_node("SurvivalNeeds").enabled = false
	var pic := p.player_interaction_component
	if !pic.hint_prompt.is_connected(_on_hint):
		pic.hint_prompt.connect(_on_hint)


func _on_hint(_icon, text: String) -> void:
	hints.append(text)


func run() -> void:
	mm = get_node("/root/MissionManager")
	XinyiSouth.auto_start_missions = true
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await wait_until(func(): return mm.is_active(&"supply_run"), 10.0)
	await frames(5)
	_bind()
	var tracker := p.get_node("MissionTracker") as MissionTracker
	var def : MissionDefinition = mm.definition(&"supply_run")
	check(def != null and def.resource_path == "res://game/missions/supply_run.tres" and mm.is_active(&"supply_run") and SafeZone.player_is_safe(p),
		"a new story game starts in the safehouse and starts the Supply Run (loaded from game/missions/)")
	var lines := tracker.objective_lines()
	check(tracker._title.text == "Supply Run" and lines.size() == 2 and lines[0].begins_with("• Find 2 drinks") and tracker._marker_target != null and tracker._marker_target.name == "supply_store",
		"the HUD shows the first step and the optional key, and marks the FamiWay %s" % [lines])

	# FamiWay: drinks, then meals.
	await _go(Vector3(-41.0, 1.2, 110.0), Vector3(-50.0, 1.2, 110.0))
	var got_drinks := await _loot("famiway_xinyi_south/drinks/0")
	got_drinks += await _loot("famiway_xinyi_south/drinks/2")
	var drinks_done : bool = mm.is_objective_done(&"supply_run", &"drinks")
	var got_meals := await _loot("famiway_xinyi_south/fresh/3")
	await frames(2)
	check(drinks_done and mm.is_objective_done(&"supply_run", &"meals") and mm.current_objective(&"supply_run").id == &"medicine" and tracker._marker_target.name == "supply_clinic",
		"looting two drinks fridges and the first fresh fridge (%d + %d items) completes drinks and meals; the marker moves to the clinic" % [got_drinks, got_meals])

	# Save mid-mission and load.
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): return mm.is_active(&"supply_run") and mm._watchers.has(&"supply_run"), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	_bind()
	check(mm.is_active(&"supply_run") and mm.is_objective_done(&"supply_run", &"meals") and mm.current_objective(&"supply_run").id == &"medicine",
		"after a save and load the mission continues at the medicine step")

	# Clinic, then the optional key.
	await _go(Vector3(-84.0, 1.2, 105.0), Vector3(-90.0, 1.2, 105.0))
	var got_med := await _loot("commercial/1F/pharmacy_shelf_0")
	got_med += await _loot("commercial/1F/treatment_cabinet")
	check(mm.is_objective_done(&"supply_run", &"medicine") and mm.current_objective(&"supply_run").id == &"back" and tracker._marker_target == xs.safehouse.safe_zone,
		"the clinic's pharmacy shelf and treatment cabinet (%d items) complete the medicine step; the safehouse is marked" % got_med)
	await _go(Vector3(-100.0, 1.2, 163.0), Vector3(-104.0, 1.2, 165.0))
	_make_room(4)   # random loot can fill every slot by now (QA 78: 0 items taken from the bag)
	var got_bag := await _loot("apartment/1F/bag_0")
	await wait_until(func(): return mm.is_objective_done(&"supply_run", &"key"), 3.0)   # under full-QA load the update can lag (QA 77)
	check(mm.is_objective_done(&"supply_run", &"key") and mm.is_active(&"supply_run"),
		"the optional key to flat 4E is found in the apartment lobby bag (the mission still waits for the return; %d items taken)" % got_bag)

	# Back to the safehouse.
	hints.clear()
	await _go(xs.safehouse.START, xs.safehouse.START + Vector3(1, 0, 0))
	await wait_until(func(): return mm.is_completed(&"supply_run"), 5.0)
	await frames(2)
	check(mm.is_completed(&"supply_run") and mm.has_flag("supply_run_done") and mm.has_flag("chapter_1_unlocked") and def.completion_message in hints and !tracker._panel.visible,
		"entering the safehouse completes the Supply Run: flags set, completion message shown, tracker hidden")
	await _go(Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.2, 120.0))
	await _go(xs.safehouse.START, xs.safehouse.START + Vector3(1, 0, 0))
	await seconds(0.5)
	check(!mm.is_active(&"supply_run") and mm.completions(&"supply_run") == 1, "re-entering the safehouse does not start it again")

	# Free roam: no mission.
	CogitoSceneManager.delete_save_slot(SLOT)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return mm.state.is_empty(), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await seconds(1.0)
	var fr_state : bool = mm.state.is_empty()
	GameMode.set_mode(GameMode.Mode.STORY)
	check(fr_state, "a new game in free roam starts no mission")
	Damageable.god_mode = false
