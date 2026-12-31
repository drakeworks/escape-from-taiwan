extends Node
## 20-minute soak run of the MVP (WP-043, release criterion 12): story mode in Xinyi South with the
## population spawning, the Supply Run active and survival on; every 8 s the player is moved along the
## district route and does something (bat swings, pistol shots, searches, a bandage, doors, console
## spawns / kill_all); every 5 minutes a save and load. God mode keeps the run going.
## M2 mode (WP-126, second argument "m2"): all four powers unlocked, and the steps also cast powers, drive
## the car and visit Taipei 101 floors (streaming in and out, floor infected and loot).
## Regions mode (WP-097 stage 3b, D-173; second argument "regions"): every 4 steps the player travels on to the next
## region of a road tour (Taipei, New Taipei, Tamsui, back, Keelung, back, Songshan, back) the way a road exit
## sends him (RegionManager.travel_to with the exit's arrival), and steps around each region's arrivals, exits
## and departure posts; the 5-minute save and load can come in any region.
## Driver node; soak_runner.tscn adds it to the root so it survives scene changes.
## godot --headless --path . res://tools/qa/soak/soak_runner.tscn -- [minutes] [m2|regions]
## Count errors afterwards: grep -c "SCRIPT ERROR" on the output.
## WP-190 (D-258): every frame's wall time is recorded with what the soak was doing ("label"); the end prints the
## slowest 1% and the ten slowest frames of play (a teleport, an action, a floor streaming in), and those of loading
## (travel, save and load) apart: "HITCH ..." lines. Headless timings are CPU only and drift (D-244).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_soak"
const ROUTE := [
	Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.2, 120.0), Vector3(-41.0, 1.2, 110.0), Vector3(-50.0, 1.2, 110.0),
	Vector3(-40.0, 1.2, 100.0), Vector3(-60.0, 1.2, 97.5), Vector3(-80.5, 1.2, 130.0), Vector3(-84.0, 1.2, 105.0),
	Vector3(-70.0, 1.2, 150.0), Vector3(-25.0, 1.2, 120.0), Vector3(-36.0, 1.2, 160.0),
]

var minutes := 20.0
var m2 := false
var regions := false
## WP-097 stage 3b: the road tour (region, arrival connector), from Taipei and back.
const TOUR := [[&"new_taipei", &"FuheBridgeEnd"], [&"tamsui", &"TamsuiStation"], [&"new_taipei", &"ZhulinRoadNorth"], [&"taipei", &"WestXinyiRd"],
	[&"keelung", &"FreewayWest"], [&"taipei", &"EastFreeway"], [&"songshan", &"DunhuaNorth"], [&"taipei", &"KeelungRdNorth"]]
var _spots : Array = []
var stats := {"steps": 0, "saves": 0, "loads": 0, "swings": 0, "shots": 0, "searches": 0, "spawned": 0, "max_alive": 0}
## Taipei 101 floors the M2 soak visits: [floor, x, z] (south arm, out of the spawn zones' view).
const TOWER := [[1, 0.0, 24.0], [2, 0.0, 24.0], [20, 0.0, 24.0], [35, 0.0, 24.0], [60, 0.0, 24.0], [89, 0.0, 18.0], [-2, -132.0, -70.0]]


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0 and args[0].is_valid_float():
		minutes = args[0].to_float()
	m2 = args.size() > 1 and args[1] == "m2"
	regions = args.size() > 1 and args[1] == "regions"
	if regions:
		stats.merge({"travels": 0, "visited": {}, "region_mismatch": 0})
	if m2:
		stats.merge({"casts": 0, "drives": 0, "floors": 0, "max_floors_loaded": 0})
	_run.call_deferred()


var label := "start"
var _last_us := 0
var _frames : Array = []   # [ms, label, physics ms, process ms, nodes added]
var _last_nodes := 0


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	if _last_us > 0:
		_frames.append([(now - _last_us) / 1000.0, label, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, nodes - _last_nodes])
	_last_us = now
	_last_nodes = nodes


func _hitch_report() -> void:
	for loading in [false, true]:
		var fr := _frames.filter(func(f): return (String(f[1]).begins_with("travel") or String(f[1]).begins_with("save")) == loading)
		if fr.is_empty():
			continue
		var ms := fr.map(func(f): return f[0])
		ms.sort()
		fr.sort_custom(func(a, b): return a[0] > b[0])
		print("HITCH %s: %d frames, median %.1f ms, p99 %.1f ms, max %.1f ms" % ["loading" if loading else "play", ms.size(),
			ms[ms.size() / 2], ms[int(ms.size() * 0.99)], ms[-1]])
		for f in fr.slice(0, 10):
			print("HITCH   %7.1f ms  %s  (physics %.1f ms, process %.1f ms, %+d nodes)" % [f[0], f[1], f[2], f[3], f[4]])


