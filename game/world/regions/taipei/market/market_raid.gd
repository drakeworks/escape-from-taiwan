class_name MarketRaid
extends Node
## WP-073 stage 2: the night raid on the night market's camp ("they come at night, when the lights go
## on"). WP-076's defence mission starts it; it reports, the mission decides.
## - start(): the camp's lights go on and WAVES of infected come, one wave after another, from the far end
##   of the street and up the lane, drawn to the barricade's gap. The camp (the generator, the lights)
##   gives them a relayed alert every ALERT_EVERY s (an alert with nothing in sight fades within a second), from the street side of the gap (as an infected's
##   scream does: alerted, running there). Alerted without a target in sight fades in a second or two, so
##   it is repeated until they arrive; there they see whoever holds the camp. Infected in the street nearby
##   hear it too and join in. Raiders have no leash (walkers give up 45 m from where they started; these
##   start 60-70 m out): their own copy of the walker settings, which the pool resets on reuse.
## - A wave is over when all of its infected are dead (or gone: one the population manager put back in
##   the pool because the player went far away counts as gone). The next wave comes WAVE_GAP s later.
## - [signal wave_started], [signal raid_won] after the last wave; [member breach] = the most raid infected
##   inside the camp's safe zone at once (the mission can fail on it).

signal wave_started(index: int, count: int)
signal raid_won

const G := NightMarket.G
const WAVES := [4, 5, 6]
const WAVE_GAP := 6.0
const ALERT_EVERY := 0.7
## Where they come from: the street's far end (two points) and the lane.
const SOURCES := [Vector3(-596.0, G, -12.5), Vector3(-588.0, G, -7.5), Vector3(-613.0, G, 26.0)]
## Where they are sent: just inside the barricade's gap; the alert sounds from just outside it (inside,
## the barricade would stand between it and the street and halve its range).
const GOAL := Vector3(NightMarket.BARRICADE_X - 4.0, G, -10.0)
const CALL := Vector3(NightMarket.BARRICADE_X + 3.0, G + 1.0, -10.0)

var market : NightMarket
var state := &"idle"            # idle, running, won
var wave := -1
var alive : Array = []          # this wave's infected
var spawned_total := 0
var killed := 0
var breach := 0
var fast := false               # tests: no gap between waves
var _gap := 0.0
var _noise := 0.0
var _tick := 0.0
var _settings : InfectedSettings


func start() -> void:
	if state == &"running":
		return
	state = &"running"
	wave = -1
	killed = 0
	breach = 0
	spawned_total = 0
	market.lights_forced = 1.0
	market.set_camp_lights(1.0)
	_next_wave()


## Ends the raid early (a mission failed or was abandoned): the lights follow the time of day again.
func stop() -> void:
	state = &"idle"
	_release_lights()


func _next_wave() -> void:
	wave += 1
	if wave >= WAVES.size():
		state = &"won"
		_release_lights()
		raid_won.emit()
		return
	var pop := PopulationManager.find(market.get_tree())
	alive.clear()
	if pop == null:
		return
	var map := market.get_world_3d().navigation_map
	var n : int = WAVES[wave]
	for k in n:
		var src : Vector3 = SOURCES[k % SOURCES.size()]
		var q := src + Vector3(randf_range(-2.0, 2.0), 0, randf_range(-1.5, 1.5))
		var nav := NavigationServer3D.map_get_closest_point(map, q)
		var inf := pop.spawn_at(nav if nav != Vector3.ZERO else src)
		if inf == null:
			continue
		if _settings == null:
			_settings = PopulationManager.WALKER.duplicate()
			_settings.leash_distance = 0.0
		inf.settings = _settings
		inf.apply_settings()
		inf.perception.notice_hit(GOAL)
		alive.append(inf)
	spawned_total += alive.size()
	_gap = 0.0
	_noise = 0.3   # the first call once their hearing is set up
	wave_started.emit(wave, alive.size())


func _release_lights() -> void:
	market.lights_forced = -1.0
	market._on_night(0.0)


func _physics_process(delta: float) -> void:
	if state != &"running":
		return
	_noise -= delta
	if _noise <= 0.0:
		_noise = ALERT_EVERY
		var ns := get_node_or_null(^"/root/NoiseSystem")
		if ns:
			ns.emit_noise(CALL, 110.0, 1.0, NoiseEvent.Type.SCREAM, market)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.25
	var pop := PopulationManager.find(market.get_tree())
	var inside := 0
	var i := alive.size() - 1
	while i >= 0:
		var inf = alive[i]
		var gone : bool = !is_instance_valid(inf) or (pop != null and !pop.managed.has(inf))
		if gone or inf.is_dead:
			if !gone:
				killed += 1
			alive.remove_at(i)
		elif market.safe_zone.contains(inf.global_position):
			inside += 1
		i -= 1
	breach = maxi(breach, inside)
	if alive.is_empty():
		_gap += 0.25
		if fast or _gap >= WAVE_GAP:
			_next_wave()
