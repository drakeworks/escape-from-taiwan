class_name BodyJolt
extends Node
## WP-244 (D-311): what a blow does to a body beyond the clip it plays: the back and the head are driven the way the blow went, turn with it, and come back like a spring. Works after the animation and
## before the feet are placed (BodyGround); does nothing and costs nothing until somebody is struck, and stops when the body is still again.

## Bone -> [how much of a blow to the body it takes, how much of one to the head].
const BONES := {"Abdomen": [0.30, 0.10], "Torso": [0.50, 0.20], "Chest": [0.50, 0.20], "Neck": [0.20, 0.45], "Head": [0.35, 0.75]}
const PULL := 190.0             ## the spring (1/s2), and how soon it is still
const REST := 15.0
const LEAN := 0.62              ## radians of a blow of strength 1, all bones together
const TURN := 0.50              ## ... and how far one from the side turns him

var skeleton : Skeleton3D
var _b : Array = []                       # [bone, parent, body's part, head's part]
var _at := Vector3.ZERO                   # the turn now (axis and angle, in the skeleton's space)
var _v := Vector3.ZERO
var _head := 0.0
var _bowed := 0.0                         # how far he is bent over now, where to, and for how long yet (WP-250)
var _bow := 0.0
var _bow_left := 0.0
var _wait := 0.0
var _wrote : Array[Quaternion] = []
var _base : Array[Quaternion] = []


static func attach(to: Node, sk: Skeleton3D) -> BodyJolt:
	var j := BodyJolt.new()
	j.name = "BodyJolt"
	j.skeleton = sk
	for n in BONES:
		var i := sk.find_bone(n)
		if i >= 0:
			j._b.append([i, sk.get_bone_parent(i), BONES[n][0], BONES[n][1]])
			j._wrote.append(Quaternion(0, 0, 0, 0))
			j._base.append(Quaternion.IDENTITY)
	if j._b.is_empty():
		j.free()
		return null
	j.process_priority = 15
	j.set_process(false)
	to.add_child(j)
	return j


## A blow along [param way] (world), of [param strength] (1: a heavy one); it goes through him after [param after] seconds.
func strike(way: Vector3, strength: float, head: bool, after := 0.0) -> void:
	var d := (skeleton.global_transform.basis.orthonormalized().inverse() * way).normalized()
	var flat := Vector3(d.x, 0.0, d.z)
	if flat.length() < 0.05:
		flat = Vector3(0, 0, -0.5)
	var a := Vector3.UP.cross(flat) * LEAN + Vector3.UP * (d.x * TURN)      # (the model looks along +Z: a blow to its front from its right turns it left)
	# (so fast that it is there at its furthest, and the spring brings it back)
	_v += a * strength * sqrt(PULL) * 1.9
	_v = _v.limit_length(22.0)
	_head = 1.0 if head else 0.0
	_wait = after
	set_process(true)


## Bends forward by [param angle] radians, all bones together, within a third of a second, and straightens up again after [param seconds].
func bow(angle: float, seconds: float) -> void:
	_bow = angle
	_bow_left = seconds
	set_process(true)


func _process(delta: float) -> void:
	if skeleton == null or !is_instance_valid(skeleton):
		set_process(false)
		return
	if _wait > 0.0:
		_wait -= delta
	else:
		var left := minf(delta, 0.1)
		while left > 0.0:
			var dt := minf(left, 1.0 / 120.0)
			_v += (-_at * PULL - _v * REST) * dt
			_at += _v * dt
			left -= dt
	_bow_left -= delta
	var aim := _bow if _bow_left > 0.35 else 0.0
	_bowed = move_toward(_bowed, aim, delta * maxf(absf(aim - _bowed) * 7.0, 0.25))
	var all := _at + Vector3.RIGHT * _bowed
	var still := _bowed < 0.004 and _bow_left <= 0.0 and _at.length() < 0.004 and _v.length() < 0.05 and _wait <= 0.0
	for k in _b.size():
		var i : int = _b[k][0]
		var now := skeleton.get_bone_pose_rotation(i)
		if now.is_equal_approx(_wrote[k]):      # nobody has written it since: it is this one's own
			now = _base[k]
		_base[k] = now
		var ang := all.length() * lerpf(_b[k][2], _b[k][3], _head)
		if still or ang < 0.0005:
			skeleton.set_bone_pose_rotation(i, now)
			_wrote[k] = now
			continue
		var above := skeleton.get_bone_global_pose(_b[k][1]).basis.get_rotation_quaternion() if _b[k][1] >= 0 else Quaternion.IDENTITY
		var q := (above.inverse() * Quaternion(all.normalized(), ang) * above * now).normalized()
		skeleton.set_bone_pose_rotation(i, q)
		_wrote[k] = q
	if still:
		_at = Vector3.ZERO
		_v = Vector3.ZERO
		_bowed = 0.0
		set_process(false)
