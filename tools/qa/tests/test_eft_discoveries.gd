extends "res://tools/qa/test_case.gd"
## WP-070 (D-189): notes, phones, voice messages, the evidence and the radio (Discoveries, RadioSchedule,
## DiscoveryDirector, JournalPanel).
## - Taipei: its three props placed near their anchors (the safehouse's street door, a store's sales floor, the road to
##   Songshan) on level ground, in the clear, never inside a road out's zone (its journey offer would come up).
## - Reading the flyer: the card shows it, the journal has it, and it offers the painkillers request.
## - The story makes the mother's first message known (a1_fever_done).
## - The radio by hour and story: the emergency service by day, nothing at 23:00 before Lulu answers, Midnight
##   Taipei after; the journal's page (J after Standing and Routes) listens and shows it; J again closes.
## - Every other region places its props (the roads out carry no navigation mesh: level ground in the clear).

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func _press(panel: StandingPanel) -> void:
	var ev := InputEventAction.new()
	ev.action = &"journal"
	ev.pressed = true
	panel._unhandled_input(ev)
	await frames(2)


func _props_ok(d: DiscoveryDirector, region: StringName) -> Array:
	var bad := []
	var want := Discoveries.props_in(region)
	for id in want:
		var b : Node3D = d.props.get(id)
		if b == null:
			bad.append("%s missing" % id)
			continue
		var a := d.anchor(Discoveries.entry(id).anchor)
		if Vector2(b.global_position.x - a.x, b.global_position.z - a.z).length() > 22.5:
			bad.append("%s far" % id)
		if d.in_exit(b.global_position):
			bad.append("%s in a road out's zone" % id)
	return bad


func _load(id: StringName) -> DiscoveryDirector:
	var def := RegionManager.get_definition(id)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	CogitoSceneManager.start_new_game(def.scene_path)
	var arrived := func():
		var cs := get_tree().current_scene
		return cs != null and cs.get_instance_id() != before and cs.scene_file_path == def.scene_path and find_player() != null
	await wait_until(arrived, 120.0)
	await frames(20)
	var p := find_player()
	return p.get_node_or_null("Discoveries") as DiscoveryDirector if p else null


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var d := p.get_node_or_null("Discoveries") as DiscoveryDirector
	var journal := p.get_node_or_null("JournalPanel") as JournalPanel
	var bad := _props_ok(d, &"taipei") if d else ["no director"]
	check(d != null and journal != null and bad.is_empty() and d.props.size() == 3,
		"Taipei: %d props placed near their anchors %s %s" % [d.props.size() if d else 0, d.props.keys() if d else [], bad])

	# Reading.
	var mm := get_node("/root/MissionManager")
	var before : int = mm.status(&"board_medicine")
	d.read(&"n_clinic_flyer")
	var started : bool = before != mm.Status.AVAILABLE or mm.status(&"board_medicine") == mm.Status.ACTIVE
	check(Discoveries.is_found(get_tree(), &"n_clinic_flyer") and d.is_card_open() and d._card_title.text == "A flyer by the till" and started
		and before == mm.Status.AVAILABLE,
		"reading the flyer: the card shows it, the journal has it, the painkillers request is offered (status %d -> %d)" % [before, mm.status(&"board_medicine")])
	d.close_card()

	# The story.
	var had := Discoveries.is_found(get_tree(), &"v_mum_1")
	mm.set_flag("a1_fever_done", true)
	d.tick()
	check(!had and Discoveries.is_found(get_tree(), &"v_mum_1") and !Discoveries.is_found(get_tree(), &"v_mum_2"),
		"the story: the mother's first message known once the fever night is over, not the second")

	# The radio.
	var noon := RadioSchedule.on_air(get_tree(), 12.0).map(func(s): return s.id)
	var late_before := RadioSchedule.on_air(get_tree(), 23.0).map(func(s): return s.id)
	mm.set_flag("a1_radio_done", true)
	var late_after := RadioSchedule.on_air(get_tree(), 23.0).map(func(s): return s.id)
	mm.set_flag("a1_tower_done", true)
	var noon2 := RadioSchedule.on_air(get_tree(), 12.0).map(func(s): return s.id)
	check(noon == [&"r_em_1"] and late_before.is_empty() and late_after == [&"radio.01"] and noon2 == [&"r_em_2"]
		and RadioSchedule.in_hours("22-3", 1.5) and !RadioSchedule.in_hours("22-3", 4.0),
		"the radio: noon %s; 23:00 %s before Lulu answers, %s after; noon after the tower %s" % [noon, late_before, late_after, noon2])

	# The journal's page.
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(23.0)
	await frames(3)
	var standing := p.find_child("StandingPanel", true, false) as StandingPanel
	await _press(standing)
	await _press(standing)
	await _press(standing)
	var open := journal.is_open()
	var rows := journal.entries()
	var has := func(id): return rows.any(func(r): return r[1] == id)
	var shown := journal.shown_title()
	var heard := RadioSchedule.is_heard(get_tree(), &"radio.01")
	await _press(standing)
	check(open and heard and has.call(&"radio.01") and has.call(&"n_clinic_flyer") and has.call(&"v_mum_1") and shown.contains("Midnight Taipei") and shown.contains("instant coffee")
		and !journal.is_open() and !standing.is_open(),
		"the journal: J three times opens it (%s), Lulu heard and shown ('%s'), the flyer and the message listed (%d rows); J closes it" % [open, shown, rows.size()])

	# Every other region.
	var report := []
	var all_ok := true
	for id in [&"new_taipei", &"tamsui", &"keelung", &"songshan"]:
		var dd := await _load(id)
		var b := _props_ok(dd, id) if dd else ["no director"]
		report.append("%s %d %s" % [id, dd.props.size() if dd else 0, b])
		all_ok = all_ok and b.is_empty() and dd.props.size() == Discoveries.props_in(id).size()
	check(all_ok, "every other region places its props: %s" % [report])
