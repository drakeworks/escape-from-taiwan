extends "res://tools/qa/test_case.gd"
## WP-074 stage 2: the hospital's dangers and Jun's hooks.
## - Inside, the sky's light dims (T101Lighting.indoor_dim): more on the trial ward than on 1F, none outside.
## - The trial ward's emergency lights waver, and never flash; its blinds are down.
## - The trial patients: the ward's zones are theirs. They see as well in the dark. Left alone, PB-7 regrows
##   them; while being hit, it does not.
## - The ambushes: walking past a shut door bursts it open and its infected are inside, roused towards the
##   player. Each fires once (a flag); one fired before a load opens quietly, nobody inside. The
##   navigation mesh runs on through the doorway.
## - Jun: alive, he is in the X-ray room, its door locked until open_xray(); gone, the room is open and
##   his badge lies on the floor.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var h := region.hospital
	var p := StoryKit.player(get_tree())
	var mm := get_node("/root/MissionManager")
	var pop := PopulationManager.find(get_tree())
	Damageable.god_mode = true
	if !h.navigation.is_baked:
		await h.navigation.navigation_ready
	await frames(5)
	var l8 := XinyiHospital.level(XinyiHospital.TRIAL)

	# Darkness.
	p.global_position = Vector3(-157.0, XinyiHospital.G + 1.0, 203.0)
	await frames(10)
	var outside := T101Lighting.indoor_dim
	p.global_position = Vector3(-160.0, XinyiHospital.GF1 + 1.0, 221.0)
	await frames(10)
	var lobby := T101Lighting.indoor_dim
	p.global_position = XinyiHospital.landing_point(XinyiHospital.TRIAL) + Vector3(0, 1.0, 0)
	await frames(10)
	var ward := T101Lighting.indoor_dim
	check(outside == 0.0 and lobby > 0.3 and ward > lobby, "dark inside: none outside, %.2f on 1F, %.2f on the trial ward" % [lobby, ward])
	# (KI-100: they went out and came back up to twenty times a second)
	var low := INF
	var high := 0.0
	var fastest := 0.0
	var was := {}
	var t0 := Time.get_ticks_msec()
	var next := 0.0                                                   # what is read here was moved by the frame before
	while Time.get_ticks_msec() - t0 < 5000:
		await get_tree().process_frame
		var dt := next
		next = get_process_delta_time()
		for l in h.flicker:
			if was.has(l) and dt > 0.0:
				fastest = maxf(fastest, absf(l.light_energy - was[l]) / dt)
			was[l] = l.light_energy
			low = minf(low, l.light_energy)
			high = maxf(high, l.light_energy)
	check(h.flicker.size() >= 5 and high - low > 0.15 and low > 0.2 and fastest < 1.2, "the trial ward's %d emergency lights waver between %.2f and %.2f, never out, by %.2f a second at most" % [h.flicker.size(), low, high, fastest])

	# The trial patients.
	var pz := []
	for z in h.zones:
		if String(z.zone_id).begins_with("hospital_8f"):
			pz.append(z.settings != null and z.settings.variant_id == &"patient")
	var ps := load("res://game/characters/infected/variants/patient.tres") as InfectedSettings
	check(pz.size() == 2 and !pz.has(false) and ps.regen_per_sec > 0.0 and ps.dark_visibility >= 1.0,
		"the trial ward's zones hold trial patients (they see as well in the dark; PB-7 regrows them)")
	pop.kill_all()
	await seconds(0.5)
	var pat : Infected = pop.spawn_at(Vector3(-150.0, l8, 229.0))
	pat.settings = ps
	pat.apply_settings()
	await frames(3)
	pat.damageable.apply_damage(DamageInfo.new(60.0, DamageInfo.Type.ENVIRONMENTAL))
	var hurt := pat.health.value_current
	await seconds(2.0)
	var held := pat.health.value_current
	pat.damageable.apply_damage(DamageInfo.new(1.0, DamageInfo.Type.ENVIRONMENTAL))
	await seconds(2.5)
	var still := pat.health.value_current
	await seconds(4.0)
	var grown := pat.health.value_current
	check(hurt < ps.max_health - 30.0 and absf(held - hurt) < 0.5 and still <= held and grown > still + 10.0,
		"PB-7 regrows a patient left alone (%.0f -> %.0f -> %.0f -> %.0f hp), not while it is being hit" % [hurt, held, still, grown])
	pop.kill_all()
	await seconds(0.5)

	# Ambushes.
	var a : Dictionary = h.ambushes[&"hospital_ambush_treatment"]
	var room : Rect2 = a.room
	var map := p.get_world_3d().navigation_map
	var inside := Vector3(room.get_center().x, l8, room.get_center().y)
	var pth := NavigationServer3D.map_get_path(map, Vector3(-150.0, l8, 229.0), inside, true)
	check(pth.size() > 1 and pth[pth.size() - 1].distance_to(inside) < 1.5 and a.door.is_locked and !a.door.is_open,
		"the treatment room's door is shut and locked, the navigation mesh runs on through it")
	p.global_position = Vector3(-160.0, l8 + 1.0, 229.0)
	await seconds(0.5)
	check(!a.fired, "nothing happens further down the corridor")
	p.global_position = Vector3(-149.0, l8 + 1.0, 229.0)
	await seconds(0.8)
	var spawned : Array = a.spawned
	var in_room := spawned.filter(func(i): return room.grow(0.8).has_point(Vector2(i.global_position.x, i.global_position.z)) and absf(i.global_position.y - l8) < 1.5).size()
	var roused := spawned.filter(func(i): return (i as Infected).perception.state != Perception.Alert.CALM).size()
	check(a.fired and a.door.is_open and mm.get_flag("hospital_ambush_treatment") and spawned.size() == 3 and in_room == 3 and roused == 3
		and (spawned[0] as Infected).infected_settings().variant_id == &"patient",
		"walking past bursts the treatment room open: three trial patients inside, roused (%d spawned, %d inside, %d roused); saved" % [spawned.size(), in_room, roused])
	pop.kill_all()
	await seconds(0.5)
	var n0 := pop.alive_total
	check(h.fire_ambush(&"hospital_ambush_treatment").is_empty() and pop.alive_total == n0, "it fires once")
	mm.set_flag("hospital_ambush_utility", true)
	await seconds(0.5)
	var b : Dictionary = h.ambushes[&"hospital_ambush_utility"]
	check(b.fired and b.door.is_open and (b.spawned as Array).is_empty(), "the 1F ambush fired before a load opens quietly, nobody inside")

	# Jun.
	h.place_jun(true)
	await frames(5)
	var xr = h.doors["xray"]
	var in_xray : bool = h.jun != null and h.jun.global_position.distance_to(XinyiHospital.JUN_SPOT) < 1.5
	check(h.jun_state == &"alive" and in_xray and h.jun.protected and xr.is_locked, "alive: Jun hides in the X-ray room, its door still locked")
	h.open_xray()
	await seconds(1.0)
	check(!xr.is_locked and xr.is_open, "open_xray() unlocks and opens the lead door")
	h.place_jun(false)
	check(h.jun_badge == null, "Jun is placed once (the second call is ignored)")
	h.jun.queue_free()
	h.jun = null
	h.jun_state = &""
	h.place_jun(false)
	await frames(5)
	var badge_ok : bool = h.jun_badge != null and is_instance_valid(h.jun_badge) and h.jun_badge.global_position.distance_to(XinyiHospital.JUN_SPOT) < 2.5
	check(h.jun_state == &"gone" and badge_ok and ItemDatabase.get_item(&"jun_badge") != null, "gone: the room open and empty, his staff badge on the floor")
	Damageable.god_mode = false
