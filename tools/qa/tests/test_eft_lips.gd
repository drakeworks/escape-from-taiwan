extends "res://tools/qa/test_case.gd"
## WP-234: lips that move with the words: every voiced line has a track that fits its sound; everybody who speaks has a mouth that can; it opens with the sound, shuts when the sound ends
## or is cut off, and stays shut far from the camera.

const SHAPES := [&"open", &"bare", &"wide", &"round", &"purse", &"press", &"tuck"]


func run() -> void:
	_tracks()
	_faces()
	await _speaks()


func _tracks() -> void:
	var m := VoiceLibrary.manifest()
	var bad := []
	for id : String in m:
		var t := LipSync.track(id)
		if t.is_empty() or t.get("hash") != m[id].hash:
			bad.append(id)
			continue
		var at : Array = t.at
		var shape : String = t.shape
		var fits := at.size() == shape.length() and shape.ends_with("X") and float(at[-1]) / 100.0 - float(m[id].seconds) < 0.1
		# (a song's last note rings on for most of a second after the singer has shut his mouth)
		fits = fits and float(m[id].seconds) - float(at[-1]) / 100.0 < (1.0 if id.begins_with("side_song.") else 0.6)
		for i in range(1, at.size()):
			fits = fits and at[i] >= at[i - 1]
		for c in shape:
			fits = fits and LipSync.SHAPES.has(c)
		if !fits:
			bad.append(id)
	check(m.size() > 1000 and bad.is_empty(), "%d voiced lines, each with a track made from it that ends with its sound (not: %s)" % [m.size(), bad.slice(0, 8)])


func _faces() -> void:
	var without := []
	var n := 0
	for f in DirAccess.get_files_at("res://assets/people"):
		if !f.ends_with(".gltf.import") or f.begins_with("inf"):
			continue
		n += 1
		var s := (load("res://assets/people/" + f.trim_suffix(".import")) as PackedScene).instantiate()
		var face := s.find_child("Face", true, false) as MeshInstance3D
		var teeth := s.find_child("Teeth", true, false) as MeshInstance3D
		# (Master Wang's beard goes with his chin: only his face has more than the head's surface)
		var ok := face != null and teeth != null and !teeth.visible and (face.mesh.get_surface_count() == 1) != f.begins_with("wang")
		for k in SHAPES:
			ok = ok and face.find_blend_shape_by_name(k) >= 0 and teeth.find_blend_shape_by_name(k) >= 0
		if !ok:
			without.append(f.get_slice(".", 0))
		HeadlessMeshKeeper.free_offtree(s)
	check(n >= 50 and without.is_empty(), "%d people have a mouth with its seven shapes, their teeth out of sight (not: %s)" % [n, without])


func _speaks() -> void:
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.global_position = Vector3(0, 1.6, 2.0)
	var h := (load("res://game/characters/humanoid/humanoid_character.tscn") as PackedScene).instantiate() as HumanoidCharacter
	h.catalog_id = &"character.kao"
	add_child(h)
	await frames(5)
	var p := AudioStreamPlayer3D.new()
	h.add_child(p)
	p.stream = VoiceLibrary.stream("a1_kao_pills.after")
	p.play()
	var l := LipSync.speak(h, "a1_kao_pills.after", p)
	check(l != null, "Uncle Kao can speak")
	if l == null:
		return
	check(LipSync.speak(h, "a1_kao_pills.after", p) == l, "who speaks again has one mouth")
	# The letters by the time.
	var t := LipSync.track("a1_kao_pills.after")
	var right := true
	for i in (t.at as Array).size() - 1:
		if t.at[i + 1] - t.at[i] >= 2:
			right = right and l.letter((t.at[i] + 1) / 100.0) == t.shape[i]
	check(right and l.letter(0.0) == t.shape[0] and l.letter(-1.0) == "X" and l.letter(99.0) == "X", "the right shape at every moment, at rest before and after")
	var most := 0.0
	var seen := false
	for i in 90:
		await get_tree().process_frame
		most = maxf(most, l.amount())
		seen = seen or l.teeth.visible
	check(most > 0.3 and seen, "the mouth moves with the sound (%.2f), the teeth are there" % most)
	p.stop()
	await get_tree().create_timer(0.6).timeout
	check(l.amount() == 0.0 and !l.teeth.visible and !l.is_processing(), "cut off, it shuts, and nothing more is done (%.3f)" % l.amount())
	cam.global_position = Vector3(0, 1.6, 40.0)
	p.play()
	LipSync.speak(h, "a1_kao_pills.after", p)
	most = 0.0
	for i in 40:
		await get_tree().process_frame
		most = maxf(most, l.amount())
	check(most == 0.0, "far from the camera nothing moves")
	p.queue_free()
	await get_tree().create_timer(0.3).timeout
	check(!l.is_processing(), "a sound that is gone ends it")
	check(LipSync.speak(cam, "a1_kao_pills.after", h) == null and LipSync.speak(h, "no.such_line", h) == null, "who has no face, and a line without a track, are let be")
	h.queue_free()
	cam.queue_free()
