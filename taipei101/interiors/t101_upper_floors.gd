class_name T101UpperFloors
## Special floors: 85F-86F restaurants, 88F damper viewing level, 89F indoor observatory, 91F (doors to the
## outdoor deck), 101F and the Skyline 460 roof terrace (101RF).
## V: uses of these floors, observatory at 382 m (89F), outdoor deck on 91F, Skyline 460 roof terrace.
## E: all layouts, names (invented), furniture.

const STAIR_89_FOOT := Vector3(-18.8, 0, 3.36)      # foot on 88F; flight rises towards -Z to 89F (E)
const STAIR_WIDTH := 2.2
const STAIR_101 := Rect2(0.8, -6.2, 5.0, 11.4)      # switchback stair 101F -> 101RF (E)


static func register(b: Dictionary) -> void:
	b[T101Spec.ZONE_RESTAURANT] = build_restaurant
	b[T101Spec.ZONE_OBSERVATORY] = build_observatory
	var stair := T101Stairs.footprint(Vector3(STAIR_89_FOOT.x, 0, STAIR_89_FOOT.z), Vector3(0, 0, -1), T101Spec.storey_height(88), STAIR_WIDTH)
	T101TowerFloor.extra_holes[89] = [stair]
	T101TowerFloor.extra_holes[T101Spec.SKYLINE_FLOOR] = [Rect2(STAIR_101.position.x, STAIR_101.position.y + 2.0, STAIR_101.size.x, STAIR_101.size.y - 2.0)]
	T101TowerFloor.special_builders[T101Spec.SKYLINE_FLOOR] = build_skyline


# ------------------------------------------------------------------------------------------- restaurants

static func build_restaurant(ctx: Dictionary) -> void:
	T101Offices._prep(ctx)
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var f : int = ctx.f
	var y : float = ctx.y
	var uh : float = ctx.usable_half
	var C := T101Spec.CORE_HALF
	var name := "Cloud Terrace" if f == 85 else "Jade Horizon Grill"
	var cuisine := "Taiwanese & Cantonese cuisine" if f == 85 else "Steak, seafood & wine"
	# Warm timber floor over the slab.
	kit.collide = false
	for poly in ctx.pieces:
		kit.cap("wood_floor", poly, y + 0.015, Vector3.UP)
	kit.collide = true
	# Host stand in front of the restaurant lift (R1, south face).
	var host := Vector3(5.1, y, C + 3.0)
	T101Props.put(root, "office_reception", Transform3D(Basis.from_scale(Vector3(0.6, 1, 0.8)), host))
	kit.solid_box("wood_dark", host + Vector3(0, 0.55, 0), Vector3(1.8, 1.1, 0.64))
	T101Fit.label(root, "%s\n%s  %s" % [name, T101Spec.floor_label(f), cuisine], Vector3(5.1, y + 2.9, C + 0.06), T101Fit.facing(Vector3.BACK), 56, Color(1.0, 0.86, 0.6))
	# Window tables (two rows) all round, chairs as MultiMesh.
	var body := StaticBody3D.new()
	body.name = "Tables"
	root.add_child(body)
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		for row in 2:
			var d := uh - 1.4 - row * 3.2
			var s := -uh + 2.5
			while s < uh - 2.5:
				var p3 := n * d + t * s
				var p := Vector2(p3.x, p3.z)
				if absf(p3.dot(t)) <= absf(p3.dot(n)) and T101Offices._free(ctx, p, 1.1, [Rect2(1.0, C, 9.0, 5.0), Rect2(-C - 2.0, -C - 6.0, 2.0 * C + 4.0, 6.0), Rect2(C, -8.0, 6.0, 8.0)]):
					var c := Vector3(p.x, y, p.y)
					T101Props.put(root, "rest_table", Transform3D(Basis(Vector3.UP, atan2(-t.z, t.x)), c), Color(0.34, 0.06, 0.05) if f == 85 else Color(0.08, 0.10, 0.14))
					T101Escalator._add_box(body, Transform3D(Basis.IDENTITY, c + Vector3(0, 0.38, 0)), Vector3(1.1, 0.76, 1.1))
				s += 3.0
	# Kitchen across the north arm (wall + staff door), bar on the east arm.
	var kz := -C - 6.0
	kit.wall("wall_panel_wood", Vector2(-C - 2.0, kz), Vector2(C + 2.0, kz), y, y + ctx.ceil_h, 0.2)
	kit.wall("wall_panel_wood", Vector2(-C - 2.0, -C), Vector2(-C - 2.0, kz), y, y + ctx.ceil_h, 0.2)
	kit.wall("wall_panel_wood", Vector2(C + 2.0, -C), Vector2(C + 2.0, kz), y, y + ctx.ceil_h, 0.2)
	T101Fit.locked_door(kit, root, Vector3(0, y, kz - 0.12), Vector3(0, 0, -1), "Kitchen", "Kitchen: staff only.", 1.4, 2.3)
	var bar := Vector3(C + 4.5, y, -4.0)
	for i in 3:
		T101Props.stand(kit, root, "bar_front", bar + Vector3(0, 0, (i - 1) * 2.4), PI * 0.5, Vector3(2.4, 1.1, 0.72), Color(0.34, 0.06, 0.05))
		T101Props.stand(kit, root, "bar_back", bar + Vector3(-1.95, 0, (i - 1) * 2.4), PI * 0.5, Vector3(2.4, 2.3, 0.7))
	T101Fit.label(root, "Bar", bar + Vector3(-1.85, 2.6, 0), T101Fit.facing(Vector3.RIGHT), 48, Color(1.0, 0.86, 0.6))
	for p in [Vector3(0, y + 2.6, uh - 4.0), Vector3(0, y + 2.6, -uh + 3.0), Vector3(uh - 4.0, y + 2.6, 0), Vector3(-uh + 4.0, y + 2.6, 0)]:
		T101Fit.window_light(root, p, 0.9, 16.0, Color(1.0, 0.82, 0.6))


