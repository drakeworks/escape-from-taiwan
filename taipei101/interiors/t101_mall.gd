class_name T101Mall
## Taipei 101 Mall interiors, B1-5F (V: mall on B1-5F, atrium under a ruyi-shaped roof, food court on B1,
## connection to the tower's observatory entrance on 5F; E: plan layout, shop sizes, escalator positions).
##
## Podium plan (west of the tower), every level:
##   atrium (void from 2F up) along the long axis, galleries around it, two shop rows each side with a
##   back corridor between them, cross corridors at the west, middle (south entrance axis) and east,
##   a west service strip (stairs, toilets, back-of-house) and a connection east into the tower.
## Shop names are invented (no real brands).

const P := T101SiteLayout.PODIUM            # x -176..-30, z -82..42
const ATRIUM := Rect2(-150, -30, 100, 20)   # E
const CONCOURSE := Rect2(-160, -35, 120, 30)
const N_ROW := Rect2(-160, -56, 116, 21)    # front z = -35
const N_BACK := Rect2(-160, -62, 124, 6)    # corridor
const NB_ROW := Rect2(-160, -81.4, 124, 19.4) # front z = -62
const S_ROW := Rect2(-160, -5, 116, 21)     # front z = -5
const S_BACK := Rect2(-160, 16, 124, 6)
const SB_ROW := Rect2(-160, 22, 124, 19.4)  # front z = 22
const CROSS_W := Rect2(-166, -62, 6, 84)
const CROSS_C := Rect2(-108, -81.4, 16, 122.8)
const CROSS_E := Rect2(-44, -62, 8, 84)
const WEST_AXIS := Rect2(-175.4, -26, 9.4, 12)
const EAST_LINK := Rect2(-40, -26, 10, 12)
const SERVICE_W := Rect2(-175.4, -81.4, 9.4, 122.8)
const RAMP_TUNNEL := Rect2(-142, -82, 13, 35)   # B1 only: vehicle ramp to B2 passes through
const ESC_N_X := -121.0                          # foot of the north escalator pair (rises to +X)
const ESC_S_X := -90.0                           # foot of the south pair (rises to +X)
const ESC_RUN := 10.912                          # 6.3 m at 30 degrees
const LEVELS := [-1, 1, 2, 3, 4, 5]
const TOWER_MOUTH := 26.0                        # half the width of the way from the mall into the tower


static func ceiling_h() -> float:
	return T101Spec.RETAIL_STOREY - 1.2


static func _esc_strip(north: bool, f: int) -> Rect2:
	# Void strip that carries the escalator pair, inside the atrium next to a gallery.
	var x0 := (ESC_N_X if north else ESC_S_X) - 2.4
	var z0 := ATRIUM.position.y if north else ATRIUM.end.y - 2.4
	return Rect2(x0, z0, ESC_RUN + 4.8, 2.4)


## Holes in the slab of level [param f].
static func slab_holes(f: int) -> Array:
	var holes := []
	if f >= 2:
		# Atrium void, minus the escalator landing pads (which bridge to the galleries).
		var pads := []
		for north in [true, false]:
			var strip := _esc_strip(north, f)
			pads.append(Rect2(strip.position.x, strip.position.y, 2.4, 2.4))
			pads.append(Rect2(strip.end.x - 2.4, strip.position.y, 2.4, 2.4))
		holes.append_array(T101Rects.subtract(ATRIUM, pads))
	if f == 1:
		# B1 -> 1F escalator opening (south pair only reaches B1).
		holes.append(Rect2(ESC_S_X, ATRIUM.end.y - 2.4, ESC_RUN, 2.4))
	if f == -1:
		holes.append(Rect2(T101SiteLayout.RAMP.position.x, P.position.y, T101SiteLayout.RAMP.size.x, T101SiteLayout.RAMP.end.y - P.position.y))
	return holes


static func build_level(f: int) -> Node3D:
	var root := Node3D.new()
	root.name = "Mall_" + T101Spec.floor_label(f)
	var kit := T101Fit.new_kit()
	var y := T101Spec.elevation(f)
	var h := T101Spec.storey_height(f)
	var ch := ceiling_h()
	var body := Rect2(P.position.x + 0.6, P.position.y + 0.6, P.size.x - 0.6, P.size.y - 1.2)   # inside the facade
	var holes := slab_holes(f)
	for r in T101Rects.subtract(body, holes):
		T101Rects.slab(kit, "marble_floor", r, y, 0.35, "concrete")
	# Balustrades around voids (glass + steel rail).
	for hole in holes:
		if f == -1:
			continue
		_balustrade_around(kit, hole, y)
	_ceiling(kit, root, f, y, ch, holes)
	_service_strip(kit, root, f, y, h)
	if f == -1:
		_ramp_tunnel(kit, y, h)
	_shop_rows(kit, root, f, y, ch)
	_atrium_features(kit, root, f, y)
	_escalators(root, f, y)
	# Interior lining of the outer walls above the shopfronts (the exterior stone is single-sided).
	_lining(kit, f, y, h)
	kit.build_into(root, "Mall", true, PhysicsLayers.ENVIRONMENT)
	T101Props.flush_goods(root)
	# Shoppers: round the atrium galleries and along the back corridors.
	var loops := [T101Walkers.rect_loop(ATRIUM.grow(2.4), y), T101Walkers.rect_loop(N_BACK, y, 2.0), T101Walkers.rect_loop(S_BACK, y, 2.0)]
	if f == 1:
		loops.append(T101Walkers.rect_loop(ATRIUM, y, 4.0))
	T101Walkers.create(root, loops, 9.0, 500 + f)
	return root


