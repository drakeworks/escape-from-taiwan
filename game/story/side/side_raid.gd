class_name SideRaid
extends Node
## WP-215: a small raid for a side story (as TempleRaid, WP-078): waves of the dead from [member sources] towards [member goal], called by something loud at
## [member call]. [signal wave_started], and [signal over] when the last of the last wave is dead or gone. [member seconds]: how long it has lasted.

signal wave_started(index: int, count: int)
signal over

const ALERT_EVERY := 0.7

var region : Node3D
var waves : Array = [5, 7]
var sources : Array = []
var goal := Vector3.ZERO
var call := Vector3.ZERO
var gap := 6.0
var fast := false
var running := false
var seconds := 0.0
var wave := -1
var alive : Array = []
var spawned := 0
var _gap := 0.0
var _noise := 0.0
var _tick := 0.0
var _settings : InfectedSettings


func start() -> void:
	if running:
		return
	running = true
	seconds = 0.0
	wave = -1
	spawned = 0
	_next()


func stop() -> void:
	running = false


func _next() -> void:
	wave += 1
	if wave >= waves.size():
		running = false
		over.emit()
		return
	alive.clear()
	var pop := PopulationManager.find(get_tree())
	if pop == null:
		return
	var map := region.get_world_3d().navigation_map
	for k in int(waves[wave]):
		var src : Vector3 = sources[k % sources.size()]
		var nav := NavigationServer3D.map_get_closest_point(map, src + Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.0, 2.0)))
		var inf := pop.spawn_at(nav if nav != Vector3.ZERO else src)
		if inf == null:
			continue
		if _settings == null:
			_settings = PopulationManager.WALKER.duplicate()
			_settings.leash_distance = 0.0
		inf.settings = _settings
		inf.apply_settings()
		inf.perception.notice_hit(goal)
		alive.append(inf)
	spawned += alive.size()
	_gap = 0.0
	_noise = 0.3
	wave_started.emit(wave, alive.size())


func _physics_process(delta: float) -> void:
	if !running:
		return
	seconds += delta
	_noise -= delta
	if _noise <= 0.0:
		_noise = ALERT_EVERY
		NoiseSystem.emit_noise(call, 110.0, 1.0, NoiseEvent.Type.ALARM, region)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.25
	var pop := PopulationManager.find(get_tree())
	alive = alive.filter(func(inf): return is_instance_valid(inf) and (pop == null or pop.managed.has(inf)) and !inf.is_dead)
	if alive.is_empty():
		_gap += 0.25
		if fast or _gap >= gap:
			_next()
