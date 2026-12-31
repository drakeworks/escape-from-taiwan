class_name FPArms
extends ZhenArms
## WP-220: Zhen's arms round what he holds (game/assets/models/fp_arms.tscn, the catalogue's arms.first_person). The hand is laid on the handle as its shape
## wants it (HandPoses.GRIPS: every finger bent until it touched a handle that thick), turned about the handle until the arm comes from his elbow. The markers HandR and
## HandL are the middles of the two handles.

## Where the arms come from, in the camera's space (with the weapons'): right; the left is its mirror image.
const ELBOW := Vector3(0.38, -0.62, -0.02)

## What each hand does now: side -> {pose, radius, fingers}.
var holds := {}


func _ready() -> void:
	build()
	dress()
	for side in [1, -1]:
		hold(side, (get_node("HandR" if side > 0 else "HandL") as Marker3D).position, Vector3.FORWARD, &"medium", HandPoses.FIST_RADIUS[&"medium"], Vector3.ZERO)


## Closes hand [param side] (1 right, -1 left) in [param pose] round a handle [param radius] thick through [param at], which runs along [param axis] (towards its tip, or up a
## pistol's grip). [param origin]: this node's place in the camera's space.
func hold(side: int, at: Vector3, axis: Vector3, pose: StringName, radius: float, origin: Vector3) -> void:
	(get_node("HandR" if side > 0 else "HandL") as Marker3D).position = at
	var g := HandPoses.grip(pose, radius)
	var m := Vector3(side, 1, 1)                       # worked out as a right hand's, and mirrored
	var p := at * m
	var t := (axis * m).normalized()
	var e := ELBOW - origin * m - p                    # from the handle to the elbow
	var u := (e - t * e.dot(t)).normalized()
	var h : Vector3 = g.axis
	var b := (Vector3.BACK - h * h.z).normalized()     # in the hand: across the handle, towards the arm
	var turn := Basis(t, u, t.cross(u)) * Basis(h, b, h.cross(b)).transposed()
	var x := Transform3D(turn, p - turn * (g.at as Vector3))
	holds[side] = {"pose": pose, "radius": radius, "fingers": g.fingers, "hand": x}
	var y := x if side > 0 else _mirror(x)
	_set_arm(side, x.origin, x.basis, g.fingers, ELBOW - origin * m, 0.0)
	arms[side].hand = y


func _process(delta: float) -> void:
	if is_visible_in_tree():
		tick(delta)