static func _balustrade_around(kit: MeshKit, r: Rect2, y: float) -> void:
	var c := [Vector2(r.position.x, r.position.y), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y), Vector2(r.position.x, r.end.y)]
	for i in 4:
		var a : Vector2 = c[i]
		var b : Vector2 = c[(i + 1) % 4]
		if (a - b).length() < 0.5:
			continue
		kit.collide = true
		kit.wall("glass_clear", a, b, y, y + 1.05, 0.04)
		kit.collide = false
		kit.wall("steel_brushed", a, b, y + 1.05, y + 1.12, 0.08)
		kit.collide = true


static func _ceiling(kit: MeshKit, root: Node3D, f: int, y: float, ch: float, holes: Array) -> void:
	var yc := y + ch
	var body := Rect2(P.position.x + 0.6, P.position.y + 0.6, P.size.x - 0.6, P.size.y - 1.2)
	var ceil_holes := []
	if f >= 1:
		ceil_holes.append(ATRIUM)   # atrium is open above 1F
	kit.collide = false
	for r in T101Rects.subtract(body, ceil_holes):
		kit.face("ceiling", [Vector3(r.position.x, yc, r.position.y), Vector3(r.end.x, yc, r.position.y),
			Vector3(r.end.x, yc, r.end.y), Vector3(r.position.x, yc, r.end.y)], Vector3.DOWN)
	# Bulkhead faces around the atrium opening.
	if f >= 1:
		var a := ATRIUM
		for e in [[Vector2(a.position.x, a.position.y), Vector2(a.end.x, a.position.y)], [Vector2(a.end.x, a.position.y), Vector2(a.end.x, a.end.y)],
				[Vector2(a.end.x, a.end.y), Vector2(a.position.x, a.end.y)], [Vector2(a.position.x, a.end.y), Vector2(a.position.x, a.position.y)]]:
			kit.wall("white_paint", e[0], e[1], yc - 0.03, y + T101Spec.RETAIL_STOREY - T101Spec.STOREY_TOP_GAP, 0.3)
	if f == 5:
		# Skylight over the atrium, under the arched roof (V: ruyi-profile roof with skylight; E: detail).
		var ys := T101SiteLayout.PODIUM_HEIGHT - 0.2
		kit.face("glass_clear", [Vector3(ATRIUM.position.x, ys, ATRIUM.position.y), Vector3(ATRIUM.end.x, ys, ATRIUM.position.y),
			Vector3(ATRIUM.end.x, ys, ATRIUM.end.y), Vector3(ATRIUM.position.x, ys, ATRIUM.end.y)], Vector3.DOWN)
		var x := ATRIUM.position.x
		while x <= ATRIUM.end.x:
			kit.box("frame_metal", Vector3(x, ys, ATRIUM.get_center().y), Vector3(0.15, 0.3, ATRIUM.size.y))
			x += 4.0
		kit.box("frame_metal", Vector3(ATRIUM.get_center().x, ys, ATRIUM.get_center().y), Vector3(ATRIUM.size.x, 0.3, 0.2))
		# Solid roof underside outside the skylight.
		for r in T101Rects.subtract(body, [ATRIUM]):
			kit.face("ceiling", [Vector3(r.position.x, ys, r.position.y), Vector3(r.end.x, ys, r.position.y),
				Vector3(r.end.x, ys, r.end.y), Vector3(r.position.x, ys, r.end.y)], Vector3.DOWN)
	# Light panels along corridors and galleries.
	for r in [CONCOURSE, N_BACK, S_BACK, CROSS_C, CROSS_W, CROSS_E]:
		var lr : Rect2 = r
		var x := lr.position.x + 2.0
		while x < lr.end.x:
			var z := lr.position.y + 1.5
			while z < lr.end.y:
				if !(f >= 1 and ATRIUM.grow(-0.5).has_point(Vector2(x, z))):
					kit.box("emissive_white", Vector3(x, yc - 0.012, z), Vector3(1.0, 0.02, 1.0))
				z += 4.0
			x += 5.0
	kit.collide = true
	for p in [Vector3(-140, yc - 0.6, -20), Vector3(-100, yc - 0.6, -20), Vector3(-60, yc - 0.6, -20),
			Vector3(-130, yc - 0.6, -59), Vector3(-70, yc - 0.6, -59), Vector3(-130, yc - 0.6, 19), Vector3(-70, yc - 0.6, 19)]:
		T101Fit.fill_light(root, p, 1.1, 22.0, Color(1.0, 0.93, 0.84))


