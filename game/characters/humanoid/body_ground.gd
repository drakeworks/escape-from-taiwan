class_name BodyGround
extends Node
## WP-231: a body's feet on the ground it really walks on. Runs after the animation, for whoever is near the camera:
## - of one who stands or turns on the spot a foot that carries stays where it was set down until the body has got too far from it: then it takes a step;
## - of one who walks or runs the clip's own step is right (HumanoidCharacter.gait): the foot is only nudged, by LIGHT at most, to where it came down, and let go of as its heel rises. No steps are made
##   for him (KI-087: held until the body was 20 cm ahead it popped up behind him and hopped forward);
## - each foot stands on the ground under it: a stair, a ramp, a kerb; the hips come down as far as the lower foot needs and the soles lie along the slope.
## The clips themselves touch the floor (tools/assets/people/settle.py); far away nothing is done. [member host] stands at floor level and faces -Z.

const NEAR := 15.0
const CROWD := 10          # from so many at once on only those nearer than ...
const NEAR_CROWD := 8.0    # ... this are looked after (0.15 ms each on a slow machine)
const PLANT := 0.030       # a sole nearer the ground than this carries
const HOLD := 0.20         # how far a foot is left behind before it is taken up (metres at full height)
const TURN := 0.70         # ... or turned against its body (radians)
const STEP := 0.20         # seconds of such a step
const GOES := 0.20         # metres a second from which somebody goes, and is not standing
const LIGHT := 0.05        # how far a foot of one who goes is moved at most (metres at full height)
const LIGHT_TURN := 0.20   # ... and turned (radians)
const LANDS := 0.45        # it has come down when it goes over the ground no faster than at this part of the body's pace
const REACH := 0.55        # how far above and below the body's floor a foot looks for ground
const DROP := 0.40         # the hips come down at most so far

static var _busy := {}     # who is being placed now
static var _rigs := {}     # skeleton's shape -> what is known of its legs

## For looking and measuring (motion_lab.gd): false: nobody's feet are placed.
static var enabled := true
## Steps taken to catch up with the body, since the start.
var steps := 0
## Set to true to have [member knees] filled: how far each knee is bent against the clip (degrees).
var watch := false
var knees := [0.0, 0.0]

var host : Node3D
var skeleton : Skeleton3D
## Set by the owner: whether the legs are to be placed at all (not lying, sitting, crawling).
var on := true
## Running: both feet may be in the air.
var runs := false
var weight := 0.0
## Where the legs go against where the body looks (radians, to its left): the hips turn that way, the back turns the shoulders on.
var way := 0.0

var _way := 0.0
var _rig := {}
var _body : CollisionObject3D
var _t := 0.0
var _near := false
var _drop := 0.0
var _rise := [0.0, 0.0]                 # the ground under each foot against the body's floor
var _tilt : Array[Vector3] = [Vector3.UP, Vector3.UP]
var _held := [false, false]
var _at : Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]      # where a carrying foot was set down
var _yaw := [0.0, 0.0]
var _off : Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]     # what is still left of that when it goes on
var _turn := [0.0, 0.0]
var _step := [-1.0, -1.0]               # seconds into a step taken on the spot
var _was := Vector3.INF
var _pace := 0.0                        # how fast the body goes over the ground
var _give : Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]    # what of _off and _turn the foot is given: it comes and goes smoothly
var _spin := [0.0, 0.0]
var _last : Array[Vector3] = [Vector3.INF, Vector3.INF]      # where the clip had each foot a frame ago


static func attach(to: Node, host_: Node3D, sk: Skeleton3D, body: CollisionObject3D) -> BodyGround:
	if sk == null or sk.find_bone("Foot.L") < 0 or sk.find_bone("UpperLeg.L") < 0:
		return null
	var g := BodyGround.new()
	g.name = "BodyGround"
	g.host = host_
	g.skeleton = sk
	g._body = body
	g.process_priority = 20                 # after the animation
	g._t = randf() * 0.3
	to.add_child(g)
	return g


