extends "res://tools/qa/test_case.gd"
## WP-144 stage 2: guards and infected, saved kills, falling back.
## - An infected in plain sight of a guard is shot ("Infected, left side!") and killed; an infected that
##   gets close goes for the guard (the infected target Penglai's guards too, and their blows land).
## - A guard with a save_id killed: flag penglai_dead_<id>, and is_dead_saved() says so.
## - Hurt below half health by the player, a guard falls back away from them.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)

var p : EFTPlayer


func _guard(at: Vector3) -> PenglaiGuard:
	var g := (load("res://game/characters/penglai/penglai_guard.tscn") as PackedScene).instantiate() as PenglaiGuard
	g.post_facing = Vector3(0, 0, -1)
	get_tree().current_scene.add_child(g)
	g.global_position = at
	return g


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var sh = get_tree().current_scene.find_child("XinyiSouth", true, false).get("safehouse")
	var hide : Vector3 = sh.flat_point(2.0, 2.0, 1.0)
	place_player(p, hide, hide + Vector3(0, 0, -1))
	var g := _guard(SPOT)
	await seconds(1.5)
	g.perception.light_override = 1.0

	# An infected in plain sight: shot and killed.
	var inf := StoryKit.infected(get_tree().current_scene, SPOT + Vector3(0.5, 0.2, -14.0)) as Infected
	await frames(5)
	inf.perception.set_active(false)   # standing, unaware: only the guard acts
	var engaged := await wait_until(func(): return g.current_mode() == "COMBAT" and g.target == inf, 6.0)
	var killed := await wait_until(func(): return inf.is_dead, 25.0)
	check(engaged and killed and g.shots > 0, "an infected in plain sight: the guard engages it (%s) and kills it (%s, %d shots)" % [engaged, killed, g.shots])
	var back := await wait_until(func(): return g.current_mode() == "POST", 30.0)
	check(back, "then back to its post (%s)" % g.current_mode())

	# An infected that gets close goes for the guard.
	g.base_accuracy = 0.0   # it cannot hit: the infected reaches it
	var hp0 := g.health.value_current
	var inf2 := StoryKit.infected(get_tree().current_scene, SPOT + Vector3(-0.5, 0.2, -3.0)) as Infected
	await frames(5)
	inf2.perception.light_override = 1.0
	var hunted := await wait_until(func(): return inf2.perception.target == g, 10.0)
	var bitten := await wait_until(func(): return g.health.value_current < hp0, 20.0)
	check(hunted and bitten, "an infected close by goes for the guard (%s) and hurts it (%.0f -> %.0f)" % [hunted, hp0, g.health.value_current])
	Damageable.deal(inf2, DamageInfo.new(10000.0, DamageInfo.Type.BLUNT, p))

	# Hurt below half by the player: it falls back.
	var g2 := _guard(SPOT + Vector3(6.0, 0, 6.0))
	await seconds(1.0)
	place_player(p, SPOT + Vector3(6.0, 0.9, -6.0), SPOT + Vector3(6.0, 0, 6.0))
	await frames(10)
	var d0 := g2.global_position.distance_to(p.global_position)
	Damageable.deal(g2, DamageInfo.new(70.0, DamageInfo.Type.BULLET, p))
	var fell := await wait_until(func(): return g2.global_position.distance_to(p.global_position) > d0 + 2.0, 8.0)
	check(fell and !g2.is_dead, "hurt below half by the player, it falls back (%.1f m -> %.1f m)" % [d0, g2.global_position.distance_to(p.global_position)])

	# A saved kill.
	g2.save_id = "test/gate_1"
	Damageable.deal(g2, DamageInfo.new(1000.0, DamageInfo.Type.BULLET, p))
	await frames(5)
	check(g2.is_dead and get_node("/root/MissionManager").get_flag("penglai_dead_test/gate_1", false) and PenglaiGuard.is_dead_saved(get_tree(), "test/gate_1")
			and !PenglaiGuard.is_dead_saved(get_tree(), "test/gate_2"),
		"a guard with a save_id killed: its death is remembered")
	g.base_accuracy = 0.72
