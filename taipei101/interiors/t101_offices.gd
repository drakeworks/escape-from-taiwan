class_name T101Offices
## Office floors 6F-84F, sky lobbies (35F, 59F-60F) and the 36F conference floor.
##
## Office floors are generated from res://taipei101/data/office_floors.json: each floor gets a layout
## variant (open plan, cellular, trading, vacant), a fictional tenant and a detail level. Representative
## floors (20F, 45F, 70F by default) carry the full prop set. Layout (E): lift lobby with glass doors in
## front of the east lift bank, a 1.6 m corridor round the core, workstations in rows parallel to the
## curtain wall, meeting rooms and a pantry beside the core, private offices on the facade (cellular).

const CONFIG_PATH := "res://taipei101/data/office_floors.json"
const CORRIDOR := 1.6
const LOBBY_DEPTH := 4.2

static var _config : Dictionary = {}


static func register(b: Dictionary) -> void:
	b[T101Spec.ZONE_OFFICE_LOW] = build_office
	b[T101Spec.ZONE_OFFICE_MID] = build_office
	b[T101Spec.ZONE_OFFICE_HIGH] = build_office
	b[T101Spec.ZONE_SKY_LOBBY] = build_sky_lobby
	b[T101Spec.ZONE_CONFERENCE] = build_conference


static func config() -> Dictionary:
	if _config.is_empty():
		var txt := FileAccess.get_file_as_string(CONFIG_PATH)
		var parsed = JSON.parse_string(txt) if txt != "" else null
		_config = parsed if parsed is Dictionary else {"weights": {"open_plan": 1}, "tenants": ["Tenant"], "floors": {}}
	return _config


static func clear_cache() -> void:
	_config = {}


## Layout settings for floor [param f]: {variant, tenant, detail}.
static func floor_plan(f: int) -> Dictionary:
	var cfg := config()
	var tenants : Array = cfg.get("tenants", ["Tenant"])
	var plan := {"variant": "open_plan", "tenant": tenants[(f / 3 * 7 + 3) % tenants.size()], "detail": false}
	var rng := RandomNumberGenerator.new()
	rng.seed = f * 7349 + 11
	var weights : Dictionary = cfg.get("weights", {"open_plan": 1})
	var total := 0.0
	for k in weights:
		total += float(weights[k])
	var pick := rng.randf() * total
	for k in weights:
		pick -= float(weights[k])
		if pick <= 0.0:
			plan.variant = k
			break
	if plan.variant == "trading" and f < int(cfg.get("trading_min_floor", 59)):
		plan.variant = "open_plan"
	var o : Dictionary = cfg.get("floors", {}).get(str(f), {})
	for k in o:
		plan[k] = o[k]
	if plan.variant == "vacant":
		plan.tenant = ""
	return plan


# ------------------------------------------------------------------------------------------- geometry

## Usable half-width of the plate (inside the sill) over the whole storey.
static func _usable_half(ctx: Dictionary) -> float:
	var y : float = ctx.y
	return minf(T101Spec.half_width_at(y + 0.05), T101Spec.half_width_at(y + ctx.ceil_h)) - T101TowerFloor.FACADE_INSET - 0.75


static func _columns(ctx: Dictionary) -> Array:
	var out := []
	var y : float = ctx.y
	var hw : float = ctx.hw
	var col := clampf(2.6 - (y / 400.0) * 1.0, 1.4, 2.6)
	var hw_top := T101Spec.half_width_at(y + ctx.h - 0.05)
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		for sgn : float in [-1.0, 1.0]:
			var at := minf(hw, hw_top) - T101TowerFloor.FACADE_INSET - col * 0.5 - 0.6
			var p : Vector3 = n * at + t * (sgn * T101Spec.MEGACOLUMN_SPACING * 0.5)
			out.append(Vector2(p.x, p.z))
	return out


## Free-space test for a footprint centred at [param p] with half-size [param half].
static func _free(ctx: Dictionary, p: Vector2, half: float, reserved: Array) -> bool:
	var C := T101Spec.CORE_HALF + CORRIDOR + half
	if absf(p.x) < C and absf(p.y) < C:
		return false
	if !Geometry2D.is_point_in_polygon(p, ctx.usable_poly):
		return false
	for k in 4:
		var d := Vector2(half, half) * Vector2(1 if k % 2 == 0 else -1, 1 if k < 2 else -1)
		if !Geometry2D.is_point_in_polygon(p + d, ctx.usable_poly):
			return false
	for c in ctx.columns:
		if (c - p).length() < 1.6 + half:
			return false
	for r in reserved:
		if (r as Rect2).grow(half + 0.4).has_point(p):
			return false
	return true


