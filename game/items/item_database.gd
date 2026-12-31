extends Node
## Autoload "ItemDatabase" (WP-011): every Escape from Taiwan item, found by id.
## Scans res://game/items/definitions/ (recursively) for item resources that carry EFTItemData
## (EFT.of). Invalid or duplicate ids are reported in [member errors] and with push_error.

const ROOT := "res://game/items/definitions"
## Preloaded rather than referenced by class name: autoloads are parsed before the global class cache
## exists on a project's first import.
const EFT := preload("res://game/items/eft_item_data.gd")
const Instances := preload("res://game/items/item_instances.gd")

var _items : Dictionary = {}       # id -> InventoryItemPD
var _pristine : Dictionary = {}    # id -> the weapon as its file has it (WP-160, ItemInstances)
var errors : PackedStringArray = []


func _ready() -> void:
	reload()


func reload() -> void:
	_items.clear()
	_pristine.clear()
	errors.clear()
	_scan(ROOT)
	for e in errors:
		push_error("ItemDatabase: " + e)


func _scan(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		errors.append("missing folder " + dir_path)
		return
	dir.list_dir_begin()
	var f := dir.get_next()
	while f != "":
		var path := dir_path + "/" + f
		if dir.current_is_dir():
			if !f.begins_with("."):
				_scan(path)
		else:
			# Exported builds list "x.tres.remap"; load by the original name.
			var file := f.trim_suffix(".remap")
			if file.ends_with(".tres") or file.ends_with(".res"):
				_add(dir_path + "/" + file)
		f = dir.get_next()


func _add(path: String) -> void:
	var item := load(path)
	var data = EFT.of(item)
	if data == null:
		errors.append("%s has no EFTItemData (metadata 'eft')" % path)
		return
	if !EFT.is_valid_id(data.id):
		errors.append("%s: invalid id '%s' (snake_case)" % [path, data.id])
		return
	if !EFT.CATEGORIES.has(data.category):
		errors.append("%s: unknown category '%s'" % [path, data.category])
	if _items.has(data.id):
		errors.append("duplicate id '%s' in %s and %s" % [data.id, _items[data.id].resource_path, path])
		return
	_items[data.id] = item
	if Instances.is_per_item(item):
		_pristine[data.id] = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)


func has_item(id: StringName) -> bool:
	return _items.has(id)


## The item resource for [param id], or null.
func get_item(id: StringName) -> InventoryItemPD:
	return _items.get(id)


func ids() -> Array:
	return _items.keys()


func all_in_category(category: StringName) -> Array[InventoryItemPD]:
	var out : Array[InventoryItemPD] = []
	for id in _items:
		if EFT.of(_items[id]).category == category:
			out.append(_items[id])
	return out


## The weapon [param id] as its file has it (a template to copy, never handed out), or null (WP-160).
func pristine(id: StringName) -> InventoryItemPD:
	return _pristine.get(id)


## Puts every shared weapon back as its file has it (an old save wrote its wear onto them; WP-160).
func restore_pristine() -> void:
	for id in _pristine:
		var item : InventoryItemPD = _items[id]
		var p : InventoryItemPD = _pristine[id]
		item.charge_current = p.charge_current
		if "secondary_charge" in item:
			item.set("secondary_charge", p.get("secondary_charge"))


## A new inventory slot holding [param quantity] of [param id] (clamped to the stack size). A weapon is its own
## copy, as its file has it (WP-160, ItemInstances).
func make_slot(id: StringName, quantity := 1) -> InventorySlotPD:
	var item := get_item(id)
	if item == null:
		return null
	var slot := InventorySlotPD.new()
	slot.inventory_item = Instances.copy(item) if Instances.is_per_item(item) else item
	slot.quantity = clampi(quantity, 1, item.stack_size if item.is_stackable else 1)
	return slot


## Spawns the item's pickup (its drop_scene) under [param parent] at [param position].
func spawn_pickup(id: StringName, quantity: int, parent: Node, position: Vector3) -> Node3D:
	var slot := make_slot(id, quantity)
	if slot == null or slot.inventory_item.drop_scene == null or String(slot.inventory_item.drop_scene) == "":
		return null
	var node := (load(slot.inventory_item.drop_scene) as PackedScene).instantiate() as Node3D
	node.position = position
	for c in node.find_children("*", "PickupComponent", true, false):
		(c as PickupComponent).slot_data = slot
	parent.add_child(node)
	return node
