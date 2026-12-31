class_name BodySwing
extends Node
## WP-235: skirts, coats, aprons and long hair follow the body late, swing past it and come to rest. The model says what hangs (tools/assets/people/swing.py: bones Cloth0..., Hair0..., each hinged where the
## thing leaves the body and ending at its hem, and which limbs the hem goes with). Every frame, after the animation and after the feet are placed: where the hem would be if it were part of the body is where a
## spring pulls it. The legs under a skirt and the back under long hair push it out (points of theirs, from the same tool), and it never swings further in than that. Far from the camera the hem goes with the
## limbs as it always did, without a swing.

const NEAR := 14.0              ## metres from the camera within which things swing
const FAR_STEP := 4             ## beyond FAR metres the bones are placed every so many frames
const FAR := 25.0
## How each hangs. pull: how fast it swings (radians a second); rest: how soon it is still (1: at once); air: how much the air holds it back; out, side: how far it may swing (parts of its length); down: how much
## its weight pulls it straight down; gap: how far it may go in.
const HANGS := {
	"cloth": {"pull": 9.0, "rest": 0.26, "air": 0.10, "out": 0.42, "side": 0.16, "down": 0.0, "gap": 0.0, "clear": 0.014},
	"hair": {"pull": 8.5, "rest": 0.24, "air": 0.12, "out": 0.45, "side": 0.10, "down": 0.12, "gap": 0.0, "clear": 0.006},
	"tail": {"pull": 10.0, "rest": 0.17, "air": 0.14, "out": 0.70, "side": 0.55, "down": 0.55, "gap": 0.02, "clear": 0.0},
}
const STEP := 1.0 / 90.0        ## seconds of one step of the spring at most
const MOST := 1.45              ## radians: a hem is lifted by a leg at most so far
const SHALLOW := 0.06           ## metres below its hinge from which something can lift a hem
const LOOSE := 0.008            ## metres a skirt is kept further off a leg than it hangs at rest
const PULLS := 0.55             ## how much of its lift a hem hands on to its neighbours: it is one cloth
const ROOM := 0.45              ## a leg away from where it is at rest is given this part of the way more room, up to MOST_ROOM metres: between two bones the cloth is a straight line, and the thigh is round
const MOST_ROOM := 0.06
const ROUND := 0.6
const LONG := [0.45, 0.85]      ## metres of cloth: from the first on it is heavier, at the second it swings out only HEAVY as far
const HEAVY := 0.5
const JUMP := 1.2               ## metres between two frames: set down somewhere else, not moved

var skeleton : Skeleton3D
## Whether things swing at all (false: they go with the limbs, as from afar).
var on := true

var _b : Array[Dictionary] = []
var _under : Array[Array] = []           # [[bone, weight, place in it, ...], [[the hanging bone it can reach, how far off it that hangs], ...], the bone the thing hangs from, its place at rest in that]
var _chains : Array[Array] = []          # the bones of each hanging thing, [first, count, whether it goes all round]
var _frame := 0
var _live := false
var _was := Vector3.INF


static func attach(to: Node, sk: Skeleton3D) -> BodySwing:
	if sk == null or !sk.has_meta(&"swing"):
		return null
	var s := BodySwing.new()
	s.name = "BodySwing"
	s.skeleton = sk
	s.process_priority = 30                 # after the animation and BodyGround
	s._read(sk.get_meta(&"swing"))
	to.add_child(s)
	return s


