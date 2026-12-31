extends "res://tools/qa/test_case.gd"
## WP-097 stage 3a: save compatibility (SaveFixture; D-172). Every fixture set in res://tools/qa/fixtures/saves/ (one
## per checkpoint that wrote one, from 0159) is loaded the way a player loads a save, from the main menu in a fresh
## process, and compared with the state the older build saved (expect.json):
## - the region and the position (0.6 m); every flag; every mission's status; the inventory and the equipment;
##   health, hunger, thirst, fatigue and serum (1.5); every faction's standing; the routes known and the one chosen;
## - every region's scene state the slot holds is carried into the game being played (the temp slot);
## - the save version: this build's, or an older one migrated up to it (EFTSave.loaded_version).
## The comparison itself is checked against a changed flag, count and missing key.
## A failure here means a change broke the saves players already have: add a migration (TECHNICAL_ARCHITECTURE,
## "Save format"), never rewrite the fixture.

var e : Dictionary


func _diff(want: Dictionary, got: Dictionary, tol := -1.0) -> Array:
	var out := []
	for k in want:
		if !got.has(k):
			out.append("%s missing" % k)
		elif tol >= 0.0 and typeof(want[k]) in [TYPE_FLOAT, TYPE_INT]:
			if absf(float(want[k]) - float(got[k])) > tol:
				out.append("%s %s != %s" % [k, got[k], want[k]])
		elif str(want[k]) != str(got[k]):
			out.append("%s %s != %s" % [k, got[k], want[k]])
	return out


func run() -> void:
	var sets := SaveFixture.sets()
	var count := 0
	for cp in sets:
		count += (sets[cp] as Array).size()
	check(sets.has("0159") and count >= 4, "fixture sets %s (%d saves)" % [sets.keys(), count])
	for cp in sets:
		for slot in sets[cp]:
			e = SaveFixture.install(cp, slot)
			await open_scene("res://demo/demo_main_menu.tscn")
			CogitoSceneManager.switch_active_slot_to(slot)
			CogitoSceneManager.load_game(slot)
			await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == e.scene and find_player() != null, 120.0)
			await frames(30)
			var g := SaveFixture.snapshot(get_tree(), slot)
			var pos := Vector3(e.position[0], e.position[1], e.position[2])
			var gpos := Vector3(g.position[0], g.position[1], g.position[2])
			var problems := []
			if g.scene != e.scene:
				problems.append("scene %s" % g.scene)
			if gpos.distance_to(pos) > 0.6:
				problems.append("position %s, saved %s" % [gpos, pos])
			problems.append_array(_diff(e.flags, g.flags).map(func(x): return "flag " + x))
			problems.append_array(_diff(e.missions, g.missions).map(func(x): return "mission " + x))
			problems.append_array(_diff(e.inventory, g.inventory).map(func(x): return "item " + x))
			problems.append_array(_diff(e.equipment, g.equipment).map(func(x): return "equipped " + x))
			var attrs : Dictionary = e.attributes.duplicate()
			attrs.erase("stamina")   # regenerates while loading
			problems.append_array(_diff(attrs, g.attributes, 1.5).map(func(x): return "attribute " + x))
			problems.append_array(_diff(e.factions, g.factions).map(func(x): return "standing " + x))
			if str(e.routes_known) != str(g.routes_known) or e.committed != g.committed:
				problems.append("routes %s / %s, saved %s / %s" % [g.routes_known, g.committed, e.routes_known, e.committed])
			var carried := CogitoSceneManager.scene_states_in(CogitoSceneManager.TEMP_SLOT)
			for s in e.scene_states:
				if !carried.has(s):
					problems.append("scene state %s not carried into the game" % s)
			var es := get_node("/root/EFTSave")
			if int(es.loaded_version) != int(es.VERSION) or int(e.version) > int(es.VERSION):
				problems.append("save version %d loaded as %d (this build %d)" % [int(e.version), es.loaded_version, es.VERSION])
			check(problems.is_empty(), "%s/%s (saved by %s, %s): %d flags, %d missions, %d items, %d regions' states, version %d restored %s"
				% [cp, slot, e.engine, String(e.scene).get_file(), e.flags.size(), e.missions.size(), e.inventory.size(), e.scene_states.size(), int(e.version), problems.slice(0, 6)])
			CogitoSceneManager.delete_save_slot(slot)
	# Not vacuous: a changed flag, item count, standing and route are each reported.
	var want := {"flags": {"a1_done": true}, "inventory": {"bandage": 3}, "factions": {"temple_watch": 30}}
	var got := {"flags": {"a1_done": false}, "inventory": {"bandage": 2}, "factions": {"temple_watch": 30}}
	var caught := _diff(want.flags, got.flags).size() + _diff(want.inventory, got.inventory).size() + _diff(want.factions, got.factions).size() + _diff({"x": 1}, {}).size()
	check(caught == 3, "the comparison reports a flipped flag, a changed count and a missing key, and passes an equal standing (%d reported)" % caught)
