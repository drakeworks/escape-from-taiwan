extends "res://tools/qa/test_case.gd"
## WP-217: the sounds of Taiwan close by (NearCity): every file is there; each row at its hours, in its regions, in or out of doors; a place's sound only
## near it and when the story allows; cicadas by day, silent after a shot; the siren once for each of its nights; rain on the roof indoors.

var nc : NearCity
var mm : Node


func _run(seconds_: float, at: Vector3, region: StringName, indoors: bool, hour: float, rain := 0.0, wind := 0.0) -> Array:
	var seen := []
	var was := nc.played
	for i in int(seconds_):
		nc.tick(1.0, at, region, indoors, false, hour, rain, wind)
		if nc.played != was:
			was = nc.played
			if !seen.has(nc.last):
				seen.append(nc.last)
	return seen


func run() -> void:
	mm = get_node("/root/MissionManager")
	nc = NearCity.new()
	add_child(nc)
	await frames(2)
	for id in NearCity.ROWS:
		check((NearCity.ROWS[id][0] as Array).all(func(f): return nc.stream(f) != null), "%s is there" % id)
	for r : Array in NearCity.PLACES:
		check((r[1] as Array).all(func(f): return nc.stream(f) != null) and r.size() == 8, "%s in %s is there" % [r[1][0], r[0]])
	for f in ["cicadas", "cicadas_stop", "air_raid_far", "tin_rain", "typhoon"]:
		check(nc.stream(f) != null, "%s is there" % f)
	check(NearCity.in_hours(Vector2(18.3, 5.6), 23.0) and NearCity.in_hours(Vector2(18.3, 5.6), 2.0) and !NearCity.in_hours(Vector2(18.3, 5.6), 12.0), "hours go round midnight")
	var far := Vector3(4000, 2, 4000)
	var day := _run(1800.0, far, &"taipei", false, 12.0)
	check(day.has(&"scooter") and day.has(&"three_wheeler") and !day.has(&"gecko") and !day.has(&"frogs") and !day.has(&"drum"), "Taipei by day (%s)" % [day])
	var night := _run(1800.0, far, &"taipei", false, 23.0)
	check(night.has(&"gecko") and night.has(&"frogs") and !night.has(&"scooter"), "and by night (%s)" % [night])
	var inside := _run(900.0, far, &"tamsui", true, 23.0)
	check(inside == [&"gecko"], "indoors at night: a gecko (%s)" % [inside])
	check(_run(900.0, far, &"", false, 23.0).is_empty(), "nothing in a menu")
	# A place.
	var wok : Array = NearCity.PLACES[0]
	mm.set_flag("a2_maya_met", false)
	_run(20.0, wok[2], &"taipei", false, 18.0)
	check(!nc.spots.has(0), "no kitchen in the camp before Zhen knows it")
	mm.set_flag("a2_maya_met", true)
	_run(20.0, wok[2] + Vector3(3, 0, 0), &"taipei", false, 18.0)
	check(nc.spots.has(0) and nc.spots[0].playing and nc.spots[0].global_position.distance_to(wok[2]) < 0.1, "supper in the camp")
	_run(3.0, wok[2] + Vector3(80, 0, 0), &"taipei", false, 18.0)
	check(!nc.spots[0].playing, "not from afar")
	_run(20.0, wok[2], &"taipei", false, 11.0)
	check(!nc.spots[0].playing, "nor in the morning")
	# The cicadas.
	var cam := Camera3D.new()
	add_child(cam)
	cam.make_current()
	cam.global_position = far
	_run(30.0, far, &"tamsui", false, 14.0)
	check(nc.cicadas.playing and nc.cicadas.volume_db > -20.0, "cicadas by day (%.0f dB)" % nc.cicadas.volume_db)
	NoiseSystem.emit_noise(far + Vector3(5, 0, 0), 12.0, 0.4, NoiseEvent.Type.FOOTSTEP)
	check(nc.hush == 0.0, "a step does not trouble them")
	NoiseSystem.emit_noise(far + Vector3(5, 0, 0), 60.0, 1.0, NoiseEvent.Type.GUNSHOT)
	check(nc.hush > 30.0 and nc.cicadas.volume_db <= -59.0, "a shot: all of them stop at once")
	_run(60.0, far, &"tamsui", false, 14.0)
	check(nc.cicadas.volume_db > -20.0, "and begin again")
	_run(20.0, far, &"tamsui", false, 21.0)
	check(!nc.cicadas.playing, "not at night")
	# The siren.
	mm.set_flag("a2_done", true)
	nc.last = &""
	_run(3.0, far, &"taipei", false, 21.0)
	check(nc.siren.playing and mm.get_flag("siren/a2_done", false), "the siren, very far off, the night the bridges close")
	nc.siren.stop()
	_run(30.0, far, &"taipei", false, 22.0)
	check(!nc.siren.playing, "once")
	# The roof.
	_run(12.0, far, &"taipei", true, 12.0, 0.9)
	check(nc.roof.playing and nc.roof.stream == nc.stream("tin_rain") and nc.roof.volume_db > -30.0, "rain on the roof, from under it")
	_run(12.0, far, &"taipei", false, 12.0, 0.0)
	check(!nc.roof.playing, "over when the rain is")
	nc.queue_free()
	cam.queue_free()
