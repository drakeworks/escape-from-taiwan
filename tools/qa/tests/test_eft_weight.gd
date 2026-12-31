extends "res://tools/qa/test_case.gd"
## WP-012: carry weight, thresholds (normal / burdened / over-encumbered), speed and sprint effects,
## refused pickups past the hard limit, carry bonus, save/load.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_eft_weight"


func _add(inv: InventoryPD, id: StringName, n: int, qty := 1) -> void:
	for i in n:
		inv.pick_up_slot_data(ItemDatabase.make_slot(id, qty))


func _clear(inv: InventoryPD) -> void:
	for i in inv.inventory_slots.size():
		inv.inventory_slots[i] = null
	inv.force_inventory_update()


func _measure_walk(p: CharacterBody3D) -> float:
	place_player(p, Vector3(-40, 1.15, 182), Vector3(-40, 1.15, 100))
	await wait_until(func(): return p.is_on_floor(), 2.0)
	press("forward")
	await seconds(1.0)
	var v := Vector2(p.velocity.x, p.velocity.z).length()
	release("forward")
	await frames(10)
	return v


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var p := find_player() as EFTPlayer
	var carry := p.carry
	var inv := p.inventory_data
	check(carry != null and inv is EFTInventoryPD, "EFT player has a carry component and a weighted inventory")
	var s := carry.settings
	var walk0 := p.WALKING_SPEED
	var drain0 : float = p.stamina_attribute.get("run_exhaustion_speed")
	check(carry.state == EFTCarry.State.NORMAL and carry.current_weight == 0.0 and carry.limit_kg() == s.base_limit_kg, "starts empty and normal (limit %.0f kg)" % carry.limit_kg())

	var reports := []
	carry.weight_changed.connect(func(w, l): reports.append([w, l]))
	# Burdened: 7 pipes = 15.4 kg (> 70 % of 20 kg).
	_add(inv, &"metal_pipe", 7)
	check(is_equal_approx(carry.current_weight, 15.4) and carry.state == EFTCarry.State.BURDENED, "15.4 kg is burdened (%.2f kg)" % carry.current_weight)
	check(!reports.is_empty() and is_equal_approx(reports.back()[0], 15.4) and reports.back()[1] == 20.0, "weight_changed(current, limit) emitted on inventory change")
	check(is_equal_approx(p.WALKING_SPEED, walk0 * s.burdened_speed) and p.CAN_SPRINT, "burdened: speed x%.2f, can still sprint" % s.burdened_speed)
	check(is_equal_approx(p.stamina_attribute.get("run_exhaustion_speed"), drain0 * s.burdened_stamina_drain), "burdened: sprinting drains stamina faster")

	# Over-encumbered: 10 pipes = 22 kg.
	_add(inv, &"metal_pipe", 3)
	check(carry.state == EFTCarry.State.OVER_ENCUMBERED and !p.CAN_SPRINT and is_equal_approx(p.WALKING_SPEED, walk0 * s.over_speed),
		"22 kg is over-encumbered: speed x%.2f, no sprinting" % s.over_speed)
	var v := await _measure_walk(p)
	check(absf(v - walk0 * s.over_speed) < 0.35, "measured walking speed when over-encumbered %.2f m/s (~%.2f)" % [v, walk0 * s.over_speed])

	# Hard limit (1.5 x 20 = 30 kg): 7 pipes + 4 water stacks = 27.8 kg in 11 slots; another 2.25 kg is refused.
	_clear(inv)
	_add(inv, &"metal_pipe", 7)
	_add(inv, &"bottled_water", 4, 5)
	check(is_equal_approx(carry.current_weight, 27.8), "27.8 kg accepted below the hard limit (%.2f)" % carry.current_weight)
	var hints := []
	p.player_interaction_component.hint_prompt.connect(func(_i, t): hints.append(t))
	var ok := inv.pick_up_slot_data(ItemDatabase.make_slot(&"canned_food", 5))
	check(!ok and is_equal_approx(carry.current_weight, 27.8), "pickup past the hard limit is refused")
	check(hints.size() > 0 and String(hints.back()).begins_with("Too heavy to carry"), "refusal shows a hint (%s)" % [hints.back() if hints.size() else "none"])

	# A world pickup (PickupComponent) past the limit stays in the world.
	var world_item := ItemDatabase.spawn_pickup(&"canned_food", 5, p.get_parent(), p.global_position + Vector3(0, 0.5, -1.0))
	await frames(2)
	var pc := world_item.find_children("*", "PickupComponent", true, false)[0] as PickupComponent
	pc.interact(p.player_interaction_component)
	await frames(3)
	check(is_instance_valid(world_item) and is_equal_approx(carry.current_weight, 27.8), "a world pickup past the limit is left in the world")
	world_item.queue_free()

	# Inventory UI: placing a held stack into a slot is refused the same way; closing the UI with an
	# item still held puts it back regardless of weight.
	var held := ItemDatabase.make_slot(&"canned_food", 5)
	var back := inv.drop_slot_data(held, 11)
	check(back == held and inv.inventory_slots[11] == null, "UI drop past the hard limit is refused and the stack stays held")
	check(inv.force_pick_up_slot_data(held) and is_equal_approx(carry.current_weight, 30.05), "closing the UI returns a held item even past the limit")
	_clear(inv)
	_add(inv, &"metal_pipe", 7)
	_add(inv, &"bottled_water", 4, 5)

	# Carry bonus (backpack, WP-013) raises the limit and the state follows.
	carry.carry_bonus_kg = 15.0
	check(carry.limit_kg() == 35.0 and carry.state == EFTCarry.State.BURDENED, "carry bonus raises the limit to 35 kg (state burdened at 27.8 kg)")
	check(inv.pick_up_slot_data(ItemDatabase.make_slot(&"canned_food", 5)) and is_equal_approx(carry.current_weight, 30.05), "with the bonus the same food is accepted (%.2f kg)" % carry.current_weight)
	carry.carry_bonus_kg = 0.0

	# Items without EFT data use the default weight.
	_clear(inv)
	inv.pick_up_slot_data(_potion())
	check(is_equal_approx(carry.current_weight, s.default_item_weight_kg), "COGITO items without EFT data weigh the default %.1f kg" % s.default_item_weight_kg)

	# Back to normal restores the movement values.
	_clear(inv)
	check(carry.state == EFTCarry.State.NORMAL and is_equal_approx(p.WALKING_SPEED, walk0) and p.CAN_SPRINT, "emptying the inventory restores normal movement")

	# Save / load: the weight state is recomputed and the hard limit still applies.
	_add(inv, &"metal_pipe", 10)
	CogitoSceneManager.save_game(SLOT)
	_clear(inv)
	CogitoSceneManager.load_game(SLOT)
	await frames(20)
	p = find_player() as EFTPlayer
	check(p.inventory_data is EFTInventoryPD and is_equal_approx(p.carry.current_weight, 22.0) and p.carry.state == EFTCarry.State.OVER_ENCUMBERED and !p.CAN_SPRINT,
		"after loading: 22 kg, over-encumbered, no sprint")
	check((p.inventory_data as EFTInventoryPD).max_total_weight == p.carry.hard_limit_kg(), "after loading: hard limit active on the loaded inventory")
	# Free roam (debug): weight is tracked, no slowdown and no limit.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	p.carry.refresh()
	var ok2 := p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"bottled_water", 5))
	check(p.carry.state == EFTCarry.State.NORMAL and p.CAN_SPRINT and ok2 and is_equal_approx(p.carry.current_weight, 25.1),
		"free roam: 25.1 kg tracked, normal movement, no limit")
	GameMode.set_mode(GameMode.Mode.STORY)
	p.carry.refresh()
	CogitoSceneManager.delete_save_slot(SLOT)


func _potion() -> InventorySlotPD:
	var sl := InventorySlotPD.new()
	sl.inventory_item = load("res://modules/inventory/Items/Cogito_HealthPotion.tres")
	sl.quantity = 1
	return sl
