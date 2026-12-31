extends Node
class_name EFTVault
## WP-008 (D-183): vaulting over waist-high obstacles and climbing onto chest-high ledges, on the jump key.
## Each physics frame before the player's own (priority -1), a jump press on the floor looks ahead:
## - a ray at knee height (KNEE) finds a face within REACH ahead along the body's facing;
## - a ray down just past it finds the top: its height above the feet decides: VAULT_MIN..VAULT_MAX is a vault,
##   up to CLIMB_MAX a climb (more, or less: an ordinary jump);
## - a vault lands past the obstacle when its top is no deeper than VAULT_DEPTH and there is floor beyond it no
##   higher than the top (a deeper top, a table or a wall's broad cap, is climbed onto instead);
## - the body's box must fit at the landing and along the way (lifted over the top, then across), with room above
##   the head at the start: otherwise nothing happens and the jump goes ahead as usual.
## The move is scripted (VAULT_TIME, CLIMB_TIME): up, then over, with the camera dipping and rolling a little; the
## player's own physics is off meanwhile. Each frame the body's box is tested where it is going next: if anything
## has moved into the way (an infected), the move stops and the player goes back to where it started.
## Not on stairs (another step just behind the top), nor while aiming, carrying, crouched, in a vehicle, paused,
## on a ladder, dead or short of the jump's stamina.

signal vaulted(kind: StringName, from: Vector3, to: Vector3)
signal aborted(reason: String)

const KNEE := 0.45
const REACH := 1.0
const VAULT_MIN := 0.6
const VAULT_MAX := 1.1
const CLIMB_MAX := 1.8
const VAULT_DEPTH := 0.9
const VAULT_TIME := 0.5
const CLIMB_TIME := 0.85
const LIFT := 0.08          # the body clears the top by this much
const DIP := 0.12           # the camera's dip at the middle of the move
const ROLL := 0.07          # and its roll (radians)

var player : PlayerController
var active := false
var kind : StringName = &""
var last_reason := ""
var _from := Vector3.ZERO
var _path : Array[Vector3] = []   # the waypoints after the start (over the top, then the landing)
var _t := 0.0
var _time := 0.5
var _box : BoxShape3D


func _ready() -> void:
	player = get_parent() as PlayerController
	process_physics_priority = -1
	_box = BoxShape3D.new()
	_box.size = Vector3(0.66, 1.58, 0.66)   # the standing box (0.7 x 1.6), a touch smaller so a wall alongside is no obstacle


func _physics_process(delta: float) -> void:
	if player == null:
		return
	if active:
		_step(delta)
		return
	if Input.is_action_just_pressed(&"jump"):
		try_vault()


## Why a vault cannot start now ("" when it can).
func blocked_reason() -> String:
	if player.is_movement_paused or player.is_dead or player.on_ladder or player.is_crouching:
		return "busy"
	if player.has_meta(&"in_vehicle"):
		return "vehicle"
	if !player.is_on_floor():
		return "airborne"
	var pic = player.get("player_interaction_component")
	if pic and bool(pic.get("is_carrying")):
		return "carrying"
	var ranged := player.get_node_or_null(^"Neck/Head/Wieldables/Ranged")
	if ranged and ranged.has_method("is_aiming") and ranged.visible and ranged.is_aiming():
		return "aiming"
	var st = player.stamina_attribute
	if st and st.value_current < st.jump_exhaustion:
		return "stamina"
	return ""


## Looks ahead and starts a vault or a climb if one fits. Returns the kind (&"vault", &"climb") or &"".
func try_vault() -> StringName:
	last_reason = blocked_reason()
	if last_reason != "":
		return &""
	var plan := plan_ahead()
	if plan.is_empty():
		return &""
	_start(plan)
	return kind


