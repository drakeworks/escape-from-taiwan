extends "res://tools/qa/test_case.gd"
## WP-249 (D-316, KI-120): sound that does not hurt, measured on the running mix (tools/qa/mix_meter.gd, loudness as an ear hears it).
## - **Nothing over the top:** the Master bus ends in a limiter: a tone 12 dB over full scale comes out under -1 dB from its first moment on, a quiet one
##   untouched; a shotgun into somebody's chest and a heavy blow stay under -1 dB.
## - **Levels that count beside the ear (Ear):** two sounds 20 dB apart are 20 dB apart at one metre (Godot made them equal); a wall takes the highs and 8 dB.
## - **One after the other:** a shot is louder than a blow, a blow louder than a swing; a shotgun's eight pellets make one hit cue of a kind and two impacts.
## - **Menu and street** are within 6 dB of each other, and the garbage truck does not fill the district.
## - **From behind:** a walker that comes at him growls and is heard over the street for two seconds and more before it strikes, and from the side it is on.
## - **A crowd:** of twelve that groan in the same moment two or three are heard. Rain lies behind everything.
## - **Somebody speaks:** the world's sounds give way by 3 to 8 dB while the Voice bus sounds.
## - The cues (picking up, eating, a hit) go by the volume slider for sounds.

const Meter := preload("res://tools/qa/mix_meter.gd")
const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.0, 1.2, 142.0)
var m : Meter
var p : EFTPlayer
var pop : PopulationManager


## Listens for [param secs] by the clock (the sound runs by it, whatever the frames do).
func _listen(secs: float, act := Callable()) -> void:
	m.clear()
	if act.is_valid():
		act.call()
	var until := Time.get_ticks_msec() + int(secs * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		m.listen()


func _tone(hz: float, secs: float) -> AudioStreamWAV:
	var d := PackedByteArray()
	var n := int(44100 * secs)
	d.resize(n * 2)
	for i in n:
		d.encode_s16(i * 2, int(32000.0 * sin(TAU * hz * i / 44100.0)))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = 44100
	s.data = d
	return s


func run() -> void:
	m = Meter.new(["Master", "World", "Ambience"])
	EFTSave.autosave_on_region_change = false
	PopulationManager.default_auto_spawn = false
	MusicDirector.enabled = true
	await _limiter()
	get_tree().change_scene_to_file("res://game/menus/eft_main_menu.tscn")
	await seconds(6.0)
	await _listen(6.0)
	var menu : float = m.level("Master").mean
	MusicDirector.enabled = false
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	p = find_player() as EFTPlayer
	pop = PopulationManager.find(get_tree())
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]:
		p.get_node(n).enabled = false
	Damageable.god_mode = true
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(11.0)
	_stand()
	await seconds(4.0)
	await _listen(8.0)
	var street : float = m.level("Master").mean
	check(absf(menu - street) <= 6.0 and menu > -33.0 and street < -23.0, "the menu (%.1f LUFS) and the street by day (%.1f) are within 6 dB" % [menu, street])
	await _ear()
	await _behind()
	await _blows()
	await _speech()
	var a := Audio.play_sound(load("res://assets/Audio/Combat/hit_body.ogg"))
	check(a.bus == &"SFX", "a cue goes by the slider for sounds (bus %s)" % a.bus)
	a.queue_free()
	m.remove()
	Damageable.god_mode = false
	MusicDirector.enabled = true


func _stand() -> void:
	place_player(p, SPOT, SPOT + Vector3(0, 0, -20))


func _limiter() -> void:
	var tone := _tone(440.0, 0.8)
	var got := {}
	for db in [-12.0, 12.0]:
		var a := AudioStreamPlayer.new()
		a.stream = tone
		a.volume_db = db
		add_child(a)
		await _listen(0.9, a.play)
		got[db] = m.level("Master").peak
		a.queue_free()
		await seconds(0.3)
	check(got[12.0] <= -1.0 and got[12.0] > -5.0 and absf(got[-12.0] + 12.2) < 0.4, "12 dB too much comes out at %.1f dB, from its first moment; a quiet tone stays as it is (%.1f)" % [got[12.0], got[-12.0]])


