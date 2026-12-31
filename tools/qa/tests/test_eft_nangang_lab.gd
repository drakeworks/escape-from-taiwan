extends "res://tools/qa/test_case.gd"
## WP-076 stage 5a: Penglai Biotech's Nangang lab, east of Songren Road.
## - Built in Taipei on its own block: no generic buildings, no street trees or lamps in front of the gates,
##   no site surface under the compound.
## - Solid underfoot in the yard, the lobby, the labs, the hall, the apron and upstairs (records, Victor
##   Tsai's office).
## - The navigation mesh goes from Songren Road's pavement through the main gate to the lobby, the labs,
##   the bioreactor hall and up the stair to records and the office; out by the dock gate and the breach.
## - Loot and infected zones on Xinyi South's budget; every sign's characters are in the sign font.
## - Eight guards with save ids; a guard this game has killed is not placed again.
## - The guards watch the street but fight only in the compound (territory), or once hurt by the player.
## - The three story props set their flags.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const G := NangangLab.G
const L1 := NangangLab.L1


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var lab := region.lab
	check(lab != null and lab.is_inside_tree(), "the lab is built")
	if lab == null:
		return
	var neighbours := region.find_child("Neighbours", true, false)
	var in_block := 0
	for sv in neighbours.get("generic_solids"):
		var c : Vector3 = sv[0]
		var hs : Vector3 = sv[1] * 0.5
		if Rect2(c.x - hs.x, c.z - hs.z, hs.x * 2.0, hs.z * 2.0).intersects(NangangLab.BLOCK):
			in_block += 1
	var site := region.find_child("Site", true, false)
	var trees_in := 0
	for tr in site.get("_trees") + site.get("_lamps"):
		for r in NangangLab.CLEAR:
			if (r as Rect2).has_point(Vector2(tr.origin.x, tr.origin.z)):
				trees_in += 1
	check(T101SiteBuilder.cap_holes.has(NangangLab.AREA) and in_block == 0 and trees_in == 0,
		"on its own block (%d generic buildings; %d trees or lamps in front of the gates)" % [in_block, trees_in])

	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var bad : Array[String] = []
	for f in [["the yard", Vector3(400.0, 0, -15.0), G], ["the gate", Vector3(346.0, 0, -25.0), G], ["the lobby", Vector3(388.0, 0, -52.0), G],
			["lab A", Vector3(406.0, 0, -69.0), G], ["the corridor", Vector3(420.0, 0, -63.0), G], ["the packing room", Vector3(427.0, 0, -56.0), G],
			["the hall", Vector3(441.0, 0, -60.0), G], ["the apron", Vector3(427.0, 0, -40.0), G], ["the breach", Vector3(457.0, 0, -95.0), G],
			["the upper corridor", Vector3(420.0, 0, -63.0), L1], ["records", Vector3(403.0, 0, -71.0), L1], ["the office", Vector3(431.0, 0, -72.0), L1]]:
		var top : float = f[2] + 3.0
		var q := PhysicsRayQueryParameters3D.create(Vector3(f[1].x, top, f[1].z), Vector3(f[1].x, f[2] - 1.0, f[1].z))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - f[2]) > 0.1:
			bad.append("%s (%s)" % [f[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	check(bad.is_empty(), "solid underfoot in the yard, the building and upstairs: %s" % [bad])
	# WP-238: Victor Tsai's office and the isolation room are furnished like the others (they were halls with a desk, or three gurneys).
	var isolated := lab.street.taken(Rect2(416.0, -82.0, 12.0, 17.0), G).size()
	var office := lab.street.taken(Rect2(424.0, -82.0, 14.0, 17.0), L1).size()
	check(isolated >= 20 and office >= 16, "furnished: the isolation room (%d things), Victor Tsai's office (%d)" % [isolated, office])

	if !lab.navigation.is_baked:
		await lab.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var start := Vector3(333.0, G, -25.0)   # Songren Road's pavement, outside the main gate
	var reach := []
	for goal in [["the lobby", Vector3(388.0, G, -52.0)], ["lab A", Vector3(406.0, G, -70.0)], ["lab B", Vector3(406.0, G, -56.0)],
			["the packing room", Vector3(427.0, G, -52.0)], ["the bioreactor panel", Vector3(440.5, G, -57.0)], ["the apron", Vector3(427.0, G, -40.5)],
			["records (upstairs)", Vector3(403.0, L1, -72.6)], ["Victor Tsai's office", Vector3(431.0, L1, -74.6)], ["the open office", Vector3(427.0, L1, -50.0)],
			["the dock gate (outside)", Vector3(430.0, G, 47.0)], ["the breach (outside)", Vector3(457.0, G, -104.0)]]:
		var pth := NavigationServer3D.map_get_path(map, start, goal[1], true)
		var off := pth[pth.size() - 1].distance_to(goal[1]) if pth.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s (%.1f m off)" % [goal[0], off])
	check(reach.is_empty(), "the navigation mesh goes from Songren Road to the lobby, the labs, the hall, the apron, upstairs and out by the dock gate and the breach: %s" % [reach])

	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var ids := []
	for z in lab.zones:
		if xs and z.get_parent() == xs.population:
			ids.append(z.zone_id)
	check(lab.containers.size() == NangangLab.CONTAINERS.size() and ids.size() == NangangLab.SPAWN_ZONES.size(),
		"loot (%d containers) and infected zones on Xinyi South's budget: %s" % [lab.containers.size(), ids])

	var missing := []
	var data = JSON.parse_string(FileAccess.get_file_as_string(NangangLab.SIGNAGE))
	for s in data["signs"]:
		for ch in String(s.zh) + String(s.en):
			if ch != " " and ch != "\n" and !NangangLab.FONT.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	check(missing.is_empty() and lab.boards == data["signs"].size(), "%d signs hung, every character in the sign font: missing %s" % [lab.boards, missing])

	# The guards: eight, with save ids and the compound as their ground.
	await frames(5)
	var sids := []
	for g in lab.guards:
		if is_instance_valid(g) and g.save_id.begins_with("lab/") and g.territory.has_area():
			sids.append(g.save_id)
	check(sids.size() == NangangLab.GUARDS.size(), "%d guards placed with save ids and a territory: %s" % [sids.size(), sids])

	# Territory: seen on the street, watched; inside the gate, shot at.
	var gate_a : PenglaiGuard = null
	for g in lab.guards:
		if g.save_id == "lab/gate_a":
			gate_a = g
	gate_a.perception.light_override = 1.0
	place_player(p, Vector3(334.0, G + 0.9, -27.5), gate_a.global_position)
	var seen := await wait_until(func(): return gate_a.perception.can_see_target, 6.0)
	await seconds(2.0)
	var calm := gate_a.current_mode() != "COMBAT"
	place_player(p, Vector3(347.5, G + 0.9, -25.0), gate_a.global_position)
	var fights := await wait_until(func(): return gate_a.current_mode() == "COMBAT", 6.0)
	check(seen and calm and fights, "a gate guard sees the player on Songren Road (%s) and only watches (%s); inside the gate, it fights (%s)" % [seen, calm, fights])
	place_player(p, Vector3(300.0, G + 0.9, -25.0), Vector3(280.0, G, -25.0))

	# A guard killed in this game is not placed again.
	for g in lab.guards:
		if is_instance_valid(g):
			g.queue_free()
	lab.guards.clear()
	await frames(3)
	get_node(^"/root/MissionManager").set_flag("penglai_dead_lab/gate_a", true)
	lab._place_guards()
	await frames(3)
	var names := lab.guards.map(func(g): return g.save_id)
	check(lab.guards.size() == NangangLab.GUARDS.size() - 1 and !names.has("lab/gate_a"),
		"a guard killed in this game is not placed again (%d placed; gate_a %s)" % [lab.guards.size(), "missing" if !names.has("lab/gate_a") else "back"])

	# The story's props.
	var flags := []
	for pr in lab.props:
		(pr.get("action") as Callable).call(null)
	var mm := get_node(^"/root/MissionManager")
	for f in ["a2_evidence_3", "a2_victor_seen", "a2_pb7c_seen"]:
		if mm.get_flag(f):
			flags.append(f)
	check(flags.size() == 3, "the trial schedule, the laptop and the bioreactor panel set their flags: %s" % [flags])

	for g in lab.guards:
		g.queue_free()
	lab.guards.clear()
	p.global_position = Vector3(403.0, L1 + 1.3, -71.0)
	await frames(40)
	check(p.is_on_floor() and absf(p.global_position.y - 1.0 - L1) < 0.4, "the player stands in records upstairs (y %.2f)" % p.global_position.y)
