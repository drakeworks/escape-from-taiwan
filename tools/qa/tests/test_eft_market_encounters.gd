extends "res://tools/qa/test_case.gd"
## WP-073 stage 2: the night market's encounters.
## - Ambushes: walking past a shut shop bursts its shutter up (the way in opens) and its infected come
##   out after the player; it fires once and is saved as a flag; one already fired before a load opens
##   quietly with nobody inside; the navigation mesh runs on into the shops.
## - The night raid: the camp's lights go on, three waves (4, 5, 6) come up the street and the lane and
##   come running for the barricade's gap; each wave follows when the last is dead; the raid is won after the third,
##   every raider counted, and the lights follow the time of day again.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const G := NightMarket.G


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var nm := region.night_market
	var p := StoryKit.player(get_tree())
	var mm := get_node("/root/MissionManager")
	var pop := PopulationManager.find(get_tree())
	Damageable.god_mode = true
	if !nm.navigation.is_baked:
		await nm.navigation.navigation_ready
	await frames(5)
	check(nm.ambushes.size() == 3 and pop != null, "three ambush shops behind their shutters")

	# The way into an ambush shop is on the navigation mesh (behind the shutter).
	var map := p.get_world_3d().navigation_map
	var room : Rect2 = nm.ambushes[&"market_ambush_west"].room
	var inside := Vector3(room.get_center().x, G, room.get_center().y)
	var pth := NavigationServer3D.map_get_path(map, Vector3(-628.5, G, -10.0), inside, true)
	check(pth.size() > 1 and pth[pth.size() - 1].distance_to(inside) < 1.5, "the navigation mesh runs on into the shop behind the shutter")

	# Walk past: it fires.
	p.global_position = Vector3(-645.0, G + 1.0, -10.0)
	await frames(20)
	var a : Dictionary = nm.ambushes[&"market_ambush_west"]
	check(!a.fired, "nothing happens away from the shop")
	p.global_position = Vector3(-628.5, G + 1.0, -9.0)
	await seconds(0.8)
	var spawned : Array = a.spawned
	var in_room := spawned.filter(func(i): return room.grow(0.6).has_point(Vector2(i.global_position.x, i.global_position.z))).size()
	var shutter : StaticBody3D = a.shutter
	check(a.fired and mm.get_flag("market_ambush_west") and spawned.size() == 3 and in_room == 3 and (shutter.get_child(0) as CollisionShape3D).disabled,
		"walking past bursts the shutter up and three infected are inside (%d spawned, %d in the shop); saved as a flag" % [spawned.size(), in_room])
	var d0 := 0.0
	for i in spawned:
		d0 += (i as Node3D).global_position.distance_to(p.global_position)
	await seconds(4.0)
	var d1 := 0.0
	var roused := 0
	for i in spawned:
		d1 += (i as Node3D).global_position.distance_to(p.global_position)
		if (i as Infected).perception.state != Perception.Alert.CALM:
			roused += 1
	check(d1 < d0 - 3.0 and roused == spawned.size(), "they come out after the player (%.1f m -> %.1f m in all; %d roused)" % [d0, d1, roused])
	pop.kill_all()
	await seconds(0.5)
	var n0 := pop.alive_total
	p.global_position = Vector3(-628.5, G + 1.0, -9.0)
	await seconds(0.6)
	check(nm.fire_ambush(&"market_ambush_west").is_empty() and pop.alive_total == n0, "it fires once")

	# Fired before a load: open, nobody inside.
	mm.set_flag("market_ambush_stinky", true)
	await seconds(0.5)
	var b : Dictionary = nm.ambushes[&"market_ambush_stinky"]
	check(b.fired and (b.spawned as Array).is_empty() and (b.shutter.get_child(0) as CollisionShape3D).disabled,
		"an ambush fired before the load opens quietly, nobody inside")

	# The night raid.
	var lighting := region.get_node_or_null(^"Lighting")
	lighting.call("set_time_of_day", 12.0)
	p.global_position = Vector3(-675.0, G + 1.0, -9.0)
	await seconds(1.0)
	pop.kill_all()
	var raid := nm.raid
	var waves := []
	raid.wave_started.connect(func(i, n): waves.append([i, n]))
	var won := [false]
	raid.raid_won.connect(func(): won[0] = true)
	raid.fast = true
	raid.start()
	await frames(3)
	check(waves.size() == 1 and waves[0][1] == 4 and nm.camp_lights[0].visible, "the raid starts: the camp's lights go on (by day too) and four come (%s)" % [waves])
	var start_d := _mean_dist(raid.alive, MarketRaid.GOAL)
	await seconds(10.0)
	var later_d := _mean_dist(raid.alive, MarketRaid.GOAL)
	check(later_d < start_d - 20.0, "they come running for the barricade's gap (%.1f m -> %.1f m in 10 s)" % [start_d, later_d])
	for w in 3:
		for i in raid.alive:
			if is_instance_valid(i) and !i.is_dead:
				i.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
		await seconds(1.0)
	check(waves.size() == 3 and waves[1][1] == 5 and waves[2][1] == 6 and won[0] and raid.state == &"won"
		and raid.killed == raid.spawned_total and raid.spawned_total == 15,
		"three waves (%s), each after the last is dead; the raid is won with all %d of %d raiders killed" % [waves, raid.killed, raid.spawned_total])
	await frames(5)
	check(nm.lights_forced < 0.0 and !nm.camp_lights[0].visible, "after the raid the lights follow the time of day again (off at noon)")
	Damageable.god_mode = false


func _mean_dist(list: Array, to: Vector3) -> float:
	var s := 0.0
	var n := 0
	for i in list:
		if is_instance_valid(i):
			s += (i as Node3D).global_position.distance_to(to)
			n += 1
	return s / maxf(n, 1)
