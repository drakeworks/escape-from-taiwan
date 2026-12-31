class_name ZhenBodyArms
extends Node
## WP-223 (D-296): Zhen seen from outside (free roam's other cameras) while he uses a power: the arms of his own body (ZhenBody) go where PowerHands would hold the ones he sees himself,
## fingers and all, over whatever his body is doing (walking goes on). The same for a weapon he holds (FPWeaponRig). PowerHands asks for each hand ([method reach]) and is told where it really got to: a
## body's arm is shorter than what the first-person view allows itself, and what is in his hand has to be in his hand.

const FINGERS : Array[StringName] = [&"Index", &"Middle", &"Ring", &"Pinky", &"Thumb"]
const FADE := 0.16           # s in and out

var skel : Skeleton3D
var _arms := {}              # side (1 right, -1 left) -> what the skeleton says of that arm
var _on := {1: 0.0, -1: 0.0}
var _asked := {1: false, -1: false}

static var _outside := false


## The arms of [param player]'s body when he is seen from outside now, else null. What is in his hands is drawn accordingly (the shader global viewmodel_third).
static func of(player: Node) -> ZhenBodyArms:
	var cc := player.get_node_or_null(^"CameraController") as PlayerCameraController if player else null
	var arms : ZhenBodyArms = null
	if cc != null and cc.is_third_person():
		var b := player.get_node_or_null(^"Body/ZhenBody") as ZhenBody
		arms = b.arms if b else null
	_tell(arms != null)
	return arms


static func _tell(out: bool) -> void:
	if out != _outside:
		_outside = out
		RenderingServer.global_shader_parameter_set(&"viewmodel_third", 1.0 if out else 0.0)


func _exit_tree() -> void:
	_tell(false)


func _init(s: Skeleton3D) -> void:
	name = "ZhenBodyArms"
	skel = s
	for side in [1, -1]:
		var e := ".R" if side > 0 else ".L"
		var a := {"upper": skel.find_bone("UpperArm" + e), "lower": skel.find_bone("LowerArm" + e), "wrist": skel.find_bone("Wrist" + e), "fingers": []}
		if a.upper < 0 or a.lower < 0 or a.wrist < 0:
			continue
		var up := skel.get_bone_global_rest(a.upper)
		var low := skel.get_bone_global_rest(a.lower)
		var wrist := skel.get_bone_global_rest(a.wrist)
		a.l1 = up.origin.distance_to(low.origin)
		a.l2 = low.origin.distance_to(wrist.origin)
		a.to_low = (up.affine_inverse() * low.origin).normalized()
		a.to_wrist = (low.affine_inverse() * wrist.origin).normalized()
		a.rest_wrist = low.basis.orthonormalized().inverse() * wrist.basis.orthonormalized()
		# the hand as PowerHands knows it: fingers towards -Z, its back +Y, a right hand's thumb on -X
		var mid := skel.find_bone("Middle1" + e)
		var thumb := skel.find_bone("Thumb1" + e)
		var z : Vector3 = (wrist.origin - skel.get_bone_global_rest(mid).origin).normalized() if mid >= 0 else -a.to_wrist
		var x : Vector3 = (wrist.origin - skel.get_bone_global_rest(thumb).origin) * side if thumb >= 0 else Vector3.RIGHT
		x = (x - z * x.dot(z)).normalized()
		var hand := Basis(x, z.cross(x), z)
		a.own = hand.inverse() * wrist.basis.orthonormalized()         # from that to the bone's own axes
		for f in FINGERS:
			var chain := []
			for j in 3:
				var b := skel.find_bone("%s%d%s" % [f, j + 1, e])
				if b < 0:
					break
				var r := skel.get_bone_global_rest(b)
				chain.append([b, hand.inverse() * (r.origin - wrist.origin), hand.inverse() * r.basis.orthonormalized()])
			a.fingers.append(chain)
		_arms[side] = a


func _ready() -> void:
	process_priority = 100


func can() -> bool:
	return _arms.size() == 2


