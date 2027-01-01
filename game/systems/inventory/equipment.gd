class_name EFTEquipment
extends Node
## Equipment and quick-use slots of the EFT player (WP-013, D-032); child node "Equipment".
## - Equip moves an item from the inventory into its slot (swapping with what was there); unequip
##   moves it back. A backpack adds its carry bonus and inventory slots while equipped.
## - Quick slots 1-4 are bound to items (by key, so stacks and saves keep working). Pressing one uses a
##   consumable, wields a wieldable, or equips equipment. Unbound quick slots keep COGITO's hotbar
##   behaviour (use inventory slot 1-4).
## - Saves with the player (save key "equipment", applied after the inventory).

signal equipment_changed(slot: StringName, item: InventoryItemPD)
signal quick_slots_changed()

const QUICK_ACTIONS : Array[StringName] = [&"quickslot_1", &"quickslot_2", &"quickslot_3", &"quickslot_4"]

var data := EquipmentPD.new()
var player : InventoryPlayer


func _ready() -> void:
	data.ensure_size()
	CogitoSceneManager.register_save_provider(self)


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)


## Called by the player once its inventory and carry component are ready.
func setup(p: InventoryPlayer) -> void:
	player = p
	_bind()
	# WP-160: after a load, the player's weapons become copies and the shared ones go back to their files.
	if p.has_signal(&"player_state_loaded") and !p.is_connected(&"player_state_loaded", _settle_items):
		p.player_state_loaded.connect(_settle_items)


func _settle_items() -> void:
	if is_instance_valid(player):
		ItemInstances.settle(player)


func _inventory() -> InventoryPD:
	return player.inventory_data if player else null


func _carry() -> EFTCarry:
	return player.get_node_or_null("Carry") as EFTCarry if player else null


func _bind() -> void:
	var inv := _inventory()
	if inv is EFTInventoryPD:
		(inv as EFTInventoryPD).equipment = self
	var c := _carry()
	if c:
		c.equipment = data
		c.carry_bonus_kg = data.carry_bonus_kg() # refreshes


func _hint(text: String) -> void:
	if player and player.player_interaction_component:
		player.player_interaction_component.send_hint(null, text)


#region Equip / unequip
## Equips the item in inventory slot [param index]. Returns false (with a hint) if it is not equipment
## or the inventory cannot take the swap.
func equip_from_inventory(index: int) -> bool:
	var inv := _inventory()
	if inv == null or index < 0 or index >= inv.inventory_slots.size() or inv.inventory_slots[index] == null:
		return false
	var incoming : InventorySlotPD = inv.inventory_slots[index]
	ItemInstances.own(incoming)   # WP-160: a shared weapon becomes its own copy before it is equipped
	var slot_name := EquipmentPD.slot_for_item(incoming.inventory_item)
	if slot_name == &"":
		_hint("%s can't be equipped." % incoming.inventory_item.name)
		return false
	var i := EquipmentPD.slot_index(slot_name)
	var outgoing : InventorySlotPD = data.slots[i]
	var old_extra := data.extra_slots()
	if outgoing:
		_put_away_if_wielded(outgoing.inventory_item)
	inv.inventory_slots[index] = outgoing
	data.slots[i] = incoming
	if !_resize_inventory(old_extra, data.extra_slots(), 0):
		data.slots[i] = outgoing
		inv.inventory_slots[index] = incoming
		_hint("No room to swap out %s." % outgoing.inventory_item.name)
		return false
	_changed(slot_name)
	_hint("Equipped %s." % incoming.inventory_item.name)
	return true


## Inventory screen (WP-014): equips the stack held on the cursor. Returns what the cursor holds next:
## the previously equipped item (or null), or [param held] itself if it cannot be equipped.
func equip_held(held: InventorySlotPD) -> InventorySlotPD:
	if held == null or held.inventory_item == null:
		return held
	ItemInstances.own(held)   # WP-160
	var slot_name := EquipmentPD.slot_for_item(held.inventory_item)
	if slot_name == &"":
		_hint("%s can't be equipped." % held.inventory_item.name)
		return held
	var i := EquipmentPD.slot_index(slot_name)
	var outgoing : InventorySlotPD = data.slots[i]
	var inv := _inventory()
	# A held item is not carried; equipping it adds its weight (and frees the outgoing item's).
	if inv is EFTInventoryPD:
		var e := inv as EFTInventoryPD
		if e.refuses_weight(held, e.slot_weight(held), e.slot_weight(outgoing)):
			return held
	var old_extra := data.extra_slots()
	if outgoing:
		_put_away_if_wielded(outgoing.inventory_item)
	data.slots[i] = held
	if !_resize_inventory(old_extra, data.extra_slots(), 0):
		data.slots[i] = outgoing
		_hint("No room to swap out %s." % outgoing.inventory_item.name)
		return held
	_changed(slot_name)
	_hint("Equipped %s." % held.inventory_item.name)
	return outgoing