func _ear() -> void:
	var cam := get_viewport().get_camera_3d()
	var tone := _tone(1000.0, 0.5)
	var got := []
	var a := AudioStreamPlayer3D.new()
	a.stream = tone
	a.bus = &"World"
	a.unit_size = 6.0
	a.max_distance = 60.0
	p.get_parent().add_child(a)
	a.global_position = cam.global_position + Vector3(0, 0, -1.0)
	for db in [0.0, -20.0]:
		Ear.heard(a, db)
		await _listen(0.6, a.play)
		got.append(m.level("World").loud)
		await seconds(1.0)      # (its echo)
	check(absf(got[0] - got[1] - 20.0) < 2.5, "a metre off, 20 dB less is 20 dB less (%.1f, %.1f)" % [got[0], got[1]])
	# A wall between.
	a.global_position = cam.global_position + Vector3(0, 0, -5.0)
	Ear.heard(a, -6.0)
	var open := [a.volume_db, a.attenuation_filter_cutoff_hz]
	var wall := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	(cs.shape as BoxShape3D).size = Vector3(6, 4, 0.2)
	wall.add_child(cs)
	p.get_parent().add_child(wall)
	wall.global_position = cam.global_position + Vector3(0, 0, -3.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Ear.heard(a, -6.0)
	check(open[0] == -6.0 and open[1] == Ear.FAR_HZ and a.volume_db == -6.0 - Ear.WALL_DB and a.attenuation_filter_cutoff_hz == Ear.WALL_HZ, "a wall between takes %.0f dB and the highs" % Ear.WALL_DB)
	a.volume_db = -6.0
	for k in 20:
		Ear.follow(a, -6.0)
	check(is_equal_approx(a.volume_db, -6.0 - Ear.WALL_DB), "what goes on fades to it, step by step (%.1f)" % a.volume_db)
	wall.queue_free()
	a.queue_free()


func _behind() -> void:
	var ears := {}
	for side in [-1.0, 1.0]:      # he looks across the lane (east): what is down it (south) is on his right
		var s := await _one(SPOT + Vector3(0, 0, 5.0 * side))
		s.global_position = SPOT + Vector3(0, -1.0, 5.0 * side)
		place_player(p, SPOT, SPOT + Vector3(20, 0, 0))
		await frames(3)
		await _listen(0.9, func(): s.voice.say(&"groan", true))
		var r := m.level("World")
		ears[side] = r.right - r.left
		pop._despawn(s)
		await seconds(0.3)
	check(ears[1.0] > 8.0 and ears[-1.0] < -8.0, "a groan comes from its side (right ear over left: %.1f dB on the right, %.1f on the left)" % [ears[1.0], ears[-1.0]])
	# One comes from behind. He looks the other way.
	_stand()
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, SPOT + Vector3(0, 0, 16.0)))
	await frames(3)
	inf._go(&"Chase", {"target": p})
	var t0 := Time.get_ticks_msec()
	var struck := [-1.0]
	inf.attack_started.connect(func(_k): if struck[0] < 0.0: struck[0] = (Time.get_ticks_msec() - t0) / 1000.0)
	m.clear()
	while struck[0] < 0.0 and Time.get_ticks_msec() - t0 < 25000:
		await get_tree().process_frame
		m.listen()
	var over := 0.0      # seconds before the blow in which it stood out of the street
	var at := 0.0
	while at + 0.5 <= struck[0]:
		if m.level("World", at, at + 0.5).loud - m.level("Ambience", at, at + 0.5).loud >= 6.0:
			over += 0.5
		at += 0.5
	check(struck[0] > 0.0 and over >= 2.0, "one that comes from behind is heard over the street for %.1f s before it strikes (at %.1f s; said %s, %d steps)" % [over, struck[0], inf.voice.counts, inf.voice.steps_played])
	pop.kill_all()
	await seconds(0.5)
	# Hunting, it growls.
	var h := await _one(SPOT + Vector3(0, 0, 12.0))
	h.voice._next_growl = 0.0
	h._go(&"Chase", {"target": p})
	InfectedVoice._growled_at = -10.0
	await wait_until(func(): return h.voice.counts.get(&"growl", 0) >= 1, 4.0)
	check(h.voice.counts.get(&"growl", 0) >= 1 and h.voice.counts.get(&"groan", 0) == 0, "while it hunts it growls (%s)" % h.voice.counts)
	pop._despawn(h)
	# A crowd: not all of them at once.
	_stand()
	await seconds(2.5)
	var many : Array[Infected] = []
	for k in 12:
		many.append(await _one(SPOT + Vector3(-2.0 + (k % 3) * 2.0, 0, 7.0 + k)))
	var said := many.filter(func(x): return x.voice.say(&"groan")).size()
	var feet := many.filter(func(x): return x.voice._room_for_step()).size()
	check(said >= 2 and said <= 3 and feet >= 2 and feet <= 3 and Weather.RAIN_LOUD <= 0.2, "of twelve that groan at once %d are heard, and %d of twelve steps" % [said, feet])
	for x in many:
		pop._despawn(x)
	await seconds(1.0)


