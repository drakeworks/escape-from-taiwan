extends Node
class_name SurvivalNeeds
## Hunger and thirst for the EFT player (WP-028, D-050). A child of the player next to the
## NeedAttribute nodes "hunger" and "thirst". Values decay per in-game hour (the EnvironmentController's
## day length when its cycle runs, else [member SurvivalSettings.fallback_day_length_minutes]).
## Low (< 25 %): a hint and halved stamina regeneration. Empty: slow health loss through the player's
## Damageable (ENVIRONMENTAL), never below 10 % health. Stops while the game is paused or a UI is open,
## and does nothing in free roam.

signal need_low(need_name: String)
signal need_empty(need_name: String)
signal need_recovered(need_name: String)

const NEEDS := ["hunger", "thirst"]
## Longest frame that counts in full (scene loads and hitches would otherwise eat a chunk of a need).
const MAX_FRAME_DELTA := 0.25
const HINT_LOW := {"hunger": "You are getting hungry.", "thirst": "You are getting thirsty."}
const HINT_EMPTY := {"hunger": "You are starving. Eat something.", "thirst": "You are dehydrated. Drink something."}

@export var settings : SurvivalSettings
## Off: no decay, penalties or damage (tests, cutscenes). Free roam also turns all of it off.
@export var enabled := true

var player : Node
var stamina : CogitoAttribute
var damageable : Damageable
## Real seconds of pending empty-need damage time.
var _empty_time := 0.0
var _state := {}   # need -> 0 ok, 1 low, 2 empty


func _ready() -> void:
	add_to_group(TimeSkip.GROUP)
	if settings == null:
		settings = SurvivalSettings.new()
	player = get_parent()
	for n in NEEDS:
		_state[n] = 0


func need(need_name: String) -> NeedAttribute:
	return player.get_attribute(need_name) as NeedAttribute if player.has_method("get_attribute") else null


func is_low(need_name: String) -> bool:
	return int(_state.get(need_name, 0)) >= 1


func is_empty(need_name: String) -> bool:
	return int(_state.get(need_name, 0)) == 2


## True when decay and penalties apply now.
func is_active() -> bool:
	return enabled and !GameMode.is_free_roam() and !get_tree().paused and !bool(player.get("is_showing_ui"))


## In-game hours that pass per real second.
func game_hours_per_second() -> float:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	var minutes : float = settings.fallback_day_length_minutes
	if env and env.day_night_cycle and env.day_length_minutes > 0.0:
		minutes = env.day_length_minutes
	return 24.0 / (minutes * 60.0)


func _process(delta: float) -> void:
	if stamina == null:
		stamina = player.get_attribute("stamina") if player.has_method("get_attribute") else null
		damageable = Damageable.on(player)
	if !is_active():
		_set_stamina_multiplier(1.0)
		return
	delta = minf(delta, MAX_FRAME_DELTA)   # a loading stall is not time lived
	advance(delta * game_hours_per_second(), delta)


## Decays the needs by [param hours] of in-game time and applies penalties for [param real_seconds]
## (tests call this to simulate long stretches).
func advance(hours: float, real_seconds: float) -> void:
	var h := need("hunger")
	var t := need("thirst")
	if h:
		h.subtract(h.value_max * hours / settings.hunger_hours_to_empty)
	if t:
		t.subtract(t.value_max * hours / settings.thirst_hours_to_empty)
	_update_states()
	var empties := 0
	var low := false
	for n in NEEDS:
		low = low or is_low(n)
		empties += 1 if is_empty(n) else 0
	_set_stamina_multiplier(settings.low_stamina_regen if low else 1.0)
	if empties == 0:
		_empty_time = 0.0
		return
	_empty_time += real_seconds
	while _empty_time >= settings.damage_interval:
		_empty_time -= settings.damage_interval
		_starve(settings.empty_damage_per_minute * empties * settings.damage_interval / 60.0)


func _update_states() -> void:
	for n in NEEDS:
		var a := need(n)
		if a == null:
			continue
		var s := 2 if a.value_current <= 0.0 else (1 if a.fraction() < settings.low_fraction else 0)
		var old : int = _state[n]
		if s == old:
			continue
		_state[n] = s
		if s > old:
			if s == 1 or old == 0:
				need_low.emit(n)
			if s == 2:
				need_empty.emit(n)
			_hint(HINT_EMPTY[n] if s == 2 else HINT_LOW[n])
		elif s == 0:
			need_recovered.emit(n)


func _starve(amount: float) -> void:
	var health := player.get_attribute("health") as CogitoAttribute
	if health == null:
		return
	var floor_value := health.value_max * settings.empty_health_floor
	amount = minf(amount, health.value_current - floor_value)
	if amount <= 0.0:
		return
	if damageable:
		damageable.apply_damage(DamageInfo.new(amount, DamageInfo.Type.ENVIRONMENTAL, self))
	else:
		health.subtract(amount)


func _set_stamina_multiplier(m: float) -> void:
	if stamina and "regen_multiplier" in stamina:
		stamina.regen_multiplier = m


func _hint(text: String) -> void:
	var pic = player.get("player_interaction_component")
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)


## Sleep (WP-044): the needs decay over the skipped hours; no starvation damage while asleep.
func on_time_skip(hours: float, _real_seconds: float) -> void:
	if enabled and !GameMode.is_free_roam():
		advance(hours, 0.0)
