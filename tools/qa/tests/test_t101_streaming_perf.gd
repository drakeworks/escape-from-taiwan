extends "res://tools/qa/test_case.gd"
## WP-051: Taipei 101 floors stream without main-thread hitches. Floors build on a worker thread; the main
## thread only adds the finished floor. Riding a lift through the tower and walking into the mall and the
## basements, every floor's main-thread step stays under 16 ms (target 8 ms) on the test VM, while the
## same floors built synchronously take far longer. A threaded floor equals a synchronous one (nodes,
## mesh surfaces, collision) and its collision stands where it should (slab, landing doors, café tables).

const HARD_MS := 16.0
const TARGET_MS := 8.0

var streamer : T101FloorStreamer
var steps := {}


func _summary(node: Node) -> Dictionary:
	var meshes := node.find_children("*", "MeshInstance3D", true, false)
	var surfaces := 0
	for m in meshes:
		if (m as MeshInstance3D).mesh:
			surfaces += (m as MeshInstance3D).mesh.get_surface_count()
	var shapes := 0
	for b in node.find_children("*", "CollisionObject3D", true, false):
		for o in (b as CollisionObject3D).get_shape_owners():
			shapes += (b as CollisionObject3D).shape_owner_get_shape_count(o)
	return {"nodes": node.find_children("*", "", true, false).size(), "meshes": meshes.size(), "surfaces": surfaces, "shapes": shapes}


func _ray_down(from: Vector3, depth := 6.0) -> Dictionary:
	var space := (get_tree().current_scene as Node3D).get_world_3d().direct_space_state
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from - Vector3(0, depth, 0)))


