extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1800
## Exploration: how loud things are, measured on the running mix (tools/qa/mix_meter.gd) while each thing happens. Four parts that can run side by side:
##   ONLY=places|weapons|infected|loud|voice <godot> --headless --audio-driver Dummy --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/sound_probe.gd
## At the clock's pace only (no --fixed-fps): the sound runs by the clock. WAV=<folder> keeps every recording.
## Columns: loudness of the loudest 0.4 s and on average (LUFS), peak (dBFS) at the end of the mix, then the same of the buses asked for.
const Meter := preload("res://tools/qa/mix_meter.gd")
const SPOT := Vector3(-40.0, 1.2, 142.0)
var m : Meter
var p : EFTPlayer
var pop : PopulationManager
var wav := OS.get_environment("WAV")

func _level(name_: String, secs: float, act := Callable()) -> Dictionary:
	m.clear()
	if act.is_valid(): act.call()
	var until := Time.get_ticks_msec() + int(secs * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		m.listen()
	var t := "PROBE %-40s" % name_
	for b in m.taps:
		var r := m.level(b)
		t += "  %s loud %6.1f mean %6.1f peak %6.1f" % [b, r.loud, r.mean, r.peak]
	print(t)
	if wav != "": m.save_wav("Master", wav.path_join(name_.validate_filename().replace(" ", "_") + ".wav"))
	return m.level("Master")

func run() -> void:
	print("PROBE buses ", range(AudioServer.bus_count).map(func(i): return "%s %.1f" % [AudioServer.get_bus_name(i), AudioServer.get_bus_volume_db(i)]), " rate ", AudioServer.get_mix_rate())
	m = Meter.new(["Master", "World", "Ambience"])
	var only := OS.get_environment("ONLY")
	if only == "voice": await _voices(); return
	if only in ["", "places"]:
		get_tree().change_scene_to_file("res://game/menus/eft_main_menu.tscn")
		await seconds(6.0)
		await _level("main menu", 12.0)
	GameMode.set_mode(GameMode.Mode.STORY)
	EFTSave.autosave_on_region_change = false
	PopulationManager.default_auto_spawn = false
	MusicDirector.enabled = only == "music"
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await _ready_by_clock(func(): return get_tree().current_scene != null and get_tree().current_scene.name == "TaipeiRegion" and find_player() != null and !CogitoSceneManager.is_loading)
	p = find_player() as EFTPlayer
	pop = get_tree().current_scene.find_children("*", "PopulationManager", true, false)[0]
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]: p.get_node(n).enabled = false
	Damageable.god_mode = true
	_stand()
	await seconds(4.0)
	for part in ["places", "weapons", "infected", "loud"]:
		if only in ["", part]: await call("_" + part)
	check(true, "done")

func _stand(far := 20.0) -> void:
	place_player(p, SPOT, SPOT + Vector3(0, 0, -far))

func _hour(h: float) -> void:
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(h)

func _places() -> void:
	_hour(11.0); await seconds(3.0)
	await _level("street by day, standing", 12.0)
	press("forward"); await _level("walking", 4.0); press("sprint"); await _level("running", 4.0); release("sprint"); release("forward")
	_hour(23.0); _stand(); await seconds(5.0)
	await _level("street at night, standing", 12.0)
	_hour(11.0)
	_truck(false); _stand(); await seconds(4.0)
	await _level("street by day, no truck", 12.0)
	press("forward"); await _level("walking, no truck", 4.0); press("sprint"); await _level("running, no truck", 4.0); release("sprint"); release("forward")
	_truck(true)
	var root := get_tree().current_scene
	var store : Node3D = root.find_children("*", "StoreInstance", true, false)[0]
	place_player(p, store.to_world_floor(Vector2(0.0, -store.layout.depth * 0.5), 1.0), store.to_world_floor(Vector2(0.0, -store.layout.depth), 1.0))
	await seconds(4.0); await _level("in a shop", 8.0)
	for cls in ["MrtStation", "XinyiHospital", "NangangLab", "NightMarket"]:
		for b in root.find_children("*", "NavigationAutoBaker", true, false):
			if AmbienceDirector._site_class(b.get_parent()) == cls:
				var box : AABB = b.global_transform * b.bake_bounds
				var at := NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, Vector3(box.get_center().x, box.position.y + 1.0, box.get_center().z)) + Vector3(0, 1.0, 0)
				place_player(p, at, at + Vector3(0, 0, -5)); await seconds(4.0)
				await _level("%s (bed %s)" % [cls, AmbienceDirector.bed], 8.0)
				break
	_stand(); await seconds(4.0)
	AmbienceDirector.process_mode = Node.PROCESS_MODE_DISABLED
	for c in AmbienceDirector.get_children():
		if c is AudioStreamPlayer: c.volume_db = -80.0
	await seconds(0.5)
	for cue in [&"ui_open", &"objective", &"mission_start", &"mission_done", &"refuse"]:
		await _level("cue %s" % cue, 1.5, func(): p.ui_audio.cue(cue, true))
	AmbienceDirector.process_mode = Node.PROCESS_MODE_ALWAYS
	for mood in [MusicDirector.Mood.CALM, MusicDirector.Mood.TENSE, MusicDirector.Mood.COMBAT, MusicDirector.Mood.SAFE]:
		for pl in AmbienceDirector.get_children():
			if pl is AudioStreamPlayer: pl.stop()
		MusicDirector.enabled = true; MusicDirector.forced = mood; p.music._calm_next = 0.0
		await seconds(6.0)
		await _level("with the music: %s" % MusicDirector.STATE_NAMES[mood], 10.0)

