extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 3000
## WP-232: floors of the tower one after the other, by themselves under the city's light: T101_LOOK="20,45,88" (floors), four views each: along the south side, along the north
## side, from the window to the core, from the core to the window; or "88:x,z,yaw[,pitch];..." for a floor's own views. Pictures: /tmp/look/t<floor>_<n>.jpg (T101_OUT: another folder).
## T101_HOUR=22: at that hour (else 11). The damper hangs in its well when one of its floors is looked at, and 88F and 89F are there together. On a Mac: through tools/qa/visual/quietly.sh.
func run() -> void:
	var out := OS.get_environment("T101_OUT") if OS.get_environment("T101_OUT") != "" else "/tmp/look"
	DirAccess.make_dir_recursive_absolute(out)
	var hands := preload("res://tools/qa/visual/hands_off.gd").new()
	hands.size = Vector2i(1280, 720)
	get_tree().root.add_child.call_deferred(hands)
	var root := Node3D.new()
	get_tree().root.add_child(root)
	get_tree().current_scene = root
	var light := (load("res://taipei101/scenes/parts/lighting.tscn") as PackedScene).instantiate()
	root.add_child(light)
	T101Fit.lights_on = OS.get_environment("T101_DARK") == ""
	T101InteriorZones.register_all()
	T101Walkers.enabled = false
	T101TowerFloor.special_fits[T101Penglai.FLOOR] = T101Penglai.fit
	T101Stranded.register()
	light.call("set_time_of_day", float(OS.get_environment("T101_HOUR")) if OS.get_environment("T101_HOUR") != "" else 11.0)
	await frames(4)
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		c.visible = false
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 4000.0
	root.add_child(cam)
	cam.make_current()
	for part in OS.get_environment("T101_LOOK").split("/", false):
		var a := part.split(":")
		for fs in a[0].split(","):
			var f := int(fs)
			var n : Node3D = T101TowerFloor.build(f)
			root.add_child(n)
			var more : Array[Node] = []
			if f in [88, 89]:
				var ball := T101Damper.new()
				root.add_child(ball)
				ball.set_process(false)
				ball.visible = true
				more = [ball, T101TowerFloor.build(177 - f)]
				root.add_child(more[1])
			print("T101 %d: half %.2f, core %.2f, usable %.2f" % [f, T101Spec.floor_half_width(f), T101Spec.CORE_HALF, T101Spec.floor_half_width(f) - T101TowerFloor.FACADE_INSET])
			var y := (T101Spec.SKYLINE_460_DECK if f == 102 else T101Spec.elevation(f)) + 1.7
			var c := T101Spec.CORE_HALF
			var half := T101Spec.floor_half_width(f)
			var ring := c + (half - c) * 0.5
			var views := [[-ring, ring, -90.0, -5.0], [ring, -ring, 90.0, -5.0], [3.0, half - 1.6, 0.0, -6.0], [c + 0.8, 3.0, -90.0, -6.0]]
			if a.size() > 1:
				views = []
				for s in a[1].split(";", false):
					var v := s.split_floats(",")
					views.append([v[0], v[1], v[2], v[3] if v.size() > 3 else -4.0])
			var lid := MeshInstance3D.new()          # the floor over it, which keeps the sun out
			lid.mesh = BoxMesh.new()
			(lid.mesh as BoxMesh).size = Vector3(half * 2.0, 0.3, half * 2.0)
			lid.position.y = (T101Spec.SKYLINE_460_DECK if f == 102 else T101Spec.elevation(f)) + (2.8 if f == 102 else T101Spec.storey_height(f)) + 0.2
			n.add_child(lid)
			lid.visible = f != 88
			await frames(3)
			for i in views.size():
				cam.global_position = Vector3(views[i][0], y, views[i][1])
				cam.rotation = Vector3(deg_to_rad(views[i][3]), deg_to_rad(views[i][2]), 0)
				await frames(4)
				RenderingServer.force_draw(false, 1.0 / 60.0)
				await frames(1)
				RenderingServer.force_draw(false, 1.0 / 60.0)
				if i == 0:
					print("T101 %d: draws %d, primitives %d" % [f, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
				get_viewport().get_texture().get_image().save_jpg("%s/t%d_%d.jpg" % [out, f, i + 1], 0.88)
			n.queue_free()
			for m in more:
				m.queue_free()
			await frames(2)
	check(true, "looked")