func _p() -> EFTPlayer:
	return get_tree().get_first_node_in_group(&"Player") as EFTPlayer


func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func _run() -> void:
	var dt := get_node("/root/DevTools")
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await _wait(8.0)
	_setup()
	var t0 := Time.get_ticks_msec()
	var next_save := 5.0 * 60.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 43
	while (Time.get_ticks_msec() - t0) / 1000.0 < minutes * 60.0:
		var p := _p()
		if p == null:
			await _wait(1.0)
			continue
		var pd := p.get_node_or_null("PlayerDeath") as PlayerDeath
		if pd and pd.is_dead:
			pd.return_to_safehouse()
		if regions and stats.steps > 0 and stats.steps % 4 == 0:
			label = "travel"
			await _travel()
			p = _p()
			if p == null:
				continue
		var pos : Vector3 = ROUTE[stats.steps % ROUTE.size()]
		if regions and get_tree().current_scene and get_tree().current_scene.scene_file_path != REGION:
			pos = _region_spot(stats.steps)
		p.set_physics_process(true)   # after a tower visit
		p.velocity = Vector3.ZERO
		p.global_position = pos
		stats.steps += 1
		var kind := rng.randi() % (9 if m2 else 6)
		var region_name := get_tree().current_scene.scene_file_path.get_file().get_basename() if get_tree().current_scene else "?"
		label = "%s step %d %s" % [region_name, stats.steps, ["swing", "shot", "search", "bandage", "spawn", "kill_all", "power", "drive", "tower floor"][kind]]
		match kind:
			0:
				var m := p.get_node("Neck/Head/Wieldables/Melee") as MeleeWieldable
				if p.player_interaction_component.equipped_wieldable_node != m:
					p.equipment.use_quick(0)
					await _wait(1.2)
				if m.def and p.player_interaction_component.equipped_wieldable_node == m:
					m.start_swing(rng.randf() < 0.3)
					stats.swings += 1
			1:
				var r := p.get_node("Neck/Head/Wieldables/Ranged") as RangedWieldable
				if p.player_interaction_component.equipped_wieldable_node != r:
					p.equipment.use_quick(1)
					await _wait(1.2)
				if r.def and p.player_interaction_component.equipped_wieldable_node == r:
					if !r.fire():
						r.start_reload()
					stats.shots += 1
			2:
				var near : LootContainer = null
				for c in get_tree().get_nodes_in_group(&"loot_container"):
					if near == null or c.global_position.distance_to(p.global_position) < near.global_position.distance_to(p.global_position):
						near = c
				if near and !near.searched and near.global_position.distance_to(p.global_position) < 15.0:
					p.global_position = near.global_position + near.global_transform.basis.z * 1.0 + Vector3(0, 0.9, 0)
					near.interact(p.player_interaction_component)
					stats.searches += 1
			3:
				dt.run("give bandage 1")
				for i in p.inventory_data.inventory_slots.size():
					var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
					if s and EFTItemData.of(s.inventory_item).id == &"bandage":
						p.inventory_data.use_slot_data(i)
						break
			4:
				var out : String = dt.run("spawn infected 2")
				stats.spawned += 2 if out.begins_with("spawned 2") else 0
			5:
				if rng.randf() < 0.3:
					dt.run("kill_all")
			6:
				var caster := p.get_node_or_null("PowerCaster") as PowerCaster
				if caster:
					caster.cycle()
					caster.cooldowns.clear()
					p.get_attribute("serum").set_attribute(100.0, 100.0)
					caster.cast()
					stats.casts += 1
			7:
				var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth if get_tree().current_scene else null
				if xs and xs.car and !xs.car.is_driving():
					var car := xs.car
					p.global_position = car.global_position + car.global_transform.basis.x * 2.0 + Vector3(0, 0.5, 0)
					await _wait(0.5)
					car.use_input_actions = false
					car.enter(p)
					car.throttle_input = 1.0
					car.steer_input = rng.randf_range(-0.6, 0.6)
					await _wait(2.5)
					car.throttle_input = 0.0
					car.handbrake = true
					await _wait(1.5)
					if !car.exit():
						car.global_position = XinyiSouth.CAR_POS   # boxed in: put it back in the lot, then get out
						car.linear_velocity = Vector3.ZERO
						await _wait(0.5)
						car.exit()
					car.handbrake = false
					car.use_input_actions = true
					stats.drives += 1
			8:
				var spot : Array = TOWER[rng.randi() % TOWER.size()]
				p.set_physics_process(false)   # held while the floor streams in
				p.global_position = Vector3(spot[1], T101Spec.elevation(spot[0]) + 1.0, spot[2])
				stats.floors += 1
		var pop := PopulationManager.find(get_tree())
		if pop:
			stats.max_alive = maxi(stats.max_alive, pop.alive_total)
		await _wait(8.0)
		var st := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
		if m2 and st:
			stats.max_floors_loaded = maxi(stats.max_floors_loaded, st.loaded.size())
		p = _p()
		if p and p.is_showing_ui:
			p.is_showing_ui = false   # a search opened the container screen
		if (Time.get_ticks_msec() - t0) / 1000.0 >= next_save:
			label = "save and load"
			next_save += 5.0 * 60.0
			CogitoSceneManager.save_game(SLOT)
			stats.saves += 1
			await _wait(1.0)
			CogitoSceneManager.load_game(SLOT)
			stats.loads += 1
			await _wait(8.0)
			_setup()
		print("SOAK t=%ds %s fps=%d" % [(Time.get_ticks_msec() - t0) / 1000, stats, Engine.get_frames_per_second()])
	print("SOAK DONE %.0f min %s" % [(Time.get_ticks_msec() - t0) / 60000.0, stats])
	_hitch_report()
	CogitoSceneManager.delete_save_slot(SLOT)
	var keeper := get_tree().root.get_node_or_null(^"HeadlessMeshKeeper")   # WP-178
	if keeper:
		keeper.before_quit()
	get_tree().quit()


