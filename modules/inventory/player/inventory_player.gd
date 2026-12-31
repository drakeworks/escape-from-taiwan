extends PlayerController
class_name InventoryPlayer
## PlayerController with an inventory (COGITO's InventoryPD).
##
## Adds [member inventory_data], the "inventory" input action, item requirement checks used by
## doors/switches/buttons ([method try_use_required_item]) and saves the inventory with the player.
## Use this script on your player scene to enable the inventory module.

signal toggle_inventory_interface()

## Inventory resource that stores the player inventory.
@export var inventory_data : InventoryPD


## WP-163 (D-235): the inventory set in the player scene is one resource file. Even as a local-to-scene copy its
## slot array stayed shared (Godot copies arrays by reference), so a new game in the same session began with the
## last game's items. Each player takes its own deep copy as it enters the tree, before anything binds to it.
var _own_inventory := false


func _enter_tree() -> void:
	if inventory_data and !_own_inventory:
		inventory_data = inventory_data.duplicate(true)
		# An array's deep copy keeps the same slot resources: starting items would still be shared (WP-176's check).
		var slots := inventory_data.inventory_slots
		for i in slots.size():
			if slots[i]:
				slots[i] = (slots[i] as Resource).duplicate()
		_own_inventory = true


func _ready() -> void:
	super()
	CogitoSceneManager.register_save_provider(self)


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)


func _handle_extra_input(event: InputEvent) -> void:
	# Opens/closes Inventory if Inventory button is pressed
	if event.is_action_pressed("inventory") and !is_dead:
		var hud = get_node_or_null(player_hud)
		var inventory_open : bool = hud != null and "inventory_interface" in hud and hud.inventory_interface.is_inventory_open
		if !is_showing_ui: #Making sure no external UI is open.
			toggle_inventory_interface.emit()
		elif inventory_open: #Making sure Inventory is open, and if yes, close it.
			toggle_inventory_interface.emit()


## Looks for [param item] in the inventory. If found, sends a hint, discards it if the item says so, and returns true.
func try_use_required_item(item: Resource, interaction_component: PlayerInteractionComponent) -> bool:
	if inventory_data == null or item == null:
		return false
	for slot_data in inventory_data.inventory_slots:
		if slot_data != null and slot_data.inventory_item == item:
			interaction_component.send_hint(null, str(item.get("name")) + " used.")
			if slot_data.inventory_item.discard_after_use:
				inventory_data.remove_slot_data(slot_data)
			return true
	return false


#region Save provider (see CogitoSceneManager.register_save_provider)
func get_save_key() -> String:
	return "inventory"


func get_save_priority() -> int:
	return 0


func get_save_data() -> Variant:
	return inventory_data


func apply_save_data(data: Variant) -> void:
	if data is InventoryPD:
		inventory_data = data
		inventory_data.force_inventory_update()
#endregion
