extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 560
## WP-168: the new people in the game's own street and light (built files read from outside the project, /tmp/people).
## GROUPS="a,b,c;d,e,f": one line-up a group, /tmp/look/people_<n>.jpg, and with CLOSE=1 a face picture of each.
const DIR := "/tmp/people/"
const STOOP := {"Torso": Vector3(12, 0, 4), "Chest": Vector3(12, 6, 0), "Neck": Vector3(6, 0, -10), "Head": Vector3(-14, 12, 9)}
var cam : Camera3D

func _new(f: String, at: Vector3, yaw: float, i: int) -> Node3D:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(DIR + f + ".glb", st) != OK:
		return null
	var n := doc.generate_scene(st) as Node3D
	get_tree().current_scene.add_child(n)
	n.global_position = at
	n.rotation.y = yaw
	var dead := f.begins_with("inf")
	var ap := n.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var clip := "Walk" if dead else "Idle_Neutral"
	for a in ap.get_animation_list():
		if a == clip or a.begins_with(clip + "_"):
			ap.play(a)
			ap.seek(0.3 + 0.25 * i, true)
			ap.pause()
			break
	if dead:
		var sk := n.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		for b: String in STOOP:
			var k := sk.find_bone(b)
			var r : Vector3 = STOOP[b] * (1.0 if i % 2 == 0 else -1.0)
			r.x = STOOP[b].x
			sk.set_bone_pose_rotation(k, sk.get_bone_pose_rotation(k) * Quaternion.from_euler(r * PI / 180.0))
	return n

func _shot(n: String, from: Vector3, to: Vector3, fov: float) -> void:
	cam.fov = fov
	cam.global_position = from
	cam.look_at(to)
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		c.visible = false
	for c in get_tree().root.find_children("*", "Control", true, false):
		c.modulate.a = 0.0
	for i in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("/tmp/look/people_%s.jpg" % n, 0.92)

func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await wait_for_scene("TaipeiRegion", 200.0)
	await seconds(2.0)
	var p := find_player()
	p.set_physics_process(false)
	cam = Camera3D.new()
	cam.far = 3000.0
	get_tree().current_scene.add_child(cam)
	cam.make_current()
	var o := Vector3(-39.2, 0.0, 128.0)
	var q := PhysicsRayQueryParameters3D.create(o + Vector3(0, 3, 0), o + Vector3(0, -3, 0), 1)
	var h := cam.get_world_3d().direct_space_state.intersect_ray(q)
	o.y = h.position.y if h else 0.15
	p.global_position = o + Vector3(0, 1.0, 12.0)
	var g := OS.get_environment("GROUPS").split(";")
	for gi in g.size():
		var who := g[gi].split(",")
		var ns : Array[Node3D] = []
		var gap := 0.86 if who.size() < 6 else 0.74
		for i in who.size():
			var at := o + Vector3((i - (who.size() - 1) / 2.0) * gap, 0, 0.18 * (i % 2))
			var n := _new(who[i], at, -0.16 * (i - (who.size() - 1) / 2.0) / maxf(1.0, who.size() / 2.0), i)
			if n:
				ns.append(n)
		await seconds(0.3)
		await _shot(str(gi), o + Vector3(0, 1.25, 4.9), o + Vector3(0, 0.90, 0), 36.0)
		if OS.get_environment("CLOSE") == "1":
			for i in who.size():
				var at := ns[i].global_position
				var y := (ns[i].find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D)
				var hp := (y.global_transform * y.get_bone_global_pose(y.find_bone("Head"))).origin + Vector3(0, 0.02, 0)
				await _shot(who[i], hp + Vector3(0.10, 0.04, 1.25), hp + Vector3(0, -0.04, 0), 30.0)
				check(at.is_finite(), who[i] + " pictured")
		for n in ns:
			n.queue_free()
		await get_tree().process_frame