## The move ahead of the player: {"kind", "path": [Vector3...]} (body centres), or {} with last_reason set.
func plan_ahead() -> Dictionary:
	var space := player.get_world_3d().direct_space_state
	var fwd := -player.global_basis.z
	fwd.y = 0.0
	if fwd.length() < 0.1:
		last_reason = "facing"
		return {}
	fwd = fwd.normalized()
	var feet := player.global_position.y - 0.8
	var ex : Array[RID] = [player.get_rid()]
	var mask := player.collision_mask
	var knee := Vector3(player.global_position.x, feet + KNEE, player.global_position.z)
	var face := _ray(space, knee, knee + fwd * (REACH + 0.35), mask, ex)
	if face.is_empty():
		last_reason = "nothing ahead"
		return {}
	var n : Vector3 = face.normal
	if absf(n.y) > 0.5:
		last_reason = "a slope"
		return {}
	var d := Vector2(face.position.x - knee.x, face.position.z - knee.z).length()
	# The top: down from above just past the face (from under a roof, if there is one); a thin rail's nearer in
	# (WP-196: 12 cm on was already past an 8 cm railing, which then only vaulted at a slant).
	var top := {}
	for past : float in [0.12, 0.03]:
		var probe := Vector3(face.position.x, feet + CLIMB_MAX + 0.6, face.position.z) + fwd * past
		var roof := _ray(space, Vector3(probe.x, feet + KNEE, probe.z), probe, mask, ex)
		if !roof.is_empty():
			var below : Vector3 = roof.position + Vector3.DOWN * 0.02
			var inside := _ray(space, below, Vector3(probe.x, feet + 0.1, probe.z), mask, ex)
			probe = below if !inside.is_empty() and inside.position.y < below.y - 0.01 else probe
		top = _ray(space, probe, Vector3(probe.x, feet + 0.1, probe.z), mask, ex)
		if !top.is_empty():
			break
	if top.is_empty():
		last_reason = "no top"
		return {}
	var h : float = top.position.y - feet
	if h < VAULT_MIN or h > CLIMB_MAX:
		last_reason = "height %.2f" % h
		return {}
	# Room above the head at the start, to rise to the top.
	var rise := Vector3(player.global_position.x, top.position.y + 0.8 + LIFT, player.global_position.z)
	if !_fits(space, rise, ex) or !_sweep_clear(space, player.global_position, rise, ex):
		last_reason = "no headroom"
		return {}
	# The top's depth: step along until the top ends (a drop) or a wall rises.
	var depth := 0.0
	var step := 0.1
	var far := 0.0
	while far < 2.0:
		far += step
		var q := Vector3(face.position.x, top.position.y + 0.5, face.position.z) + fwd * (0.05 + far)
		var hit := _ray(space, q, q + Vector3.DOWN * 3.0, mask, ex)
		if hit.is_empty() or hit.position.y < top.position.y - 0.15:
			depth = far
			break
		if hit.position.y > top.position.y + 0.2:
			if hit.position.y < top.position.y + 0.4 and far < 0.6:
				last_reason = "stairs"   # another step just behind: a staircase, walked up, not climbed
				return {}
			depth = -1.0   # a wall rises on the top: climb onto the near part only
			break
		depth = far
	var over := Vector3(face.position.x, top.position.y + 0.8 + LIFT, face.position.z) + fwd * 0.2
	if h <= VAULT_MAX and depth > 0.0 and depth <= VAULT_DEPTH:
		# Vault: land past the top, on floor no higher than it.
		var beyond := Vector3(face.position.x, top.position.y + 0.5, face.position.z) + fwd * (depth + 0.5)
		var ground := _ray(space, beyond, beyond + Vector3.DOWN * 3.5, mask, ex)
		if !ground.is_empty() and ground.position.y <= top.position.y + 0.05:
			var land := Vector3(beyond.x, ground.position.y + 0.8 + 0.02, beyond.z)
			var across := Vector3(beyond.x, top.position.y + 0.8 + LIFT, beyond.z)
			if _fits(space, over, ex) and _fits(space, across, ex) and _fits(space, land, ex) \
					and _sweep_clear(space, rise, over, ex) and _sweep_clear(space, over, across, ex) and _sweep_clear(space, across, land, ex):
				return {"kind": &"vault", "path": [rise, over, across, land]}
	# Climb onto the top, far enough in for the whole body.
	var onto := Vector3(face.position.x, top.position.y + 0.8 + 0.02, face.position.z) + fwd * 0.45
	var under := _ray(space, Vector3(onto.x, top.position.y + 0.3, onto.z), Vector3(onto.x, top.position.y - 0.5, onto.z), mask, ex)
	if under.is_empty() or absf(under.position.y - top.position.y) > 0.15:
		last_reason = "no room on top"
		return {}
	onto.y = under.position.y + 0.8 + 0.02
	var onto_high := Vector3(onto.x, top.position.y + 0.8 + LIFT, onto.z)
	if !_fits(space, onto, ex) or !_fits(space, onto_high, ex) or !_sweep_clear(space, rise, onto_high, ex):
		last_reason = "no room on top"
		return {}
	return {"kind": &"climb", "path": [rise, onto_high, onto]}


