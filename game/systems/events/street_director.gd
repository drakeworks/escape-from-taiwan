class_name StreetDirector
extends Node
## WP-250 (D-317): the rhythm of the streets. A child "StreetDirector" of the EFT player, in story mode once the fever night is over (a1_fever_done).
##
## On foot under the open sky something happens every 60 to 90 seconds ([constant DUE]), and after whatever happened there are at least 30 to 45 quiet ones
## ([constant REST]). Whatever: also an encounter it had no hand in (a zone's own infected) counts, and the clock starts anew from there. What it brings:
## - **a group** ([method _group]): two to four come for Zhen, from two sides where there are two, out of his sight, one of them crying out first;
## - **somebody in a doorway** ([method _lurker]): one stands against a wall somewhere ahead and has not noticed him;
## - **a noise** ([method _noise]): something falls round a corner, and who knocked it over is there.
## It waits while there is a talk, a scene, a raid or a menu, in a safehouse, in a vehicle, indoors (buildings have their own people), and while he is badly hurt.
## Nobody is added to the crowd: whoever comes is within the population's budget; if that is used up, someone far off and out of sight is put away first.
## While it is quiet no zone sends anybody near him, and those who have not noticed him see him less far ([constant REST_SIGHT]).

signal happened(what: StringName, how_many: int)

enum Now { WAITING, MET, RESTING }

const DUE := Vector2(60.0, 90.0)           # s from one happening's beginning to the next one's
const REST := Vector2(30.0, 45.0)          # s of quiet after one is over, at least
const NO_MORE_THAN := 130.0                # s after which it stops waiting for a better place
const TICK := 0.25
const START := 35.0                        # s after coming into a region
const NEAR := 30.0                         # m: who is after him and this near is an encounter
const OVER_AFTER := 3.0                    # s without anybody after him: it is over
const HURT := 0.35                         # of his health: below this nobody is sent
const REST_SIGHT := 0.4                    # of how far they see, and of how well they hear his steps
const REST_RADIUS := 45.0                  # m: no zone sends anybody nearer while it is quiet
const REST_FEW := 2                        # ... and no more than so many who have not noticed him stay about in the open there; the others wander off, unseen
const FEW := 3                             # the same from then until something is due
const AFTER_SCENE := 20.0
const COMING := 16.0                       # s a group knows where he is without seeing him
const SIDES := 80.0                        # degrees between the two sides a group comes from
const ZONE := &"street"                    # their mark in place of a zone's

## Off in tests that do not ask for it (with PopulationManager.default_auto_spawn).
static var auto_run := true

var now : Now = Now.WAITING
var due := 0.0                # s until something should happen (counted down only while it may)
var rest := 0.0
var _rested := 0.0
var waited := 0.0             # s past due
var last := &""               # what it brought last
var counts := {}              # what -> how often
var _t := 0.0
var _gone := 0.0              # s since anybody was after him
var _since := 0.0             # s since the last happening began
var _scene := 0.0
var _busy_placing := false
var _coming : Array = []      # [Infected, s left]
var _rng := RandomNumberGenerator.new()
var _was := Vector3.INF
var _heading := Vector3.ZERO  # which way he has been going lately (level, 0..1)
var _pop : PopulationManager


func _ready() -> void:
	_rng.randomize()
	due = START


func _exit_tree() -> void:
	_quiet(false)


func _process(delta: float) -> void:
	_t += delta
	if _t < TICK:
		return
	var d := _t
	_t = 0.0
	tick(d)


func player() -> EFTPlayer:
	return get_parent() as EFTPlayer


## Whether it has a say at all in this game and region.
func on() -> bool:
	if !GameMode.is_story() or !is_inside_tree() or !GameTime.running(get_tree()):
		return false
	if _pop == null or !is_instance_valid(_pop) or !_pop.is_inside_tree():
		_pop = PopulationManager.find(get_tree())
	var mm := get_node_or_null(^"/root/MissionManager")
	return auto_run and _pop != null and _pop.auto_spawn and mm != null and bool(mm.get_flag("a1_fever_done", false))


