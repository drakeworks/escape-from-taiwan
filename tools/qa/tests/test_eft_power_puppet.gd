extends "res://tools/qa/test_case.gd"
## WP-108 power 5 (D-205): Puppet (傀儡). Its syringe waits in a courier's bag left at Songshan Airport.
## Cast along lane B: the nearest infected Zhen looks at becomes his puppet (violet): it chases and strikes the
## next infected, never Zhen; the others take it for prey. After 10 s the strings go: it is dazed, then ordinary
## again (its look, its targets and the others' restored). Cast at nobody: the serum and the recharge are given
## back. 30 serum, 35 s.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const OPEN := Vector3(-40.0, 1.1, 150.0)

var p : EFTPlayer
var caster : PowerCaster
var map : RID


func _spawn(at: Vector3) -> Infected:
	return PopulationManager.find(get_tree()).spawn_at(NavigationServer3D.map_get_closest_point(map, at))


func _cast() -> PowerEffect:
	var holder := {"fx": null}
	var cb := func(_id, fx): holder.fx = fx
	caster.cast_effect.connect(cb)
	caster.cooldowns.clear()
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	caster.cast()
	await wait_until(func(): return holder.fx != null, 2.0)
	caster.cast_effect.disconnect(cb)
	return holder.fx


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
	var def := caster.definition(&"puppet")
	var placed := SongshanRegion.CONTAINERS.any(func(c): return c[0] == "ss_lost_bag_1" and c.size() > 6 and (c[6] as Array).has(&"syringe_puppet"))
	check(def != null and ItemDatabase.get_item(&"syringe_puppet") is PowerUnlockItemPD and placed and def.serum_cost == 30.0 and def.cooldown == 35.0,
		"Puppet is a power resource (30 serum, 35 s); its syringe is in a courier's bag at Songshan Airport")
	(ItemDatabase.get_item(&"syringe_puppet") as PowerUnlockItemPD).use(p)
	caster.equip(&"puppet")

	# Nobody in front: given back.
	place_player(p, OPEN, OPEN + Vector3(10, -1.0, 0))
	await frames(5)
	var hints := []
	p.player_interaction_component.hint_prompt.connect(func(_i, t): hints.append(String(t)))
	caster.cooldowns.clear()
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	var cast_ok := caster.cast()
	await seconds(1.0)   # the wind-up, then the effect finds nobody
	check(cast_ok and hints.has("Nothing there to take hold of.") and p.get_attribute("serum").value_current == 100.0 and caster.cooldown_left(&"puppet") == 0.0,
		"cast at nobody: 'Nothing there to take hold of.'; the serum and the recharge are given back")

	# West along lane B: the puppet 5 m ahead, two more beyond it.
	place_player(p, OPEN, OPEN + Vector3(-10, -1.0, 0))
	await frames(5)
	var pup := _spawn(OPEN + Vector3(-5, 0, 0))
	var q := _spawn(OPEN + Vector3(-9, 0, 0.6))
	var r := _spawn(OPEN + Vector3(-12, 0, -0.6))
	await seconds(1.0)
	for inf in [pup, q, r]:
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
		inf.health.set_attribute(300.0, 300.0)
	var hit_bodies := []
	pup.attack_landed.connect(func(b, _i): hit_bodies.append(b))
	var fx = await _cast()
	await frames(3)
	var took : bool = fx != null and fx.puppet == pup and pup.has_meta(&"puppet") and EntityRegistry.is_registered(pup, &"puppet")
	var violet : bool = pup.humanoid.visual.find_children("*", "MeshInstance3D", true, false).all(func(m): return m.material_overlay != null)
	var turned_both : bool = fx != null and q.perception.target_categories.has(&"puppet") and r.perception.target_categories.has(&"puppet")
	check(took and violet and turned_both and p.get_attribute("serum").value_current == 70.0,
		"the infected 5 m ahead becomes the puppet (violet); the other two take it for prey; 30 serum")

	var q_hurt := false
	var prey_on_puppet := false
	var went_for_zhen := false
	var wr : WeakRef = weakref(fx)
	fx = null
	var t0 := Time.get_ticks_msec()
	while wr.get_ref() != null and Time.get_ticks_msec() - t0 < 13000:
		if q.health.value_current < 300.0 or r.health.value_current < 300.0:
			q_hurt = true
		if q.perception.target == pup or r.perception.target == pup:
			prey_on_puppet = true
		if pup.perception.target == p:
			went_for_zhen = true
		await frames(2)
	check(q_hurt and !went_for_zhen and !hit_bodies.has(p) and hit_bodies.any(func(b): return b == q or b == r),
		"the puppet chases and strikes the others (%d hits), never Zhen" % hit_bodies.size())
	check(prey_on_puppet, "the others go for the puppet")
	await frames(3)
	var restored : bool = (!pup.has_meta(&"puppet") and !EntityRegistry.is_registered(pup, &"puppet") and pup.perception.active
		and pup.humanoid.visual.find_children("*", "MeshInstance3D", true, false).all(func(m): return m.material_overlay == null)
		and !q.perception.target_categories.has(&"puppet") and !r.perception.target_categories.has(&"puppet"))
	check(wr.get_ref() == null and restored and caster.cooldown_left(&"puppet") > 0.0,
		"after 10 s the strings go: the puppet looks and acts as before, the others' targets are restored; the power recharges")
	Damageable.god_mode = false
