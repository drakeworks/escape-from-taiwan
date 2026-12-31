extends "res://tools/qa/test_case.gd"
## WP-128: Uncle Rage (阿伯發飆). Cast: a shout and the red plastic stool raised (no damage during the
## wind-up); then one sweep all the way round the player: every infected within 4 m, in every direction,
## is hit exactly once as the stool passes it (high damage, knocked away from the player) and a shockwave
## ring spreads; one 6 m away is untouched; the stool (intact) is lowered and gone. The camera never
## spins. Its syringe is in the gang stash (free roam; the story brings it itself).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const OPEN := Vector3(-40.0, 1.1, 150.0)

var p : EFTPlayer
var caster : PowerCaster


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
	var def := caster.definition(&"uncle_rage")
	check(def != null and ItemDatabase.get_item(&"syringe_uncle") is PowerUnlockItemPD and (XinyiSouth.FREE_ROAM_POWERS["xinyi_rd/gang_stash"] as Array).has(&"syringe_uncle") and !XinyiSouth.loot_plan().values().any(func(v): return v.has(&"syringe_uncle")),
		"Uncle Rage is a power resource; its syringe is in the gang stash in free roam, and nowhere in the story")
	(ItemDatabase.get_item(&"syringe_uncle") as PowerUnlockItemPD).use(p)

	place_player(p, OPEN, OPEN + Vector3(0, 0, -10))
	await frames(5)
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var ring := []
	for a in 6:
		var ang := TAU * a / 6.0 + 0.3
		ring.append(pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + Vector3(sin(ang), 0, cos(ang)) * 3.3)))
	var far := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + Vector3(0, 0, -6.5)))
	await seconds(1.0)
	for inf in ring + [far]:
		inf.perception.set_active(false)
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
		inf.health.set_attribute(200.0, 200.0)
	var away := {}
	for inf in ring:
		inf.flung.connect(func(v): away[inf] = Vector3(v.x, 0, v.z).normalized().dot(Vector3(inf.global_position.x - p.global_position.x, 0, inf.global_position.z - p.global_position.z).normalized()))

	var cam := p.get_node("Neck/Head/Eyes/Camera") as Node3D
	var yaw0 := cam.global_rotation.y
	var holder := {"fx": null}
	caster.cast_effect.connect(func(_id, fx): holder.fx = fx)
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	caster.cast()
	await wait_until(func(): return holder.fx != null, 2.0)
	var fx = holder.fx
	await seconds(0.4)
	var winding : bool = fx.phase == &"activation" and fx.stool != null and ring.all(func(i): return i.health.value_current == 200.0)
	await wait_until(func(): return fx.phase != &"activation", 2.0)
	await wait_until(func(): return fx.phase == &"end", 2.0)
	var order : Array = fx.hit_order
	var times : Array = fx.hit_times
	var swept : float = fx.swept
	var each_once := ring.all(func(i): return order.count(i) == 1) and order.size() == 6
	var big := ring.all(func(i): return i.health.value_current <= 200.0 - 55.0)
	var outward := ring.all(func(i): return away.has(i) and float(away[i]) > 0.7)
	var spread : bool = float(times.max()) - float(times.min()) > 0.15
	check(winding, "a shout and the red stool raised: nobody is hit during the wind-up")
	check(each_once and big and outward and far.health.value_current == 200.0 and is_equal_approx(swept, TAU) and spread,
		"one full sweep hits all 6 infected around the player once each, as the stool passes (over %.2f s), for %.0f damage, knocked away from the player; the one 6.5 m away is untouched" % [times.max() - times.min(), 200.0 - ring[0].health.value_current])
	var wr : WeakRef = weakref(fx)
	fx = null
	await wait_until(func(): return wr.get_ref() == null, 3.0)
	check(wr.get_ref() == null and absf(wrapf(cam.global_rotation.y - yaw0, -PI, PI)) < 0.05 and caster.cooldown_left(&"uncle_rage") > 0.0,
		"the stool is lowered and gone; the camera never turned; the power recharges")
	Damageable.god_mode = false
