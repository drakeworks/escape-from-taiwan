class_name ItemInstances
## WP-160 (KI-034, D-229): every weapon is its own item. COGITO gives each item one resource, shared by every
## copy of it (KI-034): all bats wore together, and once one broke, every bat found later had no durability
## left and broke on its first hit. Now:
## - A weapon (melee or ranged, never stackable) that the game makes (ItemDatabase.make_slot: loot, traders,
##   rewards, parcels, vehicles, the body after a death) is a copy of its file, as the file has it.
## - A shared one (a pickup placed in a scene, an old save's) becomes a copy, keeping its wear, before it is
##   wielded or equipped ([method own]); nothing wears or loads rounds into a shared one ([method warn_shared]).
## - A copy is not a file's resource, so a save stores it whole, wear included; COGITO's ammo and quest checks
##   that compare items by identity do not involve weapons (the game counts and matches items by id).
## - After a save loads, [method settle] makes the player's weapons copies and puts the shared ones back as
##   their files have them (an old save wrote its wear onto the shared resources).


## Whether [param item] is a weapon that wears or holds rounds on its own.
static func is_per_item(item: Resource) -> bool:
	return (item is MeleeWeaponItemPD or item is RangedWeaponItemPD) and !(item as InventoryItemPD).is_stackable


## Whether [param item] is a resource every copy shares: a file's, or one embedded in a scene (res://). A copy has
## no path until a save stores it, which gives it one in the save (user://), still its own.
static func is_shared(item: Resource) -> bool:
	return item != null and item.resource_path.begins_with("res://")


## A copy of [param item] for one weapon: as its file has it, or with [param item]'s wear and rounds ([param keep]).
static func copy(item: InventoryItemPD, keep := false) -> InventoryItemPD:
	var db := _db()
	var data := EFTItemData.of(item)
	var template : InventoryItemPD = db.pristine(data.id) if db and data else null
	var c : InventoryItemPD = (template if template else item).duplicate()
	if keep:
		c.charge_current = item.charge_current
		if "secondary_charge" in item:
			c.set("secondary_charge", item.get("secondary_charge"))
	c.set("is_being_wielded", false)
	return c


## Makes [param slot]'s weapon its own copy if it is still a shared one, keeping its wear. Returns the copy, or
## the item as it was.
static func own(slot: InventorySlotPD, keep := true) -> InventoryItemPD:
	if slot == null or slot.inventory_item == null:
		return null
	var item := slot.inventory_item
	if is_per_item(item) and is_shared(item):
		slot.inventory_item = copy(item, keep)
	return slot.inventory_item


## True, with a warning, if [param item] is shared: a weapon about to wear or change its rounds should be a copy.
static func warn_shared(item: Resource) -> bool:
	if is_per_item(item) and is_shared(item):
		push_warning("ItemInstances: %s changed on the shared resource %s (KI-034)" % [item.get("name"), item.resource_path])
		return true
	return false


## After a load: the player's weapons (inventory and equipment) become copies with the wear the save gave them,
## the wielded one is swapped for its copy, and the shared resources go back to their files' values.
static func settle(player: Node) -> void:
	var swapped := {}
	var inv = player.get("inventory_data")
	if inv is InventoryPD:
		for s in (inv as InventoryPD).inventory_slots:
			_settle_slot(s, swapped)
	var eq = player.get("equipment")
	if eq and eq.get("data"):
		for s in eq.data.slots:
			_settle_slot(s, swapped)
	var pic = player.get("player_interaction_component")
	if pic and swapped.has(pic.get("equipped_wieldable_item")):
		var c : InventoryItemPD = swapped[pic.equipped_wieldable_item]
		var was = pic.equipped_wieldable_item
		was.set("is_being_wielded", false)
		pic.equipped_wieldable_item = c
		c.set("is_being_wielded", pic.get("is_wielding"))
		c.set("player_interaction_component", pic)
		var node = pic.get("equipped_wieldable_node")
		if node and node.has_method("set_item"):
			node.set_item(c)
	var db := _db()
	if db:
		db.restore_pristine()


static func _settle_slot(s: InventorySlotPD, swapped: Dictionary) -> void:
	if s == null or s.inventory_item == null:
		return
	var item := s.inventory_item
	if !(is_per_item(item) and is_shared(item)):
		return
	if !swapped.has(item):
		swapped[item] = copy(item, true)
		s.inventory_item = swapped[item]
	else:
		s.inventory_item = copy(item, true)   # a second slot holding the same shared weapon: its own copy too


static func _db() -> Node:
	var loop := Engine.get_main_loop() as SceneTree
	return loop.root.get_node_or_null(^"/root/ItemDatabase") if loop else null