func _read(d: Dictionary) -> void:
	for kind: String in d:
		if kind == "under":
			continue
		var first := _b.size()
		for x: Dictionary in d[kind]:
			var i := skeleton.find_bone(x.bone)
			if i < 0:
				continue
			var parent := skeleton.get_bone_parent(i)
			var rest := skeleton.get_bone_global_rest(i)
			var end := Vector3(x.end[0], x.end[1], x.end[2])
			var limbs := []
			for n: String in x.follow:
				var j := skeleton.find_bone(n)
				if j >= 0:
					limbs.append([j, float(x.follow[n]), skeleton.get_bone_global_rest(j).affine_inverse() * end, skeleton.get_bone_global_rest(j).basis.inverse() * Vector3(x.out[0], x.out[1], x.out[2])])
			_b.append({"i": i, "parent": parent, "kind": HANGS[kind], "limbs": limbs, "length": rest.origin.distance_to(end), "rest": skeleton.get_bone_rest(i), "at": Vector3.ZERO, "v": Vector3.ZERO, "goal": Vector3.ZERO, "lift": 0.0, "far": lerpf(1.0, HEAVY, smoothstep(LONG[0], LONG[1], rest.origin.distance_to(end))) if kind == "cloth" else 1.0, "back": kind == "hair" and x.out[2] < -0.9, "wide": 0.25 if kind == "hair" and x.out[2] > -0.9 else 1.0,          # (hair at the sides has shoulders beside it)
				"rest_out": Vector3(x.out[0], x.out[1], x.out[2]), "rest_angle": atan2((end - rest.origin).dot(Vector3(x.out[0], x.out[1], x.out[2])), rest.origin.y - end.y)})
		_chains.append([first, _b.size() - first, _b.size() - first == 8])
		for u: Dictionary in d.get("under", {}).get(kind, []):
			var at := Vector3(u.at[0], u.at[1], u.at[2])
			var limbs := []
			for n: String in u.limbs:
				var j := skeleton.find_bone(n)
				limbs.append([j, float(u.limbs[n]), skeleton.get_bone_global_rest(j).affine_inverse() * at])
			var reach := []
			for k: float in u.bones:
				var b := _b[first + int(k)]
				var q := at - skeleton.get_bone_global_rest(b.i).origin
				if -q.y > SHALLOW:
					# (what lies under the cloth at rest lies under it: it pushes when it comes further out than there)
					var lies : float = tan(b.rest_angle) * -q.y - q.dot(b.rest_out)
					if b.back:
						reach.append([first + int(k), b.kind.clear if -q.y > 0.09 else minf(b.kind.clear, lies)])       # (hair on a back is laid on it, wherever it was)
					else:
						reach.append([first + int(k), minf(b.kind.clear, lies) + (LOOSE if kind == "cloth" else 0.0) * clampf(-q.y / 0.3, 0.0, 1.0)])
			if !reach.is_empty():
				var parent : int = _b[first].parent
				_under.append([limbs, reach, parent if kind == "cloth" else -1, skeleton.get_bone_global_rest(parent).affine_inverse() * at])


func _process(delta: float) -> void:
	if skeleton == null or !is_instance_valid(skeleton) or !skeleton.is_visible_in_tree():
		_live = false
		return
	var cam := get_viewport().get_camera_3d()
	var d := cam.global_position.distance_to(skeleton.global_position) if cam else 0.0
	_frame += 1
	if d > FAR and (_frame + get_instance_id()) % FAR_STEP != 0:
		return
	place(delta, on and d < NEAR)


## Puts every bone where it is after [param delta] seconds more.
func place(delta: float, swings: bool) -> void:
	var world := skeleton.global_transform
	var home := world.affine_inverse()
	if swings and (!_live or delta > 0.25 or world.origin.distance_to(_was) > JUMP):
		_live = false                       # (begins at rest)
	_was = world.origin
	var steps := clampi(ceili(delta / STEP), 1, 12)
	var dt := delta / steps
	for b in _b:
		var base := skeleton.get_bone_global_pose(b.parent)
		b.base = base
		b.top = base * (b.rest as Transform3D).origin
		var goal := Vector3.ZERO
		var out := Vector3.ZERO
		for l : Array in b.limbs:
			var g := skeleton.get_bone_global_pose(l[0])
			goal += (g * (l[2] as Vector3)) * float(l[1])
			out += (g.basis * (l[3] as Vector3)) * float(l[1])
		b.hem = goal
		b.out = out.normalized()
	if swings and !_under.is_empty():
		_push()
	for b in _b:
		var base : Transform3D = b.base
		var top : Vector3 = b.top
		var goal : Vector3 = b.hem
		var out : Vector3 = b.out
		var end := goal
		if swings:
			var h : Dictionary = b.kind
			var length : float = b.length
			var goal_w := world * goal
			var top_w := world * top
			var out_w := (world.basis * out).normalized()
			# Its own weight: straight down from the hinge, as far as the body is not in the way.
			if h.down > 0.0:
				var hang := top_w + Vector3.DOWN * length
				var to_hang : Vector3 = (hang - goal_w) * float(h.down)
				to_hang += out_w * maxf(-float(h.gap) - to_hang.dot(out_w), 0.0)
				goal_w += to_hang
			if !_live:
				b.at = goal_w
				b.v = Vector3.ZERO
				b.goal = goal_w
			var from : Vector3 = b.goal
			var goal_v := (goal_w - from) / maxf(delta, 1e-4)
			var x : Vector3 = b.at
			var v : Vector3 = b.v
			for s in steps:
				var g := from.lerp(goal_w, float(s + 1) / steps)
				var a : Vector3 = (g - x) * h.pull * h.pull - (v - goal_v) * 2.0 * h.rest * h.pull - v * h.air * h.pull
				v += a * dt
				x += v * dt
			var off := x - goal_w
			var side := out_w.cross((goal_w - top_w).normalized()).normalized()
			var o := off.dot(out_w)
			var t := off.dot(side)
			# (kept off the body, and within what cloth and hair can do)
			var o2 := clampf(o, -float(h.gap), float(h.out) * float(b.wide) * float(b.far) * length)
			var t2 := clampf(t, -float(h.side) * float(b.far) * length, float(h.side) * float(b.far) * length)
			if o2 != o:
				v -= out_w * (v - goal_v).dot(out_w)
			if t2 != t:
				v -= side * (v - goal_v).dot(side)
			if b.kind == HANGS.cloth:           # (what swings sideways goes round the leg, not through it)
				o2 = maxf(o2, absf(t2) * ROUND)
			x = goal_w + out_w * o2 + side * t2
			b.at = x
			b.v = v
			b.goal = goal_w
			end = home * x
		_aim(b, base, top, end)
	_live = swings


