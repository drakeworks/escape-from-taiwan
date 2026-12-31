extends "res://tools/qa/test_case.gd"
## QA_ARGS: --fixed-fps 60
## WP-235: skirts, coats, aprons and long hair hang on bones of their own, follow late, come to rest, stay off the legs, cost little, and are still far from the camera.

const CLOTH := ["a_zhu", "ah_hui", "bride", "bride_rain", "dr_lin", "inf_dress", "inf_patient", "inf_vendor", "kuei", "mother", "mrs_yeh"]
const HAIR := ["ting", "inf_dress", "lulu", "neighbour_woman", "maya", "pei_shan", "watch_woman"]

var cam : Camera3D


func _visual(who: String) -> HumanoidVisual:
	var v := HumanoidVisual.new()
	v.catalog_id = preload("res://tools/qa/visual/swing_film.gd")._id(who)
	add_child(v)
	return v


func _go(v: HumanoidVisual, clip: String, n: int, speed: float) -> float:
	v.play(StringName(clip), 0.2)
	var far := 0.0
	for i in n:
		v.global_position += Vector3.BACK * speed / 60.0
		cam.global_position = v.global_position + Vector3(0, 1, 3)
		await get_tree().process_frame
		far = maxf(far, v.swing.away())
	return far


func run() -> void:
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	var lacking := []
	var stiff := []
	var restless := []
	var wild := []
	var cost := 0.0
	for who : String in CLOTH + HAIR:
		var v := _visual(who)
		var sw := v.swing
		var cloth : bool = sw != null and sw._b.any(func(b: Dictionary) -> bool: return b.kind == BodySwing.HANGS.cloth)
		var hair : bool = sw != null and sw._b.any(func(b: Dictionary) -> bool: return b.kind != BodySwing.HANGS.cloth)
		if sw == null or (CLOTH.has(who) and !cloth) or (HAIR.has(who) and !hair):
			lacking.append(who)
			v.queue_free()
			continue
		await _go(v, "idle", 20, 0.0)
		var far := await _go(v, "run", 50, 3.6)
		if far < 0.02:
			stiff.append(who)
		if far > 0.6:
			wild.append([who, far])
		await _go(v, "idle", 150, 0.0)
		# (the living stand still: their hems are at rest; the infected sway, and their hems with them)
		if sw.away() > (0.004 if !who.begins_with("inf") else 0.06):
			restless.append([who, sw.away()])
		var t := Time.get_ticks_usec()
		for i in 30:
			sw.place(1.0 / 60.0, true)
		cost = maxf(cost, (Time.get_ticks_usec() - t) / 30000.0)
		for b in sw._b:
			var q := sw.skeleton.get_bone_pose_rotation(b.i)
			if !q.is_finite() or !q.is_normalized():
				wild.append([who, q])
		v.queue_free()
		await get_tree().process_frame
	check(lacking.is_empty(), "%d people have bones for what hangs on them (not: %s)" % [CLOTH.size() + HAIR.size() - 1, lacking])
	check(stiff.is_empty() and wild.is_empty(), "all of it swings as they run, and not wildly (stiff %s, wild %s)" % [stiff, wild])
	check(restless.is_empty(), "two and a half seconds after they stop it hangs still (not: %s)" % [restless])
	check(cost < 3.0, "a body costs %.2f ms at most" % cost)

	# Off the legs: the thigh of one who runs in a coat is never in front of the front's own bones.
	var v := _visual("a_zhu")
	var sw := v.swing
	await _go(v, "idle", 20, 0.0)
	v.play(&"run", 0.2)
	var through := 0.0
	for i in 60:
		v.global_position += Vector3.BACK * 0.06
		cam.global_position = v.global_position + Vector3(0, 1, 3)
		await get_tree().process_frame
		sw.place(0.0001, true)
		for b in sw._b:
			if b.kind == BodySwing.HANGS.cloth:
				var tip : Vector3 = sw.skeleton.get_bone_global_pose(b.i) * Vector3(0, -b.length, 0)
				# (as far out as the limbs beneath ask for, or further)
				through = maxf(through, ((b.hem as Vector3) - tip).dot(b.out))
	check(through < 0.02, "a leg lifts the coat, it does not go through it (%.3f m at most)" % through)

	# Falling, and set down elsewhere.
	await _go(v, "death_1", 150, 0.0)
	var well := true
	for b in sw._b:
		well = well and sw.skeleton.get_bone_pose_rotation(b.i).is_finite() and (sw.skeleton.get_bone_global_pose(b.i) * Vector3(0, -b.length, 0)).length() < 2.5
	check(well and sw.away() < 0.05, "one who has fallen has a coat that lies still (%.3f m)" % sw.away())
	v.global_position += Vector3(40, 0, 0)
	cam.global_position = v.global_position + Vector3(0, 1, 3)
	await frames(2)
	check(sw.away() < 0.05, "set down elsewhere it does not fly after him (%.3f m)" % sw.away())
	# Far from the camera.
	cam.global_position = v.global_position + Vector3(0, 1, 40)
	await frames(10)
	check(sw.away() == 0.0, "far away nothing swings")
	v.queue_free()