static func _prep(ctx: Dictionary) -> void:
	var uh := _usable_half(ctx)
	ctx["usable_half"] = uh
	ctx["usable_poly"] = T101Plan.outline(uh + 0.75 + T101TowerFloor.FACADE_INSET, T101TowerFloor.FACADE_INSET + 0.75)
	ctx["columns"] = _columns(ctx)


# ------------------------------------------------------------------------------------------- offices

static func build_office(ctx: Dictionary) -> void:
	_prep(ctx)
	var f : int = ctx.f
	var plan := floor_plan(f)
	ctx["plan"] = plan
	var C := T101Spec.CORE_HALF
	var lobby := Rect2(C, -C - CORRIDOR, LOBBY_DEPTH, 2.0 * (C + CORRIDOR))
	var reserved : Array = [lobby]
	_lift_lobby(ctx, plan, lobby)
	match plan.variant:
		"vacant":
			_vacant(ctx)
			return
		"cellular":
			reserved.append_array(_private_offices(ctx, plan))
		"trading":
			pass
	reserved.append_array(_meeting_rooms(ctx))
	reserved.append(_pantry(ctx))
	if plan.variant == "trading":
		_trading_rows(ctx, reserved)
	else:
		_workstations(ctx, reserved, plan)
	if plan.detail:
		_detail_extras(ctx, reserved)


## Glass-walled lift lobby in front of the east bank, with the tenant's reception.
static func _lift_lobby(ctx: Dictionary, plan: Dictionary, lobby: Rect2, desk := true) -> void:
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var ch : float = ctx.ceil_h
	var x := lobby.end.x
	var z0 := lobby.position.y
	var z1 := lobby.end.y
	# Glass partition with a 2.4 m double door in the middle; solid returns to the core corridor.
	kit.wall("glass_clear", Vector2(x, z0), Vector2(x, -1.2), y, y + ch, 0.05)
	kit.wall("glass_clear", Vector2(x, 1.2), Vector2(x, z1), y, y + ch, 0.05)
	kit.collide = false
	for zz in [z0, -1.2, 1.2, z1]:
		kit.box("frame_metal", Vector3(x, y + ch * 0.5, zz), Vector3(0.08, ch, 0.08))
	kit.box("frame_metal", Vector3(x, y + 2.4, 0), Vector3(0.08, 0.08, 2.4))
	kit.collide = true
	kit.wall("wall_plaster", Vector2(T101Spec.CORE_HALF, z0), Vector2(x, z0), y, y + ch, 0.15)
	kit.wall("wall_plaster", Vector2(T101Spec.CORE_HALF, z1), Vector2(x, z1), y, y + ch, 0.15)
	var label := T101Spec.floor_label(ctx.f)
	if !desk:
		T101Fit.label(root, "%s   %s" % [label, plan.tenant], Vector3(x - 0.05, y + 2.0, 4.5), T101Fit.facing(Vector3.LEFT), 44, Color(0.05, 0.36, 0.36), 0.004, false)
	elif plan.tenant != "":
		T101Fit.label(root, "%s\n%s" % [plan.tenant, label], Vector3(x + 0.05, y + 2.0, -5.5), T101Fit.facing(Vector3.RIGHT), 44, Color(0.2, 0.22, 0.25), 0.004, false)
		T101Fit.label(root, "%s   %s" % [label, plan.tenant], Vector3(x - 0.05, y + 2.7, 4.5), T101Fit.facing(Vector3.LEFT), 40, Color(0.3, 0.3, 0.32), 0.004, false)
		# Reception desk just inside the doors.
		T101Props.stand(kit, root, "office_reception", Vector3(x + 3.2, y, -3.8), -PI * 0.5, Vector3(3.0, 1.1, 0.8))
		T101Props.put(root, "office_chair", Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.4), Vector3(x + 4.2, y, -3.4)), Color(0.13, 0.135, 0.15))
		T101Props.stand(kit, root, "office_plant", Vector3(x + 3.2, y, -6.0), 0.0, Vector3(0.36, 0.6, 0.36))
	else:
		T101Fit.label(root, "%s   Available for lease" % label, Vector3(x - 0.05, y + 2.7, 4.5), T101Fit.facing(Vector3.LEFT), 40, Color(0.3, 0.3, 0.32), 0.004, false)
	kit.collide = false
	kit.face("carpet_blue", [Vector3(T101Spec.CORE_HALF + 0.3, y + 0.022, z0 + 0.2), Vector3(x - 0.1, y + 0.022, z0 + 0.2),
		Vector3(x - 0.1, y + 0.022, z1 - 0.2), Vector3(T101Spec.CORE_HALF + 0.3, y + 0.022, z1 - 0.2)], Vector3.UP)
	kit.collide = true


