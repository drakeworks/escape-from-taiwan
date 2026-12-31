extends Node
class_name Infection
## Infection of the EFT player (WP-031, D-060): a child of the player next to StatusEffects.
## Exposure 0-100 rises with bites (the Damageable's BITE damage, scaled from the biting infected's
## InfectedSettings.bite_exposure). Stages by exposure: 0 Clear, 1 Mild, 2 Moderate, 3 Severe.
## Symptoms: blurred-vision pulses (stage 1+; a post-process that the accessibility setting
## escape_from_taiwan/accessibility/infection_visual_effects turns off), coughs from stage 2 (VOICE noise
## that infected hear, stamina loss) and slower stamina regeneration. Below stage 2 the body slowly
## fights it off; from stage 2 it slowly grows unless the suppressant is active. Never damages health
## and never ends the game. Treatment: suppressant (status effect: no symptoms, no growth), antiviral
## (lowers exposure; MedicalItemPD.exposure_change), rest in the safehouse at stage 0-1 ([method rest]).
## Time stops while paused or a UI is open; free roam applies nothing. Saved as "infection".

signal exposure_changed(value: float)
## Story hook: emitted on every stage change (also reported to MissionManager as event "infection_stage").
signal stage_changed(stage: int, previous: int)
signal coughed
signal vision_pulsed

const SAVE_KEY := "infection"
const MAX_FRAME_DELTA := 0.25
const SUPPRESSANT := &"suppressant"
const VISUAL_SETTING := "escape_from_taiwan/accessibility/infection_visual_effects"
const ICON := preload("res://game/systems/infection/icons/infection.png")
const HINTS := ["The fever is gone. You feel like yourself again.", "The bite wound burns. You feel feverish.",
		"You are getting worse. Find a suppressant or an antiviral.", "The infection is taking hold. You need an antiviral."]

@export var settings : InfectionSettings
## Off: no exposure, growth or symptoms (tests, cutscenes). Free roam also turns all of it off.
@export var enabled := true

var player : Node
var damageable : Damageable
var exposure := 0.0
var stage := 0
var _blur_time := 0.0
var _cough_time := 0.0
var _fx : InfectionFX


func _ready() -> void:
	if settings == null:
		settings = load("res://game/systems/infection/infection_default.tres")
	player = get_parent()
	add_to_group(TimeSkip.GROUP)
	damageable = Damageable.on(player)
	if damageable:
		damageable.damaged.connect(_on_damaged)
	CogitoSceneManager.register_save_provider(self)
	var se := status_effects()
	if se:
		se.effect_added.connect(_on_effect_changed)
		se.effect_removed.connect(func(id, _treated): _on_effect_changed(id))
	_refresh_hud.call_deferred()


func _on_effect_changed(id: StringName) -> void:
	if id == SUPPRESSANT:
		_apply_stamina()
		_refresh_hud()


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)


#region Queries
func stage_name(s := -1) -> String:
	return settings.stage_names[clampi(stage if s < 0 else s, 0, settings.stage_names.size() - 1)]


func stage_for(value: float) -> int:
	var s := 0
	for i in settings.stage_thresholds.size():
		if value >= settings.stage_thresholds[i]:
			s = i + 1
	return s


func status_effects() -> StatusEffects:
	return player.get_node_or_null(^"StatusEffects") as StatusEffects


## True while the suppressant hides symptoms and stops growth.
func is_suppressed() -> bool:
	var se := status_effects()
	return se != null and se.is_effective(SUPPRESSANT)


func is_active() -> bool:
	return enabled and !GameMode.is_free_roam() and !get_tree().paused and !bool(player.get("is_showing_ui"))


static func visual_effects_enabled() -> bool:
	return bool(ProjectSettings.get_setting(VISUAL_SETTING, true))
#endregion


#region Exposure
## Adds exposure (bites, story events). Ignored when disabled or in free roam. Returns the amount added.
func add_exposure(amount: float) -> float:
	if !enabled or GameMode.is_free_roam() or amount <= 0.0:
		return 0.0
	var before := exposure
	_set_exposure(exposure + amount)
	return exposure - before


## Lowers exposure (treatment). Returns the amount removed.
func reduce_exposure(amount: float) -> float:
	if amount <= 0.0:
		return 0.0
	var before := exposure
	_set_exposure(exposure - amount)
	return before - exposure


## Rest in the safehouse for [param hours] (WP-044 calls this): recovers at stage 0-1 only.
func rest(hours: float) -> void:
	if !enabled or GameMode.is_free_roam() or stage >= 2:
		return
	reduce_exposure(settings.rest_recovery_per_hour * hours)


## After death: the player wakes in the safehouse with at most respawn_max_exposure.
func on_respawn() -> void:
	if exposure > settings.respawn_max_exposure:
		_set_exposure(settings.respawn_max_exposure)
	_blur_time = 0.0
	_cough_time = 0.0


