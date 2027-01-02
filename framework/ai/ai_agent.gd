@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name AIAgent
extends CharacterBody3D
## Reusable navigation-driven character body for any AI entity (people, animals, vehicles on foot…).
##
## Movement only: path-follows a [NavigationAgent3D] child, applies gravity, turns toward its motion and
## registers itself with [code]EntityRegistry[/code]. Behaviour lives in [State]s of a [StateMachine]
## child (see framework/ai/states) or in your own scripts calling [method move_to] / [method stop].

signal destination_reached()
signal navigation_failed()

@export var settings : AIBehaviourSettings
## Categories this agent registers under in EntityRegistry.
@export var registry_categories : Array[StringName] = [&"ai"]
## Visual/model root rotated to face movement. Defaults to rotating the body itself.
@export var facing_node : Node3D
## Highest ledge (curb, stair step, ramp edge) the agent steps up onto while walking. Keep it equal to
## the navigation mesh's agent_max_climb (NavigationAutoBaker default 0.4 m) so every baked path is
## physically walkable. 0 disables stepping.
@export var max_step_height : float = 0.4
## How far onto a ledge the body is moved when stepping (about half the capsule radius).
const STEP_PROBE_DISTANCE := 0.2

@onready var nav_agent : NavigationAgent3D = $NavigationAgent3D

var home_position : Vector3
var is_moving : bool = false
var current_speed : float = 0.0
var _desired_speed : float = 0.0
var _gravity : float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _has_target : bool = false
## WP-155 (KI-022): the avoidance priority set for this agent; a stopped agent takes the top priority (1.0), so
## those moving (at most 0.99) steer fully round it instead of expecting it to step aside half the way.
var _base_priority := 1.0
const MOVING_PRIORITY_MAX := 0.99


func _ready() -> void:
	if settings == null:
		settings = AIBehaviourSettings.new()
	home_position = global_position
	# Navmesh polygons sit up to ~cell_height*2 above the body origin, so path points are compared in 3D
	# with that vertical gap included. Godot's defaults (1 m) avoid stalling on the first path point.
	nav_agent.path_desired_distance = maxf(nav_agent.path_desired_distance, 1.0)
	nav_agent.target_desired_distance = settings.arrive_distance + 0.5
	nav_agent.navigation_finished.connect(_on_navigation_finished)
	if nav_agent.avoidance_enabled:
		nav_agent.velocity_computed.connect(_on_velocity_computed)
	_base_priority = nav_agent.avoidance_priority
	_set_priority()
	EntityRegistry.register(self, registry_categories)


## Walks (or runs) to [param target_position] on the navigation mesh.
func move_to(target_position: Vector3, run: bool = false) -> void:
	_desired_speed = settings.run_speed if run else settings.walk_speed
	_beyond = target_position
	if !_stepping:
		_plan()
	if !_has_target:
		_reset_headway()
	_has_target = true
	is_moving = true
	_set_priority()


func stop() -> void:
	_has_target = false
	if _stepping:
		_stepping = false
		_round.clear()
	is_moving = false
	_desired_speed = 0.0
	_set_priority()


## Whether others steer round this agent (0249). The dead go on lying there, but nobody walks round them: they kept their
## place with the avoidance server, at the top priority of one standing still, and held others up.
func set_in_the_way(on: bool) -> void:
	nav_agent.avoidance_enabled = on and nav_agent.velocity_computed.is_connected(_on_velocity_computed)


## The avoidance priority for now: the top one standing still, below it on the move (WP-155).
func _set_priority() -> void:
	nav_agent.avoidance_priority = minf(_base_priority, MOVING_PRIORITY_MAX) if _has_target else 1.0


## Sets the agent's own avoidance priority (variants: brutes push through); kept below the top while moving.
func set_base_priority(p: float) -> void:
	_base_priority = p
	_set_priority()


func has_arrived() -> bool:
	return !_has_target


## A reachable random point within [param radius] of [param center] (falls back to center).
func get_random_reachable_point(center: Vector3, radius: float) -> Vector3:
	var map := get_world_3d().navigation_map
	var angle := randf() * TAU
	var r := sqrt(randf()) * radius
	var candidate := center + Vector3(cos(angle) * r, 0.0, sin(angle) * r)
	var p := NavigationServer3D.map_get_closest_point(map, candidate)
	return p if p != Vector3.ZERO or candidate.is_zero_approx() else center