func tick(d: float) -> void:
	if !on():
		_quiet(false)
		return
	var p := player()
	_follow_way(p, d)
	_lead(p, d)
	_since += d
	if after_him(p) > 0:
		if now != Now.MET:
			now = Now.MET
			if _since > 20.0:          # not what it has brought itself: this is the happening
				_since = 0.0
				due = _rng.randf_range(DUE.x, DUE.y) / _pace()
		_gone = 0.0
		_quiet(false)
		return
	if now == Now.MET:
		_gone += d
		if _gone >= OVER_AFTER:
			now = Now.RESTING
			rest = _rng.randf_range(REST.x, REST.y) - OVER_AFTER
			waited = 0.0
		return
	if now == Now.RESTING:
		rest -= d
		_rested += d
		var open := outdoors(p)
		_quiet(open)
		if open:
			_thin(p, REST_FEW)
		if rest <= 0.0:
			now = Now.WAITING
			_quiet(false)
	if held(p):
		return
	due -= d
	if due > 0.0 or now != Now.WAITING or _busy_placing:
		if now == Now.WAITING and _pop.auto_spawn:
			_thin(p, FEW)
		return
	waited += d
	_bring(p)


## How many are after him within NEAR.
func after_him(p: Node3D) -> int:
	var n := 0
	for e in EntityRegistry.get_in_radius(&"infected", p.global_position, NEAR):
		var i := e as Infected
		if i and !i.is_dead and (i.perception.target == p or i.perception.last_known_position.distance_to(p.global_position) < 12.0) and i.current_state() in [&"Chase", &"Attack", &"Stunned"] \
				and !(i.current_state() == &"Chase" and i.has_arrived() and i.global_position.distance_to(p.global_position) > 4.0) and absf(i.global_position.y - p.global_position.y) < 5.0:
			n += 1
	return n


## Whether nothing may be brought now: a talk, a scene, a raid, a menu, a safehouse, a vehicle, a roof over him, or he is badly hurt.
func held(p: EFTPlayer) -> bool:
	if p.get("is_dead") == true or p.has_meta(&"in_vehicle") or bool(p.get("is_showing_ui")) or bool(p.get("is_movement_paused")):
		return true
	_scene -= TICK
	var a := get_tree().get_first_node_in_group(&"small_scenes")
	if !get_tree().get_nodes_in_group(&"story_sequence").is_empty() or DialogueBox.current(get_tree()) != null or (a and a.has_method("big_scene") and a.big_scene()):
		_scene = AFTER_SCENE
	if _scene > 0.0 or _pop.hushed or SafeZone.player_is_safe(p) or _raid(p):
		return true
	var h = p.get_attribute("health")
	if h and h.value_current < h.value_max * HURT:
		return true
	return !outdoors(p)


## Infected the story has sent itself are after somebody about here (they belong to no zone): it is its scene.
func _raid(p: Node3D) -> bool:
	for i in _pop.managed:
		if is_instance_valid(i) and i.is_inside_tree() and !i.is_dead and StringName(i.get_meta(&"spawn_zone", &"")) == &"" \
				and i.perception.state != Perception.Alert.CALM and i.global_position.distance_to(p.global_position) < 80.0:
			return true
	return false


## The open sky over him or within a few steps (an arcade's pavement is a street too).
func outdoors(p: Node3D) -> bool:
	var space := p.get_world_3d().direct_space_state
	var head := p.global_position + Vector3(0, 0.8, 0)
	for off : Vector3 in [Vector3.ZERO, Vector3(6, 0, 0), Vector3(-6, 0, 0), Vector3(0, 0, 6), Vector3(0, 0, -6)]:
		var at := head + off
		if off != Vector3.ZERO and !space.intersect_ray(PhysicsRayQueryParameters3D.create(head, at, 1, [(p as CollisionObject3D).get_rid()])).is_empty():
			continue
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(at, at + Vector3(0, 60, 0), 1, [(p as CollisionObject3D).get_rid()])).is_empty():
			return true
	return false


## More often and more of them where it is hard, less where it is easy.
func _pace() -> float:
	var acc := get_node_or_null(^"/root/Accessibility")
	return clampf(acc.infected_factor() if acc else 1.0, 0.6, 1.3)


