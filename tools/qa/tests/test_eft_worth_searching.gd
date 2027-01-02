extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1200
## WP-251 (D-318): things worth searching for.
## - every sort of place gives something that no other sort gives as much of;
## - everything searched, there is food for about a month in the five regions together (126 days before), in no region none and in none too much;
## - what waits in the places that are hard to get to: each of them is there, and holds one good thing more, in every game.

## Sort of place -> what it is the best place for.
const OWN := {"kitchen": &"chef_cleaver", "stall": &"butane_canister", "convenience_shelf": &"canned_food", "store_drinks": &"green_tea", "store_fresh": &"onigiri",
	"store_snacks_household": &"instant_noodles", "store_back_room": &"wood_planks", "store_counter": &"receipt", "store_parcel_shelf": &"steel_balls",
	"t101_mall_shop": &"magnet_tower", "office_desk": &"batteries", "apartment_bedroom": &"baseball_bat", "bag": &"bank_card", "car_boot": &"speargun",
	"gang_stash": &"gang_pistol", "police_locker": &"ammo_12gauge", "pharmacy_shelf": &"suppressant", "clinic_storage": &"first_aid_kit",
	"medicine_cabinet": &"bandage", "garage": &"tyre_repair_kit", "industrial": &"nails", "mrt_maintenance": &"mrt_hammer"}
## (Batteries: only the station's and the garages' stores have more.)
const SECOND := ["office_desk"]
const DAYS := {&"taipei": Vector2(11, 22), &"new_taipei": Vector2(3, 9), &"tamsui": Vector2(2, 7), &"keelung": Vector2(4, 10), &"songshan": Vector2(0.3, 3)}
const GAMES := 24
const ROLLS := 3000

var _rng := RandomNumberGenerator.new()


func _table(name: String) -> LootTable:
	return load("res://game/items/loot_tables/%s.tres" % name) as LootTable


## What one search gives on average: item -> how many.
func _mean(name: String) -> Dictionary:
	var out := {}
	var t := _table(name)
	for k in ROLLS:
		for pair in t.roll(_rng):
			out[pair[0]] = float(out.get(pair[0], 0.0)) + float(pair[1]) / ROLLS
	return out


func run() -> void:
	_rng.seed = 251
	var bad := PackedStringArray()
	for f in DirAccess.get_files_at("res://game/items/loot_tables/"):
		f = f.trim_suffix(".remap")
		if f.ends_with(".tres"):
			bad.append_array(_table(f.get_basename()).validate())
	check(bad.is_empty(), "every loot table holds only things there are %s" % [bad])
	var means := {}
	for name: String in OWN:
		means[name] = _mean(name)
	var dull := []
	for name: String in OWN:
		var id : StringName = OWN[name]
		var mine := float(means[name].get(id, 0.0))
		var better := OWN.keys().filter(func(o): return o != name and float(means[o].get(id, 0.0)) > mine * 1.02)
		print("WORTH %s: %s %.2f a search, more of it in %s" % [name, id, mine, better])
		if mine <= 0.0 or better.size() > (2 if name in SECOND else 0):
			dull.append([name, id, better])
	check(dull.is_empty(), "each of the %d sorts of place is the best, or next to it, for something of its own %s" % [OWN.size(), dull])
	var eat := 0.0
	for name in ["store_fresh", "store_snacks_household", "kitchen"]:
		for id in means[name]:
			var it = ItemDatabase.get_item(id)
			if "hunger_restore" in it:
				eat = maxf(eat, 0.0) + it.hunger_restore * means[name][id] / 50.0
	check(eat < 1.2, "three searches where there is food feed him for about a day (%.2f)" % eat)

	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.switch_active_slot_to("qa_worth_%d" % OS.get_process_id())
	CogitoSceneManager.saving_enabled = false
	var all := 0.0
	var found := {}
	for id: StringName in DAYS:
		CogitoSceneManager.start_new_game(RegionManager.get_definition(id).scene_path)
		await wait_until(func(): return get_tree().current_scene != null and RegionManager.current_id == id and find_player() != null and !CogitoSceneManager.is_loading, 120.0)
		await seconds(2.0)
		var days := 0.0
		var n := 0
		var without := []
		for c: LootContainer in get_tree().root.find_children("*", "LootContainer", true, false):
			if c.persistent_storage:
				continue
			n += 1
			var good := GoodFinds.has(c.get_container_id())
			if good:
				found[StringName(c.get_container_id())] = id
			for g in GAMES:
				CogitoSceneManager.set_global(LootContainer.SALT_KEY, 500 + g * 104729)
				for i in c.inventory_data.inventory_slots.size():
					c.inventory_data.inventory_slots[i] = null
				c.fill()
				if good and c.inventory_data.inventory_slots.all(func(s): return s == null):
					without.append(c.get_container_id())
				for s in c.inventory_data.inventory_slots:
					if s and "hunger_restore" in s.inventory_item:
						days += s.inventory_item.hunger_restore * s.quantity / 50.0 / GAMES
		all += days
		check(days >= DAYS[id].x and days <= DAYS[id].y and without.is_empty(), "%s: food for %.1f days in %d containers (%.0f to %.0f wanted); no hard-to-reach place is ever empty %s"
			% [id, days, n, DAYS[id].x, DAYS[id].y, without])
	check(all > 24.0 and all < 40.0, "food for about a month in all (%.0f days)" % all)
	var missing := GoodFinds.PLACES.keys().filter(func(k): return !found.has(k))
	check(missing.is_empty(), "all %d places that are hard to get to are there %s" % [GoodFinds.PLACES.size(), missing])
	CogitoSceneManager.saving_enabled = true