## Moves the item in [param slot_name] back to the inventory. Returns false if there is no room.
func unequip(slot_name: StringName) -> bool:
	var i := EquipmentPD.slot_index(slot_name)
	var inv := _inventory()
	if i < 0 or inv == null or data.slots[i] == null:
		return false
	var outgoing : InventorySlotPD = data.slots[i]
	var old_extra := data.extra_slots()
	data.slots[i] = null
	if !_resize_inventory(old_extra, data.extra_slots(), 1):
		data.slots[i] = outgoing
		_hint("No room in the inventory for %s." % outgoing.inventory_item.name)
		return false
	_put_away_if_wielded(outgoing.inventory_item)
	inv.inventory_slots[inv.inventory_slots.find(null)] = outgoing
	_changed(slot_name)
	return true


## Moves the inventory from (base + [param old_extra]) to (base + [param new_extra]) slots. Items in
## removed slots move into free slots; [param reserve] free slots must remain. Returns false (and
## changes nothing) if that is impossible.
func _resize_inventory(old_extra: int, new_extra: int, reserve: int) -> bool:
	var inv := _inventory()
	var size := inv.inventory_slots.size()
	var new_size := size - old_extra + new_extra
	var moving : Array[InventorySlotPD] = []
	for k in range(new_size, size):
		if inv.inventory_slots[k]:
			moving.append(inv.inventory_slots[k])
	var free := 0
	for k in mini(new_size, size):
		if inv.inventory_slots[k] == null:
			free += 1
	free += maxi(new_size - size, 0)
	if free - moving.size() < reserve:
		return false
	inv.inventory_slots.resize(new_size)
	for s in moving:
		inv.inventory_slots[inv.inventory_slots.find(null)] = s
	return true


## Destroys [param item] (a broken weapon, WP-018): puts it away if wielded and removes it from its
## equipment slot or, failing that, from the inventory. Returns true if found.
func destroy_item(item: InventoryItemPD) -> bool:
	_put_away_if_wielded(item)
	for i in data.slots.size():
		var s : InventorySlotPD = data.slots[i]
		if s and s.inventory_item == item:
			data.slots[i] = null
			_changed(EquipmentPD.SLOT_DEFS[i].name)
			return true
	var inv := _inventory()
	for k in inv.inventory_slots.size():
		var s2 : InventorySlotPD = inv.inventory_slots[k]
		if s2 and s2.inventory_item == item:
			inv.inventory_slots[k] = null
			inv.force_inventory_update()
			return true
	return false


func _put_away_if_wielded(item: InventoryItemPD) -> void:
	if item and item.is_being_wielded and player and player.player_interaction_component.has_method("change_wieldable_to"):
		player.player_interaction_component.change_wieldable_to(null)


func _changed(slot_name: StringName) -> void:
	var c := _carry()
	if c:
		c.carry_bonus_kg = data.carry_bonus_kg()
	_inventory().force_inventory_update()
	equipment_changed.emit(slot_name, data.get_item(slot_name))
#endregion


#region Quick slots
## Binds [param item] to quick slot [param index] (0-3); null clears it. An item is bound to one slot.
func bind_quick(index: int, item: Resource) -> void:
	var key := EquipmentPD.key_of(item)
	for k in EquipmentPD.QUICK_SLOTS:
		if key != "" and data.quick_keys[k] == key:
			data.quick_keys[k] = ""
	data.quick_keys[index] = key
	quick_slots_changed.emit()


func quick_key(index: int) -> String:
	return data.quick_keys[index]


func _input(event: InputEvent) -> void:
	if player == null or player.is_dead or player.is_showing_ui or player.is_movement_paused:
		return
	for k in QUICK_ACTIONS.size():
		# Released, like COGITO's hotbar; bound slots consume the event so the hotbar does not also act.
		if data.quick_keys[k] != "" and event.is_action_released(QUICK_ACTIONS[k]):
			use_quick(k)
			get_viewport().set_input_as_handled()
			return


