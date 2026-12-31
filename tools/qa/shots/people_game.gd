extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 560
## WP-168: the people as the game loads them (catalogue, shared clips, held rifle), each at a moment of a clip:
## CAST="id:clip:seconds,...;...": one row a picture, /tmp/look/game_<n>.jpg. YAW: degrees. NEAR=1: closer.
func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await wait_for_scene("TaipeiRegion", 200.0)
	await seconds(2.0)
	var p := find_player()
	p.set_physics_process(false)
	var cam := Camera3D.new()
	cam.far = 3000.0
	get_tree().current_scene.add_child(cam)
	cam.make_current()
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		c.visible = false
	for c in get_tree().root.find_children("*", "Control", true, false):
		c.modulate.a = 0.0
	var o := Vector3(-39.2, 0.15, 128.0)
	p.global_position = o + Vector3(0, 1.0, 12.0)
	var rows := OS.get_environment("CAST").split(";")
	for r in rows.size():
		var ns : Array[Node3D] = []
		var who := rows[r].split(",")
		for i in who.size():
			var a := who[i].split(":")
			var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
			v.catalog_id = StringName("character." + a[0])
			get_tree().current_scene.add_child(v)
			v.global_position = o + Vector3((i - (who.size() - 1) / 2.0) * 0.95, 0, 0)
			v.rotation.y = PI + deg_to_rad(float(OS.get_environment("YAW")))
			v.play(StringName(a[1]), 0.0)
			v.animation_player.seek(float(a[2]), true)
			v.animation_player.pause()
			ns.append(v)
		await seconds(0.3)
		var near := OS.get_environment("NEAR") == "1"
		cam.fov = 26.0 if near else 36.0
		cam.global_position = o + Vector3(0, 1.25, 4.9)
		cam.look_at(o + Vector3(0, 1.15 if near else 0.9, 0))
		for i in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/tmp/look/game_%d.jpg" % r, 0.92)
		for n in ns:
			n.queue_free()
		await get_tree().process_frame
	check(true, "pictured")
