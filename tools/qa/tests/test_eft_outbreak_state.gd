extends "res://tools/qa/test_case.gd"
## WP-047: the Taipei region in its outbreak state; story barricades; free roam open; showcase unchanged.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SHOWCASE := "res://taipei101/scenes/taipei101.tscn"


func _walk_into(p: CharacterBody3D, from: Vector3, target: Vector3, secs: float) -> void:
	place_player(p, from, target)
	await wait_until(func(): return p.is_on_floor(), 2.0)
	place_player(p, p.global_position, target)
	press("forward")
	await seconds(secs)
	release("forward")
	await frames(5)


func run() -> void:
	# ---------------------------------------------------------------- story mode
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 60.0) as TaipeiRegion
	await frames(30)
	check(region.outbreak, "Taipei region has the outbreak flag")
	var life := get_tree().get_first_node_in_group(&"t101_life") as T101Life
	check(life.outbreak and life.walker_groups.is_empty() and life._lanes.is_empty(), "no pedestrians or moving traffic")
	check(life.find_children("Traffic_*", "", false, false).is_empty(), "no traffic meshes")
	check(life.find_children("Parked_*", "", false, false).size() > 0, "parked cars remain")
	var site := get_tree().root.find_children("*", "T101SiteBuilder", true, false)[0] as T101SiteBuilder
	check(life._lamp_positions.size() > 0 and life._lamp_positions.size() < site.lamp_positions.size() * 0.3,
		"most street lamps dark (%d of %d work)" % [life._lamp_positions.size(), site.lamp_positions.size()])
	var amber_or_dark := true
	for i in life._signal_heads.size():
		var c := life._signal_mm.get_instance_color(i)
		if c.g > c.r: # green
			amber_or_dark = false
	check(life._signal_heads.size() > 0 and amber_or_dark, "traffic signals flash amber (no green)")

	var lighting := get_tree().get_first_node_in_group(&"t101_lighting") as T101Lighting
	lighting.apply_time_preset("night")
	await frames(3)
	check(lighting.outbreak and is_equal_approx(lighting.applied_lit_scale, lighting.outbreak_lit_scale),
		"few lit windows (lit scale %.2f)" % lighting.applied_lit_scale)
	check(lighting.applied_wash_energy > 0.0 and lighting.applied_crown_energy > 0.0, "the outbreak has just happened: the tower is still floodlit, with its crown colour (D-091)")
	lighting.apply_time_preset("day")

	var d := region.dressing
	check(d != null and d.car_transforms.size() > 20, "abandoned cars placed (%d)" % (d.car_transforms.size() if d else 0))
	var in_excl := 0
	for t in d.car_transforms:
		if d._excluded(t.origin):
			in_excl += 1
	check(in_excl == 0, "Xinyi South frontage kept clear for WP-032")
	var space := region.get_world_3d().direct_space_state
	var car : Vector3 = d.car_transforms[0].origin
	var hit : Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(car + Vector3(0, 10, 0), car + Vector3(0, -1, 0)))
	check(!hit.is_empty() and hit.position.y > 1.0, "abandoned cars have collision")
	check(d.find_children("FallenScooters_*", "", false, false).size() >= 1 and ["LitterBags", "LitterBoxes", "LitterCases", "LitterPaper"].all(func(k: String) -> bool: return !d.find_children(k + "_*", "", false, false).is_empty()),
		"scooters and litter present (the scooters in cells since WP-096)")

	# Barricades block every entrance but the lobby (WP-048) and explain themselves.
	check(d.barricade_bodies.size() == TaipeiOutbreakDressing.ENTRANCES.size() - TaipeiRegion.OPEN_ENTRANCES.size() and TaipeiRegion.OPEN_ENTRANCES == [&"tower_south"]
		and d.get_node_or_null("Barricade_tower_south") == null, "every entrance but the tower lobby's south door is barricaded in story mode")
	var p := find_player() as CharacterBody3D
	var pic := (p as PlayerController).player_interaction_component
	var hints := []
	pic.hint_prompt.connect(func(_i, t): hints.append(t))
	for e in TaipeiOutbreakDressing.ENTRANCES:
		var out : Vector3 = e.out
		var door := Vector3(e.pos.x, 0.0, e.pos.z)
		var outside_y := 0.0 if e.id == "car_ramp" else T101SiteLayout.SIDEWALK_HEIGHT
		var from := door + out * 6.0 + Vector3(0, outside_y + 0.9, 0)
		if StringName(e.id) in TaipeiRegion.OPEN_ENTRANCES:
			await _walk_into(p, from, door - out * 3.0 + Vector3(0, outside_y + 0.9, 0), 4.0)
			var inside := (p.global_position - door).dot(out)
			check(inside < 0.0, "%s: open in story mode, the player walks into the lobby (%.2f m inside)" % [e.id, -inside])
			continue
		await _walk_into(p, from, door + Vector3(0, outside_y + 0.9, 0), 3.0)
		var side := (p.global_position - door).dot(out)
		check(side > 0.3 and side < 2.0, "%s: player stopped at the barricade (%.2f m outside)" % [e.id, side])
		# Prompt + hint.
		place_player(p, p.global_position, door + Vector3(0, 1.5, 0))
		await frames(6)
		hints.clear()
		tap("interact")
		await frames(3)
		check(pic.object_detected and TaipeiOutbreakDressing.BARRICADE_HINT in hints, "%s: barricade prompt and hint" % e.id)

	# ---------------------------------------------------------------- free roam: open
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var old_id := region.get_instance_id()   # a lambda must not capture a node that gets freed
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return !is_instance_id_valid(old_id) and get_tree().current_scene is TaipeiRegion, 60.0)
	region = get_tree().current_scene as TaipeiRegion
	await frames(30)
	check(region.dressing != null and region.dressing.barricade_bodies.is_empty(), "free roam: outbreak dressing without barricades")
	p = find_player() as CharacterBody3D
	await _walk_into(p, Vector3(44, 0.9 + T101SiteLayout.SIDEWALK_HEIGHT, 0), Vector3(20, 1.05, 0), 4.0)
	check(p.global_position.x < 32.0, "free roam: the tower east door is open (x %.1f)" % p.global_position.x)
	GameMode.set_mode(GameMode.Mode.STORY)

	# ---------------------------------------------------------------- showcase unchanged
	var show := await open_scene(SHOWCASE)
	await frames(30)
	var slife := get_tree().get_first_node_in_group(&"t101_life") as T101Life
	check(!(show as T101World).outbreak and !slife.outbreak and slife.walker_groups.size() > 0 and slife._lanes.size() > 0,
		"showcase keeps pedestrians and traffic")
	var slight := get_tree().get_first_node_in_group(&"t101_lighting") as T101Lighting
	check(!slight.outbreak and slight.applied_lit_scale == 1.0 and slight.applied_wash_energy > 0.0, "showcase lighting unchanged (full lit share, floodlit)")
