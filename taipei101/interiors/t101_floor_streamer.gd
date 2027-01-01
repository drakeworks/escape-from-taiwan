class_name T101FloorStreamer
extends Node3D
## Loads interior floors around the player and frees the rest, so only a handful of the tower's 106
## levels exist at any time. Builders are registered per key prefix ("T" tower storey, "P" podium mall
## level, "K" parking level); keys look like "T:23".
##
## Rules (E, tuned for a mid-range PC):
## - outside at street level: tower lobby and the podium's ground floor (seen through the glass);
## - inside the tower: the player's storey and one above/below;
## - inside the mall: every mall level (the atrium shows them all) plus the tower's mall storeys;
## - in the basements: the player's level and its neighbours;
## - riding a lift: the lift's current stop while doors are open, and the destination while moving.
## At most [member builds_per_frame] floors are built per frame; [method load_now] builds synchronously.
##
## Storey culling (WP-126): with [member hide_far_storeys], while the player is inside (tower, podium,
## basements or a lift) a loaded tower storey ("T") more than one floor from the player's is hidden, not
## unloaded: closed storeys cannot be seen through their slabs, but still cost draw calls (the lobby loads
## T:-1..T:5 with the mall, 2,118 draw calls before, about 1,870 after). Mall and parking levels stay
## visible (the atrium shows every mall level).
##
## Threaded streaming (WP-051, KI-003): building a floor's geometry takes 3-60 ms on the test VM, adding
## the finished node to the tree 0.1-2.6 ms. With [member threaded] the builder runs on a WorkerThreadPool
## task (one at a time) on a node outside the tree; the main thread only adds the finished floor.
## Shared static caches the builders read (materials, elevations, lift plan, office config) are filled on
## the main thread first ([method prewarm]), so the task only reads them.

signal floor_loaded(key: String)
signal floor_unloaded(key: String)
## Main-thread time spent on one floor (ms): the add to the tree, plus the build when not threaded.
signal floor_main_thread_step(key: String, ms: float)

@export var builds_per_frame := 1
@export var unload_delay := 1.5
@export var neighbours := 1
@export var hide_far_storeys := true

var builders : Dictionary = {}       # prefix -> Callable(int) -> Node3D
var loaded : Dictionary = {}         # key -> Node3D
var _unload_timers : Dictionary = {}
var _queue : Array = []
var _player : Node3D
var forced : Array = []              # keys always kept (tests, cutscenes)
var _inside := false                 # the player is inside the building (set by desired_keys)
## Build floors on a worker thread (WP-051); off = the old one-build-per-frame main-thread path.
@export var threaded := true
## Longest main-thread step of any floor so far (ms), and the build time of the last threaded floor.
var max_main_step_ms := 0.0
var last_thread_build_ms := 0.0
var _task_id := -1
var _task_key := ""
var _task_node : Node3D
var _task_ms := 0.0
static var _prewarmed := false


func _ready() -> void:
	add_to_group(&"t101_streamer")
	prewarm()


func _exit_tree() -> void:
	_finish_task(false)


## Fills the static caches that floor builders share, on the main thread, so threaded builds only read
## them: every floor's elevation, the lift plan, the materials and the office configuration.
static func prewarm() -> void:
	if _prewarmed:
		return
	_prewarmed = true
	for f in range(T101Spec.LOWEST_FLOOR, T101Spec.SKYLINE_FLOOR + 1):
		if f != 0:
			T101Spec.elevation(f)
	T101LiftPlan.shafts()
	T101Fit.new_kit()
	T101Offices.config()
	RoomKit.prewarm()      # (WP-240: StreetKit.plain says why)
	for k in T101Fit.LAMPS:
		T101Fit.lamp(k)


func is_building(key := "") -> bool:
	return _task_id != -1 and (key == "" or key == _task_key)


func register(prefix: String, builder: Callable) -> void:
	builders[prefix] = builder


## True while the player is inside the tower, the podium or the parking (WP-139: the weather hides the
## rain there).
func player_inside() -> bool:
	return _inside


func is_loaded(key: String) -> bool:
	return loaded.has(key)


## Builds [param keys] immediately (used at level start and by tests).
func load_now(keys: Array) -> void:
	_finish_task(true)
	for k in keys:
		if T101Spec.is_playable(int(String(k).get_slice(":", 1))):
			_build(k)