## A desk pair left out every CROSS_AISLE_EVERY along a row (the CROSS_AISLE_AT-th), for aisles across the rows (WP-158).
const CROSS_AISLE_EVERY := 5
const CROSS_AISLE_AT := 2
## Rows of paired desks parallel to the curtain wall on all four arms.
static func _workstations(ctx: Dictionary, reserved: Array, plan: Dictionary) -> void:
	var desks := []
	var chairs := []
	var monitors := []
	var plants := []
	var uh : float = ctx.usable_half
	var y : float = ctx.y
	var C := T101Spec.CORE_HALF + CORRIDOR
	var pitch_along := 1.7
	var pitch_rows := 3.6
	var body := StaticBody3D.new()
	body.name = "Desks"
	ctx.root.add_child(body)
	var rng := RandomNumberGenerator.new()
	rng.seed = ctx.f * 31 + 7
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		# Rows run along t, stepping outward along n from the core corridor.
		var d := C + 2.4
		var row := 0
		while d < uh - 1.2:
			var s := -uh + 1.0
			var k := 0
			while s < uh - 1.0:
				# WP-158 (KI-040): every fifth pair left out. The rows start at the same offset on every arm, so the
				# gaps line up into 1.8 m aisles across the rows to the core corridor: the desks were unbroken walls
				# along the arm, and an agent between two rows could only leave at the arm's ends.
				if k % CROSS_AISLE_EVERY == CROSS_AISLE_AT:
					s += pitch_along
					k += 1
					continue
				for side : float in [-1.0, 1.0]:
					var c3 := n * (d + side * 0.42) + t * s
					var c := Vector2(c3.x, c3.z)
					# Each arm owns the band between the diagonals so corners aren't filled twice.
					if absf(c3.dot(t)) > absf(c3.dot(n)) + 0.5:
						continue
					if !_free(ctx, c, 0.85, reserved):
						continue
					var facing := n * -side
					var basis := Basis.looking_at(facing, Vector3.UP)
					var xf := Transform3D(basis, Vector3(c.x, y, c.y))
					desks.append(xf)
					monitors.append(xf)
					chairs.append(Transform3D(basis.rotated(Vector3.UP, PI + rng.randf_range(-0.3, 0.3)), Vector3(c.x, y, c.y) - facing * 0.75))
					T101Escalator._add_box(body, Transform3D(basis, Vector3(c.x, y + 0.45, c.y)), Vector3(1.6, 0.9, 0.8))
				if plan.detail and k % 6 == 5:
					var pp := n * d + t * (s + pitch_along * 0.5)
					if _free(ctx, Vector2(pp.x, pp.z), 0.4, reserved):
						plants.append(Transform3D(Basis.IDENTITY, Vector3(pp.x, y, pp.z)))
				s += pitch_along
				k += 1
			d += pitch_rows
			row += 1
	T101Props.scatter(ctx.root, "desk", desks)
	T101Props.scatter(ctx.root, "monitor", monitors)
	T101Props.scatter(ctx.root, "office_chair", chairs)
	T101Props.scatter(ctx.root, "plant", plants)
	ctx["desk_count"] = desks.size()


## Trading floor: long continuous benches with triple screens, wall displays.
static func _trading_rows(ctx: Dictionary, reserved: Array) -> void:
	var desks := []
	var chairs := []
	var screens := []
	var uh : float = ctx.usable_half
	var y : float = ctx.y
	var C := T101Spec.CORE_HALF + CORRIDOR
	var body := StaticBody3D.new()
	body.name = "Desks"
	ctx.root.add_child(body)
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		var d := C + 2.2
		while d < uh - 1.0:
			var s := -uh + 1.0
			while s < uh - 1.0:
				var c3 := n * d + t * s
				var c := Vector2(c3.x, c3.z)
				if absf(c3.dot(t)) <= absf(c3.dot(n)) + 0.5 and _free(ctx, c, 0.85, reserved):
					var basis := Basis.looking_at(-n, Vector3.UP)
					var xf := Transform3D(basis, Vector3(c.x, y, c.y))
					desks.append(xf)
					screens.append(xf)
					chairs.append(Transform3D(basis.rotated(Vector3.UP, PI), Vector3(c.x, y, c.y) + n * 0.75))
					T101Escalator._add_box(body, Transform3D(basis, Vector3(c.x, y + 0.45, c.y)), Vector3(1.6, 0.9, 0.8))
				s += 1.6
			d += 2.6
	T101Props.scatter(ctx.root, "desk", desks)
	T101Props.scatter(ctx.root, "monitor_triple", screens)
	T101Props.scatter(ctx.root, "office_chair", chairs)
	ctx["desk_count"] = desks.size()
	# Market wall displays on the north and west core faces (fictional indices).
	var C0 := T101Spec.CORE_HALF
	for q in [T101LiftPlan.FACE_NORTH, T101LiftPlan.FACE_WEST]:
		var n := T101LiftPlan.face_normal(q)
		ctx.kit.box("black_metal", n * (C0 + 0.05) + Vector3(0, y + 1.9, 0), Vector3(8.0, 1.6, 0.08).abs() if q == T101LiftPlan.FACE_NORTH else Vector3(0.08, 1.6, 8.0))
		T101Fit.label(ctx.root, "XINYI COMPOSITE  18,420.5  +0.62%\nHARBOUR 50  3,915.2  -0.18%\nTWD/USD  31.24\nBRENT  81.6", n * (C0 + 0.1) + Vector3(0, y + 1.9, 0),
			T101Fit.facing(n), 40, Color(0.3, 1.0, 0.5), 0.004)


