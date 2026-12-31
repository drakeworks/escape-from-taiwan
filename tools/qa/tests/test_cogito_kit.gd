extends "res://tools/qa/test_case.gd"
## Regression for the optional modules after decoupling: COGITO's player (InventoryPlayer +
## WieldablePlayerInteractionComponent) and HUD (InventoryPlayerHud) in an original demo scene.
## Pick up an item, use the inventory toggle, save/load the inventory and quests through providers,
## equip a wieldable.

func _count_items(inv) -> int:
	var n := 0
	for slot in inv.inventory_slots:
		if slot != null and slot.inventory_item != null:
			n += slot.quantity
	return n


func run() -> void:
	CogitoSceneManager.delete_save_slot("qa_kit")
	var scene := await open_scene("res://modules/cogito_kit/demo_scenes/COGITO_02_SceneTransitionsA.tscn")
	var p := find_player()
	await frames(10)
	check(p is InventoryPlayer, "COGITO kit player uses InventoryPlayer")
	check(p.player_interaction_component is WieldablePlayerInteractionComponent, "COGITO kit player uses the wieldable interaction component")
	check(p.get_attribute("health") != null and p.get_attribute("sanity") != null, "kit attributes found (health, sanity...)")
	var hud = scene.get_node("Player_HUD")
	check(hud is InventoryPlayerHud, "COGITO kit HUD uses InventoryPlayerHud")
	check(CogitoSceneManager.get_save_providers().size() >= 3, "inventory, wieldables and quests registered as save providers (%d)" % CogitoSceneManager.get_save_providers().size())

	# Pick up the health potion.
	var potion := scene.get_node("HealthPotion") as Node3D
	var before := _count_items(p.inventory_data)
	place_player(p, potion.global_position + Vector3(0, 0.6, 1.4), potion.global_position)
	await frames(5)
	check(p.player_interaction_component.object_detected, "potion detected")
	tap("interact")
	await frames(5)
	check(_count_items(p.inventory_data) == before + 1, "picking up adds the item to the inventory (%d -> %d)" % [before, _count_items(p.inventory_data)])
	check(!is_instance_valid(potion), "pickup removed from the world")

	# Inventory UI toggles.
	tap("inventory")
	await frames(3)
	check(hud.inventory_interface.is_inventory_open and p.is_showing_ui, "inventory action opens the inventory UI")
	tap("menu")
	await frames(3)
	check(!hud.inventory_interface.is_inventory_open and !p.is_showing_ui, "menu action closes the inventory (no pause menu)")
	check(!get_tree().paused, "pause menu not opened while closing the inventory")

	# Quests + inventory through save providers.
	var quest : CogitoQuest = load("res://modules/quests/Quests/QuestA.tres")
	CogitoQuestManager.start_quest(quest)
	check(CogitoQuestManager.active.is_quest_inside(quest), "quest started")
	var items_saved := _count_items(p.inventory_data)
	CogitoSceneManager.save_game("qa_kit")
	var st := CogitoPlayerState.load_from_slot("qa_kit")
	check(st.extension_data.has("inventory") and st.extension_data.has("quests") and st.extension_data.has("wieldables"), "module data stored under provider keys")
	# Empty the inventory and quests, then load.
	for i in p.inventory_data.inventory_slots.size():
		p.inventory_data.inventory_slots[i] = null
	CogitoQuestManager.active.clear_group()
	check(_count_items(p.inventory_data) == 0, "inventory cleared")
	CogitoSceneManager.load_game("qa_kit")
	await frames(10)
	p = find_player()
	check(_count_items(p.inventory_data) == items_saved, "inventory restored from the save (%d items)" % _count_items(p.inventory_data))
	check(CogitoQuestManager.active.quests.size() == 1, "active quest restored from the save")

	# Equip a wieldable from the inventory.
	var wpic : WieldablePlayerInteractionComponent = p.player_interaction_component
	var new_slot := InventorySlotPD.new()
	new_slot.inventory_item = load("res://modules/wieldables/items/Cogito_Flashlight.tres")
	new_slot.quantity = 1
	check(p.inventory_data.pick_up_slot_data(new_slot), "wieldable added to the inventory")
	var flashlight = null
	for slot in p.inventory_data.inventory_slots:
		if slot and slot.inventory_item is WieldableItemPD:
			flashlight = slot.inventory_item
			break
	check(flashlight != null, "a wieldable item is in the inventory")
	if flashlight:
		flashlight.use(p)
		await seconds(1.5)
		check(wpic.is_wielding and wpic.equipped_wieldable_item == flashlight, "using a wieldable item equips it")
		# Carrying is refused while wielding (core hook can_start_carrying).
		check(!wpic.can_start_carrying(), "carrying blocked while wielding")

	CogitoQuestManager.active.clear_group()
	CogitoSceneManager.delete_save_slot("qa_kit")
