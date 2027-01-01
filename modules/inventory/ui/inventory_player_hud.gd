extends PlayerHudManager
class_name InventoryPlayerHud
## Player HUD with COGITO's inventory interface, hotbar, external inventories (containers) and item drop.
## Expects an [InventoryPlayer]. If the scene also contains a "WieldableHud" panel and the player's
## interaction component emits [code]updated_wieldable_data[/code] (wieldables module), it is wired up too.

signal show_inventory
signal hide_inventory

@onready var inventory_interface = $InventoryInterface
## Optional wieldable HUD panel (wieldables module).
@onready var wieldable_hud: Control = get_node_or_null("MarginContainer_BottomUI/WieldableHud")

var is_inventory_open : bool = false
## This sets how far away from the player dropped items appear. 0 = items appear on the tip of the player interaction raycast. Negative values mean closer, positive values mean further away that this.
@export var item_drop_distance_offset : float = -1


func _ready():
	super()
	if player == null:
		return
	if wieldable_hud:
		wieldable_hud.hide()
	# Fill inventory HUD with player inventory
	inventory_interface.set_player_inventory_data(player.inventory_data)
	inventory_interface.hot_bar_inventory.set_inventory_data(player.inventory_data)

	player.toggle_inventory_interface.connect(toggle_inventory_interface)
	player.menu_pressed.connect(_on_menu_pressed)
	var pic = player.player_interaction_component
	if wieldable_hud and pic.has_signal("updated_wieldable_data"):
		pic.updated_wieldable_data.connect(_on_update_wieldable_data)

	connect_to_external_inventories.call_deferred()


# EFT (WP-164, KI-029): containers made while playing (the bag after a death, outposts) are connected as they
# join the tree, not only when the HUD starts or a save loads. Connected on entering the tree, so a HUD taken
# out and put back keeps listening.
func _enter_tree() -> void:
	if !get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.connect(_on_node_added)


func _exit_tree() -> void:
	if get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)
	# A level's containers can leave the tree after the HUD (a scene change with one open): stop watching.
	if is_instance_valid(_watched_owner) and _watched_owner.tree_exiting.is_connected(_watch_cb):
		_watched_owner.tree_exiting.disconnect(_watch_cb)
	_watched_owner = null


func _on_node_added(node: Node) -> void:
	if node.has_signal(&"toggle_inventory"):
		_connect_external.call_deferred(node)   # its group is set in its _ready, after node_added


func _connect_external(node) -> void:   # untyped: the node may be freed before this deferred call
	if is_instance_valid(node) and node.is_inside_tree() and node.is_in_group("external_inventory") \
			and !node.is_connected("toggle_inventory", toggle_inventory_interface):
		node.toggle_inventory.connect(toggle_inventory_interface)


## EFT (WP-164, KI-029): the open container left the tree (freed, or its region unloaded): close the
## screen while the container is still valid, so nothing later reaches a freed container.
func _on_external_owner_exiting(owner_node: Node) -> void:
	if _watched_owner == owner_node:
		owner_node.tree_exiting.disconnect(_watch_cb)
		_watched_owner = null
	if inventory_interface.external_inventory_owner != owner_node:
		return
	if !is_inside_tree():   # the whole scene is going: let go without touching the viewport
		inventory_interface.clear_external_inventory()
		return
	if inventory_interface.is_inventory_open:
		toggle_inventory_interface(owner_node)
	else:
		inventory_interface.clear_external_inventory()


var _watched_owner : Node
var _watch_cb : Callable


func _watch_owner(owner_node: Node) -> void:
	if _watched_owner == owner_node:
		return
	if is_instance_valid(_watched_owner) and _watched_owner.tree_exiting.is_connected(_watch_cb):
		_watched_owner.tree_exiting.disconnect(_watch_cb)
	_watched_owner = owner_node
	_watch_cb = _on_external_owner_exiting.bind(owner_node)
	owner_node.tree_exiting.connect(_watch_cb)


func connect_to_external_inventories(): # Grabbing external inventories in scene.
	for node in get_tree().get_nodes_in_group("external_inventory"):
		if !node.is_connected("toggle_inventory",toggle_inventory_interface):
			node.toggle_inventory.connect(toggle_inventory_interface)


func _on_player_state_load():
	inventory_interface.set_player_inventory_data(player.inventory_data)
	inventory_interface.hot_bar_inventory.set_inventory_data(player.inventory_data)
	connect_to_external_inventories()


func _on_input_device_change(_device, _device_index):
	var drop_hint = get_node_or_null("InventoryInterface/InfoPanel/MarginContainer/VBoxContainer/HBoxDrop")
	if drop_hint == null:
		return
	if _device == "keyboard":
		drop_hint.hide()
	else:
		drop_hint.show()


# Menu/ESC while the inventory is open closes it.
func _on_menu_pressed(_pic) -> void:
	if inventory_interface.is_inventory_open:
		toggle_inventory_interface()


func toggle_inventory_interface(external_inventory_owner = null):
	if !inventory_interface.is_inventory_open:
		inventory_interface.open_inventory()
		_on_external_ui_toggle(true)
		if external_inventory_owner:
			external_inventory_owner.open()
		show_inventory.emit()
	else:
		inventory_interface.close_inventory()
		if external_inventory_owner:
			external_inventory_owner.close()
		_on_external_ui_toggle(false)
		hide_inventory.emit()

	if external_inventory_owner and inventory_interface.is_inventory_open:
		inventory_interface.set_external_inventory(external_inventory_owner)
		_watch_owner(external_inventory_owner)   # EFT (WP-164)
	else:
		inventory_interface.clear_external_inventory()
	is_inventory_open = inventory_interface.is_inventory_open


func _step_aside(screen: bool) -> void:
	super(screen)
	inventory_interface.hot_bar_inventory.visible = !screen
	var bottom := get_node_or_null(^"MarginContainer_BottomUI") as Control      # (what he holds)
	if bottom:
		bottom.visible = !screen


# Updating HUD wieldable data, used for stuff like flashlight battery charge, ammo display, etc
func _on_update_wieldable_data(passed_wieldable_item, passed_ammo_in_inventory: int, passed_ammo_item):
	if passed_wieldable_item:
		wieldable_hud.show()
		wieldable_hud.update_wieldable_data(passed_wieldable_item, passed_ammo_in_inventory, passed_ammo_item)
	else:
		wieldable_hud.hide()


# On Inventory UI Item Drop
func _on_inventory_interface_drop_slot_data(slot_data: InventorySlotPD):
	var scene_to_drop = load(slot_data.inventory_item.drop_scene)
	Audio.play_sound(slot_data.inventory_item.sound_drop)
	var dropped_item = scene_to_drop.instantiate()
	dropped_item.position = player.player_interaction_component.get_drop_point(item_drop_distance_offset)
	dropped_item.find_interaction_nodes()
	for node in dropped_item.interaction_nodes:
		if node.has_method("get_item_type"):
			node.slot_data = slot_data
	get_parent().add_child(dropped_item)