func desired_keys() -> Array:
	if !is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"Player") as Node3D
	var keys := forced.filter(func(k): return T101Spec.is_playable(int(String(k).get_slice(":", 1))))
	_inside = false
	if !_player:
		return keys
	var p := _player.global_position
	var lift := T101Elevators.lift_containing(_player)
	_inside = lift != null
	if lift:
		if lift.is_moving():
			_add_tower(keys, lift.target_floor, 0)
			return keys
		var cf := lift.current_floor
		if cf <= -2:
			_add_parking(keys, cf)
		else:
			_add_tower(keys, cf, neighbours)
			if cf >= -1 and cf <= 5:
				_add_mall(keys)
		return keys
	var y := p.y + 0.3
	var f := T101Spec.floor_at_height(y)
	var in_tower := T101Plan.contains(Vector2(p.x, p.z), y) and p.x > T101TowerFloor.PODIUM_EDGE_X
	var in_podium := T101SiteLayout.PODIUM.has_point(Vector2(p.x, p.z)) and y < T101SiteLayout.PODIUM_HEIGHT
	_inside = in_tower or in_podium or (y < -0.5 and f <= -2)
	if y < -0.5 and f <= -2:
		_add_parking(keys, f)
		if f == -2:
			_add_mall(keys)
	elif in_tower:
		_add_tower(keys, f, neighbours)
		if f <= 5:
			_add_mall(keys)
	elif in_podium or (y < 0.0):
		_add_mall(keys)
	elif y > T101SiteLayout.PODIUM_HEIGHT + 5.0:
		# On an exterior deck (91F outdoor observatory, Skyline 460): the storey behind the doors.
		_add_tower(keys, f, neighbours)
	else:
		# Outside: ground-floor interiors visible through the glass. Close to the mall, pre-build its other
		# levels too so walking in doesn't trigger several builds at once.
		_add_key(keys, "T:1")
		_add_key(keys, "P:1")
		# WP-141: loaded within 35 m, kept until 60 m, so walking along the plaza edge does not load and
		# free the twelve mall storeys over and over.
		var pr := T101SiteLayout.PODIUM.grow(60.0 if loaded.has("P:3") else 35.0)
		if pr.has_point(Vector2(p.x, p.z)) and y < 12.0:
			_add_mall(keys)
	return keys


func _add_key(keys: Array, k: String) -> void:
	if !T101Spec.is_playable(int(k.get_slice(":", 1))):   # sealed storey (WP-138): never built
		return
	if !keys.has(k) and builders.has(k.get_slice(":", 0)):
		keys.append(k)


func _add_tower(keys: Array, f: int, radius: int) -> void:
	if f <= -2:
		_add_parking(keys, f)
		return
	for d in range(-radius, radius + 1):
		var g : int = f + d
		if g == 0:
			g = f + d + (1 if d > 0 else -1)
		if g >= -1 and g <= T101Spec.SKYLINE_FLOOR:
			_add_key(keys, "T:%d" % g)
		elif g <= -2:
			_add_key(keys, "K:%d" % g)
	if radius > 0 and f >= WELL[0] and f <= WELL[2]:
		for g : int in WELL:
			_add_key(keys, "T:%d" % g)


## The storeys the damper's well joins: from each of them the others are seen through it (WP-232: from 91F one looked down past 89F and 88F, which were not there, on the
## city's roofs).
const WELL := [88, 89, 91]


func _add_mall(keys: Array) -> void:
	for f in [-1, 1, 2, 3, 4, 5]:
		_add_key(keys, "P:%d" % f)
		_add_key(keys, "T:%d" % f)


func _add_parking(keys: Array, f: int) -> void:
	for d in [-1, 0, 1]:
		var g : int = f + d
		if g <= -2 and g >= T101Spec.LOWEST_FLOOR:
			_add_key(keys, "K:%d" % g)
		elif g == -1:
			_add_key(keys, "T:-1")
			_add_key(keys, "P:-1")


## Where the player was a moment ago: a jump (a save loaded, somebody set down elsewhere) and not a step means that his own storey must be there at once. It was built on the
## thread, for a tenth of a second and more, and he fell past it: a save made on 33F began on the roof of the mall (WP-233).
var _was := Vector3.INF
## Off only where the thread's work is measured (test_t101_streaming_perf sets the player down on floor after floor).
var catches := true


func _catch(want: Array) -> void:
	if !catches or !is_instance_valid(_player):
		return
	var at := _player.global_position
	var jumped := _was.distance_squared_to(at) > 9.0
	_was = at
	if !jumped or T101Elevators.lift_containing(_player) != null:
		return
	var f := T101Spec.floor_at_height(at.y + 0.3)
	var own := want.filter(func(k: String) -> bool: return int(k.get_slice(":", 1)) == f and !loaded.has(k))
	if !own.is_empty():
		load_now(own)