## True once the navigation map has been synchronised and has geometry.
func is_navigation_ready() -> bool:
	var map := get_world_3d().navigation_map
	# A map with baked polygons has an owner region for the closest point.
	return NavigationServer3D.map_get_closest_point_owner(map, global_position).is_valid()


#region From one ground to another (WP-250)
## A world's walkable ground may come in pieces that are not joined on the navigation map (a city's streets and the sites along them, each baked by itself).
## Who knows where they meet sets this: func(from: Vector3, to: Vector3) -> PackedVector3Array, empty if both are on one ground, else the place where the
## way over begins and the one where it ends. An agent walks to the first, straight on to the second, and plans on from there.
static var way_over := Callable()
var _over := PackedVector3Array()
var _beyond := Vector3.ZERO       # where it wants to be in the end
var _stepping := false            # on its way over


func _plan() -> void:
	_over = way_over.call(global_position, _beyond) if way_over.is_valid() else PackedVector3Array()
	nav_agent.target_position = _beyond if _over.is_empty() else _over[0]


## Where the path ends short of where it wants to be (the ground is baked in pieces here and there that do not touch: it stood there for good, in full
## sight of whom it chased, KI-131): straight on, if nothing stands between, there is ground all the way and it is not far. For a second; then it plans anew.
const STRAIGHT := 12.0
var straight_on := 0              # how often (tests)
var _straight := false            # the step it is making is one of these

func _straight_on() -> bool:
	var to := Vector3(_beyond.x - global_position.x, 0.0, _beyond.z - global_position.z)
	var far := to.length()
	if far < nav_agent.target_desired_distance + 0.4 or far > STRAIGHT or absf(_beyond.y - global_position.y) > 1.8:
		return false
	var side := to.cross(Vector3.UP) / far
	for s in [0.0, 0.6, -0.6, 1.2, -1.2]:      # (past a post: a step aside first)
		var from : Vector3 = global_position + side * s
		if (s == 0.0 or _free(global_position, from)) and _free(from, _beyond, 0.8):
			_stepping = true
			_straight = true
			straight_on += 1
			_round.assign([Vector2(from.x, from.z), Vector2(_beyond.x, _beyond.z)])
			_round_t = 1.0 + absf(s)
			return true
	return false


func _off_the_ground() -> bool:
	var on := NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, global_position)
	return Vector2(on.x - global_position.x, on.z - global_position.z).length() > 0.4


## Whether a body can walk straight from [param a] to [param b] (but for the last [param short] metres): nothing in the way, and ground all along.
func _free(a: Vector3, b: Vector3, short: float = 0.0) -> bool:
	var to := Vector3(b.x - a.x, 0.0, b.z - a.z)
	var far := to.length()
	if far < 0.05:
		return true
	var dir := to / far
	var space := get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var body := CapsuleShape3D.new()
	body.radius = 0.3
	body.height = 1.1
	q.shape = body
	q.collision_mask = 1
	q.exclude = [get_rid()]
	q.transform = Transform3D(Basis(), Vector3(a.x, global_position.y + 1.05, a.z))
	q.motion = dir * maxf(far - short, 0.0)
	if space.cast_motion(q)[0] < 1.0:
		return false
	var y := global_position.y
	for k in range(1, int(far) + 1):
		var at := a + dir * k
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(at.x, y + 0.9, at.z), Vector3(at.x, y - 0.5, at.z), 1, [get_rid()]))
		if hit.is_empty() or absf(hit.position.y - y) > max_step_height + 0.05:
			return false
		y = hit.position.y
	return true


## At the seam: straight over it (the navigation is not asked meanwhile: a way from one ground to the other is searched for through all of it, and there is none).
## False: there is none on the way.
func _step_over() -> bool:
	if _over.is_empty():
		return false
	var a := Vector2(_over[0].x, _over[0].z)
	var b := Vector2(_over[1].x, _over[1].z)
	b += (b - a).normalized() * 0.5      # well on to the other side: on the line itself either ground is as near
	_over = PackedVector3Array()
	_stepping = true
	_straight = false
	_round.assign([a, b])      # (from the very place: a metre beside it something may stand in the way)
	_round_t = (a.distance_to(Vector2(global_position.x, global_position.z)) + a.distance_to(b)) / maxf(_desired_speed, 0.1) * 1.5 + 1.0
	return true