func _quiet(yes: bool) -> void:
	if _pop and is_instance_valid(_pop):
		_pop.keep_off = REST_RADIUS if yes else 0.0
	Perception.at_rest = REST_SIGHT if yes else 1.0


## One of those too many goes, the nearest first (they are who he would run into next). Not who is in a building, and nobody he can see.
func _thin(p: Node3D, few: int) -> void:
	var space := p.get_world_3d().direct_space_state
	var about := _pop.managed.filter(func(i): return _calm(i) and i.global_position.distance_to(p.global_position) < REST_RADIUS \
		and space.intersect_ray(PhysicsRayQueryParameters3D.create(i.global_position + Vector3(0, 1.9, 0), i.global_position + Vector3(0, 40, 0), 1)).is_empty())
	if about.size() <= few:
		return
	about.sort_custom(func(a, b): return a.global_position.distance_to(p.global_position) < b.global_position.distance_to(p.global_position))
	for i in about:
		if i.global_position.distance_to(p.global_position) > 9.0 and !_pop._seen(i.global_position + Vector3(0, 1.2, 0)):
			_pop.send_away(i)
			return
	# All of them in his sight: the nearest shuffles off, its back to him, out of the way he is going.
	for i in about:
		if absf(_rested - float(i.get_meta(&"sent_off", -100.0))) > 12.0:
			i.set_meta(&"sent_off", _rested)
			var way := Vector3(i.global_position.x - p.global_position.x, 0, i.global_position.z - p.global_position.z).normalized()
			var side := _heading.cross(Vector3.UP)
			way = (way + side * (1.0 if way.dot(side) >= 0.0 else -1.0)).normalized()
			i._go(&"Investigate", {"point": NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, i.global_position + way * 16.0)})
			return


## Somebody of a zone's (or of its own) who has not noticed anything.
func _calm(i) -> bool:
	return is_instance_valid(i) and i.is_inside_tree() and !(i.get_parent() is ObjectPool) and !i.is_dead and i.perception.state == Perception.Alert.CALM \
		and !i.has_meta(&"horde") and StringName(i.get_meta(&"spawn_zone", &"")) != &""


func _follow_way(p: Node3D, d: float) -> void:
	if _was != Vector3.INF:
		var step := p.global_position - _was
		step.y = 0.0
		if step.length() < 12.0 * d:      # (not a journey)
			_heading = _heading.lerp(step / maxf(d, 0.01) / 3.0, clampf(d * 0.4, 0.0, 1.0)).limit_length(1.0)
	_was = p.global_position


## Who comes for him goes on knowing where he is for a while; then they have only their eyes and ears.
func _lead(p: Node3D, d: float) -> void:
	for k in range(_coming.size() - 1, -1, -1):
		var i = _coming[k][0]
		_coming[k][1] -= d
		if !is_instance_valid(i) or i.is_dead or !i.is_inside_tree() or _coming[k][1] <= 0.0 or i.perception.can_see_target:
			_coming.remove_at(k)
			continue
		i.perception.knows(p.global_position)


#region What it brings
func _bring(p: EFTPlayer) -> void:
	_busy_placing = true
	var kind := _choose()
	var n : int = await call("_" + String(kind), p)
	_busy_placing = false
	if !is_inside_tree():
		return
	if n == 0:
		if waited > NO_MORE_THAN - DUE.y and kind != &"group":
			last = kind
		due = 3.0                 # no good place here: again in a moment
		return
	last = kind
	counts[kind] = int(counts.get(kind, 0)) + 1
	waited = 0.0
	_since = 0.0
	due = _rng.randf_range(DUE.x, DUE.y) / _pace()
	happened.emit(kind, n)


func _choose() -> StringName:
	var r := _rng.randf()
	var k := &"group" if r < 0.55 else &"lurker" if r < 0.78 else &"noise"
	return &"group" if k == last and k != &"group" else k


## How many a group is: fewer in Act 1, up to four from Act 3 on.
func _how_many() -> int:
	var mm := get_node(^"/root/MissionManager")
	var least := 2
	var most := 2
	if bool(mm.get_flag("a2_done", false)):
		most = 4
	elif bool(mm.get_flag("a1_done", false)):
		most = 3
	return clampi(roundi(_rng.randi_range(least, most) * _pace()), 1, 4)


