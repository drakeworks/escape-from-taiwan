class_name EquipmentPD
extends Resource
## The player's equipment (WP-013, D-032): named slots with the category and tag an item needs, and
## the four quick-slot bindings. Saved with the player (EFTEquipment is the save provider).
## Equipped items are not in the inventory; their weight is added by EFTCarry.

## Slot definitions, in the order of [member slots]. An item fits a slot when its EFTItemData has the
## slot's category and tag.
const SLOT_DEFS := [
	{"name": &"melee", "category": &"weapon", "tag": &"melee"},
	{"name": &"long_gun", "category": &"weapon", "tag": &"long_gun"},
	{"name": &"sidearm", "category": &"weapon", "tag": &"sidearm"},
	{"name": &"backpack", "category": &"clothing", "tag": &"back"},
	{"name": &"body_armour", "category": &"clothing", "tag": &"armour"},
	{"name": &"light", "category": &"tool", "tag": &"light"},
	{"name": &"top", "category": &"clothing", "tag": &"top"},       # WP-091: jackets, a hoodie (Clothing)
	{"name": &"gloves", "category": &"clothing", "tag": &"hands"},  # WP-091
]
const QUICK_SLOTS := 4

## One entry per SLOT_DEFS entry; null = empty.
@export var slots : Array[InventorySlotPD] = []
## Item keys bound to quick slots 1-4 ("" = unbound). See [method key_of].
@export var quick_keys : PackedStringArray = PackedStringArray()


func ensure_size() -> void:
	if slots.size() != SLOT_DEFS.size():
		slots.resize(SLOT_DEFS.size())
	if quick_keys.size() != QUICK_SLOTS:
		quick_keys.resize(QUICK_SLOTS)


static func slot_names() -> Array[StringName]:
	var out : Array[StringName] = []
	for d in SLOT_DEFS:
		out.append(d.name)
	return out


static func slot_index(slot_name: StringName) -> int:
	for i in SLOT_DEFS.size():
		if SLOT_DEFS[i].name == slot_name:
			return i
	return -1


## The slot [param item] fits, or &"" if it is not equipment.
static func slot_for_item(item: Resource) -> StringName:
	var d := EFTItemData.of(item)
	if d == null:
		return &""
	for def in SLOT_DEFS:
		if d.category == def.category and def.tag in d.tags:
			return def.name
	return &""


## Stable key for quick-slot bindings: the EFT item id, or the resource path for COGITO items.
static func key_of(item: Resource) -> String:
	if item == null:
		return ""
	var d := EFTItemData.of(item)
	return String(d.id) if d else item.resource_path


func get_slot(slot_name: StringName) -> InventorySlotPD:
	var i := slot_index(slot_name)
	return slots[i] if i >= 0 and i < slots.size() else null


func get_item(slot_name: StringName) -> InventoryItemPD:
	var s := get_slot(slot_name)
	return s.inventory_item if s else null


func total_weight(fallback_kg: float) -> float:
	var w := 0.0
	for s in slots:
		if s and s.inventory_item:
			w += EFTInventoryPD.item_weight(s.inventory_item, fallback_kg) * s.quantity
	return w


func carry_bonus_kg() -> float:
	var b := 0.0
	for s in slots:
		var d := EFTItemData.of(s.inventory_item) if s else null
		if d:
			b += d.carry_bonus_kg
	return b


func extra_slots() -> int:
	var n := 0
	for s in slots:
		var d := EFTItemData.of(s.inventory_item) if s else null
		if d:
			n += d.extra_slots
	return n