## WP-097 stage 3b: on to the next region of the tour, as a road exit would send the player.
func _travel() -> void:
	var leg : Array = TOUR[int(stats.travels) % TOUR.size()]
	var rm := get_node("/root/RegionManager")
	var def : RegionDefinition = rm.get_definition(leg[0])
	var before := get_tree().current_scene
	rm.travel_to(leg[0], leg[1])
	var t := 0.0
	while t < 60.0 and (get_tree().current_scene == before or get_tree().current_scene == null or _p() == null):
		await _wait(0.5)
		t += 0.5
	await _wait(4.0)
	stats.travels += 1
	var here := get_tree().current_scene.scene_file_path if get_tree().current_scene else ""
	if here != def.scene_path:
		stats.region_mismatch += 1
		print("SOAK region mismatch: wanted %s, in %s" % [def.scene_path, here])
	stats.visited[String(leg[0])] = int(stats.visited.get(String(leg[0]), 0)) + 1
	_spots.clear()
	var root := get_tree().current_scene
	if root:
		for c in (root.get("connectors") if "connectors" in root else []):
			_spots.append((c as Node3D).global_position + Vector3(0, 0.3, 0))
		for n in root.find_children("*", "RouteDeparture", true, false):
			_spots.append((n as Node3D).global_position + Vector3(0, 1.0, 0))
		var map : RID = root.get_world_3d().navigation_map
		for k in 6:   # around the arrival, on the navigation mesh
			var a := (_spots[0] as Vector3) if !_spots.is_empty() else Vector3.ZERO
			_spots.append(NavigationServer3D.map_get_closest_point(map, a + Vector3(cos(k) * 25.0, 0, sin(k) * 25.0)) + Vector3(0, 1.0, 0))
	_setup()


func _region_spot(step: int) -> Vector3:
	if _spots.is_empty():
		return _p().global_position
	return _spots[step % _spots.size()]


func _setup() -> void:
	var p := _p()
	if p == null:
		return
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.auto_spawn = true
	var dt := get_node("/root/DevTools")
	for c in ["give baseball_bat", "give police_pistol", "give ammo_9mm 30"]:
		dt.run(c)
	for id in [&"baseball_bat", &"police_pistol"]:
		for i in p.inventory_data.inventory_slots.size():
			var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
			if s and EFTItemData.of(s.inventory_item).id == id:
				p.equipment.equip_from_inventory(i)
				break
	p.equipment.bind_quick(0, ItemDatabase.get_item(&"baseball_bat"))
	p.equipment.bind_quick(1, ItemDatabase.get_item(&"police_pistol"))
	if m2:
		var caster := p.get_node_or_null("PowerCaster") as PowerCaster
		if caster:
			for id in [&"beehive_blast", &"divine_slipper", &"tapioca_vortex", &"uncle_rage"]:
				caster.unlock(id)
