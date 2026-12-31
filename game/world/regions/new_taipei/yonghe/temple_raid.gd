class_name TempleRaid
extends Node
## WP-078 stage 3 (D-134): the night of the fireworks. The Watch's hives made the noise; the dead answer it.
## Modelled on the night market's raid (MarketRaid, WP-073): start() sends WAVES of infected, one wave after
## another, from Zhulin Road (north and south) and Yonghe Road east of the crossroads, through the paifang
## and down the temple lane to the Watch's gate. A relayed alert from just outside the gate keeps them coming
## (an alert with nothing in sight fades within a second); there they see whoever holds the gate.
## - A wave is over when all of its infected are dead (or gone: put back in the pool by the population
##   manager). The next wave comes WAVE_GAP s later. [signal raid_won] after the last wave.
## - [member breach] = the most raid infected inside the temple's walls at once (reported, not failed on).
## Raiders have no leash (their own copy of the walker settings, which the pool resets on reuse).

signal wave_started(index: int, count: int)
signal raid_won

const G := YongheTown.G
const WAVES := [4, 6, 8]
const WAVE_GAP := 6.0
const ALERT_EVERY := 0.7
## Zhulin Road north of the lane, Zhulin Road south of it, and the crossroads with Yonghe Road: 35-55 m from
## the gate and within the population manager's despawn distance (100 m) of the hives, where the raid starts.
const SOURCES := [Vector3(-152.0, G, 64.0), Vector3(-152.0, G, 22.0), Vector3(-150.0, G, 2.0)]
## Where they are sent: just inside the gate; the alert sounds from just outside it.
const GOAL := Vector3(YongheTown.BARRICADE_X - 4.0, G, 48.0)
const CALL := Vector3(YongheTown.BARRICADE_X + 3.0, G + 1.0, 48.0)

var town : YongheTown
var state := &"idle"            # idle, running, won
var wave := -1
var alive : Array = []          # this wave's infected
var spawned_total := 0
var killed := 0
var breach := 0
var fast := false               # tests: no gap between waves
var hold := false               # no further wave until this is off again (WP-212: what happens after the first one)
var _gap := 0.0
var _noise := 0.0
var _tick := 0.0
var _settings : InfectedSettings


## [param from]: the wave to begin with (0 the first).
func start(from := 0) -> void:
	if state == &"running":
		return
	state = &"running"
	wave = from - 1
	killed = 0
	breach = 0
	spawned_total = 0
	_next_wave()


func stop() -> void:
	state = &"idle"


func _next_wave() -> void:
	wave += 1
	if wave >= WAVES.size():
		state = &"won"
		raid_won.emit()
		return
	var pop := PopulationManager.find(get_tree())
	alive.clear()
	if pop == null:
		return
	var map := town.get_world_3d().navigation_map
	var n : int = WAVES[wave]
	for k in n:
		var src : Vector3 = SOURCES[k % SOURCES.size()]
		var q := src + Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.0, 2.0))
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
	_noise = 0.3
	wave_started.emit(wave, alive.size())


func _physics_process(delta: float) -> void:
	if state != &"running":
		return
	_noise -= delta
	if _noise <= 0.0:
		_noise = ALERT_EVERY
		var ns := get_node_or_null(^"/root/NoiseSystem")
		if ns:
			ns.emit_noise(CALL, 110.0, 1.0, NoiseEvent.Type.SCREAM, town)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.25
	var pop := PopulationManager.find(get_tree())
	var inside := 0
	var i := alive.size() - 1
	while i >= 0:
		var inf = alive[i]
		var gone : bool = !is_instance_valid(inf) or (pop != null and !pop.managed.has(inf))
		if gone or inf.is_dead:
			if !gone:
				killed += 1
			alive.remove_at(i)
		elif town.inside_walls(inf.global_position):
			inside += 1
		i -= 1
	breach = maxi(breach, inside)
	if alive.is_empty() and !hold:
		_gap += 0.25
		if fast or _gap >= WAVE_GAP:
			_next_wave()
