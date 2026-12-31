extends "res://tools/qa/test_case.gd"
## WP-064 (D-188): the map (WorldMap, the "map" action).
## - The EFT player has it, closed; the map action opens it (the mouse freed) and closes it (the mouse back);
##   Escape closes it too.
## - Here: Taipei inside its map_rect; a height picture made by rays (streets, buildings); Zhen's
##   arrow where he stands; every road out, named for where it goes; the safehouse; the tracked mission's objective;
##   the district's stores once the district map is printed (WP-116's flag).
## - The height picture is built once per region and kept.
## - Greater Taipei: the five regions with whether Zhen has been there, which one he is in, and their danger.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


## As test_eft_factions does for the journal: the event straight to the map's handler (headless input routing).
func _press(map: WorldMap, action: StringName) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	map._unhandled_input(e)
	await frames(2)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(TAIPEI)
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var map := p.get_node_or_null("WorldMap") as WorldMap
	var closed := map != null and !map.is_open()
	var mouse := Input.mouse_mode   # a headless display keeps the mouse visible: the map must give back what it found
	await _press(map, &"map")
	var opened := map.is_open() and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE
	await _press(map, &"map")
	var shut := !map.is_open() and Input.mouse_mode == mouse
	await _press(map, &"map")
	await _press(map, &"ui_cancel")
	check(closed and opened and shut and !map.is_open(), "the player has the map: M opens it (mouse free) and closes it (mouse as it was); Escape closes it")

	# Here.
	var mm := get_node("/root/MissionManager")
	var area := ObjectiveArea.new()
	area.area_id = &"qa_map_spot"
	region.add_child(area)
	area.global_position = p.global_position + Vector3(30, 0, -40)
	var def := MissionDefinition.new()
	def.id = &"qa_map_mission"
	def.title = "QA"
	var o := ReachAreaObjective.new()
	o.id = &"go"
	o.text = "Go there"
	o.area_id = &"qa_map_spot"
	def.objectives.append(o)
	mm.register(def)
	mm.start(&"qa_map_mission")
	mm.tracked = &"qa_map_mission"
	map.open()
	await frames(3)
	var marks := map.markers()
	var kinds := {}
	for m in marks:
		kinds[m.kind] = int(kinds.get(m.kind, 0)) + 1
	var me : Array = marks.filter(func(m): return m.kind == &"player")
	var obj : Array = marks.filter(func(m): return m.kind == &"objective")
	var exits := get_tree().get_nodes_in_group(&"travel_exits").size()
	var labels : Array = marks.filter(func(m): return m.kind == &"exit").map(func(m): return m.label)
	var rect := RegionManager.current().map_rect
	var corner_ok : bool = map.to_map(Vector3(rect.position.x, 0, rect.position.y)).distance_to(map._area.position) < 0.5 \
		and map.to_map(Vector3(rect.end.x, 0, rect.end.y)).distance_to(map._area.end) < 0.5
	await wait_until(func(): return map.picture_done(), 60.0)
	var img : Image = map._pic.get("img")
	var street := 0
	var tall := 0
	var street_r := WorldMap.colour_for(0.0).r
	if img:
		for y in range(0, img.get_height(), 4):
			for x in range(0, img.get_width(), 4):
				var r := img.get_pixel(x, y).r
				if absf(r - street_r) < 0.006:
					street += 1
				elif r > 0.6:
					tall += 1
	check(map.title.text.begins_with("Taipei") and map.picture_done() and img.get_width() == WorldMap.CELLS and street > 50 and tall > 20 and corner_ok,
		"here: %s, a %dx%d height picture inside the region's map_rect (%d street cells, %d tall-building cells of a 1-in-16 sample)" % [map.title.text, img.get_width(), img.get_height(), street, tall])
	check(me.size() == 1 and map._area.has_point(me[0].map) and me[0].map.distance_to(map.to_map(p.global_position)) < 0.5
		and kinds.get(&"exit", 0) == exits and exits >= 3 and labels.has("To New Taipei") and kinds.get(&"safehouse", 0) >= 1
		and obj.size() == 1 and (obj[0].world as Vector3).distance_to(area.global_position) < 0.1,
		"markers: Zhen where he stands, %d roads out %s, the safehouse, the tracked objective" % [exits, labels])

	var stores_before : int = kinds.get(&"store", 0)
	mm.set_flag("map/xinyi_south")
	var stores : Array = map.markers().filter(func(m): return m.kind == &"store").map(func(m): return m.label)
	check(stores_before == 0 and stores.size() == 2,
		"the district map printed at a kiosk (flag map/xinyi_south) shows Xinyi South's two stores %s" % [stores])

	# Greater Taipei; the picture kept for the next opening.
	map.close()
	map.open()
	var kept : bool = map.picture_done() and map._pic.get("img") == img
	var rows := map.overview()
	var here : Array = rows.filter(func(r): return r.here)
	check(kept and rows.size() == 5 and here.size() == 1 and here[0].id == &"taipei" and here[0].visited and rows.any(func(r): return !r.visited)
		and rows.all(func(r): return RegionThreat.level_index(r.danger) >= 0) and map.overview_box.get_child_count() == 5,
		"the picture is kept for the next opening; Greater Taipei: five regions, Taipei here and visited, the others not yet; each with its danger (%s)" % [rows.map(func(r): return "%s %s" % [r.id, r.danger])])
	map.close()