func _quiet_bed() -> void:
	AmbienceDirector.process_mode = Node.PROCESS_MODE_DISABLED
	for c in AmbienceDirector.get_children():
		if c is AudioStreamPlayer: c.stop()
	AmbienceDirector.near.cicadas.stop()
	_truck(false)

## They go without a sound (kill_all lets them rattle into the next measurement).
func _clear() -> void:
	for i in get_tree().current_scene.find_children("*", "Infected", true, false): pop._despawn(i)

func _weapons() -> void:
	_quiet_bed()
	for r in [["fists", 0]] + ["baseball_bat", "nailed_bat", "metal_pipe", "electrified_pipe", "kitchen_knife", "chef_cleaver", "bamboo_spear", "golf_umbrella", "wok", "steering_wheel_lock", "mrt_hammer", "fire_extinguisher"].map(func(x): return [x, 0]) \
			+ ["police_pistol", "gang_pistol", "police_shotgun", "nail_gun", "flare_gun", "pvc_cannon", "slingshot", "speargun"].map(func(x): return [x, 1]):
		for i in p.inventory_data.inventory_slots.size(): p.inventory_data.inventory_slots[i] = null
		if r[0] != "fists":
			p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(StringName(r[0]), 1))
			var it = p.inventory_data.inventory_slots[0].inventory_item
			if it is RangedWeaponItemPD: it.charge_current = 5.0
			p.inventory_data.use_slot_data(0)
		await seconds(1.2)
		_stand()
		var at := NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, SPOT + Vector3(0, 0, -1.3 if r[1] == 0 else -4.0))
		for what in (["light", "heavy"] if r[1] == 0 else ["hits him", "into the air"]):
			var inf : Infected = null
			if what != "into the air":
				inf = pop.spawn_at(at)
				await frames(3); inf.perception.set_active(false); inf.state_machine.transition_to(&"Idle")
				p.stamina_attribute.value_current = 100.0
			else:
				p.neck.rotation.x = 0.0; p.head.rotation.x = deg_to_rad(60.0)
			await seconds(0.3)
			if what == "heavy":
				await _level("%s, %s" % [r[0], what], 1.8, func():
					press("action_primary")
					get_tree().create_timer(0.6).timeout.connect(func(): release("action_primary")))
			else:
				await _level("%s, %s" % [r[0], what], 1.3, func(): tap("action_primary"))
			p.head.rotation.x = 0.0
			_clear(); await seconds(0.6)
		if r[0] != "fists": p.inventory_data.use_slot_data(0); await seconds(0.7)
	Damageable.god_mode = false
	await _level("bite taken", 1.2, func(): p.damageable.apply_damage(DamageInfo.new(1.0, DamageInfo.Type.BITE)))
	Damageable.god_mode = true
	for st in 6: await _level("own steps, %s" % FootstepSurfaces.SURFACES[st], 1.5, func(): p.footstep_surface_detector.volume_db = p.walk_volume_db; p.footstep_surface_detector.stream = FootstepSurfaces.steps(FootstepSurfaces.SURFACES[st]); p.footstep_surface_detector.play())

func _still(at: Vector3) -> Infected:
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, at))
	await frames(3); inf.perception.set_active(false); inf.state_machine.transition_to(&"Idle"); inf.voice._next_groan = 1e6
	return inf

func _truck(on: bool) -> void:
	for t in get_tree().current_scene.find_children("GarbageTruck", "", true, false): t.set_playing(on)

