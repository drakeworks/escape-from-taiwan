extends "res://tools/qa/test_case.gd"
## WP-009: COGITO interactions with the EFT player (inventory + wieldables composition) in the Taipei
## region: switch, button, readable, carrying, pickups into the inventory, locked door + key, container,
## wielding the flashlight (and interacting while wielding), and the Taipei 101 lift buttons.
## The interactables come from tools/qa/fixtures/eft_interaction_fixture.tscn, dropped on Xinyi Rd.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const FIXTURE := "res://tools/qa/fixtures/eft_interaction_fixture.tscn"
const SPOT := Vector3(-60, 0, 75) # Xinyi Rd Sec. 5, open road surface


func _items(p: InventoryPlayer, item_name: String = "") -> int:
	var n := 0
	for slot in p.inventory_data.inventory_slots:
		if slot != null and slot.inventory_item != null and (item_name == "" or slot.inventory_item.name == item_name):
			n += slot.quantity
	return n


## Places the player looking at [param target] and waits until they stand still: after a teleport the
## camera dips on landing, which can move the interaction ray off small targets (buttons).
func _look(p: Node3D, from: Vector3, target: Vector3) -> void:
	place_player(p, from, target)
	var body := p as CharacterBody3D
	await wait_until(func(): return body.is_on_floor() and body.velocity.length() < 0.05, 2.0)
	await frames(10)
	# Re-aim from where the eye ended up after settling.
	place_player(p, p.global_position, target)
	await frames(6)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var p := find_player() as EFTPlayer
	var pic := p.player_interaction_component as WieldablePlayerInteractionComponent
	var hud := region.get_node("Player_HUD")
	check(p != null and pic != null, "EFT player with wieldable interaction component")

	# Drop the fixture onto the road surface.
	var space : PhysicsDirectSpaceState3D = (region as Node3D).get_world_3d().direct_space_state
	var ground : Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(SPOT + Vector3(0, 20, 0), SPOT + Vector3(0, -5, 0)))
	var fx := (load(FIXTURE) as PackedScene).instantiate() as Node3D
	# Position before adding: doors record their closed transform and pickups are physics bodies.
	fx.position = Vector3(SPOT.x, ground.get("position", SPOT).y, SPOT.z)
	region.add_child(fx)
	hud.connect_to_external_inventories()
	await seconds(1.0) # let pickups and boxes settle
	var o := fx.global_position
	var hints := []
	pic.hint_prompt.connect(func(_icon, text): hints.append(text))

	# --- Switch (lamp): detection, prompt, toggle.
	var lamp := fx.get_node("Lamp")
	await _look(p, o + Vector3(0, 0.85, -1.2), o + Vector3(0, 1.2, -3))
	check(pic.object_detected, "lamp detected")
	check(hud.prompt_area.get_child_count() > 0, "HUD shows an interaction prompt")
	var was_on : bool = lamp.is_on
	tap("interact")
	await frames(3)
	check(lamp.is_on != was_on, "interact toggles the lamp")

	# --- Button wired to the lamp.
	var btn := fx.get_node("Button")
	await _look(p, btn.global_position + Vector3(0, -0.2, 1.4), btn.global_position)
	check(pic.object_detected, "button detected")
	var lamp_before : bool = lamp.is_on
	tap("interact")
	await frames(5)
	check(lamp.is_on != lamp_before, "button interacts with its target (lamp)")

	# --- Readable.
	var notice := fx.get_node("Notice")
	var readable : ReadableComponent = notice.get_node("ReadableComponent")
	await _look(p, notice.global_position + Vector3(0, -0.5, 1.5), notice.global_position)
	tap("interact")
	await frames(3)
	check(readable.is_open and p.is_showing_ui and p.is_movement_paused, "readable opens and pauses the player")
	tap("menu")
	await frames(3)
	check(!readable.is_open and !p.is_showing_ui and !get_tree().paused, "menu closes the readable without pausing")

	# --- Carrying.
	var box := fx.get_node("Box") as RigidBody3D
	await wait_until(func(): return box.sleeping or box.linear_velocity.length() < 0.05, 3.0)
	var bpos := box.global_position
	await _look(p, bpos + Vector3(0, 0.6, 1.6), bpos)
	tap("interact2")
	await frames(5)
	check(pic.is_carrying, "interact2 carries the box")
	press("back")
	await seconds(0.7)
	release("back")
	await frames(10)
	check(box.global_position.distance_to(bpos) > 1.0, "carried box follows the player (%.2f m)" % box.global_position.distance_to(bpos))
	tap("interact2")
	await frames(5)
	check(!pic.is_carrying, "interact2 drops the box")

	# --- Pickup into the inventory.
	var potion := fx.get_node("Potion") as Node3D
	var n0 := _items(p)
	await _look(p, potion.global_position + Vector3(0, 0.6, 1.4), potion.global_position)
	check(pic.object_detected, "potion detected")
	tap("interact")
	await frames(5)
	check(_items(p) == n0 + 1 and !is_instance_valid(potion), "potion goes into the EFT inventory")

	# --- Locked door: hint without the key, opens with it.
	var door : CogitoDoor = fx.get_node("Door")
	var door_shape := door.get_node("CollisionShape3D") as Node3D
	await _look(p, door.global_position + Vector3(0, 0.85, 2.6), door_shape.global_position)
	check(pic.object_detected, "door detected")
	tap("interact")
	await frames(5)
	check(door.is_locked and !door.is_open and "Needs the apartment key." in hints, "locked door shows its hint without the key")
	var key_pickup := fx.get_node("KeyPickup") as Node3D
	await _look(p, key_pickup.global_position + Vector3(0, 0.6, 1.0), key_pickup.global_position + Vector3(0, 0.03, 0))
	tap("interact")
	await frames(5)
	check(_items(p, "Key") >= 1 or !is_instance_valid(key_pickup), "key picked up")
	await _look(p, door.global_position + Vector3(0, 0.85, 2.6), door_shape.global_position)
	tap("interact")
	await frames(5)
	check(!door.is_locked and "Key used." in hints, "the key in the EFT inventory unlocks the door")
	tap("interact") # COGITO: the first interaction unlocks, the next one opens
	await seconds(1.0)
	check(door.is_open, "unlocked door opens")

	# --- Container: opens the two-panel inventory, transfer through the inventory data.
	var cont := fx.get_node("Container")
	await _look(p, cont.global_position + Vector3(0, 0.85, 1.6), cont.global_position + Vector3(0, 0.3, 0))
	check(pic.object_detected, "container detected")
	tap("interact")
	await frames(5)
	check(hud.inventory_interface.is_inventory_open and cont.is_open, "container opens the inventory screen")
	var ui = hud.inventory_interface
	check(ui.external_inventory_ui.visible and ui.external_inventory_owner == cont, "container contents shown in the second panel")
	var bat_before := _items(p, "Battery")
	ui.external_inventory_ui.button_take_all.pressed.emit()
	await frames(3)
	check(_items(p, "Battery") == bat_before + 2 and cont.inventory_data.inventory_slots[0] == null,
		"Take all moves the container items into the EFT inventory (%d -> %d batteries)" % [bat_before, _items(p, "Battery")])
	tap("menu")
	await frames(5)
	check(!ui.is_inventory_open and !cont.is_open and !ui.external_inventory_ui.visible, "menu closes the container (state, lid and panel)")

	# --- Wield the flashlight (picked up from the world), then interact while wielding.
	var fl_pickup := fx.get_node("FlashlightPickup") as Node3D
	await _look(p, fl_pickup.global_position + Vector3(0, 0.9, 0.45), fl_pickup.global_position + Vector3(0, 0.05, 0))
	tap("interact")
	await frames(5)
	var flashlight : WieldableItemPD = null
	for s in p.inventory_data.inventory_slots:
		if s and s.inventory_item is WieldableItemPD:
			flashlight = s.inventory_item
	check(flashlight != null, "flashlight picked up as a wieldable item")
	if flashlight:
		flashlight.use(p)
		await seconds(1.5)
		check(pic.is_wielding and pic.equipped_wieldable_item == flashlight, "flashlight equipped on the EFT player's mount")
		await _look(p, o + Vector3(0, 0.85, -1.2), o + Vector3(0, 1.2, -3))
		var lamp_w : bool = lamp.is_on
		tap("interact")
		await frames(3)
		check(lamp.is_on != lamp_w, "interact still works while wielding")
		check(!pic.can_start_carrying(), "carrying is refused while wielding (COGITO rule)")
		flashlight.use(p) # unequip
		await seconds(1.5)
		check(!pic.is_wielding, "flashlight unequipped")

	# --- Taipei 101 lift buttons: call L1 at 1F, then the cab panel sends it to 33F.
	T101Access.find(get_tree()).set_power(true)   # story mode: lifts need the building generator (WP-049)
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	streamer.load_now(["T:1", "T:33"])
	await frames(5)
	var l1 := T101Elevators.get_lift("L1")
	var shaft := T101LiftPlan.shaft("L1")
	var c : Vector2 = shaft.centre
	var call_button : T101Button = null
	var best := 1e9
	for b in get_tree().root.find_children("Button_Call*", "T101Button", true, false):
		var bb := b as T101Button
		var d := Vector2(bb.global_position.x - c.x, bb.global_position.z - c.y).length() + absf(bb.global_position.y - 1.1) * 10.0
		if d < best:
			best = d
			call_button = bb
	check(call_button != null and best < 6.0, "L1 call button found at 1F")
	if call_button == null:
		return
	var away := (call_button.global_position - Vector3(c.x, call_button.global_position.y, c.y)).normalized()
	away.y = 0
	var stand := call_button.global_position + call_button.global_transform.basis.z * 1.0
	await _look(p, Vector3(stand.x, 0.9, stand.z), call_button.global_position)
	check(pic.object_detected, "call button detected")
	tap("interact")
	var opened := await wait_until(func(): return l1.landing_open(1) > 0.95, 40.0)
	check(opened, "call button brings L1 to 1F and opens it")
	place_player(p, Vector3(c.x, 0.9, c.y), Vector3(c.x, 0.9, c.y) + Vector3(0, 0, 0))
	await frames(10)
	var go33 : T101Button = null
	for b in l1.find_children("Button_Go to 33F*", "T101Button", true, false):
		go33 = b
	check(go33 != null, "cab panel has a 33F button")
	if go33 == null:
		return
	await _look(p, Vector3(c.x, 0.9, c.y), go33.global_position)
	check(pic.object_detected, "cab button detected")
	tap("interact")
	await wait_until(func(): return l1.is_moving(), 15.0)
	tap("t101_skip")
	var arrived := await wait_until(func(): return l1.current_floor == 33 and !l1.is_moving(), 40.0)
	check(arrived, "cab button sends the EFT player to 33F")
