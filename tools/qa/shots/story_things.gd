extends "res://tools/qa/test_case.gd"
## Every thing the story lets one use, from where one would stand (WP-204). Env: THINGS "scene;flag,flag,...;name,name,..." (names left out: all with
## t101_prop.gd;group:method,method ..."), HOUR. /tmp/look/thing_N.jpg, the names printed.
func run() -> void:
	var a := OS.get_environment("THINGS").split(";")
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Act1Director.auto_run = true
	FamiWayPrologue.auto_run = true
	Act2Director.auto_run = true
	Act4Songshan.auto_run = true
	Act3Tamsui.auto_run = true
	Act3Keelung.auto_run = true
	Act3Director.auto_run = true
	var mm := get_node(^"/root/MissionManager")
	for f in a[1].split(",", false):
		mm.set_flag(f, true)
	var scene := (load(a[0]) as PackedScene).instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await seconds(8.0)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	if p:
		p.set_physics_process(false)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and OS.get_environment("HOUR") != "":
		env.set_time_of_day(OS.get_environment("HOUR").to_float())
	if a.size() > 3:   # what a director places when the story gets there: "group:method,method"
		for one in a[3].split(" ", false):
			var d := get_tree().get_first_node_in_group(StringName(one.get_slice(":", 0)))
			for m in one.get_slice(":", 1).split(",", false):
				if d and d.has_method(m):
					d.call(m)
				else:
					print("no ", one.get_slice(":", 0), " ", m)
		await seconds(2.0)
		if pop:
			pop.kill_all()
	var want := a[2].split(",", false) if a.size() > 2 else PackedStringArray()
	var list := []
	for b in scene.find_children("*", "PhysicsBody3D", true, false):
		var s : Script = b.get_script()
		if (want.is_empty() and s != null and s.resource_path.ends_with("t101_prop.gd")) or String(b.name) in want:
			list.append(b)
	var cam := Camera3D.new()
	cam.fov = 60.0
	cam.near = 0.05
	add_child(cam)
	var space := (list[0] as Node3D).get_world_3d().direct_space_state if !list.is_empty() else null
	var n := 0
	for b : Node3D in list:
		if !is_instance_valid(b):
			continue
		var at := b.global_position
		var reach := 1.9
		for c in b.get_children():
			if c is CollisionShape3D and c.shape is BoxShape3D:
				reach = maxf(1.5, (c.shape as BoxShape3D).size.length() * 1.15)
		var best := at + Vector3(reach, 0.6, 0)
		var most := -1.0
		for k in 16:   # the clearest side to stand on
			var way := Vector3(cos(k * PI / 8.0), 0.35, sin(k * PI / 8.0))
			var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 0.25, 0), at + Vector3(0, 0.25, 0) + way * reach * 1.6)
			q.exclude = [b.get_rid()]
			var hit := space.intersect_ray(q)
			var d := reach * 1.6 if hit.is_empty() else at.distance_to(hit.position)
			if d > most + 0.05:
				most = d
				best = at + way * minf(reach, maxf(d - 0.15, 0.4))
		if p:
			p.global_position = best + Vector3(0, -0.6, 0)
			p.visible = false
		for c in get_tree().root.find_children("*", "CanvasLayer", true, false) + get_tree().root.find_children("Player_HUD", "", true, false):
			c.visible = false
		cam.make_current()
		cam.look_at_from_position(best, at)
		await frames(8)
		n += 1
		print("THING %d %s %s" % [n, b.name, at])
		get_viewport().get_texture().get_image().save_jpg("/tmp/look/thing_%d.jpg" % n, 0.9)
	check(n > 0, "%d things" % n)
