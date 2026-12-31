extends "res://tools/qa/test_case.gd"
## WP-082 stage 4c: the runway (Act4Songshan, RunwayRaid, mission a4_runway; D-151).
## - The plane repaired: "Clear the Runway" begun; four wrecks on runway 10/28; Amy won't go before they are gone.
## - Each wreck pushed onto the grass north of the runway; the four: the runway clear end to end (a ray down it).
## - The hold: three waves of 4, 6 and 8 infected come for the plane while it taxis; when the last is down it waits at
##   runway 10's threshold, nose east; Amy and the departure post beside it; the mission done; with two drums of
##   avgas the plane route is ready.
## - At its real speed the plane taxis out of the hangar toward the taxiway, turning.
## - Loads: during the hold, the plane back in the hangar, the wrecks where they were pushed; after it, the plane at
##   the threshold and nothing begun again.

const SONGSHAN := "res://game/world/regions/songshan/songshan_region.tscn"
const REPAIRED := ["a1_done", "a2_done", "a3_amy_met", "a3_fireworks_done", "a3_authority_done", "a3_fei_met", "a3_done",
	"a4_papers_done", "a4_freighter_done", "a4_pump_done", "a4_stay_done",
	"a4_amy_hangar", "a4_avgas", "a4_cage_open", "a4_plane_repaired", "a4_plane_done"]
const PUSHED := ["a4_wreck_0", "a4_wreck_1", "a4_wreck_2", "a4_wreck_3", "a4_runway_wreckage"]

var mm : Node


func _load(flags: Array) -> Act4Songshan:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(SONGSHAN)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	await wait_for_scene("SongshanRegion", 120.0)
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for f in flags:
		mm.set_flag(f, true)
	var d := get_tree().get_first_node_in_group(&"act4_songshan") as Act4Songshan
	d.evaluate()
	await wait_until(func(): return d.stage != "" and d.stage != "waiting", 10.0)
	return d


func _kill(list: Array) -> void:
	for inf in list:
		if is_instance_valid(inf) and !inf.is_dead:
			inf.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))


