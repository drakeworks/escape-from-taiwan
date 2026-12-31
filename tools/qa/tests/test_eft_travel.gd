extends "res://tools/qa/test_case.gd"
## WP-063: travel between regions. Taipei's two road exits (west to New Taipei, east to Keelung) and the
## New Taipei landing's exit back.
## - Refused: the west road before Act 2 is over (story), the east road (Keelung does not exist yet), a road
##   that needs a vehicle, on foot.
## - Offered: where, how long, how risky; "Not yet" stays; leaving the box and coming back offers again.
## - By car to New Taipei (a detour forced): the clock moves on by the car's time plus the detour and is
##   carried into New Taipei; the car comes too (WP-065 stage 2: test_eft_vehicle_travel); arrival at the foot of the Fuhe Bridge; the landing
##   is built (exit, zones, signs) and says where Zhen is (WP-077: Yonghe town west of it, test_eft_yonghe_town).
## - On foot back to Taipei (infected forced): hurt, never below 10; arrival on Xinyi Road's west end; the
##   clock carried; flags and health carried; both regions visited.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Travel.force_event = ""
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var mm := get_node("/root/MissionManager")
	var p := StoryKit.player(get_tree())
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var west : TravelExit = region.get_node("ExitWestXinyiRd")
	var east : TravelExit = region.get_node("ExitEastKeelung")
	check(west and east and west.destination == &"new_taipei" and RegionManager.get_definition(&"new_taipei") != null,
		"Taipei has a road out west to New Taipei and east to Keelung; New Taipei is a region")

	# Refusals.
	Travel.last_refusal = ""
	p.global_position = west.global_position + Vector3(0, -0.5, 0)
	await seconds(1.0)
	var r1 := Travel.last_refusal
	p.global_position = Vector3(-660.0, 1.0, 75.0)
	await seconds(0.6)
	p.global_position = east.global_position + Vector3(0, -0.5, 0)
	await seconds(1.0)
	var r2 := Travel.last_refusal
	p.global_position = Vector3(660.0, 1.0, 75.0)
	await seconds(0.6)
	mm.set_flag("a2_done", true)
	west.requires_vehicle = true
	p.global_position = west.global_position + Vector3(0, -0.5, 0)
	await seconds(1.0)
	var r3 := Travel.last_refusal
	west.requires_vehicle = false
	p.global_position = Vector3(-660.0, 1.0, 75.0)
	await seconds(0.6)
	check(r1 == west.locked_text and r2 == east.locked_text and r3.contains("need a vehicle") and DialogueBox.current(get_tree()) == null,
		"refused: the west road before Act 2 is over; the east road (Keelung is not built); a vehicle road on foot")

	# Offered; "Not yet"; offered again after leaving the box.
	p.global_position = west.global_position + Vector3(0, -0.5, 0)
	var up := await wait_until(func(): return DialogueBox.current(get_tree()) != null, 3.0)
	var box := DialogueBox.current(get_tree())
	var text : String = box.dialogue.current.text if box else ""
	check(up and text.contains("New Taipei") and text.contains("on foot") and box.choice_texts().size() == 2,
		"walking into the west road: '%s'" % text)
	box.dialogue.choose(1)
	await seconds(1.0)
	var stayed := region.is_inside_tree() and DialogueBox.current(get_tree()) == null and Travel.current == null
	await seconds(0.6)
	var not_again := DialogueBox.current(get_tree()) == null
	p.global_position = Vector3(-660.0, 1.0, 75.0)
	await seconds(0.6)
	p.global_position = west.global_position + Vector3(0, -0.5, 0)
	var again := await wait_until(func(): return DialogueBox.current(get_tree()) != null, 3.0)
	check(stayed and not_again and again, "'Not yet' stays in Taipei; standing there does not ask again; coming back does")
	DialogueBox.current(get_tree()).dialogue.end()
	await seconds(0.5)
	p.global_position = Vector3(-660.0, 1.0, 75.0)
	await seconds(0.6)

	# By car, with a detour.
	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var car := xs.car
	region.get_node("Lighting").call("set_time_of_day", 10.0)
	car.global_position = Vector3(-670.0, 0.8, 75.0)
	await frames(5)
	car.enter(p)
	await frames(5)
	car.global_position = west.global_position + Vector3(0, -0.7, 0)
	var car_box := await wait_until(func(): return DialogueBox.current(get_tree()) != null, 3.0)
	var ctext : String = DialogueBox.current(get_tree()).dialogue.current.text if car_box else ""
	check(car_box and ctext.contains("by car") and DialogueBox.current(get_tree()).choice_texts()[0].contains("(drive)"),
		"driving into it: by car, and the car goes too ('%s')" % ctext)
	Travel.force_event = "detour"
	mm.set_flag("test_travel_marker", true)
	DialogueBox.current(get_tree()).dialogue.choose(0)
	var nt = await wait_for_scene("NewTaipeiLanding", 120.0)
	await frames(30)
	await seconds(1.0)
	var j := Travel.last_journey
	var hour := float(get_tree().get_first_node_in_group(&"environment_controller").get("time_of_day"))
	check(nt != null and j.by_car and j.event == "detour" and is_equal_approx(float(j.hours), 1.5) and absf(hour - 11.5) < 0.35,
		"by car with a detour: 30 minutes + 1 hour; New Taipei's clock shows %.2f (left at 10.00)" % hour)
	p = StoryKit.player(get_tree())
	var landing := get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	var conn := Vector3(30.0, 1.0, 0.0)
	check(p and p.global_position.distance_to(conn) < 2.0 and (p.get_meta(&"in_vehicle") if p.has_meta(&"in_vehicle") else null) == null and RegionManager.current_id == &"new_taipei",
		"arrival on foot at the foot of the Fuhe Bridge (%s), out of the car" % [p.global_position if p else null])
	check(p and (-p.global_transform.basis.z).x < -0.9, "facing west into Yonghe, the bridge behind (the arrival hint says so; fixed at 0123)")
	var pop2 := PopulationManager.find(get_tree())
	var zones_ok := landing and landing.zones.size() == 2 and landing.zones.all(func(z): return z.get_parent() == pop2)
	var missing := []
	for l in landing.labels + [landing.exit.label]:
		for ch in l.text:
			if ch != " " and ch != "\n" and !l.font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	check(landing and landing.exit.destination == &"taipei" and zones_ok and missing.is_empty() and landing.labels.size() == 2,   # the shops' names are painted boards (WP-208)
		"the landing: the exit back over the bridge, 2 infected zones, %d sign labels, every character in the font (missing %s)" % [landing.labels.size() if landing else 0, missing])
	var said := await wait_until(func(): return _hud_has(NewTaipeiLanding.ARRIVAL_HINT.substr(0, 30)), 5.0)
	check(said, "the landing says where Zhen is and what lies west (Zhulin Road, the Fu'an Temple)")
	if !landing.navigation.is_baked:
		await landing.navigation.navigation_ready
	var map := p.get_world_3d().navigation_map
	# (the server takes the new mesh up at its next sync, not at once)
	await wait_until(func(): return !NavigationServer3D.map_get_path(map, Vector3(-120.0, 0.0, 0.0), Vector3(-100.0, 0.0, 0.0), true).is_empty(), 20.0)
	var path := NavigationServer3D.map_get_path(map, Vector3(-120.0, 0.0, 0.0), Vector3(100.0, NewTaipeiLanding.DECK_Y, 0.0), true)
	var end_off := path[path.size() - 1].distance_to(Vector3(100.0, NewTaipeiLanding.DECK_Y, 0.0)) if path.size() > 0 else 99.0
	check(end_off < 1.5, "the navigation mesh runs from Yonghe Road up the ramp onto the bridge deck (%.1f m off)" % end_off)

	# Back on foot, infected on the way.
	if pop2:
		pop2.kill_all()
	var dmg = p.get("damageable")
	dmg.health.value_current = 30.0
	Travel.force_event = "infected"
	p.global_position = landing.exit.global_position + Vector3(0, -0.5, 0)
	var back_box := await wait_until(func(): return DialogueBox.current(get_tree()) != null, 3.0)
	check(back_box and DialogueBox.current(get_tree()).dialogue.current.text.contains("Taipei"), "the bridge back offers Taipei")
	DialogueBox.current(get_tree()).dialogue.choose(0)
	var tp = await wait_for_scene("TaipeiRegion", 120.0)
	await frames(30)
	await seconds(1.0)
	j = Travel.last_journey
	p = StoryKit.player(get_tree())
	var hp := float(p.get("damageable").health.value_current)
	var hour2 := float(get_tree().get_first_node_in_group(&"environment_controller").get("time_of_day"))
	check(tp != null and !j.by_car and j.event == "infected" and float(j.damage) > 0.0 and hp >= 10.0 - 0.01 and hp < 30.0,
		"on foot with infected on the bridge: hurt (%.1f), never below 10 (health %.1f)" % [float(j.damage), hp])
	check(p.global_position.distance_to(Vector3(-676.0, 1.0, 75.0)) < 2.0 and absf(hour2 - float(j.arrive_hour)) < 0.35 and hour2 > 12.5,
		"back on Xinyi Road's west end (%s); Taipei's clock carried on (%.2f, not the 10.00 it was left at)" % [p.global_position, hour2])
	check((-p.global_transform.basis.z).x > 0.9, "facing east into the city (fixed at 0125: the marker faced out)")
	check(mm.get_flag("test_travel_marker", false) and RegionManager.visited.has(&"new_taipei") and RegionManager.visited.has(&"taipei"),
		"flags carried; both regions visited")
	Travel.force_event = ""


func _hud_has(text: String) -> bool:
	for l in get_tree().root.find_children("", "Label", true, false):
		if l.is_visible_in_tree() and String(l.text).contains(text):
			return true
	for l in get_tree().root.find_children("", "RichTextLabel", true, false):
		if l.is_visible_in_tree() and String(l.text).contains(text):
			return true
	return false
