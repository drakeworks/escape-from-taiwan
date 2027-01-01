class_name PowerCaster
extends Node
## The player's signature powers (WP-105, D-083), BioShock style: every power is unlocked once (a serum
## syringe item), one is equipped at a time. power_use (Q) casts the equipped power: it costs serum from
## the "serum" attribute, runs the wind-up, then spawns the power's effect; then the power cools down.
## power_cycle (Z) equips the next unlocked power. On a gamepad both are the left shoulder: a tap casts, holding it
## ([constant HOLD_TO_SWITCH] s) switches (WP-218). Free roam: no serum cost. Saved (provider "powers":
## unlocked, equipped, cooldowns left; the serum meter is a player attribute).
## Zhen's hands (WP-218, PowerHands) rise with the cast ([constant MOVES]) and do the power's own work with it; the weapon is down meanwhile.

signal unlocked_power(id: StringName)
signal equipped_changed(id: StringName)
signal cast_started(id: StringName)
signal cast_effect(id: StringName, effect: PowerEffect)
signal cast_refused(id: StringName, reason: String)

const SAVE_KEY := "powers"
const POWERS_DIR := "res://game/systems/powers/powers/"
const HOLD_TO_SWITCH := 0.32
## What his hands begin with each power.
const MOVES := {&"divine_slipper": &"slipper_raise", &"uncle_rage": &"stool_wind", &"tapioca_vortex": &"vortex_raise", &"beehive_blast": &"hive_light",
	&"brute_shove": &"shove_push", &"lure_scream": &"lure_call", &"hive_sense": &"sense_listen", &"puppet": &"puppet_take", &"regenerate": &"regen_clench"}

var player : Node3D
var unlocked : Array[StringName] = []
var equipped : StringName = &""
## id -> seconds left.
var cooldowns := {}
var casting : PowerDefinition
var hands : PowerHands
var _pad_held := -1.0            # s the gamepad's shoulder has been down (-1: it is not, or it has switched already)
var _windup_left := 0.0
var _defs := {}
var _hud : PowerPanel


func _ready() -> void:
	player = get_parent() as Node3D
	_load_defs()
	_build_hud()
	_make_hands()
	CogitoSceneManager.register_save_provider(self)


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)


## His hands, the powers' particles, and every material of theirs once, unseen: ShaderWarmup draws them while the region loads.
func _make_hands() -> void:
	var cam := player.get_node_or_null(^"Neck/Head/Eyes/Camera") if player else null
	if cam == null:
		return
	hands = PowerHands.new()
	hands.player = player
	cam.add_child.call_deferred(hands)
	add_child(PowerParticles.new())
	var warm := Node3D.new()
	warm.name = "Warm"
	warm.visible = false
	add_child(warm)
	for m in PowerFx.warm():
		var mi := MeshInstance3D.new()
		mi.mesh = QuadMesh.new()
		mi.material_override = m
		warm.add_child(mi)


func _load_defs() -> void:
	for f in DirAccess.get_files_at(POWERS_DIR):
		if f.ends_with(".tres") or f.ends_with(".tres.remap"):
			var d := load(POWERS_DIR + f.trim_suffix(".remap")) as PowerDefinition
			if d:
				_defs[d.id] = d


## Registers a definition (tests use fixtures outside the powers folder).
func register(d: PowerDefinition) -> void:
	_defs[d.id] = d


func definition(id: StringName) -> PowerDefinition:
	return _defs.get(id)


## Every power there is (unlocked or not).
func power_ids() -> Array:
	return _defs.keys()


func is_unlocked(id: StringName) -> bool:
	return id in unlocked


func unlock(id: StringName) -> void:
	if id in unlocked or !_defs.has(id):
		return
	unlocked.append(id)
	unlocked_power.emit(id)
	equip(id)


func equip(id: StringName) -> void:
	if !(id in unlocked) or casting:
		return
	equipped = id
	equipped_changed.emit(id)
	_update_hud()


## Equips the next unlocked power.
func cycle() -> void:
	if unlocked.size() < 2:
		return
	var i := unlocked.find(equipped)
	equip(unlocked[(i + 1) % unlocked.size()])


func serum() -> CogitoAttribute:
	return player.get_attribute("serum") if player and player.has_method("get_attribute") else null


func cooldown_left(id: StringName) -> float:
	return float(cooldowns.get(id, 0.0))


## Why the equipped power cannot be cast now ("" = it can).
## The serum a cast costs, after the power's upgrade tier (WP-109).
func cost_of(id: StringName) -> float:
	var d := definition(id)
	return d.serum_cost * PowerUpgrades.cost_factor(id) if d else 0.0


## The recharge after a cast, after the power's upgrade tier (WP-109).
func cooldown_of(id: StringName) -> float:
	var d := definition(id)
	return d.cooldown * PowerUpgrades.cooldown_factor(id) if d else 0.0


func refusal() -> String:
	var d := definition(equipped)
	if d == null:
		return "No power equipped."
	if casting:
		return "Already casting."
	if cooldown_left(equipped) > 0.0:
		return "%s is recharging (%.0f s)." % [d.display_name, cooldown_left(equipped)]
	var s := serum()
	if !GameMode.is_free_roam() and (s == null or s.value_current < cost_of(d.id)):
		return "Not enough serum for %s." % d.display_name
	return ""


## Casts the equipped power (input calls this; tests may too). Returns false if refused.
func cast() -> bool:
	var why := refusal()
	if why != "":
		cast_refused.emit(equipped, why)
		var pic = player.get("player_interaction_component")
		if pic and pic.has_method("send_hint"):
			pic.send_hint(null, why)
		return false
	casting = definition(equipped)
	if !GameMode.is_free_roam():
		serum().subtract(cost_of(casting.id))
	_windup_left = casting.windup
	_raise_hands(casting.id)
	cast_started.emit(casting.id)
	_update_hud()
	return true


