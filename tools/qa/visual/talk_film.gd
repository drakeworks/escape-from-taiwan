extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-234: people talking in the game itself, filmed close from in front and from the side, by the clock on the wall as the voices are. The chapter begins, Zhen is put where the talk starts.
##   FILM=<folder> TALK=<chapter>:<x>,<y>,<z> TALK_SECS=60 bash tools/qa/visual/quietly.sh <godot> --audio-driver Dummy --resolution 640x480 --path . res://tools/qa/test_runner.tscn -- res://tools/qa/visual/talk_film.gd
## A picture's name: number, who, line, the mouth's letter. talk.csv: the same, with how far the mouth is open.
const EVERY := 0.125

func run() -> void:
	var out := OS.get_environment("FILM")
	var what := OS.get_environment("TALK").split(":")
	var secs := float(OS.get_environment("TALK_SECS")) if OS.get_environment("TALK_SECS") != "" else 60.0
	DirAccess.make_dir_recursive_absolute(out)
	get_tree().root.add_child(preload("res://tools/qa/visual/hands_off.gd").new())
	PopulationManager.default_auto_spawn = false
	Damageable.god_mode = true
	Act1Director.auto_run = true
	Act2Director.auto_run = true
	Act3Director.auto_run = true
	Act3Tamsui.auto_run = true
	Act3Keelung.auto_run = true
	Act4Songshan.auto_run = true
	print(StoryChapters.begin(get_tree(), what[0]))
	await frames(10)
	var t0 := Time.get_ticks_msec()
	while (CogitoSceneManager.is_loading or find_player() == null) and Time.get_ticks_msec() - t0 < 120000:
		await get_tree().process_frame
	await seconds(2.0)
	var p := find_player()
	if what.size() > 1:
		var at := what[1].split_floats(",")
		p.global_position = Vector3(at[0], at[1], at[2])
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false) + get_tree().root.find_children("Player_HUD", "", true, false):
		c.visible = false
	var cam := Camera3D.new()
	cam.fov = 32.0
	cam.near = 0.02
	get_tree().current_scene.add_child(cam)
	var kept := []
	var log_ := ["n,who,line,letter,open,second"]
	var heads := {}
	var side := 0
	var last := ""
	var next := 0.0
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < secs * 1000.0 and kept.size() < 420:
		await get_tree().process_frame
		var now := (Time.get_ticks_msec() - t0) / 1000.0
		var l : LipSync = null
		for x : LipSync in get_tree().root.find_children("LipSync", "LipSync", true, false):
			if x.line != "" and x._where() >= 0.0:
				l = x
		if l == null:
			continue
		if l.line != last:
			last = l.line
			side += 1
		var sk := l.face.get_node(l.face.skeleton) as Skeleton3D
		var head := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head"))
		var ahead := (sk.global_transform.basis * (sk.get_bone_global_pose(sk.find_bone("Head")).basis * sk.get_bone_global_rest(sk.find_bone("Head")).basis.inverse()) * Vector3.BACK).normalized()   # (the models look to their +Z)
		var turn : float = [0.15, 0.9, -0.5][side % 3]
		var mid := head.origin + Vector3.UP * 0.07
		cam.global_position = mid + ahead.rotated(Vector3.UP, turn) * 0.75
		cam.look_at(mid + ahead * 0.05)
		cam.make_current()
		if now < next:
			continue
		next = now + EVERY
		await RenderingServer.frame_post_draw
		var who := String(l.get_parent().get_parent().name)
		kept.append(["%04d_%s_%s_%s" % [kept.size(), who, l.line, l.letter(l._where())], get_viewport().get_texture().get_image()])
		log_.append("%d,%s,%s,%s,%.2f,%.2f" % [kept.size() - 1, who, l.line, l.letter(l._where()), l.amount(), now])
	for k in kept:
		k[1].save_jpg("%s/%s.jpg" % [out, k[0]], 0.9)
	var f := FileAccess.open(out + "/talk.csv", FileAccess.WRITE)
	f.store_string("\n".join(log_))
	f.close()
	check(kept.size() > 0, "%d pictures of people talking" % kept.size())
