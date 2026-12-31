extends "res://tools/qa/test_case.gd"
## WP-204: the rooms' furniture.
## - What a room kit says a thing takes up is what its model takes up; every shop sign, banner and board of the rooms is a part that loads.
## - A room's lining leaves its doors open and closes the rest.
## - Every shelf of either brand's stores has goods to hold, none taller than the shelf's bay; their join is one mesh, the far one lighter.
## - Taipei 101's mall: every shop has its sign and its goods, the food court its stalls and tables; the offices' and the hall's seats stand.
## - A shop's fixtures have their own brand's colours, whichever brand was built first; what the story lets one use has a model its box's size;
##   nothing one can use is a plain box, in any region; a car has a dashboard and a wheel that turns with the road wheels, a scooter its model.
## - The flats, the safehouse, the clinic and the stores near the start: their rooms are drawn in full from inside, not at all from two floors away.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
## What reaches past its solid and gives way: chairs and stools, leaves, a lamp's or a screen's arm, a lid, a brush in its cup.
const GIVES := ["toilet", "boxes_home", "washer_home", "pots_row", "bed_ward", "xray_table", "desk", "meeting", "tree_pot", "table_set"]


func run() -> void:
	_sizes()
	_lining()
	_goods()
	_colours()
	_things()
	await _seats()
	await _mall()
	await _rooms()
	await _plain()


func _box_of(part: String) -> AABB:
	return StreetKit.part_mesh(part).get_aabb()


## The solid boxes against the models: none much smaller (a hand through it) or larger (air that stops the player).
func _sizes() -> void:
	var off := []
	var n := 0
	for table : Dictionary in [HomeKit.SOLID, RoomKit.TAKES]:
		for part : String in table:
			var takes : Vector3 = table[part][0] if table[part] is Array else table[part]
			var box := _box_of(part)
			n += 1
			var more := Vector2(takes.x - box.size.x, takes.z - box.size.z)
			var less := maxf(-more.x - maxf(0.32, box.size.x * 0.25), -more.y - maxf(0.32, box.size.z * 0.25))
			if maxf(more.x, more.y) > 0.3 or takes.y > box.size.y + 0.12 or (less > 0.0 and !part in GIVES):
				off.append("%s takes %s, is %s" % [part, takes, box.size.snapped(Vector3.ONE * 0.01)])
	check(off.is_empty(), "%d kinds of furniture stop the player where they stand %s" % [n, off])
	var lost := []
	for prop : String in T101Props.PARTS:
		var part : String = T101Props.PARTS[prop][0]
		if part != "" and _box_of(part).size.y < 0.2:
			lost.append(prop)
	check(lost.is_empty(), "Taipei 101's furniture is the kit's %s" % [lost])


func _lining() -> void:
	var kit := MeshKit.new()
	kit.collide = false
	kit.set_material("w", StandardMaterial3D.new())
	StreetKit.line_room(kit, "w", Rect2(0, 0, 6, 4), 0.0, 3.0, [["s", 1.0, 2.0, 0.0, 2.1], ["e", 1.0, 3.0, 0.9, 2.2]])
	var tris := kit.commit().get_faces()
	var from := Vector3(3.0, 1.2, 2.0)
	var hit := func(to: Vector3) -> bool:
		for i in range(0, tris.size(), 3):
			if Geometry3D.segment_intersects_triangle(from, from + (to - from) * 1.2, tris[i], tris[i + 1], tris[i + 2]) != null:
				return true
		return false
	check(!hit.call(Vector3(1.5, 1.0, 4.0)) and !hit.call(Vector3(6.0, 1.5, 2.0)), "a lining leaves the door and the window open")
	check(hit.call(Vector3(1.5, 2.6, 4.0)) and hit.call(Vector3(6.0, 0.4, 2.0)) and hit.call(Vector3(4.0, 1.0, 4.0)) and hit.call(Vector3(3.0, 1.0, 0.0)) and hit.call(Vector3(0.0, 1.0, 2.2)),
		"and closes the wall over, under and beside them")


