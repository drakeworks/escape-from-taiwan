extends "res://tools/qa/perf/horde_profile.gd"
## WP-174: A/B of the rest skip (standing agents and corpses), each alternated ROUNDS times in the same run (headless timing is noisy).
const ROUNDS := 4


func _ab(label: String, set_on: Callable) -> Dictionary:
	var on_sum := 0.0
	var off_sum := 0.0
	var on_pr := 0.0
	var off_pr := 0.0
	for r in ROUNDS:
		set_on.call(false)
		var a := await _measure("%s: off" % label)
		set_on.call(true)
		var b := await _measure("%s: on" % label)
		off_sum += a.physics_ms
		off_pr += a.process_ms
		on_sum += b.physics_ms
		on_pr += b.process_ms
	var res := {"label": label, "off_ms": off_sum / ROUNDS, "on_ms": on_sum / ROUNDS, "off_process_ms": off_pr / ROUNDS, "on_process_ms": on_pr / ROUNDS}
	print("AB %-44s physics off %6.2f on %6.2f (saved %5.2f) | process off %6.2f on %6.2f (saved %5.2f)" % [label, res.off_ms, res.on_ms, res.off_ms - res.on_ms, res.off_process_ms, res.on_process_ms, res.off_process_ms - res.on_process_ms])
	return res


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player()
	pop = get_tree().get_first_node_in_group("population_manager") as PopulationManager
	pop.auto_spawn = false
	pop.kill_all()
	await place_player(p, WATCH, WATCH + Vector3(0, 0, 10))
	p.set_physics_process(false)
	Damageable.god_mode = true
	await seconds(1.0)
	var out := []
	out.append(await _measure("no infected"))
	# 40 standing infected, 8-30 m: the rest skip.
	_spawn(40, 8.0, 30.0, 25)
	await seconds(3.0)
	out.append(await _ab("40 idle 8-30 m, rest skip", func(on): AIAgent.rest_skip = on))
	await _clear()
	# 40 corpses: the rest skip.
	_spawn(40, 8.0, 30.0, 28)
	await seconds(2.0)
	pop.kill_all()
	await seconds(3.0)
	out.append(await _ab("40 corpses, rest skip", func(on): AIAgent.rest_skip = on))
	AIAgent.rest_skip = true
	Damageable.god_mode = false
	var f := FileAccess.open("user://horde_ab.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(out, "\t"))
	check(true, "A/B recorded (user://horde_ab.json)")
