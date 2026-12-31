extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 200
## WP-203 (KI-072): whoever has a rifle has both hands on it, standing, walking, running, aiming, shooting and hit; the barrel looks ahead when it
## is aimed and at the ground when it is not; a guard takes it to the shoulder when it fights. Nobody passes through a T-pose on the way to a blow.
const WHO := ["character.penglai_guard", "character.ko", "character.port_guard", "character.crew_guard"]
const HELD := ["idle", "walk", "run", "aim", "aim_walk", "attack_1", "hit", "stagger"]
const GRIP := Vector3(0.0, 0.08, 0.0)      # in the packs' measure: the pistol grip's middle
const FORE := Vector3(1.25, 0.46, 0.0)     # the handguard's underside


func _bone(sk: Skeleton3D, n: String) -> Transform3D:
	var i := sk.find_bone(n)
	return sk.global_transform * sk.get_bone_global_pose(i if i >= 0 else sk.find_bone(n.replace(".", "_")))


## The palm's middle: from the wrist most of the way to the knuckles.
func _palm(sk: Skeleton3D, side: String) -> Vector3:
	return _bone(sk, "Wrist." + side).origin.lerp(_bone(sk, "Middle2." + side).origin, 0.66)


func run() -> void:
	var root := Node3D.new()
	get_tree().root.add_child(root)
	get_tree().current_scene = root
	for id : String in WHO:
		var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
		v.catalog_id = StringName(id)
		root.add_child(v)
		await frames(2)
		var sk := v.skeleton()
		var bad := []
		var worst := Vector2.ZERO
		check(v.held != null and v.muzzle() != null, "%s has a rifle with a muzzle" % id)
		if v.held == null:
			continue
		for clip : String in HELD:
			var n := v.clip_name(StringName(clip))
			if !v.animation_player.has_animation(n):
				bad.append("no clip for %s" % clip)
				continue
			v.animation_player.play(n)
			for k in 5:
				v.animation_player.seek(v.animation_player.get_animation(n).length * k / 4.0 * 0.98, true)
				await frames(1)
				var g := v.held.global_transform
				var r := _palm(sk, "R").distance_to(g * GRIP)
				var l := _palm(sk, "L").distance_to(g * FORE)
				worst = Vector2(maxf(worst.x, r), maxf(worst.y, l))
				if r > 0.07 or l > 0.09:
					bad.append("%s at %d/4: right %.2f, left %.2f" % [clip, k, r, l])
				var dir := (g.basis * Vector3.RIGHT).normalized()
				var ahead := dir.dot((v.global_transform.basis * Vector3.FORWARD).normalized())
				if clip in ["aim", "aim_walk", "attack_1"] and ahead < 0.985:
					bad.append("%s at %d/4 looks aside (%.2f)" % [clip, k, ahead])
				if clip in ["idle", "walk"] and dir.y > -0.3:
					bad.append("%s at %d/4 is not held low (%.2f)" % [clip, k, dir.y])
		check(bad.is_empty(), "%s: both hands on it in every clip (at most %.2f and %.2f m off) %s" % [id, worst.x, worst.y, bad])
		v.queue_free()
	await _stance(root)
	await _blows(root)


func _stance(root: Node3D) -> void:
	var h := (load("res://game/characters/humanoid/humanoid_character.tscn") as PackedScene).instantiate() as HumanoidCharacter
	h.catalog_id = &"character.penglai_guard"
	var body := CharacterBody3D.new()
	root.add_child(body)
	body.add_child(h)
	await seconds(0.4)
	var low : Vector3 = (h.visual.held.global_transform.basis * Vector3.RIGHT).normalized()
	h.set_stance(&"aim")
	await seconds(0.6)
	var up : Vector3 = (h.visual.held.global_transform.basis * Vector3.RIGHT).normalized()
	check(low.y < -0.3 and absf(up.y) < 0.15, "low until it fights, then at the shoulder (%.2f, %.2f)" % [low.y, up.y])
	check(h.play_action(&"attack_1") and h.play_action(&"reload"), "it shoots and changes magazines")
	h.set_stance(&"low")
	await seconds(0.6)
	body.queue_free()


## No blow of the infected or the survivors passes through a T-pose: both upper arms straight out to the sides at once.
func _blows(root: Node3D) -> void:
	var cat := load("res://game/assets/asset_catalog.tres")
	var bad := []
	var n := 0
	for id : String in cat.entries:
		var e : Dictionary = cat.entries[id]
		if e.get("kind", "") != "character" or !e.has("anims"):
			continue
		var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
		v.catalog_id = StringName(id)
		root.add_child(v)
		await frames(1)
		var sk := v.skeleton()
		for clip : String in ["attack_1", "attack_2", "melee_1h", "melee_2h", "hit", "stagger"]:
			var name_ := v.clip_name(StringName(clip))
			if sk == null or v.animation_player == null or !v.animation_player.has_animation(name_):
				continue
			n += 1
			v.animation_player.play(name_)
			for k in 9:
				v.animation_player.seek(v.animation_player.get_animation(name_).length * k / 8.0 * 0.99, true)
				var out := 0
				for s : String in ["L", "R"]:
					var a := (_bone(sk, "LowerArm." + s).origin - _bone(sk, "UpperArm." + s).origin).normalized()
					var b := (_bone(sk, "Wrist." + s).origin - _bone(sk, "LowerArm." + s).origin).normalized()
					var side := (_bone(sk, "UpperArm." + s).origin - _bone(sk, "UpperArm." + ("R" if s == "L" else "L")).origin).normalized()
					out += int(a.dot(side) > 0.94 and b.dot(side) > 0.94)
				if out == 2:
					bad.append("%s %s at %d/8" % [id, clip, k])
		v.queue_free()
	check(n > 60 and bad.is_empty(), "%d blows and hits looked at: none through a T-pose %s" % [n, bad])