## Private offices along the curtain wall (cellular plan). Returns the reserved band rects.
static func _private_offices(ctx: Dictionary, plan: Dictionary) -> Array:
	var kit : MeshKit = ctx.kit
	var y : float = ctx.y
	var ch : float = ctx.ceil_h
	var uh : float = ctx.usable_half
	var depth := 3.6
	var notch := (uh + 1.2) * T101Plan.NOTCH_RATIO * 2.0 + 0.6
	var bands := []
	var desks := []
	var chairs := []
	var monitors := []
	var body := StaticBody3D.new()
	body.name = "OfficeDesks"
	ctx.root.add_child(body)
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		var inner := uh - depth
		var a := -uh + notch
		var b := uh - notch
		var count := int((b - a) / 3.6)
		var w := (b - a) / count
		for i in count + 1:
			var s := a + i * w
			# Side partitions.
			var p0 := n * inner + t * s
			var p1 := n * (uh + 0.3) + t * s
			kit.wall("wall_plaster", Vector2(p0.x, p0.z), Vector2(p1.x, p1.z), y, y + ch, 0.1)
			if i == count:
				break
			# Glass front with a door gap.
			var f0 := n * inner + t * (s + 0.1)
			var f1 := n * inner + t * (s + w - 1.1)
			kit.wall("glass_clear", Vector2(f0.x, f0.z), Vector2(f1.x, f1.z), y, y + ch, 0.04)
			var sc := s + w * 0.45
			var dc := n * (uh - 1.3) + t * sc
			var basis := Basis.looking_at(n, Vector3.UP)
			var xf := Transform3D(basis, Vector3(dc.x, y, dc.z))
			desks.append(xf)
			monitors.append(xf)
			chairs.append(Transform3D(basis.rotated(Vector3.UP, PI), Vector3(dc.x, y, dc.z) - n * 0.75))
			T101Escalator._add_box(body, xf.translated(Vector3(0, 0.45, 0)), Vector3(1.6, 0.9, 0.8))
			if plan.detail:
				var bs := n * (inner + 0.3) + t * (s + 0.5)
				kit.box("wood_dark", Vector3(bs.x, y + 1.0, bs.z), Vector3(0.4, 2.0, 0.4) + t.abs() * 0.6)
		var r0 := n * inner + t * a
		var r1 := n * (uh + 1.0) + t * b
		bands.append(T101Rects.mm(r0.x, r0.z, r1.x, r1.z))
	T101Props.scatter(ctx.root, "desk", desks)
	T101Props.scatter(ctx.root, "monitor", monitors)
	T101Props.scatter(ctx.root, "office_chair", chairs)
	return bands