#endregion


#region Held up (WP-196, D-268)
## An agent nudged off its line by others, or cutting a corner (waypoints count as reached a metre away), could end up
## walking flat into a wall towards a waypoint behind it, for good. Making no headway for HELD_CHECK seconds it plans
## anew and takes its waypoints closely for a while; still held, it goes along what blocks it for a moment.
const HELD_CHECK := 0.8
const HELD_HEADWAY := 0.35        # of the way its speed should have brought it (0250: 0.25 let one slide along a wall at a crawl)
const CLOSE_WAYPOINT := 0.62      # (3D: the mesh lies about 0.5 m above the body's origin)
const CLOSE_FOR := 3.0
const ALONG_FOR := 0.6
const ALONG_PACE := 1.4           # m/s: who walks slower goes on for longer, so that each turn is as many metres (KI-098: a slow walker swung to and fro before a 4 m wall for good, 20 cm short of its end)
const PATIENCE := 25.0            # s held up and no further than SPOT from one place: it gives up, as if it had arrived (a shut gate its path runs through: it
const SPOT := 1.8                 # pushed against it for good, KI-132). Who feels its way along a long wall gets further than that.
var times_held := 0               # since it last made headway
var gave_up := 0                  # how often (tests)
var _spot := Vector3.ZERO
var _spot_t := 0.0
var _headway := 0
var _held_left := 0.0
var _held_t := 0.0
var _held_from := Vector3.ZERO
var _close_t := 0.0
var _along_t := 0.0
var _along := Vector3.ZERO
var _waypoint := 1.0


func _watch_headway(delta: float) -> void:
	if _close_t > 0.0:
		_close_t -= delta
		if _close_t <= 0.0:
			nav_agent.path_desired_distance = _waypoint
	_along_t -= delta
	_held_t += delta
	if _held_t < HELD_CHECK:
		return
	var way := Vector2(global_position.x - _held_from.x, global_position.z - _held_from.z).length()
	_held_from = global_position
	var due := _desired_speed * _held_t * HELD_HEADWAY
	_spot_t += _held_t
	if times_held == 0 or Vector2(global_position.x - _spot.x, global_position.z - _spot.z).length() > SPOT:
		_spot = global_position
		_spot_t = 0.0
	_held_t = 0.0
	if _spot_t > PATIENCE and !_means_to_stay():
		_give_up()
		return
	var left := global_position.distance_to(nav_agent.target_position)
	if way >= due:
		# Really on its way again: nearer its goal than where it was held, or a good while without a stop. (Steps
		# aside, and sliding back along the same wall, are headway too.)
		_headway += 1
		if left < _held_left - 1.0 or _headway > 9:
			times_held = 0
		return
	_headway = 0
	if _means_to_stay():
		_held_from = global_position
		return
	if times_held == 0:
		_held_left = left
	times_held += 1
	if _go_round():
		return
	if _close_t <= 0.0:
		_waypoint = nav_agent.path_desired_distance
	nav_agent.path_desired_distance = minf(_waypoint, CLOSE_WAYPOINT)
	_close_t = CLOSE_FOR
	nav_agent.target_position = nav_agent.target_position   # a fresh path from here
	# Pushed off the mesh, behind a corner: back on to it first (a path starts there, and its first point, so near,
	# counts as reached at once).
	var on := NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, global_position)
	var off := Vector3(on.x - global_position.x, 0.0, on.z - global_position.z)
	var corner := _corner_by()
	if times_held % 3 != 0 and corner != Vector3.ZERO and off.length() < 0.4:
		# Beside a corner so near that it counts as reached: to the corner itself and a little past it (0250), or the
		# next waypoint, behind the wall, pulls it flat into that wall.
		_along = corner.normalized()
		_along_t = clampf((corner.length() + 0.25) / maxf(_desired_speed, 0.1), 0.2, 2.0)
	elif times_held % 3 != 0 and off.length() > 0.06 and off.length() < 3.0:
		_along = off.normalized()
		_along_t = clampf((off.length() + 0.15) / maxf(_desired_speed, 0.1), 0.2, 2.0)
	elif times_held > 1:
		# Along the wall, one way, then the other, further each time.
		var n := get_wall_normal() if is_on_wall() else Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
		n.y = 0.0
		if n.length_squared() > 0.01:
			_along = n.normalized().cross(Vector3.UP) * (1.0 if times_held % 2 == 0 else -1.0) + n.normalized() * 0.3
			_along_t = minf(ALONG_FOR * (times_held - 1), 4.0) * clampf(ALONG_PACE / maxf(_desired_speed, 0.1), 1.0, 3.0)


