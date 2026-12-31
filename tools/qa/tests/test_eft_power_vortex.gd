extends "res://tools/qa/test_case.gd"
## WP-127: Tapioca Vortex (珍珠黑洞). Cast: the vortex opens 7 m ahead and grows (pearls orbiting) with no
## pull yet; then every infected within 9 m is dragged to the centre over 3 s (those close in lifted off
## their feet), clustering, unhurt; one outside the radius and one behind the lane wall are never pulled
## (they may walk towards the noise); then the burst throws the cluster outward (damage + knockback) and
## the vortex collapses. Its syringe is on the FamiWay drinks shelf.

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
	var def := caster.definition(&"tapioca_vortex")
	check(def != null and ItemDatabase.get_item(&"syringe_vortex") is PowerUnlockItemPD and (XinyiSouth.FREE_ROAM_POWERS["famiway_xinyi_south/drinks/2"] as Array).has(&"syringe_vortex") and !XinyiSouth.loot_plan().values().any(func(v): return v.has(&"syringe_vortex")),
		"Tapioca Vortex is a power resource; its syringe is on the FamiWay drinks shelf in free roam, and nowhere in the story")
	(ItemDatabase.get_item(&"syringe_vortex") as PowerUnlockItemPD).use(p)

	place_player(p, OPEN, OPEN + Vector3(0, 0, -10))
	await frames(5)
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var center_guess := OPEN + Vector3(0, 0, -7)
	var inside := []
	for off in [Vector3(-3, 0, -1), Vector3(3, 0, 1), Vector3(-2, 0, 5), Vector3(2.5, 0, -5), Vector3(0, 0, -7)]:   # all in the lane
		inside.append(pop.spawn_at(NavigationServer3D.map_get_closest_point(map, center_guess + off)))
	var outside := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, center_guess + Vector3(0, 0, -14)))
	var walled := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, center_guess + Vector3(5.5, 0, 0)))   # beyond the lane's east wall
	await seconds(1.0)
	for inf in inside + [outside, walled]:
		inf.perception.set_active(false)
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
		inf.health.set_attribute(200.0, 200.0)
	var wall_pos : Vector3 = walled.global_position

	var holder := {"fx": null}
	caster.cast_effect.connect(func(_id, fx): holder.fx = fx)
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	caster.cast()
	await wait_until(func(): return holder.fx != null, 2.0)
	var fx = holder.fx
	var c : Vector3 = fx.center
	var d0 := inside.map(func(i): return Vector2(i.global_position.x - c.x, i.global_position.z - c.z).length())
	await frames(5)
	var growing : bool = fx.phase == &"activation" and fx._size < 0.9
	var still := inside.all(func(i): return !i.has_method("push_external") or i._external_frames == 0)
	await wait_until(func(): return fx.phase == &"pull", 2.0)
	await seconds(2.6)
	var d1 := inside.map(func(i): return Vector2(i.global_position.x - c.x, i.global_position.z - c.z).length())
	var lifted := inside.any(func(i): return i.global_position.y > c.y + 0.5)
	var unhurt := inside.all(func(i): return i.health.value_current == 200.0)
	var clustered := d1.all(func(d): return d < 3.0)
	var wall_d := Vector2(wall_pos.x - c.x, wall_pos.z - c.z).length()
	check(growing and still, "the vortex opens 7 m ahead and grows, pearls orbiting; nothing is pulled yet")
	var out_free : bool = !fx.pulled.has(outside) and outside._external_frames == 0   # it may walk towards the noise, but is never pulled
	check(clustered and lifted and unhurt and out_free and d0.max() > 4.0,
		"for 3 s every infected within 9 m is dragged in (%.1f-%.1f m from the centre, from up to %.1f m), some lifted off their feet, unhurt; the one 14 m away is not pulled" % [d1.min(), d1.max(), d0.max()])
	check(wall_d < 9.0 and fx.walled.get(walled, false) and !fx.pulled.has(walled) and walled._external_frames == 0 and walled.global_position.x > c.x + 4.4,
		"one %.1f m from the centre but behind the lane wall is never pulled through it" % wall_d)
	var flung := []
	for i in inside:
		i.flung.connect(func(_v): flung.append(i))
	var wr : WeakRef = weakref(fx)
	fx = null
	await wait_until(func(): return wr.get_ref() == null, 4.0)
	var hurt := inside.filter(func(i): return i.health.value_current < 200.0).size()
	check(flung.size() >= 4 and hurt >= 4 and wr.get_ref() == null and caster.cooldown_left(&"tapioca_vortex") > 0.0,
		"the final burst throws %d of them outward with damage, the vortex collapses and the power recharges" % flung.size())
	Damageable.god_mode = false