## Two glass meeting rooms beside the west core face. Returns their rects.
const MEETING_DOOR := 1.6
static func _meeting_rooms(ctx: Dictionary) -> Array:
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var ch : float = ctx.ceil_h
	var C := T101Spec.CORE_HALF + CORRIDOR
	var depth := minf(5.0, ctx.usable_half - C - 1.5)
	var rooms := []
	if depth < 3.0:
		return rooms
	var chairs := []
	for zr in [Vector2(-9.5, -2.0), Vector2(2.0, 9.5)]:
		var r := T101Rects.mm(-C - depth, zr.x, -C, zr.y)
		rooms.append(r)
		# WP-158 (KI-040): kept clear of desks in front of the doorway (a desk row stood 0.18 m outside it).
		rooms.append(Rect2(r.position.x - 2.0, r.get_center().y - 1.2, 2.0, 2.4))
		var x0 := r.position.x
		var x1 := r.end.x
		var z0 := r.position.y
		var z1 := r.end.y
		kit.wall("glass_clear", Vector2(x0, z0), Vector2(x1, z0), y, y + ch, 0.05)
		kit.wall("glass_clear", Vector2(x0, z1), Vector2(x1, z1), y, y + ch, 0.05)
		# WP-158 (KI-040): a 1.6 m doorway (it was 1.0 m: too narrow for the infected's navmesh, the room an island).
		kit.wall("glass_clear", Vector2(x0, z0), Vector2(x0, (z0 + z1) * 0.5 - MEETING_DOOR * 0.5), y, y + ch, 0.05)
		kit.wall("glass_clear", Vector2(x0, (z0 + z1) * 0.5 + MEETING_DOOR * 0.5), Vector2(x0, z1), y, y + ch, 0.05)
		var c := r.get_center()
		var long := r.size.y - 2.4
		var tables := maxi(roundi(long / 1.6), 1)
		for i in tables:
			T101Props.put(root, "meeting_table", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(long / tables / 1.6, 1, 0.96)), Vector3(c.x, y, c.y + (i - (tables - 1) * 0.5) * long / tables)))
		kit.solid_box("wood_dark", Vector3(c.x, y + 0.37, c.y), Vector3(1.2, 0.74, long))
		T101Props.put(root, "whiteboard", Transform3D(T101Fit.facing(Vector3.BACK if zr.x < 0.0 else Vector3.FORWARD), Vector3(c.x, y + 1.5, z0 + 0.03 if zr.x < 0.0 else z1 - 0.03)))        # (it stood half in the floor: WP-232)
		for i in int((r.size.y - 2.4) / 0.8):
			var zz := z0 + 1.6 + i * 0.8
			for side : float in [-1.0, 1.0]:
				chairs.append(Transform3D(Basis(Vector3.UP, PI * 0.5 * side), Vector3(c.x + side * 0.95, y, zz)))
		kit.box("black_metal", Vector3(x1 - 0.06, y + 1.5, c.y), Vector3(0.05, 0.9, 1.6))
		T101Fit.label(root, "Meeting room %s" % ("A" if zr.x < 0 else "B"), Vector3(x0 - 0.04, y + 2.25, c.y), T101Fit.facing(Vector3.LEFT), 28, Color(0.2, 0.2, 0.22), 0.004, false)
	T101Props.scatter(root, "meeting_chair", chairs)
	return rooms


## Pantry on the south side of the core: counter, sink, fridge, high table.
static func _pantry(ctx: Dictionary) -> Rect2:
	var kit : MeshKit = ctx.kit
	var y : float = ctx.y
	var C := T101Spec.CORE_HALF + CORRIDOR
	var r := T101Rects.mm(-6.0, C, 4.0, C + 3.6)
	for i in 2:
		T101Props.stand(kit, ctx.root, "office_pantry", Vector3(r.position.x + 2.5 + i * 5.0, y, r.position.y + 0.02), 0.0, Vector3(5.0, 0.94, 1.32))   # solid out from the wall behind it
	T101Props.stand(kit, ctx.root, "office_cooler", Vector3(r.end.x + 0.4, y, r.position.y + 0.3), 0.0, Vector3(0.34, 1.3, 0.36))
	T101Props.put(ctx.root, "food_table", Transform3D(Basis(Vector3.UP, 0.1), Vector3(r.get_center().x, y, r.end.y - 0.9)), Color(0.62, 0.58, 0.50))
	kit.solid_box("wood_light", Vector3(r.get_center().x, y + 0.38, r.end.y - 0.9), Vector3(0.72, 0.76, 1.16))
	T101Fit.label(ctx.root, "Pantry", Vector3(r.get_center().x, y + 2.6, r.position.y + 0.4), T101Fit.facing(Vector3.BACK), 30, Color(0.25, 0.25, 0.27), 0.004, false)
	return r


