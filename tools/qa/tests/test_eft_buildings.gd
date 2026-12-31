extends "res://tools/qa/test_case.gd"
## WP-034a: the walk-up apartment interior in Xinyi South. Walks from the street through the gate up every
## flight to the roof; checks doors (unlocked, locked, key found nearby), loot containers in every flat,
## navmesh on every floor, in every flat and on the roof, and paths from the lobby to each landing.
## WP-034b: the clinic/pharmacy and office: from the arcade through the front door, along the corridor
## and up to the office; locked dispensary and its key upstairs; alley door; navmesh in every room.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"

var p : EFTPlayer
var apt : ApartmentInterior


## Walks the player towards [param target] (XZ) until within [param tol] m or the timeout.
func _walk_to(target: Vector3, timeout := 5.0, tol := 0.35) -> bool:
	place_player(p, p.global_position, Vector3(target.x, p.global_position.y + 0.2, target.z))
	await frames(2)
	press("forward")
	var ok : bool = await wait_until(func(): return Vector2(p.global_position.x - target.x, p.global_position.z - target.z).length() < tol, timeout)
	release("forward")
	await frames(4)
	return ok


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	var pic := p.player_interaction_component
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	apt = xs.apartment
	check(apt != null and apt.units.size() == 8 and apt.doors.size() == 10, "apartment interior built: %d flats (2F-5F, W and E), %d doors" % [apt.units.size() if apt else 0, apt.doors.size() if apt else 0])
	var per_unit := {}
	for c in apt.containers():
		var parts : PackedStringArray = c.container_id.split("/")
		per_unit[parts[1]] = per_unit.get(parts[1], 0) + 1
	var five := apt.units.keys().all(func(u): return per_unit.get(u, 0) == 5)
	check(five and per_unit.get("1F", 0) == 2, "loot containers: 5 in every flat (fridge, bathroom cabinet, shelf, bedside drawers, wardrobe), 2 in the 1F scooter store")

	# Street gate.
	var gate = apt.doors["street_gate"]
	place_player(p, Vector3(-90.0, ApartmentInterior.GROUND + 1.0, 152.6), Vector3(-90.0, 1.0, 157.0))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	gate.interact(pic)
	await seconds(1.0)
	check(gate.is_open, "the street gate opens")
	# Up every flight to the roof.
	var reached := []
	var ok := await _walk_to(Vector3(-90.0, 0, 156.0), 5.0)
	for k in ApartmentInterior.STOREYS:
		var y0 := apt.level(k)
		var y1 := apt.level(k + 1) if k < ApartmentInterior.STOREYS - 1 else ApartmentInterior.ROOF
		var mid := (y0 + y1) * 0.5
		ok = ok and await _walk_to(Vector3(ApartmentInterior.CX0 + 0.75, 0, ApartmentInterior.LZ - 0.25), 4.0)
		ok = ok and await _walk_to(Vector3(ApartmentInterior.CX0 + 0.75, 0, ApartmentInterior.FZ + 0.75), 5.0)
		ok = ok and await _walk_to(Vector3(ApartmentInterior.CX1 - 0.75, 0, ApartmentInterior.FZ + 0.75), 4.0)
		ok = ok and await _walk_to(Vector3(ApartmentInterior.CX1 - 0.75, 0, ApartmentInterior.LZ - 0.5), 5.0)
		var feet := p.global_position.y - 1.0  # capsule centre is about 1 m above the feet
		reached.append(snappedf(feet, 0.01))
		if !ok or absf(feet - y1) > 0.3:
			ok = false
			break
	check(ok and reached.size() == ApartmentInterior.STOREYS, "walked up every flight from the lobby to the roof landing (feet at %s)" % [reached])
	# Out of the roof door.
	var roof_door = apt.doors["roof"]
	roof_door.interact(pic)
	await seconds(1.0)
	var out_ok := await _walk_to(Vector3(-89.0, 0, 156.0), 4.0)  # line up with the door first
	out_ok = out_ok and await _walk_to(Vector3(-86.0, 0, 156.0), 5.0)
	check(roof_door.is_open and out_ok and absf(p.global_position.y - 1.0 - ApartmentInterior.ROOF) < 0.3, "through the roof door onto the roof (y %.2f)" % (p.global_position.y - 1.0))

	# Doors and keys.
	var d2w = apt.doors["2W"]
	d2w.interact(pic)
	await seconds(1.0)
	check(!d2w.is_locked and d2w.is_open, "an unlocked flat door (2W) opens")
	var d3w = apt.doors["3W"]
	var hints := []
	pic.hint_prompt.connect(func(_i, t): hints.append(String(t)))
	d3w.interact(pic)
	await seconds(0.5)
	check(d3w.is_locked and !d3w.is_open and hints.size() > 0 and "Locked" in hints.back(), "a locked flat door (3W) stays shut without its key: '%s'" % [hints.back() if hints.size() else ""])
	var spots_ok := true
	for cid in ApartmentInterior.KEY_SPOTS:
		var c : LootContainer = null
		for cc in apt.containers():
			if cc.container_id == cid:
				c = cc
		if c == null:
			spots_ok = false
			continue
		c.fill()
		var has := false
		for sl in c.inventory_data.inventory_slots:
			has = has or (sl and EFTItemData.of(sl.inventory_item).id == StringName(ApartmentInterior.KEY_SPOTS[cid]))
		spots_ok = spots_ok and has
	check(spots_ok, "each key is in its container nearby (%s)" % [ApartmentInterior.KEY_SPOTS.keys()])
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"key_apt_3w", 1))
	d3w.interact(pic)  # unlocks (KI-024: a second interaction opens)
	await seconds(0.3)
	if !d3w.is_open:
		d3w.interact(pic)
	await seconds(1.0)
	check(!d3w.is_locked and d3w.is_open, "with the key the locked door unlocks and opens")

	# Navmesh on every floor and in every flat; paths from the lobby.
	await wait_until(func(): return xs.navigation.is_baked, 90.0)
	await frames(5)
	var map := xs.get_world_3d().navigation_map
	var lobby := Vector3(-90.0, ApartmentInterior.GROUND, 156.0)
	var bad := []
	for k in ApartmentInterior.STOREYS + 1:
		var lp := apt.landing_point(k)
		var path := NavigationServer3D.map_get_path(map, lobby, lp, true)
		if path.is_empty() or path[path.size() - 1].distance_to(lp) > 0.6:
			bad.append("landing %d" % k)
	check(bad.is_empty(), "navmesh paths from the lobby to every landing and the roof %s" % [bad])
	var bad_units := []
	for u in apt.units:
		# Living-room probe in open floor (WP-136 moved the sofa and coffee table between the bedroom doorways).
		for pt in [apt.unit_point(u, 4.5, 3.2), apt.unit_point(u, 4.5, 8.5)]:
			var cp := NavigationServer3D.map_get_closest_point(map, pt)
			if cp.distance_to(pt) > 0.5:
				bad_units.append(u)
	var roof_pt := Vector3(-84.0, ApartmentInterior.ROOF, 160.0)
	check(bad_units.is_empty() and NavigationServer3D.map_get_closest_point(map, roof_pt).distance_to(roof_pt) < 0.5, "navmesh in the living rooms and bedrooms of every flat and on the roof %s" % [bad_units])

	# WP-034b: clinic/pharmacy (1F) and office (2F).
	var com := xs.commercial
	check(com != null and com.rooms.size() == 13 and com.containers().size() == 22 and com.doors.size() == 3,
		"commercial interior built: %d rooms, %d loot containers, %d doors" % [com.rooms.size(), com.containers().size(), com.doors.size()])
	var g := CommercialInterior.GROUND
	place_player(p, Vector3(-95.0, g + 1.0, 100.6), Vector3(-95.0, g + 1.0, 106.0))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	com.doors["front"].interact(pic)
	await seconds(1.0)
	var walk : bool = com.doors["front"].is_open
	for wp in [Vector3(-95.0, 0, 106.0), Vector3(-95.0, 0, 120.4), Vector3(-86.6, 0, 120.4),
			Vector3(CommercialInterior.CX0 + 0.75, 0, CommercialInterior.LZ - 0.25), Vector3(CommercialInterior.CX0 + 0.75, 0, CommercialInterior.FZ + 0.75),
			Vector3(CommercialInterior.CX1 - 0.75, 0, CommercialInterior.FZ + 0.75), Vector3(CommercialInterior.CX1 - 0.75, 0, CommercialInterior.LZ - 0.6),
			Vector3(-86.6, 0, 120.4), Vector3(-91.0, 0, 119.0), Vector3(-91.0, 0, 115.0)]:
		walk = walk and await _walk_to(wp, 6.0)
	var feet2 := p.global_position.y - 1.0
	check(walk and absf(feet2 - com.level(1)) < 0.3, "from the arcade through the front door, along the corridor and up to the office (feet %.2f)" % feet2)
	var disp = com.doors["dispensary"]
	disp.interact(pic)
	await seconds(0.4)
	var desk : LootContainer = null
	for c in com.containers():
		if c.container_id == "commercial/2F/manager_desk":
			desk = c
	desk.fill()
	var has_key := false
	for sl in desk.inventory_data.inventory_slots:
		has_key = has_key or (sl and EFTItemData.of(sl.inventory_item).id == &"key_clinic_dispensary")
	check(disp.is_locked and has_key, "the dispensary is locked and its key is in the manager's desk upstairs")
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"key_clinic_dispensary", 1))
	disp.interact(pic)
	await seconds(0.3)
	if !disp.is_open:
		disp.interact(pic)
	await seconds(1.0)
	var alley = com.doors["alley"]
	alley.interact(pic)
	await seconds(1.0)
	check(!disp.is_locked and disp.is_open and alley.is_open, "with the key the dispensary opens; the alley door opens")
	var bad_rooms := []
	for room in com.rooms:
		var c := com.nav_probe(room)
		if NavigationServer3D.map_get_closest_point(map, c).distance_to(c) > 0.6:
			bad_rooms.append(room)
	var path2 := NavigationServer3D.map_get_path(map, com.landing_point(0), com.landing_point(1), true)
	check(bad_rooms.is_empty() and path2.size() > 1 and path2[path2.size() - 1].distance_to(com.landing_point(1)) < 0.6,
		"navmesh in every clinic and office room %s, path up the stair to 2F" % [bad_rooms])
