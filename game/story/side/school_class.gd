class_name SchoolClass
extends Node3D
## Class 3-2 of Yonghe High (WP-215, side_class): thirty pupils at their desks with their heads on their arms, and Pei-shan by the door. After every number of
## the register one of them lifts a hand and puts it down again. They stand up, they bow; they are nobody the dead can find as long as they are quiet.

const LOOKS : Array[StringName] = [&"character.pupil_girl", &"character.pupil_boy", &"character.pupil_boy2", &"character.pupil_girl", &"character.pupil_boy"]
const ARM := ["UpperArm.R", "LowerArm.R", "Wrist.R"]
const SPINE := ["Abdomen", "Torso", "Neck"]

var high : YongheHigh
var pupils : Array[HumanoidVisual] = []
var poses : Array[BodyPose] = []
var pei : HumanoidVisual
var standing := false
var raised := 0                       # hands gone up so far (tests)
var _down : Array[Dictionary] = []
var _up : Array[Dictionary] = []
var _hands := {}                      # pupil -> seconds into it


static func make(school: YongheHigh) -> SchoolClass:
	var c := SchoolClass.new()
	c.name = "Class32"
	c.high = school
	school.add_child(c)
	c._seat()
	return c


func _figure(look: StringName, at: Vector3, yaw: float) -> HumanoidVisual:
	var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
	v.catalog_id = look
	add_child(v)
	v.global_position = at
	v.global_rotation.y = yaw
	return v


func _seat() -> void:
	for k in 30:
		var d := high.desks[k]
		var v := _figure(LOOKS[(k * 7 + k / 6) % LOOKS.size()], d.origin + d.basis * Vector3(0, 0.0, 0.02), d.basis.get_euler().y)
		pupils.append(v)
		var p := BodyPose.new(v, &"sit", 0.2 + 0.13 * (k % 5))
		_nap(p, k)
		_down.append(p.keep(ARM))
		p.aim("UpperArm.R", "LowerArm.R", Vector3.UP * 0.86 + p.forward() * 0.42 + p.right() * 0.22)
		p.aim("LowerArm.R", "Wrist.R", Vector3.UP * 0.96 + p.forward() * 0.10 - p.right() * 0.06)
		p.aim("Wrist.R", "Middle1.R", Vector3.UP)
		_up.append(p.keep(ARM))
		p.blend(_down[k], _down[k], 1.0)
		poses.append(p)
	pei = _figure(&"character.pei_shan", Vector3(YongheHigh.ROOM_X.x + 1.15, YongheHigh.F2 + 0.012, YongheHigh.DOOR_FRONT.y + 0.35), PI * 0.5)
	pei.play(&"idle", 0.0)


## A head on two crossed arms on the desk, turned to one side.
func _nap(p: BodyPose, k: int) -> void:
	var f := p.forward()
	var r := p.right()
	var lean := 1.0 + 0.06 * sin(k * 2.3)
	p.bend("Abdomen", r, -17.0 * lean)
	p.bend("Torso", r, -21.0 * lean)
	p.bend("Chest", r, -13.0)
	for s : Array in [["L", -1.0], ["R", 1.0]]:
		p.aim("UpperArm." + s[0], "LowerArm." + s[0], f * 0.80 + Vector3.UP * -0.42 + r * float(s[1]) * 0.42)
		p.aim("LowerArm." + s[0], "Wrist." + s[0], f * (0.30 if s[0] == "L" else 0.12) - r * float(s[1]) * 0.95 + Vector3.UP * 0.05)
		p.aim("Wrist." + s[0], "Middle1." + s[0], f * 0.2 - r * float(s[1]) * 0.95)
	p.bend("Neck", r, -20.0)
	p.bend("Head", r, -22.0)
	var up := (p.sk.global_transform.basis.orthonormalized() * p.sk.get_bone_global_pose(p.sk.find_bone("Head")).basis.orthonormalized()).y.normalized()
	p.bend("Head", up, (58.0 if (k * 5) % 3 else -58.0) + 8.0 * sin(k * 1.7))


## Number [param n] (1 to 31): the hand of the one who sits there. Pei-shan is thirty-one.
func lift(n: int) -> void:
	if standing:
		return
	raised += 1
	if n >= 1 and n <= pupils.size():
		_hands[n - 1] = 0.0


func _process(delta: float) -> void:
	for k : int in _hands.keys():
		_hands[k] += delta
		var t : float = _hands[k]
		var w := smoothstep(0.0, 0.55, t) * (1.0 - smoothstep(1.25, 1.95, t))
		poses[k].blend(_down[k], _up[k], w)
		if t > 2.0:
			_hands.erase(k)


## Thirty-one chairs.
func stand() -> void:
	standing = true
	_hands.clear()
	for k in pupils.size():
		var v := pupils[k]
		_stand_one(v, 0.02 * (k % 9) + 0.05 * (k / 6))
	SideStory.sound(self, "res://assets/Audio/Story/chairs.ogg", Vector3(-88.4, YongheHigh.F2 + 0.4, 56.0), 6.0)


func _stand_one(v: HumanoidVisual, late: float) -> void:
	await get_tree().create_timer(late + 0.01).timeout
	if !is_instance_valid(v):
		return
	v.play(&"idle", 0.45)
	var tw := v.create_tween()
	tw.tween_property(v, "position", v.position - v.basis.z * 0.10, 0.5)


func bow() -> void:
	for v : HumanoidVisual in pupils + [pei]:
		_bow_one(v)
	await get_tree().create_timer(3.0).timeout


func _bow_one(v: HumanoidVisual) -> void:
	var p := BodyPose.new(v, &"idle", 0.3)
	var from := p.keep(SPINE + ["Head"])
	p.bend("Abdomen", p.right(), -20.0)
	p.bend("Torso", p.right(), -20.0)
	p.bend("Neck", p.right(), -12.0)
	var to := p.keep(SPINE + ["Head"])
	p.blend(from, to, 0.0)
	var tw := v.create_tween()
	tw.tween_method(func(k: float): p.blend(from, to, k), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(0.9)
	tw.tween_method(func(k: float): p.blend(from, to, k), 1.0, 0.0, 0.8).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): v.play(&"idle", 0.3))


## Pei-shan goes somewhere in the room, on foot.
func walk_pei(to: Vector3, look_at_: Vector3) -> void:
	var d := to - pei.global_position
	var secs := maxf(d.length() / 1.15, 0.1)
	pei.global_rotation.y = atan2(-d.x, -d.z)
	pei.play(&"walk", 0.2, 0.93)
	var tw := pei.create_tween()
	tw.tween_property(pei, "global_position", to, secs)
	await tw.finished
	pei.play(&"idle", 0.25)
	var l := look_at_ - to
	pei.global_rotation.y = atan2(-l.x, -l.z)
