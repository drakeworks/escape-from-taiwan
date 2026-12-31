class_name T101FloorLoot
extends Node
## Loot and mission props on streamed Taipei 101 floors (WP-050, story mode, D-080).
## When a floor's navmesh is ready (T101FloorPopulation.floor_ready) this places its containers at
## navmesh points chosen from the floor key (deterministic: the same spots every time), plus the fixed
## props: the lobby security desk (Sky Lobby keycard) and the note that starts "Radio on 89F", the 35F
## concierge desk (Observatory keycard), the 2F mall pharmacy cabinet and the 89F radio; and a fuel can
## for the building generator in the first car boot on B2.
##
## Persistence: containers on streamed floors are not in the scene state (their nodes come and go). When
## a floor unloads, each container's state (searched, contents) is kept here by container id and put back
## when the floor loads again; the provider "t101_loot" saves it with the game.

const SAVE_KEY := "t101_loot"
const NOTE_TARGET := &"t101_note"
const RADIO_TARGET := &"t101_radio"
const LIST_TARGET := &"t101_list"
const EVIDENCE_TARGET := &"a1_evidence_1"
## The building generator's parking level (T101Access.GENERATOR_FLOOR, B2): one car boot there always
## holds a fuel can (WP-126).
const GENERATOR_KEY := "K:-2"

var floor_population : T101FloorPopulation
var streamer : T101FloorStreamer
## container id -> saved state (LootContainer.save() without node path and transform).
var states := {}
## key -> Array of LootContainer on that loaded floor.
var placed := {}


func _ready() -> void:
	add_to_group(&"t101_floor_loot")
	streamer = get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	floor_population = get_parent().get("floor_population") as T101FloorPopulation
	if floor_population:
		floor_population.floor_ready.connect(_on_floor_ready)
		for k in floor_population.floors:
			if floor_population.is_ready(k):
				_on_floor_ready(k)
	if streamer:
		streamer.floor_unloaded.connect(_on_floor_unloaded)
	CogitoSceneManager.register_save_provider(self)


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)


static func find(tree: SceneTree) -> T101FloorLoot:
	return tree.get_first_node_in_group(&"t101_floor_loot") as T101FloorLoot


func containers_of(key: String) -> Array:
	return placed.get(key, [])


## [prefab, table, label, count] of random containers per level kind.
static func plan_for(key: String) -> Array:
	match key.get_slice(":", 0):
		"P":
			return ["shelf", "t101_mall_shop", "Shop shelf", 2]
		"K":
			return ["car_boot", "car_boot", "Car boot", 2]
	return ["drawer_unit", "t101_office", "Office desk", 2]


func _on_floor_ready(key: String) -> void:
	if placed.has(key) or !streamer or !streamer.loaded.has(key):
		return
	var root : Node3D = streamer.loaded[key]
	var map := root.get_world_3d().navigation_map
	var f := int(key.get_slice(":", 1))
	var y := T101Spec.elevation(f)
	var list := []
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var plan := plan_for(key)
	var zones : Array = floor_population.zones_of(key)
	for i in int(plan[3]):
		if zones.is_empty():
			break
		var z := zones[i % zones.size()] as InfectedSpawnZone
		var rp := z.random_point(rng)
		var spot := _snap(map, Vector3(rp.x, y, rp.z))
		var g := [&"fuel_can"] if key == GENERATOR_KEY and i == 0 else []   # the generator's fuel, in a car boot on its level (WP-126)
		list.append(_container(root, key, i, plan[0], spot, load("res://game/items/loot_tables/%s.tres" % plan[1]), plan[2], g))
	# Fixed props.
	match key:
		"T:1":
			list.append(_container(root, key, 10, "drawer_unit", _snap(map, Vector3(22.0, y, 9.0)), load("res://game/items/loot_tables/office_desk.tres"),
				"Security desk", [&"keycard_skylobby"]))
			_prop(root, "RadioNote", _snap(map, Vector3(22.0, y, 6.5)) + Vector3(0, 0.9, 0), "Read the note", NOTE_TARGET, _read_note, "note_sheet", Vector3(0.3, 0.02, 0.22))
		"T:35":
			list.append(_container(root, key, 10, "drawer_unit", _snap(map, Vector3(16.0, y, 4.0)), load("res://game/items/loot_tables/office_desk.tres"),
				"Concierge desk", [&"keycard_observatory"]))
			_prop(root, "WaitingList", Vector3(T101Spec.CORE_HALF + 7.0, y + 1.45, 1.6), "Read the list", LIST_TARGET, _read_list, "note_sheet", Vector3(0.3, 0.02, 0.22))
		"P:2":
			var at := T101Mall.ATRIUM
			list.append(_container(root, key, 10, "cabinet", _snap(map, Vector3(at.position.x + 30.0, y, at.position.y - 6.0)), load("res://game/items/loot_tables/pharmacy_shelf.tres"),
				"Pharmacy cabinet", [&"first_aid_kit", &"first_aid_kit", &"antiviral_injector"]))
		"T:33":   # WP-071: Penglai's offices: Dr. Lin's doses in the cold room, and the first evidence
			var cold := _container(root, key, 10, "fridge", T101Penglai.COLD_FRIDGE + Vector3(0, y, 0), load("res://game/items/loot_tables/pharmacy_shelf.tres"),
				"Penglai cold room", [&"suppressant", &"suppressant", &"suppressant", &"suppressant"], Vector3.BACK)
			cold.search_finished.connect(_on_cold_room_searched)
			if cold.searched:
				_story_flag("a1_doses")
			list.append(cold)
			_prop(root, "PaymentRecord", T101Penglai.RECORDS + Vector3(0, y + 0.25, 0), "Read the payment records", EVIDENCE_TARGET, _read_evidence, "binder_pay", Vector3(0.32, 0.06, 0.42))
		"T:89":
			_prop(root, "EmergencyRadio", Vector3(12.1, y + 1.15, 12.3), "Use the emergency radio", RADIO_TARGET, _use_radio, "radio_field", Vector3(0.5, 0.3, 0.35))
	placed[key] = list


