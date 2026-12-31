extends "res://tools/qa/test_case.gd"
## WP-155 (D-224): agents avoid one that has stopped (KI-022). Avoidance was on and tested for agents on the
## move (test_eft_groups); an agent that stopped no longer told the avoidance server its velocity, which kept the
## last one, so others steered as if it were still walking on and ran into it.
## - A walks to a spot on an open lane and stops there; its avoidance velocity is then zero.
## - B walks a path straight through A's spot: it steers round A (never closer than 0.75 m, centre to centre)
##   and arrives; A is not shoved. Before the fix B stopped against A (0.70 m, the bodies touching) and stayed:
##   with equal priorities it expected A to step aside half the way. A stopped agent now takes the top priority.
## - The same with B coming the other way (A's stale velocity would have pointed at B).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)   # Lane A by the parking lot (open, on the navmesh; test_eft_groups)

var map : RID


func _agent(at: Vector3) -> AIAgent:
	var a := (load("res://framework/ai/ai_agent.tscn") as PackedScene).instantiate() as AIAgent
	(a.get_node("NavigationAgent3D") as NavigationAgent3D).avoidance_enabled = true
	a.get_node("StateMachine").free()   # the framework agent wanders by default; this one only goes where it is told
	get_tree().current_scene.add_child(a)
	a.global_position = NavigationServer3D.map_get_closest_point(map, at) + Vector3(0, 0.1, 0)
	return a


## Runs B from [param from] to [param to] past a stopped A at SPOT; [closest, arrived, A moved].
func _pass(a: AIAgent, from: Vector3, to: Vector3) -> Array:
	var b := _agent(from)
	await frames(5)
	var goal := NavigationServer3D.map_get_closest_point(map, to)
	b.move_to(goal)
	var a0 := a.global_position
	var closest := 99.0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 25000 and !b.has_arrived():
		await get_tree().physics_frame
		closest = minf(closest, Vector2(a.global_position.x - b.global_position.x, a.global_position.z - b.global_position.z).length())
	if !b.has_arrived():
		print("DIAG from %s to %s: b at %s, a at %s (started %s)" % [from, goal, b.global_position, a.global_position, a0])
	var arrived := Vector2(b.global_position.x - goal.x, b.global_position.z - goal.z).length() < 1.5
	var shoved := Vector2(a.global_position.x - a0.x, a.global_position.z - a0.z).length()
	b.queue_free()
	await frames(3)
	return [closest, arrived, shoved]


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	var p := find_player()
	place_player(p, SPOT + Vector3(8, 0.9, 0), SPOT + Vector3(0, 0.9, 0))   # near: the district's navmesh is about the player
	p.set_physics_process(false)
	map = p.get_world_3d().navigation_map
	await wait_until(func(): return NavigationServer3D.map_get_closest_point_owner(map, SPOT).is_valid(), 60.0)

	var a := _agent(SPOT + Vector3(0, 0, 7))
	await frames(5)
	a.move_to(NavigationServer3D.map_get_closest_point(map, SPOT))
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 20000 and !a.has_arrived():
		await get_tree().physics_frame
	await frames(10)
	var v := a.nav_agent.velocity   # what the agent last told the avoidance server
	check(a.has_arrived() and v.length() < 0.05, "A walked to the spot and stopped; its avoidance velocity is %s" % v)

	var same := await _pass(a, SPOT + Vector3(0, 0, 7), SPOT + Vector3(0, 0, -7))
	check(same[1] and same[0] > 0.75 and same[2] < 0.3,
		"B walks through A's spot the way A came: steers round it (closest %.2f m), arrives (%s); A moved %.2f m" % same)
	var back := await _pass(a, SPOT + Vector3(0, 0, -7), SPOT + Vector3(0, 0, 7))
	check(back[1] and back[0] > 0.75 and back[2] < 0.3,
		"B comes the other way: steers round A (closest %.2f m), arrives (%s); A moved %.2f m" % back)
	a.queue_free()
	Damageable.god_mode = false
