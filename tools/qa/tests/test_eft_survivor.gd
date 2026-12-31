extends "res://tools/qa/test_case.gd"
## WP-052: the placeholder survivor. Waits in the Lane B walk-up; interacting toggles follow / wait; it
## follows the player and holds position when told; it fights an infected that comes close; infected
## attack it (nearest visible human); it flees when badly hurt. Free roam: no damage, no fighting.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const OPEN := Vector3(-40.0, 1.1, 150.0)   # Lane A x Lane B

var p : EFTPlayer
var pic : Node
var sv : Survivor


func _infected(pos: Vector3) -> Infected:
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, pos))
	await seconds(0.8)
	return inf


func _put_survivor(at: Vector3) -> void:
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	sv.global_position = NavigationServer3D.map_get_closest_point(map, at) + Vector3(0, 0.1, 0)
	sv.velocity = Vector3.ZERO
	sv.stop()
	await frames(3)


func _setup() -> void:
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	pic = p.player_interaction_component
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	sv = xs.survivor


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	await _setup()
	await seconds(1.0)
	check(sv != null and sv.current_state() == &"Wait" and EntityRegistry.get_entities(&"survivor").has(sv) and sv.interaction_text.begins_with("Talk to")
		and sv.global_position.distance_to(XinyiSouth.SURVIVOR_POS) < 1.0,
		"a placeholder survivor waits in the Lane B walk-up (%s), offering \"%s\"" % [sv.current_state() if sv else "-", sv.interaction_text if sv else ""])

	# Follow.
	place_player(p, OPEN, OPEN + Vector3(0, 0, -5))
	await _put_survivor(OPEN + Vector3(0, 0, 3))
	sv.toggle_mode(pic)
	var following := sv.mode == &"Follow" and sv.current_state() == &"Follow"
	place_player(p, OPEN + Vector3(0, 0, -12), OPEN + Vector3(0, 0, -20))
	var caught := await wait_until(func(): return sv.global_position.distance_to(p.global_position) < 4.0, 12.0)
	check(following and caught, "told to follow, it walks after the player (%.1f m behind)" % sv.global_position.distance_to(p.global_position))

	# Wait.
	sv.toggle_mode(pic)
	await frames(5)
	var at := sv.global_position
	place_player(p, OPEN + Vector3(0, 0, -24), OPEN + Vector3(0, 0, -30))
	await seconds(4.0)
	check(sv.mode == &"Wait" and sv.current_state() == &"Wait" and sv.global_position.distance_to(at) < 0.8, "told to wait, it stays put while the player walks away (moved %.2f m)" % sv.global_position.distance_to(at))

	# Fight: an infected that does not notice anyone comes close.
	await _put_survivor(OPEN)
	var inf := await _infected(OPEN + Vector3(3.5, 0, 0))
	inf.perception.set_active(false)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.stop()
	var h0 := inf.health.value_current
	var fought := await wait_until(func(): return sv.current_state() == &"Fight", 4.0)
	await wait_until(func(): return inf.health.value_current <= h0 - 30.0 or inf.is_dead, 8.0)
	check(fought and (inf.health.value_current <= h0 - 30.0 or inf.is_dead), "an infected comes within 7 m: it fights it in melee (infected %.0f -> %.0f)" % [h0, inf.health.value_current])
	if is_instance_valid(inf) and !inf.is_dead:
		inf.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.ENVIRONMENTAL))
	await seconds(1.5)

	# Infected attack it: the player is far away and out of sight.
	place_player(p, OPEN + Vector3(0, 0, -60), OPEN + Vector3(0, 0, -80))
	await _put_survivor(OPEN)
	sv.set_mode(&"Wait")
	sv.health.set_attribute(100.0, 100.0)
	var hunter := await _infected(OPEN + Vector3(0, 0, 6))
	hunter.facing_node.rotation.y = 0.0   # facing -Z, toward the survivor
	var targeted := await wait_until(func(): return hunter.perception.target == sv and hunter.perception.can_see_target, 6.0)
	var hurt := await wait_until(func(): return sv.health.value_current < 100.0, 15.0)
	check(targeted and hurt, "an infected picks the survivor as its target (the nearest visible human) and attacks it (health %.0f)" % sv.health.value_current)

	# Flee when badly hurt.
	sv.health.set_attribute(25.0, 100.0)
	sv.damageable.apply_damage(DamageInfo.new(1.0, DamageInfo.Type.BLUNT, hunter))
	var d0 := sv.global_position.distance_to(hunter.global_position)
	var fled := await wait_until(func(): return sv.current_state() == &"Flee", 3.0)
	hunter.perception.set_active(false)
	hunter.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	hunter.stop()
	await seconds(3.0)
	var d1 := sv.global_position.distance_to(hunter.global_position)
	check(fled and d1 > d0 + 3.0, "badly hurt, it runs from the infected (%.1f m -> %.1f m)" % [d0, d1])

	# Free roam: no pressure.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var old := get_tree().current_scene
	var old_id := old.get_instance_id()   # a lambda must not capture a node that gets freed
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return !is_instance_id_valid(old_id) and get_tree().current_scene is TaipeiRegion, 60.0)
	await frames(30)
	await _setup()
	await _put_survivor(OPEN)
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var calm := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + Vector3(3.0, 0, 0)))
	await seconds(2.0)
	var took := sv.damageable.apply_damage(DamageInfo.new(30.0, DamageInfo.Type.BLUNT, calm))
	check(took == 0.0 and sv.current_state() == &"Wait" and sv.health.value_current == sv.health.value_max,
		"free roam: the survivor takes no damage and does not fight (%s)" % sv.current_state())
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
