extends "res://tools/qa/test_case.gd"
## WP-144 stage 1: Penglai Security guards, the game's first human enemy.
## - A guard: the guard model with its rifle (the other weapons hidden), 120 health, hit zones, registered
##   as penglai. It holds its post.
## - A noise: it goes to look, then back to its post.
## - The player in sight: it fights; radios a guard in range that cannot see the player; bursts of shots
##   that hit and hurt the player; each shot a gunshot noise. Accuracy falls with distance and darkness.
## - Out of sight: no shots through walls; it pushes to the last known position, searches, goes back.
## - Shot: a head hit counts triple; dead, it drops ammunition and stops.
## - Free roam: it never fights.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)
const FAR := Vector3(-18.0, 10.3, 156.05)   # the safehouse balcony: out of sight

var p : EFTPlayer


func _guard(at: Vector3, s: InfectedSettings) -> PenglaiGuard:
	var g := (load("res://game/characters/penglai/penglai_guard.tscn") as PackedScene).instantiate() as PenglaiGuard
	g.settings = s
	g.post_facing = Vector3(0, 0, -1)
	get_tree().current_scene.add_child(g)
	g.global_position = at
	return g


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	place_player(p, FAR, FAR + Vector3(0, 0, -5))
	var s := (load("res://game/characters/penglai/guard_senses.tres") as InfectedSettings).duplicate() as InfectedSettings
	s.search_time = 4.0
	s.investigate_linger = 1.5
	var g := _guard(SPOT, s)
	var g2 := _guard(SPOT + Vector3(16.0, 0, 4.0), s)
	await seconds(1.5)
	g.perception.light_override = 1.0
	g2.perception.light_override = 1.0
	var vis := g.humanoid.visual.model
	var rifle := vis.find_child("Rifle", true, false) as Node3D if vis else null
	var pistol := vis.find_child("Pistol", true, false) as Node3D if vis else null
	check(g.humanoid.catalog_id == &"character.penglai_guard" and rifle != null and rifle.is_visible_in_tree() and (pistol == null or !pistol.is_visible_in_tree())
			and g.health.value_max == 120.0 and g.hit_zones.size() >= 3 and EntityRegistry.is_registered(g, &"penglai"),
		"a guard: its model with a rifle (others hidden), 120 health, %d hit zones, registered" % g.hit_zones.size())
	check(g.current_mode() == "POST" and g.global_position.distance_to(SPOT) < 1.0, "it holds its post (%s)" % g.current_mode())

	# A noise: it goes to look, then back.
	NoiseSystem.emit_noise(SPOT + Vector3(0, 0.5, -9.0), 20.0, 0.8, NoiseEvent.Type.IMPACT, null)
	var looked := await wait_until(func(): return g.current_mode() == "INVESTIGATE" and g.is_moving, 10.0)
	var back := await wait_until(func(): return g.current_mode() == "POST", 45.0)
	check(looked and back, "a noise: it goes to look (%s), then back to its post (%s)" % [looked, back])

	# The player in sight: combat, the radio, shots that hit.
	g.base_accuracy = 0.95
	g2.base_accuracy = 0.95
	var noises := [0]
	NoiseSystem.noise_emitted.connect(func(e: NoiseEvent): if e.type == NoiseEvent.Type.GUNSHOT: noises[0] += 1)
	var hp0 := float(p.get_node("HealthAttribute").value_current)
	# Back at its post and facing its watch (slow under load: game time lags the clock).
	await wait_until(func(): return g.current_mode() == "POST" and !g.is_moving and g.perception.forward().dot(Vector3(0, 0, -1)) > 0.9, 20.0)
	place_player(p, SPOT + Vector3(0, 0.9, -13.0), SPOT)
	var fought := await wait_until(func(): return g.current_mode() == "COMBAT", 12.0)
	var radioed := await wait_until(func(): return g2.current_mode() == "COMBAT", 8.0)
	var shot := await wait_until(func(): return g.hits >= 2, 20.0)
	var hp1 := float(p.get_node("HealthAttribute").value_current)
	check(fought and radioed and shot and hp1 < hp0 and noises[0] >= g.shots,
		"in sight: it fights (%s) and radios the other guard (%s); %d shots, %d hits, the player hurt (%.0f -> %.0f); a gunshot noise each (%d)" % [fought, radioed, g.shots, g.hits, hp0, hp1, noises[0]])
	var near := g.hit_chance(p, 5.0)
	var far := g.hit_chance(p, 35.0)
	g.perception.light_override = 0.0
	var dark := g.hit_chance(p, 5.0)
	g.perception.light_override = 1.0
	check(far < near and dark < near, "accuracy falls with distance and darkness (%.2f near, %.2f far, %.2f in the dark)" % [near, far, dark])

	# Out of sight: no shots through walls; it pushes, searches, goes back.
	g2.queue_free()
	var sh = get_tree().current_scene.find_child("XinyiSouth", true, false).get("safehouse")
	var hide : Vector3 = sh.flat_point(2.0, 2.0, 1.0)   # inside the safehouse flat: walls all round
	place_player(p, hide, hide + Vector3(0, 0, -1))
	await frames(5)
	var n_out := g.shots
	var pushed := await wait_until(func(): return g.is_moving or g.current_mode() == "SEARCH", 12.0)
	var searched := await wait_until(func(): return g.current_mode() == "SEARCH", 45.0)
	var returned := await wait_until(func(): return g.current_mode() == "POST", 45.0)
	check(g.shots <= n_out + 1 and pushed and searched and returned,
		"out of sight: no shots through walls (%d after); it pushes (%s), searches (%s) and goes back to its post (%s)" % [g.shots - n_out, pushed, searched, returned])

	# Shot: the head triples bullets; dead, it drops ammunition.
	var head : Area3D = null
	for z in g.hit_zones:
		if String(z.name) == "HitZone_head":
			head = z
	var before := g.health.value_current
	Damageable.deal(head, DamageInfo.new(20.0, DamageInfo.Type.BULLET, p))
	var head_dmg := before - g.health.value_current
	var died := [false]
	g.guard_died.connect(func(_x): died[0] = true)
	Damageable.deal(g, DamageInfo.new(500.0, DamageInfo.Type.BULLET, p))
	await frames(10)
	var ammo := 0
	for n in get_tree().current_scene.get_children():
		if n is Node3D and String(n.name).to_lower().contains("pickup") and (n as Node3D).global_position.distance_to(g.global_position) < 2.0:
			ammo += 1
	check(absf(head_dmg - 60.0) < 0.5 and died[0] and g.current_mode() == "DEAD" and g.collision_layer == 0 and ammo >= 1,
		"a head shot counts triple (%.0f); dead, it stops and drops what it carried (%d pickups)" % [head_dmg, ammo])

	# Free roam: never fights.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var g3 := _guard(SPOT + Vector3(2.0, 0, 0), s)
	await seconds(1.0)
	place_player(p, SPOT + Vector3(0, 0.9, -10.0), SPOT)
	await seconds(3.0)
	check(g3.current_mode() != "COMBAT" and g3.shots == 0, "free roam: a guard never fights (%s)" % g3.current_mode())
	GameMode.set_mode(GameMode.Mode.STORY)
	g3.queue_free()
