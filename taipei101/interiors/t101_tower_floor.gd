class_name T101TowerFloor
## Builds one storey of the tower interior: floor slab (with shaft holes), core walls with lift landings and
## service doors, perimeter sill, megacolumns, suspended ceiling with lights, and the zone fit-out.
## Built on demand by [T101FloorStreamer]; everything for a floor lives under one Node3D.
##
## Zone fit-outs are separate builders registered in [member zone_builders] (zone -> Callable(ctx)), so
## office, sky lobby, observatory etc. stay in their own files.

const PODIUM_EDGE_X := -30.0          ## tower floors 1-5 and B1 stop here; the podium mall continues west
const FACADE_INSET := 0.45            ## slab edge / sill line inside the curtain wall (E)
const CORE_WALL := 0.3
const DAMPER_LOW := 87
const DAMPER_HIGH := 92
const DAMPER_WELL := Rect2(-7.5, -7.5, 15.0, 15.0)   ## E: open well around the damper, 88F-92F

static var zone_builders : Dictionary = {}
## Extra slab openings per floor (stairs, voids): floor -> Array[Rect2].
static var extra_holes : Dictionary = {}
## Floors built entirely by another builder: floor -> Callable(int) -> Node3D.
static var special_builders : Dictionary = {}
## What a floor is fitted out as instead of what its zone would be (the game's own places, WP-232): floor -> Callable(ctx).
static var special_fits : Dictionary = {}


static func ceiling_height(f: int) -> float:
	var z := T101Spec.zone_of(f)
	var h := T101Spec.storey_height(f)
	match z:
		T101Spec.ZONE_LOBBY, T101Spec.ZONE_MALL:
			return h - 1.2
		T101Spec.ZONE_MECHANICAL, T101Spec.ZONE_COMMUNICATIONS:
			return h - 0.35
		T101Spec.ZONE_OBSERVATORY:
			return minf(h - 0.6, 4.4)
	return minf(h - 1.25, 2.9)


static func floor_key(f: int) -> String:
	match T101Spec.zone_of(f):
		T101Spec.ZONE_LOBBY, T101Spec.ZONE_MALL, T101Spec.ZONE_SKY_LOBBY:
			return "marble_floor"
		T101Spec.ZONE_MECHANICAL, T101Spec.ZONE_COMMUNICATIONS:
			return "concrete"
		T101Spec.ZONE_OBSERVATORY:
			return "deck_stone"
		T101Spec.ZONE_RESTAURANT:
			return "granite_dark"
		T101Spec.ZONE_CONFERENCE:
			return "carpet_blue"
	return "carpet_grey"


## Polygons of the floor plate outside the core (four arms), optionally clipped at the podium edge.
## Polygons of the floor plate. Below the top section: the plate outside the core (four arms). In the top
## section (91F+, no central core): the whole plate minus hoistways and the damper well. Extra holes come
## from [member extra_holes] of [param holes_of_floor] (defaults to [param f]).
static func ring_pieces(outline: PackedVector2Array, f: int, holes_of_floor := 0) -> Array:
	var C := T101Spec.CORE_HALF
	var R := 80.0
	var hf := f if holes_of_floor == 0 else holes_of_floor
	var holes : Array = extra_holes.get(hf, []).duplicate()
	var regions := []
	if has_core(f):
		regions = [T101Rects.mm(-R, -R, R, -C), T101Rects.mm(-R, C, R, R), T101Rects.mm(-R, -C, -C, C), T101Rects.mm(C, -C, R, C)]
	else:
		regions = [T101Rects.mm(-R, -R, R, R)]
		holes.append_array(T101LiftPlan.occupied_rects(f))
		if hf >= 88 and hf <= DAMPER_HIGH:
			holes.append(DAMPER_WELL)
	var out := []
	for region in regions:
		for r in (T101Rects.subtract(region, holes) if !holes.is_empty() else [region]):
			var rp := _rect_poly(r)
			for poly in Geometry2D.intersect_polygons(outline, rp):
				if f >= -1 and f <= 5:
					for clipped in Geometry2D.intersect_polygons(poly, _rect_poly(T101Rects.mm(PODIUM_EDGE_X, -R, R, R))):
						out.append(clipped)
				else:
					out.append(poly)
	return out


