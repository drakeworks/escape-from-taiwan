extends "res://tools/qa/test_case.gd"
## WP-026: infected variants as data plus small hooks. Runner (fast, sharp-eyed), brute (tough, light
## staggering hits do not stagger it, swipes knock the player back), crawler (low collider that passes
## under obstacles, short sight); a pooled body takes the zone's variant and goes back to a walker;
## Xinyi South places runners on Lane B, a brute on the Xinyi Rd arcade, crawlers in the clinic.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)
const VARIANTS := ["runner", "brute", "crawler"]

var p : EFTPlayer
var pop : PopulationManager
var map : RID


func _settings(id: String) -> InfectedSettings:
	return load("res://game/characters/infected/%s.tres" % ("walker" if id == "walker" else "variants/" + id)) as InfectedSettings


func _spawn(id: String, pos: Vector3) -> Infected:
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	inf.settings = _settings(id)
	get_tree().current_scene.add_child(inf)
	inf.global_position = pos
	return inf


func _flag_hit(inf: Infected, amount: float) -> void:
	var info := DamageInfo.new(amount, DamageInfo.Type.BLUNT, p)
	info.stagger = true
	inf.damageable.apply_damage(info)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	pop = PopulationManager.find(get_tree())
	map = get_tree().current_scene.get_world_3d().navigation_map

	# Data.
	var ok := true
	for id in VARIANTS:
		var s := _settings(id)
		ok = ok and s != null and s.variant_id == StringName(id)
	var w := _settings("walker")
	var r := _settings("runner")
	var b := _settings("brute")
	var c := _settings("crawler")
	check(ok and r.run_speed > w.run_speed * 1.5 and r.max_health < w.max_health and b.max_health > w.max_health * 2.0 and b.attack_damage > w.attack_damage * 2.0
		and c.collider_height < 1.0 and c.sight_range < w.sight_range * 0.5,
		"runner, brute and crawler are InfectedSettings resources with distinct numbers")

	# Applied variant: health, model scale, collider.
	var far := Vector3(0, 300, 0)
	var walker := _spawn("walker", far)
	var brute := _spawn("brute", far + Vector3(5, 0, 0))
	var crawler := _spawn("crawler", far + Vector3(10, 0, 0))
	await frames(3)
	# WP-135: each variant has its own Quaternius zombie (the brute is the bulky one, a little enlarged; the
	# crawler is a full-size zombie crawling), so the scales are 1.05 and 1.0.
	check(is_equal_approx(brute.health.value_max, 260.0) and is_equal_approx(brute.humanoid.model_scale, 1.05) and is_equal_approx(crawler.humanoid.model_scale, 1.0)
		and brute.humanoid.catalog_id == &"character.infected_brute" and crawler.humanoid.catalog_id == &"character.infected_crawler"
		and crawler.body_height() < 0.85 and absf(walker.body_height() - 1.7) < 0.05,
		"applied: brute 260 health, its own model at 1.05 scale; the crawler model crawls with a %.2f m body (walker %.2f m)" % [crawler.body_height(), walker.body_height()])

	# Crawler passes under an obstacle that stops a walker (a bar from 1.0 to 1.4 m).
	var bar := StaticBody3D.new()
	var bcs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(30, 0.4, 0.4)
	bcs.shape = box
	bar.add_child(bcs)
	get_tree().current_scene.add_child(bar)
	bar.global_position = far + Vector3(5, 1.2, 1.5)
	await frames(2)
	var walker_blocked := walker.test_move(walker.global_transform, Vector3(0, 0, 3))
	var crawler_blocked := crawler.test_move(crawler.global_transform, Vector3(0, 0, 3))
	check(walker_blocked and !crawler_blocked, "a crawler fits under a 1.0 m high bar that blocks a walker")
	bar.queue_free()

	# Brute: light staggering hits do not stagger it; heavy ones do. A walker staggers from the light one.
	_flag_hit(walker, 20.0)
	_flag_hit(brute, 20.0)
	await frames(2)
	var w_state := walker.current_state()
	var b_light := brute.current_state()
	await seconds(0.3)
	_flag_hit(brute, 35.0)
	await frames(2)
	check(w_state == &"Stunned" and b_light != &"Stunned" and brute.current_state() == &"Stunned",
		"a 20-point heavy hit staggers a walker but not a brute (%s); a 35-point one staggers the brute" % b_light)
	for i in [walker, brute, crawler]:
		i.queue_free()
	await frames(2)

	# Sight: the crawler does not see the player at 12 m in front; walker and runner do.
	place_player(p, SPOT + Vector3(0, 0.9, -12), SPOT + Vector3(0, 0.9, 0))
	var seen := {}
	for id in ["walker", "runner", "crawler"]:
		var inf := _spawn(id, SPOT)
		await frames(2)
		inf.stop()
		inf.facing_node.rotation.y = 0.0   # forward is -z: towards the player
		inf.perception.light_override = 1.0
		await frames(1)
		seen[id] = inf.perception.visibility_of(p)
		inf.queue_free()
		await frames(1)
	check(seen.crawler == 0.0 and seen.walker > 0.0 and seen.runner > seen.walker * 0.9,
		"at 12 m the walker (%.2f) and runner (%.2f) see the player, the crawler does not (%.2f)" % [seen.walker, seen.runner, seen.crawler])

	# Runner is fast: distance covered running for 1.5 s.
	var start := NavigationServer3D.map_get_closest_point(map, SPOT)
	var goal := NavigationServer3D.map_get_closest_point(map, SPOT + Vector3(0, 0, -25))
	place_player(p, SPOT + Vector3(30, 0.9, 0), SPOT + Vector3(40, 0.9, 0))
	var dist := {}
	for id in ["walker", "runner"]:
		var inf := _spawn(id, start)
		inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
		inf.perception.set_active(false)
		await seconds(0.5)
		var from := inf.global_position
		inf.move_to(goal, true)
		await seconds(1.5)
		dist[id] = Vector2(inf.global_position.x - from.x, inf.global_position.z - from.z).length()
		inf.queue_free()
		await frames(1)
	check(dist.runner > dist.walker * 1.4 and dist.runner > 4.0, "running 1.5 s: runner %.1f m, walker %.1f m" % [dist.runner, dist.walker])

	# Brute swipe knocks the player back; a walker swipe does not.
	var bs := _settings("brute").duplicate() as InfectedSettings
	bs.bite_chance = 0.0
	var ws := _settings("walker").duplicate() as InfectedSettings
	ws.bite_chance = 0.0
	var pushes := {}
	for pair in [["brute", bs], ["walker", ws]]:
		var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
		inf.settings = pair[1]
		get_tree().current_scene.add_child(inf)
		inf.global_position = SPOT
		await seconds(0.8)
		var hp := p.get_attribute("health") as CogitoAttribute
		hp.set_attribute(100, 100)
		inf.stop()
		inf.facing_node.rotation.y = 0.0
		place_player(p, SPOT + Vector3(0, 0.9, -1.3), SPOT + Vector3(0, 1.0, 0))
		inf.perception.light_override = 1.0
		inf.perception.awareness = 1.0
		inf.perception.last_known_position = p.global_position
		inf.perception.has_last_known = true
		inf.state_machine.transition_to(&"Chase")
		var landed := []
		inf.attack_landed.connect(func(t, i): landed.append(p._push.length()))
		await wait_until(func(): return landed.size() > 0, 5.0)
		pushes[pair[0]] = landed[0] if landed.size() else -1.0
		inf.queue_free()
		await frames(2)
	check(pushes.brute > 5.0 and pushes.walker == 0.0, "a brute swipe shoves the player (%.1f m/s); a walker swipe does not (%.1f)" % [pushes.brute, pushes.walker])
	p.get_attribute("health").set_attribute(100, 100)

	# Pool: a body spawned in the clinic is a crawler; released and spawned in a plain zone it is a walker again.
	var clinic := pop.zone(&"xs_clinic")
	var cp := NavigationServer3D.map_get_closest_point(map, clinic.global_position)
	var a := pop.spawn_at(cp, &"xs_clinic")
	var was_crawler := a.infected_settings().variant_id == &"crawler" and a.body_height() < 0.85 and is_equal_approx(a.health.value_max, 60.0)
	pop.despawn(a) if pop.has_method("despawn") else pop.pool.release(a)
	await frames(2)
	var lot := pop.zone(&"xs_lot")
	var bdy := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, lot.global_position), &"xs_lot")
	check(was_crawler and bdy.infected_settings().variant_id == &"walker" and absf(bdy.body_height() - 1.7) < 0.05 and is_equal_approx(bdy.health.value_current, 100.0),
		"a clinic spawn is a crawler; a pooled body spawned in the parking lot is a walker again (same body: %s)" % [a == bdy])

	# District placement.
	var by := {}
	for z in pop.zones:
		by[String(z.zone_id)] = String(z.settings.variant_id) if z.settings else "walker"
	check(by.xs_lane_b_west == "runner" and by.xs_arcade == "brute" and by.xs_clinic == "crawler" and by.xs_lot == "walker" and by.xs_store == "walker",
		"Xinyi South: runners on Lane B west, a brute on the Xinyi Rd arcade, crawlers in the clinic, walkers elsewhere %s" % [by])
