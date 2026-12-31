extends "res://tools/qa/test_case.gd"
## QA_ARGS: --fixed-fps 60
## QA_TIMEOUT: 600
## WP-231: bodies on the ground, on a bare floor with a camera beside them: the foot that carries does not slide; on uneven ground each foot stands on what is under it; a blow
## lands when the attack says it does; one who walks is hit and goes on walking; a body falls where there is room, not through a wall, and lies along a slope.
## (Measured in full and filmed: tools/qa/visual/motion_lab.gd; the clips against the floor: ground_audit.gd.)

const DT := 1.0 / 60.0

var cam : Camera3D


func _block(size: Vector3, at: Vector3, tilt := 0.0) -> StaticBody3D:
	var s := StaticBody3D.new()
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	(c.shape as BoxShape3D).size = size
	s.add_child(c)
	s.position = at
	s.rotation.x = tilt
	add_child(s)
	return s


func _somebody(entry: String, at: Vector3) -> HumanoidCharacter:
	var b := CharacterBody3D.new()
	b.position = at
	add_child(b)
	var h := (load("res://game/characters/humanoid/humanoid_character.tscn") as PackedScene).instantiate() as HumanoidCharacter
	h.catalog_id = StringName(entry)
	b.add_child(h)
	return h


func _soles(h: HumanoidCharacter) -> Array:
	var sk := h.visual.skeleton()
	var out := []
	for n : String in ["Foot.L", "Foot.R"]:
		var b := sk.find_bone(n)
		var t := sk.global_transform * sk.get_bone_global_pose(b)
		var rest := sk.global_transform * sk.get_bone_global_rest(b)
		var fwd := sk.global_transform.basis.z.normalized()
		var ankle := (rest.origin - sk.global_position).y
		var inv := rest.affine_inverse()
		out.append([t * (inv * (rest.origin - fwd * 0.05 - Vector3(0, ankle, 0))), t * (inv * (rest.origin + fwd * 0.13 - Vector3(0, ankle, 0)))])
	return out


func _go(h: HumanoidCharacter, v: float, secs: float, log_ := []) -> void:
	var b := h.get_parent() as CharacterBody3D
	for i in int(secs * 60.0):
		b.velocity = -b.global_transform.basis.z * v
		b.global_position += b.velocity * DT
		cam.global_position = b.global_position + Vector3(3.0, 1.0, 0)
		await get_tree().physics_frame
		await get_tree().process_frame
		log_.append(_soles(h))


func _slip(log_: Array) -> float:
	var slips := []
	for i in range(1, log_.size()):
		var best := 1e9
		var s := 0.0
		for f in 2:
			for k in 2:
				var p : Vector3 = log_[i][f][k]
				if p.y < best:
					best = p.y
					s = Vector2(p.x - log_[i - 1][f][k].x, p.z - log_[i - 1][f][k].z).length() * 60.0
		if best < 0.06:
			slips.append(s)
	slips.sort()
	return slips[slips.size() / 2] if slips.size() else INF


func _bone(h: HumanoidCharacter, n: String) -> Vector3:
	var sk := h.visual.skeleton()
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(n)).origin


func run() -> void:
	_block(Vector3(200, 1, 200), Vector3(0, -0.5, 0))
	cam = Camera3D.new()
	add_child(cam)
	cam.make_current()
	await _walking()
	await _smoothly()
	await _uneven()
	await _blows()
	await _falling()


func _walking() -> void:
	var said := []
	var ok := true
	for q : Array in [["character.infected_base", 0.9], ["character.penglai_guard", 1.4], ["character.kao", 1.2], ["character.infected_runner", 5.4]]:
		var h := _somebody(q[0], Vector3(20, 0, 0))
		await frames(5)
		await _go(h, q[1], 1.2)
		var log_ := []
		await _go(h, q[1], 2.0, log_)
		var s := _slip(log_) / float(q[1]) * 100.0
		said.append("%s %.0f %%" % [String(q[0]).get_slice(".", 1), s])
		ok = ok and h.ground != null and h.ground.weight > 0.9 and s < 16.0
		h.get_parent().queue_free()
		await frames(2)
	check(ok, "the foot that carries stays where it is, at the speeds they go: slips by %s of the way" % ", ".join(said))