func _goods() -> void:
	var bare := []
	var tall := []
	for brand in ["7go", "famiway"]:
		for area in ["snacks", "household", "fresh", "drinks", "magazines"]:
			var list := StoreGoods.of(area, brand)
			if list.size() < 3:
				bare.append(brand + " " + area)
			for id in list:
				if StoreGoods.size(id).y > 0.36:
					tall.append(id)
	check(bare.is_empty() and tall.is_empty(), "either brand has goods for every shelf (bare %s), none too tall for one %s" % [bare, tall])
	var list := []
	for id in StoreGoods.of("snacks", "7go"):
		list.append([id, Transform3D(Basis.IDENTITY, Vector3(list.size() * 0.3, 0, 0))])
	var near := StoreGoods.drawn(list, false)
	var far := StoreGoods.drawn(list, true)
	var a := near.multimesh.mesh.get_faces().size()
	var b := far.multimesh.mesh.get_faces().size()
	check(near.multimesh.mesh.get_surface_count() == 1 and b > 0 and b < a * 0.5, "a stocked shelf is one mesh, %d corners near, %d far" % [a, b])
	near.free()
	far.free()


## How many copies of the parts whose name begins with [param what] stand under [param root].
static func count(root: Node, what: String) -> int:
	var n := 0
	for m : MultiMeshInstance3D in root.find_children("Fit_%s*" % what, "MultiMeshInstance3D", true, false):
		if m.visibility_range_begin < 1.0 and m.multimesh:
			n += m.multimesh.instance_count
	return n


func _mall() -> void:
	await open_scene("res://taipei101/scenes/taipei101.tscn")
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	await frames(5)
	streamer.forced = ["P:1", "P:-1"]
	streamer.load_now(["P:1", "P:-1"])
	await wait_until(func() -> bool: return streamer.is_loaded("P:1") and streamer.is_loaded("P:-1"), 30.0)
	var shops : Node = streamer.loaded["P:1"]
	var food : Node = streamer.loaded["P:-1"]
	var signs := count(shops, "shop_") + count(shops, "mall_sign")
	var racks := count(shops, "mall_rack") + count(shops, "mall_wall") + count(shops, "mall_table") + count(shops, "mall_case") + count(shops, "mall_books") + count(shops, "mall_cubes") + count(shops, "mall_gadgets")
	print("MALL 1F signs %d, goods %d; B1 kitchens %d, tables %d, chairs %d" % [signs, racks, count(food, "food_kitchen"), count(food, "food_table"), count(food, "food_chair")])
	check(racks >= 40 and count(shops, "mall_till") >= 8, "the mall's shops hold their goods (%d racks, tables and cases) and a till each (%d)" % [racks, count(shops, "mall_till")])
	check(count(food, "food_kitchen") >= 4 and count(food, "food_table") >= 30, "the food court has its kitchens (%d) and tables (%d)" % [count(food, "food_kitchen"), count(food, "food_table")])
	streamer.forced = []


func _rooms() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var sets := get_tree().current_scene.find_children("*", "RoomSet", true, false)
	var empty := []
	var wrong := []
	var p := find_player()
	p.set_physics_process(false)
	for r : RoomSet in sets:
		if r.full.is_empty() or r.simple.is_empty():
			empty.append(r.name)
			continue
		var c := r.rect.get_center()
		p.global_position = r.to_global(Vector3(c.x, r.from_y, c.y))
		await frames(2)
		r.look()
		var inside := r.full[0].visible and !r.simple[0].visible
		p.global_position = r.to_global(Vector3(c.x, r.to_y + 12.0, c.y))
		await frames(2)
		r.look()
		if !inside or r.full[0].visible or r.simple[0].visible:
			wrong.append(r.name)
	check(sets.size() >= 6 and empty.is_empty() and wrong.is_empty(), "%d sets of rooms are drawn in full from inside and not from floors away (empty %s, wrong %s)" % [sets.size(), empty, wrong])