## West strip: stairs, toilets, staff areas behind locked doors; the west entrance axis passes through.
static func _service_strip(kit: MeshKit, root: Node3D, f: int, y: float, h: float) -> void:
	var s := SERVICE_W
	var wx := s.end.x
	# Wall along the strip's east side except at the west axis corridor.
	kit.wall("stone_beige", Vector2(wx, s.position.y), Vector2(wx, WEST_AXIS.position.y), y, y + h - T101Spec.STOREY_TOP_GAP, 0.3)
	kit.wall("stone_beige", Vector2(wx, WEST_AXIS.end.y), Vector2(wx, s.end.y), y, y + h - T101Spec.STOREY_TOP_GAP, 0.3)
	kit.wall("stone_beige", Vector2(s.position.x, WEST_AXIS.position.y), Vector2(wx, WEST_AXIS.position.y), y, y + h - T101Spec.STOREY_TOP_GAP, 0.3)
	kit.wall("stone_beige", Vector2(s.position.x, WEST_AXIS.end.y), Vector2(wx, WEST_AXIS.end.y), y, y + h - T101Spec.STOREY_TOP_GAP, 0.3)
	var doors := [[-70.0, "Fire stairs", "Fire stairs: emergency use only."], [-45.0, "Restrooms", "Restrooms are closed for cleaning."],
		[5.0, "Restrooms", "Restrooms are closed for cleaning."], [30.0, "Staff only", "Back of house. Staff only."]]
	for d in doors:
		T101Fit.locked_door(kit, root, Vector3(wx + 0.16, y, d[0]), Vector3.RIGHT, d[1], d[2], 1.4)
	if f == 2:
		T101Fit.label(root, "Skybridge to TWTC Exhibition Hall 1  >", Vector3(-166.2, y + 3.0, -20.0), T101Fit.facing(Vector3.RIGHT), 40, Color(0.95, 0.85, 0.6))
	elif f != 1:
		# Upper levels: the west axis ends at the facade with a window bay.
		kit.collide = false
		T101Props.put(root, "mall_bench", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-172.3, y, -20)))
		kit.collide = true


static func _ramp_tunnel(kit: MeshKit, y: float, h: float) -> void:
	var r := RAMP_TUNNEL
	for x in [r.position.x, r.end.x]:
		kit.wall("concrete", Vector2(x, r.position.y), Vector2(x, r.end.y), y, y + h - 0.04, 0.4)
	kit.wall("concrete", Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), y, y + h - 0.04, 0.4)


## Shop rows: each row is split into blocks by the cross corridors, blocks into shops.
static func _shop_rows(kit: MeshKit, root: Node3D, f: int, y: float, ch: float) -> void:
	var rows := [[N_ROW, -1, "north"], [NB_ROW, 1, "back_n"], [S_ROW, 1, "south"], [SB_ROW, -1, "back_s"]]
	var idx := 0
	for row in rows:
		var rect : Rect2 = row[0]
		var front_dir : int = row[1]          # +1: front faces -z (front edge at rect.position.y)... see below
		var blocks := T101Rects.subtract(rect, [CROSS_C, CROSS_E, CROSS_W, EAST_LINK])
		if f == -1 and row[2] in ["north", "back_n"]:
			# The cars' ramp comes down through the row: shops of full depth beside it, one before its end. (Cut up like the floors, the
			# strip before it ran on in front of the shops beside it, and two kitchens stood in one another.)
			blocks = []
			var t := RAMP_TUNNEL.grow(1.0)
			for b : Rect2 in T101Rects.subtract(rect, [CROSS_C, CROSS_E, CROSS_W]):
				if !b.intersects(t):
					blocks.append(b)
					continue
				blocks.append(Rect2(b.position, Vector2(t.position.x - b.position.x, b.size.y)))
				if b.end.y - t.end.y > 6.0:
					blocks.append(Rect2(t.position.x, t.end.y, t.size.x, b.end.y - t.end.y))
				blocks.append(Rect2(t.end.x, b.position.y, b.end.x - t.end.x, b.size.y))
		for b in blocks:
			if b.size.x < 6.0:
				continue
			var n := maxi(1, roundi(b.size.x / 12.5))
			var wdt := b.size.x / n
			for i in n:
				var cell := Rect2(b.position.x + i * wdt, b.position.y, wdt, b.size.y)
				# Front edge: the side facing the gallery / corridor.
				var front_z := rect.position.y if front_dir > 0 else rect.end.y
				var front_n := Vector3(0, 0, -1) if front_dir > 0 else Vector3(0, 0, 1)
				var kind := "shop"
				if f == -1 and row[2] == "north":
					kind = "food"
				var street : bool = f == 1 and row[2] in ["back_n", "back_s"]
				_shop(kit, root, cell, front_z, front_n, y, ch, f * 1000 + idx, kind, i == n - 1, street)
				idx += 1


