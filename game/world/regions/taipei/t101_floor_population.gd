class_name T101FloorPopulation
extends Node
## Infected on streamed Taipei 101 floors (WP-048, story mode). When the floor streamer adds a floor that
## hosts infected (the lobby and office storeys; WP-125: every mall and parking level), this gives it a
## navmesh (T101FloorNav) and spawn zones,
## and enables the zones in the region's PopulationManager once the navmesh is baked (infected stored when
## the floor last unloaded come back by count). When the floor unloads its zones are removed: living
## infected are stored, not killed. AI do not ride lifts; on typical storeys the fire stairs are locked
## doors, so infected stay on their floor.

signal floor_ready(key: String)

## Zones: two per office storey (east and west arms), one in the lobby; never refilled once cleared.
const OFFICE_ZONES := 2
const OFFICE_MAX := 2
const LOBBY_MAX := 2
## WP-125: two zones per mall level sharing one cap across every mall level (KI-035: the atrium shows
## them all at once), two per parking level.
const MALL_GROUP := &"t101_mall"
const MALL_CAP := 4
const MALL_MAX := 2
const PARKING_MAX := 2

var streamer : T101FloorStreamer
var population : PopulationManager
## key -> {"nav": T101FloorNav, "zones": Array[InfectedSpawnZone]}
var floors := {}


func _ready() -> void:
	streamer = get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	population = PopulationManager.find(get_tree())
	if streamer == null:
		return
	if population:
		population.group_caps[MALL_GROUP] = MALL_CAP
	streamer.floor_loaded.connect(_on_floor_loaded)
	streamer.floor_unloaded.connect(_on_floor_unloaded)
	for k in streamer.loaded:
		_on_floor_loaded(k)


static func hosts_infected(key: String) -> bool:
	if key.begins_with("P:") or key.begins_with("K:"):
		return true   # every mall and parking level (WP-125)
	if !key.begins_with("T:"):
		return false
	var f := int(key.get_slice(":", 1))
	var z := T101Spec.zone_of(f)
	return f == 1 or z in [T101Spec.ZONE_OFFICE_LOW, T101Spec.ZONE_OFFICE_MID, T101Spec.ZONE_OFFICE_HIGH]


## Every playable storey that gets a navmesh in story mode (WP-141: their meshes are baked ahead).
static func nav_keys() -> Array:
	var out := []
	for f in T101Spec.PLAYABLE_FLOORS:
		for prefix in (["K"] if f <= -2 else (["P", "T"] if f <= 5 else ["T"])):
			var k := "%s:%d" % [prefix, f]
			if hosts_infected(k) or k in NAV_ONLY:
				out.append(k)
	return out


func is_ready(key: String) -> bool:
	return floors.has(key) and (floors[key].nav as T101FloorNav).is_baked


func zones_of(key: String) -> Array:
	return floors[key].zones if floors.has(key) else []


## Storeys that get a navmesh without infected (WP-050: mission props and keycard desks are placed on it).
const NAV_ONLY := ["T:35", "T:89"]


func _on_floor_loaded(key: String) -> void:
	if floors.has(key) or !(hosts_infected(key) or key in NAV_ONLY) or !streamer.loaded.has(key):
		return
	var root : Node3D = streamer.loaded[key]
	var f := int(key.get_slice(":", 1))
	var y := T101Spec.elevation(f) + 1.5
	var area := Rect2(-45.0, -45.0, 90.0, 90.0)
	var specs := []   # [suffix, centre, size, max, group]
	match key.get_slice(":", 0):
		"P":
			area = T101Mall.P
			var at := T101Mall.ATRIUM
			specs = [["north", Vector3(at.get_center().x - 25.0, y, at.position.y - 5.0), Vector3(40.0, 3.0, 5.0), MALL_MAX, MALL_GROUP],
				["south", Vector3(at.get_center().x + 25.0, y, at.end.y + 5.0), Vector3(40.0, 3.0, 5.0), MALL_MAX, MALL_GROUP]]
		"K":
			area = T101Parking.AREA
			specs = [["west", Vector3(-110.0, y, -20.0), Vector3(30.0, 3.0, 20.0), PARKING_MAX, &""],
				["east", Vector3(-50.0, y, -20.0), Vector3(30.0, 3.0, 20.0), PARKING_MAX, &""]]
		_:
			var C := T101Spec.CORE_HALF
			var hw := T101Spec.floor_half_width(f) - T101TowerFloor.FACADE_INSET
			var arm := (C + hw) * 0.5
			var depth := maxf(hw - C - 2.0, 2.0)
			if f == 1:
				specs = [["lobby", Vector3(arm, y, 0.0), Vector3(depth, 3.0, C * 2.0), LOBBY_MAX, &""]]
			else:
				specs = [["east", Vector3(arm, y, 0.0), Vector3(depth, 3.0, C * 2.0), OFFICE_MAX, &""], ["west", Vector3(-arm, y, 0.0), Vector3(depth, 3.0, C * 2.0), OFFICE_MAX, &""]]
	if !hosts_infected(key):
		specs = []
	var nav := T101FloorNav.attach(root, f, area, key)
	var prefix : String = {"P": "mall_", "K": "park_"}.get(key.get_slice(":", 0), "")
	var zones : Array[InfectedSpawnZone] = []
	for sp in specs:
		var z := InfectedSpawnZone.new()
		z.zone_id = StringName("t101_%s%s_%s" % [prefix, T101Spec.floor_label(f), sp[0]])
		z.name = "Zone_" + String(sp[0])
		z.position = sp[1]
		z.size = sp[2]
		z.max_count = sp[3]
		z.group = sp[4]
		z.respawn = InfectedSpawnZone.Respawn.NEVER
		z.enabled = false
		z.store_on_despawn = true
		root.add_child(z)
		zones.append(z)
	floors[key] = {"nav": nav, "zones": zones}
	nav.baked.connect(func(_n): _on_nav_baked(key))


