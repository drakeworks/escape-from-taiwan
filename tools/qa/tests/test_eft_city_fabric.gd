extends "res://tools/qa/test_case.gd"
## WP-208: Taipei's streets between the places built by hand (CityFabric, CityStamps).
## - Set out the same way every time; no row stands on a road, a pavement, in a hand-built place, the station's stair or another row.
## - Every row has its photographs for the distance (assets/street/city), as many houses as it says, a way through its arcade.
## - In the game: near rows are drawn in full and their flat copies put away; far ones the other way round; walking on swaps them, a few at a time.
## - A house stops the player; under an arcade there is room to walk.
## - Nothing is left behind when the region closes.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	var keep : Array = _keep()
	var a := CityFabric.taipei(keep)
	var b := CityFabric.taipei(keep)
	var same := a.rows.size() == b.rows.size() and a.lanes.size() == b.lanes.size()
	for i in a.rows.size():
		same = same and a.rows[i][0] == b.rows[i][0] and (a.rows[i][1] as Transform3D).is_equal_approx(b.rows[i][1])
	check(same and a.rows.size() > 1500 and a.lanes.size() > 500, "set out the same twice: %d rows, %d lanes" % [a.rows.size(), a.lanes.size()])

	var on_road := []
	var in_place := []
	for r : Array in a.rows:
		var q := (r[2] as Rect2).grow(-0.05)
		var block := T101SiteLayout.blocks().filter(func(x: Rect2) -> bool: return x.grow(-6.0).encloses(q))
		if block.is_empty():
			on_road.append([r[0], q])
		if keep.any(func(k: Rect2) -> bool: return k.intersects(q)):
			in_place.append([r[0], q])
	check(on_road.is_empty() and in_place.is_empty(), "clear of the roads, the pavements (%s) and the places built by hand (%s)" % [on_road.slice(0, 3), in_place.slice(0, 3)])
	# KI-095: seen from the tower the blocks are not row upon row: parks, with nothing standing in them.
	var built_on := []
	for g : Rect2 in a.greens:
		var q := g.grow(-0.05)
		if keep.any(func(k: Rect2) -> bool: return k.intersects(q)) or a.rows.any(func(r: Array) -> bool: return (r[2] as Rect2).intersects(q)):
			built_on.append(q)
	check(a.greens.size() > 50 and a.greens == b.greens and built_on.is_empty(), "%d small parks between the houses, nothing standing in them: %s" % [a.greens.size(), built_on.slice(0, 3)])
	var cells := {}
	var crossed := []
	for i in a.rows.size():
		var q := (a.rows[i][2] as Rect2).grow(-0.05)
		for x in range(floori(q.position.x / 40.0), floori(q.end.x / 40.0) + 1):
			for z in range(floori(q.position.y / 40.0), floori(q.end.y / 40.0) + 1):
				var c := Vector2i(x, z)
				for j : int in cells.get(c, []):
					if (a.rows[j][2] as Rect2).grow(-0.05).intersects(q) and !crossed.has([j, i]):
						crossed.append([j, i])
				if !cells.has(c):
					cells[c] = []
				cells[c].append(i)
	check(crossed.is_empty(), "no row stands in another: %s" % [crossed.slice(0, 4)])

	var places : Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CityFabric.FAR_PLACES))
	var lacking := []
	var used := {}
	for r : Array in a.rows:
		used[r[0]] = int(used.get(r[0], 0)) + 1
	for id : String in CityStamps.ids():
		for side in ["front", "back", "a", "b", "roof"]:
			if !(places.get(id, {}) as Dictionary).has(side):
				lacking.append(id + " " + side)
	var idle := CityStamps.ids().filter(func(id: String) -> bool: return !used.has(id))
	check(lacking.is_empty() and idle.is_empty() and ResourceLoader.exists(CityFabric.FAR_PICTURE), "%d kinds of row, all in use (%s), each photographed (%s)" % [CityStamps.ids().size(), idle, lacking])
	var wrong := []
	for id : String in CityStamps.ROWS:
		var made := CityStamps.make(id)
		var w : float = 0.0
		for l : Array in CityStamps.ROWS[id][3]:
			w += float(l[0])
		if absf(w - CityStamps.size_of(id).x) > 0.01 or (made.street as StreetKit).parts.size() < 12:
			wrong.append(id)
	check(wrong.is_empty(), "each row's houses fill its length and are dressed: %s" % [wrong])
	a.free()
	b.free()

	# In the game
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	await frames(20)
	var f := region.fabric
	check(f != null and f.is_inside_tree() and f.rows.size() > 1500, "Taipei has its streets")
	if f == null:
		return
	var p := StoryKit.player(get_tree())
	p.global_position = Vector3(-300.0, 1.2, 98.0)   # Xinyi Road's south pavement, by the arcades
	await seconds(1.5)
	check(_shown_right(f, p.global_position), "near rows are drawn in full and nothing else (%d shown)" % f._shown.size())
	var before := f._shown.keys()
	var worst := 0
	for i in 60:   # a drive along the road
		p.global_position.x -= 2.0
		p.velocity = Vector3.ZERO
		await frames(1)
		var t := Time.get_ticks_usec()
		f._process(0.3)
		worst = maxi(worst, Time.get_ticks_usec() - t)
	await seconds(1.5)
	var kept := before.filter(func(k: int) -> bool: return f._shown.has(k)).size()
	check(_shown_right(f, p.global_position) and kept < before.size() and worst < 60000, "further on, others (%d of %d kept); the longest step %.1f ms" % [kept, before.size(), worst / 1000.0])

	var space := p.get_world_3d().direct_space_state
	var arcade := -1
	for i in f.rows.size():   # an arcaded row on Xinyi Road's south side, near here
		var r : Array = f.rows[i]
		if String(r[0]).begins_with("a") and (r[1] as Transform3D).basis.z.z < -0.9 and absf((r[1] as Transform3D).origin.z - 101.0) < 0.2 and (r[2] as Rect2).has_point(Vector2(p.global_position.x, 105.0)):
			arcade = i
	check(arcade >= 0, "an arcade by the player")
	if arcade >= 0:
		var x := p.global_position.x
		var q := PhysicsRayQueryParameters3D.create(Vector3(x, 1.2, 99.0), Vector3(x, 1.2, 112.0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		var wall : float = hit.position.z if !hit.is_empty() else INF
		var over := PhysicsRayQueryParameters3D.create(Vector3(x, 1.2, 103.0), Vector3(x, 12.0, 103.0))
		var up := space.intersect_ray(over)
		check((wall > 104.2 and wall < 104.6) or (wall > 100.9 and wall < 101.6), "the shops stand 3.4 m behind the arcade's front, or a pillar is hit (%.2f)" % wall)
		check(!up.is_empty() and up.position.y > 4.0 and up.position.y < 4.6, "storeys over the arcade (%.2f)" % (up.position.y if !up.is_empty() else -1.0))
	var rids := 0
	for k : int in f._shown:
		rids += (f._shown[k] as Array).size()
	check(rids < 9000, "%d drawings for %d rows and lanes" % [rids, f._shown.size()])
	await open_scene("res://game/menus/eft_main_menu.tscn")
	await frames(5)
	check(get_tree().root.find_children("CityFabric", "", true, false).is_empty() and T101SiteBuilder.inner_paved.is_empty(), "gone with the region")


static func _keep() -> Array:
	var out : Array = []
	var state := (load(REGION) as PackedScene).get_state()
	for n in state.get_node_count():
		if state.get_node_name(n) == &"Neighbours":
			for i in state.get_node_property_count(n):
				if state.get_node_property_name(n, i) == &"reserved_rects":
					out = Array(state.get_node_property_value(n, i))
	return out + MrtStation.ground_holes()


func _shown_right(f: CityFabric, at: Vector3) -> bool:
	var p := Vector2(at.x, at.z)
	for i in f.rows.size():
		var off := CityFabric._off(f.rows[i][2], p)
		var full := f._shown.has(i)
		if (off < CityFabric.NEAR - 6.0 and !full) or (off > CityFabric.FAR + 6.0 and full):
			return false
		if f.put_away.has(i) != full:
			return false
	return true