# ------------------------------------------------------------------------------------------- observatory

static func build_observatory(ctx: Dictionary) -> void:
	match ctx.f:
		88:
			_level_88(ctx)
		89:
			_level_89(ctx)
		91:
			_level_91(ctx)
		101:
			_level_101(ctx)


## Glass balustrade around the damper well (88F-89F).
static func _well_balustrade(kit: MeshKit, y: float) -> void:
	var w := T101TowerFloor.DAMPER_WELL
	var c := [Vector2(w.position.x, w.position.y), Vector2(w.end.x, w.position.y), Vector2(w.end.x, w.end.y), Vector2(w.position.x, w.end.y)]
	for i in 4:
		var a : Vector2 = c[i]
		var b : Vector2 = c[(i + 1) % 4]
		kit.wall("glass_clear", a, b, y, y + 1.15, 0.04)
		kit.collide = false
		kit.wall("ornament_bronze", a, b, y + 1.15, y + 1.22, 0.1)
		kit.collide = true


static func _level_88(ctx: Dictionary) -> void:
	T101Offices._prep(ctx)
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var C := T101Spec.CORE_HALF
	_well_balustrade(kit, y)
	_carpet(ctx, 5.6)
	# What there is to know about the ball, round it (WP-232: the words hung in the air before its glass).
	T101Prints.stand(kit, root, "tw_panel_a", Vector3(-10.2, y, 3.2), -PI * 0.5, Vector3(1.3, 2.1, 0.3))
	T101Prints.stand(kit, root, "tw_panel_b", Vector3(10.2, y, -3.4), PI * 0.5, Vector3(1.3, 2.1, 0.3))
	T101Prints.stand(kit, root, "tw_panel_b", Vector3(-10.2, y, -3.2), -PI * 0.5, Vector3(1.3, 2.1, 0.3))
	T101Prints.stand(kit, root, "tw_panel_a", Vector3(10.2, y, 3.6), PI * 0.5, Vector3(1.3, 2.1, 0.3))
	T101Props.stand(kit, root, "tw_damper_model", Vector3(9.6, y, 0.2), PI * 0.5, Vector3(0.8, 1.5, 0.8))
	for x : float in [-3.4, 3.4]:
		T101Props.stand(kit, root, "tw_bench", Vector3(x, y, -9.9), 0.0, Vector3(2.6, 0.44, 0.74), Color(0.20, 0.37, 0.38))
	T101Props.stand(kit, root, "tw_bench", Vector3(-10.4, y, 0.0), PI * 0.5, Vector3(2.6, 0.44, 0.74), Color(0.20, 0.37, 0.38))
	# Wind simulator: cycles the damper's demonstration wind level. Its desk stands at the rail.
	kit.box("black_metal", Vector3(4.0, y + 0.52, 7.86), Vector3(0.52, 1.04, 0.30))
	kit.box("steel_brushed", Vector3(4.0, y + 1.055, 7.86), Vector3(0.58, 0.03, 0.36))
	T101Button.create(root, Transform3D(T101Fit.facing(Vector3.BACK), Vector3(4.0, y + 0.86, 8.04)), Vector3(0.3, 0.2, 0.06),
		"Wind simulator: change wind", func(): _cycle_wind(), T101Materials.get_material("emissive_sign_red"))
	T101Fit.label(root, "風力模擬  Wind simulator", Vector3(4.0, y + 0.66, 8.014), T101Fit.facing(Vector3.BACK), 22, Color(1, 0.75, 0.6), 0.0032)
	# Jewellery / coral gallery (north arm): lit cases before a dark wall, benches between them.
	var gz := -C - 7.6
	kit.box("deck_panel", Vector3(0, y + 1.5, gz - 2.4), Vector3(23.0, 3.0, 0.22))
	kit.collide = false
	kit.box("ornament_bronze", Vector3(0, y + 3.02, gz - 2.4), Vector3(23.04, 0.05, 0.26))
	kit.box("emissive_warm", Vector3(0, y + 2.94, gz - 2.27), Vector3(22.4, 0.02, 0.05))
	kit.collide = true
	for k in 6:
		T101Props.stand(kit, root, "mall_case", Vector3(-10.0 + k * 4.0, y, gz), 0.0, Vector3(1.6, 1.0, 0.6))
	for k in 5:
		T101Props.stand(kit, root, "mall_case", Vector3(-8.0 + k * 4.0, y, gz - 1.9), 0.0, Vector3(1.6, 1.0, 0.6))
	T101Fit.label(root, "珠寶珊瑚藝廊  Jewellery & Coral Gallery", Vector3(0, y + 2.45, gz - 2.27), T101Fit.facing(Vector3.BACK), 60, Color(1.0, 0.86, 0.6))
	T101Fit.label(root, "出口  Exit: lifts to 5F", Vector3(-1.7, y + 3.12, C + 0.06), T101Fit.facing(Vector3.BACK), 52, Color(0.5, 1.0, 0.6))
	T101Fit.label(root, "往89樓  Stairs up to 89F", STAIR_89_FOOT + Vector3(0, y + 2.6, 1.0), T101Fit.facing(Vector3.BACK), 36, Color(0.95, 0.85, 0.6))
	for q in [T101LiftPlan.FACE_EAST, T101LiftPlan.FACE_SOUTH]:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		for s : float in [-6.0, 6.0]:
			T101Props.stand(kit, root, "tw_bench", _on(n * (float(ctx.usable_half) - 3.4) + t * s, y), atan2(n.x, n.z), Vector3(2.6, 0.44, 0.74), Color(0.40, 0.19, 0.10))
	T101Props.stand(kit, root, "mrt_bins", Vector3(6.6, y, C + 0.5), 0.0, Vector3(1.36, 1.0, 0.44))
	T101Fit.battery_lamp(root, Vector3(-4.6, y + 2.75, C + 0.02), Vector3.BACK)
	T101Fit.battery_lamp(root, Vector3(-1.7, y + 2.9, -C - 0.02), Vector3.FORWARD)
	_stairs_89(ctx)
	_observatory_lights(ctx)


