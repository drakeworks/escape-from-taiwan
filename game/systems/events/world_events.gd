extends Node
class_name WorldEvents
## WP-067 (D-191): world events. A child "WorldEvents" of the EFT player, in story mode once the fever night is over
## (a1_fever_done). It counts in-game hours while the world runs (GameTime); every [constant EVERY] hours it may roll
## an event for the region Zhen is in ([constant CHANCE]):
## - **supply_drop:** a helicopter drops a crate in one of the region's infected zones, under the open sky (on its walkable ground):
##   water, food, medicine and rounds. It stays a day ([constant DROP_HOURS]) unless opened; the map marks it.
## - **distress:** a call on the emergency frequency from someone who did not make it: their stash (medicine, a
##   weapon's rounds, a battery) waits where they hid, a day.
## - **horde:** a horde ([constant HORDE] infected) comes into the region at a zone at least [constant HORDE_FROM] m from
##   Zhen and walks to the zone farthest from there.
## Crates and their state are kept in the global state "world_events" (saved with the game): a crate still waiting is
## put back when its region loads; one opened is gone (whatever was left, others took). Tests call [method trigger].

const KEY := "world_events"
const EVERY := 8.0
const CHANCE := 0.6
const DROP_HOURS := 24.0
const HORDE := 8
const HORDE_FROM := 40.0       # a horde comes in at a zone at least this far from Zhen
const GROUP := &"world_event"
const KINDS := [&"supply_drop", &"distress", &"horde"]
const CRATE_ITEMS := {
	&"supply_drop": [&"bottled_water", &"bottled_water", &"canned_food", &"canned_food", &"bandage", &"painkillers", &"ammo_9mm"],
	&"distress": [&"bandage", &"first_aid_kit", &"ammo_12gauge", &"batteries", &"instant_noodles"],
}
const CRATE_NAMES := {&"supply_drop": "Supply crate", &"distress": "A survivor's stash"}

var crates := {}               # event id -> the crate node in this region
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_restore.call_deferred()


func _process(delta: float) -> void:
	if !GameMode.is_story() or !GameTime.running(get_tree()):
		return
	var st := state()
	st.hours = float(st.hours) + delta * GameTime.hours_per_second(get_tree())
	if float(st.hours) >= float(st.next):
		st.next = float(st.hours) + EVERY
		var mm := get_node_or_null(^"/root/MissionManager")
		if mm and bool(mm.get_flag("a1_fever_done", false)) and _rng.randf() < CHANCE:
			trigger(KINDS[_rng.randi() % KINDS.size()])
	_expire()


## The saved state: {hours, next, events: [{id, kind, region, at: [x, y, z], until, opened}]}.
static func state() -> Dictionary:
	var st = CogitoSceneManager.get_global(KEY)
	if !(st is Dictionary):
		st = {"hours": 0.0, "next": EVERY, "events": [], "count": 0}
		CogitoSceneManager.set_global(KEY, st)
	return st


## Starts an event of [param kind] in this region now; returns its id (&"" if it could not happen here).
func trigger(kind: StringName) -> StringName:
	var region := RegionManager.current()
	var pop := PopulationManager.find(get_tree())
	if region == null or pop == null or pop.zones.is_empty():
		return &""
	var st := state()
	st.count = int(st.get("count", 0)) + 1
	var id := StringName("%s_%d" % [kind, int(st.count)])
	if kind == &"horde":
		return id if _horde(pop) else &""
	var at := Vector3.INF
	var order := pop.zones.duplicate()
	for i in range(order.size() - 1, 0, -1):   # every zone, in a random order, until one has a fitting spot
		var j := _rng.randi() % (i + 1)
		var t = order[i]
		order[i] = order[j]
		order[j] = t
	for z in order:   # the street for a drop, anywhere for a stash
		at = spot(z, kind == &"supply_drop")
		if at != Vector3.INF:
			break
	if at == Vector3.INF:
		return &""
	var e := {"id": id, "kind": kind, "region": region.id, "at": [at.x, at.y, at.z], "until": float(st.hours) + DROP_HOURS, "opened": false}
	(st.events as Array).append(e)
	crates[id] = _crate(e)
	if kind == &"supply_drop":
		var drops : Dictionary = st.get("last_drop", {})   # WP-120: a clerk gets a share of a drop nearby
		drops[String(region.id)] = float(st.hours)
		st["last_drop"] = drops
		StoryKit.hint(get_tree(), "Rotors overhead: a helicopter drops a crate %s and turns back. Others will have heard it. (M: the map)" % _where(at))
	else:
		StoryKit.hint(get_tree(), "On FM 91.3, a voice under the static: \"…we hid what we had… if anyone hears this, take it, we can't…\" The signal comes from %s. Then nothing." % _where(at))
	return id


## A point of [param z] on its walkable mesh, on the ground itself (the mesh floats a little above it), outside the
## safe zones and clear of walls and cars; with [param open_sky], nothing overhead (a helicopter's drop). INF if
## ten tries find none.
func spot(z: InfectedSpawnZone, open_sky := false) -> Vector3:
	var space := get_viewport().world_3d.direct_space_state
	var nav := get_viewport().world_3d.navigation_map
	for i in 10:
		var at := NavigationServer3D.map_get_closest_point(nav, z.random_point(_rng))
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 1.0, at + Vector3.DOWN * 2.0, 1))
		if !hit.is_empty():
			at = hit.position
		var q := PhysicsShapeQueryParameters3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.0, 0.8, 1.0)
		q.shape = box
		q.transform = Transform3D(Basis(), at + Vector3.UP * 0.55)
		q.collision_mask = 1
		if SafeZone.is_safe(get_tree(), at) or !space.intersect_shape(q, 1).is_empty():
			continue
		if open_sky:
			var up := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 1.2, at + Vector3.UP * 80.0, 1)
			up.hit_back_faces = true
			if !space.intersect_ray(up).is_empty():
				continue
		return at
	return Vector3.INF