## One shop: glass front with entrance, party walls, floor finish, sign, displays, light.
static func _shop(kit: MeshKit, root: Node3D, r: Rect2, front_z: float, n: Vector3, y: float, ch: float, seed_value: int,
		kind: String, last: bool, street_window: bool) -> void:
	var back_z := r.end.y if n.z < 0 else r.position.y
	var x0 := r.position.x
	var x1 := r.end.x
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 7919 + 17
	# Party walls (left always, right on the last shop of a block) and back wall.
	kit.wall("wall_plaster", Vector2(x0, front_z), Vector2(x0, back_z), y, y + ch, 0.2)
	if last:
		kit.wall("wall_plaster", Vector2(x1, front_z), Vector2(x1, back_z), y, y + ch, 0.2)
	if street_window:
		kit.collide = true
		kit.wall("glass_clear", Vector2(x0, back_z), Vector2(x1, back_z), y, y + ch, 0.05)
	else:
		kit.wall("wall_panel_wood" if rng.randf() < 0.5 else "wall_plaster", Vector2(x0, back_z), Vector2(x1, back_z), y, y + ch, 0.2)
	# Front: glazing either side of a 3.6 m entrance; bulkhead with the shop name above.
	var cx := (x0 + x1) * 0.5
	var door := 3.6 if kind != "food" else (x1 - x0 - 1.0)
	var fz := front_z
	if kind != "food":
		kit.wall("glass_clear", Vector2(x0 + 0.1, fz), Vector2(cx - door * 0.5, fz), y, y + 3.6, 0.04)
		kit.wall("glass_clear", Vector2(cx + door * 0.5, fz), Vector2(x1 - 0.1, fz), y, y + 3.6, 0.04)
		kit.collide = false
		for px in [x0 + 0.1, cx - door * 0.5, cx + door * 0.5, x1 - 0.1]:
			kit.box("frame_metal", Vector3(px, y + 1.8, fz), Vector3(0.08, 3.6, 0.08))
		kit.collide = true
	kit.wall("white_paint", Vector2(x0, fz), Vector2(x1, fz), y + 3.6, y + ch, 0.3)
	var front := Transform3D(T101Fit.facing(n), Vector3(cx, y, fz))   # +z out of the shop
	var which := absi(seed_value * 7 + seed_value / 3) % SHOP_GOODS.size()
	if kind != "food":
		T101Props.put(root, "mall_sign_%d" % which, front * Transform3D(Basis.IDENTITY, Vector3(0, 4.30, 0.152)), Color.WHITE, 0.1)
		T101Props.put(root, "mall_portal", front, Color.WHITE, 0.1)
	# Floor finish (visual) and fixtures.
	var inner := Rect2(x0 + 0.15, minf(fz, back_z) + 0.15, (x1 - x0) - 0.3, absf(back_z - fz) - 0.3)
	kit.collide = false
	var fin : String = ["wood_light", "marble_floor", "carpet_grey", "granite_dark"][rng.randi() % 4]
	kit.face(fin, [Vector3(inner.position.x, y + 0.01, inner.position.y), Vector3(inner.end.x, y + 0.01, inner.position.y),
		Vector3(inner.end.x, y + 0.01, inner.end.y), Vector3(inner.position.x, y + 0.01, inner.end.y)], Vector3.UP)
	kit.collide = true
	if kind == "food":
		_food_stall(kit, root, front, x1 - x0, absf(back_z - fz), seed_value, rng)
	else:
		_shop_fixtures(kit, root, front, x1 - x0, absf(back_z - fz), which, rng, !street_window)
	T101Fit.fill_light(root, Vector3(cx, y + ch - 0.4, inner.get_center().y), 0.7, 10.0, Color(1.0, 0.92, 0.82))


## What the shop under each of the 18 signs sells (tools/assets/street/modules_mall.py, SHOPS): 0 clothes, 1 shoes and bags, 2 watches and
## jewellery, 3 books, 4 things for the home, 5 perfumes and creams, 6 gadgets.
const SHOP_GOODS := [5, 0, 2, 1, 0, 4, 2, 3, 6, 1, 0, 4, 3, 0, 0, 6, 5, 0]
const SHOP_WALL := [["mall_wall_clothes"], ["mall_wall_shoes"], ["mall_wall_shoes", "mall_wall_vanity"], ["mall_books"], ["mall_wall_goods"], ["mall_wall_vanity"], ["mall_wall_goods"]]
const SHOP_FLOOR := [["mall_rack", "mall_table", "mall_rack"], ["mall_case", "mall_pouf", "mall_table"], ["mall_case", "mall_case", "mall_case"], ["mall_table_books"], ["lobby_sofa", "mall_table"], ["mall_case", "mall_pouf"], ["mall_gadgets"]]
const SHOP_TAKES := {"mall_rack": Vector3(1.4, 1.4, 0.5), "mall_table": Vector3(1.6, 0.85, 0.9), "mall_case": Vector3(1.6, 1.0, 0.6), "mall_pouf": Vector3(0.84, 0.44, 0.84), "mall_table_books": Vector3(1.6, 0.8, 0.9),
	"lobby_sofa": Vector3(2.2, 0.75, 0.86), "mall_gadgets": Vector3(1.8, 0.92, 0.8)}
const CLOTHES := [Color(0.42, 0.10, 0.12), Color(0.13, 0.17, 0.26), Color(0.60, 0.50, 0.36), Color(0.22, 0.28, 0.20), Color(0.50, 0.30, 0.16), Color(0.62, 0.60, 0.56), Color(0.24, 0.12, 0.24), Color(0.10, 0.26, 0.28)]


