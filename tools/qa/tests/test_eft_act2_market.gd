extends "res://tools/qa/test_case.gd"
## WP-076 stage 3: the night market. After Lulu's lead: 'Under the Tarps'; Maya in the camp's clinic; night
## falls (a time skip); Ah-Hui's milk tea; the raid, and Tapioca Vortex; the raid won, Maya joins; after,
## Maya and Ah-Hui in the safehouse flat.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var mm := get_node("/root/MissionManager")
	var p := StoryKit.player(get_tree())
	var market := region.night_market
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	for f in ["a1_prologue_done", "a1_home", "a1_fever_done", "a1_morning_done", "a1_hui_met", "a1_hui_home",
			"a1_kao_pills_done", "a1_rage_done", "a1_tower_done", "a1_radio_done", "a1_done", "a2_daan_done", "a2_broadcast",
			"a2_studio_done", "a2_studio_met", "a2_market_lead"]:
		mm.set_flag(f, true)
	var a1 := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	a1.evaluate()   # Ah-Hui in the flat
	await frames(30)
	var lighting := region.get_node("Lighting")
	lighting.call("set_time_of_day", 11.0)
	p.global_position = Vector3(-640.0, NightMarket.G + 1.0, -10.0)
	await frames(10)
	var d := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	d.evaluate()
	await wait_until(func(): return d.stage == "market", 20.0)
	check(d.stage == "market" and mm.is_active(Act2Director.MISSION_MARKET) and d.maya != null and is_instance_valid(d.maya)
			and d.maya.global_position.distance_to(Act2Director.MAYA_CLINIC) < 1.0,
		"after Lulu's lead: 'Under the Tarps'; Maya in the camp's clinic")

	p.global_position = Vector3(-676.0, NightMarket.G + 1.0, -9.0)
	await frames(30)
	p.global_position = Act2Director.MAYA_CLINIC + Vector3(1.5, 1.0, -1.5)
	await wait_until(func(): return d.stage == "raid", 40.0)
	var hour := float(lighting.get("time_of_day"))
	var hui := d._hui()
	check(mm.get_flag("a2_maya_met", false) and d.spoken.has("a2_market.06") and hour >= 19.0 and hour < 20.5
			and hui != null and hui.global_position.distance_to(Act2Director.HUI_KITCHEN) < 1.5 and d.spoken.has("a2_market.10"),
		"Maya's lines; night falls (%.1f h); Ah-Hui shaking milk tea in the camp kitchen (%s)" % [hour, d.spoken])
	var caster = p.get_node_or_null(^"PowerCaster")
	await wait_until(func(): return caster != null and (&"tapioca_vortex" in caster.get("unlocked")), 20.0)   # after the line
	check(market.raid.state == &"running" and caster != null and (&"tapioca_vortex" in caster.get("unlocked")),
		"the raid comes; the pearls spin: Tapioca Vortex unlocked (raid %s)" % market.raid.state)
	market.raid.fast = true
	var t0 := Time.get_ticks_msec()
	while market.raid.state == &"running" and Time.get_ticks_msec() - t0 < 60000:
		for i in market.raid.alive:
			if is_instance_valid(i) and !i.get("is_dead"):
				i.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
		await frames(10)
	await wait_until(func(): return d.stage == "raid_won", 10.0)
	check(market.raid.state == &"won" and mm.get_flag("a2_raid_won", false), "the raid is held")
	p.global_position = Act2Director.MAYA_CLINIC + Vector3(1.5, 1.0, -1.5)
	await wait_until(func(): return d.stage == "market_done", 30.0)
	check(mm.is_completed(Act2Director.MISSION_MARKET) and mm.get_flag("a2_maya_joined", false) and d.spoken.has("a2_market.08") and mm.get_flag("a2_maya_knows", false) and mm.get_flag("a2_bea_known", false)
			and d.spoken.find("a2_maya_bite.06") < d.spoken.find("a2_market.07") and d.spoken.find("a2_bea.06") > d.spoken.find("a2_market.08") and d.spoken.has("a2_bea.06"),
		"Maya joins; 'Under the Tarps' is done")
	var sh = d._safehouse()
	await frames(10)
	check(sh != null and d.maya.global_position.distance_to(sh.flat_point(2.62, 3.62)) < 1.0
			and (hui.global_position.distance_to(sh.flat_point(0.95, 4.0)) < 1.0 or hui.global_position.distance_to(Act2Director.HUI_HOSPITAL) < 1.0),
		"Maya in the safehouse flat; Ah-Hui home, or gone ahead to the hospital as stage 4 begins")
	Damageable.god_mode = false
	StorySequence.fast = false