## Floors below the top section have the 22.5 m central core.
static func has_core(f: int) -> bool:
	return f < 91


static func _rect_poly(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


static func in_damper_zone(f: int) -> bool:
	return f >= DAMPER_LOW and f <= DAMPER_HIGH


static func build(f: int) -> Node3D:
	if special_builders.has(f):
		return special_builders[f].call(f)
	var root := Node3D.new()
	root.name = "T_" + T101Spec.floor_label(f)
	var kit := T101Fit.new_kit()
	var y := T101Spec.elevation(f)
	var h := T101Spec.storey_height(f)
	var hw := T101Spec.floor_half_width(f)
	var ceil_h := ceiling_height(f)
	var outline := T101Plan.outline(hw, FACADE_INSET)
	var pieces := ring_pieces(outline, f)
	var ctx := {
		"f": f, "y": y, "h": h, "hw": hw, "ceil_h": ceil_h, "outline": outline, "pieces": pieces,
		"kit": kit, "root": root, "zone": T101Spec.zone_of(f),
	}
	# an office's plaster has a grey skirting on every storey, so the wall must know where its own floor is (WP-232)
	kit.set_material("wall_plaster", StreetKit.wall_material("indoor_office", y + h, h, y))
	_slab(ctx)
	_core(ctx)
	_perimeter(ctx)
	_ceiling(ctx)
	var zb : Callable = special_fits.get(f, zone_builders.get(ctx.zone, Callable()))
	if zb.is_valid():
		zb.call(ctx)
	else:
		_default_fit(ctx)
	kit.build_into(root, "Floor", true, PhysicsLayers.ENVIRONMENT)
	T101Props.flush_goods(root)
	return root


static func _slab(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var y : float = ctx.y
	var key := floor_key(ctx.f)
	for poly in ctx.pieces:
		kit.cap(key, poly, y, Vector3.UP)
		kit.collide = false
		kit.cap("concrete", poly, y - 0.32, Vector3.DOWN)
		kit.collide = true
	# Core: solid except shaft hoistways (and the damper well).
	if !has_core(ctx.f):
		return
	var C := T101Spec.CORE_HALF
	var holes := []
	holes.append_array(T101LiftPlan.occupied_rects(ctx.f))
	if ctx.f >= 88 and ctx.f <= 91:
		holes.append(DAMPER_WELL)
	holes.append_array(extra_holes.get(ctx.f, []))
	# Where the core is open (damper levels) its underside is seen from below: give it a ceiling finish.
	var under := "deck_ceiling" if ctx.f >= DAMPER_LOW else "concrete"
	for r in T101Rects.subtract(T101Rects.mm(-C, -C, C, C), holes):
		T101Rects.slab(kit, key, r, y, 0.32, under)


## Core: below the damper levels a closed box with landing doors and service doors in its faces;
## at 87F-92F only the shafts that pass are enclosed, leaving the middle open around the damper.
static func _core(ctx: Dictionary) -> void:
	var f : int = ctx.f
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var h : float = ctx.h
	var C := T101Spec.CORE_HALF
	var stopping := T101LiftPlan.shafts_stopping_at(f)
	var wall_key := "wall_plaster"
	if ctx.zone in [T101Spec.ZONE_LOBBY, T101Spec.ZONE_SKY_LOBBY, T101Spec.ZONE_MALL]:
		wall_key = "stone_beige"
	elif ctx.zone == T101Spec.ZONE_OBSERVATORY:
		wall_key = "deck_panel"
	elif ctx.zone == T101Spec.ZONE_RESTAURANT:
		wall_key = "granite_dark"
	if ctx.zone == T101Spec.ZONE_MECHANICAL or ctx.zone == T101Spec.ZONE_COMMUNICATIONS:
		wall_key = "concrete"
	if !in_damper_zone(f) and f <= 90:
		for q in 4:
			var n := T101LiftPlan.face_normal(q)
			var t := T101LiftPlan.face_tangent(q)
			var openings := []     # [centre offset along t, width]
			for s in stopping:
				if s.face == q and (s.door_normal as Vector3).is_equal_approx(n):
					openings.append([T101LiftPlan.SLOT_OFFSETS[s.slot], T101LiftPlan.DOOR_WIDTH + 0.1])
			_wall_with_openings(kit, wall_key, n * (C - CORE_WALL * 0.5), t, n, -C, C, openings, y, y + h - T101Spec.STOREY_TOP_GAP, T101LiftPlan.DOOR_HEIGHT + 0.05)
			# Door surrounds on landings.
			for o in openings:
				var p : Vector3 = n * C + t * o[0] + Vector3(0, y, 0)
				_door_surround(kit, p, n, t)
		_service_doors(ctx)
	else:
		# Enclose each shaft individually.
		for s in T101LiftPlan.shafts_through(f):
			var r := T101LiftPlan.shaft_rect(s)
			var stops_here : bool = (s.stops as Array).has(f)
			var dn : Vector3 = s.door_normal
			for side in 4:
				var n := T101LiftPlan.face_normal(side)
				var t := T101LiftPlan.face_tangent(side)
				var half_n := (r.size.x if absf(n.x) > 0.5 else r.size.y) * 0.5
				var half_t := (r.size.y if absf(n.x) > 0.5 else r.size.x) * 0.5
				var centre := Vector3(r.get_center().x, 0, r.get_center().y) + n * (half_n - 0.1)
				var openings := []
				if stops_here and dn.is_equal_approx(n):
					openings.append([0.0, T101LiftPlan.DOOR_WIDTH + 0.1])
					_door_surround(kit, Vector3(r.get_center().x, y, r.get_center().y) + n * half_n, n, t)
				_wall_with_openings(kit, wall_key, centre, t, n, -half_t, half_t, openings, y, y + h - T101Spec.STOREY_TOP_GAP, T101LiftPlan.DOOR_HEIGHT + 0.05, 0.2)
	for s in stopping:
		if f >= -1 or s.id.begins_with("P") or s.id == "F1":
			T101Landing.create(root, s, f)


## A straight wall centred on line point [param c] (y ignored) along [param t], from a to b along t,
## with door openings [[centre, width]] of height [param door_h].
static func _wall_with_openings(kit: MeshKit, key: String, c: Vector3, t: Vector3, n: Vector3, a: float, b: float,
		openings: Array, y0: float, y1: float, door_h: float, thick := CORE_WALL) -> void:
	openings.sort_custom(func(p, q): return p[0] < q[0])
	var basis := Basis(t, Vector3.UP, t.cross(Vector3.UP))
	var cursor := a
	for o in openings:
		var o0 : float = o[0] - o[1] * 0.5
		var o1 : float = o[0] + o[1] * 0.5
		if o0 > cursor:
			_wall_piece(kit, key, c, t, basis, cursor, o0, y0, y1, thick)
		_wall_piece(kit, key, c, t, basis, o0, o1, y0 + door_h, y1, thick)
		cursor = o1
	if cursor < b:
		_wall_piece(kit, key, c, t, basis, cursor, b, y0, y1, thick)


static func _wall_piece(kit: MeshKit, key: String, c: Vector3, t: Vector3, basis: Basis, a: float, b: float,
		y0: float, y1: float, thick: float) -> void:
	if b - a < 0.01 or y1 - y0 < 0.01:
		return
	var mid := c + t * ((a + b) * 0.5)
	kit.box(key, Vector3(mid.x, (y0 + y1) * 0.5, mid.z), Vector3(b - a, y1 - y0, thick), basis)


static func _door_surround(kit: MeshKit, p: Vector3, n: Vector3, t: Vector3) -> void:
	var dw := T101LiftPlan.DOOR_WIDTH
	var dh := T101LiftPlan.DOOR_HEIGHT
	var basis := Basis(t, Vector3.UP, t.cross(Vector3.UP))
	kit.collide = false
	for sgn : float in [-1.0, 1.0]:
		kit.box("steel_brushed", p + t * (sgn * (dw * 0.5 + 0.08)) + n * 0.04 + Vector3(0, dh * 0.5, 0), Vector3(0.16, dh + 0.1, 0.06), basis)
	kit.box("steel_brushed", p + n * 0.04 + Vector3(0, dh + 0.08, 0), Vector3(dw + 0.32, 0.16, 0.06), basis)
	kit.box("granite_dark", p + n * 0.15 + Vector3(0, 0.005, 0), Vector3(dw + 0.3, 0.01, 0.3), basis)
	kit.collide = true


## Stairs and services in the core faces wherever no shaft uses the slot (public floors only).
static func _service_doors(ctx: Dictionary) -> void:
	var f : int = ctx.f
	if !T101Spec.is_public(f):
		return
	var used := T101LiftPlan.occupied_slots(f)
	var C := T101Spec.CORE_HALF
	var labels := {
		Vector2i(T101LiftPlan.FACE_NORTH, 0): ["Fire stairs", "Fire stairs: emergency use only. The door is alarmed."],
		Vector2i(T101LiftPlan.FACE_NORTH, 5): ["Fire stairs", "Fire stairs: emergency use only. The door is alarmed."],
		Vector2i(T101LiftPlan.FACE_NORTH, 3): ["Restrooms", "Restrooms are closed for cleaning."],
		Vector2i(T101LiftPlan.FACE_WEST, 0): ["Electrical", "Locked. Authorised personnel only."],
		Vector2i(T101LiftPlan.FACE_WEST, 5): ["Riser", "Locked. Authorised personnel only."],
	}
	for key in labels:
		if used.has(key):
			continue
		var n := T101LiftPlan.face_normal(key.x)
		var t := T101LiftPlan.face_tangent(key.x)
		var p : Vector3 = n * C + t * T101LiftPlan.SLOT_OFFSETS[key.y] + Vector3(0, ctx.y, 0)
		T101Fit.locked_door(ctx.kit, ctx.root, p, n, labels[key][0], labels[key][1], 1.0, 2.2)
		if labels[key][0] == "Fire stairs":     # WP-232
			T101Fit.battery_lamp(ctx.root, p + Vector3(0, minf(ctx.ceil_h - 0.22, 2.9), 0) + t * 0.85 + n * 0.005, n)
			T101Props.put(ctx.root, "mrt_exit_lamp", Transform3D(T101Fit.facing(n), p + Vector3(0, ctx.ceil_h - 0.32, 0) + n * 0.75))
	if ctx.zone != T101Spec.ZONE_LOBBY and ctx.zone != T101Spec.ZONE_MALL and !in_damper_zone(f):     # what hangs on every floor's core: the hydrant's door
		var n2 := T101LiftPlan.face_normal(T101LiftPlan.FACE_NORTH)
		T101Props.put(ctx.root, "mrt_hydrant", Transform3D(T101Fit.facing(n2), n2 * (C + 0.012) + T101LiftPlan.face_tangent(T101LiftPlan.FACE_NORTH) * 6.9 + Vector3(0, ctx.y + 0.35, 0)))


## Low sill / heating cabinet along the curtain wall, and the megacolumns.
static func _perimeter(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var y : float = ctx.y
	var hw : float = ctx.hw
	var f : int = ctx.f
	var o : PackedVector2Array = ctx.outline
	var sill_h := 0.0 if ctx.zone in [T101Spec.ZONE_OBSERVATORY, T101Spec.ZONE_LOBBY, T101Spec.ZONE_MALL] else 0.65
	for i in o.size():
		var a := o[i]
		var b := o[(i + 1) % o.size()]
		if f >= -1 and f <= 5 and (a.x < PODIUM_EDGE_X + 0.5 or b.x < PODIUM_EDGE_X + 0.5):
			continue
		if sill_h > 0.0:
			var d := (b - a).normalized()
			var inward := Vector2(-d.y, d.x)
			if inward.dot(-(a + b) * 0.5) < 0.0:
				inward = -inward
			kit.wall("white_paint", a + inward * 0.12, b + inward * 0.12, y, y + sill_h, 0.24)
			kit.collide = false        # WP-232: its top is a grille, its foot dark
			kit.wall("black_metal", a + inward * 0.13, b + inward * 0.13, y + sill_h, y + sill_h + 0.012, 0.13)
			kit.wall("black_metal", a + inward * 0.245, b + inward * 0.245, y, y + 0.08, 0.004)
			kit.collide = true
	# Megacolumns (V: two per face, 22.5 m apart; E: size, setback from the facade).
	var col := clampf(2.6 - (y / 400.0) * 1.0, 1.4, 2.6)
	var hw_top := T101Spec.half_width_at(y + ctx.h - 0.05)
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		for sgn : float in [-1.0, 1.0]:
			var at := minf(hw, hw_top) - FACADE_INSET - col * 0.5 - 0.6
			if at - col * 0.5 < T101Spec.CORE_HALF + 1.0:
				continue
			var p : Vector3 = n * at + t * (sgn * T101Spec.MEGACOLUMN_SPACING * 0.5)
			if f >= -1 and f <= 5 and p.x < PODIUM_EDGE_X + 1.0:
				continue
			var clad := "stone_grey" if ctx.zone in [T101Spec.ZONE_LOBBY, T101Spec.ZONE_MALL] else "stone_beige" if ctx.zone in [T101Spec.ZONE_OBSERVATORY, T101Spec.ZONE_SKY_LOBBY] else "wall_plaster"
			kit.box(clad, Vector3(p.x, y + (ctx.h - T101Spec.STOREY_TOP_GAP) * 0.5, p.z), Vector3(col, ctx.h - T101Spec.STOREY_TOP_GAP, col))
			if clad == "stone_grey" or ctx.zone == T101Spec.ZONE_MECHANICAL or ctx.zone == T101Spec.ZONE_COMMUNICATIONS:
				continue
			kit.collide = false        # WP-232: a foot, a dark line under the ceiling, steel on its corners as high as a trolley
			kit.box("black_metal", Vector3(p.x, y + 0.06, p.z), Vector3(col + 0.024, 0.12, col + 0.024))
			kit.box("black_metal", Vector3(p.x, y + ctx.ceil_h - 0.03, p.z), Vector3(col + 0.02, 0.06, col + 0.02))
			for cx : float in [-0.5, 0.5]:
				for cz : float in [-0.5, 0.5]:
					kit.box("steel_brushed" if clad == "wall_plaster" else "ornament_bronze", Vector3(p.x + cx * col, y + 0.72, p.z + cz * col), Vector3(0.09, 1.2, 0.09) if clad == "wall_plaster" else Vector3(0.05, 1.2, 0.05))
			kit.collide = true


static func _ceiling(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var f : int = ctx.f
	var y : float = ctx.y + ctx.ceil_h
	if ctx.zone == T101Spec.ZONE_MECHANICAL or ctx.zone == T101Spec.ZONE_COMMUNICATIONS:
		return
	var hw_c := T101Spec.half_width_at(y) if f > 0 else T101Spec.base_half_width()
	var pieces := ring_pieces(T101Plan.outline(hw_c, FACADE_INSET), f, f + 1)   # open under stairs to the floor above
	kit.collide = false
	var night : bool = ctx.zone == T101Spec.ZONE_OBSERVATORY
	var size := Vector3(1.8, 0.02, 0.09) if night else Vector3(1.2, 0.02, 0.6)
	for poly in pieces:
		kit.cap("deck_ceiling" if night else "ceiling", poly, y, Vector3.DOWN)
		# Light panels on a 3.6 m grid, only where they fall inside this piece.
		var r := Rect2(poly[0], Vector2.ZERO)
		for p in poly:
			r = r.expand(p)
		var sp := 3.6
		var x := r.position.x + sp * 0.5
		while x < r.end.x:
			var z := r.position.y + sp * 0.5
			while z < r.end.y:
				if Geometry2D.is_point_in_polygon(Vector2(x, z), poly):
					kit.box("emissive_warm" if night else "emissive_white", Vector3(x, y - 0.006, z), size)
					if !night:       # its frame
						for e : float in [-1.0, 1.0]:
							kit.box("frame_metal", Vector3(x, y - 0.012, z + e * 0.315), Vector3(1.29, 0.024, 0.03))
							kit.box("frame_metal", Vector3(x + e * 0.63, y - 0.012, z), Vector3(0.03, 0.024, 0.60))
				z += sp
			x += sp
	kit.collide = true
	# A few shadowless fills around the ring (daylight does most of the work).
	var mid := (T101Spec.CORE_HALF + hw_c) * 0.5
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		for sgn : float in [-1.0, 1.0]:
			var p : Vector3 = n * mid + t * (sgn * mid * 0.6) + Vector3(0, y - 0.4, 0)
			if f >= -1 and f <= 5 and p.x < PODIUM_EDGE_X:
				continue
			T101Fit.window_light(ctx.root, p, 0.9, 14.0)


## Placeholder fit-out for zones without a registered builder: floor sign by the lifts.
static func _default_fit(ctx: Dictionary) -> void:
	if ctx.zone == T101Spec.ZONE_MECHANICAL or ctx.zone == T101Spec.ZONE_COMMUNICATIONS:
		_plant_room(ctx)
		return
	var C := T101Spec.CORE_HALF
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		T101Fit.label(ctx.root, T101Spec.floor_label(ctx.f), n * (C + 0.02) + Vector3(0, ctx.y + 2.75, 0) + T101LiftPlan.face_tangent(q) * 0.0,
			T101Fit.facing(n), 96, Color(0.25, 0.27, 0.3), 0.004, false)


## Mechanical / communications floors: exposed services and plant (not open to the public).
static func _plant_room(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var rng := RandomNumberGenerator.new()
	rng.seed = ctx.f * 977
	var hw : float = ctx.hw
	var C := T101Spec.CORE_HALF
	for i in 10:
		var q := i % 4
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		var d := rng.randf_range(C + 2.5, hw - 3.5)
		if d < C + 2.0:
			continue
		var p := n * d + t * rng.randf_range(-C, C) + Vector3(0, ctx.y, 0)
		var s := Vector3(rng.randf_range(2.0, 4.5), rng.randf_range(1.6, 2.6), rng.randf_range(1.5, 2.5))
		kit.box("steel_brushed" if i % 2 == 0 else "structure", p + Vector3(0, s.y * 0.5, 0), s, Basis(Vector3.UP, (q % 2) * PI * 0.5))
	# Duct ring below the slab above.
	kit.collide = false
	var r := (C + hw) * 0.5
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		kit.box("steel_brushed", n * r + Vector3(0, ctx.y + ctx.h - 0.8, 0), Vector3(1.0, 0.6, 1.0).abs() + t.abs() * (2.0 * r - 1.0) + Vector3(0, 0, 0), Basis.IDENTITY)
	kit.collide = true