static func _on(p: Vector3, y: float) -> Vector3:
	return Vector3(p.x, y, p.z)


## A carpet [param wide] m wide along the windows, a thread of bronze between it and the stone.
static func _carpet(ctx: Dictionary, wide: float) -> void:
	var kit : MeshKit = ctx.kit
	var hw : float = ctx.hw
	kit.collide = false
	kit.ring_cap("carpet_grey", T101Plan.outline(hw, T101TowerFloor.FACADE_INSET + 0.02), T101Plan.outline(hw, wide), float(ctx.y) + 0.006, Vector3.UP)   # 4 mm under the lifts' thresholds (91F: they lay in one plane, WP-238)
	kit.ring_cap("ornament_bronze", T101Plan.outline(hw, wide), T101Plan.outline(hw, wide + 0.05), float(ctx.y) + 0.008, Vector3.UP)
	kit.collide = true


static func _cycle_wind() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var d := tree.get_first_node_in_group(&"t101_damper")
	if d:
		d.next_wind_level()


static func _stairs_89(ctx: Dictionary) -> void:
	var body := StaticBody3D.new()
	body.name = "Stairs"
	ctx.root.add_child(body)
	var foot := STAIR_89_FOOT + Vector3(0, T101Spec.elevation(88), 0)
	T101Stairs.flight(ctx.kit, body, foot, Vector3(0, 0, -1), T101Spec.storey_height(88), STAIR_WIDTH, "granite_dark", "ornament_bronze")


