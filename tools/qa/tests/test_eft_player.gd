extends "res://tools/qa/test_case.gd"
## WP-005: the Escape from Taiwan first-person player (game/player/eft_player.tscn) in the Taipei region:
## composition (inventory, wieldables, attributes, HUD), first person only in story mode, civilian
## movement values from the settings resource, no slide or bunny-hop, stamina use, inventory screen,
## and the Taipei 101 lifts still carrying this player.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SETTINGS := "res://game/player/eft_movement_settings.tres"


func _hspeed(p: CharacterBody3D) -> float:
	return Vector2(p.velocity.x, p.velocity.z).length()


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var p := find_player()
	check(p is EFTPlayer and p is InventoryPlayer, "region uses the EFT player (InventoryPlayer)")
	if !(p is EFTPlayer):
		return
	var ep := p as EFTPlayer
	var settings := load(SETTINGS) as PlayerMovementSettings

	# Composition.
	check(ep.inventory_data != null and ep.inventory_data.inventory_slots.size() == 12, "inventory with 12 slots")
	var pic := ep.get_node("PlayerInteractionComponent")
	check(pic is WieldablePlayerInteractionComponent, "wieldable interaction component")
	check(ep.get_node_or_null("Neck/Head/Wieldables") != null, "wieldables mount present")
	check(ep.find_children("*", "CogitoHealthAttribute", false, false).size() == 1, "one health attribute")
	check(ep.stamina_attribute != null, "stamina attribute found by the controller")
	var hud := region.get_node("Player_HUD")
	check("inventory_interface" in hud and hud.inventory_interface != null, "HUD has the inventory screen")
	check(ep.movement_settings == settings, "movement settings resource assigned")

	# Camera: first person only in story mode.
	var cc : PlayerCameraController = ep.get_node("CameraController")
	tap("camera_toggle")
	await frames(3)
	check(cc.mode == PlayerCameraController.CameraMode.FIRST_PERSON and cc.enabled_modes.size() == 1, "story mode stays first person")

	# Movement values come from the resource.
	check(is_equal_approx(ep.WALKING_SPEED, settings.walking_speed) and is_equal_approx(ep.SPRINTING_SPEED, settings.sprinting_speed)
		and is_equal_approx(ep.CROUCHING_SPEED, settings.crouching_speed), "speeds from the settings resource")
	check(!ep.CAN_SLIDE and !ep.CAN_BUNNYHOP and !ep.CAN_CROUCH_JUMP, "slide, bunny-hop and crouch-jump disabled")

	# Walk, sprint, crouch on open ground (the start lane, heading towards Xinyi Rd).
	place_player(ep, TaipeiPOIs.LANE_A_POS, Vector3(-40, 1.15, 60))
	await frames(10)
	press("forward")
	await seconds(1.2)
	var walk := _hspeed(ep)
	check(absf(walk - settings.walking_speed) < 0.4, "walking speed %.2f m/s (~%.1f)" % [walk, settings.walking_speed])
	var stam0 : float = ep.stamina_attribute.value_current
	press("sprint")
	await seconds(1.2)
	var run_speed := _hspeed(ep)
	check(absf(run_speed - settings.sprinting_speed) < 0.5, "sprinting speed %.2f m/s (~%.1f)" % [run_speed, settings.sprinting_speed])
	check(ep.stamina_attribute.value_current < stam0, "sprinting uses stamina (%.1f -> %.1f)" % [stam0, ep.stamina_attribute.value_current])
	# Crouch while sprinting: no slide, just crouch speed.
	press("crouch")
	await seconds(1.0)
	var crouch := _hspeed(ep)
	check(ep.sliding_timer.is_stopped() and absf(crouch - settings.crouching_speed) < 0.4, "crouch from a sprint does not slide (%.2f m/s)" % crouch)
	release("crouch")
	release("sprint")
	release("forward")
	await seconds(1.0)

	# Jump height for a civilian (v = 3.6 m/s -> ~0.66 m).
	await wait_until(func(): return ep.is_on_floor(), 3.0)
	var y0 := ep.global_position.y
	var peak := [y0]
	tap("jump")
	for i in 60:
		await get_tree().physics_frame
		peak[0] = maxf(peak[0], ep.global_position.y)
	var h : float = peak[0] - y0
	check(h > 0.45 and h < 0.85, "jump height %.2f m" % h)

	# Inventory screen opens and closes.
	tap("inventory")
	await frames(5)
	check(hud.inventory_interface.is_inventory_open, "inventory opens")
	tap("inventory")
	await frames(5)
	check(!hud.inventory_interface.is_inventory_open, "inventory closes")

	# Taipei 101 lifts carry the EFT player (L1 from 1F to 33F, skipped).
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	streamer.load_now(["T:1", "T:33"])
	var l1 := T101Elevators.get_lift("L1")
	var shaft := T101LiftPlan.shaft("L1")
	var c : Vector2 = shaft.centre
	l1.request(1)
	await wait_until(func(): return l1.landing_open(1) > 0.95, 30.0)
	place_player(ep, Vector3(c.x, 0.9, c.y), Vector3(c.x + 5, 0.9, c.y))
	await frames(10)
	check(T101Elevators.lift_containing(ep) == l1, "EFT player boards L1")
	l1.request(33)
	await wait_until(func(): return l1.is_moving(), 12.0)
	tap("t101_skip")
	var arrived := await wait_until(func(): return l1.current_floor == 33 and !l1.is_moving(), 30.0)
	await frames(10)
	check(arrived and absf(ep.global_position.y - 0.9 - T101Spec.elevation(33)) < 0.3,
		"L1 carries the EFT player to 33F (y %.2f vs %.2f)" % [ep.global_position.y, T101Spec.elevation(33)])