func _ray(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3, mask: int, ex: Array[RID]) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, mask)
	q.exclude = ex
	return space.intersect_ray(q)


## True if the body's box fits with its centre at [param at].
func _fits(space: PhysicsDirectSpaceState3D, at: Vector3, ex: Array[RID]) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _box
	q.transform = Transform3D(player.global_basis.orthonormalized(), at)
	q.collision_mask = player.collision_mask
	q.exclude = ex
	return space.intersect_shape(q, 1).is_empty()


## True if the box can move from [param a] to [param b] without touching anything.
func _sweep_clear(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3, ex: Array[RID]) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _box
	q.transform = Transform3D(player.global_basis.orthonormalized(), a)
	q.motion = b - a
	q.collision_mask = player.collision_mask
	q.exclude = ex
	var r := space.cast_motion(q)
	return r.size() == 2 and r[0] >= 0.999


func _start(plan: Dictionary) -> void:
	kind = plan.kind
	_path.assign(plan.path)
	_from = player.global_position
	_time = VAULT_TIME if kind == &"vault" else CLIMB_TIME
	_t = 0.0
	active = true
	player.velocity = Vector3.ZERO
	player.set_physics_process(false)
	var st = player.stamina_attribute
	if st:
		player.decrease_attribute("stamina", st.jump_exhaustion)
	NoiseSystem.emit_noise(player.global_position, 6.0, 0.4, NoiseEvent.Type.JUMP, player)


## The body centre at progress [param s] (0..1) along the start and the waypoints, evenly in time per leg.
func point_at(s: float) -> Vector3:
	var pts : Array[Vector3] = [_from]
	pts.append_array(_path)
	var legs := pts.size() - 1
	var f := clampf(s, 0.0, 1.0) * legs
	var i := mini(int(f), legs - 1)
	var u := f - i
	u = u * u * (3.0 - 2.0 * u)   # ease each leg
	return pts[i].lerp(pts[i + 1], u)


func _step(delta: float) -> void:
	_t += delta / _time
	var s := minf(_t, 1.0)
	var next := point_at(s)
	var space := player.get_world_3d().direct_space_state
	var ex : Array[RID] = [player.get_rid()]
	if !_fits(space, next, ex):
		_abort("blocked")
		return
	player.global_position = next
	var w := sin(s * PI)
	player.eyes.position.y = -DIP * w
	player.eyes.rotation.z = ROLL * w * (1.0 if kind == &"vault" else 0.5)
	if s >= 1.0:
		_finish()


func _finish() -> void:
	var to := player.global_position
	_end()
	NoiseSystem.emit_noise(to, 8.0, 0.5, NoiseEvent.Type.LANDING, player)
	vaulted.emit(kind, _from, to)


func _abort(reason: String) -> void:
	last_reason = reason
	player.global_position = _from
	_end()
	aborted.emit(reason)


func _end() -> void:
	active = false
	player.eyes.position.y = 0.0
	player.eyes.rotation.z = 0.0
	player.velocity = Vector3.ZERO
	player.set_physics_process(true)
	if player.jump_timer:
		player.jump_timer.start()   # the held jump key does not jump at once on landing
