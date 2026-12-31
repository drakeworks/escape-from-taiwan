extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## Leak watch (the post-polish bug hunt): the game travels back and forth between two regions (the test yard and
## Keelung) six times and counts, on each return to the same place, what a long session would pile up:
## - objects, nodes, orphan nodes (nodes out of the tree that nobody frees) and resources (Performance monitors);
## - connections on every autoload's signals and on the scene tree's (a lambda that does not use its node stays
##   connected after the node is freed, and runs on every later emit);
## - members of every group, timers in the tree, audio players in the tree, the entity registry.
## After two warm-up trips the counts must stay flat: per trip, no node, orphan, connection or group member more,
## and objects and resources within a small margin (caches settle). On a failure it prints which counts grew and
## the orphan nodes, so the leak can be found.

const TRIPS := 6
const WARM := 2
const FIXTURE := "res://tools/qa/fixtures/test_region/region.tres"
## The region visited (test_eft_leak_watch_taipei overrides these).
var region := &"keelung"
var region_scene := "KeelungRegion"
var region_name := "Keelung"
var trips := TRIPS


func _connections(o: Object) -> Dictionary:
	var out := {}
	for s in o.get_signal_list():
		var n : int = o.get_signal_connection_list(s.name).size()
		if n > 0:
			out[String(s.name)] = n
	return out


func _sample() -> Dictionary:
	var d := {}
	d["objects"] = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	d["nodes"] = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	d["orphans"] = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	d["resources"] = int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	var conn := 0
	for c in get_tree().root.get_children():
		if c == get_tree().current_scene:
			continue
		var cs := _connections(c)
		for k in cs:
			d["conn " + String(c.name) + "." + k] = cs[k]
			conn += cs[k]
	var ts := _connections(get_tree())
	for k in ts:
		d["conn tree." + k] = ts[k]
		conn += ts[k]
	d["connections"] = conn
	# What is not in the scene outlives it: that is where nodes pile up. The scene itself is built anew on every visit, with a few
	# sparks, birds and sounds more or less at the moment of counting (0266: 9648, 9652, 9649, 9648, 9653).
	var kept := 0
	var timers := 0
	var audio := 0
	var stack : Array[Node] = [get_tree().root]
	var groups := {}
	while !stack.is_empty():
		var n : Node = stack.pop_back()
		if n != get_tree().root and n != get_tree().current_scene and !get_tree().current_scene.is_ancestor_of(n):
			kept += 1
		if n is Timer:
			timers += 1
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D or n is AudioStreamPlayer2D:
			audio += 1
		for g in n.get_groups():
			if !String(g).begins_with("_"):
				groups[String(g)] = int(groups.get(String(g), 0)) + 1
		stack.append_array(n.get_children())
	d["kept nodes"] = kept
	d["timers"] = timers
	d["audio players"] = audio
	for g in groups:
		d["group " + g] = groups[g]
	var er := get_node_or_null("/root/EntityRegistry")
	if er:
		for c in er.get_categories():
			d["entities " + String(c)] = er.count(c)
		d["entity slots"] = er._by_category.values().reduce(func(a, v): return a + v.size(), 0)
	return d


func _arrive(id: StringName, scene_name: String) -> bool:
	if !RegionManager.travel_to(id):
		return false
	var s := await wait_for_scene(scene_name, 120.0)
	await wait_until(func(): return find_player() != null, 30.0)
	await seconds(3.0)   # streaming, warm-up and deferred frees settle
	Subtitles.get_or_make(get_tree())   # made by a scene's first spoken line, and he does not remark on something at every arrival: there from the start, then
	return s != null


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	var fixture := load(FIXTURE) as RegionDefinition
	RegionManager.register(fixture)
	CogitoSceneManager.start_new_game(fixture.scene_path)
	await wait_for_scene("TestRegion", 60.0)
	await seconds(2.0)
	var at_yard := []
	var at_keelung := []
	var ok := true
	for t in trips:
		ok = ok and await _arrive(region, region_scene)
		at_keelung.append(_sample())
		ok = ok and await _arrive(&"test_region", "TestRegion")
		at_yard.append(_sample())
		print("LEAK trip %d: yard objects %d nodes %d orphans %d resources %d connections %d | region objects %d nodes %d orphans %d" % [t + 1,
			at_yard[t].objects, at_yard[t].nodes, at_yard[t].orphans, at_yard[t].resources, at_yard[t].connections,
			at_keelung[t].objects, at_keelung[t].nodes, at_keelung[t].orphans])
	check(ok, "%d round trips between the test yard and %s" % [trips, region_name])
	for pair in [["the test yard", at_yard], [region_name, at_keelung]]:
		var a : Dictionary = pair[1][WARM - 1]
		var b : Dictionary = pair[1][trips - 1]
		var more := trips - WARM
		var grew := []
		for k in b:
			var before := int(a.get(k, 0))
			var per := float(int(b[k]) - before) / more
			var margin := 0.0
			if k == "objects":
				margin = 40.0
			elif k == "nodes":
				margin = 5.0   # the yard's too: its pool holds other bodies at every visit, of more or fewer parts (0268, ten trips: 1456, 1461, 1455, 1452, 1459)
			elif k == "resources":
				margin = 10.0
			if per > margin:
				grew.append("%s %d→%d" % [k, before, int(b[k])])
		check(grew.is_empty(), "in %s nothing piles up over %d more trips (nodes, orphans, connections, groups, timers, audio flat; objects and resources within a margin)%s"
			% [pair[0], more, "" if grew.is_empty() else ": " + ", ".join(grew)])
		if !grew.is_empty():
			Node.print_orphan_nodes()
