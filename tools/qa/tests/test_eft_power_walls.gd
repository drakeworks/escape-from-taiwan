extends "res://tools/qa/test_case.gd"
## WP-128: powers never reach through walls. In the Xinyi South lane, one infected stands just behind the
## lane's east fence (about 1.8 m high; 3-6 m from the player, inside each power's range and aim). Divine
## Slipper finds no target and flies straight; Beehive Blast fires all its rockets but never aims at it
## (its rockets arc, so one may come down over a fence; they burst on any wall in their way); Uncle Rage
## hits an infected beside the player in the lane but not the one behind the fence. (Tapioca Vortex:
## test_eft_power_vortex.)

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const WALLED_AT := Vector3(-34.5, 0.0, 143.0)   # beyond the east fence (x ~ -35.8)

var p : EFTPlayer
var caster : PowerCaster
var walled : Infected
var map : RID
var holder := {"fx": null}


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	caster = p.get_node("PowerCaster") as PowerCaster
	for id in [&"divine_slipper", &"beehive_blast", &"uncle_rage"]:
		caster.unlock(id)
	caster.cast_effect.connect(func(_id, fx): holder.fx = fx)
	var pop := PopulationManager.find(get_tree())
	map = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	place_player(p, Vector3(-40.0, 1.1, 150.0), Vector3(-40.0, 1.1, 140.0))
	await frames(5)
	walled = pop.spawn_at(NavigationServer3D.map_get_closest_point(map, WALLED_AT))
	await seconds(1.0)
	_calm(walled)
	var wall_ray := PhysicsRayQueryParameters3D.create(Vector3(-38.0, 1.6, 143.0), walled.global_position + Vector3(0, 1.0, 0), 1)
	check(walled.global_position.x > -35.3 and !p.get_world_3d().direct_space_state.intersect_ray(wall_ray).is_empty(),
		"an infected stands behind the lane's east fence (x %.1f), the fence between it and the lane" % walled.global_position.x)

	# Divine Slipper, thrown towards it (6.4 m, 39 degrees off the aim).
	var fx = await _cast(&"divine_slipper", Vector3(-39.5, 1.1, 147.0), Vector3(-29.5, 1.1, 147.0))
	var first = fx.first_target()
	await wait_until(func(): return fx.phase == &"return" or fx.phase == &"done", 4.0)
	check(first == null and fx.hit_order.is_empty() and walled.health.value_current == 200.0,
		"Divine Slipper picks no target behind the fence and flies straight on")
	await _gone(fx)

	# Beehive Blast, the rack aimed so the infected is in its cone (5.8 m from the rack, 46 degrees).
	fx = await _cast(&"beehive_blast", Vector3(-40.5, 1.1, 150.0), Vector3(-40.5, 1.1, 140.0))
	var in_cone : bool = fx.in_area(walled.global_position)
	var targets : Array = fx.cone_targets()
	await wait_until(func(): return fx.phase == &"end", 6.0)
	await seconds(0.5)
	check(in_cone and !targets.has(walled) and fx.rockets_fired == 48,
		"Beehive Blast fires all %d rockets; the infected behind the fence is inside the cone but never aimed at (a rocket arcing over the fence may still splash it)" % fx.rockets_fired)
	await _gone(fx)

	# Uncle Rage beside the wall: one infected in the lane (2 m) and the one behind the fence (3.1 m).
	var lane := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, Vector3(-39.6, 0.0, 143.0)))
	await seconds(1.0)
	_calm(lane)
	fx = await _cast(&"uncle_rage", Vector3(-37.6, 1.1, 143.0), Vector3(-37.6, 1.1, 133.0))
	await wait_until(func(): return fx.phase == &"end", 4.0)
	var lane_hit : bool = fx.hit_order.has(lane)
	var wall_hit : bool = fx.hit_order.has(walled)
	check(lane_hit and !wall_hit and walled.health.value_current == 200.0,
		"Uncle Rage hits the infected beside the player in the lane, not the one 3 m away behind the fence")
	await _gone(fx)
	Damageable.god_mode = false


func _calm(inf: Infected) -> void:
	inf.perception.set_active(false)
	inf.state_machine.transition_to(&"Idle")
	inf.stop()
	inf.health.set_attribute(200.0, 200.0)


## Puts the walled infected back on its spot, places the player and casts [param id]; returns the effect.
func _cast(id: StringName, at: Vector3, look: Vector3) -> PowerEffect:
	walled.global_position = NavigationServer3D.map_get_closest_point(map, WALLED_AT)
	walled.velocity = Vector3.ZERO
	walled.health.set_attribute(200.0, 200.0)
	place_player(p, at, look)
	await frames(5)
	caster.cooldowns.clear()
	caster.equip(id)
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	holder.fx = null
	caster.cast()
	await wait_until(func(): return holder.fx != null, 2.0)
	return holder.fx


func _gone(fx: PowerEffect) -> void:
	var wr : WeakRef = weakref(fx)
	fx = null
	holder.fx = null
	await wait_until(func(): return wr.get_ref() == null, 5.0)
