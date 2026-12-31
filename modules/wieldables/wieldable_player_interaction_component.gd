extends PlayerInteractionComponent
class_name WieldablePlayerInteractionComponent
## PlayerInteractionComponent with COGITO's wieldable handling (equip/unequip, primary/secondary
## actions, reloading from the player inventory). Requires the inventory module (the player must have
## [code]inventory_data[/code]). This is the code that used to live in the core component.

signal updated_wieldable_data(wielded_item:WieldableItemPD, ammo_in_inventory: int, ammo_item: AmmoItemPD)

var is_changing_wieldables : bool = false #Used to avoid any input acitons while wieldables are being swapped

## List of Wieldable nodes
@export var wieldable_nodes : Array[Node]
# Various variables used for wieldable handling
var equipped_wieldable_item = null
var equipped_wieldable_node = null
var is_wielding : bool


func _ready():
	super()
	CogitoSceneManager.register_save_provider(self)


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)


func _after_interaction(_action: String) -> void:
	if is_wielding:
		equipped_wieldable_item.update_wieldable_data(self)


func _handle_extra_input(event: InputEvent) -> void:
	# Wieldable primary Action Input
	if get_parent().is_movement_paused or get_parent().has_meta(&"in_vehicle"):   # EFT: no weapons while driving (WP-057)
		return
	var free : bool = !get_parent().has_meta(&"hands_busy")   # EFT: the weapon is down while he uses a power (WP-218); letting go still counts
	if is_wielding and free and Input.is_action_just_pressed("action_primary"):
		attempt_action_primary(false)
	if is_wielding and Input.is_action_just_released("action_primary"):
		attempt_action_primary(true)

	if is_wielding and free and Input.is_action_just_pressed("action_secondary"):
		attempt_action_secondary(false)
	if is_wielding and Input.is_action_just_released("action_secondary"):
		attempt_action_secondary(true)

	if is_wielding and free and event.is_action_pressed("reload"):
		if interaction_raycast.is_colliding() and interaction_raycast.get_collider().has_method("interact"):
			return
		else:
			attempt_reload()


func can_start_carrying() -> bool:
	if is_wielding:
		send_hint(null, "Can't carry an object while wielding.")
		return false
	return true


### Wieldable Management
func equip_wieldable(wieldable_item:WieldableItemPD):
	if wieldable_item != null:
		equipped_wieldable_item = wieldable_item #Set Inventory Item reference
		# Set Wieldable node reference. A generic node (e.g. one melee node for all melee weapons,
		# EFT WP-018) can claim items through accepts_item(item).
		var match_node : Node = null
		for wieldable_node in wieldable_nodes:
			if wieldable_node.item_reference == equipped_wieldable_item:
				match_node = wieldable_node
				break
		if match_node == null:
			for wieldable_node in wieldable_nodes:
				if wieldable_node.has_method("accepts_item") and wieldable_node.accepts_item(equipped_wieldable_item):
					wieldable_node.set_item(equipped_wieldable_item)
					match_node = wieldable_node
					break
		for wieldable_node in wieldable_nodes:
			if wieldable_node == match_node:
				equipped_wieldable_node = wieldable_node
				print("PIC: Found ", equipped_wieldable_item.name, " in wieldable node array: ", wieldable_node.name)
				equipped_wieldable_node.equip(self)
				is_wielding = true
				await get_tree().create_timer(equipped_wieldable_node.animation_player.current_animation_length).timeout
				is_changing_wieldables = false
	else:
		is_changing_wieldables = false


func change_wieldable_to(next_wieldable: InventoryItemPD):
	is_changing_wieldables = true
	if equipped_wieldable_item != null:
		equipped_wieldable_item.is_being_wielded = false
		if equipped_wieldable_node != null:
			equipped_wieldable_node.unequip()
			if equipped_wieldable_node.animation_player.is_playing(): #Wait until unequip animation finishes.
				await get_tree().create_timer(equipped_wieldable_node.animation_player.current_animation_length).timeout
	equipped_wieldable_item = null
	equipped_wieldable_node = null
	is_wielding = false
	equip_wieldable(next_wieldable)