func _knee(h: HumanoidCharacter, s: String) -> float:
	var sk := h.visual.skeleton()
	var a := sk.get_bone_global_pose(sk.find_bone("UpperLeg." + s)).origin
	var k := sk.get_bone_global_pose(sk.find_bone("LowerLeg." + s)).origin
	return rad_to_deg((k - a).angle_to(sk.get_bone_global_pose(sk.find_bone("Foot." + s)).origin - k))


## KI-087: a foot held too long and then set after the body slips by nothing, and looks bad. So: how suddenly feet and knees change their speed, with the feet placed and without; no step made to catch
## up with a body that goes straight on; the knee where the clip has it.
func _smoothly() -> void:
	var rough := []
	var said := []
	for q : Array in [["character.infected_base", 0.45], ["character.infected_base", 0.9], ["character.infected_base", 3.2], ["character.infected_dress", 0.6], ["character.kao", 0.6], ["character.kao", 1.2],
			["character.penglai_guard", 1.4], ["character.ah_hui", 1.2], ["character.zhen", 1.6]]:
		var jumps := []
		for placed : bool in [false, true]:
			BodyGround.enabled = placed
			var h := _somebody(q[0], Vector3(20, 0, 0))
			await frames(5)
			h.ground.watch = true
			await _go(h, q[1], 1.2)
			var steps := h.ground.steps
			var log_ := []
			var knees := []
			var off := 0.0
			for i in 150:
				await _go(h, q[1], DT * 1.01, log_)
				knees.append([_knee(h, "L"), _knee(h, "R")])
				off = maxf(off, maxf(absf(h.ground.knees[0]), absf(h.ground.knees[1])) if placed else 0.0)
			var foot := []
			var knee := []
			for i in range(2, log_.size()):
				for f in 2:
					foot.append(((log_[i][f][0] - log_[i - 1][f][0]) - (log_[i - 1][f][0] - log_[i - 2][f][0])).length() * 60.0)
					knee.append(absf(knees[i][f] - 2.0 * knees[i - 1][f] + knees[i - 2][f]) * 60.0)
			foot.sort()
			knee.sort()
			jumps.append([foot[int(foot.size() * 0.98)], knee[int(knee.size() * 0.98)]])
			if placed:
				var name_ := "%s at %.2f" % [String(q[0]).get_slice(".", 1), q[1]]
				said.append("%s %.2f (%.2f)" % [name_, jumps[1][0], jumps[0][0]])
				if h.ground.steps != steps:
					rough.append("%s: %d steps to catch up" % [name_, h.ground.steps - steps])
				if off > 12.0:
					rough.append("%s: a knee %.0f degrees off the clip" % [name_, off])
				if jumps[1][0] > jumps[0][0] * 1.25 + 0.15 or jumps[1][1] > jumps[0][1] * 1.4 + 60.0:
					rough.append("%s: jumps of %.2f m/s and %.0f deg/s, the clip alone %.2f and %.0f" % [name_, jumps[1][0], jumps[1][1], jumps[0][0], jumps[0][1]])
			h.get_parent().queue_free()
			await frames(2)
	BodyGround.enabled = true
	check(rough.is_empty(), "who goes straight on goes as smoothly as his clip, no step made to catch up; sudden changes of a foot's speed (the clip alone), m/s: %s %s" % [", ".join(said), rough])


func _uneven() -> void:
	# His left foot on a kerb of 14 cm, the right on the street.
	var kerb := _block(Vector3(1.0, 0.14, 2.0), Vector3(-0.5, 0.07, 30))
	var h := _somebody("character.kao", Vector3(0, 0, 30))
	await frames(5)
	await _go(h, 0.0, 1.5)
	var s := _soles(h)
	var hs := [minf(s[0][0].y, s[0][1].y), minf(s[1][0].y, s[1][1].y)]
	hs.sort()
	check(absf(hs[0]) < 0.035 and absf(hs[1] - 0.14) < 0.035, "one foot on the kerb, one on the street: soles at %.3f and %.3f m (0 and 0.14)" % hs)
	h.get_parent().queue_free()
	kerb.queue_free()
	await frames(2)


