class_name Procession
extends Node
## WP-215: the dead on their way somewhere, with no mind for anybody: along [member way], each to a place of its own at the end of it ([member places]), where
## it stands and looks at [member at_last]. Whoever is woken ([method wake]) is as they always are; whoever loses him goes on.

signal arrived(inf: Infected)

var region : Node3D
var crowd : Array[Infected] = []
var way : Array = []                   # Vector3
var places : Callable                  # k -> Vector3
var at_last := Vector3.ZERO
var spread := 0.7
var on := true
var _i := {}                           # infected -> the next point of the way
var _there := {}
var _stop := {}                        # infected -> [seconds left, what it looks at]
var _t := 0.0


func add(at: Vector3) -> Infected:
	var inf := StoryKit.infected(region, at) as Infected
	crowd.append(inf)
	_i[inf] = 0
	drawn(inf, true)
	return inf


func living() -> Array[Infected]:
	return crowd.filter(func(i): return is_instance_valid(i) and !i.is_dead)


func there() -> int:
	return living().filter(func(i): return _there.get(i, false)).size()


## Stands where it is; its physics off.
func still(inf: Infected, yes: bool) -> void:
	inf.set_physics_process(!yes)
	if yes:
		inf.stop()   # (else the avoidance goes on walking it with what it last wanted)
		inf.velocity = Vector3.ZERO
		inf.nav_agent.velocity = Vector3.ZERO


## Goes where the way goes, and nowhere else.
func drawn(inf: Infected, yes: bool) -> void:
	still(inf, false)
	inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED if yes else Node.PROCESS_MODE_INHERIT
	inf.perception.set_active(!yes)
	if yes:
		inf.perception.reset()


func awake(inf: Infected) -> bool:
	return inf.perception.active


func wake(inf: Infected, point: Vector3) -> void:
	if !awake(inf):
		drawn(inf, false)
		_there[inf] = false
		_stop.erase(inf)
		inf.perception.notice_hit(point)


## It stops for [param seconds] and looks at [param what].
func pause(inf: Infected, seconds: float, what: Vector3) -> void:
	_stop[inf] = [seconds, what]
	still(inf, true)
	StoryKit.turn(inf, what, 0.8)


func paused(inf: Infected) -> bool:
	return _stop.has(inf)


func go_on(inf: Infected) -> void:
	if _stop.has(inf):
		_stop.erase(inf)
		still(inf, false)


func clear() -> void:
	for i in crowd:
		if is_instance_valid(i):
			i.queue_free()
	crowd.clear()
	_i.clear()
	_there.clear()
	_stop.clear()


func _exit_tree() -> void:
	for i in crowd:
		if is_instance_valid(i):
			i.queue_free()


func _physics_process(delta: float) -> void:
	if !on:
		return
	for inf in _stop.keys():
		if !is_instance_valid(inf):
			_stop.erase(inf)
			continue
		_stop[inf][0] -= delta
		if _stop[inf][0] <= 0.0:
			go_on(inf)
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.3
	for k in crowd.size():
		var inf := crowd[k]
		if !is_instance_valid(inf) or inf.is_dead or _there.get(inf, false) or _stop.has(inf):
			continue
		if awake(inf):
			if inf.current_state() in [&"Idle", &"Wander", &"Return"]:   # it has lost him: on it goes
				drawn(inf, true)
				_i[inf] = _nearest(inf.global_position)
			continue
		var n : int = _i.get(inf, 0)
		if n >= way.size():
			var spot : Vector3 = places.call(k)
			if inf.global_position.distance_to(spot) < 1.5:
				_there[inf] = true
				still(inf, true)
				StoryKit.turn(inf, at_last, 1.2)
				arrived.emit(inf)
			else:
				inf.move_to(spot, false)
			continue
		var to : Vector3 = way[n]
		if Vector2(inf.global_position.x - to.x, inf.global_position.z - to.z).length() < 2.2:
			_i[inf] = n + 1
			continue
		inf.move_to(to + Vector3(spread * sin(k * 1.9), 0, spread * cos(k * 2.7)), false)


func _nearest(at: Vector3) -> int:
	var best := 0
	for i in way.size():
		if at.distance_to(way[i]) < at.distance_to(way[best]):
			best = i
	return best