## The inside of a shop (WP-204), in its own frame [param front] (the middle of its front, +z out to the gallery), [param w] wide and [param d]
## deep: dressed windows, walls of goods, racks and tables with aisles between, the till at the back, what fell over when people ran.
static func _shop_fixtures(kit: MeshKit, root: Node3D, front: Transform3D, w: float, d: float, which: int, rng: RandomNumberGenerator, back_wall: bool) -> void:
	var goods : int = SHOP_GOODS[which]
	var c0 : Color = CLOTHES[rng.randi() % CLOTHES.size()]
	var put := func(part: String, u: float, v: float, yaw: float, takes := Vector3.ZERO, own := c0, h := 0.0) -> void:   # u to the right, v into the shop
		var xf := front * Transform3D(Basis(Vector3.UP, yaw), Vector3(u, h, -v))
		T101Props.put(root, part, xf, own)
		if takes != Vector3.ZERO:
			kit.solid_box("wall_plaster", xf * Vector3(0, takes.y * 0.5, 0), takes, xf.basis)
	var half := w * 0.5 - 0.11
	# The windows either side of the way in.
	var pane := half - 1.9
	if pane > 2.9:
		for side : float in [-1.0, 1.0]:
			var u := side * (1.92 + pane * 0.5)
			var wide := minf(pane / 3.4, 1.15)
			T101Props.put(root, "mall_plinth", front * Transform3D(Basis.from_scale(Vector3(wide, 1, 1)), Vector3(u, 0, -0.68)), CLOTHES[rng.randi() % CLOTHES.size()].lightened(0.6))
			kit.solid_box("wall_plaster", front * Vector3(u, 0.09, -0.68), Vector3(3.4 * wide, 0.18, 1.0), front.basis)
			kit.solid_box("wall_plaster", front * Vector3(u, 1.5, -1.14), Vector3(2.2 * wide, 2.7, 0.06), front.basis)
			if goods == 0:
				var k := rng.randi() % 4
				for j in 2:
					put.call("mall_dummy_%d" % ((k + j * (1 + rng.randi() % 3)) % 4), u - 0.55 + j * 1.1, 0.62, rng.randf_range(-0.35, 0.35), Vector3(0.4, 1.8, 0.4), CLOTHES[rng.randi() % CLOTHES.size()], 0.18)
			else:
				put.call("mall_cubes_bags" if goods in [1, 2, 5] else "mall_cubes_things", u, 0.66, 0.0, Vector3(2.6, 0.9, 0.6), c0, 0.18)
	# Goods along the back and both sides.
	var walls : Array = SHOP_WALL[goods]
	if back_wall:
		var n := int((2.0 * half - 0.5) / 2.42)
		for i in n:
			var u := (i - (n - 1) * 0.5) * 2.42
			if goods == 0 and i == 0:
				put.call("mall_fitting", u, d - 0.12, 0.0, Vector3.ZERO, c0.darkened(0.2))
				for q : float in [-1.18, 0.0, 1.18]:
					kit.solid_box("wall_plaster", front * Vector3(u + q, 1.14, -(d - 0.58)), Vector3(0.46 if q == 0.0 else 0.06, 2.28, 0.92), front.basis)
			else:
				put.call(walls[i % walls.size()], u, d - 0.12, 0.0)
				kit.solid_box("wall_plaster", front * Vector3(u, 1.22, -(d - 0.33)), Vector3(2.4, 2.45, 0.42), front.basis)
	for side : float in [-1.0, 1.0]:
		var v := 3.4
		var i := 0
		while v < d - (2.4 if back_wall else 1.6):
			if rng.randf() < 0.86:
				put.call(walls[(i + 1) % walls.size()], side * half, v, -side * PI * 0.5)
				kit.solid_box("wall_plaster", front * Vector3(side * (half - 0.21), 1.22, -v), Vector3(0.42, 2.45, 2.4), front.basis)
			v += 2.44
			i += 1
	# The floor: two rows with an aisle down the middle.
	var stock : Array = SHOP_FLOOR[goods]
	var last := d - (4.7 if d > 9.0 else 3.6)
	var till_v := d - (3.0 if back_wall else 2.2)
	var v := 3.9
	var row := 0
	while v < last:
		for side : float in ([-1.0, 1.0] if half > 4.4 else [0.0]):
			var what : String = stock[(row + (1 if side > 0.0 else 0)) % stock.size()]
			var takes : Vector3 = SHOP_TAKES[what]
			var u := side * (half * 0.42)
			var yaw := (PI * 0.5 if what in ["mall_rack", "lobby_sofa"] and rng.randf() < 0.5 else 0.0) + rng.randf_range(-0.07, 0.07)
			var own : Color = CLOTHES[rng.randi() % CLOTHES.size()]
			var reach := (takes.x if absf(yaw) < 0.5 else takes.z) * 0.5 + 0.9
			if v > till_v - 1.9 and (u + reach > half - 2.26 or u - reach < 0.42 - half):
				continue   # beside the till: it would shut the way round behind it (0250)
			if what == "mall_rack" and rng.randf() < 0.22:   # pulled over
				var xf := front * Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, 1.48), Vector3(u, 0.25, -v))
				T101Props.put(root, what, xf, own)
				kit.solid_box("wall_plaster", front * Vector3(u, 0.2, -v) + front.basis * (Basis(Vector3.UP, yaw) * Vector3(0, 0, 0.7)), Vector3(1.4, 0.4, 1.4), front.basis * Basis(Vector3.UP, yaw))
				T101Props.put(root, "clothes_heap", front * Transform3D(Basis(Vector3.UP, yaw + 1.0), Vector3(u + 0.9, 0, -v - 0.5)), own)
				continue
			put.call(what, u, v, yaw, takes, own)
			if goods == 4 and what == "lobby_sofa":
				put.call("tea_table", u + (0.0 if absf(yaw) < 0.5 else -1.1), v - (1.1 if absf(yaw) < 0.5 else 0.0), yaw)
		v += 2.9
		row += 1
	# (hard by the side wall: with a way round at both ends, neither was wide enough beside the tower's columns)
	put.call("mall_till", half - 1.36, till_v, 0.0, Vector3(1.8, 1.05, 0.7))
	for i in 3:
		T101Props.put(root, ["litter_paper", "litter_bag", "clothes_heap" if goods == 0 else "litter_box"][i], front * Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(rng.randf_range(-1.2, 1.2), 0, -rng.randf_range(2.0, d - 2.5))), CLOTHES[rng.randi() % CLOTHES.size()], 0.3)


