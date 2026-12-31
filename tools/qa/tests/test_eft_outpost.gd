extends "res://tools/qa/test_case.gd"
## WP-118 stage 1 (D-162): claiming a store as an outpost (StoreOutpost), the FamiWay on Lane A.
## - A logbook on the counter: "Claim this store as an outpost"; refused while an infected is inside, the power
##   is off or the front is smashed, saying what is missing.
## - A smashed front is boarded up there with two wood planks (the doors back as plank panels).
## - Claimed: the flag, a safe zone over the floor and back room (inside safe, outside not; the player counts as
##   safe in it), the logbook rests and saves (F) and sleeps (E), a FamiWay's seating rests a quarter better
##   (the 7GO has none).
## - Saved: the claim and the boarded front come back from a save.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_outpost"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(TAIPEI)
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	await frames(5)
	var mm := get_node("/root/MissionManager")
	var p := StoryKit.player(get_tree())
	var pic = p.get("player_interaction_component")
	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var o := xs.store.get_node("Outpost") as StoreOutpost
	var o7 := xs.store_7go.get_node("Outpost") as StoreOutpost
	var power := xs.store.get_node("Power") as StorePower
	var nodes := PlayerInteractionComponent.get_interaction_nodes_of(o)
	check(nodes.size() == 2, "the logbook is interactable: F and E (%d interactions; found by the picture check at 0149)" % nodes.size())
	check(o != null and o7 != null and !o.is_claimed() and o.interaction_text == StoreOutpost.CLAIM_TEXT and o.alt_text == "" and !xs.store.power_on,
		"both stores have an outpost logbook on the counter: '%s'; the FamiWay has no power" % o.interaction_text)

	# An infected inside, no power, the front smashed.
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Node3D
	region.add_child(inf)
	inf.global_position = xs.store.to_global(o.interior().get_center() + Vector3(0, -1.4, 0))
	await frames(10)
	power.door_interact(pic)   # no crowbar: smashed
	await frames(3)
	var need := o.missing()
	o.interact(pic)
	check(need.size() == 3 and need[0] == "1 infected inside" and power.door_state == StorePower.DOOR_SMASHED and !o.is_claimed(),
		"refused, saying what is missing: %s" % [need])
	inf.queue_free()
	await frames(5)
	mm.set_flag(StorePower.GRID_FLAG, true)
	power.refresh()
	await frames(3)
	var need2 := o.missing()
	o.interact(pic)
	var still := !o.is_claimed() and !power.boarded
	StoryKit.give(get_tree(), &"wood_planks", 2)
	o.interact(pic)
	var leaves_back := true
	for leaf in xs.store.door_leaves:
		leaves_back = leaves_back and (leaf as Node3D).visible
	check(need2.size() == 1 and need2[0].contains("boarded up") and still and power.boarded and power.door_state == StorePower.DOOR_PRIED and leaves_back
			and StoryKit.count(get_tree(), &"wood_planks") == 0 and !o.is_claimed(),
		"power on: only the front is missing; without planks nothing; with two the front is boarded up (the doors back as panels)")

	# Claimed.
	o.interact(pic)
	await frames(5)
	var inside := xs.store.to_global(o.interior().get_center())
	var outside := xs.store.to_global(Vector3(0, 1.0, 6.0))
	check(o.is_claimed() and mm.get_flag("outpost_famiway_xinyi_south", false) and o.zone != null and SafeZone.is_safe(get_tree(), inside) and !SafeZone.is_safe(get_tree(), outside)
			and o.interaction_text == "Rest (save game)" and o.alt_text == "Sleep" and o.sign_label.visible,
		"claimed: the flag, a safe zone over the floor (inside safe, the street not), the logbook rests and sleeps, the OUTPOST sign")
	p.global_position = inside
	await seconds(0.5)
	check(SafeZone.player_is_safe(p), "Zhen inside the outpost counts as safe")

	# Rest (save) and sleep, with the seating's bonus.
	o.interact(pic)
	var saved := CogitoSceneManager.slot_exists(SLOT)
	var fat := p.get_node("Fatigue") as Fatigue
	var bar := p.get_attribute("fatigue") as CogitoAttribute
	bar.set_attribute(5.0, bar.value_max)
	var r := o.sleep(2.0, null)
	var gain := bar.value_current - 5.0
	var expect := fat.settings.rest_per_hour * 2.0 * (1.0 + StoreOutpost.SEATING_BONUS)
	check(saved and r.ok and absf(gain - minf(expect, bar.value_max - 5.0)) < 1.0 and o.has_seating() and !o7.has_seating() and !o7.is_claimed(),
		"F saves; two hours' sleep here rests %.0f (a quarter more than the safehouse's %.0f: the FamiWay's seating); the 7GO has no seating" % [gain, fat.settings.rest_per_hour * 2.0])

	# Saved.
	CogitoSceneManager.save_game(SLOT)
	mm.set_flag("outpost_famiway_xinyi_south", false)
	CogitoSceneManager.load_game(SLOT)
	await frames(40)
	xs = get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	o = xs.store.get_node("Outpost") as StoreOutpost
	power = xs.store.get_node("Power") as StorePower
	check(o.is_claimed() and o.zone != null and power.boarded and power.door_state == StorePower.DOOR_PRIED and o.interaction_text == "Rest (save game)",
		"saved and loaded: the outpost and its boarded front")

	Damageable.god_mode = false
	EFTSave.autosave_on_region_change = true
	CogitoSceneManager.delete_save_slot(SLOT)
