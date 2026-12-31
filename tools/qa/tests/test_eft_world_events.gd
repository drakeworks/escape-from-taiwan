extends "res://tools/qa/test_case.gd"
## WP-067 (D-191): world events (WorldEvents, a child of the EFT player).
## - A supply drop: a crate on the walkable ground of one of the region's infected zones, under the open sky, on the
##   map, with water,
##   food, medicine and rounds; opened, it is off the map and the event is done.
## - A distress call's stash expires unopened after a day.
## - A horde: HORDE infected come in at a zone away from Zhen and walk towards another.
## - A crate still waiting is put back when the region loads (the state is in the saved global state).
## - The schedule: every EVERY in-game hours once the fever night is over.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var we := p.get_node_or_null("WorldEvents") as WorldEvents
	var mm := get_node("/root/MissionManager")
	mm.set_flag("a1_fever_done", true)
	var map := p.get_node("WorldMap") as WorldMap

	# A supply drop.
	var id := we.trigger(&"supply_drop")
	var c := we.crates.get(id) as LootContainer
	var at := c.global_position if c else Vector3.INF
	var nav := NavigationServer3D.map_get_closest_point(p.get_viewport().world_3d.navigation_map, at)
	var up := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 1.2, at + Vector3.UP * 80.0, 1)
	up.hit_back_faces = true
	var open_sky := p.get_viewport().world_3d.direct_space_state.intersect_ray(up).is_empty()
	map.open()
	var marked := map.markers().any(func(m): return m.kind == &"event")
	map.close()
	check(id != &"" and c != null and c.is_in_group(WorldEvents.GROUP) and Vector2(nav.x - at.x, nav.z - at.z).length() < 0.6 and absf(nav.y - at.y) < 1.0 and open_sky and marked
		and WorldEvents.waiting(&"taipei").size() == 1 and c.guaranteed_items.has(&"bottled_water") and c.guaranteed_items.has(&"ammo_9mm"),
		"a supply drop: a crate at %s on the walkable ground (the mesh %.2f m away) under the open sky, marked on the map" % [at, nav.distance_to(at)])
	c._finish_search()
	await frames(2)
	var items := c.inventory_data.inventory_slots.filter(func(s): return s != null).size()
	check(items >= 5 and !c.is_in_group(WorldEvents.GROUP) and WorldEvents.waiting(&"taipei").is_empty(),
		"opened: %d stacks inside, off the map, the event done" % items)
	var ui := get_tree().get_first_node_in_group("external_inventory_ui")
	if c.has_method("close"):
		c.close()
	await frames(2)

	# A distress call expires.
	var id2 := we.trigger(&"distress")
	var c2 := we.crates.get(id2) as Node
	var had := c2 != null
	var st := WorldEvents.state()
	st.next = float(st.hours) + 1000.0   # no scheduled event in between
	st.hours = float(st.hours) + WorldEvents.DROP_HOURS + 1.0
	we._expire()
	await frames(2)
	check(id2 != &"" and had and !is_instance_valid(c2) and WorldEvents.waiting(&"taipei").is_empty() and !we.crates.has(id2),
		"a distress call's stash, left unopened, is gone after a day")

	# A horde.
	var pop := PopulationManager.find(get_tree())
	pop.set_process(false)
	var before := pop.managed.size()
	var idh := we.trigger(&"horde")
	await frames(10)
	var horde := pop.managed.filter(func(i): return is_instance_valid(i) and i.has_meta(&"horde"))
	var walking := horde.filter(func(i): return (i as Infected).current_state() == &"Investigate").size()
	var nearest := 1e9
	for i in horde:
		nearest = minf(nearest, (i as Node3D).global_position.distance_to(p.global_position))
	check(idh != &"" and horde.size() >= WorldEvents.HORDE - 2 and walking >= horde.size() - 1 and nearest > WorldEvents.HORDE_FROM - 12.0,
		"a horde: %d infected came in (%d before), %d walking to the far zone; the nearest %.0f m from Zhen" % [horde.size(), before, walking, nearest])

	# Put back on load.
	var id3 := we.trigger(&"supply_drop")
	var c3 := we.crates[id3] as Node3D
	var where := c3.global_position
	c3.queue_free()
	we.crates.clear()
	await frames(2)
	await we._restore()
	var back := we.crates.get(id3) as Node3D
	var saved = CogitoSceneManager.get_global(WorldEvents.KEY)
	check(back != null and back.global_position.distance_to(where) < 0.01 and saved is Dictionary and (saved.events as Array).any(func(e): return e.id == id3),
		"a crate still waiting is put back where it was when the region loads (kept in the saved global state)")

	# The schedule.
	st = WorldEvents.state()
	var n_before : int = int(st.count)
	st.next = float(st.hours)
	we._rng.seed = 3   # a roll under CHANCE
	var roll := RandomNumberGenerator.new()
	roll.seed = 3
	var will := roll.randf() < WorldEvents.CHANCE
	we._process(0.016)
	check(absf(float(st.next) - float(st.hours) - WorldEvents.EVERY) < 0.1 and (int(st.count) > n_before) == will,
		"the schedule: when due, the next roll is %d hours on; this roll %s an event" % [WorldEvents.EVERY, "started" if will else "did not start"])
