extends Node
## RegionManager autoload (WP-062, D-106): the regions of Greater Taipei and which one the player is in.
## - Finds every RegionDefinition at `game/world/regions/<folder>/region.tres` (tests can register more).
## - The current region is the one whose scene is the current scene (none on menus and in showcases).
## - travel_to() moves to another region through the scene manager, keeping all state (a TEMP transition:
##   the region left is saved, the one entered is restored from its last visit).
## - Region-scoped save data: a provider whose data belongs to one region (cleared spawn zones, a building's
##   power) saves under scoped_key(), "<key>@<region id>", so each region keeps its own.
## - Saves the regions visited and the current one (provider "regions").

signal region_changed(region_id: StringName, previous_id: StringName)

const REGIONS_DIR := "res://game/world/regions/"
const SAVE_KEY := "regions"

var definitions : Dictionary = {}   # id -> RegionDefinition
var current_id : StringName = &""
var visited : Array[StringName] = []
## WP-063: the clock carried into the next region (each region's scene saves its own time of day); set by
## travel_to from the region being left, after any journey time; -1: none.
var carried_hour := -1.0
## WP-068 (D-186): infected killed per region (saved), which lowers its threat a little each.
var kills : Dictionary = {}
## WP-093 stage 4 (D-182): the weather carried with the clock (a Weather's save data; {} none).
var carried_weather := {}


func _ready() -> void:
	_scan()
	CogitoSceneManager.register_save_provider(self)
	CogitoSceneManager.scene_changed.connect(_on_scene_changed)
	CogitoSceneManager.new_game_started.connect(func(): visited.clear())
	get_tree().node_added.connect(_on_node_added)


func _scan() -> void:
	var dir := DirAccess.open(REGIONS_DIR)
	if dir == null:
		return
	for sub in dir.get_directories():
		var path := REGIONS_DIR + sub + "/region.tres"
		if ResourceLoader.exists(path):
			var def := load(path) as RegionDefinition
			if def:
				register(def)


## Adds a region (also used by tests for fixture regions).
func register(def: RegionDefinition) -> void:
	if def == null or def.id == &"":
		return
	definitions[def.id] = def


func unregister(id: StringName) -> void:
	definitions.erase(id)


func get_definition(id: StringName) -> RegionDefinition:
	return definitions.get(id)


func current() -> RegionDefinition:
	return definitions.get(current_id)


## The region whose scene is [param scene_path], or null.
func region_for_scene(scene_path: String) -> RegionDefinition:
	for def in definitions.values():
		if (def as RegionDefinition).scene_path == scene_path:
			return def
	return null


## The current region's threat (WP-068: its authored threat with the story's and the kills' changes,
## RegionThreat); 1.0 outside a region.
func threat() -> float:
	var d := current()
	return RegionThreat.value(get_tree(), d.id) if d else 1.0


## [param id]'s threat now (WP-068).
func threat_of(id: StringName) -> float:
	return RegionThreat.value(get_tree(), id)


## WP-068: an infected killed in the current region thins it out (RegionThreat.CULL_PER_KILL).
func note_kill() -> void:
	if current_id != &"":
		kills[current_id] = int(kills.get(current_id, 0)) + 1


func loot_scale() -> float:
	var d := current()
	return d.loot_scale if d else 1.0


## Save key of region-scoped data: "<base>@<region id>" in a region, [param base] outside one.
func scoped_key(base: String) -> String:
	return base + "@" + String(current_id) if current_id != &"" else base


## Moves to region [param id] (arriving at [param connector], or its default). Returns false if unknown.
func travel_to(id: StringName, connector: StringName = &"") -> bool:
	var def := get_definition(id)
	if def == null or def.scene_path == "":
		push_warning("RegionManager: no region '%s'" % id)
		return false
	var c := connector if connector != &"" else def.default_connector
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	carried_hour = float(env.get("time_of_day")) if env else -1.0
	var w := Weather.find(get_tree())
	carried_weather = w.get_save_data() if w else {}
	CogitoSceneManager.transition_to_scene(def.scene_path, String(c))
	return true


# The current region is known as soon as its scene root enters the tree (before its children's _ready),
# so region-scoped providers and modifiers see it while the region builds.
func _on_node_added(node: Node) -> void:
	if node.get_parent() != get_tree().root or node.scene_file_path == "":
		return
	# Only a region's own scene sets it here (the loading screen also moves to the root during a
	# transition); leaving for a non-region scene is picked up by scene_changed.
	var def := region_for_scene(node.scene_file_path)
	if def:
		_set_current(def)
		node.ready.connect(_on_region_built.bind(node), CONNECT_ONE_SHOT)


## The region [param scene] stands: what its streets were joined from can go, and nothing is drawn that is not worth it (KI-078).
func _on_region_built(scene: Node) -> void:
	StreetKit.forget_dyes()
	DrawReach.attach.call_deferred(scene)


func _on_scene_changed(scene: Node) -> void:
	if scene:
		_set_current(region_for_scene(scene.scene_file_path))
		if carried_hour >= 0.0 and region_for_scene(scene.scene_file_path):
			_carry_clock(scene, carried_hour, carried_weather)
		carried_hour = -1.0
		carried_weather = {}


## After the new region's saved state is applied (a few frames on), its clock shows the time the player left
## the last one (plus the journey).
func _carry_clock(scene: Node, hour: float, weather := {}) -> void:
	for i in 3:
		await get_tree().process_frame
	if !is_instance_valid(scene):
		return
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(hour)
	var w := Weather.find(get_tree())
	if w and !weather.is_empty():
		var d : Dictionary = weather.duplicate()
		d["opening"] = bool(d.get("opening", false)) and w.opening   # Taipei's scripted first evening stays Taipei's
		w.apply_save_data(d)


func _set_current(def: RegionDefinition) -> void:
	var id : StringName = def.id if def else &""
	if id == current_id:
		return
	var prev := current_id
	current_id = id
	if id != &"" and !visited.has(id):
		visited.append(id)
	region_changed.emit(id, prev)


#region Save provider
func get_save_key() -> String:
	return SAVE_KEY


func get_save_priority() -> int:
	return -50


func get_save_data() -> Variant:
	var k := {}
	for id in kills:
		k[String(id)] = kills[id]
	return {"visited": visited.map(func(v): return String(v)), "current": String(current_id), "kills": k}


func apply_save_data(data: Variant) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	visited.clear()
	for v in data.get("visited", []):
		visited.append(StringName(v))
	kills.clear()
	var k = data.get("kills", {})
	if k is Dictionary:
		for id in k:
			kills[StringName(id)] = int(k[id])
	if current_id != &"" and !visited.has(current_id):
		visited.append(current_id)


func reset_save_data() -> void:
	visited.clear()
	kills.clear()
	if current_id != &"":
		visited.append(current_id)
#endregion