func _ready() -> void:
	# (by where the bones are in the skeleton, too: hair and skirts have bones of their own, and two people with as many of them had each other's legs)
	var key := "%.4f" % skeleton.get_bone_rest(skeleton.find_bone("LowerLeg.L")).origin.length()
	for n : String in ["Body", "Abdomen", "Torso", "Chest", "UpperLeg.L", "LowerLeg.L", "Foot.L", "UpperLeg.R", "LowerLeg.R", "Foot.R"]:
		key += " %d" % skeleton.find_bone(n)
	if !_rigs.has(key):
		var r := {"hips": skeleton.find_bone("Body"), "back": [skeleton.find_bone("Abdomen"), skeleton.find_bone("Torso"), skeleton.find_bone("Chest")], "upper": [], "lower": [], "foot": [], "heel": [], "ball": [], "l1": 0.0, "l2": 0.0}
		for s : String in ["L", "R"]:
			r.upper.append(skeleton.find_bone("UpperLeg." + s))
			r.lower.append(skeleton.find_bone("LowerLeg." + s))
			var f := skeleton.find_bone("Foot." + s)
			r.foot.append(f)
			var rest := skeleton.get_bone_global_rest(f)
			var inv := rest.affine_inverse()
			var a := rest.origin
			r.heel.append(inv * Vector3(a.x, 0.0, a.z - 0.05))        # the model looks to its +Z
			r.ball.append(inv * Vector3(a.x, 0.0, a.z + 0.13))
			r.l1 = (skeleton.get_bone_global_rest(r.lower[-1]).origin - skeleton.get_bone_global_rest(r.upper[-1]).origin).length()
			r.l2 = (a - skeleton.get_bone_global_rest(r.lower[-1]).origin).length()
		_rigs[key] = r
	_rig = _rigs[key]


func _exit_tree() -> void:
	_busy.erase(get_instance_id())


func _process(delta: float) -> void:
	_t -= delta
	if _t <= 0.0:
		_t = 0.25
		var cam := get_viewport().get_camera_3d()
		var reach := NEAR_CROWD if _busy.size() >= (CROWD if _near else CROWD - 4) else NEAR          # (some way between, or they would take turns)
		_near = cam != null and host.is_visible_in_tree() and cam.global_position.distance_squared_to(host.global_position) < reach * reach
		if _near and on:
			_busy[get_instance_id()] = true
		else:
			_busy.erase(get_instance_id())
	weight = move_toward(weight, 1.0 if on and _near and enabled else 0.0, delta * 6.0)
	if weight <= 0.0 or _was.distance_squared_to(host.global_position) > 0.6:      # set down somewhere else
		_held = [false, false]
		_off = [Vector3.ZERO, Vector3.ZERO]
		_turn = [0.0, 0.0]
		_step = [-1.0, -1.0]
		_give = [Vector3.ZERO, Vector3.ZERO]
		_spin = [0.0, 0.0]
		_rise = [0.0, 0.0]
		_drop = 0.0
		_pace = 0.0
		_last = [Vector3.INF, Vector3.INF]
	elif delta > 0.0:
		_pace = lerpf(_pace, Vector2(host.global_position.x - _was.x, host.global_position.z - _was.z).length() / delta, 1.0 - exp(-delta * 12.0))
	_was = host.global_position
	if weight <= 0.0:
		return
	place(delta)


