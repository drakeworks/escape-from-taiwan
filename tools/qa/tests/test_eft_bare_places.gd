extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 700
## WP-221: the places that were bare (KeelungYards, KeelungHall, SongshanLeft, LandingBacks). What stands there now is there, and in nobody's way: from door to door a
## person finds a way hardly longer than the straight line, and nothing solid stands on a place the story uses.

const KEELUNG := "res://game/world/regions/keelung/keelung_region.tscn"
const SONGSHAN := "res://game/world/regions/songshan/songshan_region.tscn"
const LANDING := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"


## The ways of [param list] ([name, from, to]) that are missing or more than [param most] times the straight line.
func _ways(list: Array, most := 1.35) -> Array:
	var bad := []
	var map := find_player().get_world_3d().navigation_map
	for w : Array in list:
		var path := NavigationServer3D.map_get_path(map, w[1], w[2], true)
		var far := 0.0
		for i in range(1, path.size()):
			far += path[i].distance_to(path[i - 1])
		var short : float = (w[2] as Vector3).distance_to(w[1])
		if path.is_empty() or Vector2(path[-1].x - w[2].x, path[-1].z - w[2].z).length() > 1.2 or far > short * most + 2.0:
			bad.append("%s (%.0f m for %.0f)" % [w[0], far, short])
	return bad


## Which of [param spots] have something solid within [param r] metres at chest height.
func _stood_on(spots: Array, r := 0.35) -> Array:
	var bad := []
	var space := find_player().get_world_3d().direct_space_state
	for at : Vector3 in spots:
		var q := PhysicsShapeQueryParameters3D.new()
		var ball := SphereShape3D.new()
		ball.radius = r
		q.shape = ball
		q.transform.origin = at + Vector3(0, 1.0, 0)
		q.collision_mask = 1
		var hits := space.intersect_shape(q).filter(func(h): return h.collider is StaticBody3D)
		if !hits.is_empty():
			bad.append("%s in %s" % [at.snapped(Vector3.ONE * 0.1), hits[0].collider.get_path()])
	return bad


func _load(scene: String, name_: String) -> Node:
	CogitoSceneManager.start_new_game(scene)
	var root := await wait_for_scene(name_, 120.0)
	check(root != null, "%s loads" % name_)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	await seconds(2.0)
	return root


## Copies of a street part with its middle within [param r] of [param at], as the region's kit laid them.
func _copies(root: Node, part: String, at: Vector3, r: float) -> int:
	var region : Node = root if root.get("street") is StreetKit else root.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n.get("street") is StreetKit)[0]
	return ((region.get("street") as StreetKit).parts.get(part, []) as Array).filter(func(p: Array) -> bool: return (p[0] as Transform3D).origin.distance_to(at) < r).size()


func run() -> void:
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	Damageable.god_mode = true
	var g := KeelungRegion.G

	var k := await _load(KEELUNG, "KeelungRegion")
	if k == null:
		return
	var space := find_player().get_world_3d().direct_space_state
	var gone := []
	for x : float in KeelungHall.GIRDERS:
		for z : float in KeelungHall.GIRDERS[x]:
			var q := PhysicsRayQueryParameters3D.create(Vector3(x + 2.0, 1.5, z), Vector3(x - 2.0, 1.5, z))
			if space.intersect_ray(q).is_empty():
				gone.append([x, z])
	check(gone.is_empty() and _copies(k, "mrt_kiosk", Vector3(-84.0, g, -188.4), 1.0) == 1 and _copies(k, "tent_dome", Vector3(-100, g, -135), 45.0) >= 2,
		"Keelung's hall: its pillars %s, the newsstand, tents among the places" % [gone])
	var story := [BlueLine.WU, BlueLine.WU_ASIDE, Vector3(-110.0, g, -123.5)]
	for row : Array in BlueLine.LONG + BlueLine.SHORT:
		story.append(row[0])
	for wave : Array in BlueLine.WAVES:
		story.append_array(wave)
	check(_stood_on(story).is_empty(), "nothing on the line's %d places in it %s" % [story.size(), _stood_on(story)])
	var bad := _ways([["the south door to the ticket counter", Vector3(-110, g, -121.5), Vector3(-110, g, -194.0)], ["the south door to the berth's door", Vector3(-110, g, -121.5), Vector3(-72, g, -148.0)],
		["the berth's door to the counter", Vector3(-72, g, -172.0), Vector3(-126, g, -194.0)], ["the clinic to the counter", Vector3(-131.4, g, -128.5), Vector3(-104, g, -190.0)],
		["the yard to the ship, by the lanes", Vector3(-104, g, -212.0), Vector3(-90, g, -330.0)], ["under the east cliff", Vector3(139, g, -120.0), Vector3(139, g, -300.0)]])
	check(bad.is_empty(), "Keelung: every way is open %s" % [bad])
	check(_stood_on([Vector3(KeelungYards.LANE_X - 1.5, g, -260.0)]).is_empty(), "the waiting lanes leave their edge free")

	var s := await _load(SONGSHAN, "SongshanRegion")
	if s == null:
		return
	var y := SongshanLeft.G
	check(_copies(s, "tent_army", Vector3(62, y, -14), 12.0) == 2 and _copies(s, "forklift", Vector3(-133.6, y, -28), 2.0) == 1, "Songshan's apron: the medical tents, the fork-lift")
	bad = _ways([["the hall from end to end", Vector3(-126, y + 0.1, 12.0), Vector3(-10, y + 0.1, 12.0)], ["along the apron", Vector3(-120, y, -14.0), Vector3(48, y, -40.0)]])
	check(bad.is_empty(), "Songshan: every way is open %s" % [bad])

	var n := await _load(LANDING, "NewTaipeiLanding")
	if n == null:
		return
	var lanes := []
	for side : float in [1.0, -1.0]:
		var span : Vector2 = LandingBacks.X[side]
		var z := side * (LandingBacks.LANE.x + LandingBacks.LANE.y) * 0.5
		lanes.append(["the back lane %s" % ("south" if side > 0.0 else "north"), Vector3(span.x + 4.0, 0.1, z), Vector3(span.y - 4.0, 0.1, z)])
	bad = _ways(lanes)
	check(bad.is_empty() and _copies(n, "veg_bed", Vector3(-25, 0, -56), 30.0) >= 6, "New Taipei: both back lanes from end to end, the gardens' beds %s" % [bad])
