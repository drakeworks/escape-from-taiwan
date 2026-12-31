extends "res://tools/qa/test_case.gd"
## WP-074 stage 1: Xinyi General Hospital, south of Xinyi South.
## - Built in Taipei on its own ground: the site leaves its surface out and the generic city builds
##   nothing there.
## - Solid underfoot on the forecourt, on 1F, on every stair landing and on the trial ward.
## - The navigation mesh goes from the forecourt into 1F and up the stairs to the trial ward's rooms and
##   9F's landing. The locked pharmacy and X-ray room and the sealed floors are off it.
## - The locks: the pharmacy key is in the ER nurses' station; the X-ray room is locked from inside (no key).
## - Doses are guaranteed in the pharmacy fridge and the trial lab fridge.
## - The care-home report sets evidence 2's flag; seven jammed fire doors.
## - Loot and infected zones on Xinyi South's budget; every sign's characters are in the sign font.
## - The player can stand in the trial ward.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const G := XinyiHospital.G


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var h := region.hospital
	check(h != null and h.is_inside_tree(), "the hospital is built")
	if h == null:
		return
	var neighbours := region.find_child("Neighbours", true, false)
	var in_site := 0
	for sv in neighbours.get("generic_solids"):
		var c : Vector3 = sv[0]
		var hs : Vector3 = sv[1] * 0.5
		if Rect2(c.x - hs.x, c.z - hs.z, hs.x * 2.0, hs.z * 2.0).intersects(XinyiHospital.SITE):
			in_site += 1
	check(T101SiteBuilder.cap_holes.has(XinyiHospital.SITE) and in_site == 0, "on its own ground (%d generic buildings on it)" % in_site)

	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var l := func(k: int) -> float: return XinyiHospital.level(k)
	var floors := [
		["the forecourt", Vector3(-170.0, 3.0, 200.0), G],
		["the lobby", Vector3(-160.0, 3.0, 221.0), l.call(0)],
		["the ER", Vector3(-140.0, 3.0, 220.0), l.call(0)],
		["the 1F corridor", Vector3(-156.0, 3.0, 228.8), l.call(0)],
		["radiology", Vector3(-158.0, 3.0, 232.0), l.call(0)],
	]
	for k in XinyiHospital.STOREYS:
		var lp := XinyiHospital.landing_point(k)
		floors.append(["the %dF landing" % (k + 1), lp + Vector3(0, 2.5, 0), l.call(k)])
	for f in [["the ward corridor", Vector3(-150.0, 0, 229.0)], ["a patient room", Vector3(-152.0, 0, 222.0)],
			["the trial lab", Vector3(-160.0, 0, 233.0)], ["the records room", Vector3(-130.0, 0, 236.0)]]:
		floors.append([f[0], f[1] + Vector3(0, l.call(XinyiHospital.TRIAL) + 2.5, 0), l.call(XinyiHospital.TRIAL)])
	var bad : Array[String] = []
	for f in floors:
		var q := PhysicsRayQueryParameters3D.create(f[1], f[1] - Vector3(0, 4.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - float(f[2])) > 0.1:
			bad.append("%s (%s)" % [f[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	var rq := PhysicsRayQueryParameters3D.create(Vector3(-145.0, 60.0, 222.0), Vector3(-145.0, 0.0, 222.0))
	var roof := space.intersect_ray(rq)
	if roof.is_empty() or absf(roof.position.y - XinyiHospital.ROOF) > 0.1:
		bad.append("the roof (%s)" % ("nothing" if roof.is_empty() else "%.2f" % roof.position.y))
	check(bad.is_empty(), "solid underfoot: the forecourt, 1F, every landing, the trial ward, the roof: %s" % [bad])

	if !h.navigation.is_baked:
		await h.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var start := Vector3(-157.0, G, 203.0)
	var l8 : float = l.call(XinyiHospital.TRIAL)
	var reach := []
	for goal in [["the lobby", Vector3(-160.0, l.call(0), 221.0)], ["the ER", Vector3(-140.0, l.call(0), 220.0)],
			["radiology", Vector3(-158.0, l.call(0), 232.2)], ["the utility room", Vector3(-130.0, l.call(0), 236.0)],
			["the 5F landing", XinyiHospital.landing_point(4)], ["the ward corridor (8F)", Vector3(-150.0, l8, 229.0)],
			["a patient room", Vector3(-152.0, l8, 222.0)], ["the trial lab", Vector3(-160.0, l8, 233.0)],
			["the records room", Vector3(-130.0, l8, 236.0)], ["the 9F landing", XinyiHospital.landing_point(8)]]:
		var pth := NavigationServer3D.map_get_path(map, start, goal[1], true)
		var off := pth[pth.size() - 1].distance_to(goal[1]) if pth.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s (%.1f m off)" % [goal[0], off])
	var shut := []
	for goal in [["the pharmacy", Vector3(-146.0, l.call(0), 238.0)], ["the X-ray room", Vector3(-166.0, l.call(0), 241.0)],
			["the sealed 5F", Vector3(-150.0, l.call(4), 222.0)]]:
		var pth := NavigationServer3D.map_get_path(map, start, goal[1], true)
		if pth.size() > 0 and pth[pth.size() - 1].distance_to(goal[1]) < 1.5:
			shut.append(goal[0])
	check(reach.is_empty() and shut.is_empty(), "the navigation mesh runs from the forecourt through 1F and up the stairs to the trial ward and 9F (%s); not into the locked rooms or a sealed floor (%s)" % [reach, shut])

	var ph = h.doors["pharmacy"]
	var xr = h.doors["xray"]
	check(ph.is_locked and ph.key != null and ph.key.get("name") != null and xr.is_locked and xr.key == null,
		"the pharmacy is locked (its key: %s); the X-ray room is locked from inside (no key)" % [ph.key.get("name") if ph.key else null])
	var by_id := {}
	for c in h.containers:
		by_id[c.container_id] = c
	var station : LootContainer = by_id.get("hospital/er_station")
	var trial : LootContainer = by_id.get("hospital/8f_trial_fridge")
	var pharm : LootContainer = by_id.get("hospital/pharmacy_fridge")
	check(station and station.guaranteed_items.has(&"key_hospital_pharmacy") and trial and trial.guaranteed_items.count(&"suppressant") == 2
		and pharm and pharm.guaranteed_items.count(&"suppressant") == 1,
		"the pharmacy key waits in the ER nurses' station; doses in the trial lab fridge (2) and the pharmacy fridge (1)")

	var mm := get_node("/root/MissionManager")
	var report : StaticBody3D = h.get_node("CareHomeReport")
	report.interact(null)
	var jammed := h.props.filter(func(b): return String(b.name).begins_with("FireDoor")).size()
	check(mm.get_flag("a2_evidence_2") and jammed == XinyiHospital.STOREYS - XinyiHospital.OPEN_FLOORS.size(),
		"the care-home report sets evidence 2; %d jammed fire doors (2F-7F, 9F)" % jammed)

	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var ids := []
	for z in h.zones:
		if xs and z.get_parent() == xs.population:
			ids.append(z.zone_id)
	check(h.containers.size() == XinyiHospital._containers().size() and ids.size() == XinyiHospital.SPAWN_ZONES.size(),
		"loot (%d containers) and infected zones on Xinyi South's budget: %s" % [h.containers.size(), ids])

	var font := XinyiHospital.FONT
	var missing := []
	var data = JSON.parse_string(FileAccess.get_file_as_string(XinyiHospital.SIGNAGE))
	for s in data["signs"]:
		for ch in String(s.zh) + String(s.en):
			if ch != " " and !font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	check(missing.is_empty() and h.labels.size() + h.boards >= data["signs"].size() + XinyiHospital.STOREYS,
		"%d labels (signs and floor numbers), every character in the sign font: missing %s" % [h.labels.size() + h.boards, missing])

	p.global_position = Vector3(-150.0, l8 + 1.2, 229.0)
	await frames(40)
	check(p.is_on_floor() and absf(p.global_position.y - 1.0 - l8) < 0.4, "the player stands in the trial ward (y %.2f)" % p.global_position.y)
