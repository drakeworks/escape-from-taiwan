extends "res://tools/qa/test_case.gd"
## What the movement sweep found and WP-196 (D-268) fixed, each by itself, in Tamsui:
## - several infected spawned at one point stand beside one another on the ground (they threw each other into the sky);
## - an infected walking into something its path does not know of gets round it (it pressed on for good);
## - an infected goes round a parked car somebody can drive, which the walkable mesh does not know of either (0249: it
##   stayed against the car's side);
## - after a long walk over steps the eye is still over the body and the body its own size (both crept away);
## - a thin railing is vaulted straight on (only at a slant before).

const G := 0.0
const AT := Vector3(100.0, 0.0, 0.0)


func _box(size: Vector3, at: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	b.add_child(cs)
	get_tree().current_scene.add_child(b)
	b.global_position = at
	return b


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.switch_active_slot_to("qa_held_%d" % OS.get_process_id())
	CogitoSceneManager.saving_enabled = false
	CogitoSceneManager.start_new_game("res://game/world/regions/tamsui/tamsui_region.tscn")
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path.ends_with("tamsui_region.tscn") and find_player() != null, 120.0)
	var bakers := get_tree().current_scene.find_children("*", "NavigationAutoBaker", true, false)
	await wait_until(func(): return bakers.all(func(b): return !is_instance_valid(b) or b.is_baked), 120.0)
	await seconds(1.0)
	var p := find_player()
	place_player(p, Vector3(160.0, 0.95, 0.0), Vector3(150.0, 0.95, 0.0))
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	pop.set_physics_process(false)
	var map : RID = p.get_world_3d().navigation_map
	var spot := NavigationServer3D.map_get_closest_point(map, AT)
	var many := []
	for i in 5:
		var inf := pop.spawn_at(spot)
		inf.perception.set_physics_process(false)
		many.append(inf)
	var top := 0.0
	for i in 90:
		await get_tree().physics_frame
		for inf in many:
			top = maxf(top, inf.global_position.y)
	var nearest := INF
	for i in 5:
		for j in range(i + 1, 5):
			nearest = minf(nearest, many[i].global_position.distance_to(many[j].global_position))
	check(top < spot.y + 1.0 and nearest > 0.4, "five spawned at one point stay on the ground (highest %.2f m), each in its own place (nearest %.2f m)" % [top, nearest])
	for i in range(1, 5):
		pop._despawn(many[i])
	# A wall across its way that the walkable mesh does not know of.
	var inf : Infected = many[0]
	var goal := NavigationServer3D.map_get_closest_point(map, spot + Vector3(-9.0, 0, 0))
	var at := inf.global_position
	var wall := _box(Vector3(0.3, 3.0, 4.0), Vector3(at.x - 3.0, 1.5, at.z + 0.3))
	await frames(3)
	inf._go(&"Investigate", {"point": goal})
	var ok := await wait_until(func(): return inf.global_position.x < at.x - 5.0, 40.0)
	check(ok, "an infected with a wall in its way gets round it (%s to %s)" % [at.snapped(Vector3.ONE * 0.1), inf.global_position.snapped(Vector3.ONE * 0.1)])
	pop.kill_all()
	wall.queue_free()
	# Boxed in, as at a shut gate its path runs through (KI-132): it gives up after a while and looks about, instead of pushing for good.
	var boxed := pop.spawn_at(spot)
	boxed.perception.set_physics_process(false)
	await frames(5)
	var c := boxed.global_position
	var box := [_box(Vector3(0.3, 3, 3), c + Vector3(1.2, 1.5, 0)), _box(Vector3(0.3, 3, 3), c + Vector3(-1.2, 1.5, 0)), _box(Vector3(3, 3, 0.3), c + Vector3(0, 1.5, 1.2)), _box(Vector3(3, 3, 0.3), c + Vector3(0, 1.5, -1.2))]
	await frames(3)
	boxed._go(&"Investigate", {"point": goal})
	var gave_up := await wait_until(func(): return boxed.gave_up > 0, 45.0)
	check(gave_up and boxed.has_arrived(), "boxed in, it gives up (%d) and stands still" % boxed.gave_up)
	pop.kill_all()
	for b in box:
		b.queue_free()
	# A car parked across its way, from the middle of its long side and from near one end.
	var car := DrivableCar.new()
	car.position = Vector3(at.x - 4.0, 0.6, at.z)
	get_tree().current_scene.add_child(car)
	await seconds(2.0)
	for off : float in [0.0, 1.4]:
		var walker := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, Vector3(at.x, 0.3, at.z + off)))
		walker.perception.set_physics_process(false)
		await frames(5)
		var beyond := NavigationServer3D.map_get_closest_point(map, Vector3(at.x - 9.0, 0.3, at.z + off))
		walker.state_machine.process_mode = Node.PROCESS_MODE_DISABLED   # it only walks where it is told
		walker.state_machine.set_physics_process(false)
		walker.move_to(beyond)
		var t0 := Time.get_ticks_msec()
		var past := await wait_until(func(): return walker.global_position.x < at.x - 6.0, 30.0)
		var took := (Time.get_ticks_msec() - t0) / 1000.0
		check(past and took < 15.0, "an infected goes round a parked car (%.1f m off its middle: %.1f s, at %s)" % [off, took, (walker.global_position - car.global_position).snapped(Vector3.ONE * 0.1)])
		pop.kill_all()
		await wait_until(func(): return walker.collision_layer == 0, 10.0)
		check(!walker.nav_agent.avoidance_enabled, "the dead one no longer turns the others aside")
	car.queue_free()
	# Up and down steps for a while.
	for i in 6:
		_box(Vector3(0.6, 0.2 + 0.2 * (i if i < 3 else 5 - i), 8.0), Vector3(AT.x + i * 0.6, 0.1, AT.z + 0.0))
	await place_player(p, Vector3(AT.x - 1.5, 0.95, AT.z), Vector3(AT.x + 10.0, 0.95, AT.z))
	await seconds(0.5)
	for lap in 6:
		press(&"forward" if lap % 2 == 0 else &"back")
		await seconds(1.3)
		release(&"forward")
		release(&"back")
	await seconds(0.8)
	var off := Vector2(p.head.position.x, p.head.position.z).length()
	check(off < 0.001 and (p.global_basis.get_scale() - Vector3.ONE).length() < 1e-4, "after steps up and down the eye is over the body (%.4f m off) and the body its own size" % off)
	# An 8 cm railing, square on.
	var rail := _box(Vector3(6.0, 1.1, 0.08), Vector3(AT.x + 12.0, 0.55, AT.z - 2.0))
	await place_player(p, Vector3(AT.x + 12.0, 0.95, AT.z), Vector3(AT.x + 12.0, 0.95, AT.z - 10.0))
	await seconds(0.4)
	press(&"forward")
	await seconds(0.8)
	await get_tree().process_frame
	press(&"jump")
	await frames(3)
	release(&"jump")
	await seconds(1.2)
	release(&"forward")
	check(p.global_position.z < rail.global_position.z - 0.3, "a thin railing is vaulted straight on (z %.2f)" % p.global_position.z)
	CogitoSceneManager.saving_enabled = true