## The world's sounds give way to a voice.
func _speech() -> void:
	var tone := AudioStreamPlayer.new()
	tone.stream = _tone(500.0, 1.0)
	tone.volume_db = -14.0
	tone.bus = &"World"
	add_child(tone)
	var v := AudioStreamPlayer.new()
	v.stream = _tone(300.0, 1.2)
	v.volume_db = -8.0
	v.bus = &"Voice"
	add_child(v)
	await _listen(1.0, tone.play)
	var alone : float = m.level("World").mean
	await seconds(1.0)
	v.play()
	await _listen(1.0, tone.play)
	var under : float = m.level("World").mean
	check(alone - under > 3.0 and alone - under < 8.0, "while somebody speaks the world is %.1f dB quieter" % (alone - under))
	tone.queue_free()
	v.queue_free()


func _one(at: Vector3) -> Infected:
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, at))
	await frames(3)
	inf.perception.set_active(false)
	inf.state_machine.transition_to(&"Idle")
	inf.voice._next_groan = 1e6
	return inf


func _blows() -> void:
	var wa := p.weapon_audio
	_stand()
	await seconds(0.5)
	var loud := {}
	for n in [&"shot_shotgun", &"shot_pistol", &"hit_blunt", &"swing_light"]:
		await _listen(1.0, func(): wa.play(n, p.get_node("Neck/Head/Wieldables/Melee")))
		loud[n] = m.level("World").loud
	check(loud[&"shot_shotgun"] >= loud[&"shot_pistol"] - 0.5 and loud[&"shot_pistol"] > loud[&"hit_blunt"] + 5.0 and loud[&"hit_blunt"] > loud[&"swing_light"] + 2.0,
		"a shot over a blow, a blow over a swing (shotgun %.1f, pistol %.1f, blow %.1f, swing %.1f LUFS)" % [loud[&"shot_shotgun"], loud[&"shot_pistol"], loud[&"hit_blunt"], loud[&"swing_light"]])
	for id in [&"police_shotgun", &"baseball_bat"]:
		for i in p.inventory_data.inventory_slots.size():
			p.inventory_data.inventory_slots[i] = null
		p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
		var it = p.inventory_data.inventory_slots[0].inventory_item
		if it is RangedWeaponItemPD:
			it.charge_current = 2.0
		p.inventory_data.use_slot_data(0)
		await seconds(1.2)
		_stand()
		var inf := await _one(SPOT + Vector3(0, 0, -1.3))
		var cues := [0]
		var count := func(n: Node): if n is AudioStreamPlayer and n.stream in CombatFeedback.SOUNDS.values(): cues[0] += 1
		get_tree().node_added.connect(count)
		wa.counts.clear()
		if id == &"baseball_bat":
			press("action_primary")
			await seconds(0.6)
			await _listen(1.0, func(): release("action_primary"))
		else:
			await _listen(1.0, func(): tap("action_primary"))
		get_tree().node_added.disconnect(count)
		var r := m.level("Master")
		check(r.peak <= -1.0 and r.loud > -24.0 and wa.counts.size() > 0 and cues[0] <= 3 and int(wa.counts.get(&"ricochet", 0)) + int(wa.counts.get(&"impact_soft", 0)) <= 2,
			"%s into somebody: peak %.1f dB, %.1f LUFS, %d hit cues, %s" % [id, r.peak, r.loud, cues[0], wa.counts])
		p.inventory_data.use_slot_data(0)
		pop.kill_all()
		await seconds(0.8)