## A place in the food court (WP-204): two stalls side by side, their counters in front, each with its range, hood and sink behind; a door in
## the wall between them to the stores at the back.
static func _food_stall(kit: MeshKit, root: Node3D, front: Transform3D, w: float, d: float, seed_value: int, rng: RandomNumberGenerator) -> void:
	var each := (w - 0.3) * 0.5
	var tints := [Color(0.42, 0.03, 0.02), Color(0.62, 0.34, 0.05), Color(0.05, 0.20, 0.09), Color(0.20, 0.08, 0.03), Color(0.09, 0.04, 0.13), Color(0.04, 0.08, 0.17)]
	for i in 2:
		var u := (i - 0.5) * each
		var k := posmod(seed_value * 2 + i, 6)
		var wide := Basis.from_scale(Vector3((each - 0.05) / 5.0, 1, 1))
		T101Props.put(root, "food_front_%d" % k, front * Transform3D(wide, Vector3(u, 0, -1.2)), tints[k])
		kit.solid_box("wall_plaster", front * Vector3(u, 0.55, -1.25), Vector3(each - (0.0 if i == 0 else 1.1), 1.1, 0.7), front.basis)
		if i == 1:   # the flap the staff go through, at the end
			kit.solid_box("wall_plaster", front * Vector3(u + each * 0.5 - 0.1, 0.55, -1.25), Vector3(0.2, 1.1, 0.7), front.basis)
		T101Props.put(root, "food_kitchen", front * Transform3D(Basis.from_scale(Vector3((each - 1.2) / 5.0, 1, 1)), Vector3(u - 0.55, 0, -4.25)))
		kit.solid_box("wall_plaster", front * Vector3(u - 0.55, 0.47, -3.80), Vector3(each - 1.2, 0.94, 0.9), front.basis)
	# The wall behind, with a doorway by each kitchen.
	var y0 := front.origin.y
	for q : Array in [[-w * 0.5 + 0.1, -1.05], [0.05, w * 0.5 - 1.15]]:
		var a := front * Vector3(q[0], 0, -4.35)
		var b := front * Vector3(q[1], 0, -4.35)
		kit.wall("wall_plaster", Vector2(a.x, a.z), Vector2(b.x, b.z), y0, y0 + 3.6, 0.12)
	# Stores behind.
	var v := 6.2
	while v < d - 1.5:
		for side : float in [-1.0, 1.0]:
			var what : String = ["shelf_store", "crates", "shelf_grocery", "rack_bay"][rng.randi() % 4]
			var takes : Vector3 = {"shelf_store": Vector3(1.24, 1.9, 0.42), "shelf_grocery": Vector3(1.24, 1.9, 0.42), "crates": Vector3(1.2, 0.85, 0.45), "rack_bay": Vector3(2.7, 3.0, 1.0)}[what]
			T101Props.stand(kit, root, what, front * Vector3(side * (w * 0.5 - 0.2 - takes.z * 0.5), 0, -v), front.basis.get_euler().y - side * PI * 0.5, takes, Color(0.5, 0.36, 0.22))
		v += 3.1


## Atrium: escalator voids are handled by the slab; 1F gets an information desk and seating, B1 the
## food-court tables under the atrium.
static func _atrium_features(kit: MeshKit, root: Node3D, f: int, y: float) -> void:
	if f == 1:
		var c := Vector3(-135.0, y, -20.0)
		T101Props.put(root, "mall_info", Transform3D(Basis(Vector3.UP, PI * 0.5), c))
		for k in 9:   # the desk goes three quarters of the way round
			var a := deg_to_rad(-124.0 + 31.0 * k) + PI * 0.5
			kit.solid_box("stone_beige", c + Vector3(sin(a), 0, cos(a)) * 2.1 + Vector3(0, 0.55, 0), Vector3(1.25, 1.1, 0.6), Basis(Vector3.UP, a))
		T101Fit.label(root, "Observatory tickets 5F  >\nTower lobby  >", Vector3(-52.0, y + 3.2, -20.0), T101Fit.facing(Vector3.LEFT), 40, Color(0.95, 0.85, 0.6))
		for i in 4:
			T101Props.stand(kit, root, "mall_bench", Vector3(-73.5 + i * -12.0, y, -20.0), 0.0, Vector3(3.6, 0.6, 1.0))
		for x : float in [-153.0, -47.0]:
			T101Props.stand(kit, root, "mall_totem", Vector3(x, y, -13.5), PI * 0.5, Vector3(1.0, 2.3, 0.22))
	elif f == -1:
		var keep := [Rect2(ESC_S_X - 3.4, ATRIUM.end.y - 3.6, ESC_RUN + 5.6, 4.4)]      # not in the escalators, nor before their foot; nor in the plants
		for x : float in [-149.5, -128.0, -72.0, -50.8]:
			keep.append(Rect2(x - 1.4, -21.4, 2.8, 2.8))
		T101Props.food_court(root, Rect2(-148.0, -34.0, 96.0, 28.0), y, 0.85, Vector2(3.4, 3.2), 404, keep)
		for x : float in [-149.2, -110.2, -90.0, -51.0]:
			T101Props.stand(kit, root, "food_trays", Vector3(x, y, -6.2), PI, Vector3(1.5, 1.1, 0.56))
		for x : float in [-149.5, -128.0, -72.0, -50.8]:
			T101Props.stand(kit, root, "mall_planter", Vector3(x, y, -20.0), 0.0, Vector3(0.62, 1.2, 0.62))
		T101Fit.label(root, "FOOD COURT", Vector3(-100.0, y + 4.2, -34.8), T101Fit.facing(Vector3.BACK), 96, Color(1.0, 0.85, 0.55))
	if f >= 3:   # the season's banners, over the balustrades on both sides of the atrium
		for i in 5:
			for side : float in [-1.0, 1.0]:
				var x := ATRIUM.position.x + 12.0 + i * 19.0
				T101Props.put(root, "mall_banner_%d" % ((i + f + (1 if side > 0.0 else 0)) % 3), Transform3D(Basis(Vector3.UP, 0.0 if side < 0.0 else PI), Vector3(x, y + 0.98, ATRIUM.position.y + 0.14 if side < 0.0 else ATRIUM.end.y - 0.14)))
	if f >= 2:
		for x in [-144.0, -108.0, -66.0]:   # plants and seats along the galleries
			T101Props.stand(kit, root, "mall_planter", Vector3(x, y, ATRIUM.position.y - 0.7), 0.0, Vector3(0.62, 1.2, 0.62))
			T101Props.stand(kit, root, "mall_pouf", Vector3(x + 9.0, y, ATRIUM.end.y + 0.9), 0.0, Vector3(0.84, 0.44, 0.84), CLOTHES[(f + int(-x)) % CLOTHES.size()])
		T101Fit.label(root, "%s  TAIPEI 101 MALL" % T101Spec.floor_label(f), Vector3(-150.2, y + 4.4, -20.0), T101Fit.facing(Vector3.RIGHT), 60, Color(0.95, 0.88, 0.7))