static func _vacant(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var y : float = ctx.y
	kit.collide = false
	for poly in ctx.pieces:
		kit.cap("concrete", poly, y + 0.015, Vector3.UP)
	kit.collide = true
	var uh : float = ctx.usable_half
	T101Fit.label(ctx.root, "AVAILABLE FOR LEASE\n%s  approx. %d m2" % [T101Spec.floor_label(ctx.f), roundi(pow(uh * 2.0, 2.0) - pow(T101Spec.CORE_HALF * 2.0, 2.0))],
		Vector3(T101Spec.CORE_HALF + LOBBY_DEPTH + 0.06, y + 1.8, -6.0), T101Fit.facing(Vector3.RIGHT), 56, Color(0.25, 0.25, 0.28), 0.004, false)
	# Fit-out in progress: stacked boards, a ladder, cable drums.
	var rng := RandomNumberGenerator.new()
	rng.seed = ctx.f
	for i in 6:
		var q := i % 4
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		var p := n * rng.randf_range(T101Spec.CORE_HALF + 4.0, uh - 2.0) + t * rng.randf_range(-8.0, 8.0) + Vector3(0, y, 0)
		kit.box("wood_light", p + Vector3(0, 0.3, 0), Vector3(2.4, 0.6, 1.2), Basis(Vector3.UP, rng.randf() * PI))
		kit.cylinder("wood_dark", p + Vector3(3.0, 0, 1.0), 0.45, 0.45, 0.6, 10)


## Extra props on detailed floors: artwork on the core, printers, coat stands, whiteboards.
static func _detail_extras(ctx: Dictionary, reserved: Array) -> void:
	var kit : MeshKit = ctx.kit
	var y : float = ctx.y
	var C := T101Spec.CORE_HALF
	var art := ["fabric_red", "carpet_blue", "ornament_gold", "foliage_dark"]
	for q in [T101LiftPlan.FACE_NORTH, T101LiftPlan.FACE_WEST]:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		for i in 3:
			var p := n * (C + 0.04) + t * (-6.0 + i * 6.0) + Vector3(0, y + 1.6, 0)
			kit.box("frame_metal", p, Vector3(1.5, 1.0, 0.04).abs() if absf(n.z) > 0.5 else Vector3(0.04, 1.0, 1.5))
			kit.box(art[(i + q) % art.size()], p + n * 0.025, Vector3(1.36, 0.86, 0.02) if absf(n.z) > 0.5 else Vector3(0.02, 0.86, 1.36))
	# Printers / copiers at the corridor corners.
	for p in [Vector2(C + CORRIDOR + 1.0, C + CORRIDOR + 1.0), Vector2(-C - CORRIDOR - 1.0, -C - CORRIDOR - 1.0)]:
		T101Props.stand(kit, ctx.root, "office_copier", Vector3(p.x, y, p.y), 0.0 if p.y > 0.0 else PI, Vector3(0.8, 1.1, 0.7))


# ------------------------------------------------------------------------------------------- sky lobbies

## Sky lobby (V: transfer floors at 35F and 59F-60F): concierge, lounges, art walls, bank signage.
static func build_sky_lobby(ctx: Dictionary) -> void:
	_prep(ctx)
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var f : int = ctx.f
	var y : float = ctx.y
	var C := T101Spec.CORE_HALF
	var uh : float = ctx.usable_half
	var lower := f == 35 or f == 59
	var zone_text := "MID ZONE 36F - 57F   Lifts M1 - M4" if f < 59 else "HIGH ZONE 60F - 84F   Lifts H1 - H4"
	var shuttle_text := "SHUTTLE TO 1F LOBBY   S1" if f == 35 else "SHUTTLE TO 1F LOBBY   S2"
	T101Fit.label(root, "SKY LOBBY  %s" % T101Spec.floor_label(f), Vector3(C + 0.06, y + 3.25, -3.4), T101Fit.facing(Vector3.RIGHT), 64, Color(0.95, 0.85, 0.6))
	if lower:
		T101Fit.label(root, zone_text, Vector3(C + 0.06, y + 2.85, -3.4), T101Fit.facing(Vector3.RIGHT), 40, Color(0.9, 0.9, 0.92))
		T101Fit.label(root, shuttle_text, Vector3(C + 0.06, y + 2.85, 6.8), T101Fit.facing(Vector3.RIGHT), 40, Color(0.9, 0.9, 0.92))
	# Concierge desk facing the lifts.
	T101Props.stand(kit, root, "lobby_desk", Vector3(C + 7.0, y, 0), -PI * 0.5, Vector3(6.0, 1.15, 1.0))
	# Window lounges on every arm: sofas facing the view, low tables, planters.
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		var d := uh - 2.2
		for i in 3:
			var s := -8.0 + i * 8.0
			var p := n * d + t * s
			if !Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), ctx.usable_poly):
				continue
			var basis := Basis.looking_at(n, Vector3.UP)
			var turned := basis.get_euler().y + PI   # towards the view
			T101Props.stand(kit, root, "lobby_sofa", Vector3(p.x, y, p.z) - n * 0.6, turned, Vector3(2.2, 0.75, 0.86), Color(0.30, 0.15, 0.08))
			T101Props.stand(kit, root, "tea_table", Vector3(p.x, y, p.z) + n * 0.7, turned, Vector3(1.1, 0.42, 0.55))
			T101Props.stand(kit, root, "mall_planter", Vector3(p.x, y, p.z) + t * 2.2, turned, Vector3(0.62, 1.2, 0.62))
	# WP-232: three big pictures on the core (they were blank sheets of colour, one across two doors), the list of floors, seats to wait on.
	var wall := func(q: int, s: float, h: float) -> Transform3D:
		var n := T101LiftPlan.face_normal(q)
		return Transform3D(T101Fit.facing(n), n * (C + 0.012) + T101LiftPlan.face_tangent(q) * s + Vector3(0, y + h, 0))
	T101Prints.put(root, "tw_art_red", wall.call(T101LiftPlan.FACE_WEST, 0.0, 1.62))
	T101Prints.put(root, "tw_art_ink", wall.call(T101LiftPlan.FACE_SOUTH, -5.6, 1.62))
	T101Prints.put(root, "tw_art_jade", (wall.call(T101LiftPlan.FACE_NORTH, -5.15, 1.70) as Transform3D).scaled_local(Vector3(0.56, 0.72, 1.0)))
	T101Prints.stand(kit, root, "tw_board", Vector3(C + 2.2, y, 9.6), PI * 0.5 + 0.35, Vector3(1.5, 2.2, 0.34))
	for z : float in [-3.0, 3.0]:
		T101Props.stand(kit, root, "tw_bench", Vector3(-C - 2.6, y, z), -PI * 0.5, Vector3(2.6, 0.44, 0.74), Color(0.20, 0.37, 0.38))
	kit.collide = false       # a border of dark stone round the core and along the windows
	var core := PackedVector2Array([Vector2(C + 2.4, C + 2.4), Vector2(-C - 2.4, C + 2.4), Vector2(-C - 2.4, -C - 2.4), Vector2(C + 2.4, -C - 2.4)])
	var core_in := PackedVector2Array([Vector2(C + 2.0, C + 2.0), Vector2(-C - 2.0, C + 2.0), Vector2(-C - 2.0, -C - 2.0), Vector2(C + 2.0, -C - 2.0)])
	kit.ring_cap("deck_stone", core, core_in, y + 0.008, Vector3.UP)
	kit.ring_cap("deck_stone", T101Plan.outline(ctx.hw, 3.9), T101Plan.outline(ctx.hw, 4.3), y + 0.008, Vector3.UP)
	kit.collide = true
	# Cafe counter on the south arm.
	var cafe := Vector3(-8.0, y, C + CORRIDOR + 3.0)
	for i in 2:
		T101Props.stand(kit, root, "cafe_front", cafe + Vector3(-1.5 + i * 3.03, 0, 0), 0.0, Vector3(3.0, 1.1, 0.78))
		T101Props.stand(kit, root, "bar_back", cafe + Vector3(-1.2 + i * 2.4, 0, -2.0), 0.0, Vector3(2.4, 2.3, 0.7))
	T101Fit.label(root, "雲頂咖啡  Sky Cafe", cafe + Vector3(0, 2.05, -1.62), T101Fit.facing(Vector3.BACK), 48, Color(1.0, 0.9, 0.7))
	for i in 4:
		var tp := cafe + Vector3(-4.5 + i * 3.0, 0, 3.0)
		T101Props.stand(kit, root, "food_table", tp, 0.2 * (i - 1.5), Vector3(0.72, 0.76, 1.16), Color(0.42, 0.28, 0.16))
		T101Props.stand(kit, root, "office_plant", tp + Vector3(1.5, 0, 1.5), 0.0, Vector3(0.36, 0.6, 0.36))
	for p in [Vector3(C + 7.0, y + 3.0, 0), Vector3(0, y + 3.0, C + 8.0), Vector3(-C - 8.0, y + 3.0, 0), Vector3(0, y + 3.0, -C - 8.0)]:
		T101Fit.window_light(root, p, 1.0, 16.0, Color(1.0, 0.92, 0.8))


