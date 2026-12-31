extends "res://tools/qa/test_case.gd"
## WP-093 stage 3 (D-181): the regions' looks against Taipei's, as built.
## - Tamsui's old street has iron window cages over most upper windows (as Yonghe's and Xinyi South's).
## - Songshan's apron has high-mast floodlights on the terminal side: lit spotlights aimed down and north over the
##   apron, clear of the parked airliners' wings and of the apron's middle (the plane's way out of the hangar).
## - documentation/development/VISUAL_CHECKLIST.md covers every region and names each region's picture tool, and
##   every picture tool it names exists.

const CHECKLIST := "res://documentation/development/VISUAL_CHECKLIST.md"


func _load(id: StringName) -> Node:
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(id)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	CogitoSceneManager.start_new_game(def.scene_path)
	var arrived := func() -> bool:
		var cs := get_tree().current_scene
		return cs != null and cs.get_instance_id() != before and cs.scene_file_path == def.scene_path and find_player() != null
	await wait_until(arrived, 120.0)
	await frames(10)
	return get_tree().current_scene


## WP-238: a region's masts and lamps burn at night and not at noon.
func _dusk(where: String, at_least: int) -> void:
	var sky := get_tree().get_first_node_in_group(&"t101_lighting")
	var lit := []
	for hour : float in [12.0, 21.5]:
		sky.set_time_of_day(hour)
		await frames(3)
		lit.append(get_tree().get_nodes_in_group(&"dusk_light").filter(func(l: Light3D) -> bool: return l.visible and l.light_energy > 0.3).size())
	var all := get_tree().get_nodes_in_group(&"dusk_light").size()
	check(all >= at_least and lit == [0, all], "%s's %d floodlights and lamps: %d lit at noon, %d at night" % [where, all, lit[0], lit[1]])


func run() -> void:
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	EFTSave.autosave_on_region_change = false
	PopulationManager.default_auto_spawn = false

	var tamsui := (await _load(&"tamsui")).find_child("Tamsui", true, false)
	if tamsui == null:
		tamsui = get_tree().current_scene
	var cages : int = tamsui.get("cages")
	var lots : int = tamsui.get("lots")
	check(cages >= 60 and cages > lots, "Tamsui's old street: %d iron window cages on %d shophouses" % [cages, lots])
	var songshan := (await _load(&"songshan")).find_child("Songshan", true, false)
	if songshan == null:
		songshan = get_tree().current_scene
	await _dusk("Songshan", SongshanRegion.MASTS.size())      # (leaves it at night)
	var spots : Array = songshan.find_children("*", "SpotLight3D", false, false)
	var bad := []
	for l in spots:
		var sl := l as SpotLight3D
		var aim := -sl.global_basis.z
		if sl.light_energy <= 0.0 or aim.y > -0.5 or aim.z > -0.2:
			bad.append(sl.name)
	var clear := true
	for mx in SongshanRegion.MASTS:
		for a in SongshanRegion.AIRLINERS:
			if absf(mx - (a as Vector3).x) < 19.0:
				clear = false
		if SongshanRegion.MAST_Z < SongshanRegion.APRON.position.y + 3.0 or SongshanRegion.MAST_Z > SongshanRegion.APRON.end.y:
			clear = false
	check(songshan.get("floodlights") == SongshanRegion.MASTS.size() and spots.size() >= SongshanRegion.MASTS.size() and bad.is_empty() and clear,
		"Songshan's apron: %d floodlight masts, lit, aimed down and north over the apron (%s), clear of the airliners' wings" % [spots.size(), bad])

	await _load(&"keelung")
	await _dusk("Keelung", 20)

	var doc := FileAccess.get_file_as_string(CHECKLIST)
	var missing := []
	for word in ["Taipei", "Taipei 101", "New Taipei", "Yonghe", "Zhonghe", "Tamsui", "Keelung", "Songshan", "test_eft_graphics_audit",
			"test_eft_graphics_regions", "test_eft_impact_fx"]:
		if !doc.contains(word):
			missing.append(word)
	var tools := []
	var rx := RegEx.create_from_string("tools/qa/shots/([a-z0-9_]+)\\.tscn")
	for m in rx.search_all(doc):
		if !ResourceLoader.exists("res://tools/qa/shots/%s.tscn" % m.get_string(1)):
			tools.append(m.get_string(1))
	check(!doc.is_empty() and missing.is_empty() and tools.is_empty() and rx.search_all(doc).size() >= 5,
		"the visual checklist covers every region and its tests (missing %s); every picture tool it names exists (missing %s)" % [missing, tools])