func _give_up() -> void:
	gave_up += 1
	_spot_t = 0.0
	times_held = 0
	_along_t = 0.0
	_has_target = false
	is_moving = false
	_set_priority()
	destination_reached.emit()


## From here to the next corner of the way, if it is so near that the path counts it as reached (else zero).
func _corner_by() -> Vector3:
	var way := NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, nav_agent.target_position, true, nav_agent.navigation_layers)
	for i in range(1, way.size() - 1):
		var on := Vector2(way[i].x - way[0].x, way[i].z - way[0].z).length()
		if on > 0.1:
			var to := Vector3(way[i].x - global_position.x, 0.0, way[i].z - global_position.z)
			if to.length() >= 1.0 or to.length() <= 0.05:
				return Vector3.ZERO
			# Only a corner he can walk to: a way through a shut door goes on behind it, and there he has to break it down.
			var from := global_position + Vector3(0.0, 0.9, 0.0)
			var q := PhysicsRayQueryParameters3D.create(from, from + to, 1, [get_rid()])
			return to if get_world_3d().direct_space_state.intersect_ray(q).is_empty() else Vector3.ZERO
	return Vector3.ZERO


## Whether what holds this agent up is where it means to be (an infected at a door it will break down, 0251). Then it is left there.
func _means_to_stay() -> bool:
	return false


func _reset_headway() -> void:
	_held_t = 0.0
	_held_from = global_position
	times_held = 0
	_spot_t = 0.0
	_along_t = 0.0
	_round.clear()
	_stepping = false
#endregion


#region Round a loose body (0249)
## The walking mesh knows only what stands fixed. A car somebody can drive is a loose body: agents walked flat into its
## side and stayed there. Held up against one, an agent goes round it by its corners, the shorter way that is clear.
const ROUND_CLEARANCE := 0.75     # from the body's sides to the line walked
const ROUND_NEAR := 0.3
const ROUND_MIN_SIZE := 1.2       # smaller loose things (a crate, a trolley) are gone along as before
var _round : Array[Vector2] = []  # the corners still to walk to (world x, z)
var _round_t := 0.0


## Plans a way round the loose body this agent is pressed against. False: there is none, or no clear way.
func _go_round() -> bool:
	var body : RigidBody3D = null
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if absf(c.get_normal().y) < 0.5 and c.get_collider() is RigidBody3D:
			body = c.get_collider()
	if body == null or body.linear_velocity.length() > 0.5:
		return false
	# Its outline from above: the box round its colliders, turned as it stands.
	var turn := Transform2D(-body.global_rotation.y, Vector2(body.global_position.x, body.global_position.z))
	var box := Rect2()
	for o in body.get_shape_owners():
		if body.is_shape_owner_disabled(o):
			continue
		for k in body.shape_owner_get_shape_count(o):
			var at := body.shape_owner_get_transform(o)
			var bounds := at * body.shape_owner_get_shape(o, k).get_debug_mesh().get_aabb()
			var r := Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z)
			box = r if box.size == Vector2.ZERO else box.merge(r)
	if maxf(box.size.x, box.size.y) < ROUND_MIN_SIZE:
		return false
	var walk := box.grow(ROUND_CLEARANCE)
	var inv := turn.affine_inverse()
	var here := inv * Vector2(global_position.x, global_position.z)
	var goal := inv * Vector2(nav_agent.target_position.x, nav_agent.target_position.z)
	if walk.has_point(goal):
		return false   # what it wants is in the car, or against it
	var corners : Array[Vector2] = [walk.position, Vector2(walk.end.x, walk.position.y), walk.end, Vector2(walk.position.x, walk.end.y)]
	# The side it stands at, by its nearest edge: the first corner either way is an end of that edge.
	var side := 0
	var near := INF
	for k in 4:
		var d := here.distance_to(Geometry2D.get_closest_point_to_segment(here, corners[k], corners[(k + 1) % 4]))
		if d < near:
			near = d
			side = k
	var best : Array[Vector2] = []
	var best_length := INF
	for way : int in [1, -1]:
		var route : Array[Vector2] = []
		var k := (side + 1) % 4 if way == 1 else side
		var length := 0.0
		var from := here
		for step in 4:
			route.append(corners[k])
			length += from.distance_to(corners[k])
			from = corners[k]
			if !_crosses(box.grow(ROUND_CLEARANCE * 0.6), from, goal):
				break
			k = posmod(k + way, 4)
		length += from.distance_to(goal)
		if length < best_length and _clear(route, turn, body):
			best = route
			best_length = length
	if best.is_empty():
		return false
	_round.assign(best.map(func(c: Vector2) -> Vector2: return turn * c))
	_round_t = best_length / maxf(_desired_speed, 0.1) * 1.5 + 1.0
	return true