func _process(delta: float) -> void:
	var want := desired_keys()
	_catch(want)
	for k in want:
		_unload_timers.erase(k)
		if !loaded.has(k) and !_queue.has(k):
			_queue.append(k)
	var unloaded := false
	for k in loaded.keys():
		if !want.has(k):
			_unload_timers[k] = _unload_timers.get(k, 0.0) + delta
			# One floor freed per frame (WP-141: leaving the mall freed ten at once, a 45 ms frame).
			if _unload_timers[k] >= unload_delay and !unloaded:
				_unload(k)
				unloaded = true
	# Nearest first: the player's own storey builds before the neighbours.
	_queue = _queue.filter(func(k): return want.has(k))
	if _queue.size() > 1 and is_instance_valid(_player):
		var pf := T101Spec.floor_at_height(_player.global_position.y + 0.3)
		_queue.sort_custom(func(a, b): return absi(int(a.get_slice(":", 1)) - pf) < absi(int(b.get_slice(":", 1)) - pf))
	_cull_storeys()
	if threaded:
		_poll_task(want)
		return
	for i in builds_per_frame:
		if _queue.is_empty():
			break
		_build(_queue.pop_front())


## Storey culling (see the class notes): tower storeys more than one floor away are hidden while inside.
func _cull_storeys() -> void:
	var pf := T101Spec.floor_at_height(_player.global_position.y + 0.3) if is_instance_valid(_player) else 1
	for k in loaded:
		var n := loaded[k] as Node3D
		if !is_instance_valid(n):
			continue
		var show := true
		if hide_far_storeys and _inside and (k as String).begins_with("T:"):
			var g := int((k as String).get_slice(":", 1))
			var d := absi(g - pf)
			if (g > 0) != (pf > 0):
				d -= 1   # there is no floor 0
			show = d <= 1 or (g in WELL and pf >= WELL[0] and pf <= WELL[2])
		if n.visible != show:
			n.visible = show


## Threaded path: attach a finished build, then start the next one.
func _poll_task(want: Array) -> void:
	if _task_id != -1:
		if !WorkerThreadPool.is_task_completed(_task_id):
			return
		_finish_task(want.has(_task_key))
	if _queue.is_empty():
		return
	var key : String = _queue.pop_front()
	var prefix := key.get_slice(":", 0)
	if loaded.has(key) or !builders.has(prefix):
		return
	_task_key = key
	_task_node = null
	var builder : Callable = builders[prefix]
	var f := int(key.get_slice(":", 1))
	_task_id = WorkerThreadPool.add_task(_run_build.bind(builder, f), false, "T101 floor " + key)


## Runs on the worker thread: builds the floor outside the tree.
func _run_build(builder: Callable, f: int) -> void:
	var t0 := Time.get_ticks_usec()
	_task_node = builder.call(f)
	_task_ms = (Time.get_ticks_usec() - t0) / 1000.0


## Waits for the running build (if any); adds it to the tree when [param attach] and still not loaded.
func _finish_task(attach: bool) -> void:
	if _task_id == -1:
		return
	while !WorkerThreadPool.is_task_completed(_task_id):   # the build may be waiting for the drawing server, which only this thread runs
		RenderingServer.force_sync()
		OS.delay_usec(200)
	WorkerThreadPool.wait_for_task_completion(_task_id)
	_task_id = -1
	var node := _task_node
	var key := _task_key
	_task_node = null
	_task_key = ""
	last_thread_build_ms = _task_ms
	if node == null:
		return
	if !attach or loaded.has(key) or !is_inside_tree():
		discard(node)
		return
	var t0 := Time.get_ticks_usec()
	_attach(key, node)
	_step_done(key, (Time.get_ticks_usec() - t0) / 1000.0)


## Frees a floor built but never added (a build finished after the player left, or the streamer closing).
## Its mesh nodes give up their meshes first: harmless on a real renderer, and it keeps the headless
## renderer from asking a freed mesh for its surfaces (KI-041, WP-184, D-251).
static func discard(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	for m in node.find_children("*", "MeshInstance3D", true, false):
		(m as MeshInstance3D).mesh = null
	node.free()


func _step_done(key: String, ms: float) -> void:
	max_main_step_ms = maxf(max_main_step_ms, ms)
	floor_main_thread_step.emit(key, ms)


func _build(key: String) -> void:
	if loaded.has(key):
		return
	var prefix := key.get_slice(":", 0)
	var f := int(key.get_slice(":", 1))
	if !builders.has(prefix):
		return
	var t0 := Time.get_ticks_usec()
	var node : Node3D = builders[prefix].call(f)
	if node == null:
		return
	_attach(key, node)
	_step_done(key, (Time.get_ticks_usec() - t0) / 1000.0)


func _attach(key: String, node: Node3D) -> void:
	node.name = key.replace(":", "_").replace("-", "m")
	add_child(node)
	loaded[key] = node
	_queue.erase(key)
	floor_loaded.emit(key)


func _unload(key: String) -> void:
	var n : Node = loaded.get(key)
	loaded.erase(key)
	_unload_timers.erase(key)
	if is_instance_valid(n):
		n.queue_free()
	floor_unloaded.emit(key)