## Asks for hand [param side] at [param at] (world, as PowerHands turns a hand), its [param fingers] bent so (PowerHands.POSES; the thumb stays as it is),
## the elbow towards [param elbow] (world direction). Returns where the hand is.
func reach(side: int, at: Transform3D, fingers: Array, elbow: Vector3) -> Transform3D:
	var a : Dictionary = _arms[side]
	_asked[side] = true
	var k : float = _on[side]
	var inv := skel.global_transform.affine_inverse()
	var want := inv * at
	want.basis = want.basis.orthonormalized()
	var up := skel.get_bone_global_pose_no_override(a.upper)
	var s := up.origin
	var to := want.origin - s
	var d := clampf(to.length(), 0.10, (a.l1 + a.l2) * 0.995)
	var dir := to.normalized()
	var pole := (inv.basis * elbow)
	pole = (pole - dir * pole.dot(dir)).normalized()
	var along : float = (a.l1 * a.l1 - a.l2 * a.l2 + d * d) / (2.0 * d)
	var e : Vector3 = s + dir * along + pole * sqrt(maxf(a.l1 * a.l1 - along * along, 0.0))
	var w := s + dir * d
	var ub := up.basis.orthonormalized()
	ub = Basis(Quaternion((ub * (a.to_low as Vector3)).normalized(), (e - s).normalized())) * ub
	skel.set_bone_global_pose_override(a.upper, Transform3D(ub, s), k, true)
	# the forearm follows the upper arm as it does at rest, points at the wrist, and takes most of the hand's turn about itself
	var ur := skel.get_bone_global_rest(a.upper).basis.orthonormalized()
	var lb := ub * (ur.inverse() * skel.get_bone_global_rest(a.lower).basis.orthonormalized())
	lb = Basis(Quaternion((lb * (a.to_wrist as Vector3)).normalized(), (w - e).normalized())) * lb
	var hb : Basis = want.basis * (a.own as Basis)
	var axis := (w - e).normalized()
	var q := (hb * (lb * (a.rest_wrist as Basis)).inverse()).get_rotation_quaternion()
	var twist := 2.0 * atan2(Vector3(q.x, q.y, q.z).dot(axis), q.w)
	lb = Basis(axis, wrapf(twist, -PI, PI) * 0.6) * lb
	skel.set_bone_global_pose_override(a.lower, Transform3D(lb, e), k, true)
	skel.set_bone_global_pose_override(a.wrist, Transform3D(hb, w), k, true)
	for i in 5:
		var chain : Array = a.fingers[i]
		var place := Vector3.ZERO
		var turn := Basis.IDENTITY
		for j in chain.size():
			if j == 0:
				place = want.basis * (chain[0][1] as Vector3)
				turn = want.basis * Basis(Vector3.UP, deg_to_rad(fingers[i][3] * side))
			else:
				place += turn * ((chain[j][1] as Vector3) - (chain[j - 1][1] as Vector3))
			if i < 4:
				turn = turn * Basis(Vector3.RIGHT, deg_to_rad(-fingers[i][j] * 0.92))
			skel.set_bone_global_pose_override(chain[j][0], Transform3D(turn * (chain[j][2] as Basis), w + place), k, true)
	return skel.global_transform * Transform3D(want.basis, w)


## Hands that nobody asks for any more go back to what the body does with them.
func _process(delta: float) -> void:
	for side in _arms:
		var was : float = _on[side]
		_on[side] = move_toward(was, 1.0 if _asked[side] else 0.0, delta / FADE)
		_asked[side] = false
		if was > 0.0 and _on[side] <= 0.0:
			let_go(side)
		elif _on[side] < was:
			var a : Dictionary = _arms[side]
			for b in _bones(a):
				skel.set_bone_global_pose_override(b, skel.get_bone_global_pose(b), _on[side], true)


func let_go(side: int) -> void:
	for b in _bones(_arms[side]):
		skel.set_bone_global_pose_override(b, Transform3D.IDENTITY, 0.0, false)
	_on[side] = 0.0


func _bones(a: Dictionary) -> Array:
	var out := [a.upper, a.lower, a.wrist]
	for c in a.fingers:
		for f in c:
			out.append(f[0])
	return out