func _crosses(r: Rect2, a: Vector2, b: Vector2) -> bool:
	if r.has_point(a) or r.has_point(b):
		return true
	return Geometry2D.segment_intersects_segment(a, b, r.position, r.end) != null \
			or Geometry2D.segment_intersects_segment(a, b, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y)) != null


## Whether nothing fixed stands in the way from corner to corner (a car parked against a wall).
func _clear(route: Array[Vector2], turn: Transform2D, body: RigidBody3D) -> bool:
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3(0.0, 0.9, 0.0)
	for c in route:
		var w := turn * c
		var to := Vector3(w.x, from.y, w.y)
		var q := PhysicsRayQueryParameters3D.create(from, to, 1, [get_rid(), body.get_rid()])
		if !space.intersect_ray(q).is_empty():
			return false
		from = to
	return true


## Which way to walk on the way round (zero: it is round, or gave up).
func _round_way(delta: float) -> Vector3:
	_round_t -= delta
	if _round_t <= 0.0:
		_round.clear()
	while !_round.is_empty():
		var to := _round[0] - Vector2(global_position.x, global_position.z)
		if to.length() > ROUND_NEAR:
			return Vector3(to.x, 0.0, to.y).normalized()
		_round.remove_at(0)
	if _stepping:
		if _straight and _off_the_ground() and _straight_on():
			return _round_way(0.0)           # half-way over: its own side would be the nearest, and it would turn back
		_stepping = false
		_plan()
	else:
		nav_agent.target_position = nav_agent.target_position   # round it: a fresh path from here
	return Vector3.ZERO
#endregion


func _physics_process(delta: float) -> void:
	var horizontal := Vector3.ZERO
	if _has_target:
		if _stepping:
			horizontal = _round_way(delta) * _desired_speed
		elif nav_agent.is_navigation_finished():
			_on_navigation_finished()
		else:
			var next := nav_agent.get_next_path_position()
			var to_next := next - global_position
			to_next.y = 0.0
			if to_next.length() > 0.01:
				horizontal = to_next.normalized() * _desired_speed
			if _has_target:
				_watch_headway(delta)
				var way := _round_way(delta) if !_round.is_empty() else Vector3.ZERO
				if way != Vector3.ZERO:
					horizontal = way * _desired_speed
				elif _along_t > 0.0:
					horizontal = _along.normalized() * _desired_speed

	var target_velocity := horizontal
	var accel := settings.acceleration * delta
	var flat := Vector3(velocity.x, 0, velocity.z).move_toward(target_velocity, accel * maxf(_desired_speed, 1.0))
	if nav_agent.avoidance_enabled and _has_target and !_stepping:      # (once at its goal a NavigationAgent3D answers no more: who steps over a seam moves itself)
		nav_agent.velocity = flat
	else:
		# WP-155 (KI-022): a stopped agent still tells the avoidance server how it moves (slowing, then 0).
		# It used to stop feeding it, and the server kept its last walking velocity: others steered as if it
		# walked on, and ran into it. Its velocity_computed is ignored while it has no target (it moves here).
		if nav_agent.avoidance_enabled:
			nav_agent.velocity = flat
		_apply_motion(flat, delta)


