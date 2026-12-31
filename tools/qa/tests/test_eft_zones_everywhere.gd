extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1200
## KI-079: in every region the places the dead come from are known to the population manager, and with the spawning on (the tests have it off) some of them
## are there within a minute of standing in the street. Until 0257 the zones of New Taipei, Tamsui, Keelung and Songshan were added after the
## manager had looked for them: nobody walked there but in the raids.

## region -> where he stands: in the middle of its streets.
const REGIONS := {"taipei/taipei_region": Vector3(-40.0, 1.2, 150.0), "new_taipei/new_taipei_landing": Vector3(-140.0, 1.2, 20.0), "tamsui/tamsui_region": Vector3(-40.0, 1.0, 0.0),
	"keelung/keelung_region": Vector3(20.0, 1.0, 0.0), "songshan/songshan_region": Vector3(-60.0, 1.0, 56.0)}


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	for r : String in REGIONS:
		CogitoSceneManager.start_new_game("res://game/world/regions/%s.tscn" % r)
		await seconds(1.0)
		await wait_until(func(): return StoryKit.player(get_tree()) != null and PopulationManager.find(get_tree()) != null, 120.0)
		await frames(90)
		var pop := PopulationManager.find(get_tree())
		var there := pop.get_children().filter(func(c): return c is InfectedSpawnZone)
		var unknown := there.filter(func(z): return !(z in pop.zones)).map(func(z): return z.zone_id)
		check(there.size() > 5 and unknown.is_empty(), "%s: %d zones, all known (not: %s)" % [r.get_file(), there.size(), unknown])
		var p := StoryKit.player(get_tree())
		p.global_position = REGIONS[r]
		await wait_until(func(): return NavigationServer3D.map_get_closest_point_owner(p.get_world_3d().navigation_map, p.global_position).is_valid(), 200.0)
		pop.auto_spawn = true
		var ok := await wait_until(func(): return pop.alive_total >= 3, 60.0)
		check(ok, "%s: somebody walks there (%d of %d)" % [r.get_file(), pop.alive_total, pop.global_budget])
		# A scene that wants the street to itself (0257: a stray one ended the talk with Commander Ko).
		var came := [0]
		var count := func(_i, _z): came[0] += 1
		pop.infected_spawned.connect(count)
		pop.hush(true)
		await seconds(4.0)
		var left := pop.managed.filter(func(i): return is_instance_valid(i) and i.get_parent() != pop.pool and !i.is_dead and i.perception.state != Perception.Alert.ALERTED and !pop._seen(i.global_position + Vector3(0, 1.2, 0)))
		check(left.is_empty() and came[0] == 0, "%s: hushed, the street is empty and stays so (%d left, %d came)" % [r.get_file(), left.size(), came[0]])
		pop.hush(false)
		pop.infected_spawned.disconnect(count)
		pop.auto_spawn = false
