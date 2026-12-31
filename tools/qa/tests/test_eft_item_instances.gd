extends "res://tools/qa/test_case.gd"
## WP-160 (KI-034, D-229): each weapon is its own item (ItemInstances). Before, every bat shared one resource:
## they wore together, and once one broke every bat found later had no durability and broke on its first hit.
## - Two bats found wear on their own; the file's bat is untouched; after one breaks, the next found is whole.
## - Two pistols hold their own rounds.
## - In play: a bat as a scene's pickup gives it (the file's resource) is copied when equipped and wielded; a
##   hit wears the copy only. Saved and loaded: the wielded bat is the equipped one, with its wear; the bat in
##   the backpack is whole.
## - An old save (wear written onto the file's resource) settles: the player's bat keeps that wear as a copy,
##   and the file's bat goes back to whole.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_item_instances"


func _bats(inv: InventoryPD) -> Array:
	var out := []
	for s in inv.inventory_slots:
		if s and s.inventory_item and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == &"baseball_bat":
			out.append(s)
	return out


func _wielded(pl: Node) -> InventoryItemPD:
	return pl.player_interaction_component.equipped_wieldable_item


func run() -> void:
	var db := get_node("/root/ItemDatabase")
	var shared := db.get_item(&"baseball_bat") as MeleeWeaponItemPD
	var full : float = db.pristine(&"baseball_bat").charge_current
	var a : InventorySlotPD = db.make_slot(&"baseball_bat")
	var b : InventorySlotPD = db.make_slot(&"baseball_bat")
	(a.inventory_item as MeleeWeaponItemPD).wear(full * 0.5)
	check(full > 0.0 and a.inventory_item != b.inventory_item and a.inventory_item != shared and !ItemInstances.is_shared(a.inventory_item)
		and is_equal_approx(a.inventory_item.charge_current, full * 0.5) and is_equal_approx(b.inventory_item.charge_current, full)
		and is_equal_approx(shared.charge_current, full),
		"two bats found are copies that wear on their own (%.0f and %.0f of %.0f; the file's bat %.0f)" % [a.inventory_item.charge_current, b.inventory_item.charge_current, full, shared.charge_current])
	var broke := (a.inventory_item as MeleeWeaponItemPD).wear(full)
	var c : InventorySlotPD = db.make_slot(&"baseball_bat")
	var c_was : float = c.inventory_item.charge_current
	var c_full := is_equal_approx(c_was, full)
	check(broke and c_full and !(c.inventory_item as MeleeWeaponItemPD).wear(1.0),
		"after one bat breaks, the next one found is whole (%.0f) and takes a hit" % c_was)
	var g1 : InventorySlotPD = db.make_slot(&"gang_pistol")
	var g2 : InventorySlotPD = db.make_slot(&"gang_pistol")
	var rounds0 : float = g2.inventory_item.charge_current
	g1.inventory_item.charge_current = rounds0 + 3.0
	check(g1.inventory_item != g2.inventory_item and is_equal_approx(g2.inventory_item.charge_current, rounds0)
		and is_equal_approx(db.get_item(&"gang_pistol").charge_current, rounds0),
		"two pistols hold their own rounds")

	# In play.
	GameMode.set_mode(GameMode.Mode.STORY)
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var inv := p.inventory_data
	var placed := InventorySlotPD.new()
	placed.inventory_item = shared   # as a pickup placed in a scene gives it
	inv.pick_up_slot_data(placed)
	inv.pick_up_slot_data(db.make_slot(&"baseball_bat"))
	var idx := inv.inventory_slots.find(placed)
	inv.use_slot_data(idx)
	await seconds(1.5)
	var w := _wielded(p)
	var slot_name := EquipmentPD.slot_for_item(shared)
	var eq_item := p.equipment.data.get_item(slot_name)
	check(w != null and w != shared and !ItemInstances.is_shared(w) and eq_item == w and is_equal_approx(w.charge_current, full),
		"a bat from a scene's pickup is copied when equipped, and the copy is what Zhen wields")
	var melee := p.find_children("*", "MeleeWieldable", true, false)[0] as MeleeWieldable
	melee._wear(10.0)
	var left := _bats(inv)
	check(is_equal_approx(w.charge_current, full - 10.0) and is_equal_approx(shared.charge_current, full)
		and left.size() == 1 and is_equal_approx(left[0].inventory_item.charge_current, full),
		"a hit wears the wielded bat only (%.0f; the backpack's %s; the file's %.0f)" % [w.charge_current, left.map(func(s): return s.inventory_item.charge_current), shared.charge_current])

	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.save_game(SLOT)
	await frames(5)
	check(!ItemInstances.is_shared(w) and p.equipment.data.get_item(slot_name) == w and _wielded(p) == w,
		"saving leaves the bat its own (its place in the save is not a shared file)")
	CogitoSceneManager.load_game(SLOT)
	var p_id := p.get_instance_id()   # an id: a lambda must not capture a player that gets freed
	await wait_until(func(): return find_player() != null and find_player().get_instance_id() != p_id, 60.0)
	await frames(60)
	var p2 := find_player() as EFTPlayer
	var w2 := _wielded(p2)
	var eq2 := p2.equipment.data.get_item(slot_name)
	var left2 := _bats(p2.inventory_data)
	check(w2 != null and eq2 == w2 and !ItemInstances.is_shared(w2) and is_equal_approx(w2.charge_current, full - 10.0)
		and left2.size() == 1 and is_equal_approx(left2[0].inventory_item.charge_current, full),
		"saved and loaded: Zhen wields the equipped bat with its wear (%.0f); the backpack's is whole (%s)" % [w2.charge_current if w2 else -1.0, left2.map(func(s): return s.inventory_item.charge_current)])
	var melee2 := p2.find_children("*", "MeleeWieldable", true, false)[0] as MeleeWieldable
	melee2._wear(5.0)
	check(is_equal_approx(eq2.charge_current, full - 15.0) and is_equal_approx(shared.charge_current, full),
		"after the load, a hit wears the equipped bat (%.0f)" % eq2.charge_current)

	# An old save: its wear landed on the file's resource, which the backpack's slot held.
	shared.charge_current = 33.0
	var old := InventorySlotPD.new()
	old.inventory_item = shared
	p2.inventory_data.pick_up_slot_data(old)
	ItemInstances.settle(p2)
	var mig : InventoryItemPD = old.inventory_item
	check(mig != shared and is_equal_approx(mig.charge_current, 33.0) and is_equal_approx(shared.charge_current, full)
		and is_equal_approx(db.make_slot(&"baseball_bat").inventory_item.charge_current, full),
		"an old save's bat settles as its own copy with its wear (%.0f); the file's bat is whole again" % mig.charge_current)
	CogitoSceneManager.delete_save_slot(SLOT)