## Sets both legs. (The bones it turns are written anew by the animation every frame.)
func place(delta: float) -> void:
	var sk := skeleton
	var G := sk.global_transform
	var size := G.basis.get_scale().y
	var back := G.affine_inverse()
	var floor_y := host.global_position.y
	var space := host.get_world_3d().direct_space_state
	var hold := HOLD * size
	_way = lerp_angle(_way, clampf(way, -1.25, 1.25), 1.0 - exp(-delta * 9.0))
	if absf(_way) > 0.03:
		_twist(sk, _way * weight)
	var hips : Transform3D = sk.get_bone_global_pose(_rig.hips)
	var feet : Array[Transform3D] = [G * sk.get_bone_global_pose(_rig.foot[0]), G * sk.get_bone_global_pose(_rig.foot[1])]
	var high := [0.0, 0.0]
	for i in 2:
		high[i] = minf((feet[i] * (_rig.heel[i] as Vector3)).y, (feet[i] * (_rig.ball[i] as Vector3)).y) - floor_y
	var low := minf(high[0], high[1])
	if !runs or low < 0.0:                       # whoever does not run always stands on one foot
		high[0] -= low
		high[1] -= low
	else:
		low = 0.0
	var goes := _pace > GOES * size
	var goal : Array[Transform3D] = [feet[0], feet[1]]
	for i in 2:
		var mid : Vector3 = feet[i] * ((_rig.heel[i] + _rig.ball[i]) * 0.5)
		var facing : Vector3 = (feet[i] * (_rig.ball[i] as Vector3)) - (feet[i] * (_rig.heel[i] as Vector3))
		var yaw := atan2(facing.x, facing.z)
		var carries : bool = high[i] < PLANT * size
		if _step[i] >= 0.0:
			_step[i] += delta
			if _step[i] >= STEP:
				_step[i] = -1.0
		var here := Vector3(mid.x, 0.0, mid.z)
		if goes and !_held[i] and _last[i] != Vector3.INF and delta > 0.0:
			carries = carries and (here - _last[i]).length() / delta < _pace * LANDS          # (still on its way forward, close over the floor: taken there it was held back and the knee stayed bent)
		_last[i] = here
		if carries and _step[i] < 0.0:
			if !_held[i]:
				_held[i] = true
				_at[i] = here + _off[i]
				_yaw[i] = yaw + _turn[i]
			_off[i] = _at[i] - here
			_turn[i] = wrapf(_yaw[i] - yaw, -PI, PI)
			if goes:                            # (what is more than a nudge slides on)
				_off[i] = _off[i].limit_length(LIGHT * size)
				_at[i] = here + _off[i]
				_turn[i] = clampf(_turn[i], -LIGHT_TURN, LIGHT_TURN)
				_yaw[i] = yaw + _turn[i]
			var far := 0.0 if goes else maxf(_off[i].length() / hold, absf(_turn[i]) / TURN)
			if far > 1.0 and (_step[1 - i] < 0.0 or far > 1.7):
				_held[i] = false
				_step[i] = 0.0
				steps += 1
		else:
			_held[i] = false
		if !_held[i]:
			var keep := exp(-delta * 16.0)
			_off[i] *= keep
			_turn[i] *= keep
		var part := 1.0
		if goes:
			var heel : float = (feet[i] * (_rig.heel[i] as Vector3)).y - (feet[i] * (_rig.ball[i] as Vector3)).y
			part = 1.0 - smoothstep(0.01, 0.05, heel / size)
		var soon := 1.0 - exp(-delta * (14.0 if goes else 45.0))
		_give[i] = _give[i].lerp(_off[i] * part, soon)
		_spin[i] = lerpf(_spin[i], _turn[i] * part, soon)
		var up := 0.0
		if _step[i] >= 0.0:
			up = sin(_step[i] / STEP * PI) * 0.055 * size
		# The ground there.
		var over := Vector3(mid.x + _give[i].x, floor_y + REACH, mid.z + _give[i].z)
		var q := PhysicsRayQueryParameters3D.create(over, over - Vector3(0, REACH * 2.0, 0), 1)
		if _body:
			q.exclude = [_body.get_rid()]
		var hit := space.intersect_ray(q)
		var ground := 0.0
		var slope := Vector3.UP
		if !hit.is_empty() and (hit.normal as Vector3).y > 0.6:
			ground = (hit.position as Vector3).y - floor_y
			slope = hit.normal
		_rise[i] = move_toward(_rise[i], ground, delta * 2.4)
		_tilt[i] = _tilt[i].slerp(slope, 1.0 - exp(-delta * 14.0)).normalized()
		var lies := clampf(1.0 - high[i] / 0.12, 0.0, 1.0)     # a lifted foot need not follow the slope
		var turn_ := Basis(Vector3.UP, _spin[i])
		var lean := Basis(Quaternion(Vector3.UP, Vector3.UP.slerp(_tilt[i], lies).normalized())) if _tilt[i].y < 0.9995 else Basis()
		var b := (lean * turn_) * feet[i].basis
		var sole := mid + _give[i] + Vector3(0, _rise[i] - low + up, 0)
		var ankle := sole + (lean * turn_) * (feet[i].origin - mid)
		goal[i] = Transform3D(b, ankle)
		goal[i].origin = feet[i].origin.lerp(goal[i].origin, weight)
	# The hips: with the clip's own foot on the floor, down to where the lower foot can stand, and as far as a stretched leg asks.
	var extra := clampf(minf(_rise[0], _rise[1]), -DROP, 0.0)
	var short := 0.0
	var own := [0.0, 0.0]                       # how far the clip itself stretches each leg: straight, as the foot of one who walks comes down
	for i in 2:
		own[i] = (feet[i].origin - G * sk.get_bone_global_pose(_rig.upper[i]).origin).length() / size
		var most : float = maxf((_rig.l1 + _rig.l2) * 0.996, own[i]) * size
		var to : Vector3 = goal[i].origin - (G * sk.get_bone_global_pose(_rig.upper[i]).origin + Vector3(0, extra - low, 0))
		var flat := Vector2(to.x, to.z).length()
		if to.length() > most and flat < most and to.y < 0.0:
			short = maxf(short, -to.y - sqrt(most * most - flat * flat))
	_drop = lerpf(_drop, extra - minf(short, 0.15), 1.0 - exp(-delta * 10.0))
	var dy := (_drop - low) * weight
	var lift := Vector3(0, dy / size, 0)
	var root : Transform3D = hips * sk.get_bone_pose(_rig.hips).affine_inverse()
	sk.set_bone_pose_position(_rig.hips, sk.get_bone_pose_position(_rig.hips) + root.basis.inverse() * lift)
	var up_hips := hips.basis.get_rotation_quaternion()
	for i in 2:
		var U : Transform3D = sk.get_bone_global_pose(_rig.upper[i])           # (the hips' new place in it already)
		var L : Transform3D = sk.get_bone_global_pose(_rig.lower[i])
		var a := U.origin
		var k := L.origin
		var c := back * feet[i].origin + lift
		var t := back * goal[i].origin
		var d := t - a
		var long := d.length()
		if goes and long > own[i]:               # (the straighter the leg, the less it is stretched for a nudge: at its end the knee would snap)
			long = own[i] + (long - own[i]) * smoothstep(0.0, 0.03, 1.0 - own[i] / (_rig.l1 + _rig.l2))
		var far := clampf(long, 0.05, minf(maxf((_rig.l1 + _rig.l2) * 0.9985, own[i]), (_rig.l1 + _rig.l2) * 0.99999))
		var n := d.normalized()
		var x : float = (_rig.l1 * _rig.l1 - _rig.l2 * _rig.l2 + far * far) / (2.0 * far)
		var h := sqrt(maxf(_rig.l1 * _rig.l1 - x * x, 0.0))
		var was := (c - a).normalized()
		var bend := (k - a) - was * was.dot(k - a) + Vector3(0, 0, 0.015)        # the way the clip bends it; a straight leg bends forward
		bend = (bend - n * n.dot(bend)).normalized()
		var knee := a + n * x + bend * h
		var end := a + n * far
		if watch:
			# (against the leg that reaches the clip's own foot: feet and shins are blended apart, part idle and part walk)
			var r := clampf((c - a).length(), absf(_rig.l1 - _rig.l2) + 0.001, (_rig.l1 + _rig.l2) * 0.99999)
			knees[i] = rad_to_deg(PI - acos(clampf((_rig.l1 * _rig.l1 + _rig.l2 * _rig.l2 - r * r) / (2.0 * _rig.l1 * _rig.l2), -1.0, 1.0)) - (knee - a).angle_to(end - knee))
		var u := Quaternion((k - a).normalized(), (knee - a).normalized()) * U.basis.get_rotation_quaternion()
		var l := Quaternion((c - k).normalized(), (end - knee).normalized()) * L.basis.get_rotation_quaternion()
		sk.set_bone_pose_rotation(_rig.upper[i], up_hips.inverse() * u)
		sk.set_bone_pose_rotation(_rig.lower[i], u.inverse() * l)
		var F := Transform3D((back.basis * goal[i].basis).orthonormalized(), end)
		var parent := sk.get_bone_parent(_rig.foot[i])
		var P : Transform3D = sk.get_bone_global_pose(parent) if parent >= 0 else Transform3D.IDENTITY
		var local := P.affine_inverse() * F
		sk.set_bone_pose_position(_rig.foot[i], local.origin)
		sk.set_bone_pose_rotation(_rig.foot[i], (sk.get_bone_pose_rotation(_rig.foot[i])).slerp(local.basis.get_rotation_quaternion(), weight))


## Hips and feet turned by [param a] about the body's middle, the back turned the other way, a third in each of its three joints.
func _twist(sk: Skeleton3D, a: float) -> void:
	var about := Quaternion(Vector3.UP, a)
	for b : int in [_rig.hips, _rig.foot[0], _rig.foot[1]]:
		var parent := sk.get_bone_parent(b)
		var P : Transform3D = sk.get_bone_global_pose(parent) if parent >= 0 else Transform3D.IDENTITY
		var g := Transform3D(Basis(about)) * sk.get_bone_global_pose(b)
		var l := P.affine_inverse() * g
		sk.set_bone_pose_position(b, l.origin)
		sk.set_bone_pose_rotation(b, l.basis.get_rotation_quaternion())
	for b : int in _rig.back:
		var q := sk.get_bone_global_pose(b).basis.get_rotation_quaternion()
		var p := sk.get_bone_global_pose(sk.get_bone_parent(b)).basis.get_rotation_quaternion()
		sk.set_bone_pose_rotation(b, p.inverse() * (Quaternion(Vector3.UP, -a / 3.0) * q))
