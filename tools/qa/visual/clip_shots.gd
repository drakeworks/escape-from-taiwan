extends "res://tools/qa/test_case.gd"
## QA_ARGS: --fixed-fps 60
## KI-088: pictures of clips from close by, at set moments. Not --headless; through quietly.sh.
## SHOTS=<folder> CLIPS=<who>:<clip>:<how many moments>:<camera>[,...]: camera: side, front, back, quarter (whole body), handl, handr (a hand from outside), arml, armr (an armpit from the front), armbl, armbr (from behind).


func run() -> void:
	var out := OS.get_environment("SHOTS")
	DirAccess.make_dir_recursive_absolute(out)
	var hands := preload("res://tools/qa/visual/hands_off.gd").new()
	hands.size = Vector2i(600, 720)
	get_tree().root.add_child(hands)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.45, 0.49, 0.53)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.75, 0.8)
	env.environment.ambient_light_energy = 0.7
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 150, 0)
	add_child(sun)
	var cam := Camera3D.new()
	add_child(cam)
	cam.make_current()
	for job in OS.get_environment("CLIPS").split(",", false):
		var j := job.split(":")
		var v := HumanoidVisual.new()
		v.catalog_id = StringName("character." + j[0])
		add_child(v)
		await frames(2)
		var ap := v.animation_player
		var sk := v.skeleton()
		check(ap != null and ap.has_animation(j[1]), "%s has %s" % [j[0], j[1]])
		if ap == null or !ap.has_animation(j[1]):
			continue
		ap.play(j[1])
		ap.speed_scale = 0.0
		var n := int(j[2])
		for i in n:
			ap.seek(ap.get_animation(j[1]).length * i / n, true)
			for how in j[3].split("+"):
				var f := -v.global_basis.z.normalized()          # the way he looks
				var r := v.global_basis.x.normalized()
				var bone := func(b: String) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin
				var at := Vector3(0, 0.88, 0)
				var from := {"side": r * 3.4, "front": f * 3.4, "back": -f * 3.4, "quarter": (f + r).normalized() * 3.4}.get(how, Vector3.ZERO) as Vector3
				cam.fov = 38.0
				if from == Vector3.ZERO:
					var s := how.right(1).to_upper()
					var o := r if s == "R" else -r
					cam.fov = 30.0
					if how.begins_with("hand"):
						at = bone.call("Middle2." + s)
						from = (o + f * 0.5 + Vector3(0, 0.25, 0)).normalized() * 0.75
					else:
						at = bone.call("UpperArm." + s) + Vector3(0, -0.08, 0)
						from = (o * 0.55 + (-f if how.begins_with("armb") else f) + Vector3(0, -0.12, 0)).normalized() * 0.95
				cam.global_position = at + from
				cam.look_at(at)
				await get_tree().process_frame          # (the camera is where it was put from the next frame on)
				RenderingServer.force_draw(false, 1.0 / 60.0)
				get_viewport().get_texture().get_image().save_jpg("%s/%s_%s_%s_%02d.jpg" % [out, j[0], j[1], how, i], 0.9)
		v.queue_free()
		await frames(2)
