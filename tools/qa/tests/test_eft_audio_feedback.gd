extends "res://tools/qa/test_case.gd"
## WP-092 stage 4 (D-178): weapon, vehicle and interface sounds, and the volume sliders. The player's WeaponAudio plays a swing, a hit by what was
## struck, a block and the extinguisher's spray for melee, and for ranged weapons a shot by weapon (every ranged
## definition has one), the empty click, the reload, and a ricochet or soft thud where a shot hits nothing alive.
## Taipei's car plays its starter and then a looping engine pitched by the speed, a door on getting in and out,
## and a crash on a damaging contact; the engine stops when the engine does. The interface cues follow panels,
## missions and refused pickups. The sound options have Voice and Ambience sliders after Music, which set their
## buses and are saved.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 136.0)
const DEFS := "res://game/items/weapons/definitions/"

var p : EFTPlayer
var wa : WeaponAudio


func _index(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func _infected(pos: Vector3) -> Infected:
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	get_tree().current_scene.add_child(inf)
	inf.global_position = pos
	return inf


func _zone(inf: Infected, zone: StringName) -> Node:
	for hz in inf.find_children("", "HitZone", true, false):
		if (hz as HitZone).zone == zone:
			return hz.get_parent()
	return null


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]:
		p.get_node(n).enabled = false
	wa = p.get_node_or_null("WeaponAudio") as WeaponAudio
	var melee := p.get_node("Neck/Head/Wieldables/Melee") as MeleeWieldable
	var rw := p.get_node("Neck/Head/Wieldables/Ranged") as RangedWieldable
	await frames(2)
	check(wa != null and wa._players.size() == WeaponAudio.VOICES and wa._players.all(func(x): return x.bus == &"World")
		and melee.swing_started.get_connections().size() > 0 and rw.fired.get_connections().size() > 0,
		"the player has WeaponAudio: %d 3D voices on the World bus, bound to the melee and ranged wieldables" % WeaponAudio.VOICES)

	# Every sound loads; every ranged weapon has its shot.
	var missing := []
	for n in ["swing_light", "swing_heavy", "hit_blunt", "hit_sharp", "hit_hard", "hit_wood", "block", "shot_pistol",
			"shot_shotgun", "shot_flare", "shot_pneumatic", "shot_slingshot", "shot_speargun", "shot_nailgun", "dry", "reload",
			"spray", "ricochet", "impact_soft"]:
		if wa.stream(StringName(n)) == null:
			missing.append(n)
	for n in ["engine", "start", "door", "crash"]:
		if !ResourceLoader.exists(VehicleAudio.DIR + n + ".ogg"):
			missing.append(n)
	var takes := ["swing_light", "swing_heavy", "hit_blunt", "hit_sharp", "hit_hard", "hit_wood", "shot_pistol", "shot_shotgun", "shot_flare", "shot_pneumatic", "shot_slingshot", "shot_speargun", "shot_nailgun"].filter(func(n):
		var s = wa.stream(StringName(n))
		return !(s is AudioStreamRandomizer) or s.streams_count != WeaponAudio.TAKES or s.playback_mode != AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS)
	check(takes.is_empty(), "WP-172: blows, swings and shots have three takes each, never the same twice running (not so: %s)" % [takes])
	var unmapped := []
	for f in DirAccess.get_files_at(DEFS):
		if !f.ends_with(".tres"):
			continue
		var def := load(DEFS + f) as WeaponDefinition
		if def and def.kind == WeaponDefinition.Kind.RANGED and !WeaponAudio.SHOTS.has(f.get_basename()):
			unmapped.append(f)
	check(missing.is_empty() and unmapped.is_empty() and WeaponAudio.shot_sound(load(DEFS + "police_shotgun.tres")) == &"shot_shotgun"
		and WeaponAudio.shot_sound(load(DEFS + "speargun.tres")) == &"shot_speargun",
		"all 23 weapon and vehicle sounds load, and every ranged weapon has its own shot (missing %s, unmapped %s)" % [missing, unmapped])

	# Melee: the hit by what was struck.
	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	var inf := _infected(SPOT + Vector3(0, -1.0, -6.0))
	await frames(5)
	var torso := _zone(inf, HitZone.TORSO)
	var car := (region.find_child("XinyiSouth", true, false) as XinyiSouth).car
	var blunt := WeaponAudio.melee_hit_sound(torso, DamageInfo.new(10.0, DamageInfo.Type.BLUNT, p))
	var sharp := WeaponAudio.melee_hit_sound(torso, DamageInfo.new(10.0, DamageInfo.Type.SHARP, p))
	var metal := WeaponAudio.melee_hit_sound(car, DamageInfo.new(10.0, DamageInfo.Type.BLUNT, p))
	var wood := WeaponAudio.melee_hit_sound(StaticBody3D.new(), DamageInfo.new(10.0, DamageInfo.Type.BLUNT, p))
	check(blunt == &"hit_blunt" and sharp == &"hit_sharp" and metal == &"hit_hard" and wood == &"hit_wood",
		"a melee hit sounds by what was struck: blunt or sharp on flesh, hard on the car, wood on anything else")
	wa.counts.clear()
	melee.swing_started.emit(true)
	melee.swing_started.emit(false)
	melee.swing_hit.emit(torso, DamageInfo.new(10.0, DamageInfo.Type.SHARP, p))
	melee.blocked.emit(DamageInfo.new(5.0, DamageInfo.Type.BITE, inf))
	melee.sprayed.emit(2)
	await frames(2)
	var playing : int = wa._players.filter(func(x): return x.playing).size()
	check(wa.counts.get(&"swing_heavy", 0) == 1 and wa.counts.get(&"swing_light", 0) == 1 and wa.counts.get(&"hit_sharp", 0) == 1
		and wa.counts.get(&"block", 0) == 1 and wa.counts.get(&"spray", 0) == 1 and playing >= 3,
		"melee signals play their sounds: heavy and light swings, the hit, a block, a spray (%d voices playing)" % playing)

	# Ranged, for real: the pistol fires, clicks empty and reloads.
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"gang_pistol", 1))
	var gun := p.inventory_data.inventory_slots[_index(&"gang_pistol")].inventory_item as RangedWeaponItemPD
	gun.charge_current = 1.0
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(gun.weapon.ammo_item_id, 4))
	p.inventory_data.use_slot_data(_index(&"gang_pistol"))
	await seconds(1.0)
	wa.counts.clear()
	var shot_ok := rw.fire()
	await seconds(gun.weapon.fire_interval + 0.1)
	rw.fire()
	rw.start_reload()
	await frames(2)
	check(shot_ok and wa.counts.get(&"shot_pistol", 0) == 1 and wa.counts.get(&"dry", 0) == 1 and wa.counts.get(&"reload", 0) == 1,
		"the pistol plays its shot, then the empty click, then the reload (%s)" % wa.counts)

	# Impacts: a ricochet on the hard world, nothing extra on a hit that did damage (CombatFeedback's cue).
	wa.counts.clear()
	var wall := StaticBody3D.new()
	get_tree().current_scene.add_child(wall)
	rw.impact.emit(SPOT, wall, DamageInfo.new(10.0, DamageInfo.Type.BULLET, p))
	var live := DamageInfo.new(10.0, DamageInfo.Type.BULLET, p)
	live.applied = 10.0
	rw.impact.emit(SPOT, torso, live)
	rw.impact.emit(SPOT, Node3D.new(), DamageInfo.new(10.0, DamageInfo.Type.BULLET, p))
	check(wa.counts.get(&"ricochet", 0) == 1 and wa.counts.get(&"impact_soft", 0) == 1 and wa.counts.size() == 2,
		"a shot ricochets off the hard world, thuds into anything soft, and adds nothing on a hit that did damage")
	wall.queue_free()

	# The car.
	var va := car.get_node_or_null("VehicleAudio") as VehicleAudio
	car.use_input_actions = false
	car.fuel = 40.0
	check(va != null and va.engine_player.bus == &"World" and (va.engine_player.stream as AudioStreamOggVorbis).loop and !va.running
		and !va.engine_player.playing, "Taipei's car has its audio: a looping engine on the World bus, silent while parked")
	car.enter(p)
	await frames(3)
	var started : bool = va.running and va.counts.get(&"door", 0) == 1 and va.counts.get(&"start", 0) == 1 and !va.engine_player.playing
	await seconds(VehicleAudio.START_TIME + 0.3)
	var idle_pitch := va.engine_player.pitch_scale
	check(started and va.engine_player.playing and absf(idle_pitch - VehicleAudio.IDLE_PITCH) < 0.05,
		"getting in: a door and the starter, then the engine loop at idle pitch (%.2f)" % idle_pitch)
	car.throttle_input = 1.0
	await seconds(2.0)
	var kmh := car.speed_kmh()
	var pitch := va.engine_player.pitch_scale
	car.throttle_input = 0.0
	check(kmh > 10.0 and pitch > idle_pitch + 0.2 and va.engine_player.volume_db > VehicleAudio.ENGINE_DB
		and VehicleAudio.engine_pitch(200.0, 1.0) == VehicleAudio.PITCH_MAX,
		"under throttle the engine climbs: %.0f km/h, pitch %.2f, louder; capped at %.1f" % [kmh, pitch, VehicleAudio.PITCH_MAX])
	car.crashed.emit(14.0)
	check(va.counts.get(&"crash", 0) == 1 and va.fx_player.playing and va.fx_player.volume_db > 0.0,
		"a damaging contact plays the crash, louder the harder it is")
	car.handbrake = true
	await seconds(1.5)
	car.exit()
	await frames(3)
	check(!va.running and !va.engine_player.playing and va.counts.get(&"door", 0) == 2, "getting out: a door, and the engine falls silent")

	# The interface cues.
	var ui := p.get_node_or_null("UiAudio") as UiAudio
	var mm := get_node("/root/MissionManager")
	var bound := func(sig: Signal) -> bool:
		return sig.get_connections().any(func(c): return (c.callable as Callable).get_object() == ui)
	var missing_ui := []
	for n in ["ui_open", "ui_close", "mission_start", "objective", "mission_done", "mission_failed", "refuse"]:
		if !ResourceLoader.exists(UiAudio.DIR + n + ".ogg"):
			missing_ui.append(n)
	check(ui != null and ui.out.bus == &"SFX" and missing_ui.is_empty() and bound.call(p.toggled_interface) and bound.call(mm.mission_started)
		and bound.call(mm.objective_completed) and bound.call(mm.mission_completed) and bound.call(mm.mission_failed)
		and bound.call((p.inventory_data as EFTInventoryPD).pickup_refused),
		"the interface cues: seven sounds, bound to panels, missions, objectives and a refused pickup (missing %s)" % [missing_ui])
	ui.counts.clear()
	(p.inventory_data as EFTInventoryPD).pickup_refused.emit(ItemDatabase.make_slot(&"gang_pistol", 1), 99.0, 30.0)
	ui.cue(&"objective")
	ui.cue(&"mission_done", true)
	await frames(2)
	check(ui.counts.get(&"refuse", 0) == 1 and ui.counts.get(&"objective", 0) == 0 and ui.counts.get(&"mission_done", 0) == 1
		and ui.last_cue == &"mission_done" and ui.out.playing,
		"a refused pickup knocks; a burst plays once, but a mission's end wins over the objective it completes")
	inf.queue_free()

	# The options: Voice and Ambience sliders.
	var menu := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate() as OptionsTabMenu
	get_tree().root.add_child(menu)
	await frames(5)
	var vs = menu.extra_volume_sliders.get("Voice")
	var amb = menu.extra_volume_sliders.get("Ambience")
	var order_ok : bool = vs != null and amb != null and vs.get_index() == menu.music_volume_slider.get_index() + 1 and amb.get_index() == vs.get_index() + 1
	var was_voice := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Voice"))
	var was_amb := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambience"))
	if vs and amb:
		vs.hslider.value = 0.5
		amb.hslider.value = 0.3
	await seconds(0.8)   # the menu keeps a change by itself after 0.4 s (WP-207)
	var cfg := ConfigFile.new()
	cfg.load(OptionsConstants.config_file_name)
	var voice_db := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Voice"))
	var amb_db := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambience"))
	check(order_ok and absf(voice_db - linear_to_db(0.5)) < 0.01 and absf(amb_db - linear_to_db(0.3)) < 0.01
		and is_equal_approx(float(cfg.get_value(OptionsConstants.section_name, "voice_volume", -1.0)), 0.5)
		and is_equal_approx(float(cfg.get_value(OptionsConstants.section_name, "ambience_volume", -1.0)), 0.3)
		and vs.title_label.text == "Voice",
		"the sound options: Voice and Ambience sliders after Music set their buses (%.1f, %.1f dB) and are saved" % [voice_db, amb_db])
	vs.hslider.value = 1.0
	amb.hslider.value = 1.0
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Voice"), was_voice)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Ambience"), was_amb)
	menu.queue_free()
