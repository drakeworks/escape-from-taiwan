extends "res://tools/qa/test_case.gd"
## WP-076 stage 2: DJ Lulu's studio on No. 9's top floor.
## - The studio: a floor to stand on, its door open off the top landing, glazed windows on the lane, the desk,
##   the records, the lamps; the generator and the aerial on the roof; the cat (petting it sets a flag).
## - The navigation mesh goes from the lane up the stair into the studio.
## - The story: after the tunnels, Lulu at her desk; 'Midnight Taipei': the meeting, Dr. Lin stays, the lead
##   to the night market; the mission done.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var a := region.anhe
	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var mm := get_node("/root/MissionManager")
	var y0 : float = AnheLanes.walkup_levels(4)[3]
	var roof : float = AnheLanes.walkup_levels(4)[4]

	var bad := []
	for f in [["the studio's floor", Vector3(-617.0, y0, 166.0)], ["by the door", Vector3(-620.3, y0, 159.4)], ["the roof by the aerial", Vector3(-616.0, roof, 168.5)]]:
		var at : Vector3 = f[1]
		var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 1.5, 0), at - Vector3(0, 1.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - at.y) > 0.1:
			bad.append("%s (%s)" % [f[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	var win := PhysicsRayQueryParameters3D.create(Vector3(-617.9, y0 + 1.6, 160.0), Vector3(-617.9, y0 + 1.6, 156.0))
	win.exclude = [p.get_rid()]
	var wh := space.intersect_ray(win)
	var door := PhysicsRayQueryParameters3D.create(Vector3(-622.2, y0 + 1.2, 159.4), Vector3(-619.5, y0 + 1.2, 159.4))
	door.exclude = [p.get_rid()]
	var dh := space.intersect_ray(door)
	check(bad.is_empty() and !wh.is_empty() and absf(wh.position.z - 158.11) < 0.1 and dh.is_empty(),
		"the studio: a floor, glass in its windows (%s), its door open off the landing (%s); the roof by the aerial: %s" % [wh.get("position"), dh.get("position"), bad])
	check(a.studio_lights.size() == 2 and a.cat != null and a.find_child("TailPivot", true, false) != null, "the studio's lamps and the cat")

	if !a.navigation.is_baked:
		await a.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var goal := Vector3(-617.0, y0, 166.0)
	var pth := NavigationServer3D.map_get_path(map, Vector3(-624.3, AnheLanes.G, 154.5), goal, true)
	var off := pth[pth.size() - 1].distance_to(goal) if pth.size() > 0 else 99.0
	check(off < 1.5, "the navigation mesh goes from the lane up the stair into the studio (%.1f m off)" % off)

	a.cat.interact(null)
	check(mm.get_flag("a2_cat_petted", false), "the cat can be petted (it does not like it)")

	# The story: after the tunnels.
	for f in ["a1_prologue_done", "a1_home", "a1_fever_done", "a1_morning_done", "a1_hui_met", "a1_hui_home",
			"a1_kao_pills_done", "a1_rage_done", "a1_tower_done", "a1_radio_done", "a1_done", "a2_daan_done", "a2_broadcast"]:
		mm.set_flag(f, true)
	p.global_position = Act2Director.LIN_HALL + Vector3(0, 1.0, -0.8)
	await frames(10)
	var d := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	d.evaluate()
	await wait_until(func(): return d.stage == "studio", 20.0)
	check(d.stage == "studio" and mm.is_active(Act2Director.MISSION_STUDIO) and d.lulu != null and is_instance_valid(d.lulu)
			and d.lulu.global_position.distance_to(Vector3(AnheLanes.STUDIO.end.x - 1.35, y0, AnheLanes.STUDIO_DESK_Z + 0.4)) < 1.0 and d.dr_lin != null,
		"after the tunnels: 'Midnight Taipei'; Lulu at her desk; Dr. Lin with Zhen")
	p.global_position = Vector3(-618.0, y0 + 1.0, 163.0)
	await wait_until(func(): return d.stage == "studio_done", 40.0)
	var order := ["a2_studio.01", "a2_studio.02", "a2_studio.03", "a2_studio.04", "a2_studio.05", "a2_studio.06", "a2_studio.07",
		"a2_studio.10", "a2_studio.11", "a2_studio.08", "a2_studio.09"]
	var said_all := true
	for id in order:
		if !d.spoken.has(id):
			said_all = false
	check(said_all and d.spoken.find("a2_studio.07") < d.spoken.find("a2_studio.10") and d.spoken.find("a2_studio.11") < d.spoken.find("a2_studio.08"),
		"the meeting: Lulu, the ships at Keelung, Dr. Lin stays, the nurse at the night market (%s)" % [d.spoken])
	var call := ["a2_victor_call.01", "phone_victor.01", "a2_victor_call.02", "phone_victor.02", "a2_victor_call.03", "a2_victor_call.04", "a2_victor_call.05"]
	await wait_until(func(): return mm.get_flag("a2_victor_called", false), 20.0)
	check(d.spoken.slice(-7) == call, "WP-213: the red lamp: Victor's first call (%s)" % [d.spoken.slice(-7)])
	check(mm.is_completed(Act2Director.MISSION_STUDIO) and mm.get_flag("a2_studio_done", false) and mm.get_flag("a2_market_lead", false),
		"'Midnight Taipei' is done; the lead to the night market is set")
	await wait_until(func(): return d.dr_lin != null and Vector2(d.dr_lin.global_position.x - Act2Director._studio_floor(AnheLanes.STUDIO_COT + Vector3(0.9, 0.0, -1.7)).x, d.dr_lin.global_position.z - Act2Director._studio_floor(AnheLanes.STUDIO_COT + Vector3(0.9, 0.0, -1.7)).z).length() < 1.5, 15.0)
	var cot := Act2Director._studio_floor(AnheLanes.STUDIO_COT + Vector3(0.9, 0.0, -1.7))
	check(d.dr_lin != null and Vector2(d.dr_lin.global_position.x - cot.x, d.dr_lin.global_position.z - cot.z).length() < 2.5,
		"Dr. Lin stays at the studio, by her camp bed (%s)" % [d.dr_lin.global_position if d.dr_lin else "none"])
	var voiced := true
	for i in range(8, 12):
		if VoiceLibrary.stream("a2_studio.%02d" % i) == null:
			voiced = false
	check(voiced, "the four new lines are voiced")
	StorySequence.fast = false
