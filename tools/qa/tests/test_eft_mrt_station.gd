extends "res://tools/qa/test_case.gd"
## WP-072 stage 1: Songshou MRT station under Xinyi Road. Built in Taipei; the pavement opens over the
## entrance stair; the passage, concourse, stair and platform are solid where expected; the navigation
## mesh links the street entrance to the platform; loot, infected zones (on Xinyi South's budget), the
## dark ambient and the emergency lights; the player can stand on the platform.
## Stage 2: the west tunnel (track bed, walkways, cross-passages, the staff ramp, the maintenance room) and
## the train's inside are solid; the navigation mesh reaches the flood gates, into the train and into the
## maintenance room, and through the train by its gangways; the crew's log and the gate controls set their story flags; the player can stand in
## the train.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var st := region.mrt_station
	check(st != null and st.is_inside_tree() and T101SiteBuilder.ground_holes.size() == 1, "Songshou station is built under Xinyi Road")
	if st == null:
		return
	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state

	# Solid where the station is walked on (ray down from above each level).
	var probes := [
		["outside the entrance: the pavement", Vector3(-185.0, 3.0, 108.0), MrtStation.PAVE],
		["the entrance stair, half way down (under the canopy)", Vector3(-185.0, 2.5, 101.0), MrtStation.floor_at(-185.0, 101.0)],
		["the passage", Vector3(-185.0, -2.0, 92.0), MrtStation.CON_FLOOR],
		["the concourse", Vector3(-210.0, -2.0, 66.0), MrtStation.CON_FLOOR],
		["the stair to the platform", Vector3(-195.0, -2.0, 74.5), lerpf(MrtStation.PLAT_FLOOR, MrtStation.CON_FLOOR, 0.5)],
		["the platform", Vector3(-225.0, -7.0, 75.0), MrtStation.PLAT_FLOOR],
		["the track bed", Vector3(-225.0, -8.0, 66.0), MrtStation.TRACK_BED],
		["the staff ramp, half way down", Vector3(-252.85, -10.0, 75.0), lerpf(MrtStation.TRACK_BED, MrtStation.PLAT_FLOOR, 0.5)],
		["the first cross-passage", Vector3(-256.7, -10.0, 72.0), MrtStation.TRACK_BED],
		["the north walkway", Vector3(-400.0, -9.0, 63.5), MrtStation.TRACK_BED + MrtStation.WALKWAY_H],
		["the south tube by the gate", Vector3(-512.0, -9.0, 83.75), MrtStation.TRACK_BED],
		["the maintenance room", Vector3(-345.0, -10.0, 75.0), MrtStation.TRACK_BED],
		["inside the train", Vector3(-209.0, -10.5, MrtStation.RAIL_Z[1]), MrtStation.PLAT_FLOOR],
	]
	var bad : Array[String] = []
	for pr in probes:
		var q := PhysicsRayQueryParameters3D.create(pr[1], pr[1] - Vector3(0, 12.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - float(pr[2])) > 0.35:
			bad.append("%s (%s)" % [pr[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	check(bad.is_empty(), "the pavement opens over the stair, and every level is solid where it should be: %s" % [bad])

	# Navigation: from the street entrance down to the platform, and along it.
	if !st.navigation.is_baked:
		await st.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var from := Vector3(-185.0, MrtStation.PAVE, 105.0)
	var to := Vector3(-235.0, MrtStation.PLAT_FLOOR, 75.0)
	# (the pavement is the street's ground now, the stair the station's: WP-250, over from one to the other as an infected goes)
	var over := (get_tree().current_scene as TaipeiRegion).streets.over(from, to)
	check(over.size() == 2 and over[0].distance_to(from) < 4.0, "a way over from the pavement to the station's ground right there (%s)" % over)
	var path := NavigationServer3D.map_get_path(map, over[1] if over.size() == 2 else from, to, true)
	var ok := path.size() > 2 and path[path.size() - 1].distance_to(to) < 1.5
	check(ok, "the navigation mesh links the street entrance to the far end of the platform (%d points, ends %.1f m off)"
		% [path.size(), path[path.size() - 1].distance_to(to) if path.size() > 0 else -1.0])

	# Stage 2: on along the west tunnel to the flood gates, into the train, into the maintenance room.
	var reach := []
	for goal in [["the flood gates", Vector3(MrtStation.WEST_END + 4.0, MrtStation.TRACK_BED, 66.25)],
			["the far end of the south tube", Vector3(MrtStation.WEST_END + 4.0, MrtStation.TRACK_BED, 83.75)],
			["inside the train", Vector3(-209.0, MrtStation.PLAT_FLOOR, MrtStation.RAIL_Z[1])],
			["the maintenance room", Vector3(-345.0, MrtStation.TRACK_BED, 75.0)]]:
		var pth := NavigationServer3D.map_get_path(map, to, goal[1], true)
		var off := pth[pth.size() - 1].distance_to(goal[1]) if pth.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s (%.1f m off)" % [goal[0], off])
	check(reach.is_empty(), "the navigation mesh goes on from the platform to the gates, into the train and the maintenance room: %s" % [reach])
	var through := NavigationServer3D.map_get_path(map, Vector3(-230.0, MrtStation.PLAT_FLOOR, MrtStation.RAIL_Z[1]), Vector3(-165.0, MrtStation.PLAT_FLOOR, MrtStation.RAIL_Z[1]), true)
	var inside := through.size() > 1 and through[through.size() - 1].distance_to(Vector3(-165.0, MrtStation.PLAT_FLOOR, MrtStation.RAIL_Z[1])) < 1.5
	for pt in through:
		inside = inside and pt.z > MrtStation.RAIL_Z[1] - MrtStation.CAR_W * 0.5
	check(inside, "through the train from the first car to the last by the gangways (%d points)" % through.size())

	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var zone_ids := []
	for z in st.zones:
		if is_instance_valid(z) and z.get_parent() == xs.population:
			zone_ids.append(z.zone_id)
	check(st.containers.size() == MrtStation.CONTAINERS.size() and zone_ids.size() == MrtStation.SPAWN_ZONES.size(),
		"loot (%d containers) and infected zones on Xinyi South's budget: %s" % [st.containers.size(), zone_ids])
	check(st.probe and st.probe.ambient_mode == ReflectionProbe.AMBIENT_COLOR and st.probe.ambient_color.v < 0.1 and st.lights.size() >= 15,
		"dark down there: its own dim ambient light and %d emergency lights" % st.lights.size())

	p.global_position = st.get_node("MrtPlatform").global_position + Vector3(0, 1.2, 0)
	await frames(40)
	check(p.is_on_floor() and absf(p.global_position.y - 1.0 - MrtStation.PLAT_FLOOR) < 0.4,
		"the player stands on the platform (y %.2f)" % p.global_position.y)
	p.global_position = st.get_node("MrtTrain").global_position + Vector3(0, 1.2, 0)
	await frames(40)
	check(p.is_on_floor() and absf(p.global_position.y - 1.0 - MrtStation.PLAT_FLOOR) < 0.4,
		"the player stands inside the train (y %.2f)" % p.global_position.y)

	var mm := get_node("/root/MissionManager")
	for pr in st.props:
		pr.interact(null)
	check(st.props.size() == 4 and mm.get_flag("mrt_log_read") and mm.get_flag("mrt_gate_seen"),
		"the crew's log and the flood gate controls can be used (flags set)")
	check(Act1Director.ESCAPE.distance_to(Vector3(-185.0, MrtStation.PAVE, MrtStation.ENTRANCE.end.y + 2.0)) < 0.6,
		"Act 1's escape ends at the station's entrance")