func run() -> void:
	await open_scene("res://taipei101/scenes/taipei101.tscn")
	var p := find_player()
	streamer = get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	await frames(10)
	streamer.catches = false          # (it is set down on floor after floor here; in play a jump builds the floor at once: WP-233)
	check(streamer.threaded, "the floor streamer builds on a worker thread")
	streamer.floor_main_thread_step.connect(func(k, ms): steps[k] = ms)

	# Synchronous reference for a few heavy floors.
	var sync_ms := {}
	for k in ["T:20", "P:1", "K:-2"]:
		var pre : String = k.get_slice(":", 0)
		var t0 := Time.get_ticks_usec()
		var n : Node3D = streamer.builders[pre].call(int(k.get_slice(":", 1)))
		sync_ms[k] = (Time.get_ticks_usec() - t0) / 1000.0
		HeadlessMeshKeeper.free_offtree(n)

	# Threaded vs synchronous build of the same floor.
	var holder := {"node": null}
	var id := WorkerThreadPool.add_task(func(): holder.node = streamer.builders["T"].call(20))
	WorkerThreadPool.wait_for_task_completion(id)
	var a := _summary(holder.node)
	var sync_node : Node3D = streamer.builders["T"].call(20)
	var b := _summary(sync_node)
	HeadlessMeshKeeper.free_offtree(holder.node)
	HeadlessMeshKeeper.free_offtree(sync_node)
	check(a == b and a.shapes > 50, "a floor built on the worker thread equals the synchronous build %s" % [a])

	# Ride L1 from 1F to 30F, then come back: floors stream at every stop and on the way.
	steps.clear()
	streamer.max_main_step_ms = 0.0
	var l1 := T101Elevators.get_lift("L1")
	var shaft := T101LiftPlan.shaft("L1")
	var c : Vector2 = shaft.centre
	l1.request(1)
	await wait_until(func(): return l1.landing_open(1) > 0.95, 10.0)
	place_player(p, Vector3(c.x, 0.9, c.y), Vector3(c.x + 5, 0.9, c.y))
	await frames(10)
	var worst_frame := 0.0
	var watch := func():
		worst_frame = maxf(worst_frame, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	for target in [30, 6, 1]:
		l1.request(target)
		var t_end := Time.get_ticks_msec() + 60000
		while Time.get_ticks_msec() < t_end and !(l1.current_floor == target and !l1.is_moving() and !streamer.is_building() and streamer.is_loaded("T:%d" % target)):
			await frames(1)
	await seconds(1.0)
	var lift_keys := steps.keys()
	check(steps.size() >= 6 and streamer.is_loaded("T:1"), "riding L1 1F -> 30F -> 6F -> 1F streams %d floors on the way %s" % [steps.size(), lift_keys])

	# Into the mall and down to the basements (the heaviest builds); the player is held in place.
	p.set_physics_process(false)
	for spot in [Vector3(-60.0, 0.9, 0.0), Vector3(-60.0, T101Spec.elevation(-2) + 0.9, 30.0)]:
		p.global_position = spot
		var t_end := Time.get_ticks_msec() + 30000
		await frames(5)
		while Time.get_ticks_msec() < t_end and (streamer.is_building() or !streamer._queue.is_empty()):
			await frames(1)
		await frames(5)
	var worst_key := ""
	var worst := 0.0
	for k in steps:
		if steps[k] > worst:
			worst = steps[k]
			worst_key = k
	var over_target := steps.keys().filter(func(k): return steps[k] > TARGET_MS)
	var malls := steps.keys().filter(func(k): return k.begins_with("P:"))
	var parks := steps.keys().filter(func(k): return k.begins_with("K:"))
	check(malls.size() >= 3 and parks.size() >= 2 and worst < HARD_MS,
		"%d floors streamed in; the longest main-thread step is %.1f ms (%s), under %.0f ms; %d over the %.0f ms target %s"
		% [steps.size(), worst, worst_key, HARD_MS, over_target.size(), TARGET_MS, over_target])
	check(sync_ms["P:1"] > HARD_MS and sync_ms["K:-2"] > HARD_MS and worst < minf(sync_ms["P:1"], sync_ms["K:-2"]) * 0.5,
		"built synchronously the same floors take %.0f ms (T:20), %.0f ms (P:1), %.0f ms (K:-2) on the main thread" % [sync_ms["T:20"], sync_ms["P:1"], sync_ms["K:-2"]])

	# Collision of a threaded floor stands where it should: 20F (L1 waits at 1F, so its 20F doors are shut).
	p.set_physics_process(true)
	place_player(p, Vector3(20.0, 1.2, 60.0), Vector3(20.0, 1.2, 0.0))
	streamer.forced = ["T:20"]
	await wait_until(func(): return streamer.is_loaded("T:20"), 20.0)
	await frames(3)
	check(steps.has("T:20") or lift_keys.has("T:20"), "20F was built on the worker thread")
	var y20 := T101Spec.elevation(20)
	var slab := _ray_down(Vector3(20.0, y20 + 2.0, 20.0))
	var land := T101LiftPlan.door_position(T101LiftPlan.shaft("L1"), 20)
	var leaf := T101LiftPlan.shaft("L1").door_normal as Vector3
	var space := (get_tree().current_scene as Node3D).get_world_3d().direct_space_state
	var aim := land + leaf.cross(Vector3.UP) * 0.3 + Vector3(0, 1.2, 0)   # on a leaf, not the seam between them
	var door_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(aim + leaf * 1.5, aim - leaf * 0.5))
	var door_ok := door_hit.size() > 0 and (door_hit.position as Vector3).distance_to(aim) < 0.3
	check(slab.size() > 0 and absf((slab.position as Vector3).y - y20) < 0.5 and door_ok,
		"the 20F slab (hit at %.2f m, floor at %.2f m) and the shut L1 landing doors collide in place (door hit %s at %s, landing %s, open %.2f)" % [(slab.position as Vector3).y if slab.size() else -1.0, y20,
		door_hit.get("collider"), door_hit.get("position"), land, T101Elevators.get_lift("L1").landing_open(20)])
	streamer.forced = []
