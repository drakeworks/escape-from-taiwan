extends "res://tools/qa/test_case.gd"
## WP-042: death, respawn and game over. Death pauses the game and opens the EFT death screen (not the
## framework one); "Return to safehouse" puts the backpack's contents into a bag at the death spot, keeps
## the equipped gear, restores health to 50 %, hunger and thirst to at least 30, clears status effects and
## places the player in the safehouse; the bag is recovered by emptying it and survives save/load;
## "Load last save" loads the newest save; "Main menu" goes to the menu; without a save, loading is off.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_death_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var pd : PlayerDeath
var es : Node


func _bind() -> void:
	p = find_player() as EFTPlayer
	pd = p.get_node("PlayerDeath") as PlayerDeath
	p.get_node("SurvivalNeeds").enabled = false


func _counts(inv) -> Dictionary:
	var out := {}
	for s in inv.inventory_slots:
		if s and EFTItemData.of(s.inventory_item):
			var id := String(EFTItemData.of(s.inventory_item).id)
			out[id] = int(out.get(id, 0)) + s.quantity
	return out


func _index(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func _kill() -> void:
	await seconds(0.3)
	p.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.BLUNT))
	await frames(3)


func run() -> void:
	es = get_node("/root/EFTSave")
	es.autosave_slot = "qa_autosave_death_%d" % OS.get_process_id()
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.delete_save_slot(es.autosave_slot)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	_bind()
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var inv := p.inventory_data
	for pair in [[&"stab_vest", 1], [&"baseball_bat", 1], [&"bandage", 2], [&"bottled_water", 1], [&"metal_pipe", 1]]:
		inv.pick_up_slot_data(ItemDatabase.make_slot(pair[0], pair[1]))
	p.equipment.equip_from_inventory(_index(&"stab_vest"))
	p.equipment.equip_from_inventory(_index(&"baseball_bat"))
	await frames(5)
	p.equipment.bind_quick(2, ItemDatabase.get_item(&"bandage"))
	var carried := _counts(inv)
	var death_pos := Vector3(-40.0, 1.2, 130.0)
	place_player(p, death_pos, death_pos + Vector3(0, 0, -10))
	await frames(5)
	check(pd.last_save_slot() == "", "with no save, there is nothing to load")

	# Death.
	p.get_attribute("hunger").set_attribute(10, 100)
	(p.get_node("StatusEffects") as StatusEffects).add(&"bleeding")
	var died := []
	pd.player_died.connect(func(info): died.append(info))
	await _kill()
	var hud := get_tree().current_scene.find_child("Player_HUD", true, false)
	check(died.size() == 1 and pd.is_dead and get_tree().paused and pd.screen.visible and pd.screen.load_button.disabled and !hud.get_node("DeathScreen").visible,
		"death pauses the game and opens the EFT death screen (load disabled without a save; the framework screen stays hidden)")

	# Return to safehouse.
	var dropped := pd.return_to_safehouse()
	await frames(5)
	await wait_until(func(): return SafeZone.player_is_safe(p), 2.0)
	var health := p.get_attribute("health")
	check(!get_tree().paused and !pd.screen.visible and !p.damageable.is_dead and is_equal_approx(health.value_current, health.value_max * 0.5) and p.global_position.distance_to(xs.safehouse.START) < 1.0,
		"'Return to safehouse': unpaused, alive with half health, at the safehouse start (inside its safe zone: %s)" % SafeZone.player_is_safe(p))
	check(_counts(inv).is_empty() and EFTItemData.of(p.equipment.data.get_item(&"body_armour")).id == &"stab_vest" and EFTItemData.of(p.equipment.data.get_item(&"melee")).id == &"baseball_bat" and p.equipment.quick_key(2) != "",
		"the backpack is empty; equipped vest and bat and the quick slot are kept")
	check(is_equal_approx(p.get_attribute("hunger").value_current, 30.0) and (p.get_node("StatusEffects") as StatusEffects).active.is_empty(),
		"hunger is back to at least 30 and status effects are cleared")
	var bag := pd.bag
	var bag_counts := _counts(bag.inventory_data) if bag else {}
	var dropped_expected := 0
	for k in bag_counts:
		dropped_expected += bag_counts[k]
	check(bag != null and bag_counts == {"bandage": 2, "bottled_water": 1, "metal_pipe": 1} and dropped == dropped_expected and Vector2(bag.global_position.x - death_pos.x, bag.global_position.z - death_pos.z).length() < 0.5,
		"a bag with the backpack's %d items lies where the player died %s" % [dropped, bag_counts])

	# Save with the bag out, load: the bag is back.
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	pd.bag_data = {}
	pd._spawn_bag()
	await frames(2)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func():
		var pl := find_player()
		var d = pl.get_node_or_null("PlayerDeath") if pl else null
		return d != null and is_instance_valid(d.bag), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(5)
	_bind()
	bag = pd.bag
	check(bag != null and _counts(bag.inventory_data) == {"bandage": 2, "bottled_water": 1, "metal_pipe": 1} and Vector2(bag.global_position.x - death_pos.x, bag.global_position.z - death_pos.z).length() < 0.5,
		"after a save and load the bag is still there with its contents")

	# Recover the bag by taking everything (as the container screen would).
	var recovered := []
	pd.bag_recovered.connect(func(): recovered.append(true))
	for i in bag.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = bag.inventory_data.inventory_slots[i]
		if s:
			p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(EFTItemData.of(s.inventory_item).id, s.quantity))
			bag.inventory_data.inventory_slots[i] = null
	bag.inventory_data.inventory_updated.emit(bag.inventory_data)
	await frames(3)
	check(recovered.size() == 1 and pd.bag == null and pd.bag_data.is_empty() and _counts(p.inventory_data) == {"bandage": 2, "bottled_water": 1, "metal_pipe": 1},
		"emptying the bag gives everything back; the bag disappears and is forgotten")

	# Load last save.
	health.set_attribute(100, 100)
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	await _kill()
	var can_load : bool = !pd.screen.load_button.disabled and pd.last_save_slot() == SLOT
	pd.load_last_save()
	await wait_until(func():
		var pl := find_player()
		return pl != null and !pl.get_node("PlayerDeath").is_dead and pl.get_attribute("health").value_current > 99.0 and !get_tree().paused, 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(5)
	_bind()
	check(can_load and !get_tree().paused and !p.damageable.is_dead and p.get_attribute("health").value_current > 99.0, "'Load last save' loads the newest save: alive at full health")

	# Main menu.
	await _kill()
	pd.main_menu()
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == ProjectSettings.get_setting("application/run/main_scene"), 30.0)
	check(get_tree().current_scene.scene_file_path == ProjectSettings.get_setting("application/run/main_scene") and !get_tree().paused, "'Main menu' opens the main menu, unpaused")
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.delete_save_slot(es.autosave_slot)
	es.autosave_slot = es.AUTOSAVE_SLOT