func _colours() -> void:
	var own := [Color(0.122, 0.369, 0.231), Color(0.110, 0.435, 0.722)]
	var seen := []
	for c : Color in own:
		seen.append((StreetKit._dyed("st_counter", c).arrays[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate())
	check(seen[0].size() == seen[1].size() and seen[0] != seen[1], "a counter welded into its shop is its own brand's colour, not the first shop's")
	StreetKit.forget_dyes()


## What StoryKit.prop() shows against the box it stops one with: [part, the box].
const THINGS := [["trade_box", Vector3(0.36, 0.3, 0.36)], ["crate_wood", Vector3(0.9, 0.6, 0.7)], ["fork_panel", Vector3(0.3, 0.24, 0.24)], ["jerrycan", Vector3(0.34, 0.45, 0.34)],
	["table_boss", Vector3(1.2, 0.8, 0.8)], ["switch_search", Vector3(0.5, 0.7, 0.3)], ["desk_check", Vector3(1.8, 0.9, 0.8)], ["stores_crew", Vector3(0.9, 0.9, 0.7)], ["toolbox_red", Vector3(0.6, 0.4, 0.35)],
	["hand_pump", Vector3(0.5, 0.5, 0.3)], ["cage_parts", Vector3(3.0, 2.4, 2.4)], ["crate_battery", Vector3(1.2, 0.92, 1.0)], ["radio_field", Vector3(0.5, 0.3, 0.35)], ["binder", Vector3(0.32, 0.06, 0.42)],
	["note_sheet", Vector3(0.3, 0.02, 0.32)], ["genset", Vector3(2.4, 1.6, 1.2)]]


func _things() -> void:
	var off := []
	for t : Array in THINGS:
		var box := _box_of(t[0])
		var size : Vector3 = t[1]
		if absf(box.position.y) > 0.03 or absf(box.size.x - size.x) > 0.32 or absf(box.size.z - size.z) > 0.36 or box.size.y < size.y * 0.55 - 0.02:
			off.append("%s %s for %s" % [t[0], box.size.snapped(Vector3.ONE * 0.01), size])
	check(off.is_empty(), "%d of the story's things look the size they are %s" % [THINGS.size(), off])


func _seats() -> void:
	var root := Node3D.new()
	add_child(root)
	var bad := []
	for kind : StringName in [&"sedan", &"delivery", &"scooter"]:
		var c := DrivableCar.new()
		c.body_kind = kind
		c.freeze = true
		root.add_child(c)
		await frames(2)
		if kind == &"scooter":
			if c.lean_pivot.find_children("Body", "MeshInstance3D", true, false).is_empty() or c.gauge.get_parent() != c.lean_pivot:
				bad.append(kind)
			continue
		var before := c._steering_wheel.rotation.z
		c.steering = 0.3
		c._turn_wheel()
		var to_gauge := (c.gauge.position - c.seat)
		if c._cockpit == null or c._cockpit.visible or is_equal_approx(before, c._steering_wheel.rotation.z) or to_gauge.z < 0.3 or to_gauge.length() > 1.3 or c.gauge.basis.z.z > -0.8:
			bad.append("%s %s" % [kind, to_gauge])
	check(bad.is_empty(), "a car's dashboard, its wheel that turns, the fuel on its screen; the scooter's model %s" % [bad])
	root.queue_free()
	await frames(2)


## Things one can use whose whole look is a plain box or cylinder (WP-204).
func _plain() -> void:
	var directors := {"new_taipei/new_taipei_landing": [&"act3_director", ["_make_cot", "_place_industrial"]], "keelung/keelung_region": [&"act3_keelung", ["_place_people"]],
		"tamsui/tamsui_region": [&"act3_tamsui", ["_place"]], "songshan/songshan_region": [&"act4_songshan", ["_place"]]}
	_plain_here("taipei_region", true)   # open since the rooms
	for path : String in directors:
		GameMode.set_mode(GameMode.Mode.STORY)
		await open_scene("res://game/world/regions/%s.tscn" % path)
		await frames(60)
		var d : Array = directors[path]
		var who := get_tree().get_first_node_in_group(d[0]) if d[0] != &"" else null
		for m : String in d[1]:
			if who:   # (nothing runs by itself in a test: it is told where it is)
				for v : String in ["region", "landing"]:
					if v in who and who.get(v) == null:
						who.set(v, who.get_parent())
				if "industry" in who and who.get("industry") == null:
					who.set("industry", get_tree().get_first_node_in_group(&"zhonghe_industrial"))
				who.call(m)
		await frames(10)
		_plain_here(path.get_file(), who != null)


func _plain_here(where: String, placed: bool) -> void:
	var plain := []
	var n := 0
	for b : Node in get_tree().current_scene.find_children("*", "CollisionObject3D", true, false):
		if !b.is_in_group("interactable") and b.find_children("BasicInteraction", "", false, false).is_empty():
			continue
		n += 1
		var shown := b.find_children("*", "GeometryInstance3D", true, false).filter(func(g: Node) -> bool: return (g as GeometryInstance3D).is_visible_in_tree() and !g is Label3D)
		if !shown.is_empty() and shown.size() < 5 and shown.all(func(g: Node) -> bool: return g is MeshInstance3D and ((g as MeshInstance3D).mesh is BoxMesh or (g as MeshInstance3D).mesh is CylinderMesh)):
			plain.append(b.name)
	check(plain.is_empty() and placed, "%s: none of %d things one can use is a plain box %s" % [where, n, plain])
