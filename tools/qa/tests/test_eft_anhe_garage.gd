extends "res://tools/qa/test_case.gd"
## WP-075 stage 2: the Anhe lanes' parking garage and the walk-up you can climb.
## - The garage: four decks, solid underfoot on each; the ramps' holes open above each ramp.
## - The navigation mesh goes from Keelung Road into the garage, up the ramps to every deck and the camp,
##   and through the walk-up's gate up its stair to every landing and its roof.
## - Its loot and infected zones (each zone at its deck's height); its cars.
## - The player stands on the garage's roof and on the walk-up's roof.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const G := AnheLanes.G


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var a := region.anhe
	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var lv := AnheLanes.walkup_levels(4)

	var bad : Array[String] = []
	var probes := []
	for k in AnheLanes.DECKS:
		probes.append(["deck %d" % k, Vector3(-664.0, AnheLanes.deck(k), 200.0)])
		probes.append(["deck %d's west aisle" % k, Vector3(-680.0, AnheLanes.deck(k), 163.0)])
	for k in range(1, lv.size()):
		probes.append(["the walk-up's landing %d" % k, Vector3(-623.4, lv[k], 159.4)])
	probes.append(["the walk-up's roof", Vector3(-616.0, lv[lv.size() - 1], 166.0)])
	for f in probes:
		var at : Vector3 = f[1]
		var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 1.5, 0), at - Vector3(0, 1.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - at.y) > 0.1:
			bad.append("%s (%s)" % [f[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	var open := []
	for k in AnheLanes.RAMPS.size():   # nothing over each ramp's middle up to the deck above's railing height
		var r : Rect2 = AnheLanes.RAMPS[k][0]
		var at := Vector3(r.get_center().x, AnheLanes.deck(k + 1) + 2.0, r.get_center().y)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at, at - Vector3(0, 2.5, 0)))
		if !hit.is_empty() and hit.position.y > AnheLanes.deck(k + 1) - 2.0:
			open.append("ramp %d (%.2f)" % [k + 1, hit.position.y])
	check(bad.is_empty() and open.is_empty(), "solid underfoot on the four decks, the walk-up's landings and its roof: %s; the ramps open above: %s" % [bad, open])
	check(a.garage_cars >= 30, "cars parked on the decks: %d" % a.garage_cars)

	if !a.navigation.is_baked:
		await a.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var start := Vector3(-549.0, G, 153.0)
	var reach := []
	var goals := [["the garage's ground deck", Vector3(-680.0, G, 165.0)]]
	for k in range(1, AnheLanes.DECKS):
		goals.append(["deck %d" % k, Vector3(-664.0, AnheLanes.deck(k), 200.0)])
	goals.append(["the camp", Vector3(-685.0, AnheLanes.deck(2), 200.0)])
	goals.append(["the booth's door", Vector3(-665.9, G, 162.6)])
	for k in range(1, lv.size() - 1):
		goals.append(["the walk-up's landing %d" % k, Vector3(-623.4, lv[k], 159.8)])
	goals.append(["the walk-up's roof", Vector3(-616.0, lv[lv.size() - 1], 166.0)])
	for goal in goals:
		var pth := NavigationServer3D.map_get_path(map, start, goal[1], true)
		var off := pth[pth.size() - 1].distance_to(goal[1]) if pth.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s (%.1f m off)" % [goal[0], off])
	check(reach.is_empty(), "the navigation mesh reaches every deck, the camp, the booth, the walk-up's landings and its roof: %s" % [reach])

	var ids := []
	var wrong := []
	for z in a.zones:
		for sz in AnheLanes.SPAWN_ZONES:
			if sz[0] == z.zone_id and sz.size() > 5:
				ids.append(z.zone_id)
				if absf(z.global_position.y - 1.5 - sz[5]) > 0.01:
					wrong.append(z.zone_id)
	var mine := 0
	for c in a.containers:
		if c.container_id.begins_with("anhe/garage") or c.container_id.begins_with("anhe/walkup"):
			mine += 1
	check(ids.size() == 5 and wrong.is_empty() and mine == 9, "stage 2's zones at their decks (%s; wrong %s) and its 9 containers (%d)" % [ids, wrong, mine])

	for spot in [["the garage's roof", Vector3(-664.0, AnheLanes.deck(3) + 1.3, 185.0)], ["the walk-up's roof", Vector3(-616.0, lv[lv.size() - 1] + 1.3, 166.0)]]:
		p.global_position = spot[1]
		p.velocity = Vector3.ZERO
		await frames(40)
		check(p.is_on_floor() and absf(p.global_position.y - spot[1].y + 0.3) < 0.4, "the player stands on %s (y %.2f)" % [spot[0], p.global_position.y])