## Escalator pairs in the atrium (north pair 1F-5F, south pair B1-5F), stacked level above level.
static func _escalators(root: Node3D, f: int, y: float) -> void:
	if f >= 5:
		return
	var rise := T101Spec.elevation(f + 1 if f != -1 else 1) - y
	for north in [true, false]:
		if north and f == -1:
			continue
		var x : float = ESC_N_X if north else ESC_S_X
		var z0 : float = ATRIUM.position.y + 0.65 if north else ATRIUM.end.y - 0.65
		var zs := [z0 + (0.0 if north else -1.15), z0 + (1.15 if north else 0.0)]
		T101Escalator.create(root, Vector3(x, y, zs[0]), Vector3.RIGHT, rise, 1.0, true)
		T101Escalator.create(root, Vector3(x, y, zs[1]), Vector3.RIGHT, rise, 1.0, false)


## Inner lining of the podium's outer walls above the shopfronts and on upper floors.
static func _lining(kit: MeshKit, f: int, y: float, h: float) -> void:
	var p := P.grow(-0.35)
	var y0 := y + (3.6 if f == 1 else 0.0)
	kit.collide = f != 1
	var edges := [[Vector2(p.position.x, p.position.y), Vector2(p.end.x, p.position.y)], [Vector2(p.position.x, p.end.y), Vector2(p.end.x, p.end.y)]]
	if f == 1 or f == 2:
		# West entrance (1F) and the TWTC skybridge (2F) come in on the west axis.
		edges.append([Vector2(p.position.x, p.position.y), Vector2(p.position.x, WEST_AXIS.position.y)])
		edges.append([Vector2(p.position.x, WEST_AXIS.end.y), Vector2(p.position.x, p.end.y)])
	else:
		edges.append([Vector2(p.position.x, p.position.y), Vector2(p.position.x, p.end.y)])
	for e in edges:
		kit.wall("wall_plaster", e[0], e[1], y0, y + h - T101Spec.STOREY_TOP_GAP, 0.1)
	kit.collide = true
	# Beside the tower: its corners are cut in, and it leans away as it rises, so that from the front's last pier to the tower's glass there was nothing: a
	# gap onto the street, twenty metres down on 5F (found by the movement sweep at 0258, one time in many). A wall before it, on both sides.
	var before := T101Spec.half_width_at(maxf(y, 0.0)) + 0.15 + P.end.x   # (and before the glass of its lower storeys, which stands out into the mall)
	for side : float in [-1.0, 1.0]:
		var c := [Vector2(P.end.x + 0.1, side * (T101Spec.base_half_width() + 0.35)), Vector2(P.end.x - before, side * (T101Spec.base_half_width() + 0.35)),
			Vector2(P.end.x - before, side * TOWER_MOUTH), Vector2(P.end.x + 1.6, side * TOWER_MOUTH)]
		for k in 3:
			kit.wall("wall_plaster", c[k], c[k + 1], y, y + h - T101Spec.STOREY_TOP_GAP, 0.12)


# --------------------------------------------------------------------------------- tower part (B1-5F)