func run() -> void:
	mm = get_node("/root/MissionManager")
	var routes := get_node("/root/Routes")
	StorySequence.fast = true
	Damageable.god_mode = true
	Act4Songshan.auto_run = false

	var d := await _load(REPAIRED)
	var on_runway := 0
	for w in d.wrecks:
		var r := SongshanRegion.RUNWAY
		if w.global_position.z > r.position.y and w.global_position.z < r.end.y:
			on_runway += 1
	d.repair()
	await frames(5)
	check(mm.is_active(Act4Songshan.RUNWAY_MISSION) and on_runway == 4 and d.stage == "repaired" and d.raid == null,
		"the plane repaired: 'Clear the Runway' begun; four wrecks on the runway; Amy won't taxi yet")

	var p := StoryKit.player(get_tree()) as Node3D
	var space := p.get_world_3d().direct_space_state
	var down_runway := func() -> Array:
		var hits := []
		for z in [-104.0, -100.0, -96.0, -92.0]:
			var q := PhysicsRayQueryParameters3D.create(Vector3(-255.0, 0.8, z), Vector3(255.0, 0.8, z))
			q.exclude = [p.get_rid()]
			var h := space.intersect_ray(q)
			if !h.is_empty():
				hits.append("%s at z %.0f" % [h.collider.name, z])
		return hits
	var before : Array = down_runway.call()
	for i in 4:
		if i == Act4Songshan.CATERING:   # WP-212: somebody is in it; the door first
			var shut : bool = String(d.wrecks[i].get("interaction_text")).begins_with("Open")
			d.push_wreck(null, i)
			await wait_until(func(): return mm.get_flag("a4_hao_found", false), 15.0)
			check(shut and mm.get_flag("a4_hao_found", false) and !mm.get_flag("a4_wreck_3", false) and StoryKit.count(get_tree(), &"bento") == 2 and d.spoken.has("a4_hao.07")
					and String(d.wrecks[i].get("interaction_text")).begins_with("Push"), "the catering truck: the door first, and Hao, and two meals; then the truck")
		d.push_wreck(null, i)
	await frames(10)
	var off := 0
	for w in d.wrecks:
		if w.global_position.z < SongshanRegion.RUNWAY.position.y:
			off += 1
	var after : Array = down_runway.call()
	check(before.size() > 0 and off == 4 and after.is_empty() and mm.get_flag("a4_runway_wreckage", false) and String(d.engine.get("interaction_text")).contains("clear"),
		"the four wrecks pushed onto the grass; the runway clear end to end (before: %s; after: %s)" % [before, after])

	d.repair()
	await frames(5)
	var waves := []
	for w in 3:
		await wait_until(func(): return d.raid != null and d.raid.wave == w and d.raid.alive.size() > 0, 10.0)
		waves.append(d.raid.alive.size())
		_kill(d.raid.alive)
	await wait_until(func(): return mm.get_flag("a4_runway_cleared", false), 10.0)
	await frames(5)
	var pl := d.region.plane
	var nose := -pl.global_transform.basis.z
	StoryKit.give(get_tree(), &"avgas_drum", 2)
	check(waves == [4, 6, 8] and mm.get_flag("a4_runway_cleared", false) and pl.global_position.distance_to(RunwayRaid.THRESHOLD) < 0.5 and nose.x > 0.95
			and d.amy.visible and d.amy.global_position.distance_to(RunwayRaid.THRESHOLD) < 6.0 and d.region.departure.global_position.distance_to(RunwayRaid.THRESHOLD) < 10.0
			and mm.is_completed(Act4Songshan.RUNWAY_MISSION) and routes.is_ready(&"plane"),
		"the hold: waves %s; the plane at runway 10's threshold, nose east; Amy and the post beside it; the mission done; the plane route ready" % [waves])

	# A load during the hold.
	var d2 := await _load(REPAIRED + PUSHED)
	var pl2 := d2.region.plane
	var grass := 0
	for w in d2.wrecks:
		if w.global_position.z < SongshanRegion.RUNWAY.position.y:
			grass += 1
	check(pl2.global_position.distance_to(SongshanRegion.PLANE) < 0.5 and grass == 4 and d2.stage == "repaired" and String(d2.engine.get("interaction_text")).contains("clear"),
		"a load during the hold: the plane back in the hangar, the wrecks on the grass, Amy ready to go again")
	# At its real speed, Zhen by the hangar's door.
	place_player(StoryKit.player(get_tree()), Vector3(124.0, 0.5, -44.0), SongshanRegion.PLANE)
	await seconds(0.5)
	StorySequence.fast = false
	d2.hold()
	await seconds(4.0)
	var moved := pl2.global_position.distance_to(SongshanRegion.PLANE)
	var turned : bool = absf(pl2.rotation.y) < 0.2 or absf(pl2.rotation.y - PI * 0.5) < 0.2
	check(d2.raid.taxiing and moved > 8.0 and pl2.global_position.z < SongshanRegion.PLANE.z and d2.raid.wave == 0 and d2.raid.alive.size() == 4,
		"at its real speed the plane taxis out toward the taxiway (%.1f m in 4 s), the first wave coming" % moved)
	d2.raid.stop()
	_kill(d2.raid.alive)
	StorySequence.fast = true

	var d3 := await _load(REPAIRED + PUSHED + ["a4_runway_cleared", "a4_runway_done"])
	var pl3 := d3.region.plane
	check(d3.stage == "cleared" and pl3.global_position.distance_to(RunwayRaid.THRESHOLD) < 0.5 and d3.raid == null and !mm.is_active(Act4Songshan.RUNWAY_MISSION)
			and String(d3.engine.get("interaction_text")).contains("threshold"),
		"a load after the hold: the plane at the threshold, nothing begun again")
	Act4Songshan.auto_run = true
	Damageable.god_mode = false
	StorySequence.fast = false

