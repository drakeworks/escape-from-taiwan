extends "res://tools/qa/test_case.gd"
## WP-108 power 1 (D-201): Lure Scream (誘嚎). Its syringe waits in the Nangang lab's cold store.
## Cast: a green haze settles where Zhen looks (the ground 9 m ahead here) and calls the infected within 26 m of
## it: calm ones go to it, one chasing Zhen loses him, stands dazed, then goes to it; one within 4 m of Zhen and
## one 40 m from the haze are not called. The haze pulses a call five times over 9 s, then is gone; the power
## costs 20 serum and recharges.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const OPEN := Vector3(-40.0, 1.1, 150.0)

var p : EFTPlayer
var caster : PowerCaster


func _spawn(at: Vector3) -> Infected:
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	return pop.spawn_at(NavigationServer3D.map_get_closest_point(map, at))


## A direction from OPEN along which the ground 9 m ahead is walkable straight from 6 and 12 m further on (the
## lanes here are narrow, walled and cut by kerbs): [aim, calm A's spot, calm B's spot, the direction].
func _pick() -> Array:
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	for dir in [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0.7, 0, -0.7), Vector3(-0.7, 0, -0.7)]:
		var d : Vector3 = dir.normalized()
		var perp := d.cross(Vector3.UP)
		var aim := Vector3(OPEN.x, 0.0, OPEN.z) + d * 9.0
		var goal := NavigationServer3D.map_get_closest_point(map, aim)
		var ok := goal.distance_to(aim) < 1.0
		var spots := []
		for along in [6.0, 12.0]:
			var a := NavigationServer3D.map_get_closest_point(map, aim + d * along + perp * 0.5)
			var path := NavigationServer3D.map_get_path(map, a, goal, true)
			var length := 0.0
			for i in range(1, path.size()):
				length += path[i - 1].distance_to(path[i])
			ok = ok and path.size() > 0 and path[path.size() - 1].distance_to(goal) < 1.0 and length < a.distance_to(goal) * 1.3 + 1.0
			spots.append(a)
		if ok:
			return [aim, spots[0], spots[1], d]
	return [Vector3(OPEN.x - 9.0, 0.0, OPEN.z), OPEN + Vector3(-15, 0, 0), OPEN + Vector3(-21, 0, 0), Vector3(-1, 0, 0)]


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	caster = p.get_node("PowerCaster") as PowerCaster
	var def := caster.definition(&"lure_scream")
	var in_lab := NangangLab.CONTAINERS.any(func(c): return c[0] == "lab/cold_1" and c.size() > 6 and (c[6] as Array).has(&"syringe_lure"))
	check(def != null and ItemDatabase.get_item(&"syringe_lure") is PowerUnlockItemPD and in_lab and def.serum_cost == 20.0 and def.cooldown == 20.0,
		"Lure Scream is a power resource (20 serum, 20 s); its syringe is in the Nangang lab's cold store")
	(ItemDatabase.get_item(&"syringe_lure") as PowerUnlockItemPD).use(p)
	caster.equip(&"lure_scream")

	var pick := _pick()
	var aim : Vector3 = pick[0]
	place_player(p, OPEN, aim)
	await frames(5)
	var calm_a := _spawn(pick[1])
	var calm_b := _spawn(pick[2])
	var back : Vector3 = -pick[3]
	var chaser := _spawn(OPEN + back * 6.5)
	var close := _spawn(OPEN + back * 2.5)
	var far := _spawn(aim + (aim - Vector3(OPEN.x, 0.0, OPEN.z)).normalized() * 40.0)
	await seconds(1.0)
	var all := [calm_a, calm_b, chaser, close, far]
	for inf in all:
		inf.perception.set_active(false)
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
	chaser.state_machine.transition_to(&"Chase")
	close.state_machine.transition_to(&"Chase")
	await frames(2)
	var chasing_before : bool = chaser.current_state() in [&"Chase", &"Attack"] and close.current_state() in [&"Chase", &"Attack"]

	var holder := {"fx": null}
	caster.cast_effect.connect(func(_id, fx): holder.fx = fx)
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	var cast_ok := caster.cast()
	await wait_until(func(): return holder.fx != null, 2.0)
	var fx = holder.fx
	await frames(2)
	var lure : Vector3 = fx.lure if fx else Vector3.ZERO
	var walk : Vector3 = fx.lure_walk if fx else Vector3.ZERO
	var pulled : Array = fx.pulled.map(func(e): return e[0]) if fx else []
	var how := {}
	if fx:
		for e in fx.pulled:
			how[e[0]] = e[1]
	check(cast_ok and fx != null and _flat(lure, aim) < 2.5 and absf(lure.y - aim.y) < 0.6 and _flat(lure, OPEN) > 5.0 and p.get_attribute("serum").value_current == 80.0,
		"the haze settles where Zhen looks (%.1f m from the aimed ground point; %s vs %s); 20 serum spent" % [_flat(lure, aim), lure, aim])
	check(chasing_before and pulled.has(calm_a) and pulled.has(calm_b) and how.get(calm_a) == &"turned" and calm_a.current_state() == &"Investigate"
		and how.get(chaser) == &"broke_off" and chaser.current_state() == &"Stunned" and !pulled.has(close) and close.current_state() in [&"Chase", &"Attack"] and !pulled.has(far),
		"calm infected go to it; the one chasing Zhen loses him and stands dazed; the one within 4 m and the one 40 m off are not called (%s; %s %s %s %s; far %.1f m)" % [[how.get(calm_a), how.get(calm_b), how.get(chaser), how.get(close), how.get(far)], calm_a.current_state(), chaser.current_state(), close.current_state(), chasing_before, _flat(far.global_position, lure)])

	var d_a := _flat(calm_a.global_position, walk)
	var wr : WeakRef = weakref(fx)
	var pulses := 0
	var t0 := Time.get_ticks_msec()
	var chaser_states := []
	var closest := d_a
	while wr.get_ref() != null and Time.get_ticks_msec() - t0 < 14000:
		pulses = wr.get_ref().pulses
		if !(chaser.current_state() in chaser_states):
			chaser_states.append(chaser.current_state())
		closest = minf(closest, _flat(calm_a.global_position, walk))
		await frames(1)
	var chaser_investigating := chaser_states.has(&"Investigate")
	fx = null
	var gone := wr.get_ref() == null
	check(chaser_investigating and closest < 2.5,
		"after the daze the chaser goes to the haze (%s); the calm one walks to it (%.1f m -> %.1f m)" % [chaser_states, d_a, closest])
	check(gone and pulses == 5 and caster.cooldown_left(&"lure_scream") > 0.0,
		"the haze pulses its call %d times over 9 s and is gone; the power recharges" % pulses)
	Damageable.god_mode = false