## The first move of [param id], and what is in his hands for it.
func _raise_hands(id: StringName) -> void:
	if hands == null or !hands.is_inside_tree() or !MOVES.has(id):
		return
	hands.play(MOVES[id])
	match id:
		&"divine_slipper":
			hands.hold(PowerThings.model("slipper", true), PowerHands.SLIPPER)
		&"uncle_rage":
			hands.carry(PowerThings.model("stool", true))
		&"beehive_blast":
			hands.hold(PowerThings.incense(true), PowerHands.INCENSE)


func _process(delta: float) -> void:
	for id in cooldowns.keys():
		cooldowns[id] = maxf(float(cooldowns[id]) - delta, 0.0)
		if cooldowns[id] <= 0.0:
			cooldowns.erase(id)
	if casting:
		_windup_left -= delta
		if _windup_left <= 0.0:
			_release()
	if player and !bool(player.get("is_showing_ui")) and !get_tree().paused and !player.has_meta(&"in_vehicle"):   # no powers while driving (WP-057)
		_read_input(delta)
	_update_hud()


## Keys do as they say. The gamepad has one button for both: let go soon, it casts; held, it switches (and again while it is held).
func _read_input(delta: float) -> void:
	if Input.is_action_just_pressed(&"power_use"):
		if _on_pad(&"power_use"):
			_pad_held = 0.0
		else:
			cast()
	elif Input.is_action_just_pressed(&"power_cycle") and !_on_pad(&"power_cycle"):
		cycle()
	if _pad_held < 0.0:
		return
	if Input.is_action_pressed(&"power_use"):
		_pad_held += delta
		if _pad_held >= HOLD_TO_SWITCH:
			cycle()
			_pad_held = -0.5 if unlocked.size() > 2 else -1.0
	else:
		_pad_held = -1.0
		cast()


## True when [param action] is down by a gamepad button that power_use and power_cycle share.
func _on_pad(action: StringName) -> bool:
	for e in InputMap.action_get_events(action):
		if e is InputEventJoypadButton and ([0] + Input.get_connected_joypads()).any(func(d): return Input.is_joy_button_pressed(d, (e as InputEventJoypadButton).button_index)):
			return InputMap.action_get_events(&"power_use" if action == &"power_cycle" else &"power_cycle").any(func(o): return o is InputEventJoypadButton and o.button_index == e.button_index)
	return false


func _release() -> void:
	var d := casting
	casting = null
	cooldowns[d.id] = cooldown_of(d.id)
	var fx : PowerEffect = d.effect.new() if d.effect else null
	if fx == null:
		return
	fx.caster = player
	fx.definition = d
	fx.tier = PowerUpgrades.tier(d.id)
	var cam := player.get_node_or_null("Neck/Head/Eyes/Camera") as Node3D
	var f := -(cam if cam else player).global_transform.basis.z
	f.y = 0.0
	fx.forward = f.normalized() if f.length() > 0.01 else Vector3.FORWARD
	get_tree().current_scene.add_child(fx)
	fx.global_position = player.global_position
	fx.look_at(fx.global_position + fx.forward, Vector3.UP)
	cast_effect.emit(d.id, fx)
	fx.begin()


#region HUD
func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "PowerHUD"
	layer.layer = 4
	layer.add_to_group(PlayerHudManager.LAYERS)
	add_child(layer)
	_hud = PowerPanel.new()
	_hud.name = "PowerPanel"
	layer.add_child(_hud)
	_update_hud()


## What the panel says, in one line (for the tests and whoever wants to read it out).
func hud_text() -> String:
	var d := definition(equipped)
	if d == null:
		return ""
	var state := "casting…" if casting else ("%.0f s" % cooldown_left(equipped) if cooldown_left(equipped) > 0.0 else "ready")
	return "[Q] %s  (%s, %.0f serum)%s" % [PowerUpgrades.title(d.id, d.display_name), state, cost_of(d.id), "   [Z] switch" if unlocked.size() > 1 else ""]


func _update_hud() -> void:
	if _hud == null:
		return
	var d := definition(equipped)
	var s := serum()
	if s:
		s.shown_in_hud = !unlocked.is_empty()      # WP-247: no bar for what he has never heard of
	_hud.show_power(d, PowerUpgrades.title(d.id, d.display_name) if d else "", cost_of(d.id) if d else 0.0, s.value_current if s and !GameMode.is_free_roam() else INF, cooldown_left(equipped), cooldown_of(equipped), casting != null, unlocked.size() > 1)
#endregion


#region Save
func get_save_key() -> String:
	return SAVE_KEY


func get_save_priority() -> int:
	return 0


func get_save_data() -> Variant:
	var cd := {}
	for k in cooldowns:
		cd[String(k)] = float(cooldowns[k])
	return {"unlocked": unlocked.map(func(x): return String(x)), "equipped": String(equipped), "cooldowns": cd}


func apply_save_data(data: Variant) -> void:
	if !(data is Dictionary):
		return
	unlocked.clear()
	for x in data.get("unlocked", []):
		unlocked.append(StringName(x))   # kept even if its definition is not loaded (yet)
	equipped = StringName(data.get("equipped", ""))
	cooldowns.clear()
	var cd : Dictionary = data.get("cooldowns", {})
	for k in cd:
		cooldowns[StringName(k)] = float(cd[k])
	casting = null
	if hands and hands.is_up():
		hands.stop()
	_update_hud()
#endregion
