extends "res://tools/qa/test_case.gd"
## Object pool, LOD group, heightmap terrain collision, environment controller + zones,
## generic state machine, entity registry, physics layer helpers.

class CountState extends State:
	var entered := 0
	var exited := 0
	var ticks := 0
	func enter(_p, _d): entered += 1
	func exit(_n): exited += 1
	func physics_update(_d): ticks += 1


func run() -> void:
	var world := await open_scene("res://demo/demo_world.tscn")
	var p := find_player()
	await frames(5)

	# ---- ObjectPool
	var pool := ObjectPool.new()
	pool.scene = load("res://demo/props/pooled_ball.tscn")
	pool.prewarm = 2
	pool.max_size = 3
	add_child(pool)
	check(pool.free_count() == 2, "pool prewarms")
	var a := pool.acquire(world, Transform3D(Basis.IDENTITY, Vector3(30, 5, 0)))
	var b := pool.acquire(world)
	var c := pool.acquire(world)
	var d := pool.acquire(world)
	check(a != null and b != null and c != null, "acquire returns instances (creates beyond prewarm)")
	check(d == null and pool.total_count() == 3, "max_size caps the pool")
	check(a.get_parent() == world and a.visible and a.global_position.distance_to(Vector3(30, 5, 0)) < 0.01, "acquired node placed under parent at transform")
	ObjectPool.release_node(a)
	await frames(2)
	check(pool.active_count() == 2 and pool.free_count() == 1 and a.get_parent() == pool and !a.visible, "release_node parks the instance")
	var a2 := pool.acquire(world)
	check(a2 == a, "released instance is reused")
	pool.recycle_oldest = true
	var e := pool.acquire(world)
	check(e != null and pool.total_count() == 3, "recycle_oldest reuses the oldest active instance when full")
	var plain := Node.new()
	add_child(plain)
	ObjectPool.release_node(plain)
	await frames(1)
	check(!is_instance_valid(plain), "release_node frees nodes that were not pooled")

	# ---- LodGroup
	var lod : LodGroup = world.get_node("Objects/LodPillar")
	var lod0 : GeometryInstance3D = lod.get_node("LOD0/Mesh")
	var lod1 : GeometryInstance3D = lod.get_node("LOD1/Mesh")
	check(lod0.visibility_range_end == 25.0 and lod0.visibility_range_begin == 0.0, "LOD0 visible 0-25 m")
	check(lod1.visibility_range_begin == 25.0 and lod1.visibility_range_end == 150.0, "LOD1 visible 25-150 m (cull distance)")
	check(lod.get_level_for_distance(10) == 0 and lod.get_level_for_distance(60) == 1 and lod.get_level_for_distance(200) == -1, "get_level_for_distance matches ranges")

	# ---- Terrain: collision matches the generated heights (hilly edge region).
	var terrain : HeightmapTerrain = world.get_node("Navigation/Terrain")
	var space : PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var worst := 0.0
	for pt in [Vector2(130, 0), Vector2(-120, 60), Vector2(90, -110), Vector2(0, 0)]:
		var q := PhysicsRayQueryParameters3D.create(Vector3(pt.x, 100, pt.y), Vector3(pt.x, -100, pt.y))
		q.exclude = [p.get_rid()]
		var hit : Dictionary = space.intersect_ray(q)
		if hit.is_empty():
			worst = 999.0
			continue
		worst = maxf(worst, absf(hit.position.y - terrain.get_height_local(pt.x, pt.y)))
	check(worst < 0.35, "terrain collision matches mesh heights (max error %.2f m)" % worst)
	check(terrain.get_height_local(140, 140) > 1.0 and absf(terrain.get_height_local(0, 0)) < 0.01, "terrain is flat at the centre and hilly at the edges")

	# ---- Environment controller
	var env : EnvironmentController = world.get_node("Environment")
	env.set_time_of_day(12.0)
	var noon_pitch := env.sun.rotation_degrees.x
	env.set_time_of_day(7.0)
	check(noon_pitch < -70.0 and env.sun.rotation_degrees.x > noon_pitch + 40.0, "sun elevation follows time of day")
	env.set_time_of_day(0.0)
	check(!env.sun.visible, "sun hidden at night")
	env.set_time_of_day(10.0)
	env.day_night_cycle = true
	env.day_length_minutes = 0.01 # 0.6 s per day
	await seconds(0.3)
	check(absf(env.time_of_day - 10.0) > 1.0, "day/night cycle advances time")
	env.day_night_cycle = false
	env.set_time_of_day(10.0)
	var default_preset := env.get_current_preset()
	place_player(p, Vector3(10, 0.85, -8), Vector3(10, 0.85, -20))
	await wait_until(func(): return env.get_current_preset() != default_preset, 2.0)
	check(env.get_current_preset() == world.get_node("Zones/PavilionZone").preset, "entering an EnvironmentZone pushes its preset")
	place_player(p, Vector3(20, 0.85, 8), Vector3(20, 0.85, -20))
	await wait_until(func(): return env.get_current_preset() == default_preset, 2.0)
	check(env.get_current_preset() == default_preset, "leaving the zone restores the default preset")

	# ---- StateMachine (generic)
	var host := Node.new()
	var sm := StateMachine.new()
	var s1 := CountState.new()
	s1.name = "One"
	var s2 := CountState.new()
	s2.name = "Two"
	sm.add_child(s1)
	sm.add_child(s2)
	host.add_child(sm)
	add_child(host)
	await frames(3)
	check(sm.current_state == s1 and s1.entered == 1, "first child is the initial state")
	check(s1.ticks > 0 and s2.ticks == 0, "only the active state is updated")
	var log := []
	sm.state_changed.connect(func(f, t): log.append([f, t]))
	s1.transition_to(&"Two")
	check(s1.exited == 1 and s2.entered == 1 and sm.get_current_state_name() == &"Two", "transition_to switches states")
	check(log == [[&"One", &"Two"]], "state_changed reports the transition")
	check(s2.target == host, "states get the machine's target (parent by default)")
	host.queue_free()

	# ---- EntityRegistry + RegisteredEntity
	var marker := Node3D.new()
	var reg := RegisteredEntity.new()
	reg.categories = [&"landmark"]
	marker.add_child(reg)
	world.add_child(marker)
	marker.global_position = Vector3(50, 0, 50)
	await frames(1)
	check(EntityRegistry.count(&"landmark") == 1, "RegisteredEntity registers its parent")
	check(EntityRegistry.get_nearest(&"landmark", Vector3(45, 0, 45)) == marker, "get_nearest finds it")
	check(EntityRegistry.get_nearest(&"landmark", Vector3(0, 0, 0), 10.0) == null, "max_distance respected")
	check(EntityRegistry.get_in_radius(&"ai", Vector3(0, 0, -14), 30.0).size() == 2, "get_in_radius finds both AI agents")
	marker.queue_free()
	await frames(2)
	check(EntityRegistry.count(&"landmark") == 0, "entities unregister automatically when freed")

	# ---- Physics layers helper
	check(PhysicsLayers.bit(PhysicsLayers.INTERACTABLES) == 2 and PhysicsLayers.mask([1, 2]) == 3, "PhysicsLayers helpers")
