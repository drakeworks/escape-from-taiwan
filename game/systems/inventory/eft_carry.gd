class_name EFTCarry
extends Node
## Carry weight for the EFT player (WP-012): recomputes the inventory weight when the inventory changes
## (never per frame), sets the carry state, scales movement and stamina use, sets the hard pickup limit
## on the EFTInventoryPD and reports refused pickups with a hint.

enum State { NORMAL, BURDENED, OVER_ENCUMBERED }

signal weight_changed(current: float, limit: float)
## [param new_state] is a [enum State] value.
signal state_changed(new_state: int)

@export var settings : CarrySettings = preload("res://game/systems/inventory/carry_settings_default.tres")

## Extra capacity from equipment (backpack); set by the equipment system (WP-013).
var carry_bonus_kg := 0.0:
	set(v):
		carry_bonus_kg = v
		refresh()
## A [enum State] value.
var state : int = State.NORMAL
var current_weight := 0.0
var player : InventoryPlayer
## Equipped items (set by EFTEquipment); their weight counts once, here, not in the inventory.
var equipment : EquipmentPD
var _inventory : InventoryPD
var _base := {}
## Extra speed multipliers by source (status effects, WP-029): source -> [multiplier, blocks_sprint].
var _speed_mods := {}


## Called by the player after its movement settings are applied, and again after loading a save.
func setup(p: InventoryPlayer) -> void:
	player = p
	_base = {"walk": p.WALKING_SPEED, "sprint": p.SPRINTING_SPEED, "crouch": p.CROUCHING_SPEED, "can_sprint": p.CAN_SPRINT}
	var st = p.stamina_attribute
	if st and "run_exhaustion_speed" in st:
		_base["drain"] = st.run_exhaustion_speed
	bind_inventory(p.inventory_data)


func bind_inventory(inv: InventoryPD) -> void:
	if _inventory and _inventory.inventory_updated.is_connected(_on_inventory_updated):
		_inventory.inventory_updated.disconnect(_on_inventory_updated)
	if _inventory is EFTInventoryPD and (_inventory as EFTInventoryPD).pickup_refused.is_connected(_on_pickup_refused):
		(_inventory as EFTInventoryPD).pickup_refused.disconnect(_on_pickup_refused)
	_inventory = inv
	if inv:
		inv.inventory_updated.connect(_on_inventory_updated)
		if inv is EFTInventoryPD:
			(inv as EFTInventoryPD).pickup_refused.connect(_on_pickup_refused)
			(inv as EFTInventoryPD).default_item_weight = settings.default_item_weight_kg
	refresh()


func limit_kg() -> float:
	return settings.base_limit_kg + carry_bonus_kg


func hard_limit_kg() -> float:
	return limit_kg() * settings.hard_limit_factor


## Free roam (debug) tracks the weight but applies no limits or slowdown (D-024).
func limits_active() -> bool:
	return !GameMode.is_free_roam()


func refresh() -> void:
	if _inventory == null:
		return
	if _inventory is EFTInventoryPD:
		(_inventory as EFTInventoryPD).max_total_weight = hard_limit_kg() if limits_active() else INF
	var w := 0.0
	for s in _inventory.inventory_slots:
		if s and s.inventory_item:
			w += EFTInventoryPD.item_weight(s.inventory_item, settings.default_item_weight_kg) * s.quantity
	var worn := equipment.total_weight(settings.default_item_weight_kg) if equipment else 0.0
	if _inventory is EFTInventoryPD:
		(_inventory as EFTInventoryPD).external_weight = worn
	w += worn
	current_weight = w
	var limit := limit_kg()
	var new_state : int = State.NORMAL
	if !limits_active():
		pass
	elif w > limit:
		new_state = State.OVER_ENCUMBERED
	elif w > limit * settings.burdened_at:
		new_state = State.BURDENED
	var changed : bool = new_state != state
	state = new_state
	_apply()
	weight_changed.emit(current_weight, limit)
	if changed:
		state_changed.emit(state)


func _apply() -> void:
	if player == null or _base.is_empty():
		return
	var m := 1.0
	match state:
		State.BURDENED: m = settings.burdened_speed
		State.OVER_ENCUMBERED: m = settings.over_speed
	var no_sprint := false
	for k in _speed_mods:
		m *= float(_speed_mods[k][0])
		no_sprint = no_sprint or bool(_speed_mods[k][1])
	player.WALKING_SPEED = _base.walk * m
	player.SPRINTING_SPEED = _base.sprint * m
	player.CROUCHING_SPEED = _base.crouch * m
	player.CAN_SPRINT = _base.can_sprint and state != State.OVER_ENCUMBERED and !no_sprint
	var st = player.stamina_attribute
	if st and _base.has("drain"):
		st.run_exhaustion_speed = _base.drain * (settings.burdened_stamina_drain if state == State.BURDENED else 1.0)


## Sets (multiplier 1 and no sprint block: clears) an extra speed multiplier from [param source]; the
## carry system is the one place that composes the player's movement speeds.
func set_speed_modifier(source: StringName, multiplier: float, blocks_sprint := false) -> void:
	if is_equal_approx(multiplier, 1.0) and !blocks_sprint:
		_speed_mods.erase(source)
	else:
		_speed_mods[source] = [multiplier, blocks_sprint]
	_apply()


func _on_inventory_updated(_inv) -> void:
	refresh()


func _on_pickup_refused(slot: InventorySlotPD, after: float, limit: float) -> void:
	if player and player.player_interaction_component:
		player.player_interaction_component.send_hint(null, "Too heavy to carry %s (%.1f / %.1f kg)." % [slot.inventory_item.name, after, limit])