func _group(p: EFTPlayer) -> int:
	var n := _room_for(_how_many(), p)
	var first := await _place(p, 20.0, 46.0, _heading, 110.0)
	if first == Vector3.INF and _heading.length() > 0.15:      # a wide empty road, all of it in sight: from behind him
		first = await _place(p, 28.0, 52.0, -_heading, 80.0)
	if n == 0 or first == Vector3.INF:
		return 0
	var from := first - p.global_position
	var second := Vector3.INF
	if n > 1:
		second = await _place(p, 20.0, 46.0, Vector3(-from.x, 0, -from.z).normalized(), 180.0 - SIDES)
	if !is_inside_tree() or !is_instance_valid(p) or held(p):
		return 0
	var who : Array[Infected] = []
	for k in n:
		var at := first if second == Vector3.INF or k % 2 == 0 else second
		var i := _send(_beside(at, who))
		if i:
			who.append(i)
	for i in who:
		i.perception.knows(p.global_position)
		_coming.append([i, COMING])
	if !who.is_empty():
		who[0].voice.say(&"scream", true)
	return who.size()


func _lurker(p: EFTPlayer) -> int:
	if _room_for(1, p) == 0:
		return 0
	var at := await _place(p, 15.0, 32.0, _heading, 65.0, true)
	if at == Vector3.INF or !is_inside_tree() or held(p):
		return 0
	var i := _send(at)
	if i == null:
		return 0
	i.home_position = at
	return 1


const THINGS := ["res://assets/open/sounds/handling/metalpot1.ogg", "res://assets/open/sounds/handling/metalpot2.ogg", "res://assets/open/sounds/handling/metalpot3.ogg",
	"res://assets/Audio/Story/glass_break.ogg"]

func _noise(p: EFTPlayer) -> int:
	var n := _room_for(1 if _how_many() < 3 else 2, p)
	if n == 0:
		return 0
	var at := await _place(p, 14.0, 30.0, _heading, 120.0, true)
	if at == Vector3.INF or !is_inside_tree() or held(p):
		return 0
	var who : Array[Infected] = []
	for k in n:
		var i := _send(_beside(at, who))
		if i:
			who.append(i)
	if who.is_empty():
		return 0
	var s := AudioStreamPlayer3D.new()
	s.stream = load(THINGS[_rng.randi() % THINGS.size()])
	s.bus = &"World"
	s.unit_size = 9.0
	s.max_distance = 60.0
	get_tree().current_scene.add_child(s)
	s.global_position = at + Vector3(0, 0.3, 0)
	Ear.heard(s, 0.0)
	s.finished.connect(s.queue_free)
	s.play()
	# They come shuffling out to see, not to where he is but half the way.
	for i in who:
		i._go(&"Investigate", {"point": at.lerp(p.global_position, 0.5)})
	return who.size()


## [param at], or a step or two beside it if one of [param who] stands there already: also out of his sight. INF: nowhere.
func _beside(at: Vector3, who: Array[Infected]) -> Vector3:
	var map := player().get_world_3d().navigation_map
	for k in 17:
		var q := at if k == 0 else NavigationServer3D.map_get_closest_point(map, at + Vector3(1.1 if k < 9 else 2.2, 0, 0).rotated(Vector3.UP, TAU * k / 8.0))
		if who.any(func(i): return Vector2(i.global_position.x - q.x, i.global_position.z - q.z).length() < 0.95) or q.distance_to(at) > 3.0:
			continue
		if !_pop._seen(q + Vector3(0, 1.3, 0)) and !_pop._seen(q + Vector3(0, 0.3, 0)):
			return q
	return Vector3.INF


func _send(at: Vector3) -> Infected:
	if at == Vector3.INF:
		return null
	var i := _pop.spawn_at(at, ZONE)
	if i == null:
		return null
	var mm := get_node(^"/root/MissionManager")
	if bool(mm.get_flag("a1_done", false)) and _rng.randf() < 0.18:
		i.settings = load("res://game/characters/infected/variants/runner.tres")
		i.apply_settings()
	return i


