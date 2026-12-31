extends "res://tools/qa/test_case.gd"
## WP-041, part 1 of 2 (separate processes): builds a rich story-mode state in Xinyi South and saves it
## to slot "qa_save_full"; the expected values go to user://qa_save_full_expect.json for part 2, which
## loads the slot in a fresh process and compares every system.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_save_full"
const EXPECT := "user://qa_save_full_expect.json"

var p : EFTPlayer


func _index(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


static func inventory_counts(inv) -> Dictionary:
	var out := {}
	for s in inv.inventory_slots:
		if s and EFTItemData.of(s.inventory_item):
			var id := String(EFTItemData.of(s.inventory_item).id)
			out[id] = int(out.get(id, 0)) + s.quantity
	return out


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	XinyiSouth.auto_start_missions = true
	CogitoSceneManager.delete_save_slot(SLOT)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(EXPECT))
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	var mm := get_node("/root/MissionManager")
	await wait_until(func(): return mm.is_active(&"supply_run"), 10.0)
	await frames(10)
	p = find_player() as EFTPlayer
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var sh := xs.safehouse
	var inv := p.inventory_data
	var e := {}

	# Inventory, equipment, quick slot, weapon durability.
	for pair in [[&"bandage", 3], [&"bottled_water", 2], [&"onigiri", 1], [&"stab_vest", 1], [&"baseball_bat", 1], [&"metal_pipe", 1], [&"ammo_9mm", 17]]:
		inv.pick_up_slot_data(ItemDatabase.make_slot(pair[0], pair[1]))
	p.equipment.equip_from_inventory(_index(&"stab_vest"))
	p.equipment.equip_from_inventory(_index(&"baseball_bat"))
	await frames(5)
	var bat := p.equipment.data.get_item(&"melee") as MeleeWeaponItemPD
	bat.wear(7.0)
	var pipe_slot : InventorySlotPD = inv.inventory_slots[_index(&"metal_pipe")]
	(pipe_slot.inventory_item as MeleeWeaponItemPD).wear(13.0)
	p.equipment.bind_quick(2, ItemDatabase.get_item(&"bandage"))
	e.inventory = inventory_counts(inv)
	e.body_armour = "stab_vest"
	e.melee = "baseball_bat"
	e.bat_durability = bat.charge_current
	e.pipe_durability = (pipe_slot.inventory_item as MeleeWeaponItemPD).charge_current
	e.quick_2 = p.equipment.quick_key(2)

	# Survival, status effects.
	p.get_attribute("health").set_attribute(70, 100)
	p.get_attribute("hunger").set_attribute(41, 100)
	p.get_attribute("thirst").set_attribute(33, 100)
	var se := p.get_node("StatusEffects") as StatusEffects
	se.add(&"bleeding", 200.0)
	se.add(&"limp", 90.0)
	e.health = 70.0
	e.hunger = 41.0
	e.thirst = 33.0
	e.effects = {"bleeding": 200.0, "limp": 90.0}
	(p.get_node("Infection") as Infection)._set_exposure(40.0)   # Mild (WP-031)
	e.infection = 40.0
	p.get_attribute("fatigue").set_attribute(27.0, 100.0)   # tired (WP-030)
	e.fatigue = 27.0

	# Missions and flags (Supply Run active; drinks done through the inventory above).
	mm.set_flag("qa_save_flag")
	e.mission_active = mm.is_active(&"supply_run")
	e.drinks_done = mm.is_objective_done(&"supply_run", &"drinks")
	e.flag = mm.has_flag("qa_save_flag")

	# A looted store container: searched, one item taken, the rest left inside.
	var by := {}
	for c in xs.find_children("*", "LootContainer", true, false):
		by[(c as LootContainer).get_container_id()] = c
	var fridge : LootContainer = by["famiway_xinyi_south/drinks/0"]
	fridge.fill()
	fridge.searched = true
	for i in fridge.inventory_data.inventory_slots.size():
		var fs : InventorySlotPD = fridge.inventory_data.inventory_slots[i]
		if fs and fs.quantity > 1:
			fs.quantity -= 1   # took one item; the rest stays
			break
	e.fridge_contents = inventory_counts(fridge.inventory_data)
	e.fridge_unsearched = !(by["famiway_xinyi_south/drinks/3"] as LootContainer).searched

	# Safehouse storage (persistent).
	var chest : LootContainer = by["safehouse/storage"]
	chest.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"canned_food", 3))
	chest.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"painkillers", 1))
	e.chest = inventory_counts(chest.inventory_data)

	# Doors: the safehouse bolted; the apartment street gate open.
	sh.doors["flat"].is_locked = true
	var gate := xs.apartment.find_child("StreetGate", true, false)
	gate.open_door(p)
	await seconds(1.5)
	e.bolted = true
	e.gate_open = true

	# Cleared spawn zone.
	var pop := xs.population
	pop.zone_state[&"xs_alley_c"] = {"killed": 2, "cleared": true, "cleared_at": pop.play_time}
	e.alley_cleared = true

	# Survivor (WP-052): following, hurt.
	var sv := xs.survivor
	sv.set_mode(&"Follow")
	sv.health.set_attribute(64.0, sv.health.value_max)
	e.survivor_mode = "Follow"
	e.survivor_health = 64.0

	# Powers (WP-105): a fixture power unlocked and equipped, serum spent.
	var pc := p.get_node("PowerCaster") as PowerCaster
	pc.register(load("res://tools/qa/fixtures/fixture_power.tres"))
	pc.unlock(&"fixture_burst")
	p.get_attribute("serum").set_attribute(35.0, 100.0)
	e.power = "fixture_burst"
	e.serum = 35.0

	# Car moved (WP-057).
	xs.car.global_position = XinyiSouth.CAR_POS + Vector3(0, 0, -6)
	xs.car.rotation.y = 0.5
	xs.car.linear_velocity = Vector3.ZERO
	await frames(10)
	e.car = [xs.car.position.x, xs.car.position.z, xs.car.rotation.y]

	# Taipei 101 building power (WP-049).
	T101Access.find(get_tree()).set_power(true)
	e.t101_power = true

	# Time of day.
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set_time_of_day(18.5)
	e.time_of_day = 18.5

	# Player position.
	var pos := Vector3(-40.0, 1.2, 140.0)
	place_player(p, pos, pos + Vector3(0, 0, -10))
	await frames(5)
	e.pos = [p.global_position.x, p.global_position.y, p.global_position.z]
	e.loot_salt = CogitoSceneManager.get_global(LootContainer.SALT_KEY)

	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	var f := FileAccess.open(EXPECT, FileAccess.WRITE)
	f.store_string(JSON.stringify(e))
	f.close()
	check(CogitoSceneManager.slot_exists(SLOT) and FileAccess.file_exists(EXPECT), "rich state saved to %s (%d inventory kinds, mission active %s, drinks done %s)" % [SLOT, e.inventory.size(), e.mission_active, e.drinks_done])
	check(e.mission_active and e.drinks_done and e.fridge_contents.size() > 0, "the state includes an active mission step and a partly looted fridge")
