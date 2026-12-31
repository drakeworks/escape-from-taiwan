extends "res://tools/qa/test_case.gd"
## WP-164 (KI-029): containers made while playing open in the inventory screen, and freeing a container
## while its screen is open closes the screen instead of leaving it pointing at a freed node.
## Before the fix a container added after the HUD started was never connected (its search opened nothing).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const BAG_SCENE := "res://game/world/objects/containers/bag.tscn"

var p : EFTPlayer
var hud : Node
var iface : Control


func _bag(item: StringName) -> LootContainer:
	var c := (load(BAG_SCENE) as PackedScene).instantiate() as LootContainer
	c.loot_table = null
	c.slots = 4
	c.inventory_name = "Runtime Bag"
	(p.get_parent() as Node).add_child(c)
	c.remove_from_group("save_object_state")
	c.searched = true
	c.global_position = p.global_position + Vector3(1.0, 0.0, 0.0)
	c.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(item, 1))
	return c


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	hud = p.get_node(p.player_hud)
	iface = hud.inventory_interface

	# A container in the level still opens the screen (COGITO's own hookup).
	var level_box : Node = null
	for n in get_tree().get_nodes_in_group("external_inventory"):
		if n.has_signal(&"toggle_inventory") and n.is_inside_tree():
			level_box = n
			break
	if level_box:
		level_box.toggle_inventory.emit(level_box)
		await frames(3)
		check(iface.is_inventory_open and iface.external_inventory_owner == level_box, "a container in the level opens the screen")
		await tap("inventory")
		await frames(3)
	else:
		check(false, "the region has a container")

	# A container made after the HUD started (KI-029, first half).
	var c := _bag(&"bandage")
	await frames(3)
	check(c.toggle_inventory.is_connected(hud.toggle_inventory_interface), "a container added while playing is connected to the HUD")
	c.toggle_inventory.emit(c)
	await frames(3)
	check(iface.is_inventory_open and iface.external_inventory_owner == c and iface.external_inventory_ui.visible,
		"its search opens the screen with its items (open %s)" % iface.is_inventory_open)

	# Freed while open (KI-029, second half): the screen closes and lets go of it.
	c.queue_free()
	await frames(5)
	check(!iface.is_inventory_open and iface.external_inventory_owner == null and !iface.external_inventory_ui.visible,
		"freeing the open container closes the screen (open %s)" % iface.is_inventory_open)
	await tap("inventory")
	await frames(3)
	check(iface.is_inventory_open and iface.external_inventory_owner == null, "the inventory still opens on its own afterwards")
	await tap("inventory")
	await frames(3)
	check(!iface.is_inventory_open, "and closes")

	# A second runtime container: opened, closed, then freed while closed: nothing reopens, nothing stale.
	var c2 := _bag(&"canned_food")
	await frames(3)
	c2.toggle_inventory.emit(c2)
	await frames(3)
	check(iface.is_inventory_open and iface.external_inventory_owner == c2, "a second runtime container opens")
	await tap("inventory")
	await frames(3)
	c2.queue_free()
	await frames(5)
	check(!iface.is_inventory_open and iface.external_inventory_owner == null, "freeing a closed container leaves the screen closed")

	# The real death flow (WP-176's check of this package): the bag PlayerDeath drops, opened by interacting
	# with it, emptied with Take all, so PlayerDeath frees it while the screen is open.
	var pd : Node = p.get_node_or_null(^"PlayerDeath")
	if pd == null:
		for ch in p.get_children():
			if ch.has_method("_spawn_bag"):
				pd = ch
	check(pd != null, "the player has its death handler")
	if pd:
		pd.bag_data = {"region": pd._region_name(), "pos": [p.global_position.x + 1.0, p.global_position.y, p.global_position.z], "items": [["bandage", 2, null]]}
		pd._spawn_bag()
		await frames(3)
		var bag_c : LootContainer = pd.bag
		check(is_instance_valid(bag_c) and bag_c.toggle_inventory.is_connected(hud.toggle_inventory_interface), "the death bag is connected to the HUD")
		bag_c.interact(p.player_interaction_component)
		await frames(3)
		check(iface.is_inventory_open and iface.external_inventory_owner == bag_c, "interacting with the death bag opens it in the screen")
		iface._on_take_all_pressed()
		await frames(6)
		check(!is_instance_valid(bag_c) and !iface.is_inventory_open and iface.external_inventory_owner == null,
			"Take all empties the bag; it is freed and the screen closes (valid %s, open %s)" % [is_instance_valid(bag_c), iface.is_inventory_open])
	# A container in the level open while the scene changes (the level's nodes leave after the HUD): no script
	# errors (the runner fails on any), and the next scene's screen starts closed.
	if level_box:
		level_box.toggle_inventory.emit(level_box)
		await frames(3)
		check(iface.is_inventory_open and iface.external_inventory_owner == level_box, "a level container is open before the scene changes")
	var old_id := p.get_instance_id()
	CogitoSceneManager.load_next_scene(REGION, "", "temp", CogitoSceneManager.CogitoSceneLoadMode.RESET)
	await wait_until(func(): return !is_instance_id_valid(old_id) and find_player() != null, 60.0)
	await frames(20)
	var p2 := find_player() as EFTPlayer
	var hud2 : Node = p2.get_node(p2.player_hud) if p2 else null
	check(hud2 != null and !hud2.inventory_interface.is_inventory_open, "after the level is unloaded with a container open, the new HUD starts closed")