func attempt_action_primary(is_released:bool):
	if is_changing_wieldables: #Block action if currently in the process of changing wieldables
		return
	if equipped_wieldable_node == null:
		print("Nothing equipped, but is_wielding was true. This shouldn't happen!")
		return
	if equipped_wieldable_item.charge_current == 0:
		send_hint(null, equipped_wieldable_item.name + " is out of ammo.")
	else:
		equipped_wieldable_node.action_primary(equipped_wieldable_item, is_released)


func attempt_action_secondary(is_released:bool):
	if is_changing_wieldables: #Block action if currently in the process of changing wieldables
		return
	if equipped_wieldable_node == null:
		print("Nothing equipped, but is_wielding was true. This shouldn't happen!")
		return
	else:
		equipped_wieldable_node.action_secondary(is_released)


func attempt_reload():
	var inventory = get_parent().inventory_data
	# Some safety checks if reload should even be triggered.
	if inventory == null:
		print("Player inventory was null!")
		return

	if equipped_wieldable_node.animation_player.is_playing():
		print("Can't interrupt current action / animation")
		return

	var ammo_needed : int = abs(equipped_wieldable_item.charge_max - equipped_wieldable_item.charge_current)
	if ammo_needed <= 0:
		print("Wieldable is fully charged.")
		return

	if equipped_wieldable_item.get_item_amount_in_inventory(equipped_wieldable_item.ammo_item_name) <= 0:
		print("You have no ammo for this wieldable.")
		return

	if !equipped_wieldable_node.animation_player.is_playing(): #Make sure reload isn't interrupting another animation.
		equipped_wieldable_node.reload()

		while ammo_needed > 0:
			if equipped_wieldable_item.get_item_amount_in_inventory(equipped_wieldable_item.ammo_item_name) <=0:
				print("No more ammo in inventory.")
				break
			for slot in inventory.inventory_slots:
				if slot != null and slot.inventory_item.name == equipped_wieldable_item.ammo_item_name and ammo_needed > 0:
					inventory.remove_item_from_stack(slot)
					ammo_needed -= slot.inventory_item.reload_amount
					if ammo_needed < 0:
						ammo_needed = 0

					equipped_wieldable_item.charge_current += slot.inventory_item.reload_amount
					if equipped_wieldable_item.charge_current > equipped_wieldable_item.charge_max:
						equipped_wieldable_item.charge_current = equipped_wieldable_item.charge_max

					print("RELOAD: Found ", slot.inventory_item.name, ". Removed one and added ", slot.inventory_item.reload_amount, " charge. Still needed: ", ammo_needed)

		inventory.inventory_updated.emit(inventory)
		equipped_wieldable_item.update_wieldable_data(self)


## Kept for wieldable scripts written against COGITO: world point the camera aims at within the wieldable's range.
func Get_Camera_Collision() -> Vector3:
	return get_camera_collision(equipped_wieldable_item.wieldable_range)


func save() -> Dictionary:
	return {
		"equipped_wieldable_item": equipped_wieldable_item,
		"is_wielding": is_wielding,
	}


func set_state():
	if equipped_wieldable_item and is_wielding:
		equip_wieldable(equipped_wieldable_item)
		equipped_wieldable_item.player_interaction_component = self
		equipped_wieldable_item.update_wieldable_data(self)


#region Save provider (see CogitoSceneManager.register_save_provider)
func get_save_key() -> String:
	return "wieldables"


## Applied after the inventory so charges land on the loaded items.
func get_save_priority() -> int:
	return 10


func get_save_data() -> Variant:
	var charges : Array = []
	var inventory = get_parent().inventory_data
	if inventory:
		for item_slot in inventory.inventory_slots:
			if item_slot and item_slot.inventory_item and item_slot.inventory_item.has_method("update_wieldable_data"):
				charges.append(item_slot.inventory_item.save())
	return {"charges": charges, "component_state": save()}


func apply_save_data(data: Variant) -> void:
	if not data is Dictionary:
		return
	var inventory = get_parent().inventory_data
	if inventory:
		for entry in data.get("charges", []):
			if entry == null:
				continue
			for slot in inventory.inventory_slots:
				if slot and slot.inventory_item and slot.inventory_item == entry["resource"]:
					slot.inventory_item.charge_current = entry["charge_current"]
		inventory.force_inventory_update()
	var state : Dictionary = data.get("component_state", {})
	for key in state:
		set(key, state[key])
	set_state()
#endregion
