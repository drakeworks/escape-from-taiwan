extends Node
## WP-194 coverage map, the census: every thing a player can meet in each region, written as JSON for
## coverage_map.py to cross-reference with the tests and the audit tools.
##
## Run (headless; one region per process keeps memory low):
##   timeout 1500 godot --headless --path . res://tools/qa/coverage/census.tscn -- <out_dir> [--only <region>] [--all-floors]
##
## What counts as a thing (one entry per object, with every kind it has):
## - anything with an interaction component (the player's E/F prompts): its component types and prompt texts;
## - loot containers, survival doors, beds, workbenches, stores (StoreInstance), clerks, survivors, guards, the
##   drivable cars, travel exits, parcel lockers, fuel pumps, readables, the safehouse lock;
## - the interiors (store, apartment, commercial, safehouse shells) and the region's districts (its top-level
##   built areas) as places.
## Taipei 101's floors stream: the street level is counted, plus the storeys in TOWER_FLOORS (--all-floors: every
## storey the streamer knows, slower).
## The story directors are off (as in the scene audit), so people a director spawns later are not counted; the
## report says so.

const REGIONS := [
	["taipei", "res://game/world/regions/taipei/taipei_region.tscn"],
	["songshan", "res://game/world/regions/songshan/songshan_region.tscn"],
	["keelung", "res://game/world/regions/keelung/keelung_region.tscn"],
	["tamsui", "res://game/world/regions/tamsui/tamsui_region.tscn"],
	["new_taipei", "res://game/world/regions/new_taipei/new_taipei_landing.tscn"],
]
const TOWER_FLOORS := ["P:-1", "P:1", "P:2", "P:3", "P:4", "P:5", "T:-1", "T:1", "T:2", "T:3", "T:35", "T:89",
	"T:91", "K:-2", "K:-3"]
## Subtrees that are not the world (the player's own HUD and tools, pools).
const SKIP := ["Player", "Player_HUD", "PauseMenu", "Population", "InfectedPool", "Weather", "Throwing", "ShaderWarmup"]
## Object classes counted as things even without an interaction component.
const CLASSES := ["LootContainer", "SurvivalDoor", "SafehouseBed", "Workbench", "StoreInstance", "StoreClerk",
	"Survivor", "PenglaiGuard", "DrivableCar", "TravelExit", "ParcelLocker", "FuelPump", "SafehouseLock",
	"StoreKiosk", "StoreATM", "StoreAppliance", "Household", "SafehouseInterior", "RouteMap"]
## Interior shells, counted as places.
const INTERIOR_SCRIPTS := ["apartment_interior.gd", "commercial_interior.gd", "safehouse_interior.gd"]

var out_dir := "/tmp/coverage"
var only := ""
var all_floors := false


func _ready() -> void:
	_main.call_deferred()


func _main() -> void:
	var args := OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		var a : String = args[i]
		if a == "--only" and i + 1 < args.size():
			only = args[i + 1]
			i += 2
			continue
		if a == "--all-floors":
			all_floors = true
		elif !a.begins_with("--"):
			out_dir = a
		i += 1
	DirAccess.make_dir_recursive_absolute(out_dir)
	_setup_game()
	for reg in REGIONS:
		if only != "" and reg[0] != only:
			continue
		await _region(reg[0], reg[1])
	await get_tree().process_frame
	get_tree().quit(0)


func _setup_game() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	XinyiSouth.auto_start_missions = false
	FamiWayPrologue.auto_run = false
	Act1Director.auto_run = false
	Act2Director.auto_run = false
	Act3Director.auto_run = false
	Act3Tamsui.auto_run = false
	Act3Keelung.auto_run = false
	StorySequence.fast = false
	TaipeiRegion.story_clock = false
	get_node("/root/EFTSave").autosave_on_region_change = false


