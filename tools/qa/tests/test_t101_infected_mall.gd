extends "res://tools/qa/test_case.gd"
## WP-125: infected in the Taipei 101 mall and parking (story mode). Every mall level that streams in gets
## a navmesh and two zones in one shared group, so however many levels the atrium shows, at most 4
## mall infected are alive (KI-035). Navigation links run along the escalators (both ways) and down the
## parking ramps, so paths cross levels. Parking levels get two zones each.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"

var p : EFTPlayer
var streamer : T101FloorStreamer
var fp : T101FloorPopulation
var pop : PopulationManager


func _hold(at: Vector3, keys: Array) -> bool:
	p.set_physics_process(false)
	p.velocity = Vector3.ZERO
	p.global_position = at
	return await wait_until(func(): return keys.all(func(k): return fp.is_ready(k)), 60.0)


## Path from the navmesh point nearest [param from] to the one nearest [param to]: [gap at the end, points,
## the target's navmesh point].
func _ends_near(from: Vector3, to: Vector3) -> Array:
	var map := p.get_world_3d().navigation_map
	var a := NavigationServer3D.map_get_closest_point(map, from)
	var b := NavigationServer3D.map_get_closest_point(map, to)
	var path := NavigationServer3D.map_get_path(map, a, b, true)
	var gap : float = path[path.size() - 1].distance_to(b) if path.size() else 999.0
	return [gap, path.size(), b]


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var region := get_tree().current_scene as TaipeiRegion
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	streamer = get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	fp = region.floor_population
	pop = PopulationManager.find(get_tree())

	# Mall: every level, one shared cap.
	var at := T101Mall.ATRIUM
	var y1 := T101Spec.elevation(1)
	var mall_keys := ["P:-1", "P:1", "P:2", "P:3", "P:4", "P:5"]
	var ok := await _hold(Vector3(at.position.x + 12.0, y1 + 1.0, at.position.y - 3.0), mall_keys)
	var mall_zones := []
	for k in mall_keys:
		mall_zones.append_array(fp.zones_of(k))
	check(ok and mall_zones.size() == 12 and mall_zones.all(func(z): return z.group == T101FloorPopulation.MALL_GROUP and pop.zones.has(z) and z.enabled)
		and int(pop.group_caps.get(T101FloorPopulation.MALL_GROUP, 0)) == 4,
		"all six mall levels stream in with a navmesh and two zones each (%d), one shared cap of 4; the largest bake took %.0f ms on a worker" % [mall_zones.size(),
		mall_keys.map(func(k): return (fp.floors[k].nav as T101FloorNav).bake_ms if fp.floors.has(k) else 0.0).max()])
	pop.global_budget = 30
	pop.auto_spawn = true
	var most := 0
	for i in 60:
		await seconds(0.25)
		most = maxi(most, pop.group_alive(T101FloorPopulation.MALL_GROUP))
	var alive := pop.managed.filter(func(i): return is_instance_valid(i) and i.get_parent() != pop.pool and !i.is_dead and String(i.get_meta(&"spawn_zone", &"")).begins_with("t101_mall_"))
	var on_levels := alive.all(func(i): return mall_keys.any(func(k): return absf(i.global_position.y - T101Spec.elevation(int(k.get_slice(":", 1)))) < 0.6))
	check(most == 4 and alive.size() == 4 and on_levels, "with a budget of 30 the mall never holds more than 4 infected (most %d), each standing on a mall level" % most)
	pop.auto_spawn = false

	# Escalator: a path from 1F to 2F.
	var escs := (streamer.loaded["P:1"] as Node).find_children("Escalator_up*", "T101Escalator", true, false)
	var e := escs[0] as T101Escalator
	var top := e.bottom + e.dir * (e.rise / tan(T101Escalator.ANGLE)) + Vector3(0, e.rise, 0)
	var r := _ends_near(e.bottom - e.dir * 4.0, top + e.dir * 4.0)
	var r_down := _ends_near(top + e.dir * 4.0, e.bottom - e.dir * 4.0)
	var links := (streamer.loaded["P:1"] as Node).find_children("EscalatorLink_*", "NavigationLink3D", true, false).size()
	check(links >= 4 and r[0] < 1.0 and r_down[0] < 1.0 and absf((r[2] as Vector3).y - T101Spec.elevation(2)) < 0.8 and absf((r_down[2] as Vector3).y - y1) < 0.8, "paths cross the escalators between 1F and 2F both ways (%d links on 1F; ends %.2f and %.2f m off)" % [links, r[0], r_down[0]])

	# Parking: zones and the ramp down.
	var yk := T101Spec.elevation(-2)
	ok = await _hold(Vector3(-100.0, yk + 1.0, 10.0), ["K:-2", "K:-3"])
	await wait_until(func(): return fp.floors["K:-2"].has("links"), 5.0)      # the ramp is joined a moment after the floor (WP-240)
	await seconds(0.3)
	var kz := fp.zones_of("K:-2") + fp.zones_of("K:-3")
	var lane := T101Parking.down_lane(-2)
	var cx := lane.get_center().x
	var r_ramp := _ends_near(Vector3(cx, yk, lane.position.y - 4.0), Vector3(cx, T101Spec.elevation(-3), lane.end.y + 4.0))
	check(ok and kz.size() == 4 and kz.all(func(z): return pop.zones.has(z) and z.group == &"") and r_ramp[0] < 1.0,
		"parking levels B2 and B3 get two zones each; a path runs down the ramp from B2 to B3 (ends %.2f m off)" % r_ramp[0])
	Damageable.god_mode = false
	p.set_physics_process(true)