## Uses quick slot [param index]: equipment first (wield/put away), then the inventory (use, wield or
## equip). Returns true if something happened.
func use_quick(index: int) -> bool:
	var key := data.quick_keys[index]
	if key == "":
		return false
	for i in data.slots.size():
		var s : InventorySlotPD = data.slots[i]
		if s and EquipmentPD.key_of(s.inventory_item) == key:
			if s.inventory_item is WieldableItemPD:
				return ItemInstances.own(s).use(player)
			_hint("%s is already equipped." % s.inventory_item.name)
			return false
	var inv := _inventory()
	for k in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[k]
		if s and EquipmentPD.key_of(s.inventory_item) == key:
			inv.use_slot_data(k)
			return true
	_hint("Quick slot %d: item not carried." % (index + 1))
	return false


## Called by EFTInventoryPD.use_slot_data: equips equipment instead of "using" it, and wields an
## equippable wieldable after equipping it. Returns true if handled.
func handle_use(index: int) -> bool:
	var inv := _inventory()
	var s : InventorySlotPD = inv.inventory_slots[index]
	if s == null or EquipmentPD.slot_for_item(s.inventory_item) == &"":
		return false
	var item : InventoryItemPD = ItemInstances.own(s)   # WP-160: the copy is what gets equipped and wielded
	if equip_from_inventory(index) and item is WieldableItemPD:
		_wield_when_ready(item)
	return true


## Takes out [param item] once the interaction component has finished putting the previous wieldable
## away (equipping into an occupied slot swaps, and COGITO ignores take_out during a change).
func _wield_when_ready(item: InventoryItemPD) -> void:
	var pic = player.player_interaction_component if player else null
	var waited := 0.0
	while pic and pic.get("is_changing_wieldables") and waited < 3.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
	if !item.is_being_wielded:
		item.use(player)
#endregion


## A game saved before there was a torch (WP-246), past the morning it is found on: he took it. (The chapters to begin from are such saves.)
func _torch_for_old_save() -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	if is_instance_valid(player) and mm and mm.get_flag("a1_fever_done", false) and Torch.give(player):
		mm.set_flag("torch_flat", true)


#region Save provider
func get_save_key() -> String:
	return "equipment"


## After the inventory (priority 0), so the loaded inventory gets bound.
func get_save_priority() -> int:
	return 1


## {"data": EquipmentPD, "charges": {slot: charge}}. Equipped items are shared item resources, so their
## charge (weapon durability, battery) is saved here; COGITO's wieldables provider only covers the
## inventory (WP-041). Older saves stored the EquipmentPD alone; both load.
func get_save_data() -> Variant:
	var charges := {}
	for n in EquipmentPD.slot_names():
		var item := data.get_item(n)
		if item and "charge_current" in item:
			charges[String(n)] = float(item.charge_current)
		if item and "secondary_charge" in item:
			charges[String(n) + ":secondary"] = int(item.secondary_charge)
	var torch := Torch.of(player)
	return {"data": data, "charges": charges, "torch_on": torch != null and torch.on}


func apply_save_data(d: Variant) -> void:
	var charges := {}
	var lit := false
	if d is Dictionary:
		lit = bool(d.get("torch_on", false))
		if !d.has("torch_on"):
			_torch_for_old_save.call_deferred()
		charges = d.get("charges", {})
		d = d.get("data")
	if d is EquipmentPD:
		data = d
		data.ensure_size()
		_bind()
		for sl in data.slots:
			ItemInstances.own(sl)   # WP-160: an old save's equipped weapons were shared; the charges below land on copies
		for n in charges:
			if String(n).ends_with(":secondary"):
				var it2 := data.get_item(StringName(String(n).trim_suffix(":secondary")))
				if it2 and "secondary_charge" in it2:
					it2.secondary_charge = int(charges[n])
				continue
			var item := data.get_item(StringName(n))
			if item and "charge_current" in item:
				item.charge_current = float(charges[n])
		for n in EquipmentPD.slot_names():
			equipment_changed.emit(n, data.get_item(n))
		quick_slots_changed.emit()
		if Torch.of(player):
			Torch.of(player).set_quietly(lit and data.get_item(Torch.SLOT) != null)
#endregion
