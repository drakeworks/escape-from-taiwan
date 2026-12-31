class_name ZhenArms
extends Node3D
## WP-218, WP-220: Zhen's two arms as he sees them (assets/powers/arm_r.glb, arm_l.glb: a bone in every joint of every finger), what he wears on them, and how one is
## set: the wrist's place, the hand's turn, the fingers, the elbow. PowerHands moves them through the powers; FPArms closes them round what he holds.

const CHAINS := [&"Index", &"Middle", &"Ring", &"Little", &"Thumb"]

var player : Node3D
var arms := {}                     # side (1 right, -1 left) -> {root, skel, bones, rest}
## What shows on them now (Clothing.look).
var look := {"sleeve": Clothing.SHIRT, "forearm": Clothing.SKIN, "hand": Clothing.SKIN}
var _lcd : ShaderMaterial
var _clock_left := 0.0
var _env : Node


## Puts both arms under this node, named ArmR and ArmL.
func build() -> void:
	for side in [1, -1]:
		var root := PowerThings.model("arm_r" if side > 0 else "arm_l", true)
		root.name = "ArmR" if side > 0 else "ArmL"
		add_child(root)
		var skel := root.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var bones := {}
		var rest := {}
		for i in skel.get_bone_count():
			bones[StringName(skel.get_bone_name(i))] = i
			rest[StringName(skel.get_bone_name(i))] = skel.get_bone_rest(i).basis
		arms[side] = {"root": root, "skel": skel, "bones": bones, "rest": rest}
		part(side, "SleeveLong").visible = false
	var w := part(-1, "Watch")
	for s in w.mesh.get_surface_count():
		if w.mesh.surface_get_material(s).resource_name == "lcd":
			_lcd = ShaderMaterial.new()
			_lcd.shader = load("res://game/systems/powers/fx/watch.gdshader")
			w.set_surface_override_material(s, _lcd)


## Hand, Forearm, Sleeve, SleeveLong; Watch (left), Bandage (right).
func part(side: int, n: String) -> MeshInstance3D:
	return arms[side].root.find_child(n, true, false) as MeshInstance3D


#region What he wears
## Colours the arms by what Zhen has on (Clothing.look): a long sleeve hides the forearm, the watch and the bandage; gloves cover the skin.
func dress() -> void:
	if player:
		look = Clothing.look(player)
	var l := look
	var long : bool = l.forearm != Clothing.SKIN
	for side in arms:
		var root := arms[side].root as Node3D
		for n in ["Sleeve", "SleeveLong"]:
			var mi := root.find_child(n, true, false) as MeshInstance3D
			mi.visible = (n == "SleeveLong") == long
			_tint(mi, &"cloth", l.sleeve, false, l.get("sleeve_rough", 0.92))
		(root.find_child("Forearm", true, false) as Node3D).visible = !long
		_tint(root.find_child("Hand", true, false) as MeshInstance3D, &"hand", l.hand if l.hand != Clothing.SKIN else Color.WHITE, l.hand != Clothing.SKIN, l.get("hand_rough", 0.9), l.get("knit", 0.0))
	(arms[-1].root.find_child("Watch", true, false) as Node3D).visible = !long
	(arms[1].root.find_child("Bandage", true, false) as Node3D).visible = !long and bitten()


## In the story he has been bitten, and the bandage hides it.
func bitten() -> bool:
	if GameMode.is_free_roam() or player == null:
		return false
	var inf := player.get_node_or_null(^"Infection")
	return inf != null and bool(inf.get("enabled"))


func _tint(mi: MeshInstance3D, key: StringName, c: Color, plain := false, dull := 0.9, knit := 0.0) -> void:
	var m := PowerThings.material(key, true).duplicate() as ShaderMaterial
	m.set_shader_parameter(&"tint", c)
	if plain:                       # gloves: their own colour, the hand's shape
		m.set_shader_parameter(&"paint", null)
		m.set_shader_parameter(&"relief_by", 0.35)
		m.set_shader_parameter(&"rough", null)
		m.set_shader_parameter(&"rough_by", dull)
		m.set_shader_parameter(&"knit", knit)
		m.set_shader_parameter(&"through", Color.BLACK)
	elif key == &"cloth":
		m.set_shader_parameter(&"rough_by", dull)
	mi.set_surface_override_material(0, m)
#endregion


## The watch goes with the game's clock.
func tick(delta: float) -> void:
	_clock_left -= delta
	if _clock_left <= 0.0 and _lcd:
		_clock_left = 0.5
		_tell_time()


func _tell_time() -> void:
	if _env == null or !is_instance_valid(_env):
		_env = get_tree().get_first_node_in_group(&"environment_controller")
	var h : float = float(_env.get("time_of_day")) if _env and _env.get("time_of_day") != null else 2.75
	_lcd.set_shader_parameter(&"minutes", int(fposmod(h, 24.0) * 60.0))
	_lcd.set_shader_parameter(&"beat", 1.0 if int(Time.get_ticks_msec() / 500) % 2 == 0 else 0.0)


static func _mirror(x: Transform3D) -> Transform3D:
	var m := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1))
	return Transform3D(m * x.basis * m, Vector3(-x.origin.x, x.origin.y, x.origin.z))


## Sets one arm: the wrist at [param at], the hand turned by [param b], the forearm from its elbow, the fingers. Written for a right arm, mirrored for the left.
func _set_arm(side: int, at: Vector3, b: Basis, fingers: Array, elbow: Vector3, yaw: float) -> void:
	var arm : Dictionary = arms[side]
	var skel := arm.skel as Skeleton3D
	var bones : Dictionary = arm.bones
	var rest : Dictionary = arm.rest
	var h := Transform3D(b, at)
	var mirrored := side < 0 and elbow != Vector3.INF        # the stool's grips are already the left hand's own
	if mirrored:
		h = _mirror(h)
	var e := Vector3(elbow.x * side, elbow.y, elbow.z)
	if elbow == Vector3.INF:                                 # on the stool: the arms hang from it towards him
		e = h.origin + (h.basis.z * 0.6 + Vector3.DOWN * 0.5 + (h.origin * Vector3(-1, 0, -1)).normalized() * 0.45).normalized() * 0.3
	var z := (e - h.origin).normalized()
	var up := (h.basis.y * 0.8 + Vector3(0.12 * side, 0.4, 0.0)).normalized()
	var x := up.cross(z).normalized()
	var fore := Basis(x, z.cross(x), z)
	skel.set_bone_pose_position(bones[&"Forearm"], h.origin)
	skel.set_bone_pose_rotation(bones[&"Forearm"], fore.get_rotation_quaternion())
	skel.set_bone_pose_rotation(bones[&"Hand"], (fore.inverse() * h.basis).get_rotation_quaternion())
	for i in 5:
		var f : Array = fingers[i]
		for j in 3:
			var n := StringName("%s%d" % [CHAINS[i], j + 1])
			var q : Basis = rest[n]
			if j == 0:
				q = q * Basis(Vector3.UP, deg_to_rad(f[3] * side))
			q = q * Basis(Vector3.RIGHT, deg_to_rad(-f[j]))
			if j == 0 and f[4] != 0:
				q = q * Basis(Vector3.BACK, deg_to_rad(f[4] * side))
			skel.set_bone_pose_rotation(bones[n], q.get_rotation_quaternion())
	arm.hand = h
