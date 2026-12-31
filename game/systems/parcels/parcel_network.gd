class_name ParcelNetwork
extends RefCounted
## The parcel network (WP-117, D-200). Parcel lockers (ParcelLocker) stand in the restored stores and at the
## survivors' hubs in other regions; all of them open onto one shared store of SLOTS slots, kept in the
## game's global state ("parcels"), so what goes in at one locker comes out at any other, in any region, and
## it is saved with the game.
## Named parcels: tracking slips (items "slip_*", found in desks, bedrooms, car boots and on parcel shelves)
## each name a parcel waiting in one locker (PARCELS). Opening that locker with the slip in the pocket hands
## the parcel over (its contents into the inventory, the slip used up), once.
## Global "parcels": {"network": [[slot, item id, quantity, charge], ...], "collected": [parcel ids]}.

const KEY := "parcels"
const SLOTS := 16
## Parcel id -> slip item, the locker it waits in, the addressee, what is in it, and where the slip says it is.
const PARCELS := {
	&"tw4471": {"code": "TW-4471", "slip": &"slip_tw4471", "locker": "famiway_xinyi_south", "to": "Lee Mei-hua", "place": "the FamiWay on Xinyi Rd's south lanes",
		"items": {&"first_aid_kit": 1, &"bandage": 2}},
	&"tw5208": {"code": "TW-5208", "slip": &"slip_tw5208", "locker": "7go_xinyi_rd", "to": "Chen Wei", "place": "the 7GO on Xinyi Rd",
		"items": {&"batteries": 2, &"duct_tape": 2}},
	&"nt0912": {"code": "NT-0912", "slip": &"slip_nt0912", "locker": "yonghe_camp", "to": "the Temple Watch", "place": "the Temple Watch's camp in Yonghe",
		"items": {&"canned_food": 3, &"bottled_water": 2}},
	&"kl3350": {"code": "KL-3350", "slip": &"slip_kl3350", "locker": "keelung_crew", "to": "Ah-Kuan", "place": "the Harbour Crew's yard in Keelung",
		"items": {&"ammo_12gauge": 4, &"painkillers": 2}},
}


static func _state() -> Dictionary:
	var d = CogitoSceneManager.get_global(KEY, null)
	return (d as Dictionary).duplicate(true) if d is Dictionary else {"network": [], "collected": []}


static func _save(d: Dictionary) -> void:
	CogitoSceneManager.set_global(KEY, d)


#region The shared store
## The network's contents as plain data (as Vehicles.boot_data).
static func data_of(inv: InventoryPD) -> Array:
	var out := []
	if inv == null:
		return out
	for i in inv.inventory_slots.size():
		var sl = inv.inventory_slots[i]
		if sl == null or sl.inventory_item == null:
			continue
		var d := EFTItemData.of(sl.inventory_item)
		if d == null:
			continue
		var charge = sl.inventory_item.get("charge_current")
		out.append([i, String(d.id), int(sl.quantity), float(charge) if charge != null else -1.0])
	return out


static func contents() -> Array:
	return _state().get("network", [])


## A fresh inventory filled from the saved contents; every change to it is written back at once.
static func make_inventory() -> InventoryPD:
	var inv := InventoryPD.new()
	inv.inventory_slots.resize(SLOTS)
	for e in contents():
		var i := int(e[0])
		var slot := ItemDatabase.make_slot(StringName(e[1]), int(e[2]))
		if slot == null or i < 0 or i >= SLOTS:
			continue
		if float(e[3]) >= 0.0 and slot.inventory_item.get("charge_current") != null:
			slot.inventory_item.set("charge_current", float(e[3]))
		inv.inventory_slots[i] = slot
	inv.inventory_updated.connect(func(i: InventoryPD): store(i))
	return inv


static func store(inv: InventoryPD) -> void:
	var d := _state()
	d["network"] = data_of(inv)
	_save(d)


## Item id -> count in the network.
static func totals() -> Dictionary:
	var out := {}
	for e in contents():
		out[StringName(e[1])] = int(out.get(StringName(e[1]), 0)) + int(e[2])
	return out
#endregion


#region Named parcels
static func collected(parcel: StringName) -> bool:
	return (_state().get("collected", []) as Array).has(String(parcel))


## Hands over every parcel waiting in [param locker_id] whose slip is in [param inv]; returns a line for each.
static func collect(locker_id: String, inv: InventoryPD, holder: Node3D = null) -> Array[String]:
	var lines : Array[String] = []
	for pid in PARCELS:
		var p : Dictionary = PARCELS[pid]
		if p["locker"] != locker_id or Money.count(inv, p["slip"]) <= 0:
			continue
		var d := _state()
		var done : Array = d.get("collected", [])
		if done.has(String(pid)):
			continue
		Money.take(inv, p["slip"], 1)
		done.append(String(pid))
		d["collected"] = done
		_save(d)
		var what := []
		for item in p["items"]:
			Money.give(inv, item, int(p["items"][item]), holder)
			what.append("%s x%d" % [ItemDatabase.get_item(item).name, int(p["items"][item])])
		lines.append("You scan the slip and a door clicks open: parcel %s for %s (%s)." % [p["code"], p["to"], ", ".join(what)])
	return lines


## A slip's pointer, for the item description and the tests.
static func where(parcel: StringName) -> String:
	return String(PARCELS[parcel]["place"])
#endregion