## Where [param at] is from Zhen: "about 120 m to the north-east" (-Z is north).
func _where(at: Vector3) -> String:
	var p := get_parent() as Node3D
	if p == null:
		return "here"
	var d := at - p.global_position
	var dist := Vector2(d.x, d.z).length()
	if dist < 25.0:
		return "here, close by"
	var names := ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"]
	var ang := fposmod(atan2(d.x, -d.z), TAU)
	return "about %d m to the %s" % [roundi(dist / 10.0) * 10, names[int(round(ang / (TAU / 8.0))) % 8]]


func _heading(a: Node3D, b: Node3D) -> String:
	var d := b.global_position - a.global_position
	var names := ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"]
	return names[int(round(fposmod(atan2(d.x, -d.z), TAU) / (TAU / 8.0))) % 8]


func _horde(pop: PopulationManager) -> bool:
	var zs := pop.zones.duplicate()
	if zs.size() < 2:
		return false
	var me := get_parent() as Node3D
	# Far enough that it is heard before it is seen, and near enough to be there at all: whoever is beyond the population's own limit is put away again within the second
	# (a horde from the far end of Taipei was announced and never came: WP-233).
	var off := func(z: Node3D) -> float: return z.global_position.distance_to(me.global_position) if me else HORDE_FROM + 1.0
	var far := zs.filter(func(z): return off.call(z) > HORDE_FROM and off.call(z) < pop.despawn_distance - 15.0)
	if far.is_empty():
		return false
	var a : InfectedSpawnZone = far[_rng.randi() % far.size()]
	var b : InfectedSpawnZone = a
	for z in zs:   # the zone farthest from the start
		if (z as Node3D).global_position.distance_to(a.global_position) > b.global_position.distance_to(a.global_position):
			b = z
	var goal := b.random_point(_rng)
	var n := 0
	for i in HORDE:
		var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(get_viewport().world_3d.navigation_map, a.random_point(_rng)), a.zone_id)
		if inf:
			inf.set_meta(&"horde", true)
			inf._go.call_deferred(&"Investigate", {"point": goal})
			n += 1
	if n > 0:
		var region := RegionManager.current()
		if region:   # WP-120: the stores' clerks shut up shop after a horde
			var hordes : Dictionary = state().get("last_horde", {})
			hordes[String(region.id)] = float(state().hours)
			state()["last_horde"] = hordes
		StoryKit.hint(get_tree(), "A low groaning, many voices: a horde is coming through, %s, heading %s." % [_where(a.global_position), _heading(a, b)])
	return n > 0


func _crate(e: Dictionary) -> LootContainer:
	var scene := get_tree().current_scene
	var b := StaticBody3D.new()
	b.set_script(load("res://game/systems/loot/loot_container.gd"))
	b.name = "WorldEvent_" + String(e.id)
	b.set("container_id", "event/" + String(e.id))
	b.set("slots", 8)
	b.set("search_time", 1.5)
	b.set("inventory_name", CRATE_NAMES.get(e.kind, "Crate"))
	var items : Array[StringName] = []
	for it in CRATE_ITEMS.get(e.kind, []):
		items.append(it)
	b.set("guaranteed_items", items)
	var size := Vector3(0.9, 0.6, 0.6) if e.kind == &"supply_drop" else Vector3(0.6, 0.45, 0.4)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position.y = size.y * 0.5
	b.add_child(cs)
	b.add_child(StreetKit.single("supply_box" if e.kind == &"supply_drop" else "stash_box", Color.WHITE, 0.3))
	b.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	b.add_child(ap)
	b.add_to_group(GROUP)
	b.set_meta(&"event_label", CRATE_NAMES.get(e.kind, "Crate"))
	scene.add_child(b)
	b.global_position = Vector3(e.at[0], e.at[1], e.at[2])
	var lc := b as LootContainer
	lc.search_finished.connect(func(_c): opened(e.id))
	return lc


## The crate of [param id] was searched: it is gone after this (on a load, or when Zhen leaves the region).
func opened(id: StringName) -> void:
	for e in state().events:
		if e.id == id:
			e.opened = true
	var c : Node = crates.get(id)
	if c and is_instance_valid(c):
		c.remove_from_group(GROUP)   # off the map


## Puts back this region's crates still waiting (a load, an arrival).
func _restore() -> void:
	for i in 3:
		await get_tree().process_frame
	var region := RegionManager.current()
	if region == null or get_tree().current_scene == null:
		return
	for e in state().events:
		if e.region == region.id and !bool(e.opened) and float(e.until) > float(state().hours) and !crates.has(e.id):
			crates[e.id] = _crate(e)


## Removes crates whose day is over (unopened ones go; others took them).
func _expire() -> void:
	var st := state()
	var keep := []
	for e in st.events:
		if float(e.until) <= float(st.hours) or (bool(e.opened) and !crates.has(e.id)):
			var c : Node = crates.get(e.id)
			if c and is_instance_valid(c) and !bool(e.opened):
				c.queue_free()
			crates.erase(e.id)
		else:
			keep.append(e)
	st.events = keep


## Events still waiting in [param region] (tests, the map).
static func waiting(region: StringName) -> Array:
	return state().events.filter(func(e): return e.region == region and !bool(e.opened))
