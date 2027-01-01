extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 6000
## Exploration: how loud things are, measured on the mix (rms and peak, dB) while each thing happens.
##   [ONLY=voice] <godot> --headless --audio-driver Dummy --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/sound_probe.gd
## At true speed (no --fixed-fps): until KI-121 is put right, infected are nearly blind in faster runs. FIRST_PLAYTHROUGH_PLAN.md.
var cap : AudioEffectCapture
func _level(name_: String, secs: float, act := Callable()) -> void:
	cap.clear_buffer()
	if act.is_valid(): act.call()
	var sq := 0.0; var n := 0; var pk := 0.0; var best := 0.0
	var t := 0.0
	while t < secs:
		await get_tree().create_timer(0.1, true, false, true).timeout
		t += 0.1
		var b := cap.get_buffer(cap.get_frames_available())
		var s := 0.0
		for v in b:
			var x := v.x * v.x + v.y * v.y
			s += x * 0.5; pk = maxf(pk, maxf(absf(v.x), absf(v.y)))
		sq += s; n += b.size()
		if b.size() > 0: best = maxf(best, s / b.size())
	print("PROBE sound %-34s mean %6.1f dB  loudest 0.1 s %6.1f dB  peak %6.1f dB" % [name_, linear_to_db(sqrt(sq / maxi(n, 1))), linear_to_db(sqrt(best)), linear_to_db(pk)])

func run() -> void:
	cap = AudioEffectCapture.new(); cap.buffer_length = 2.0
	AudioServer.add_bus_effect(0, cap)
	print("PROBE buses ", range(AudioServer.bus_count).map(func(i): return "%s %.1f" % [AudioServer.get_bus_name(i), AudioServer.get_bus_volume_db(i)]))
	if OS.get_environment("ONLY") == "voice": await _voices(); return
	get_tree().change_scene_to_file("res://game/menus/eft_main_menu.tscn")
	await frames(60)
	await _level("main menu", 8.0)
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await _ready_by_clock(func(): return get_tree().current_scene != null and get_tree().current_scene.name == "TaipeiRegion" and find_player() != null and !CogitoSceneManager.is_loading)
	var p := find_player() as EFTPlayer
	var spot := Vector3(-40.0, 1.2, 142.0)
	place_player(p, spot, spot + Vector3(0, 0, -20))
	Damageable.god_mode = true
	await seconds(4.0)
	await _level("street by day, standing", 8.0)
	press("forward"); await _level("walking", 4.0); press("sprint"); await _level("running", 4.0); release("sprint"); release("forward")
	place_player(p, spot, spot + Vector3(0, 0, -20))
	var pop : PopulationManager = get_tree().current_scene.find_children("*", "PopulationManager", true, false)[0]
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, spot + Vector3(0, 0, -9)))
	await _level("one infected comes at him", 6.0)
	pop.kill_all(); await seconds(1.0)
	for id in [&"baseball_bat", &"police_pistol", &"police_shotgun", &"nail_gun"]:
		for i in p.inventory_data.inventory_slots.size(): p.inventory_data.inventory_slots[i] = null
		p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
		var it = p.inventory_data.inventory_slots[0].inventory_item
		if it is RangedWeaponItemPD: it.charge_current = 5.0
		p.inventory_data.use_slot_data(0)
		await seconds(1.2)
		inf = pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, spot + Vector3(0, 0, -1.4)))
		await frames(3); inf.perception.set_active(false); inf.state_machine.transition_to(&"Idle")
		await _level("one blow / shot: %s" % id, 1.2, func(): tap("action_primary"))
		pop.kill_all(); await seconds(0.6)
		p.inventory_data.use_slot_data(0); await seconds(0.8)
	await _level("zombie bite taken", 1.2, func(): p.damageable.apply_damage(DamageInfo.new(1.0, DamageInfo.Type.BITE)))
	check(true, "done")

func _voices() -> void:
	var vd := "res://game/audio/voice"
	var files := []
	var stack := [vd]
	while !stack.is_empty() and files.size() < 400:
		var dd := DirAccess.open(stack.pop_back())
		if dd == null: continue
		for s in dd.get_directories(): stack.append(dd.get_current_dir().path_join(s))
		for f in dd.get_files():
			if f.ends_with(".ogg.import") or f.ends_with(".wav.import") or f.ends_with(".mp3.import"): files.append(dd.get_current_dir().path_join(f.trim_suffix(".import")))
	print("PROBE voice files found ", files.size())
	var bus := "Voice" if AudioServer.get_bus_index("Voice") >= 0 else "Master"
	for k in mini(8, files.size()):
		var a := AudioStreamPlayer.new(); a.bus = bus; a.stream = load(files[k * files.size() / 8]); add_child(a)
		await _level("voice line " + String(files[k * files.size() / 8]).get_file(), minf(a.stream.get_length(), 3.0), a.play)
		a.queue_free()
	check(true, "done")

func _ready_by_clock(c: Callable) -> void:
	var t := Time.get_ticks_msec()
	while !c.call() and Time.get_ticks_msec() - t < 90000:
		OS.delay_msec(16)
		await get_tree().process_frame
	print("PROBE loaded in %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
