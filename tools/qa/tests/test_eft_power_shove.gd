extends "res://tools/qa/test_case.gd"
## WP-108 power 3 (D-203): Brute Shove (蠻力推). Its syringe waits in a ship chandler's locker in Tamsui.
## Cast: the two infected within 5 m ahead are thrown back hard (several metres) and stunned, taking little damage
## (they live); one 8 m ahead, one behind Zhen and one off to his side are not touched; a loose crate ahead is
## pushed. The thump is heard 12 m away. 15 serum, 10 s.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const OPEN := Vector3(-40.0, 1.1, 150.0)

var p : EFTPlayer
var caster : PowerCaster
var map : RID


func _spawn(at: Vector3) -> Infected:
	return PopulationManager.find(get_tree()).spawn_at(NavigationServer3D.map_get_closest_point(map, at))


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	map = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	caster = p.get_node("PowerCaster") as PowerCaster
	var def := caster.definition(&"brute_shove")
	var placed := TamsuiRegion.CONTAINERS.any(func(c): return c[0] == "ts_chandlery" and c.size() > 6 and (c[6] as Array).has(&"syringe_shove"))
	check(def != null and ItemDatabase.get_item(&"syringe_shove") is PowerUnlockItemPD and placed and def.serum_cost == 15.0 and def.cooldown == 10.0,
		"Brute Shove is a power resource (15 serum, 10 s); its syringe is in the Tamsui chandler's locker")
	(ItemDatabase.get_item(&"syringe_shove") as PowerUnlockItemPD).use(p)
	caster.equip(&"brute_shove")

	# West along lane B (flat, 4 m wide): two close ahead, one far ahead, one behind, one to the side.
	place_player(p, OPEN, OPEN + Vector3(-10, -1.0, 0))
	await frames(5)
	var a := _spawn(OPEN + Vector3(-2.6, 0, 0.5))
	var b := _spawn(OPEN + Vector3(-3.8, 0, -0.6))
	var far := _spawn(OPEN + Vector3(-8.5, 0, 0))
	var behind := _spawn(OPEN + Vector3(2.6, 0, 0))
	var side := _spawn(OPEN + Vector3(0.5, 0, 1.6))
	await seconds(1.0)
	var all := [a, b, far, behind, side]
	for inf in all:
		inf.perception.set_active(false)
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
		inf.health.set_attribute(100.0, 100.0)
	var crate := RigidBody3D.new()
	crate.mass = 8.0
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.5, 0.5, 0.5)
	cs.shape = bs
	crate.add_child(cs)
	get_tree().current_scene.add_child(crate)
	crate.global_position = Vector3(OPEN.x - 2.0, 0.4, OPEN.z - 1.2)
	await seconds(0.5)
	var start := {}
	for inf in all:
		start[inf] = inf.global_position
	var crate0 := crate.global_position
	var noises := []
	var on_noise := func(e: NoiseEvent): noises.append(e)
	NoiseSystem.noise_emitted.connect(on_noise)

	var holder := {"fx": null}
	caster.cast_effect.connect(func(_id, fx): holder.fx = fx)
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	caster.cast()
	await wait_until(func(): return holder.fx != null, 2.0)
	var fx = holder.fx
	var shoved : Array = fx.shoved.duplicate() if fx else []
	var pushed : Array = fx.pushed.duplicate() if fx else []
	await frames(2)
	var stunned := [a, b].all(func(i): return i.current_state() == &"Stunned" and i.flying)
	await seconds(1.2)
	NoiseSystem.noise_emitted.disconnect(on_noise)
	var thrown := [a, b].map(func(i): return Vector2(i.global_position.x - start[i].x, i.global_position.z - start[i].z).length())
	var away := [a, b].all(func(i): return (i.global_position.x - start[i].x) < -1.5)
	var hurt := [a, b].map(func(i): return 100.0 - i.health.value_current)
	var alive := [a, b].all(func(i): return !i.is_dead)
	check(shoved.has(a) and shoved.has(b) and stunned and away and thrown.all(func(d): return d > 3.0) and alive
		and hurt.all(func(h): return h > 5.0 and h < 40.0),
		"the two within 5 m ahead are thrown back %s m, stunned, and live (damage %s)" % [thrown.map(func(d): return snappedf(d, 0.1)), hurt])
	var side_angle := rad_to_deg(Vector3(-1, 0, 0).angle_to(Vector3(start[side].x - OPEN.x, 0, start[side].z - OPEN.z).normalized()))
	var untouched := [far, behind, side].all(func(i): return !shoved.has(i) and i.health.value_current == 100.0 and !i.flying)
	check(untouched and side_angle > 55.0, "the one 8.5 m ahead, the one behind and the one at %.0f° to the side are not touched" % side_angle)
	var thump := noises.filter(func(e: NoiseEvent): return is_equal_approx(e.radius, 12.0)).size()
	check(pushed.has(crate) and crate.global_position.distance_to(crate0) > 1.0 and thump == 1 and p.get_attribute("serum").value_current == 85.0
		and caster.cooldown_left(&"brute_shove") > 0.0,
		"a loose crate ahead is pushed (%.1f m); the thump carries 12 m; 15 serum; the power recharges" % crate.global_position.distance_to(crate0))
	crate.queue_free()
	Damageable.god_mode = false
