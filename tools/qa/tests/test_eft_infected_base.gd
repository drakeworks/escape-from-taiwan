extends "res://tools/qa/test_case.gd"
## WP-021: the infected base character. Pooled spawn on the navmesh (parked instances not registered);
## health from InfectedSettings; bone-attached hit zones found by a weapon ray; head/torso/limb and
## headshot multipliers; hit reactions; dies once (AI stops, unregistered, death pose, damage ignored);
## corpse collision off after a delay; corpse returned to the pool; a re-acquired infected is fully reset;
## an unpooled infected frees itself.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)


func _ray_hit(from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to, Infected.HIT_LAYER)
	q.collide_with_areas = true
	q.collide_with_bodies = false
	return (get_tree().current_scene as Node3D).get_world_3d().direct_space_state.intersect_ray(q)


func _zone_hit(inf: Infected, zone: StringName) -> Area3D:
	for z in inf.hit_zones:
		if HitZone.of(z).zone == zone:
			return z
	return null


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var scene := get_tree().current_scene
	var map : RID = (scene as Node3D).get_world_3d().navigation_map
	var settings := (load("res://game/characters/infected/walker.tres") as InfectedSettings).duplicate() as InfectedSettings
	settings.corpse_time = 3.0
	settings.collision_off_delay = 1.0
	var pool := ObjectPool.new()
	pool.scene = load("res://game/characters/infected/infected.tscn")
	pool.prewarm = 2
	pool.max_size = 4
	scene.add_child(pool)
	await frames(5)
	var before := EntityRegistry.count(&"infected")
	for n in pool.get_children():
		(n as Infected).settings = settings

	# Spawn from the pool.
	var inf := pool.acquire(scene, Transform3D(Basis(), SPOT)) as Infected
	await seconds(1.0)
	var on_mesh := NavigationServer3D.map_get_closest_point(map, inf.global_position).distance_to(inf.global_position) < 0.6
	var zones := {}
	for z in inf.hit_zones:
		zones[HitZone.of(z).zone] = zones.get(HitZone.of(z).zone, 0) + 1
	check(before == 0 and EntityRegistry.is_registered(inf, &"infected") and EntityRegistry.is_registered(inf, &"ai") and EntityRegistry.count(&"infected") == 1
		and on_mesh and inf.is_on_floor() and inf.health.value_current == settings.max_health and !inf.humanoid.visual.is_placeholder,
		"pooled infected spawns on the navmesh, registered as infected (parked ones are not), %d health" % settings.max_health)
	check(zones == {&"head": 1, &"torso": 2, &"limb": 8} and inf.hit_zones.all(func(z): return z.collision_layer == Infected.HIT_LAYER and BoneFollow.bone_of(z.get_parent()) != ""),
		"hit zones on the AI layer follow the bones: %s" % [zones])

	# WP-174: standing still on fixed ground it skips move_and_slide, but still falls if lifted off it.
	inf.stop()
	await wait_until(func(): return inf._on_fixed_floor and inf._rest_frames > 0, 2.0)      # (ten frames are not ten ticks on a busy machine)
	var resting : bool = inf._on_fixed_floor and inf._rest_frames > 0
	var y0 := inf.global_position.y
	inf.global_position += Vector3(0, 1.5, 0)
	await seconds(1.5)
	check(resting and absf(inf.global_position.y - y0) < 0.2 and inf.is_on_floor(),
		"a standing infected rests on fixed ground (move_and_slide skipped) and still falls back when lifted (%.2f m off)" % (inf.global_position.y - y0))

	# A weapon ray finds the head zone; zone and headshot multipliers.
	inf.stop()
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	await seconds(0.5)
	var head := _zone_hit(inf, &"head")
	var hp := head.global_position
	var hit := _ray_hit(hp + Vector3(0, 0, -3), hp)
	var ray_head : bool = !hit.is_empty() and HitZone.of(hit.collider) != null and HitZone.of(hit.collider).zone == &"head"
	var a_head_bullet := Damageable.deal(hit.collider, DamageInfo.new(10, DamageInfo.Type.BULLET)) if ray_head else 0.0
	await seconds(0.1)
	var a_head_blunt := Damageable.deal(head, DamageInfo.new(10, DamageInfo.Type.BLUNT))
	var a_torso := Damageable.deal(_zone_hit(inf, &"torso"), DamageInfo.new(10, DamageInfo.Type.BULLET))
	var a_limb := Damageable.deal(_zone_hit(inf, &"limb"), DamageInfo.new(10, DamageInfo.Type.BLUNT))
	check(ray_head and is_equal_approx(a_head_bullet, 25.0) and is_equal_approx(a_head_blunt, 15.0) and is_equal_approx(a_torso, 10.0) and is_equal_approx(a_limb, 6.0)
		and is_equal_approx(inf.health.value_current, 44.0),
		"a ray at the head hits the head zone; headshot bullet x2.5 = %.0f, head blunt %.0f, torso %.0f, limb %.0f; health %.0f" % [a_head_bullet, a_head_blunt, a_torso, a_limb, inf.health.value_current])
	check(inf.humanoid.current_action == &"hit" or inf.humanoid.current_action == &"stagger", "hits play a reaction (%s)" % inf.humanoid.current_action)

	# Death: once, AI stops, unregistered, damage ignored, corpse collision off after the delay.
	var deaths := []
	inf.infected_died.connect(func(i, info): deaths.append(info))
	var removed := []
	inf.corpse_removed.connect(func(i): removed.append(i))
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_INHERIT
	inf.move_to(SPOT + Vector3(0, 0, 6))
	await seconds(0.5)
	Damageable.deal(head, DamageInfo.new(40, DamageInfo.Type.BULLET))
	var extra := Damageable.deal(_zone_hit(inf, &"torso"), DamageInfo.new(50, DamageInfo.Type.BULLET))
	await seconds(0.3)
	var stopped := inf.current_speed < 0.05 and !inf.is_moving and inf.get_node("StateMachine").process_mode == Node.PROCESS_MODE_DISABLED
	var blocking_early : bool = inf.collision_layer != 0
	check(deaths.size() == 1 and inf.is_dead and inf.humanoid.is_dead and stopped and extra == 0.0 and !EntityRegistry.is_registered(inf, &"infected") and blocking_early,
		"dies once: AI stopped, death pose, unregistered, later damage ignored, still solid at first")
	await seconds(1.2)
	var head_y := head.global_position.y
	check(inf.collision_layer == 0 and inf.hit_zones.all(func(z): return z.collision_layer == 0) and _ray_hit(head.global_position + Vector3(0, 0, -3), head.global_position).is_empty()
		and head_y < SPOT.y + 0.8, "after %.1f s the corpse no longer blocks or takes hits (head at %.2f m)" % [settings.collision_off_delay, head_y])

	# Corpse goes back to the pool.
	await seconds(settings.corpse_time)
	await frames(3)
	check(removed.size() == 1 and pool.active_count() == 0 and pool.free_count() == 2 and inf.get_parent() == pool and !inf.visible,
		"after %.0f s the corpse returns to the pool (active %d, free %d)" % [settings.corpse_time, pool.active_count(), pool.free_count()])

	# Re-acquire: same instance, fully reset.
	var again := pool.acquire(scene, Transform3D(Basis(), SPOT + Vector3(1.5, 0, 0))) as Infected
	await seconds(1.0)
	var sm_active : bool = again.get_node("StateMachine").process_mode != Node.PROCESS_MODE_DISABLED
	again.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED   # behaviour off: drive it directly
	var start := again.global_position
	again.move_to(SPOT + Vector3(1.5, 0, 6))
	await seconds(2.5)
	var moved := again.global_position.distance_to(start)
	var hit2 := _ray_hit(_zone_hit(again, &"torso").global_position + Vector3(3, 0, 0), _zone_hit(again, &"torso").global_position)
	check(again.health.value_current == settings.max_health and !again.is_dead and !again.humanoid.is_dead and again.humanoid.state() == HumanoidCharacter.STATE_ALIVE
		and again.collision_layer != 0 and !hit2.is_empty() and EntityRegistry.is_registered(again, &"infected") and moved > 1.0 and sm_active,
		"a re-acquired infected is reset: full health, alive, solid, hittable, registered, walks (%.1f m)" % moved)
	var deaths2 := []
	again.infected_died.connect(func(i, info): deaths2.append(info))
	Damageable.deal(_zone_hit(again, &"torso"), DamageInfo.new(500, DamageInfo.Type.SHARP))
	await seconds(0.2)
	check(deaths2.size() == 1 and again.is_dead, "it dies again normally after reuse")

	# Unpooled infected frees itself.
	var loose := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	loose.settings = settings
	scene.add_child(loose)
	loose.global_position = SPOT + Vector3(-1.5, 0, 0)
	await seconds(0.5)
	loose.damageable.apply_damage(DamageInfo.new(500, DamageInfo.Type.BLUNT))
	await seconds(settings.corpse_time + 0.5)
	check(!is_instance_valid(loose), "an infected that is not pooled frees itself after the corpse time")
