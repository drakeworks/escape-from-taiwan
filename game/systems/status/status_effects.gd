extends Node
class_name StatusEffects
## Active status effects of the EFT player (WP-029, D-051): a child of the player next to its Damageable.
## Damage starts injuries (sharp/bite -> bleeding by chance; heavy falls or leg hits -> limp); effects
## cost health over time and slow the player (through EFTCarry's speed modifiers); medical items
## remove or add them. Saved through the save-provider interface. Time stops while paused, while a UI
## is open and in free roam, where damage also starts no injuries.

signal effect_added(id: StringName)
signal effect_removed(id: StringName, treated: bool)

const SAVE_KEY := "status_effects"
const LIBRARY := {
	&"bleeding": preload("res://game/systems/status/effects/bleeding.tres"),
	&"limp": preload("res://game/systems/status/effects/limp.tres"),
	&"painkillers": preload("res://game/systems/status/effects/painkillers.tres"),
	&"suppressant": preload("res://game/systems/status/effects/suppressant.tres"),
}
const MAX_FRAME_DELTA := 0.25

@export var settings : InjurySettings
@export var enabled := true

var player : Node
var damageable : Damageable
var rng := RandomNumberGenerator.new()
## id -> {"effect": StatusEffect, "remaining": float (s; 0 if until treated)}
var active := {}
var _dot_time := 0.0


func _ready() -> void:
	if settings == null:
		settings = InjurySettings.new()
	player = get_parent()
	add_to_group(TimeSkip.GROUP)
	rng.randomize()
	damageable = Damageable.on(player)
	if damageable:
		damageable.damaged.connect(_on_damaged)
	CogitoSceneManager.register_save_provider(self)
	_build_hud.call_deferred()


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)


static func definition(id: StringName) -> StatusEffect:
	return LIBRARY.get(id)


func has(id: StringName) -> bool:
	return active.has(id)


## True if [param id] is active and no other active effect suppresses it.
func is_effective(id: StringName) -> bool:
	if !active.has(id):
		return false
	for k in active:
		if id in (active[k].effect as StatusEffect).suppresses:
			return false
	return true


func remaining(id: StringName) -> float:
	return float(active[id].remaining) if active.has(id) else 0.0


## Starts (or refreshes) an effect; [param duration] < 0 uses the definition's duration.
func add(id: StringName, duration := -1.0) -> bool:
	var e := definition(id)
	if e == null:
		push_warning("StatusEffects: unknown effect %s" % id)
		return false
	var d := e.duration if duration < 0.0 else duration
	var is_new := !active.has(id)
	active[id] = {"effect": e, "remaining": maxf(d, remaining(id)) if !is_new and d > 0.0 else d}
	if is_new:
		if e.hint_on_start != "":
			_hint(e.hint_on_start)
		effect_added.emit(id)
	_apply_movement()
	_refresh_hud()
	return true


## Ends an effect; [param treated] true when a medical item removed it.
func remove(id: StringName, treated := true) -> bool:
	if !active.has(id):
		return false
	var e : StatusEffect = active[id].effect
	active.erase(id)
	if e.hint_on_end != "":
		_hint(e.hint_on_end)
	effect_removed.emit(id, treated)
	_apply_movement()
	_refresh_hud()
	return true


func clear() -> void:
	for id in active.keys():
		remove(id, false)


func is_running() -> bool:
	return enabled and !GameMode.is_free_roam() and !get_tree().paused and !bool(player.get("is_showing_ui"))


func _process(delta: float) -> void:
	if active.is_empty() or !is_running():
		return
	tick(minf(delta, MAX_FRAME_DELTA))


## Advances active effects by [param seconds] (tests call this to simulate time).
func tick(seconds: float) -> void:
	var hpm := 0.0
	for id in active.keys():
		var a : Dictionary = active[id]
		if is_effective(id):
			hpm += (a.effect as StatusEffect).health_per_minute
		if float(a.remaining) > 0.0:
			a.remaining = float(a.remaining) - seconds
			if float(a.remaining) <= 0.0:
				remove(id, false)
	if hpm <= 0.0:
		_dot_time = 0.0
		return
	_dot_time += seconds
	while _dot_time >= settings.damage_interval:
		_dot_time -= settings.damage_interval
		if damageable:
			damageable.apply_damage(DamageInfo.new(hpm * settings.damage_interval / 60.0, DamageInfo.Type.ENVIRONMENTAL, self))
	_refresh_hud()


func _on_damaged(info: DamageInfo) -> void:
	if !enabled or GameMode.is_free_roam() or info.applied <= 0.0:
		return
	match info.type:
		DamageInfo.Type.SHARP, DamageInfo.Type.BITE:
			var chance := settings.bleed_chance_bite if info.type == DamageInfo.Type.BITE else settings.bleed_chance_sharp
			if info.applied >= settings.bleed_min_damage and rng.randf() < chance:
				add(&"bleeding")
		DamageInfo.Type.FALL:
			if info.applied >= settings.limp_fall_damage:
				add(&"limp")
	if settings.leg_zone != &"" and info.hit_zone == settings.leg_zone and info.applied >= settings.limp_leg_damage:
		add(&"limp")


func _apply_movement() -> void:
	var m := 1.0
	var no_sprint := false
	for id in active:
		if is_effective(id):
			var e : StatusEffect = active[id].effect
			m = minf(m, e.speed_multiplier)
			no_sprint = no_sprint or e.blocks_sprint
	var carry = player.get("carry")
	if carry and carry.has_method("set_speed_modifier"):
		carry.set_speed_modifier(&"status", m, no_sprint)


func _hint(text: String) -> void:
	var pic = player.get("player_interaction_component")
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)


#region HUD
var _hud : StatusEffectsHUD

func _build_hud() -> void:
	_hud = StatusEffectsHUD.new()
	add_child(_hud)
	_refresh_hud()


func _refresh_hud() -> void:
	if _hud:
		_hud.show_effects(self)


## Extra HUD rows owned by other systems (key -> [icon, text, alpha]); empty text removes the row
## (infection stage, WP-031).
var extras := {}


func set_extra(key: StringName, icon: Texture2D, text: String, alpha := 1.0) -> void:
	if text == "":
		extras.erase(key)
	else:
		extras[key] = [icon, text, alpha]
	_refresh_hud()
#endregion


#region Save provider
func get_save_key() -> String:
	return SAVE_KEY


func get_save_priority() -> int:
	return 0


func get_save_data() -> Variant:
	var d := {}
	for id in active:
		d[String(id)] = float(active[id].remaining)
	return d


func apply_save_data(data: Variant) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	for id in active.keys():
		active.erase(id)
	for k in data:
		var e := definition(StringName(k))
		if e:
			active[StringName(k)] = {"effect": e, "remaining": float(data[k])}
	_apply_movement()
	_refresh_hud()
#endregion


## Sleep (WP-044): timed effects run out over the skipped time (sleep is refused while bleeding).
func on_time_skip(_hours: float, real_seconds: float) -> void:
	if enabled and !GameMode.is_free_roam():
		tick(real_seconds)
