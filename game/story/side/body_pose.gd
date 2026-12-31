class_name BodyPose
extends RefCounted
## Puts a figure's bones where a scene wants them (WP-215: thirty pupils asleep on their arms, a hand that goes up, a bow). The figure's clip is stopped first;
## directions are the world's. [method keep] remembers a pose, [method blend] goes from one to another.

var v : HumanoidVisual
var sk : Skeleton3D
var _inv := Basis.IDENTITY


func _init(figure: HumanoidVisual, clip := &"sit", at := 0.4) -> void:
	v = figure
	var list := figure.find_children("*", "Skeleton3D", true, false)
	sk = list[0] if !list.is_empty() else null
	if figure.animation_player:
		figure.play(clip, 0.0)
		figure.animation_player.advance(at)
		figure.animation_player.stop(true)
	if sk:
		sk.force_update_all_bone_transforms()
		_inv = sk.global_transform.basis.orthonormalized().inverse()


## [param h] stands as it is posed from now on, until [method let_go].
static func hold(h: HumanoidCharacter, clip := &"idle", at := 0.4) -> BodyPose:
	if h == null or h.visual == null:
		return null
	if h.tree:
		h.tree.active = false
	h.set_physics_process(false)
	var p := BodyPose.new(h.visual, clip, at)
	return p if p.sk else null


static func let_go(h: HumanoidCharacter) -> void:
	if h == null or !is_instance_valid(h):
		return
	if h.tree:
		h.tree.active = true
	h.set_physics_process(true)


func forward() -> Vector3:
	return -v.global_basis.z.normalized()


func right() -> Vector3:
	return v.global_basis.x.normalized()


func _turn(bone: String, q: Quaternion) -> void:
	var b := sk.find_bone(bone)
	if b < 0:
		return
	var g := Basis(q) * sk.get_bone_global_pose(b).basis.orthonormalized()
	var par := sk.get_bone_parent(b)
	var over := sk.get_bone_global_pose(par).basis.orthonormalized() if par >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(b, (over.inverse() * g).get_rotation_quaternion())
	sk.force_update_all_bone_transforms()


## [param bone] turned by [param degrees] about the world's [param axis].
func bend(bone: String, axis: Vector3, degrees: float) -> void:
	_turn(bone, Quaternion((_inv * axis).normalized(), deg_to_rad(degrees)))


## [param bone] so that [param child] lies from it towards [param dir].
func aim(bone: String, child: String, dir: Vector3) -> void:
	var a := sk.find_bone(bone)
	var c := sk.find_bone(child)
	if a < 0 or c < 0:
		return
	var now := (sk.get_bone_global_pose(c).origin - sk.get_bone_global_pose(a).origin).normalized()
	_turn(bone, Quaternion(now, (_inv * dir).normalized()))


func keep(bones: Array) -> Dictionary:
	var out := {}
	for b : String in bones:
		var i := sk.find_bone(b)
		if i >= 0:
			out[i] = sk.get_bone_pose_rotation(i)
	return out


func blend(from: Dictionary, to: Dictionary, k: float) -> void:
	for i in from:
		sk.set_bone_pose_rotation(i, (from[i] as Quaternion).slerp(to[i], k))