func _set_exposure(value: float, quiet := false) -> void:
	value = clampf(value, 0.0, 100.0)
	if is_equal_approx(value, exposure):
		return
	exposure = value
	exposure_changed.emit(exposure)
	var s := stage_for(exposure)
	if s != stage:
		var prev := stage
		stage = s
		_apply_stamina()
		if !quiet:
			_hint(HINTS[clampi(s, 0, HINTS.size() - 1)] if s > prev or s == 0 else "The fever eases a little.")
			stage_changed.emit(stage, prev)
			MissionManager.report(&"infection_stage", StringName(stage_name()), stage)
	_refresh_hud()


func _on_damaged(info: DamageInfo) -> void:
	if info.type != DamageInfo.Type.BITE or info.applied <= 0.0:
		return
	var per_bite := 0.2
	if info.source and info.source.has_method("infected_settings"):
		var s = info.source.infected_settings()
		if s:
			per_bite = s.bite_exposure
	add_exposure(per_bite * settings.bite_scale)
#endregion


#region Time and symptoms
func _process(delta: float) -> void:
	if !is_active():
		return
	delta = minf(delta, MAX_FRAME_DELTA)
	advance(delta * _hours_per_second(), delta)


## Advances the infection by [param hours] of in-game time and symptoms by [param real_seconds]
## (tests call this to simulate time).
func advance(hours: float, real_seconds: float) -> void:
	if !enabled or GameMode.is_free_roam():
		return
	if stage < 2:
		if exposure > 0.0:
			reduce_exposure(settings.natural_recovery_per_hour * hours)
	elif !is_suppressed():
		_set_exposure(exposure + settings.progression_per_hour * hours)
	_apply_stamina()
	if stage == 0 or is_suppressed():
		_blur_time = 0.0
		_cough_time = 0.0
		return
	var bi : float = settings.blur_interval[stage]
	if bi > 0.0:
		_blur_time += real_seconds
		if _blur_time >= bi:
			_blur_time = 0.0
			_pulse_vision()
	var ci : float = settings.cough_interval[stage]
	if ci > 0.0:
		_cough_time += real_seconds
		if _cough_time >= ci:
			_cough_time = 0.0
			cough()


## A cough: noise infected hear, stamina loss.
func cough() -> void:
	if player is Node3D:
		NoiseSystem.emit_noise((player as Node3D).global_position, settings.cough_noise_radius,
				settings.cough_noise_loudness, NoiseEvent.Type.VOICE, player)
	var st := _stamina()
	if st:
		st.subtract(settings.cough_stamina)
	coughed.emit()


func _pulse_vision() -> void:
	vision_pulsed.emit()
	if !visual_effects_enabled():
		return
	if _fx == null:
		_fx = InfectionFX.new()
		add_child(_fx)
	_fx.pulse(0.4 + 0.2 * stage)


func _hours_per_second() -> float:
	var needs := player.get_node_or_null(^"SurvivalNeeds")
	if needs and needs.has_method("game_hours_per_second"):
		return needs.game_hours_per_second()
	return 24.0 / (20.0 * 60.0)


func _stamina() -> CogitoAttribute:
	return player.get_attribute("stamina") as CogitoAttribute if player.has_method("get_attribute") else null


func _apply_stamina() -> void:
	var st := _stamina()
	if st == null or !("regen_modifiers" in st):
		return
	var m : float = 1.0 if is_suppressed() or GameMode.is_free_roam() else settings.stamina_regen[stage]
	if is_equal_approx(m, 1.0):
		st.regen_modifiers.erase(&"infection")
	else:
		st.regen_modifiers[&"infection"] = m
#endregion


#region HUD and hints
func _refresh_hud() -> void:
	var se := status_effects()
	if se == null:
		return
	if stage == 0:
		se.set_extra(&"infection", null, "")
	else:
		se.set_extra(&"infection", ICON, "Infection: %s" % stage_name(), 0.45 if is_suppressed() else 1.0)


func _hint(text: String) -> void:
	var pic = player.get("player_interaction_component")
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)
#endregion


#region Save provider
func get_save_key() -> String:
	return SAVE_KEY


func get_save_priority() -> int:
	return 0


func get_save_data() -> Variant:
	return {"exposure": exposure}


func apply_save_data(data: Variant) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	_set_exposure(float(data.get("exposure", 0.0)), true)
	_apply_stamina()
	_refresh_hud()


func reset_save_data() -> void:
	_set_exposure(0.0, true)
	_apply_stamina()
	_refresh_hud()
#endregion


## Sleep (WP-044): the infection runs its course over the skipped hours, and rest helps at low stages.
## Symptoms (coughs, blur) are not replayed.
func on_time_skip(hours: float, _real_seconds: float) -> void:
	if !enabled or GameMode.is_free_roam():
		return
	advance(hours, 0.0)
	rest(hours)
