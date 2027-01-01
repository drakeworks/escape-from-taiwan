extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 6000
## Exploration: at the game's own spawn zones, do infected that have noticed Zhen get to him? Two a zone, he stands still within a short walk.
##   REGION=taipei [LOOT=1] <godot> --headless --audio-driver Dummy --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/come_probe.gd
## At true speed (no --fixed-fps): until KI-121 is put right, infected are nearly blind in faster runs. FIRST_PLAYTHROUGH_PLAN.md.
var p : EFTPlayer
var pop : PopulationManager
func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	var id := OS.get_environment("REGION")
	CogitoSceneManager.start_new_game(RegionManager.get_definition(StringName(id)).scene_path)
	var t0 := Time.get_ticks_msec()
	while !(get_tree().current_scene != null and RegionManager.current_id == StringName(id) and find_player() != null and !CogitoSceneManager.is_loading) and Time.get_ticks_msec() - t0 < 90000:
		OS.delay_msec(16); await get_tree().process_frame
	await frames(120)
	p = find_player() as EFTPlayer
	pop = PopulationManager.find(get_tree())
	var map := p.get_world_3d().navigation_map
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	var zs := pop.zones.duplicate()
	var step := maxf(1.0, zs.size() / 14.0)
	var sent := 0; var came := 0; var tried := 0; var no_way := 0; var times := []
	var k := 0.0
	while int(k) < zs.size():
		var zz = zs[int(k)]; k += step
		if !is_instance_valid(zz): continue
		var z : InfectedSpawnZone = zz
		var at := z.global_position
		p.global_position = at; p.velocity = Vector3.ZERO
		var g := Vector3.ZERO
		var c0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - c0 < 9000:
			p.global_position = at; p.velocity = Vector3.ZERO
			g = NavigationServer3D.map_get_closest_point(map, at)
			if g != Vector3.ZERO and Vector2(g.x - at.x, g.z - at.z).length() < 12.0: break
			OS.delay_msec(16); await get_tree().physics_frame
		if !is_instance_valid(zz): continue
		var nav := Vector3.ZERO
		for a in 12:
			var q := z.random_point(rng)
			var n := NavigationServer3D.map_get_closest_point(map, q)
			if Vector2(n.x - q.x, n.z - q.z).length() < 1.5 and z.contains(n) and absf(n.y - q.y) < 0.75: nav = n; break
		if nav == Vector3.ZERO:
			print("PROBE come %s zone %s: no walkable spot in it (middle %s, nearest ground %s, size %s)" % [id, z.zone_id, at.snapped(Vector3.ONE * 0.1), g.snapped(Vector3.ONE * 0.1), z.size]); continue
		var stand := Vector3.ZERO
		for a in 40:
			var ang := rng.randf() * TAU
			var n := NavigationServer3D.map_get_closest_point(map, nav + Vector3(cos(ang), 0, sin(ang)) * rng.randf_range(7.0, 11.0))
			var path := NavigationServer3D.map_get_path(map, nav, n, true)
			if path.size() < 2 or path[-1].distance_to(n) > 0.4 or n.distance_to(nav) < 6.0: continue
			var len_ := 0.0
			for i in path.size() - 1: len_ += path[i].distance_to(path[i + 1])
			if len_ < 16.0: stand = n; break
		if stand == Vector3.ZERO: no_way += 1; continue
		tried += 1
		place_player(p, stand + Vector3(0, 0.1, 0), nav + Vector3(0, 1.0, 0))
		p.velocity = Vector3.ZERO
		await frames(10)
		var them := []
		for i in 2:
			var inf := pop.spawn_at(nav, z.zone_id); await frames(2)
			inf.perception.notice_hit(p.global_position); them.append(inf)
		sent += 2
		var done := {}
		for t in 60 * 22:
			for i in 2:
				if !done.has(i) and is_instance_valid(them[i]) and them[i].global_position.distance_to(p.global_position) < 2.0: done[i] = t / 60.0
			if done.size() == 2: break
			await get_tree().physics_frame
		came += done.size(); times.append_array(done.values())
		for i in 2:
			if !done.has(i):
				var inf : Infected = them[i]
				var path := NavigationServer3D.map_get_path(map, inf.global_position, p.global_position, true)
				print("PROBE come %s NOT zone %s: from %s to him %s; stands %.1f m off at %s, %s, sees him %s, aware %.2f, path ends %.1f m from him" % [id, z.zone_id, nav.snapped(Vector3.ONE * 0.1), stand.snapped(Vector3.ONE * 0.1), inf.global_position.distance_to(p.global_position), inf.global_position.snapped(Vector3.ONE * 0.1), inf.current_state(), inf.perception.can_see_target, inf.perception.awareness, path[-1].distance_to(p.global_position) if path.size() else -1.0])
		pop.kill_all(); await frames(5)
	times.sort()
	print("PROBE come %s: %d zones, %d tried (%d without a place to stand), %d of %d infected reached him; typical %.1f s, slowest %.1f s" % [id, zs.size(), tried, no_way, came, sent, times[times.size() / 2] if times.size() else -1.0, times[-1] if times.size() else -1.0])
	if OS.get_environment("LOOT") != "": await _loot(id)
	check(true, "done")

func _loot(id: String) -> void:
	var tot := {}; var n := 0; var empty := 0; var hunger := 0.0; var thirst := 0.0
	for c in get_tree().root.find_children("*", "LootContainer", true, false):
		if c.persistent_storage: continue
		n += 1; c.fill()
		var any := false
		for s in c.inventory_data.inventory_slots:
			if s == null: continue
			any = true
			var it = s.inventory_item
			var d = EFTItemData.of(it)
			var k : String = String(d.id) if d else it.name
			tot[k] = int(tot.get(k, 0)) + s.quantity
			if "hunger_restore" in it: hunger += it.hunger_restore * s.quantity; thirst += it.thirst_restore * s.quantity
		if !any: empty += 1
	var keys := tot.keys(); keys.sort_custom(func(a, b): return tot[a] > tot[b])
	print("PROBE loot %s: %d containers (%d empty), food for %.1f in-game days, drink for %.1f" % [id, n, empty, hunger / 50.0, thirst / 80.0])
	print("PROBE loot %s items: %s" % [id, ", ".join(keys.map(func(k): return "%s %d" % [k, tot[k]]))])