static func _level_89(ctx: Dictionary) -> void:
	T101Offices._prep(ctx)
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var uh : float = ctx.usable_half
	var C := T101Spec.CORE_HALF
	_well_balustrade(kit, y)
	# Balustrade around the stair opening down to 88F.
	var hole : Rect2 = T101TowerFloor.extra_holes[89][0]
	kit.wall("glass_clear", Vector2(hole.position.x, hole.position.y + 0.9), Vector2(hole.position.x, hole.end.y), y, y + 1.1, 0.04)
	kit.wall("glass_clear", Vector2(hole.end.x, hole.position.y + 0.9), Vector2(hole.end.x, hole.end.y), y, y + 1.1, 0.04)
	kit.wall("glass_clear", Vector2(hole.position.x, hole.end.y), Vector2(hole.end.x, hole.end.y), y, y + 1.1, 0.04)
	T101Fit.label(root, "Stairs down to 88F: Damper viewing, exit lifts", Vector3(hole.get_center().x, y + 2.4, hole.position.y - 0.2), T101Fit.facing(Vector3(0, 0, -1)), 30, Color(0.95, 0.85, 0.6))
	T101Fit.label(root, "89F  INDOOR OBSERVATORY   382 m", Vector3(1.7, y + 3.1, C + 0.06), T101Fit.facing(Vector3.BACK), 60, Color(1.0, 0.86, 0.55))
	T101Fit.label(root, "U1  Outdoor deck 91F  |  101F", Vector3(-6.95, y + 2.75, -9.15), T101Fit.facing(Vector3.LEFT), 32, Color(0.95, 0.85, 0.6))
	_carpet(ctx, 5.6)
	# What is seen from each side: a desk along the window with the picture and the names on it (V: directions of these landmarks from Taipei 101).
	var views := {T101LiftPlan.FACE_NORTH: "n", T101LiftPlan.FACE_EAST: "e", T101LiftPlan.FACE_SOUTH: "s", T101LiftPlan.FACE_WEST: "w"}
	for q in views:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		var yaw := atan2(-n.x, -n.z)          # its reader looks out
		T101Prints.stand(kit, root, "tw_view_" + views[q], _on(n * (uh + 0.05) + t * 2.0, y), yaw, Vector3(3.0, 0.95, 0.46))
		T101Prints.stand(kit, root, "tw_view_" + views[q], _on(n * (uh + 0.05) - t * 8.0, y), yaw, Vector3(3.0, 0.95, 0.46))
		for s in [-12.0, -4.0, 8.0, 14.0]:
			var p : Vector3 = n * (uh - 0.6) + t * s
			if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), ctx.usable_poly):
				T101Props.stand(kit, root, "scope", _on(p, y), atan2(n.x, n.z) + s * 0.02, Vector3(0.26, 1.1, 0.26))
		for s : float in [-2.6, 4.6]:          # a seat to look out from
			var p : Vector3 = n * (uh - 3.6) + t * s
			if !(q == T101LiftPlan.FACE_SOUTH and s > 0.0) and !(q == T101LiftPlan.FACE_WEST):
				T101Props.stand(kit, root, "tw_bench", _on(p, y), atan2(n.x, n.z), Vector3(2.6, 0.44, 0.74), Color(0.40, 0.19, 0.10))
	# The gift shop on the west arm, clear of the stair opening (z -3.4..3.4): a wall of goods, shelves, a table of books, the till.
	var gs := Vector3(-C - 6.0, y, -17.0)
	kit.box("deck_panel", Vector3(gs.x - 3.4, y + 1.5, -12.6), Vector3(0.2, 3.0, 12.6))
	for k in 5:
		T101Props.stand(kit, root, "gift_shelf", gs + Vector3(0, 0, k * 2.2), 0.0, Vector3(2.0, 1.5, 0.55))
	for k in 4:
		T101Props.stand(kit, root, "mall_wall_goods", Vector3(gs.x - 3.28, y, -17.4 + k * 3.2), PI * 0.5, Vector3(3.0, 2.4, 0.5))
	T101Props.stand(kit, root, "mall_table_books", gs + Vector3(2.4, 0, 1.6), 0.3, Vector3(1.6, 1.1, 0.9))
	T101Props.stand(kit, root, "mall_till", gs + Vector3(2.7, 0, 5.8), PI * 0.5, Vector3(1.84, 1.1, 0.72))
	T101Fit.label(root, "觀景台禮品店  Observatory Gift Shop", Vector3(gs.x - 3.28, y + 2.72, -12.6), T101Fit.facing(Vector3.RIGHT), 56, Color(1, 0.88, 0.6))
	# The cafe on the east arm: its counter before a wall of its own, tables.
	var cafe := Vector3(C + 5.0, y, 6.0)
	kit.box("wood_dark", Vector3(cafe.x + 2.35, y + 1.4, cafe.z), Vector3(0.18, 2.8, 7.0))
	for i in 2:
		T101Props.stand(kit, root, "cafe_front", cafe + Vector3(0, 0, -1.5 + i * 3.03), -PI * 0.5, Vector3(3.0, 1.1, 0.78))
		T101Props.stand(kit, root, "bar_back", cafe + Vector3(2.25, 0, -1.25 + i * 2.5), -PI * 0.5, Vector3(2.4, 2.3, 0.4))
	T101Fit.label(root, "Cafe 382", Vector3(cafe.x + 2.25, y + 2.56, cafe.z), T101Fit.facing(Vector3.LEFT), 54, Color(1, 0.88, 0.6))
	for i in 3:
		T101Props.stand(kit, root, "food_table", Vector3(C + 1.9, y, 1.6 + i * 3.2), PI * 0.5 + 0.12 * (i - 1), Vector3(0.72, 0.76, 1.16), Color(0.40, 0.27, 0.16))
	# By the lift from 5F: the desk for the audio guides, stamps, the letter boxes (post from 382 m), the wall to be photographed at.
	T101Props.stand(kit, root, "office_reception", Vector3(8.0, y, C + 4.0), 0.0, Vector3(3.0, 1.1, 0.8))
	T101Fit.label(root, "語音導覽  Audio guides", Vector3(8.0, y + 0.78, C + 4.445), T101Fit.facing(Vector3.BACK), 30, Color(1, 1, 1), 0.0034)
	T101Prints.stand(kit, root, "tw_photo_wall", Vector3(-7.4, y, C + 0.9), 0.0, Vector3(3.7, 2.6, 0.16))
	T101Props.stand(kit, root, "tw_stamp_desk", Vector3(-3.2, y, C + 4.6), 0.4, Vector3(1.0, 0.95, 1.0))
	for i in 2:
		T101Props.stand(kit, root, "postbox", Vector3(4.4 + i * 0.75, y, C + 0.55), 0.0, Vector3(0.56, 1.19, 0.54), Color(0.05, 0.28, 0.14) if i == 0 else Color(0.55, 0.04, 0.03))
	T101Fit.label(root, "從382公尺寄出  Posted from 382 m", Vector3(4.8, y + 1.75, C + 0.03), T101Fit.facing(Vector3.BACK), 26, Color(0.95, 0.85, 0.6), 0.0034)
	# The guard's post on the south-east corner: he left the emergency radio on (T101FloorLoot puts it on the desk).
	T101Props.stand(kit, root, "guard_desk", Vector3(12.0, y, 12.3), 0.0, Vector3(1.5, 0.76, 0.62))
	T101Props.put(root, "chair_wood", Transform3D(Basis(Vector3.UP, PI - 0.5), Vector3(12.35, y, 11.4)))
	T101Props.put(root, "blanket_lie", Transform3D(Basis(Vector3.UP, 0.3), Vector3(14.1, y + 0.28, 11.7)), Color(0.30, 0.34, 0.24))
	T101Props.put(root, "water_jugs", Transform3D(Basis(Vector3.UP, -0.4), Vector3(13.6, y, 13.2)))
	T101Props.put(root, "lantern_camp", Transform3D(Basis.IDENTITY, Vector3(13.2, y, 12.3)))
	T101Props.put(root, "logbook", Transform3D(Basis(Vector3.UP, 0.2), Vector3(11.55, y + 0.765, 12.35)))
	T101Props.stand(kit, root, "mrt_bins", Vector3(C + 0.5, y, -6.4), PI * 0.5, Vector3(1.36, 1.0, 0.44))
	T101Fit.battery_lamp(root, Vector3(3.9, y + 2.9, C + 0.02), Vector3.BACK)
	T101Fit.battery_lamp(root, Vector3(-3.6, y + 2.9, -C - 0.02), Vector3.FORWARD)
	# Visitors walking the window ring.
	var ring := C + (uh - C) * 0.55
	T101Walkers.create(root, [T101Walkers.rect_loop(Rect2(-ring, -ring, 2.0 * ring, 2.0 * ring), y)], 6.0, 89)
	_observatory_lights(ctx)