func _blows() -> void:
	var h := _somebody("character.infected_base", Vector3(0, 0, 60))
	await frames(5)
	await _go(h, 0.0, 0.5)
	var strikes : Dictionary = h.visual.entry().get("strikes", {})
	var said := []
	var ok := !strikes.is_empty()
	for lands : float in [0.4, 0.7]:
		h.play_action(&"attack_1", lands)
		var pace : float = h.tree.get(HumanoidCharacter.PARAM_ACTION_SPEED)
		var at := float(strikes.get("attack_1", 0.0)) / pace
		said.append("%.2f s for %.2f" % [at, lands])
		ok = ok and (absf(at - lands) < 0.02 or is_equal_approx(pace, 0.5) or is_equal_approx(pace, 2.2))
		await _go(h, 0.0, 1.6)
	check(ok, "a blow lands when it is to: %s" % ", ".join(said))
	# Hit while walking: the legs go on.
	await _go(h, 0.9, 1.0)
	h.play_action(&"hit")
	var log_ := []
	await _go(h, 0.9, 0.7, log_)
	check(_slip(log_) < 0.9 * 0.25, "hit while he walks: his legs go on (slip %.2f m/s at 0.9)" % _slip(log_))
	h.get_parent().queue_free()
	await frames(2)


func _falling() -> void:
	# On his back with a wall 60 cm behind him.
	var wall := _block(Vector3(8, 3, 0.2), Vector3(0, 1.5, 90.7))
	var h := _somebody("character.infected_base", Vector3(0, 0, 90))
	await frames(5)
	await _go(h, 0.0, 0.5)
	h.die(0)
	await _go(h, 0.0, 2.6)
	var worst := -INF
	for n : String in ["Head", "Chest", "Foot.L", "Foot.R"]:
		worst = maxf(worst, _bone(h, n).z)
	check(worst < 90.62 and _bone(h, "Head").y < 0.45, "he falls where there is room: nothing of him beyond the wall (%.2f, the wall at 90.60), his head at %.2f m" % [worst, _bone(h, "Head").y])
	h.get_parent().queue_free()
	wall.queue_free()
	# Beside a row of parked scooters, however he stands: he lies along it, not in it, nor tilted on one (WP-237: a thin line found the gaps between them).
	var row := []
	for i in 6:
		row.append(_block(Vector3(0.5, 0.95, 1.7), Vector3((i - 2.5) * 0.9, 0.62, 100.0)))
	var fallen := []
	for v : int in [0, 2]:
		for k in 8:
			var f := _somebody("character.infected_base", Vector3(0.45, 0, 101.1))
			f.get_parent().collision_layer = 0
			f.get_parent().rotation.y = TAU * k / 8.0
			fallen.append([f, v])
	await frames(5)
	for f : Array in fallen:
		f[0].die(f[1])
	await frames(150)
	var deep := 0.0
	var tilt := 0.0
	for f : Array in fallen:
		tilt = maxf(tilt, (f[0] as HumanoidCharacter).visual.basis.y.angle_to(Vector3.UP))
		for n : String in ["Head", "Chest", "Body", "LowerLeg.L", "LowerLeg.R", "Foot.L", "Foot.R"]:
			for r : StaticBody3D in row:
				var d := Vector3(0.25, 0.475, 0.85) - (_bone(f[0], n) - r.position).abs()
				deep = maxf(deep, minf(d.x, minf(d.y + 0.15, d.z)))
		f[0].get_parent().queue_free()
	check(deep < 0.13 and tilt < 0.05, "sixteen who fall beside parked scooters lie beside them: %.2f m in one at most, tilted by %.2f" % [deep, tilt])
	for r : StaticBody3D in row:
		r.queue_free()
	# On a slope of 20 degrees that rises behind him.
	var up := deg_to_rad(20.0)
	var slope := _block(Vector3(6, 0.2, 8), Vector3(0, 0, 120), -up)
	await frames(3)
	var hit := get_viewport().world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0, 5, 120), Vector3(0, -5, 120), 1))
	h = _somebody("character.infected_base", hit.position)
	await frames(5)
	await _go(h, 0.0, 0.5)
	h.die(0)
	await _go(h, 0.0, 2.6)
	var off := []
	for n : String in ["Head", "Chest", "Body"]:
		var p := _bone(h, n)
		var g := get_viewport().world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 2, 0), p - Vector3(0, 3, 0), 1))
		off.append(p.y - g.position.y if !g.is_empty() else INF)
	check(off.min() > -0.02 and off.max() < 0.42, "on a slope he lies along it: head, chest and hips %.2f, %.2f, %.2f m over the ground" % off)
	h.get_parent().queue_free()
	slope.queue_free()
	# A big one, head first down a steep stair (KI-096: he lay level in the air: his head's step was too far down to be found) ...
	var steps_ : Array = []
	for i in 24:
		steps_.append(_block(Vector3(6, 6.0, 0.3), Vector3(0, -3.0 - 0.175 * i, 150.15 + 0.3 * i)))
	h = _somebody("character.infected_base", Vector3(0, -0.35, 150.75))
	h.model_scale = 1.2
	h._apply_variant()
	await frames(5)
	await _go(h, 0.0, 0.5)
	h.die(0)
	await _go(h, 0.0, 2.6)
	off = []
	for n : String in ["Head", "Chest", "Body"]:
		var p := _bone(h, n)
		var g := get_viewport().world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 2, 0), p - Vector3(0, 6, 0), 1))
		off.append(p.y - g.position.y if !g.is_empty() else INF)
	check(off.min() > -0.05 and off.max() < 0.6, "a big one lies along a steep stair: head, chest and hips %.2f, %.2f, %.2f m over the steps" % off)
	h.get_parent().queue_free()
	# ... and whichever way he stood on it: across the stair he leans with it, not against it, and his hands lie on the steps (WP-238: a whole arm lay 60 cm deep in them).
	fallen = []
	for v in 3:
		for k in 8:
			var f := _somebody("character.infected_base", Vector3(-2.7 + 0.24 * fallen.size(), -1.4, 152.55))
			f.get_parent().collision_layer = 0
			f.get_parent().rotation.y = TAU * k / 8.0
			fallen.append([f, v])
	await frames(5)
	for f : Array in fallen:
		f[0].die(f[1])
	await frames(210)
	deep = 0.0
	var who := ""
	for f : Array in fallen:
		var sk := (f[0] as HumanoidCharacter).visual.skeleton()
		for b in sk.get_bone_count():
			var p := sk.global_transform * sk.get_bone_global_pose(b).origin
			var g := get_viewport().world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.7, 0), p - Vector3(0, 2, 0), 1))
			if !g.is_empty() and g.position.y - p.y > deep:
				deep = g.position.y - p.y
				who = "%s, fall %d, turned %d" % [sk.get_bone_name(b), f[1], roundi(rad_to_deg(f[0].get_parent().rotation.y))]
		f[0].get_parent().queue_free()
	check(deep < 0.10, "twenty-four who fall on a stair every way lie on the steps, not in them: %.2f m deep at most (%s)" % [deep, who])
	for s in steps_:
		s.queue_free()
	# ... and level at the edge of a platform, though there is ground 1.2 m further down.
	var edge := _block(Vector3(6, 0.4, 4), Vector3(0, -0.2, 178.9))         # (ends at 180.9)
	var bed := _block(Vector3(6, 0.4, 8), Vector3(0, -1.4, 184.9))
	h = _somebody("character.infected_base", Vector3(0, 0, 179.9))
	await frames(5)
	await _go(h, 0.0, 0.5)
	h.die(0)
	await _go(h, 0.0, 2.6)
	check(absf(_bone(h, "Head").y - _bone(h, "Body").y) < 0.3, "at a platform's edge he lies level: head %.2f, hips %.2f" % [_bone(h, "Head").y, _bone(h, "Body").y])
	h.get_parent().queue_free()
	edge.queue_free()
	bed.queue_free()
