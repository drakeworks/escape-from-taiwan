extends "res://tools/qa/test_case.gd"
## WP-163 (D-235): no game state is written onto a resource that several objects share (the bug family behind
## KI-034). Every .tres under res://game and the inventory and wieldables modules is loaded (framework and taipei101
## resources hold settings and level data that play does not write; loading them all exceeds the test's time) and its stored properties are recorded; then a stretch of
## ordinary play runs in story mode (eat, heal, wield and wear a bat, load and fire a pistol, take damage, let
## the world run, save and load); then every resource is compared with its record. Any change is a shared value
## that play wrote: the check names the file and the property.
## - Found by it: the player's inventory file (game/player/eft_player_inventory.tres) took play's items, so a new
##   game in the same session began with them (fixed in InventoryPlayer._enter_tree). Checked at the end.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_shared_state"
const ROOTS := ["res://game", "res://modules/inventory", "res://modules/wieldables"]

var resources := {}   # path -> Resource


func _scan(dir: String) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	d.list_dir_begin()
	var f := d.get_next()
	while f != "":
		var p := dir + "/" + f
		if d.current_is_dir():
			if !f.begins_with("."):
				_scan(p)
		elif f.trim_suffix(".remap").ends_with(".tres"):
			var path := p.trim_suffix(".remap")
			var r := load(path)
			if r:
				resources[path] = r
		f = d.get_next()


static func record(r: Resource, depth := 0) -> Dictionary:
	var out := {}
	# Run-time (not stored) state an item keeps (WP-176's check: record() saw stored properties only).
	if r is InventoryItemPD:
		out["(runtime) is_being_wielded"] = str(r.get("is_being_wielded"))
	for prop in r.get_property_list():
		if !(int(prop.usage) & PROPERTY_USAGE_STORAGE):
			continue
		var n : String = prop.name
		if n in ["resource_path", "resource_name", "resource_local_to_scene", "script"]:
			continue
		var v = r.get(n)
		if v is Resource and depth < 2 and (v as Resource).resource_path.contains("::"):
			for k in record(v, depth + 1).keys():
				out[n + "/" + k] = record(v, depth + 1)[k]
		elif v is Resource:
			out[n] = (v as Resource).resource_path if (v as Resource).resource_path != "" else "<embedded %s>" % v.get_class()
		else:
			out[n] = var_to_str(v)
	return out


func _index_of(inv: InventoryPD, id: StringName) -> int:
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func run() -> void:
	for root in ROOTS:
		_scan(root)
	var before := {}
	for path in resources:
		before[path] = record(resources[path])
	check(resources.size() > 200, "%d resources recorded (game, inventory and wieldables modules)" % resources.size())

	GameMode.set_mode(GameMode.Mode.STORY)
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var inv := p.inventory_data
	var db := get_node("/root/ItemDatabase")
	for id in [&"canned_food", &"bandage", &"painkillers", &"baseball_bat", &"gang_pistol"]:
		inv.pick_up_slot_data(db.make_slot(id, 2))
	for a in db.all_in_category(&"ammo"):
		inv.pick_up_slot_data(db.make_slot(EFTItemData.of(a).id, 20))
	# Eat and heal: each must really be used (WP-176's check: nothing may be skipped silently). He is hurt first: a bandage is kept for when it helps.
	p.damageable.apply_damage(DamageInfo.new(30.0, DamageInfo.Type.BLUNT))
	await frames(3)
	var used := []
	for id in [&"canned_food", &"bandage", &"painkillers"]:
		var i := _index_of(inv, id)
		var q0 : int = inv.inventory_slots[i].quantity if i >= 0 else -1
		if i >= 0:
			inv.use_slot_data(i)
		await frames(5)
		var j := _index_of(inv, id)
		var q1 : int = inv.inventory_slots[j].quantity if j >= 0 else 0
		if i >= 0 and q1 < q0:
			used.append(id)
	check(used.size() == 3, "eaten and used: %s" % [used])
	# A bat: wield and wear it.
	check(_index_of(inv, &"baseball_bat") >= 0 and _index_of(inv, &"gang_pistol") >= 0, "the bat and the pistol are in the inventory")
	inv.use_slot_data(_index_of(inv, &"baseball_bat"))
	await seconds(1.5)
	var melee := p.find_children("*", "MeleeWieldable", true, false)[0] as MeleeWieldable
	melee._wear(6.0)
	# A pistol: wield, reload, fire.
	inv.use_slot_data(_index_of(inv, &"gang_pistol"))
	await seconds(2.0)
	var ranged := p.find_children("*", "RangedWieldable", true, false)
	var fired := 0
	if ranged.size() > 0:
		var rw := ranged[0] as RangedWieldable
		rw.start_reload()
		await seconds(3.0)
		for k in 3:
			if rw.fire():
				fired += 1
			await seconds(0.6)
	# Hurt, through the damage path.
	p.damageable.apply_damage(DamageInfo.new(10.0, DamageInfo.Type.BLUNT))
	await frames(3)
	# Let the world run (survival, infected, weather, time).
	await seconds(8.0)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.save_game(SLOT)
	await frames(5)
	CogitoSceneManager.load_game(SLOT)
	var p_id := p.get_instance_id()   # an id: a lambda must not capture a player that gets freed
	await wait_until(func(): return find_player() != null and find_player().get_instance_id() != p_id, 60.0)
	await frames(60)
	var p_loaded := find_player() as EFTPlayer
	var bats := 0
	if p_loaded:
		for sl in p_loaded.inventory_data.inventory_slots:
			if sl and EFTItemData.of(sl.inventory_item) and EFTItemData.of(sl.inventory_item).id in [&"baseball_bat", &"gang_pistol"]:
				bats += 1
		if p_loaded.equipment:
			for sl in p_loaded.equipment.data.slots:
				if sl and EFTItemData.of(sl.inventory_item) and EFTItemData.of(sl.inventory_item).id in [&"baseball_bat", &"gang_pistol"]:
					bats += 1
	check(bats >= 2, "after the load the weapons are back (%d in the inventory and equipment)" % bats)
	await seconds(3.0)

	var changed := []
	for path in resources:
		var now := record(resources[path])
		var was : Dictionary = before[path]
		for k in now:
			if !was.has(k) or was[k] != now[k]:
				changed.append("%s: %s %s -> %s" % [path.get_file(), k, str(was.get(k, "?")).left(40), str(now[k]).left(40)])
	if !changed.is_empty():
		print("SHARED %s" % [changed])
	check(fired > 0, "the scenario fired the pistol (%d shots) and wore the bat" % fired)
	check(changed.is_empty(), "play changed no shared resource (%d changed: %s)" % [changed.size(), changed.slice(0, 8)])
	# A new game in the same session starts with an empty inventory (the player's inventory file was shared).
	var p2 := find_player()
	CogitoSceneManager.start_new_game(REGION)
	var p2_id := p2.get_instance_id()
	await wait_until(func(): return find_player() != null and find_player().get_instance_id() != p2_id, 60.0)
	await frames(30)
	var p3 := find_player() as EFTPlayer
	var items := p3.inventory_data.inventory_slots.filter(func(s): return s != null).size() if p3 else -1
	check(items == 0, "a new game in the same session starts with an empty inventory (%d items)" % items)
	CogitoSceneManager.delete_save_slot(SLOT)