## Mall storeys inside the tower base: shops around a corridor ring, open west arm to the podium,
## observatory ticket hall on 5F (south), food court on B1.
static func build_tower_level(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var f : int = ctx.f
	var y : float = ctx.y
	var C := T101Spec.CORE_HALF
	var ring := C + 5.0
	var hwt := T101Spec.half_width_at(y + ctx.h - 0.1) - T101TowerFloor.FACADE_INSET - 0.3
	var notch := hwt * T101Plan.NOTCH_RATIO * 2.0 + 0.3
	var ch : float = ctx.ceil_h
	var arms := {
		"north": [Rect2(-ring, -hwt, hwt - notch + ring, hwt - ring), Vector3(0, 0, 1), -ring],
		"south": [Rect2(-ring, ring, hwt - notch + ring, hwt - ring), Vector3(0, 0, -1), ring],
		"east": [Rect2(ring, -ring, hwt - ring, 2.0 * ring), Vector3(-1, 0, 0), ring],
	}
	var idx := 0
	for arm in arms:
		var r : Rect2 = arms[arm][0]
		var n : Vector3 = arms[arm][1]
		if f == 5 and arm == "south":
			_ticket_hall(kit, root, r, y, ch)
			continue
		if f == -1:
			_tower_food_court(kit, root, r, y)
			continue
		if arm == "east":
			_ring_shops_z(kit, root, r, n, y, ch, f * 100 + idx)
		else:
			var count := maxi(1, roundi(r.size.x / 11.0))
			var w := r.size.x / count
			for i in count:
				var cell := Rect2(r.position.x + i * w, r.position.y, w, r.size.y)
				var front_z : float = arms[arm][2]
				var front_n := Vector3(0, 0, 1) if arm == "north" else Vector3(0, 0, -1)
				_shop(kit, root, cell, front_z, front_n, y, ch, f * 100 + idx + i, "shop", i == count - 1, false)
		idx += 10
	T101Fit.label(root, "%s  TAIPEI 101 MALL" % T101Spec.floor_label(f), Vector3(-C - 0.05, y + 3.4, 0), T101Fit.facing(Vector3.LEFT), 52, Color(0.95, 0.88, 0.7))


## Shops along the east arm (fronts face west, split along z).
static func _ring_shops_z(kit: MeshKit, root: Node3D, r: Rect2, n: Vector3, y: float, ch: float, seed_value: int) -> void:
	var count := maxi(1, roundi(r.size.y / 11.0))
	var w := r.size.y / count
	for i in count:
		var z0 := r.position.y + i * w
		var z1 := z0 + w
		var fx := r.position.x
		var bx := r.end.x
		kit.wall("wall_plaster", Vector2(fx, z0), Vector2(bx, z0), y, y + ch, 0.2)
		if i == count - 1:
			kit.wall("wall_plaster", Vector2(fx, z1), Vector2(bx, z1), y, y + ch, 0.2)
		var cz := (z0 + z1) * 0.5
		kit.wall("glass_clear", Vector2(fx, z0 + 0.1), Vector2(fx, cz - 1.8), y, y + 3.6, 0.04)
		kit.wall("glass_clear", Vector2(fx, cz + 1.8), Vector2(fx, z1 - 0.1), y, y + 3.6, 0.04)
		kit.wall("white_paint", Vector2(fx, z0), Vector2(fx, z1), y + 3.6, y + ch, 0.3)
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value + i
		var front := Transform3D(T101Fit.facing(Vector3.LEFT), Vector3(fx, y, cz))
		var which := absi((seed_value + i) * 7 + (seed_value + i) / 3) % SHOP_GOODS.size()
		T101Props.put(root, "mall_sign_%d" % which, front * Transform3D(Basis.IDENTITY, Vector3(0, 4.30, 0.152)), Color.WHITE, 0.1)
		T101Props.put(root, "mall_portal", front, Color.WHITE, 0.1)
		_shop_fixtures(kit, root, front, w, bx - fx, which, rng, true)
		T101Fit.fill_light(root, Vector3((fx + bx) * 0.5, y + ch - 0.4, cz), 0.7, 10.0)


## 5F: observatory ticketing (V: observatory entrance on 5F; E: layout).
static func _ticket_hall(kit: MeshKit, root: Node3D, r: Rect2, y: float, ch: float) -> void:
	var C := T101Spec.CORE_HALF
	# Ticket counters along the facade side, queue rails in front of the lifts.
	var desks := maxi(int(r.size.x * 0.6 / 3.06), 1)
	for i in desks:
		T101Props.stand(kit, root, "office_reception", Vector3(r.get_center().x + (i - (desks - 1) * 0.5) * 3.06, y, r.end.y - 3.0), PI, Vector3(3.04, 1.1, 0.8))
	for x : float in [r.position.x + 3.0, r.end.x - 3.0]:
		T101Props.stand(kit, root, "gift_shelf", Vector3(x, y, r.end.y - 4.4), 0.0, Vector3(2.0, 1.5, 0.55))
	for row in 3:
		var z := C + 2.8 + row * 1.6
		for i in 7:
			kit.cylinder("chrome", Vector3(-6.0 + i * 2.4, y, z), 0.05, 0.05, 1.0, 6)
		kit.collide = false
		kit.box("fabric_red", Vector3(1.2, y + 0.9, z), Vector3(14.4, 0.08, 0.02))
		kit.collide = true
	T101Fit.label(root, "OBSERVATORY 89F", Vector3(0.0, y + 3.6, C + 0.06), T101Fit.facing(Vector3.BACK), 120, Color(1.0, 0.85, 0.55))
	T101Fit.label(root, "Tickets", Vector3(r.get_center().x, y + 3.2, r.end.y - 3.7), T101Fit.facing(Vector3(0, 0, -1)), 80, Color(1.0, 0.95, 0.85))
	T101Fit.label(root, "O1: 5F > 89F  (37 s, 1,010 m/min)      O2: exit from 88F", Vector3(0.0, y + 3.0, C + 0.06), T101Fit.facing(Vector3.BACK), 40, Color(0.9, 0.92, 0.95))


static func _tower_food_court(kit: MeshKit, root: Node3D, r: Rect2, y: float) -> void:
	T101Props.food_court(root, r.grow(-1.0), y, 1.0, Vector2(3.6, 3.4), int(r.position.x * 10.0))
