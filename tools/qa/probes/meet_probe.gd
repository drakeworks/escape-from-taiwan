extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 6000
## Exploration: who he meets on a walk. The game's own spawning on; he walks (3.8 m a second) from place to place along the walkable ground.
##   REGION=taipei LEG=0 <godot> --headless --audio-driver Dummy --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/meet_probe.gd
## At true speed (no --fixed-fps): until KI-121 is put right, infected are nearly blind in faster runs. FIRST_PLAYTHROUGH_PLAN.md.
const LEGS := {
	"taipei": [Vector3(-18, 1, 140), Vector3(60, 1, 60), Vector3(160, 1, 10), Vector3(-160, 1, 60), Vector3(-400, 1, 60), Vector3(-640, 1, 0)],
	"keelung": [Vector3(-540, 1, 0), Vector3(-300, 1, 0), Vector3(-60, 1, 0), Vector3(30, 1, -20), Vector3(100, 1, -200)],
	"tamsui": [Vector3(150, 1, 0), Vector3(-100, 1, 0), Vector3(-6, 1, 39), Vector3(-190, 1, -34)],
	"new_taipei": [Vector3(-20, 1, 0), Vector3(-150, 1, 0), Vector3(-152, 1, -110), Vector3(-372, 1, 30)],
	"songshan": [Vector3(0, 1, 56), Vector3(-66, 1, 14), Vector3(0, 1, -54), Vector3(155, 1, -40)]}
func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = true
	var id := OS.get_environment("REGION")
	CogitoSceneManager.start_new_game(RegionManager.get_definition(StringName(id)).scene_path)
	var t0 := Time.get_ticks_msec()
	while !(get_tree().current_scene != null and RegionManager.current_id == StringName(id) and find_player() != null and !CogitoSceneManager.is_loading) and Time.get_ticks_msec() - t0 < 90000:
		OS.delay_msec(16); await get_tree().process_frame
	await frames(60)
	var p := find_player() as EFTPlayer
	var pop := PopulationManager.find(get_tree())
	var legs : Array = LEGS[id]
	var at : Vector3 = legs[0]
	var t := 0.0; var near_t := 0.0; var chased_t := 0.0; var quiet := 0.0; var longest := 0.0; var met := {}; var chasers := {}; var blows := [0]; var gaps := []; var most := 0
	p.damageable.damaged.connect(func(_i): blows[0] += 1)
	var far := 0.0
	var leg := int(OS.get_environment("LEG"))
	at = legs[leg]
	var ground := NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, at)
	place_player(p, at + Vector3(0, 0.3, 0), legs[leg + 1]); await seconds(1.5)
	var hops := 0
	var was := p.global_position
	for k in [leg + 1]:
		var to : Vector3 = legs[k]
		press("forward")
		while Vector2(to.x - p.global_position.x, to.z - p.global_position.z).length() > 3.0 and t < 62.0:
			p.look_at(Vector3(to.x, p.global_position.y, to.z))
			await get_tree().physics_frame
			if int(t * 60.0) % 60 == 59:
				var went := Vector2(p.global_position.x - was.x, p.global_position.z - was.z).length()
				far += went
				if went < 1.0:      # something in the way: past it
					hops += 1
					p.global_position += Vector3(to.x - p.global_position.x, 0, to.z - p.global_position.z).normalized() * 2.5 + Vector3(0, 0.4, 0)
				was = p.global_position
			t += 1.0 / 60.0
			if int(t * 60.0) % 30 == 0:
				var n := 0; var c := 0
				for inf in pop.managed:
					if !is_instance_valid(inf) or inf.is_dead: continue
					var d : float = inf.global_position.distance_to(p.global_position)
					if d < 25.0: n += 1; met[inf.get_instance_id()] = true
					if d < 25.0 and inf.current_state() in [&"Chase", &"Attack"]: c += 1; chasers[inf.get_instance_id()] = true
				most = maxi(most, n)
				if n > 0: near_t += 0.5
				if c > 0:
					chased_t += 0.5
					if quiet > 5.0: gaps.append(roundi(quiet))
					quiet = 0.0
				else: quiet += 0.5; longest = maxf(longest, quiet)
	gaps.append(roundi(quiet))
	print("PROBE meet %s leg " % id + str(leg) + " (hops %d) " % hops + "%4.0f m in %3.0f s: %d infected came within 25 m (most at once %d), %d chased him; somebody near %2.0f%% of the time, chased %2.0f%%; quiet stretches %s s" % [far, t, met.size(), most, chasers.size(), 100.0 * near_t / t, 100.0 * chased_t / t, gaps])
	check(true, "done")
