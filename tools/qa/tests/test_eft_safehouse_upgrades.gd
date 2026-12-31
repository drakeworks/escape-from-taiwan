extends "res://tools/qa/test_case.gd"
## WP-046 (D-193): safehouse upgrades (SafehouseUpgrades, built in the flat).
## - Four build sites in the flat, inside the safe zone, clear of the furniture, each saying what it needs.
## - Without materials a site says what is missing; with them (from the pockets and the flat's storage) it is built,
##   the materials are used up, and the site becomes the finished piece.
## - Rain collector: water collects while it rains (one bottle per 3 hours of rain, at most 4), also while Zhen
##   sleeps, and is taken into the pockets.
## - Generator: brighter lights; sleep heals 1.5 times as much.
## - Barricades: infected outside the flat no longer keep Zhen from sleeping; inside it they still do.
## - Medical station: stops bleeding and heals 25, then not again for 12 hours.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func _give(inv: InventoryPD, items: Dictionary) -> void:
	for id in items:
		inv.pick_up_slot_data(ItemDatabase.make_slot(id, int(items[id])))


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	var found := get_tree().current_scene.find_children("*", "SafehouseInterior", true, false)
	var interior : SafehouseInterior = found[0] if found.size() > 0 else null
	var up : SafehouseUpgrades = interior.get("upgrades") if interior else null
	var space := p.get_viewport().world_3d.direct_space_state
	var bad := []
	if up:
		for id in up.sites:
			var b : StaticBody3D = up.sites[id]
			if !SafeZone.is_safe(get_tree(), b.global_position + Vector3.UP * 0.3):
				bad.append("%s outside the safe zone" % id)
			var q := PhysicsShapeQueryParameters3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(0.8, 0.4, 0.6)
			q.shape = box
			q.transform = Transform3D(Basis(), b.global_position + Vector3.UP * 0.3)
			q.collision_mask = 1
			q.exclude = [b.get_rid()]
			for h in space.intersect_shape(q, 4):
				bad.append("%s overlaps %s" % [id, (h.collider as Node).name])
			if !String(b.get("interaction_text")).begins_with("Build: "):
				bad.append("%s says '%s'" % [id, b.get("interaction_text")])
	check(up != null and up.sites.size() == 4 and bad.is_empty(), "four build sites in the flat, in the safe zone and in the clear, saying what they need %s" % [bad])

	# Building.
	var inv := p.inventory_data
	var refusal := up.build(&"rain_collector", inv)
	_give(inv, {&"wood_planks": 2, &"duct_tape": 1})
	var chest := interior.get("storage")[1] as LootContainer   # the living room's chest
	chest.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"cloth_rags", 2))
	var built := up.build(&"rain_collector", inv)
	var used := Crafting.count(&"wood_planks", up.sources(inv)) == 0 and Crafting.count(&"cloth_rags", up.sources(inv)) == 0
	var look := up.sites[&"rain_collector"].get_node_or_null("Look") as MultiMeshInstance3D
	check(refusal.contains("needs") and refusal.contains("more") and built == "" and SafehouseUpgrades.is_built(&"rain_collector") and used
		and look != null and look.multimesh.mesh.get_aabb().size.y > 0.5,
		"without materials: '%s'; with them (rags from the chest) it is built, the materials used, the site now the collector" % refusal)

	# The rain collector.
	var w := Weather.find(get_tree())
	w.set_state(Weather.State.RAIN, true, 1.0, 12.0)
	SafehouseUpgrades.state().rain_hours = 0.0
	SafehouseUpgrades.state().waiting = 0
	up.advance(6.5)
	var after_rain : int = SafehouseUpgrades.state().waiting
	up.on_time_skip(20.0, 0.0)
	var capped : int = SafehouseUpgrades.state().waiting
	var before := Crafting.count(&"bottled_water", [inv])
	var took := up.take_water(inv)
	check(after_rain == 2 and capped == SafehouseUpgrades.MAX_WAITING and took == capped and Crafting.count(&"bottled_water", [inv]) == before + took
		and SafehouseUpgrades.state().waiting == 0,
		"rain: 6.5 hours give %d bottles, a long sleep fills it to %d, all taken into the pockets" % [after_rain, capped])

	# The generator.
	_give(inv, {&"car_parts": 1, &"butane_canister": 2, &"batteries": 2})
	var lamp : OmniLight3D = interior.get("lanterns")[0]
	var dim := lamp.light_energy
	var hf_before := SafehouseUpgrades.heal_factor()
	var g := up.build(&"generator", inv)
	check(g == "" and lamp.light_energy > dim * 2.0 and is_equal_approx(hf_before, 1.0) and is_equal_approx(SafehouseUpgrades.heal_factor(), SafehouseUpgrades.LIT_HEAL),
		"the generator: lights %.1f -> %.1f, sleep heals %.1f times as much" % [dim, lamp.light_energy, SafehouseUpgrades.heal_factor()])

	# Barricades.
	var bed := interior.get("bed") as SafehouseBed
	var door = interior.get("doors").get("flat")
	door.is_open = false
	door.is_locked = true
	p.global_position = bed.global_position + Vector3(0, 0.5, 0.8)
	await frames(3)
	var outside := pop.spawn_at(bed.global_position + Vector3(0, -9.0, -14.0))
	outside.set_physics_process(false)
	await frames(2)
	var before_bar := bed.sleep_refusal()
	_give(inv, {&"wood_planks": 3, &"scrap_wood": 2, &"duct_tape": 1})
	var bb := up.build(&"barricades", inv)
	var after_bar := bed.sleep_refusal()
	outside.global_position = bed.global_position + Vector3(0, 0.3, -3.0)   # in the living room
	await frames(2)
	var inside := bed.sleep_refusal()
	outside.global_position = Vector3(0, -500, 0)
	check(before_bar.contains("infected") and bb == "" and !after_bar.contains("infected") and inside.contains("infected"),
		"barricades: an infected in the street below kept Zhen awake ('%s'); after, not ('%s'); one inside the flat still does" % [before_bar, after_bar])

	# The medical station.
	_give(inv, {&"cloth_rags": 3, &"glass_bottle": 2, &"kaoliang": 1})
	var m := up.build(&"medical_station", inv)
	var hp := p.get_attribute("health") as CogitoAttribute
	Damageable.god_mode = false
	hp.subtract(50.0)
	var low := hp.value_current
	var se := p.get_node_or_null("StatusEffects")
	if se:
		se.add(&"bleeding")
	var bleeding_before : bool = se != null and se.has(&"bleeding")
	var t1 := up.treat(p)
	var healed := hp.value_current - low
	var t2 := up.treat(p)
	up.advance(SafehouseUpgrades.TREAT_GAP_HOURS + 0.5)
	var t3 := up.treat(p)
	Damageable.god_mode = true
	check(m == "" and t1 == "" and absf(healed - SafehouseUpgrades.TREAT_HEALTH) < 0.5 and (!bleeding_before or !se.has(&"bleeding"))
		and t2.contains("restocking") and t3 == "",
		"the medical station: +%.0f health%s; again at once: '%s'; after 12 hours it works again" % [healed, ", bleeding stopped" if bleeding_before else "", t2])