## Room in the population's budget for [param n]: who is far off, calm and out of sight goes, as if he had walked on.
func _room_for(n: int, p: Node3D) -> int:
	var free := _pop.global_budget - _pop.alive_total
	if free < n:
		var far := _pop.managed.filter(func(i): return _calm(i) and i.global_position.distance_to(p.global_position) > 35.0 and !_pop._seen(i.global_position + Vector3(0, 1.2, 0)))
		far.sort_custom(func(a, b): return a.global_position.distance_to(p.global_position) > b.global_position.distance_to(p.global_position))
		for i in far.slice(0, n - free):
			_pop.send_away(i)
		free = _pop.global_budget - _pop.alive_total
	return clampi(free, 0, n)


## A place to come from: [param near] to [param far] metres off, within [param arc] degrees either side of [param dir] (any way if he stands still), out of his
## sight, under the sky or an arcade, and with a way to him not much longer than it looks. [param wall]: with something at its back. INF if none was found.
func _place(p: EFTPlayer, near: float, far: float, dir: Vector3, arc: float, wall := false) -> Vector3:
	var map := p.get_world_3d().navigation_map
	var space := p.get_world_3d().direct_space_state
	var base := atan2(dir.x, dir.z) if dir.length() > 0.15 else _rng.randf_range(-PI, PI)
	if dir.length() <= 0.15:
		arc = 180.0
	for k in 40:
		if k % 4 == 3:
			await get_tree().physics_frame
			if !is_inside_tree() or !is_instance_valid(p) or !p.is_inside_tree():
				return Vector3.INF
		var me := p.global_position
		var a := base + deg_to_rad(_rng.randf_range(-arc, arc))
		var at := me + Vector3(sin(a), 0, cos(a)) * _rng.randf_range(near, far)
		var on := NavigationServer3D.map_get_closest_point(map, at)
		if Vector2(on.x - at.x, on.z - at.z).length() > 3.0 or absf(on.y - me.y) > 2.5 or Vector2(on.x - me.x, on.z - me.z).length() < near * 0.85:
			continue
		if SafeZone.is_safe(get_tree(), on) or _pop._seen(on + Vector3(0, 1.3, 0)) or _pop._seen(on + Vector3(0, 0.3, 0)) or _pop._crowded(on):
			continue
		# In the open behind his back he would see them stand there when he turns round: farther off.
		var open := space.intersect_ray(PhysicsRayQueryParameters3D.create(me + Vector3(0, 0.6, 0), on + Vector3(0, 1.3, 0), 1, [p.get_rid()])).is_empty()
		if open and on.distance_to(me) < minf(far * 0.75, 30.0):
			continue
		if wall and !_at_a_wall(space, on):
			continue
		if _far_to(map, on, me) > on.distance_to(me) * 1.7 + 6.0:
			continue
		return on
	return Vector3.INF


func _at_a_wall(space: PhysicsDirectSpaceState3D, on: Vector3) -> bool:
	for k in 8:
		var to := Vector3(1.6, 0, 0).rotated(Vector3.UP, TAU * k / 8.0)
		if !space.intersect_ray(PhysicsRayQueryParameters3D.create(on + Vector3(0, 1.0, 0), on + Vector3(0, 1.0, 0) + to, 1)).is_empty():
			return true
	return false


## How long the way is on foot (INF: there is none).
func _far_to(map: RID, from: Vector3, to: Vector3) -> float:
	var over : PackedVector3Array = AIAgent.way_over.call(from, to) if AIAgent.way_over.is_valid() else PackedVector3Array()
	if !over.is_empty():
		return _leg(map, from, over[0]) + 1.0 + _leg(map, over[1], to)
	return _leg(map, from, to)


static func _leg(map: RID, from: Vector3, to: Vector3) -> float:
	var w := NavigationServer3D.map_get_path(map, from, to, true)
	if w.is_empty() or Vector2(w[-1].x - to.x, w[-1].z - to.z).length() > 2.5:
		return INF
	var l := 0.0
	for k in range(1, w.size()):
		l += w[k].distance_to(w[k - 1])
	return l
#endregion
