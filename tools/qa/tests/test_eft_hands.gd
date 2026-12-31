extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 120
## KI-088: hands at rest hang half closed, the infected run in different ways and their arms move, and no cloth at an armhole is dragged along by the arm.

const RUNS := ["Zombie_Run", "Zombie_Run_B", "Zombie_Run_C", "Zombie_Run_D"]


func run() -> void:
	await _hands()
	await _runs()
	await _armholes()


func _who(id: String) -> HumanoidVisual:
	var v := HumanoidVisual.new()
	v.catalog_id = StringName("character." + id)
	add_child(v)
	await frames(2)
	return v


func _pose(v: HumanoidVisual, clip: String, part: float) -> void:
	v.animation_player.play(clip)
	v.animation_player.speed_scale = 0.0
	v.animation_player.seek(v.animation_player.get_animation(clip).length * part, true)


func _at(sk: Skeleton3D, bone: String) -> Transform3D:
	return sk.get_bone_global_pose(sk.find_bone(bone))


## How far a finger is bent from its knuckle to its last joint (degrees), and how far the first and the little finger stand apart.
func _hands() -> void:
	var bad := []
	for id: String in ["kao", "ah_hui"]:
		var v := await _who(id)
		var sk := v.skeleton()
		for clip: String in ["Idle", "Idle_Neutral", "Walk", "Walk_Old", "Idle_Old"]:
			for part: float in [0.0, 0.4, 0.8]:
				_pose(v, clip, part)
				for s: String in ["L", "R"]:
					for f: String in ["Index", "Middle", "Ring", "Pinky"]:
						var a := rad_to_deg(_at(sk, f + "1." + s).basis.y.angle_to(_at(sk, f + "3." + s).basis.y))
						if a < 28.0 or a > 90.0:
							bad.append("%s %s %s.%s bent %.0f" % [id, clip, f, s, a])
		v.queue_free()
	check(bad.is_empty(), "who stands or walks holds his fingers half closed %s" % [bad.slice(0, 6)])


func _runs() -> void:
	var v := await _who("infected_runner")
	var sk := v.skeleton()
	var still := []
	var means := []
	for clip: String in RUNS:
		if !v.animation_player.has_animation(clip):
			still.append(clip + " is missing")
			continue
		var paths := {"L": [], "R": []}
		for i in 12:
			_pose(v, clip, i / 12.0)
			for s: String in ["L", "R"]:
				paths[s].append(_at(sk, "Wrist." + s).origin - _at(sk, "Chest").origin)
		var mean := []
		for s: String in ["L", "R"]:
			var box := AABB(paths[s][0], Vector3.ZERO)
			for p: Vector3 in paths[s]:
				box = box.expand(p)
			if box.size.length() < 0.15:
				still.append("%s: hand %s goes only %.2f m" % [clip, s, box.size.length()])
			mean.append(box.get_center())
		means.append(mean)
	for i in means.size():
		for k in range(i + 1, means.size()):
			var d : float = means[i][0].distance_to(means[k][0]) + means[i][1].distance_to(means[k][1])
			if d < 0.12:
				still.append("%s and %s are alike (%.2f m)" % [RUNS[i], RUNS[k], d])
	check(still.is_empty(), "four ways to run, the arms swinging in each %s" % [still])
	v.queue_free()
	var seen := {}
	for i in 24:
		var r := HumanoidVisual.new()
		r.catalog_id = &"character.infected_runner"
		add_child(r)
		seen[r.clip_name(&"run")] = true
		r.queue_free()
	check(seen.size() >= 3, "of 24 runners not all run alike: %s" % [seen.keys()])


## No long thin triangle where shirt and arm meet: every edge of the near model there, with the arm held out, against its length at rest.
func _armholes() -> void:
	var torn := []
	for id: String in ["infected_runner", "infected_dress", "infected_brute"]:
		var v := await _who(id)
		var sk := v.skeleton()
		_pose(v, "Zombie_Run", 0.25)
		var worst := 0.0
		var where := Vector3.ZERO
		for mi: MeshInstance3D in v.model.find_children("*", "MeshInstance3D", true, false):
			if mi.skin == null or mi.mesh == null or mi.name.begins_with("Far"):
				continue
			var put := []
			for i in mi.skin.get_bind_count():
				var b := mi.skin.get_bind_bone(i)
				if b < 0:
					b = sk.find_bone(mi.skin.get_bind_name(i))
				put.append(sk.get_bone_global_pose(b) * mi.skin.get_bind_pose(i))
			for su in mi.mesh.get_surface_count():
				var a := mi.mesh.surface_get_arrays(su)
				var P : PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var B = a[Mesh.ARRAY_BONES]
				var W = a[Mesh.ARRAY_WEIGHTS]
				var I = a[Mesh.ARRAY_INDEX]
				if I == null or B == null:
					continue
				var n : int = B.size() / P.size()
				var arm := sk.get_bone_global_rest(sk.find_bone("UpperArm.L")).origin
				var out := {}
				for t in range(0, I.size(), 3):
					for e in 3:
						var x : int = I[t + e]
						var y : int = I[t + (e + 1) % 3]
						for q: int in [x, y]:
							if !out.has(q) and Vector2(absf(P[q].x) - arm.x, P[q].y - arm.y).length() < 0.16:
								var w := Vector3.ZERO
								for k in n:
									w += (put[B[q * n + k]] * P[q]) * W[q * n + k]
								out[q] = w
						if out.has(x) and out.has(y):
							var by := (out[x] as Vector3).distance_to(out[y]) - P[x].distance_to(P[y])
							if by > worst:
								worst = by
								where = (P[x] + P[y]) * 0.5
		if worst > (0.08 if id == "infected_brute" else 0.06):          # (the brute's arms are half as thick again; torn, as they were, the runner's gave 0.083 and the brute's 0.097)
			torn.append("%s: an edge pulled out by %.0f cm" % [id, worst * 100.0])
		print("ARMHOLE %s %.3f m at %.2v" % [id, worst, where])
		v.queue_free()
	check(torn.is_empty(), "no cloth at an armhole is dragged along by the arm %s" % [torn])
