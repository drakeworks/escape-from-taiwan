extends "res://tools/qa/test_case.gd"
## WP-108 power 4 (D-204): Regenerate (再生). Its syringe waits in the emergency cabinet of the Keelung road tunnel.
## Cast at 40 health, bleeding, exposure 10: the bleeding stops and the exposure rises by 12 at once (to the
## next infection stage); health climbs in even steps (about halfway after 2.5 s) to 90 after 5 s; a hit taken
## meanwhile does not stop it (it simply counts against the total). 25 serum, 30 s.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const OPEN := Vector3(-40.0, 1.1, 150.0)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Fatigue"]:
		p.get_node(n).enabled = false
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	var caster := p.get_node("PowerCaster") as PowerCaster
	var def := caster.definition(&"regenerate")
	var placed := KeelungRegion.CONTAINERS.any(func(c): return c[0] == "kl_tunnel_cabinet" and c.size() > 6 and (c[6] as Array).has(&"syringe_regen"))
	check(def != null and ItemDatabase.get_item(&"syringe_regen") is PowerUnlockItemPD and placed and def.serum_cost == 25.0 and def.cooldown == 30.0,
		"Regenerate is a power resource (25 serum, 30 s); its syringe is in the Keelung tunnel's emergency cabinet")
	(ItemDatabase.get_item(&"syringe_regen") as PowerUnlockItemPD).use(p)
	caster.equip(&"regenerate")
	place_player(p, OPEN, OPEN + Vector3(0, 0, -10))
	await frames(5)

	var infection := p.get_node("Infection") as Infection
	var se := p.get_node("StatusEffects") as StatusEffects
	var health := p.get_attribute("health")
	health.set_attribute(40.0, 100.0)
	infection.exposure = 10.0
	se.add(&"bleeding")
	await frames(2)
	var bleeding_before := se.has(&"bleeding")
	var holder := {"fx": null}
	caster.cast_effect.connect(func(_id, fx): holder.fx = fx)
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	caster.cast()
	await wait_until(func(): return holder.fx != null, 2.0)
	var fx = holder.fx
	var h0 : float = health.value_current
	var stage := infection.stage_for(infection.exposure)
	check(fx != null and bleeding_before and !se.has(&"bleeding") and fx.stopped_bleeding and is_equal_approx(fx.exposure_added, 12.0)
		and infection.exposure >= 21.9 and stage == 1 and p.get_attribute("serum").value_current == 75.0,
		"at once the bleeding stops and the exposure rises by 12 (%.1f, stage %d); 25 serum spent" % [infection.exposure, stage])

	await seconds(2.5)
	var mid : float = health.value_current
	p.damageable.apply_damage(DamageInfo.new(10.0, DamageInfo.Type.BLUNT))
	var after_hit : float = health.value_current
	var wr : WeakRef = weakref(fx)
	fx = null
	await wait_until(func(): return wr.get_ref() == null, 6.0)
	await frames(3)
	var end_h : float = health.value_current
	check(mid > h0 + 18.0 and mid < h0 + 34.0 and after_hit < mid,
		"health climbs in even steps: %.0f -> %.0f after 2.5 s" % [h0, mid])
	check(wr.get_ref() == null and absf(end_h - (40.0 + 50.0 - (mid - after_hit))) < 2.5 and caster.cooldown_left(&"regenerate") > 0.0,
		"after 5 s it has healed 50 in all, the %.0f hit taken meanwhile counted against it (%.0f); the power recharges" % [mid - after_hit, end_h])