# ------------------------------------------------------------------------------------------- conference

## 36F conference floor (V: conference centre on 36F; E: layout): foyer with registration, a 180-seat
## hall on the north arm, boardroom on the south arm, breakout rooms on the west arm.
static func build_conference(ctx: Dictionary) -> void:
	_prep(ctx)
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var ch : float = ctx.ceil_h
	var C := T101Spec.CORE_HALF
	var uh : float = ctx.usable_half
	var out := C + CORRIDOR
	# Foyer: registration desk, coffee station, sign.
	for i in 2:
		T101Props.stand(kit, root, "office_reception", Vector3(C + 6.0, y, -5.3 + i * 2.6), -PI * 0.5, Vector3(3.0, 1.1, 0.8))
	T101Fit.label(root, "TAIPEI 101 CONFERENCE CENTRE  36F", Vector3(C + 0.06, y + 3.0, -3.4), T101Fit.facing(Vector3.RIGHT), 48, Color(0.95, 0.85, 0.6))
	T101Fit.label(root, "Registration", Vector3(C + 5.58, y + 0.7, -4.0), T101Fit.facing(Vector3.LEFT), 30, Color(1, 1, 1))
	T101Props.stand(kit, root, "cafe_front", Vector3(C + 6.0, y, 6.0), -PI * 0.5, Vector3(3.0, 1.1, 0.78))
	# North hall: wall with double doors at the core corridor, rows of seats facing a stage on the facade side.
	var hall := T101Rects.mm(-uh + 4.0, -uh + 0.5, uh - 4.0, -out - 0.2)
	kit.wall("wall_panel_wood", Vector2(hall.position.x, hall.end.y), Vector2(-3.0, hall.end.y), y, y + ch, 0.2)
	kit.wall("wall_panel_wood", Vector2(3.0, hall.end.y), Vector2(hall.end.x, hall.end.y), y, y + ch, 0.2)
	kit.wall("wall_panel_wood", Vector2(hall.position.x, hall.position.y), Vector2(hall.position.x, hall.end.y), y, y + ch, 0.2)
	kit.wall("wall_panel_wood", Vector2(hall.end.x, hall.position.y), Vector2(hall.end.x, hall.end.y), y, y + ch, 0.2)
	var stage_z := hall.position.y + 2.2
	kit.box("wood_dark", Vector3(0, y + 0.3, stage_z - 0.9), Vector3(hall.size.x - 2.0, 0.6, 2.4))
	kit.box("black_metal", Vector3(0, y + 2.3, hall.position.y + 0.4), Vector3(8.0, 3.0, 0.1))
	kit.box("emissive_cool", Vector3(0, y + 2.3, hall.position.y + 0.46), Vector3(7.6, 2.7, 0.02))
	kit.box("wood_dark", Vector3(2.5, y + 1.15, stage_z - 0.2), Vector3(0.6, 1.1, 0.5))
	T101Fit.label(root, "Welcome", Vector3(0, y + 2.5, hall.position.y + 0.5), T101Fit.facing(Vector3.BACK), 120, Color(1, 1, 1))
	var seats := []
	var z := stage_z + 2.0
	while z < hall.end.y - 1.5:
		var x := hall.position.x + 1.5
		while x < hall.end.x - 1.5:
			if absf(x) > 1.0:
				seats.append(Transform3D(Basis(Vector3.UP, PI), Vector3(x, y, z)))
			x += 0.6
		z += 1.0
	T101Props.scatter(root, "auditorium_seat", seats)
	ctx["seat_count"] = seats.size()
	# South boardroom: long table with chairs.
	var br := T101Rects.mm(-12.0, out + 0.5, 12.0, minf(out + 8.0, uh - 0.5))
	kit.wall("glass_clear", Vector2(br.position.x, br.position.y), Vector2(-1.0, br.position.y), y, y + ch, 0.05)
	kit.wall("glass_clear", Vector2(1.0, br.position.y), Vector2(br.end.x, br.position.y), y, y + ch, 0.05)
	kit.wall("wall_panel_wood", Vector2(br.position.x, br.position.y), Vector2(br.position.x, br.end.y), y, y + ch, 0.15)
	kit.wall("wall_panel_wood", Vector2(br.end.x, br.position.y), Vector2(br.end.x, br.end.y), y, y + ch, 0.15)
	var bc := br.get_center()
	for i in 9:
		T101Props.put(root, "meeting_table", Transform3D(Basis.from_scale(Vector3(14.0 / 9.0 / 1.6, 1, 1.6)), Vector3(bc.x + (i - 4) * 14.0 / 9.0, y, bc.y)))
	kit.solid_box("wood_dark", Vector3(bc.x, y + 0.37, bc.y), Vector3(14.0, 0.74, 2.0))
	var chairs := []
	for i in 12:
		var xx := -6.5 + i * 1.18
		chairs.append(Transform3D(Basis(Vector3.UP, 0), Vector3(xx, y, bc.y + 1.5)))
		chairs.append(Transform3D(Basis(Vector3.UP, PI), Vector3(xx, y, bc.y - 1.5)))
	T101Props.scatter(root, "meeting_chair", chairs)
	T101Fit.label(root, "Boardroom", Vector3(6.0, y + 2.3, br.position.y - 0.05), T101Fit.facing(Vector3(0, 0, -1)), 30, Color(0.95, 0.95, 0.95))
	# West breakout rooms.
	_meeting_rooms(ctx)
	for p in [Vector3(0, y + ch - 0.4, -uh * 0.6), Vector3(0, y + ch - 0.4, uh * 0.55), Vector3(-uh * 0.6, y + ch - 0.4, 0)]:
		T101Fit.window_light(root, p, 1.2, 18.0, Color(1.0, 0.93, 0.84))
