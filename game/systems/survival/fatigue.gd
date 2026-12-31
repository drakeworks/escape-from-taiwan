extends Node
class_name Fatigue
## Fatigue of the EFT player (WP-030, D-061): a child of the player next to the NeedAttribute "fatigue"
## (shown as "Rest"; full = rested). The bar drains slowly with in-game hours awake and faster with every
## point of stamina spent (sprinting, jumping, melee, coughing: read from the stamina attribute's
## decreases, so new stamina costs count without wiring). Tired (< 30 %): max stamina x0.75; exhausted
## (< 10 %): x0.5. Never costs health. Sleep restores it through [method rest] (WP-044); drinks with
## FoodItemPD.fatigue_restore (canned coffee) give a little. Stops while paused, while a UI is open and in
## free roam (where max stamina is back to normal). The bar is saved by COGITO as a player attribute.

signal state_changed(state: int, previous: int)

enum State { RESTED, TIRED, EXHAUSTED }
const MAX_FRAME_DELTA := 0.25
const HINTS := ["You feel rested.", "You are getting tired. Sleep in a safehouse.", "You are exhausted. You need sleep."]

@export var settings : FatigueSettings
## Off: no drain or penalty (tests, cutscenes). Free roam also turns it off.
@export var enabled := true

var player : Node
var stamina : CogitoAttribute
var state := State.RESTED
## Max stamina from the player scene; the penalty scales this.
var base_stamina_max := 0.0
var _last_stamina := -1.0


func _ready() -> void:
	if settings == null:
		settings = load("res://game/systems/survival/fatigue_default.tres")
	player = get_parent()
	add_to_group(TimeSkip.GROUP)
	_bind.call_deferred()


func _bind() -> void:
	stamina = player.get_attribute("stamina") if player.has_method("get_attribute") else null
	if stamina == null:
		return
	base_stamina_max = stamina.value_max
	_last_stamina = stamina.value_current
	stamina.attribute_changed.connect(_on_stamina_changed)
	var b := bar()
	if b:   # loads and drinks change the bar directly
		b.attribute_changed.connect(func(_n, _v, _m, increased): _update_state(increased))
	_update_state(true)


func bar() -> NeedAttribute:
	return player.get_attribute("fatigue") as NeedAttribute if player.has_method("get_attribute") else null


func is_active() -> bool:
	return enabled and !GameMode.is_free_roam() and !get_tree().paused and !bool(player.get("is_showing_ui"))


## Max stamina multiplier for the current state.
func stamina_factor() -> float:
	if !enabled or GameMode.is_free_roam():
		return 1.0
	match state:
		State.TIRED:
			return settings.tired_stamina_max
		State.EXHAUSTED:
			return settings.exhausted_stamina_max
	return 1.0


func _process(delta: float) -> void:
	if stamina == null:
		return
	if !is_active():
		_apply_stamina()   # free roam lifts the penalty
		return
	delta = minf(delta, MAX_FRAME_DELTA)
	advance(delta * _hours_per_second())


## Drains the bar by [param hours] of in-game time awake (tests call this to simulate time).
func advance(hours: float) -> void:
	var b := bar()
	if b == null or !enabled or GameMode.is_free_roam():
		return
	b.subtract(b.value_max * hours / settings.hours_awake_to_empty)
	_update_state()


## Sleep for [param hours]: restores the bar (WP-044 calls this, with Infection.rest).
func rest(hours: float) -> void:
	var b := bar()
	if b == null:
		return
	var before := state
	b.add(settings.rest_per_hour * hours)
	_update_state(true)
	if state < before:
		_hint(HINTS[state] if state == State.RESTED else "You feel a little more rested.")


## Called by any change of the stamina attribute: spent stamina tires the player.
func _on_stamina_changed(_n: String, value: float, _max: float, has_increased: bool) -> void:
	var spent := _last_stamina - value
	_last_stamina = value
	if has_increased or spent <= 0.0 or !is_active():
		return
	var b := bar()
	if b:
		b.subtract(spent * settings.per_stamina_spent)
		_update_state()


func _update_state(quiet := false) -> void:
	var b := bar()
	if b == null:
		return
	var f := b.fraction()
	var s := State.EXHAUSTED if f < settings.exhausted_fraction else (State.TIRED if f < settings.tired_fraction else State.RESTED)
	if s != state:
		var prev := state
		state = s
		if !quiet and (s > prev or s == State.RESTED):
			_hint(HINTS[s])
		state_changed.emit(s, prev)
	_apply_stamina()


func _apply_stamina() -> void:
	if stamina == null or base_stamina_max <= 0.0:
		return
	var m := base_stamina_max * stamina_factor()
	if is_equal_approx(stamina.value_max, m):
		return
	stamina.value_max = m
	if stamina.value_current > m:
		stamina.value_current = m
		_last_stamina = m
	stamina.attribute_changed.emit(stamina.attribute_name, stamina.value_current, stamina.value_max, false)


func _hours_per_second() -> float:
	var needs := player.get_node_or_null(^"SurvivalNeeds")
	if needs and needs.has_method("game_hours_per_second"):
		return needs.game_hours_per_second()
	return 24.0 / (20.0 * 60.0)


func _hint(text: String) -> void:
	var pic = player.get("player_interaction_component")
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)


## Sleep (WP-044): the skipped hours are spent resting.
func on_time_skip(hours: float, _real_seconds: float) -> void:
	if enabled and !GameMode.is_free_roam():
		rest(hours)