## Links between levels (WP-125): both ways along every mall escalator, and down each parking ramp. A link
## end on a level that is not loaded simply has no navmesh under it.
## WP-240: only on the player's level and the ones next to it: each link costs a search of the whole map whenever anything on it changes (NearLinks).
func _process(_delta: float) -> void:
	if floors.is_empty() or Engine.get_process_frames() % 12 != 0:
		return
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	if p == null:
		return
	var pf := _level(T101Spec.floor_at_height(p.global_position.y + 0.3))
	for key : String in floors:
		var on := absi(_level(int(key.get_slice(":", 1))) - pf) <= 1
		var f : Dictionary = floors[key]
		if on and !f.has("links") and is_ready(key):
			f.links = []
			_add_links(key, streamer.loaded[key])
		elif !on and f.has("links"):
			for l in f.links:
				if is_instance_valid(l):
					l.queue_free()
			f.erase("links")


## Levels counted without a gap (there is no floor 0).
static func _level(f: int) -> int:
	return f if f < 0 else f - 1


func _add_links(key: String, root: Node3D) -> void:
	var f := int(key.get_slice(":", 1))
	match key.get_slice(":", 0):
		"P":
			for e in root.find_children("Escalator_*", "T101Escalator", true, false):
				var esc := e as T101Escalator
				var top := esc.bottom + esc.dir * (esc.rise / tan(T101Escalator.ANGLE)) + Vector3(0, esc.rise, 0)
				_link(key, root, esc.bottom - esc.dir * (T101Escalator.FLAT + 0.6), top + esc.dir * (T101Escalator.FLAT + 0.6), "EscalatorLink_" + esc.name)
			if f == 1:
				# Mall 1F to the tower lobby through the east link corridor (WP-141: the floor meshes have no
				# edge connections any more, so the two levels are joined here).
				var ey := T101Spec.elevation(1)
				var ez := T101Mall.EAST_LINK.get_center().y
				_link(key, root, Vector3(T101Mall.EAST_LINK.end.x - 2.5, ey, ez), Vector3(T101Mall.EAST_LINK.end.x + 2.0, ey, ez), "LobbyLink")
		"K":
			if f > T101Parking.lowest_level():
				var lane := T101Parking.down_lane(f)
				var cx := lane.get_center().x
				_link(key, root, Vector3(cx, T101Spec.elevation(f), lane.position.y - 1.5), Vector3(cx, T101Spec.elevation(f - 1), lane.end.y + 1.5), "RampLink")


func _link(key: String, root: Node3D, a: Vector3, b: Vector3, link_name: String) -> void:
	var l := NavigationLink3D.new()
	l.name = link_name
	l.bidirectional = true
	l.start_position = a
	l.end_position = b
	root.add_child(l)
	floors[key].links.append(l)


func _on_nav_baked(key: String) -> void:
	if !floors.has(key):
		return
	for z in floors[key].zones:
		(z as InfectedSpawnZone).enabled = true
		if population:
			population.register_zone(z)
			population.restore(z)
	floor_ready.emit(key)


func _on_floor_unloaded(key: String) -> void:
	if !floors.has(key):
		return
	for z in floors[key].zones:
		if population and is_instance_valid(z):
			population.unregister_zone(z)
	floors.erase(key)
