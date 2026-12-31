extends "res://tools/qa/test_case.gd"
## WP-107: Divine Slipper (阿公的拖鞋, Grandpa's slipper, D-105). The survivor hands over its syringe once she has her painkillers.
## Cast: a short aim with the slipper raised (no damage yet), then it homes in on the nearest infected in
## front, slaps it (damage + knockback arc) and bounces to the next one within reach, each hit once, then
## flies back to the hand and is gone. Infected behind the player or far away are never touched. With
## nothing to hit it flies straight out and comes back.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const OPEN := Vector3(-40.0, 1.1, 150.0)

var p : EFTPlayer
var caster : PowerCaster


func _spawn(off: Vector3) -> Infected:
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	return pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + off))


func _cast_and_wait() -> PowerEffect:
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
	caster = p.get_node("PowerCaster") as PowerCaster
	var def := caster.definition(&"divine_slipper")
	var dlg := load("res://game/dialogues/survivor_intro.tres") as DialogueDefinition
	var gives := dlg.node(&"after").actions.any(func(a): return a.kind == DialogueAction.Kind.GIVE_ITEM and a.key == "syringe_slipper" and a.only_in == 2)
	check(def != null and ItemDatabase.get_item(&"syringe_slipper") is PowerUnlockItemPD and gives,
		"Divine Slipper is a power resource; its syringe is the survivor's thanks for the painkillers in free roam (in the story Grandpa brings it himself)")
	(ItemDatabase.get_item(&"syringe_slipper") as PowerUnlockItemPD).use(p)

	place_player(p, OPEN, OPEN + Vector3(0, 0, -10))
	await frames(5)
	var chain := []
	for off in [Vector3(0, 0, -6), Vector3(3, 0, -9), Vector3(-2, 0, -12), Vector3(1, 0, -17)]:
		chain.append(_spawn(off))
	var far := _spawn(Vector3(0, 0, -34))
	var behind := _spawn(Vector3(0, 0, 7))
	await seconds(1.0)
	for inf in chain + [far, behind]:
		inf.perception.set_active(false)
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
		inf.health.set_attribute(200.0, 200.0)

	var fx = await _cast_and_wait()
	await frames(3)
	var aiming : bool = fx.phase == &"activation" and fx.slipper != null and fx.slipper.global_position.distance_to(p.global_position) < 2.5
	var early := chain.any(func(i): return i.health.value_current < 200.0)
	var phases := []
	var wr : WeakRef = weakref(fx)
	var hits_seen : Array = fx.hit_order
	var retargets_box := {"n": 0}
	while wr.get_ref() != null:
		var f = wr.get_ref()
		if !(f.phase in phases):
			phases.append(f.phase)
		retargets_box.n = f.retargets
		await frames(1)
	fx = null
	var each_once := chain.all(func(i): return hits_seen.count(i) == 1) and hits_seen.size() == 4
	var all_flung := chain.all(func(i): return i.health.value_current < 200.0)
	var spared : bool = far.health.value_current == 200.0 and behind.health.value_current == 200.0
	check(aiming and !early, "casting raises the slipper beside the player for a short aim; nobody is hit yet")
	check(each_once and all_flung and spared and retargets_box.n == 3 and hits_seen[0] == chain[0],
		"it slaps the nearest infected first, then bounces 3 times through the other 3 (each once), never the one 34 m away or behind the player")
	check(phases.has(&"throw") and phases.has(&"return") and caster.cooldown_left(&"divine_slipper") > 0.0,
		"it flies back to the player's hand and is gone; the power recharges")

	# Nothing to hit: straight out and back.
	for inf in chain + [far, behind]:
		inf.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.ENVIRONMENTAL))
	await seconds(0.5)
	var fx2 = await _cast_and_wait()
	var wr2 : WeakRef = weakref(fx2)
	var went := 0.0
	while wr2.get_ref() != null:
		var f2 = wr2.get_ref()
		if f2.slipper:
			went = maxf(went, f2.slipper.global_position.distance_to(p.global_position))
		await frames(1)
	fx2 = null
	check(went > 10.0, "with nothing to hit it flies straight out (%.0f m) and comes back" % went)
	Damageable.god_mode = false