func _infected() -> void:
	_hour(11.0); _stand(); await seconds(3.0)
	await _level("the street, the truck playing", 8.0)
	_truck(false)
	await _level("the street alone", 8.0)
	var inf := await _still(SPOT + Vector3(0, 0, -3))
	for d in [2.0, 4.0, 7.0, 10.0, 15.0, 22.0, 30.0]:
		inf.global_position = SPOT + Vector3(0, -1.0, -d); await frames(3)
		for kind in [&"groan", &"snarl", &"scream"]:
			var best := -99.0; var w := 0.0
			for k in 4:
				inf.voice.mouth.stop(); m.clear(); inf.voice.say(kind, true)
				var until := Time.get_ticks_msec() + 1100
				while Time.get_ticks_msec() < until: await get_tree().process_frame; m.listen()
				var r := m.level("World"); best = maxf(best, r.loud); w += r.loud / 4.0
			print("PROBE %4.0f m  %-7s loud, mean of four %6.1f, most %6.1f" % [d, kind, w, best])
		m.clear()
		for k in 4:
			inf.voice.feet.stream = FootstepSurfaces.steps(&"asphalt"); inf.voice.feet.play()
			var until := Time.get_ticks_msec() + 500
			while Time.get_ticks_msec() < until: await get_tree().process_frame; m.listen()
		print("PROBE %4.0f m  steps   loud %6.1f" % [d, m.level("World").loud])
	pop.kill_all(); await seconds(1.0)
	# From behind: how soon is he heard over the street?
	for id in ["walker", "runner"]:
		for turn in 2:
			_stand(); Damageable.god_mode = true
			inf = pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, SPOT + Vector3(0, 0, 18.0)))
			if id == "runner": inf.settings = load("res://game/characters/infected/variants/runner.tres")
			await frames(3)
			inf.perception.reset()
			inf._go(&"Chase", {"target": p})
			m.clear()
			var rows := []; var t0 := Time.get_ticks_msec(); var struck := [-1.0]
			inf.attack_started.connect(func(_k): if struck[0] < 0.0: struck[0] = (Time.get_ticks_msec() - t0) / 1000.0)
			while struck[0] < 0.0 and Time.get_ticks_msec() - t0 < 25000:
				await get_tree().process_frame; m.listen()
				if rows.is_empty() or (Time.get_ticks_msec() - t0) / 1000.0 - rows[-1][0] >= 0.5: rows.append([(Time.get_ticks_msec() - t0) / 1000.0, inf.global_position.distance_to(p.global_position)])
			var line := ""
			for k in rows.size() - 1:
				var a := m.level("World", rows[k][0], rows[k + 1][0]); var b := m.level("Ambience", rows[k][0], rows[k + 1][0])
				line += " %.0fm:%+.0f" % [rows[k][1], a.loud - b.loud]
			print("PROBE from behind, %s: strikes at %.1f s; loudness over the street by distance:%s; said %s, %d steps" % [id, struck[0], line, inf.voice.counts, inf.voice.steps_played])
			pop.kill_all(); await seconds(1.0)
	# From which side?
	for side in [Vector3(6, 0, 0), Vector3(-6, 0, 0), Vector3(0, 0, 6), Vector3(0, 0, -6)]:
		inf = await _still(SPOT + side)
		inf.global_position = SPOT + side + Vector3(0, -1, 0)
		_stand(); await frames(3)
		m.clear(); inf.voice.say(&"groan", true)
		var until := Time.get_ticks_msec() + 1000
		while Time.get_ticks_msec() < until: await get_tree().process_frame; m.listen()
		var r := m.level("World")
		print("PROBE side %s: left %.1f right %.1f" % [side, r.left, r.right])
		pop.kill_all(); await seconds(0.5)

func _loud() -> void:
	_quiet_bed()
	var car : DrivableCar = (get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth).car
	place_player(p, car.global_position + Vector3(2.4, 1.0, 0), car.global_position); await seconds(1.0)
	car.fuel = 30.0
	await _level("car: get in and start", 3.0, func(): car.enter(p))
	await _level("car: engine idling", 3.0)
	await _level("car: horn", 1.5, func(): car.honk())
	for v in [3.0, 8.0, 16.0]:
		await _level("car: crash, strength %.0f" % v, 1.5, func(): car.crashed.emit(v))
	press("forward"); await _level("car: full throttle", 4.0); release("forward")
	car.exit_car() if car.has_method("exit_car") else car.exit(); await seconds(1.0)
	_stand(); await seconds(1.0)
	var pc : PowerCaster = p.find_children("*", "PowerCaster", true, false)[0]
	for id in pc.power_ids():
		_stand()
		for k in 4:
			var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, SPOT + Vector3(-1.5 + k, 0, -4.0 - k)))
			await frames(2); inf.perception.set_active(false); inf.state_machine.transition_to(&"Idle")
		pc.unlock(id); pc.equip(id); pc.cooldowns.clear(); p.get_attribute("serum").value_current = 100.0
		await _level("power: %s" % id, 9.0, func(): pc.cast())
		_clear(); await seconds(1.5)
	for what in [&"sirens", &"helicopter", &"shots", &"storm"]:
		AmbienceDirector.far._hush = 0.0
		await _level("far off: %s" % what, 6.0, func(): AmbienceDirector.far.start(what))
		AmbienceDirector.far.player.stop()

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
	for k in mini(8, files.size()):
		var a := AudioStreamPlayer.new(); a.bus = "Voice"; a.stream = load(files[k * files.size() / 8]); add_child(a)
		await _level("voice line " + String(files[k * files.size() / 8]).get_file(), minf(a.stream.get_length(), 3.0), a.play)
		a.queue_free()
	check(true, "done")

func _ready_by_clock(c: Callable) -> void:
	var t := Time.get_ticks_msec()
	while !c.call() and Time.get_ticks_msec() - t < 90000:
		OS.delay_msec(16)
		await get_tree().process_frame
	print("PROBE loaded in %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
