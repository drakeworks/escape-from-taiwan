extends "res://tools/qa/test_case.gd"
## WP-092 stage 2: footsteps by surface (FootstepSurfaces, MeshKit's surface data, the framework detector's
## resolver, the player's landings; D-176).
## - The sounds: eight surfaces, eight steps (a no-repeat randomizer) and a landing each.
## - Material keys to surfaces by their words: asphalt and road markings, tiles, steel, wood floors, concrete floors,
##   grass, carpet; glass names none.
## - MeshKit: collision faces carry their keys (a ray's face_index finds the key); flat quads that do not collide
##   are kept as ground overlays.
## - In Taipei, with the player's own detector: Lane A's asphalt (an overlay over the district's plain floor), the
##   FamiWay's tiled floor (a collision face), the safehouse's wood floor (an overlay rug of boards); a parked car's
##   roof is metal; a rain puddle splashes while the ground is wet and not once it dries; with nothing to say, a
##   street is concrete and a room is tile.
## - A drop of 4 m onto Lane A lands with the asphalt's landing; a small hop makes no landing sound.
## - Keelung's road (another region's overlays) is asphalt.

var p : EFTPlayer


func _step_at(at: Vector3) -> Array:
	place_player(p, at, at + Vector3(0, 0, -5))
	await frames(4)
	var d := p.footstep_surface_detector
	d.play_footstep()
	var res : Dictionary = d.last_result if d.last_result is Dictionary else {}
	var s : Array = FootstepSurfaces.surface_of(get_tree(), res)
	return [s[0], s[1], d.last_profile == FootstepSurfaces.steps(s[0])]


func _region(id: StringName) -> Node:
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(id)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	CogitoSceneManager.start_new_game(def.scene_path)
	await wait_until(func(): return _scene_id() != before and get_tree().current_scene != null and get_tree().current_scene.scene_file_path == def.scene_path and find_player() != null, 120.0)
	await frames(20)
	p = find_player() as EFTPlayer
	return get_tree().current_scene