func _region(id: String, path: String) -> void:
	var t0 := Time.get_ticks_msec()
	print("CENSUS loading ", id)
	var scene := (load(path) as PackedScene).instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	RegionManager._set_current(RegionManager.region_for_scene(path))
	await _settle()
	var notes := []
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer")
	if streamer:
		var floors : Array = TOWER_FLOORS
		if all_floors and streamer.has_method("all_keys"):
			floors = streamer.all_keys()
		for k in floors:
			if !streamer.forced.has(k):
				streamer.forced.append(k)
		streamer.load_now(floors)
		for f in 30:
			await get_tree().physics_frame
		notes.append("Taipei 101 storeys counted: %s" % str(streamer.loaded.keys()))
	var things := {}
	var places := []
	_walk(scene, scene, things, places)
	var list := things.values()
	list.sort_custom(func(a, b): return a.path < b.path)
	# Districts: the region's top-level built areas (a child with many nodes under it).
	for c in scene.get_children():
		if c is Node3D and !SKIP.has(String(c.name)):
			var n := _count(c)
			if n >= 150:
				places.append({"kind": "district", "class": _class_of(c), "path": String(c.name), "nodes": n,
					"position": [snappedf((c as Node3D).global_position.x, 0.1), 0.0, snappedf((c as Node3D).global_position.z, 0.1)]})
	# The hand count the census is checked against: the engine's own groups and every interaction component.
	var check := {"group loot_container": get_tree().get_nodes_in_group(&"loot_container").size(),
		"group survival_door": get_tree().get_nodes_in_group(&"survival_door").size(),
		"group travel_exits": get_tree().get_nodes_in_group(&"travel_exits").size(),
		"interaction components": _count_components(scene)}
	var by_kind := {}
	for t in list:
		for k in t.kinds:
			by_kind[k] = int(by_kind.get(k, 0)) + 1
	var res := {"region": id, "scene": path, "things": list, "places": places, "by_kind": by_kind, "hand_count": check,
		"notes": notes + ["story directors off: people they spawn later are not counted"],
		"ms": Time.get_ticks_msec() - t0}
	var f := FileAccess.open(out_dir.path_join("census_%s.json" % id), FileAccess.WRITE)
	f.store_string(JSON.stringify(res, "  "))
	f.close()
	print("CENSUS %s: %d things, %d places, %s, hand count %s (%d ms)" % [id, list.size(), places.size(), JSON.stringify(by_kind), JSON.stringify(check), res.ms])
	get_tree().current_scene = null
	scene.queue_free()
	for k in 20:
		await get_tree().process_frame


func _count(n: Node) -> int:
	var k := 1
	for c in n.get_children():
		k += _count(c)
	return k


func _count_components(n: Node) -> int:
	var k := 0
	for c in n.get_children():
		if SKIP.has(String(c.name)):
			continue
		if c is InteractionComponent:
			k += 1
		k += _count_components(c)
	return k


func _settle() -> void:
	for f in 60:
		await get_tree().physics_frame
	var last := -1
	var stable := 0
	for k in 60:
		for f in 15:
			await get_tree().physics_frame
		var n := get_tree().get_node_count()
		stable = stable + 1 if n == last else 0
		last = n
		if stable >= 3:
			break


## Script path -> class_name (Godot 4.2 has no Script.get_global_name()).
var _class_names := {}


func _class_of(n: Node) -> String:
	if _class_names.is_empty():
		for c in ProjectSettings.get_global_class_list():
			_class_names[c.path] = String(c["class"])
	var s : Script = n.get_script()
	while s:
		var g : String = _class_names.get(s.resource_path, "")
		if g != "":
			return g
		s = s.get_base_script()
	return ""


func _script_file(n: Node) -> String:
	var s : Script = n.get_script()
	return s.resource_path.get_file() if s else ""


## The nearest ancestor that is a 3D body or a class we count: the thing a component belongs to.
func _owner_thing(c: Node) -> Node:
	var p := c.get_parent()
	while p and !(p is Node3D):
		p = p.get_parent()
	return p


func _entry(things: Dictionary, scene: Node, n: Node) -> Dictionary:
	var key := String(scene.get_path_to(n))
	if !things.has(key):
		var pos := Vector3.ZERO
		if n is Node3D and (n as Node3D).is_inside_tree():
			pos = (n as Node3D).global_position
		things[key] = {"path": key, "name": String(n.name), "class": _class_of(n), "script": _script_file(n),
			"kinds": [], "prompts": [], "position": [snappedf(pos.x, 0.1), snappedf(pos.y, 0.1), snappedf(pos.z, 0.1)],
			"area": String(scene.get_path_to(n)).get_slice("/", 0)}
	return things[key]


func _add_kind(e: Dictionary, k: String) -> void:
	if k != "" and !e.kinds.has(k):
		e.kinds.append(k)


func _walk(n: Node, scene: Node, things: Dictionary, places: Array) -> void:
	for c in n.get_children():
		if SKIP.has(String(c.name)):
			continue
		var cls := _class_of(c)
		if c is InteractionComponent:
			var o := _owner_thing(c)
			if o:
				var e := _entry(things, scene, o)
				_add_kind(e, "interact:" + (_script_file(c).get_basename() if _script_file(c) != "" else cls))
				var txt := String(c.get("interaction_text"))
				if txt != "" and !e.prompts.has(txt):
					e.prompts.append(txt)
				var oc := _class_of(o)
				if oc != "":
					_add_kind(e, oc)
		elif CLASSES.has(cls):
			_add_kind(_entry(things, scene, c), cls)
		elif c.is_in_group(&"loot_container"):
			_add_kind(_entry(things, scene, c), "LootContainer")
		if INTERIOR_SCRIPTS.has(_script_file(c)) or cls == "StoreInstance":
			var pos := (c as Node3D).global_position if c is Node3D else Vector3.ZERO
			places.append({"kind": "interior", "class": cls if cls != "" else _script_file(c).get_basename(),
				"path": String(scene.get_path_to(c)), "position": [snappedf(pos.x, 0.1), snappedf(pos.y, 0.1), snappedf(pos.z, 0.1)]})
		_walk(c, scene, things, places)
