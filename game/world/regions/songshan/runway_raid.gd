class_name RunwayRaid
extends Node
## WP-082 stage 4c (D-151): holding the runway while Amy taxis. Modelled on the temple's raid (TempleRaid, WP-078):
## start() sends WAVES of infected, one wave after another; each wave starts the plane on its next leg (LEGS: the
## hangar to the taxiway, west along it, up the link, to runway 10's threshold), the engine's noise sounding from
## the plane every ALERT_EVERY s and the infected told of it. A wave is over when all of its infected are dead (or
## gone: back in the population manager's pool) and the plane has finished its leg; the next comes WAVE_GAP s
## later. [signal raid_won] when the last is over, the plane at the threshold facing down the runway.
## - The infected come from around the plane (SOURCES, offsets from it, put on the navigation mesh), within the
##   population manager's despawn distance of the player who is near it.
## - [member touched] = the most raid infected within TOUCH m of the plane at once (reported, not failed on).
## Raiders have no leash (their own copy of the walker settings, as TempleRaid's).

signal wave_started(index: int, count: int)
signal raid_won

const WAVES := [4, 6, 8]
const WAVE_GAP := 5.0
const ALERT_EVERY := 0.7
const TAXI_SPEED := 7.0
const TOUCH := 4.0
## The plane's legs, one per wave: the points it taxis through (y 0).
const LEGS := [[Vector3(132.0, 0.0, -54.0), Vector3(60.0, 0.0, -54.0)],
	[Vector3(-220.0, 0.0, -54.0), Vector3(-220.0, 0.0, -96.0)],
	[Vector3(-232.0, 0.0, -100.0), Vector3(-238.0, 0.0, -100.0)]]
## Where the plane ends: runway 10's threshold, nose east down the runway.
const THRESHOLD := Vector3(-238.0, 0.0, -100.0)
const THRESHOLD_YAW := -PI * 0.5
## Where each wave's infected appear, around the plane.
const SOURCES := [Vector3(-38.0, 0.0, -30.0), Vector3(38.0, 0.0, -30.0), Vector3(0.0, 0.0, 42.0), Vector3(-42.0, 0.0, 18.0), Vector3(42.0, 0.0, 18.0)]

var region : Node3D
var plane : Node3D
var state := &"idle"            # idle, running, won
var wave := -1
var alive : Array = []          # this wave's infected
var spawned_total := 0
var killed := 0
var touched := 0
var fast := false               # tests: no gap between waves, the plane jumps to each leg's end
var taxiing := false
var _gap := 0.0
var _noise := 0.0
var _tick := 0.0
var _settings : InfectedSettings
var _tween : Tween


func start() -> void:
	if state == &"running":
		return
	state = &"running"
	wave = -1
	killed = 0
	touched = 0
	spawned_total = 0
	_next_wave()


func stop() -> void:
	state = &"idle"
	if _tween:
		_tween.kill()
	taxiing = false


## Puts [param p] at the threshold, nose down the runway (a load after the hold).
static func park(p: Node3D) -> void:
	p.global_position = THRESHOLD
	p.rotation.y = THRESHOLD_YAW


func _next_wave() -> void:
	wave += 1
	if wave >= WAVES.size():
		state = &"won"
		raid_won.emit()
		return
	_taxi(LEGS[wave])
	var pop := PopulationManager.find(get_tree())
	alive.clear()
	if pop == null:
		return
	var map := region.get_world_3d().navigation_map
	var n : int = WAVES[wave]
	for k in n:
		var src : Vector3 = plane.global_position + SOURCES[k % SOURCES.size()]
		var q := src + Vector3(randf_range(-3.0, 3.0), 0, randf_range(-3.0, 3.0))
		var nav := NavigationServer3D.map_get_closest_point(map, q)
		var inf := pop.spawn_at(nav if nav != Vector3.ZERO else src)
		if inf == null:
			continue
		if _settings == null:
			_settings = PopulationManager.WALKER.duplicate()
			_settings.leash_distance = 0.0
		inf.settings = _settings
		inf.apply_settings()
		inf.perception.notice_hit(plane.global_position)
		alive.append(inf)
	spawned_total += alive.size()
	_gap = 0.0
	_noise = 0.3
	wave_started.emit(wave, alive.size())


## The plane taxis through [param points], turning to face each.
func _taxi(points: Array) -> void:
	if _tween:
		_tween.kill()
	if fast:
		var last : Vector3 = points[points.size() - 1]
		var prev : Vector3 = points[points.size() - 2] if points.size() > 1 else plane.global_position
		plane.global_position = last
		plane.rotation.y = _yaw(prev, last) if prev.distance_to(last) > 0.1 else plane.rotation.y
		if wave == LEGS.size() - 1:
			park(plane)
		taxiing = false
		return
	taxiing = true
	_tween = create_tween()
	var from := plane.global_position
	for p in points:
		var to : Vector3 = p
		if from.distance_to(to) < 0.1:
			continue
		_tween.tween_property(plane, ^"rotation:y", _near_yaw(plane.rotation.y, _yaw(from, to)), 0.8)
		_tween.tween_property(plane, ^"global_position", to, from.distance_to(to) / TAXI_SPEED)
		from = to
	if wave == LEGS.size() - 1:
		_tween.tween_property(plane, ^"rotation:y", THRESHOLD_YAW, 1.0)
	_tween.finished.connect(func(): taxiing = false)


## The yaw that points the plane's nose (-z) from [param a] toward [param b].
static func _yaw(a: Vector3, b: Vector3) -> float:
	var d := b - a
	return atan2(-d.x, -d.z)


static func _near_yaw(current: float, target: float) -> float:
	return current + wrapf(target - current, -PI, PI)


func _physics_process(delta: float) -> void:
	if state != &"running":
		return
	_noise -= delta
	if _noise <= 0.0:
		_noise = ALERT_EVERY
		var ns := get_node_or_null(^"/root/NoiseSystem")
		if ns:
			ns.emit_noise(plane.global_position + Vector3(0, 1.0, 0), 110.0, 1.0, NoiseEvent.Type.VEHICLE, region)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.25
	var pop := PopulationManager.find(get_tree())
	var near := 0
	var i := alive.size() - 1
	while i >= 0:
		var inf = alive[i]
		var gone : bool = !is_instance_valid(inf) or (pop != null and !pop.managed.has(inf))
		if gone or inf.is_dead:
			if !gone:
				killed += 1
			alive.remove_at(i)
		elif (inf as Node3D).global_position.distance_to(plane.global_position) < TOUCH:
			near += 1
		i -= 1
	touched = maxi(touched, near)
	if alive.is_empty() and !taxiing:
		_gap += 0.25
		if fast or _gap >= WAVE_GAP:
			_next_wave()
