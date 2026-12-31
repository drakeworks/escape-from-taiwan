class_name EFTInventoryPD
extends InventoryPD
## Player inventory with a weight limit (WP-012). Same slots and behaviour as COGITO's InventoryPD;
## pickups (including "Take all" from containers) that would exceed [member max_total_weight] are
## refused and reported through [signal pickup_refused]. The limit is set at runtime by EFTCarry.

signal pickup_refused(slot_data: InventorySlotPD, weight_after: float, limit: float)

## Runtime hard limit (kg); INF = unlimited. Not saved: EFTCarry sets it from the player's state.
var max_total_weight := INF
## Weight assumed for items without EFTItemData.
var default_item_weight := 0.5
## Weight carried outside the inventory (equipped items, WP-013); set by EFTCarry.
var external_weight := 0.0
## The player's EFTEquipment (runtime); "using" equipment equips it.
var equipment : Node


static func item_weight(item: Resource, fallback: float) -> float:
	var d := EFTItemData.of(item)
	return d.weight_kg if d else fallback


func slot_weight(slot: InventorySlotPD) -> float:
	if slot == null or slot.inventory_item == null:
		return 0.0
	return item_weight(slot.inventory_item, default_item_weight) * slot.quantity


func total_weight() -> float:
	var w := 0.0
	for s in inventory_slots:
		w += slot_weight(s)
	return w


## True (and [signal pickup_refused] emitted) if adding [param added] kg while removing [param removed]
## kg would go past the limit.
func _refuses(slot_data: InventorySlotPD, added: float, removed := 0.0) -> bool:
	if max_total_weight == INF:
		return false
	var after := total_weight() + external_weight - removed + added
	if after > max_total_weight + 0.0001:
		pickup_refused.emit(slot_data, after, max_total_weight)
		return true
	return false


## Public form of the weight check for other systems (equipping a held item, WP-014).
func refuses_weight(slot_data: InventorySlotPD, added: float, removed := 0.0) -> bool:
	return _refuses(slot_data, added, removed)


func pick_up_slot_data(slot_data: InventorySlotPD) -> bool:
	if slot_data != null and _refuses(slot_data, slot_weight(slot_data)):
		return false
	return super(slot_data)


## Adds an item regardless of weight: used when the inventory UI closes while an item is still held
## on the cursor, so the item is never lost.
func force_pick_up_slot_data(slot_data: InventorySlotPD) -> bool:
	return super.pick_up_slot_data(slot_data)


## Inventory UI: placing the held stack into a slot (merging, or swapping with the slot's stack).
func drop_slot_data(grabbed: InventorySlotPD, index: int) -> InventorySlotPD:
	var existing := inventory_slots[index]
	var removed := 0.0
	if existing and !existing.can_fully_merge_with(grabbed):
		removed = slot_weight(existing)
	if _refuses(grabbed, slot_weight(grabbed), removed):
		return grabbed
	return super(grabbed, index)


## Inventory UI: placing one unit of the held stack into a slot.
func drop_single_slot_data(grabbed: InventorySlotPD, index: int) -> InventorySlotPD:
	if grabbed and grabbed.inventory_item and _refuses(grabbed, item_weight(grabbed.inventory_item, default_item_weight)):
		return grabbed
	return super(grabbed, index)


## Using equipment (backpack, weapons) equips it (WP-013); everything else uses COGITO's behaviour.
func use_slot_data(index: int):
	if index >= 0 and index < inventory_slots.size():
		ItemInstances.own(inventory_slots[index])   # WP-160: a shared weapon becomes its own copy before use
	if equipment and equipment.has_method("handle_use") and equipment.handle_use(index):
		return
	super(index)