func run() -> void:
	var missing := []
	for s in FootstepSurfaces.SURFACES:
		if FootstepSurfaces.steps(s).streams_count != 8 or FootstepSurfaces.land_stream(s) == null:
			missing.append(s)
	check(missing.is_empty() and FootstepSurfaces.steps(&"tile").playback_mode == AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS,
		"eight surfaces, eight steps (no repeats) and a landing each (missing %s)" % [missing])
	var want := {"asphalt": &"asphalt", "road_marking": &"asphalt", "xs_tile_cream": &"tile", "steel_brushed": &"metal", "wood_floor": &"wood",
		"concrete_floor": &"concrete", "grass": &"dirt", "carpet_red": &"carpet", "puddle": &"water", "paving_dark": &"concrete", "glass_clear": &""}
	var wrong := want.keys().filter(func(k): return FootstepSurfaces.classify(k) != want[k])
	check(wrong.is_empty(), "material keys to surfaces by their words (wrong %s)" % [wrong])

	# MeshKit's surface data, in a scene of its own.
	var root := Node3D.new()
	get_tree().root.add_child(root)
	var k := MeshKit.new()
	k.box("tile_white", Vector3(0, -0.05, 0), Vector3(4, 0.1, 4))
	k.box("steel_plate", Vector3(10, -0.05, 0), Vector3(4, 0.1, 4))
	k.build_into(root, "Kit", true, 1)
	var deco := MeshKit.new()
	deco.collide = false
	deco.box("asphalt", Vector3(0, 0.006, 0), Vector3(2, 0.012, 2))
	deco.build_into(root, "Deco", false)
	await physics_frames(3)
	var space := root.get_world_3d().direct_space_state
	var hit_tile := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(1.5, 1, 1.5), Vector3(1.5, -1, 1.5)))
	var hit_steel := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(10, 1, 0), Vector3(10, -1, 0)))
	var hit_over := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0.2, 1, 0.2), Vector3(0.2, -1, 0.2)))
	var a := FootstepSurfaces.surface_of(get_tree(), hit_tile)
	var b := FootstepSurfaces.surface_of(get_tree(), hit_steel)
	var c := FootstepSurfaces.surface_of(get_tree(), hit_over)
	root.queue_free()
	check(a[0] == &"tile" and b[0] == &"metal" and c[0] == &"asphalt" and deco.overlays.size() >= 1 and k.surface_faces.size() * 3 == k.collision_faces.size(),
		"MeshKit: a face's key by the ray's face_index (%s, %s); a non-colliding flat quad as an overlay (%s)" % [a, b, c])
	await frames(2)

	# Taipei.
	GameMode.set_mode(GameMode.Mode.STORY)
	var tp := await _region(&"taipei")
	var lane := await _step_at(Vector3(-40.0, 1.2, 150.0))
	var store : StoreInstance = tp.find_children("*", "StoreInstance", true, false)[0]
	var floor := await _step_at(store.to_world_floor(Vector2(0.0, -store.layout.depth * 0.5), 1.0))
	var sh := tp.find_child("SafehouseInterior", true, false) as Node3D
	var home := [&"", "", false]
	if sh:
		home = await _step_at(Vector3(SafehouseInterior.UNIT_X + 5.0, (sh as SafehouseInterior).level(SafehouseInterior.STOREY) + 1.0, SafehouseInterior.Z_IN + 3.0))
	check(lane[0] == &"asphalt" and lane[2] and floor[0] == &"tile" and floor[2] and home[0] == &"tile",
		"Taipei: Lane A %s; the FamiWay %s; the safehouse %s (the detector played each surface's steps)" % [lane, floor, home])
	var car := tp.find_children("*", "VehicleBody3D", true, false)
	var on_car := [&""]
	if !car.is_empty():
		var cb := (car[0] as Node3D).global_position
		var top := space_hit(cb + Vector3(0, 4, 0), cb - Vector3(0, 1, 0))
		on_car = FootstepSurfaces.surface_of(get_tree(), top)
	var w : Weather = get_tree().get_first_node_in_group(&"weather")
	w.set_state(Weather.State.RAIN, true, 1.0)
	await frames(3)
	var pud := Vector3.ZERO
	if w._puddles:
		var t := w._puddles.multimesh.get_instance_transform(0)
		pud = w._puddles.global_transform * t.origin
	var wet := await _step_at(pud + Vector3(0, 1.0, 0))
	w.set_state(Weather.State.CLEAR, true, 0.0)
	await frames(3)
	var dry := await _step_at(pud + Vector3(0, 1.0, 0))
	var bare := FootstepSurfaces.surface_of(get_tree(), {"position": Vector3(-40.0, 0.15, 150.0), "collider": Node3D.new()})
	check(!car.is_empty() and on_car[0] == &"metal" and wet[0] == &"water" and dry[0] != &"water" and bare[0] in [&"concrete", &"asphalt"],
		"a car's roof %s; a puddle in the rain %s, dry %s; a street with nothing to say %s" % [on_car[0], wet[0], dry[0], bare])
	var inside := FootstepSurfaces.surface_of(get_tree(), {"position": store.to_world_floor(Vector2(0.0, -store.layout.depth * 0.5), 0.05), "collider": Node3D.new()})
	check(inside[0] == &"tile" and inside[1] == "indoors", "a room with nothing to say is tile (%s)" % [inside])

	# Landings.
	place_player(p, Vector3(-40.0, 5.2, 150.0), Vector3(-40.0, 5.2, 140.0))
	p.last_land_surface = &""
	await wait_until(func(): return p.is_on_floor() and p.last_land_surface != &"", 5.0)
	var landed : StringName = p.last_land_surface
	var land_stream := p.footstep_surface_detector.stream
	place_player(p, Vector3(-40.0, 1.6, 150.0), Vector3(-40.0, 1.6, 140.0))
	await seconds(0.6)
	p.last_land_surface = &""
	p.velocity.y = 3.0
	await seconds(1.0)
	check(landed == &"asphalt" and land_stream == FootstepSurfaces.land_stream(&"asphalt") and p.last_land_surface == &"",
		"a 4 m drop onto Lane A lands on asphalt (%s); a hop makes no landing sound" % [landed])

	# Another region.
	await _region(&"keelung")
	var road := await _step_at(Vector3(KeelungRegion.ARRIVAL.x + 30.0, 1.5, -6.0))
	check(road[0] == &"asphalt", "Keelung's freeway: %s" % [road])


func space_hit(from: Vector3, to: Vector3) -> Dictionary:
	return (get_tree().current_scene as Node3D).get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))


func physics_frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