## The navmesh point nearest [param p] in plan, at the height of [param p] (the slab: the navmesh floats up
## to 0.5 m above it).
static func _snap(map: RID, p: Vector3) -> Vector3:
	var c := NavigationServer3D.map_get_closest_point(map, p)
	return Vector3(c.x, p.y, c.z)


func _container(root: Node3D, key: String, n: int, prefab: String, at: Vector3, table: LootTable, label: String, guaranteed: Array, facing := Vector3.ZERO) -> LootContainer:
	var id := "t101/%s/%d" % [key, n]
	var g : Array[StringName] = []
	for x in guaranteed:
		g.append(x)
	if facing == Vector3.ZERO:
		facing = Vector3(at.x, 0, at.z).normalized() if Vector2(at.x, at.z).length() > 0.1 else Vector3.BACK
	var c := InteriorKit.container(root, prefab, at, facing, id, table, label, g)
	c.remove_from_group("save_object_state")   # kept here instead (floors come and go)
	c.remove_from_group("Persist")
	if states.has(id):
		for k in states[id]:
			c.set(k, states[id][k])
		c.set_state()
	return c


func _prop(root: Node3D, prop_name: String, at: Vector3, text: String, target: StringName, action: Callable, look: String, size: Vector3) -> void:
	_settle.call_deferred(StoryKit.prop(root, prop_name, root.global_transform * at, text, target, action, look, size, 0.3), size.y)


## Drops a prop onto what is under it (a desk, the floor): the fixed heights assumed furniture that is not always
## there (the radio note hung 0.74 m above T:1's floor, the emergency radio 0.35 m above T:89's; WP-193).
func _settle(b: StaticBody3D, h: float) -> void:
	if !is_instance_valid(b) or !b.is_inside_tree():
		return
	await b.get_tree().physics_frame
	await b.get_tree().physics_frame
	if !is_instance_valid(b) or !b.is_inside_tree():
		return
	var q := PhysicsRayQueryParameters3D.create(b.global_position, b.global_position - Vector3(0, 3.0, 0))
	q.exclude = [b.get_rid()]
	var hit := b.get_world_3d().direct_space_state.intersect_ray(q)
	if !hit.is_empty():
		b.global_position.y = hit.position.y + h * 0.5


func _read_note(pic) -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	var msg := "A note in a guard's hand: \"Old Kao. If it's you who finds this: the radio is on 89, the generator is in B2. Don't stand about in the lobby, you make it look untidy. I'm still on duty. Lu.\""
	if mm:
		mm.set_flag("t101_note_read", true)   # WP-071: the Act 1 director listens for it
	if mm and mm.status(&"t101_radio") == mm.Status.AVAILABLE:
		mm.start(&"t101_radio")
		var acc := T101Access.find(get_tree())
		if acc and acc.power:
			mm.report(&"interacted", &"t101_generator")
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, msg)


## WP-232: on the sky lobby's desk: those who waited up there, and who came for them.
func _read_list(pic) -> void:
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, "Fourteen names on the desk's own paper, each with a room to sleep in: \"by the red picture\", \"behind the coffee\". Two are crossed out at a time. At the bottom, in a guard's hand: \"All down by the stairs. Mrs. Chiu, mind the step. Lu.\"")


func _on_cold_room_searched(_c) -> void:
	_story_flag("a1_doses")


func _story_flag(f: String) -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.set_flag(f, true)


## WP-071: the payment record on 33F (Act 1's first evidence); the Act 1 director plays the scene.
func _read_evidence(pic) -> void:
	var d := get_tree().get_first_node_in_group(&"act1_director")
	if d and d.has_method("on_evidence"):
		d.on_evidence()
	elif pic and pic.has_method("send_hint"):
		pic.send_hint(null, "A payment record: ten million to a family in Nangang, \"for their understanding\". Fourteen months ago.")


func _use_radio(pic) -> void:
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, "You key the emergency channel and call for anyone listening.")


func _capture(key: String) -> void:
	for c in placed.get(key, []):
		if is_instance_valid(c):
			var d : Dictionary = c.save()
			for k in ["node_path", "pos_x", "pos_y", "pos_z", "rot_x", "rot_y", "rot_z"]:
				d.erase(k)
			states[c.container_id] = d


func _on_floor_unloaded(key: String) -> void:
	_capture(key)
	placed.erase(key)


func get_save_key() -> String:
	return SAVE_KEY


func get_save_priority() -> int:
	return 0


func get_save_data() -> Variant:
	for k in placed.keys():
		_capture(k)
	return {"containers": states.duplicate(true)}


func apply_save_data(data: Variant) -> void:
	if !(data is Dictionary):
		return
	states = (data.get("containers", {}) as Dictionary).duplicate(true)
	for k in placed:
		for c in placed[k]:
			if is_instance_valid(c) and states.has(c.container_id):
				for p in states[c.container_id]:
					c.set(p, states[c.container_id][p])
				c.set_state()