## What lies beneath lifts the hems: each bone hangs at least as far out as every point under it, and its neighbours come along.
func _push() -> void:
	for b in _b:
		b.lift = 0.0
		var o : Vector3 = b.out
		var up : Vector3 = (b.base as Transform3D).basis.y.normalized()
		o = (o - up * o.dot(up)).normalized()
		b.flat = o
		b.up = up
		b.side = o.cross(up)
		var g : Vector3 = b.hem - b.top
		b.angle = atan2(g.dot(o), -g.dot(up))
	for u in _under:
		var at := Vector3.ZERO
		for l : Array in u[0]:
			at += (skeleton.get_bone_global_pose(l[0]) * (l[2] as Vector3)) * float(l[1])
		var room := 0.0
		if u[2] >= 0:
			room = minf((skeleton.get_bone_global_pose(u[2]).affine_inverse() * at).distance_to(u[3]) * ROOM, MOST_ROOM)
		for r : Array in u[1]:
			var b := _b[r[0]]
			var q : Vector3 = at - b.top
			var deep := -q.dot(b.up)
			if deep < SHALLOW or absf(q.dot(b.side)) > 0.11 + maxf(deep - 0.35, 0.0) * 0.16 or q.length() > float(b.length) + 0.03:
				continue
			var need : float = atan2(q.dot(b.flat) + float(r[1]) + room * minf(deep / 0.2, 1.0), deep) - float(b.angle)
			if need > b.lift:
				b.lift = minf(need, MOST if b.wide == 1.0 else 0.08)
	for c in _chains:
		var lifts := []
		for i in int(c[1]):
			lifts.append(_b[c[0] + i].lift)
		for i in int(c[1]):
			for k in [i - 1, i + 1]:
				if c[2] or (k >= 0 and k < int(c[1])):
					_b[c[0] + i].lift = maxf(_b[c[0] + i].lift, float(lifts[posmod(k, c[1])]) * PULLS)
	for b in _b:
		if b.lift > 0.0:
			b.hem = b.top + (b.hem - b.top).rotated(b.side, b.lift)
			b.out = (b.out as Vector3).rotated(b.side, b.lift)


## Turns the bone so that its hem lies at [param end] (in the skeleton): the rest turned with the parent, then from where the hem would be to where it is.
func _aim(b: Dictionary, base: Transform3D, top: Vector3, end: Vector3) -> void:
	var r := base.basis * (b.rest as Transform3D).basis
	var was := -r.y.normalized()
	var to := end - top
	var long := to.length()
	if long < 0.01:
		return
	to /= long
	var q := Quaternion(was, to) if was.dot(to) > -0.999 else Quaternion.IDENTITY
	var local := (base.basis.inverse() * Basis(q) * r).get_rotation_quaternion()
	skeleton.set_bone_pose_rotation(b.i, local)
	skeleton.set_bone_pose_scale(b.i, Vector3(1.0, clampf(long / b.length, 0.75, 1.25), 1.0))


## How far the hems are from where they rest, the farthest (metres).
func away() -> float:
	var m := 0.0
	for b in _b:
		m = maxf(m, (b.at as Vector3).distance_to(b.goal))
	return m if _live else 0.0