func _on_velocity_computed(safe_velocity: Vector3) -> void:
	# The avoidance result arrives after the request; if the agent stopped in between (arrived, attack
	# range, stunned), the stale velocity must not move it (stop() wins). _physics_process then moves it.
	if !_has_target or _stepping:
		return
	_apply_motion(Vector3(safe_velocity.x, 0, safe_velocity.z), get_physics_process_delta_time())


## WP-174 (KI-035): an agent standing still on fixed ground skips move_and_slide (nothing would move it), but
## checks the floor again at least every REST_CHECK_FRAMES frames. Not on anything that moves (a lift).
const REST_CHECK_FRAMES := 20
static var rest_skip := true   # off only to measure the saving (tools/qa/perf/horde_profile.gd)
var _rest_frames := 0
var _on_fixed_floor := false


## Whether the floor found by the last move_and_slide is fixed (a StaticBody3D, not an AnimatableBody3D).
func _check_fixed_floor() -> void:
	_on_fixed_floor = false
	if !is_on_floor() or get_platform_velocity().length_squared() > 1e-6:
		return
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if c.get_normal().dot(up_direction) > 0.7:
			var o := c.get_collider()
			_on_fixed_floor = o is StaticBody3D and !(o is AnimatableBody3D)
			return


func _apply_motion(flat: Vector3, delta: float) -> void:
	velocity.x = flat.x
	velocity.z = flat.z
	if rest_skip and flat.length_squared() < 1e-6 and _on_fixed_floor and is_on_floor() and _rest_frames < REST_CHECK_FRAMES:
		_rest_frames += 1
		velocity.y = 0.0
		current_speed = 0.0
		_face_motion(delta)
		return
	_rest_frames = 0
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= _gravity * delta
	_step_up(flat * delta)
	move_and_slide()
	_check_fixed_floor()
	current_speed = Vector2(velocity.x, velocity.z).length()
	_face_motion(delta)


## Climbs a ledge up to [member max_step_height] that blocks [param motion] (one frame of horizontal
## movement): a capsule body alone stops at edges above ~a third of its radius, while the navmesh plans
## paths over anything up to agent_max_climb. The body is lifted, moved onto the ledge (towards the
## ledge as well as along the motion, so shallow approach angles work) and lowered onto its top; the
## step is undone unless it lands on walkable floor higher than before.
func _step_up(motion: Vector3) -> void:
	if max_step_height <= 0.0 or motion.length_squared() < 1e-8 or !is_on_floor():
		return
	var hit := KinematicCollision3D.new()
	if !test_move(global_transform, motion, hit):
		return
	var n := hit.get_normal()
	if n.dot(Vector3.UP) > cos(floor_max_angle):
		return # a walkable slope: move_and_slide handles it
	var into := -Vector3(n.x, 0, n.z)
	if into.length_squared() < 1e-6:
		return
	var dir := (motion.normalized() + into.normalized()).normalized()
	var ahead := dir * maxf(motion.length(), STEP_PROBE_DISTANCE)
	var up := Vector3.UP * max_step_height
	if test_move(global_transform, up):
		return # no headroom
	if test_move(global_transform.translated(up), ahead):
		return # still blocked when lifted: a real wall
	var start := global_position
	global_position += up + ahead
	var land := move_and_collide(Vector3.DOWN * (max_step_height + 0.05))
	if land == null or land.get_normal().dot(Vector3.UP) < cos(floor_max_angle) or global_position.y < start.y + 0.02:
		global_position = start # nothing walkable to stand on, or no height gained: undo


func _face_motion(delta: float) -> void:
	var flat := Vector3(velocity.x, 0, velocity.z)
	if flat.length() < 0.1:
		return
	var node : Node3D = facing_node if facing_node else self
	var target_yaw := atan2(-flat.x, -flat.z)
	node.rotation.y = rotate_toward(node.rotation.y, target_yaw, deg_to_rad(settings.turn_speed_deg) * delta)


func _on_navigation_finished() -> void:
	if !_has_target or _stepping or _step_over() or _straight_on():
		return
	_has_target = false
	is_moving = false
	_set_priority()
	destination_reached.emit()