static func _level_91(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var hw : float = ctx.hw
	T101Fit.label(root, "戶外觀景台  391.8 m\nOutdoor deck. Open in good weather.", Vector3(-6.95, y + 2.45, -6.6), T101Fit.facing(Vector3.LEFT), 30, Color(0.95, 0.9, 0.7))
	_carpet(ctx, 1.6)
	# Threshold plates bridging the slab edge to the deck at each door.
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var p := n * (hw - 0.2)
		var t := T101LiftPlan.face_tangent(q)
		kit.box("steel_brushed", Vector3(p.x, y + 0.01, p.z), (Vector3(2.4, 0.04, 2.4) - n.abs() * 1.2))
		kit.collide = false        # WP-232: a mat to leave the rain on, umbrellas, a seat, which way out
		kit.box("rubber", _on(n * (hw - 1.75), y + 0.008), Vector3(2.4, 0.016, 2.4) - n.abs() * 0.9)
		kit.collide = true
		T101Props.stand(kit, root, "umbrella_stand", _on(n * (hw - 0.85) + t * 1.75, y), 0.4 * q, Vector3(0.34, 0.9, 0.34))
		if q != T101LiftPlan.FACE_NORTH:
			T101Props.stand(kit, root, "tw_bench", _on(n * (hw - 3.9) + t * 4.4, y), atan2(n.x, n.z), Vector3(2.6, 0.44, 0.74), Color(0.40, 0.19, 0.10))
		T101Props.put(root, "mrt_exit_lamp", Transform3D(T101Fit.facing(-n), _on(n * (hw - 1.15), y + float(ctx.ceil_h) - 0.32)))
	T101Fit.battery_lamp(root, Vector3(-6.96, y + 2.9, -6.6), Vector3.LEFT)
	_observatory_lights(ctx)


static func _level_101(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var r := STAIR_101
	T101Fit.label(root, "101樓\nSkyline 460: stairs to the roof terrace", Vector3(r.position.x - 0.1, y + 2.6, 0), T101Fit.facing(Vector3.LEFT), 36, Color(1.0, 0.86, 0.55))
	_carpet(ctx, 2.2)
	# What one puts on before going out on the roof, by the stairs (WP-232).
	T101Props.stand(kit, root, "tw_harness", Vector3(7.7, y, -2.6), -PI * 0.5, Vector3(2.4, 1.9, 0.6))
	T101Props.stand(kit, root, "s_locker", Vector3(7.9, y, -0.6), -PI * 0.5, Vector3(0.5, 1.88, 0.5))
	T101Props.stand(kit, root, "s_locker", Vector3(7.9, y, -0.08), -PI * 0.5, Vector3(0.5, 1.88, 0.5))
	T101Props.stand(kit, root, "tw_bench", Vector3(7.7, y, 2.2), -PI * 0.5, Vector3(2.6, 0.44, 0.74), Color(0.40, 0.19, 0.10))
	T101Props.stand(kit, root, "mall_planter", Vector3(-9.2, y, 7.6), 0.3, Vector3(0.62, 1.2, 0.62))
	T101Props.stand(kit, root, "mall_planter", Vector3(-3.0, y, -8.9), 0.8, Vector3(0.62, 1.2, 0.62))
	T101Fit.battery_lamp(root, Vector3(-3.38, y + 2.9, -9.15), Vector3.RIGHT)
	# Lounge furniture on the west half.
	for i in 4:
		var p := Vector3(-8.0, y, -6.0 + i * 4.0)
		T101Props.stand(kit, root, "lobby_sofa", p, PI * 0.5, Vector3(2.2, 0.75, 0.86), Color(0.30, 0.15, 0.08))
		T101Props.stand(kit, root, "tea_table", p + Vector3(1.3, 0, 0), PI * 0.5, Vector3(1.1, 0.42, 0.55))
	for i in 2:
		T101Props.stand(kit, root, "bar_front", Vector3(-3.2 + i * 2.4, y, 6.6), PI, Vector3(2.4, 1.1, 0.72), Color(0.30, 0.15, 0.08))
		T101Props.stand(kit, root, "bar_back", Vector3(-3.2 + i * 2.4, y, 9.2), PI, Vector3(2.4, 2.3, 0.4))
	_stairs_101(ctx)
	_observatory_lights(ctx)


## Switchback stair from 101F (438 m) to the roof terrace (451 m): three flights inside an enclosure.
static func _stairs_101(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var body := StaticBody3D.new()
	body.name = "Stairs101"
	ctx.root.add_child(body)
	var y0 := T101Spec.elevation(101)
	var y1 := T101Spec.SKYLINE_460_DECK
	var r := STAIR_101
	var lane_a := r.position.x + 1.15   # the flights' glass clears the enclosure walls (WP-140: 5 mm apart)
	var lane_b := r.end.x - 1.15
	var z_lo := r.position.y + 2.0      # landing edge (north)
	var z_hi := r.end.y - 2.0           # landing edge (south)
	var rise := (y1 - y0) / 3.0
	# Flight 1 (lane A) north from z_hi, landing, flight 2 (lane B) south, landing, flight 3 (lane A) north.
	var top1 := T101Stairs.flight(kit, body, Vector3(lane_a, y0, z_hi), Vector3(0, 0, -1), rise, 2.0)
	T101Rects.slab(kit, "granite_dark", Rect2(r.position.x, r.position.y, r.size.x, z_lo - r.position.y), top1.y, 0.25, "concrete")
	var top2 := T101Stairs.flight(kit, body, Vector3(lane_b, top1.y, z_lo), Vector3(0, 0, 1), rise, 2.0)
	T101Rects.slab(kit, "granite_dark", Rect2(r.position.x, z_hi, r.size.x, r.end.y - z_hi), top2.y, 0.25, "concrete")
	T101Stairs.flight(kit, body, Vector3(lane_a, top2.y, z_hi), Vector3(0, 0, -1), y1 - top2.y, 2.0)
	# A wall between the flights: the 70 cm gap was just wide enough to fall into from the terrace, and to be held fast in (0250).
	kit.box("wall_plaster", Vector3((lane_a + lane_b) * 0.5, (y0 + y1 - 0.6) * 0.5, (z_lo + z_hi) * 0.5), Vector3(lane_b - lane_a - 2.1, y1 - 0.6 - y0, z_hi - z_lo - 0.1))
	# Enclosure above the 101F ceiling (and up to the roof), with the stair room open at the bottom.
	var yc : float = y0 + ctx.ceil_h
	for e in [[Vector2(r.position.x, r.position.y), Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y)],
			[Vector2(r.end.x, r.end.y), Vector2(r.position.x, r.end.y)], [Vector2(r.position.x, r.end.y), Vector2(r.position.x, r.position.y)]]:
		kit.wall("wall_plaster", e[0], e[1], yc + 0.012, y1 - T101Spec.STOREY_TOP_GAP, 0.15)   # ends inside the roof slab (WP-140); its foot clear of the ceiling's plane (WP-238)
	kit.wall("glass_clear", Vector2(r.position.x, r.position.y), Vector2(r.position.x, r.end.y - 2.2), y0, yc, 0.04)
	for p in [Vector3(r.get_center().x, top1.y + 2.5, r.position.y + 1.0), Vector3(r.get_center().x, top2.y + 2.5, r.end.y - 1.0)]:
		T101Fit.window_light(ctx.root, p, 0.8, 8.0)


## 101RF: the stair room inside the spire housing, opening onto the Skyline 460 terrace (451 m).
static func build_skyline(f: int) -> Node3D:
	var root := Node3D.new()
	root.name = "T_101RF"
	var kit := T101Fit.new_kit()
	var y := T101Spec.SKYLINE_460_DECK
	kit.set_material("wall_plaster", StreetKit.wall_material("indoor_office", y + 6.0, 6.0, y))
	var half := 6.3
	var room := T101Rects.mm(-half, -half, half, half)
	for r in T101Rects.subtract(room, T101TowerFloor.extra_holes[T101Spec.SKYLINE_FLOOR]):
		T101Rects.slab(kit, "deck_stone", r, y + 0.012, 0.3, "concrete")   # 1.2 cm over the deck paving it overlaps (WP-140)
	# Inner lining of the housing (the exterior shell is single-sided), door gap on the south side.
	kit.wall("wall_plaster", Vector2(-half, -half), Vector2(half, -half), y, y + 2.5, 0.12)
	kit.wall("wall_plaster", Vector2(-half, -half), Vector2(-half, half), y, y + 2.5, 0.12)
	kit.wall("wall_plaster", Vector2(half, -half), Vector2(half, half), y, y + 2.5, 0.12)
	kit.wall("wall_plaster", Vector2(-half, half), Vector2(-0.85, half), y, y + 2.5, 0.12)
	kit.wall("wall_plaster", Vector2(0.85, half), Vector2(half, half), y, y + 2.5, 0.12)
	kit.wall("wall_plaster", Vector2(-0.85, half), Vector2(0.85, half), y + 2.15, y + 2.5, 0.12)
	kit.collide = false
	var yc := y + 2.47   # WP-140: 3 cm under the housing roof's own underside (they were coplanar)
	kit.face("ceiling", [Vector3(-half, yc, -half), Vector3(half, yc, -half), Vector3(half, yc, half), Vector3(-half, yc, half)], Vector3.DOWN)
	kit.collide = true
	# Railing round the stair opening.
	var hole : Rect2 = T101TowerFloor.extra_holes[T101Spec.SKYLINE_FLOOR][0]
	for e : Array in [[Vector2(hole.position.x, hole.position.y), Vector2(hole.position.x, hole.end.y)], [Vector2(hole.position.x, hole.end.y), Vector2(hole.end.x, hole.end.y)]]:
		kit.wall("glass_clear", e[0], e[1], y, y + 1.0, 0.04)
		kit.wall("steel_brushed", e[0], e[1], y + 1.0, y + 1.06, 0.07)
	T101Fit.label(root, "SKYLINE 460\nRoof terrace  101RF\n460 m above sea level", Vector3(0, y + 1.7, -half + 0.08), T101Fit.facing(Vector3.BACK), 44, Color(1.0, 0.86, 0.55))
	T101Fit.window_light(root, Vector3(0, y + 2.1, 0), 0.8, 9.0)
	T101Props.stand(kit, root, "tw_harness", Vector3(-5.2, y, -1.4), PI * 0.5, Vector3(2.4, 1.9, 0.6))        # WP-232
	T101Props.stand(kit, root, "tw_bench", Vector3(-5.6, y, 2.6), PI * 0.5, Vector3(2.6, 0.44, 0.74), Color(0.40, 0.19, 0.10))
	T101Props.put(root, "mrt_exit_lamp", Transform3D(T101Fit.facing(Vector3.FORWARD), Vector3(0, y + 2.18, half - 0.30)) * Transform3D(Basis.from_scale(Vector3(0.8, 0.8, 0.8)), Vector3.ZERO))
	T101Fit.battery_lamp(root, Vector3(1.6, y + 2.2, half - 0.07), Vector3.FORWARD)
	T101Fit.battery_lamp(root, Vector3(-2.0, y + 2.2, -half + 0.07), Vector3.BACK)
	kit.build_into(root, "Skyline", true, PhysicsLayers.ENVIRONMENT)
	T101Props.flush_goods(root)
	return root


## Lamplight for the dark floors (KI-091): it hangs at the height of a standing lamp, not under the ceiling, so that the ceiling and the walls get their share
## (lit from right below it the ceiling was black by night, with every lamp in it burning).
static func _observatory_lights(ctx: Dictionary) -> void:
	var y : float = ctx.y + ctx.ceil_h * 0.52
	var r : float = (T101Spec.CORE_HALF + ctx.hw) * 0.5 if ctx.hw > T101Spec.CORE_HALF + 4.0 else float(ctx.hw) * 0.62       # (101F is as wide as the core below it)
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		if ctx.f in [88, 89]:       # round the ball
			T101Fit.window_light(ctx.root, (n + t) * 9.7 + Vector3(0, y, 0), 0.8, 9.0, Color(1.0, 0.9, 0.75))
		T101Fit.window_light(ctx.root, n * r + Vector3(0, y, 0), 1.3, 17.0, Color(1.0, 0.9, 0.75))
		T101Fit.window_light(ctx.root, (n + t) * r * 0.86 + Vector3(0, y, 0), 1.2, 16.0, Color(1.0, 0.9, 0.75))
