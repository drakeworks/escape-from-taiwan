class_name T101Parking
## Basement levels B2-B5: parking (V: parking on B2-B5, about 1,839 spaces in total), ramps, lift lobby at the
## tower core and plant/service rooms behind locked doors (E: layout, bay grid, ramp positions).
##
## Grid: 8.4 m column spacing, 2.5 m x 5.0 m bays, 6.4 m aisles (E: typical Taiwanese basement).
## Vehicle entry: the street ramp from Songshou Rd lands on B2 (see site builder); inter-level ramps in the
## west strip alternate lanes so each level has a down ramp beside the up arrival.

const AREA := Rect2(-175.4, -81.4, 206.4, 122.8)   # x -175.4..31, z -81.4..41.4 (E)
const LANE_A := Rect2(-158, -72, 7, 30)            # inter-level ramps (E)
const LANE_B := Rect2(-150, -72, 7, 30)
const PLANT := Rect2(-175.4, -81.4, 15.0, 52.0)    # mechanical plant rooms on every level (E)
const GUARDS_ROOM := Rect2(-141.0, -82.0, 8.6, 7.5)   # B2: no cars before the guards' room (WP-215, side_lu.gd)
const CORE_CLEAR := 13.5
const CAR_COLOURS := ["car_paint_white", "car_paint_red", "car_paint_blue", "black_metal", "car_paint_yellow", "steel_brushed"]


## Down-ramp lane from level f to f-1 (none on B5).
static func down_lane(f: int) -> Rect2:
	return LANE_A if f % 2 == 0 else LANE_B


## The lowest parking level that exists (WP-138: B3 when only the story storeys are playable; B4-B5 are
## sealed, the B3 down ramp is closed off).
static func lowest_level() -> int:
	var f := T101Spec.LOWEST_FLOOR
	while f < -2 and !T101Spec.is_playable(f):
		f += 1
	return f


static func build_level(f: int) -> Node3D:
	var root := Node3D.new()
	root.name = "Parking_" + T101Spec.floor_label(f)
	var kit := T101Fit.new_kit()
	T101Materials.apply(kit, ["car_paint_white", "car_paint_red", "car_paint_blue", "car_paint_yellow"])
	var y := T101Spec.elevation(f)
	var h := T101Spec.storey_height(f)
	var holes := []
	if f > lowest_level():
		holes.append(down_lane(f))
	holes.append_array(T101LiftPlan.occupied_rects(f))
	for r in T101Rects.subtract(AREA, holes):
		T101Rects.slab(kit, "parking_floor", r, y, 0.4, "concrete")
	# Perimeter retaining walls.
	var a := AREA
	for e in [[Vector2(a.position.x, a.position.y), Vector2(a.end.x, a.position.y)], [Vector2(a.end.x, a.position.y), Vector2(a.end.x, a.end.y)],
			[Vector2(a.end.x, a.end.y), Vector2(a.position.x, a.end.y)], [Vector2(a.position.x, a.end.y), Vector2(a.position.x, a.position.y)]]:
		kit.wall("concrete_dark", e[0], e[1], y, y + h - T101Spec.STOREY_TOP_GAP, 0.4)
	_soffit(kit, f)
	_core(kit, root, f, y, h)
	_ramps(kit, root, f, y, h)
	_plant(kit, root, f, y, h)
	var bays := _bays(f)
	_columns(kit, f, y, h, bays)
	_markings(kit, f, y, bays)
	_cars(root, f, y, bays)
	_lights(kit, root, f, y, h)
	T101Fit.label(root, T101Spec.floor_label(f), Vector3(-CORE_CLEAR - 0.05, y + 2.4, 0), T101Fit.facing(Vector3.LEFT), 200, Color(1.0, 0.8, 0.2), 0.006)
	kit.build_into(root, "Parking", true, PhysicsLayers.ENVIRONMENT)
	return root


static func _soffit(kit: MeshKit, f: int) -> void:
	# Every level has its own soffit: B1 above B2 only covers the mall and the tower, the plaza surface is
	# single-sided, and the level above may not be streamed in yet.
	var yc := (T101Spec.elevation(-1) if f == -2 else T101Spec.elevation(f + 1)) - 0.42
	var rr := T101SiteLayout.RAMP
	kit.collide = false
	var openings := [Rect2(rr.position.x, AREA.position.y, rr.size.x, rr.end.y - AREA.position.y)] if f == -2 else [down_lane(f + 1)]
	openings.append_array(T101LiftPlan.occupied_rects(f))
	for r in T101Rects.subtract(AREA, openings):
		kit.face("concrete", [Vector3(r.position.x, yc, r.position.y), Vector3(r.end.x, yc, r.position.y),
			Vector3(r.end.x, yc, r.end.y), Vector3(r.position.x, yc, r.end.y)], Vector3.DOWN)
	kit.collide = true


static func _blocked(p: Vector2, f: int) -> bool:
	if absf(p.x) < CORE_CLEAR and absf(p.y) < CORE_CLEAR:
		return true
	if LANE_A.grow(1.0).has_point(p) or LANE_B.grow(1.0).has_point(p) or PLANT.grow(1.0).has_point(p):
		return true
	if f == -2 and T101SiteLayout.RAMP.grow(1.5).has_point(p):
		return true
	return false


## Core of the tower at basement levels: closed box with the mall/parking lifts and the service lift.
static func _core(kit: MeshKit, root: Node3D, f: int, y: float, h: float) -> void:
	var C := T101Spec.CORE_HALF
	var stopping := T101LiftPlan.shafts_stopping_at(f)
	for q in 4:
		var n := T101LiftPlan.face_normal(q)
		var t := T101LiftPlan.face_tangent(q)
		var openings := []
		for s in stopping:
			if s.face == q:
				openings.append([T101LiftPlan.SLOT_OFFSETS[s.slot], T101LiftPlan.DOOR_WIDTH + 0.1])
		T101TowerFloor._wall_with_openings(kit, "concrete", n * (C - 0.15), t, n, -C, C, openings, y, y + h - T101Spec.STOREY_TOP_GAP, T101LiftPlan.DOOR_HEIGHT + 0.05)
		for o in openings:
			T101TowerFloor._door_surround(kit, n * C + t * o[0] + Vector3(0, y, 0), n, t)
	for s in stopping:
		T101Landing.create(root, s, f)
	# Pedestrian zone markings in front of the lifts.
	kit.collide = false
	kit.box("yellow_paint", Vector3(-C - 2.5, y + 0.006, 0), Vector3(5.0, 0.01, 2 * C))
	kit.box("parking_floor", Vector3(-C - 2.5, y + 0.026, 0), Vector3(4.7, 0.01, 2 * C - 0.3))   # 2 cm over the paint (WP-139)
	kit.collide = true
	T101Fit.label(root, "Lifts P1 P2 to the mall and the Observatory (5F)", Vector3(-C - 0.05, y + 2.6, -4.0), T101Fit.facing(Vector3.LEFT), 36, Color(0.95, 0.95, 0.95))


static func _ramps(kit: MeshKit, root: Node3D, f: int, y: float, h: float) -> void:
	# Down ramp from this level (hole in this slab) and the arriving ramp from the level above.
	if f == lowest_level() and f > T101Spec.LOWEST_FLOOR:
		# WP-138: the ramp to the sealed levels below is closed: a barrier across where it would start.
		var cl := down_lane(f)
		kit.wall("concrete", Vector2(cl.position.x, cl.position.y + 1.0), Vector2(cl.end.x, cl.position.y + 1.0), y, y + 1.1, 0.3)
		T101Fit.label(root, "CLOSED  B4-B5 flooded", Vector3(cl.get_center().x, y + 2.5, cl.position.y + 0.7), T101Fit.facing(Vector3(0, 0, -1)), 60, Color(1.0, 0.4, 0.3))
	elif f > T101Spec.LOWEST_FLOOR:
		var lane := down_lane(f)
		var y_low := T101Spec.elevation(f - 1)
		var top_z := lane.position.y
		var bot_z := lane.end.y
		var x0 := lane.position.x
		var x1 := lane.end.x
		var nrm := Vector3(0, 1, (y - y_low) / (bot_z - top_z)).normalized()
		kit.quad("parking_floor", Vector3(x0, y, top_z), Vector3(x1, y, top_z), Vector3(x1, y_low, bot_z), Vector3(x0, y_low, bot_z), nrm)
		kit.collide = false
		kit.quad("concrete", Vector3(x0, y - 0.3, top_z), Vector3(x1, y - 0.3, top_z), Vector3(x1, y_low - 0.3, bot_z), Vector3(x0, y_low - 0.3, bot_z), -nrm)
		kit.collide = true
		for x in [x0, x1]:
			kit.wall("concrete", Vector2(x, top_z), Vector2(x, bot_z), y_low, y + 1.0, 0.25)
		T101Fit.label(root, "DOWN  to " + T101Spec.floor_label(f - 1), Vector3((x0 + x1) * 0.5, y + 2.5, top_z - 0.3), T101Fit.facing(Vector3(0, 0, -1)), 60, Color(1.0, 0.85, 0.3))
	if f == -2:
		T101Fit.label(root, "EXIT  to Songshou Rd", Vector3(T101SiteLayout.RAMP.get_center().x, y + 2.6, T101SiteLayout.RAMP.end.y + 0.5), T101Fit.facing(Vector3.BACK), 60, Color(0.4, 1.0, 0.5))
		# Barriers either side of the street ramp where it descends into B2.
		var rr := T101SiteLayout.RAMP
		for x in [rr.position.x - 0.2, rr.end.x + 0.2]:
			kit.wall("concrete", Vector2(x, T101Mall.P.position.y), Vector2(x, rr.end.y - 6.0), y, y + 1.0, 0.3)


static func _plant(kit: MeshKit, root: Node3D, f: int, y: float, h: float) -> void:
	var r := PLANT
	# 2 cm under the perimeter walls' tops, which they meet (and which show through the ramp opening).
	kit.wall("concrete", Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y), y, y + h - T101Spec.STOREY_TOP_GAP - 0.02, 0.3)
	kit.wall("concrete", Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), y, y + h - T101Spec.STOREY_TOP_GAP - 0.02, 0.3)
	var label := "Mechanical plant" if f <= -4 else ("Electrical room" if f == -3 else "Loading and service")
	T101Fit.locked_door(kit, root, Vector3(r.end.x + 0.16, y, r.position.y + 14.0), Vector3.RIGHT, label, "Locked. Authorised personnel only.", 1.8, 2.4)
	T101Fit.locked_door(kit, root, Vector3(r.end.x - 6.0, y, r.end.y + 0.16), Vector3.BACK, "Fire stairs", "Fire stairs: emergency use only.", 1.0, 2.2)


## Bay positions [Vector2 centre, facing (+1 nose to +z, -1 nose to -z)] for this level.
static func _bays(f: int) -> Array:
	var out := []
	var z := AREA.position.y + 0.4
	while z + 16.4 <= AREA.end.y + 0.1:
		for row in 2:
			var zc := z + 2.5 if row == 0 else z + 13.9
			var facing := -1 if row == 0 else 1
			var x := AREA.position.x + 1.0
			while x + 2.5 < AREA.end.x - 0.5:
				var c := Vector2(x + 1.25, zc)
				# Column every 8.4 m (three bays + 0.9 m column).
				if !_blocked(c, f):
					out.append([c, facing])
				x += 2.5
				if int(round((x - AREA.position.x - 1.0) / 2.5)) % 3 == 0:
					x += 0.9
		z += 16.4
	return out


static func _columns(kit: MeshKit, f: int, y: float, h: float, bays: Array) -> void:
	var z := AREA.position.y + 0.4
	while z + 16.4 <= AREA.end.y + 0.1:
		for zc in [z + 5.0, z + 11.4]:
			var x := AREA.position.x + 1.0 + 7.5 + 0.45
			while x < AREA.end.x - 1.0:
				if !_blocked(Vector2(x, zc), f):
					kit.box("concrete", Vector3(x, y + (h - T101Spec.STOREY_TOP_GAP) * 0.5, zc), Vector3(0.8, h - T101Spec.STOREY_TOP_GAP, 0.8))
				x += 8.4
		z += 16.4


static func _markings(kit: MeshKit, f: int, y: float, bays: Array) -> void:
	kit.collide = false
	for b in bays:
		var c : Vector2 = b[0]
		kit.box("white_paint", Vector3(c.x - 1.25, y + 0.012, c.y), Vector3(0.1, 0.01, 4.8))
	# Driving direction arrows down the aisles.
	var z := AREA.position.y + 0.4 + 8.2
	while z < AREA.end.y:
		var x := AREA.position.x + 20.0
		while x < AREA.end.x - 10.0:
			if !_blocked(Vector2(x, z), f):
				kit.box("white_paint", Vector3(x, y + 0.012, z), Vector3(3.0, 0.01, 0.3))
				kit.box("white_paint", Vector3(x + 1.2, y + 0.014, z + 0.35), Vector3(0.8, 0.01, 0.3), Basis(Vector3.UP, 0.7))
				kit.box("white_paint", Vector3(x + 1.2, y + 0.016, z - 0.35), Vector3(0.8, 0.01, 0.3), Basis(Vector3.UP, -0.7))
			x += 25.0
		z += 16.4
	kit.collide = true


## Parked cars: one MultiMesh per colour of a simple procedural car, plus box colliders.
static func _cars(root: Node3D, f: int, y: float, bays: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1839 + f * 31
	var fill := 0.72 if f >= -3 else 0.5
	var per_colour : Dictionary = {}
	var body := StaticBody3D.new()
	body.name = "Cars"
	root.add_child(body)
	for b in bays:
		if rng.randf() > fill:
			continue
		var c : Vector2 = b[0]
		var colour : String = CAR_COLOURS[rng.randi() % CAR_COLOURS.size()]
		var yaw := 0.0 if b[1] > 0 else PI
		var xf := Transform3D(Basis(Vector3.UP, yaw + rng.randf_range(-0.03, 0.03)), Vector3(c.x + rng.randf_range(-0.1, 0.1), y, c.y + rng.randf_range(-0.2, 0.2)))
		if f == -2 and GUARDS_ROOM.has_point(c):   # (the dice for the others fall as before)
			continue
		if !per_colour.has(colour):
			per_colour[colour] = []
		per_colour[colour].append(xf)
		T101Escalator._add_box(body, Transform3D(xf.basis, xf.origin + Vector3(0, 0.75, 0)), Vector3(1.8, 1.5, 4.5))
	for colour in per_colour:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = car_mesh(colour)
		var list : Array = per_colour[colour]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.visibility_range_end = 120.0
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.name = "Cars_" + colour
		mmi.multimesh = mm
		root.add_child(mmi)


static var _car_meshes : Dictionary = {}


static func clear_cache() -> void:
	_car_meshes.clear()
	VehicleModels.clear_cache()


## A car for [param colour] (a car_paint_* key), nose towards +Z, wheels on y 0 (WP-202: VehicleModels). Falls back to the
## generic box car if the models are missing.
static func car_mesh(colour: String) -> ArrayMesh:
	if !VehicleModels.PAINT.has(colour) or !VehicleModels.exists():
		return box_car_mesh(colour)
	var spec : Array = VehicleModels.PAINT[colour]
	return VehicleModels.mesh(spec[0], spec[1])


## The far car, painted by MultiMesh instance colour (WP-096, D-165: one far mesh for every colour).
static func tinted_box_car_mesh() -> ArrayMesh:
	return VehicleModels.far_mesh()


## The paint colour of a car colour key (for the far mesh).
static func paint_colour(colour: String) -> Color:
	return VehicleModels.PAINT[colour][1] if VehicleModels.PAINT.has(colour) else Color(0.7, 0.7, 0.7)


## Generic hatchback/sedan built in code (before WP-135; the fallback), ~4.5 m long, nose towards +Z.
static func box_car_mesh(colour: String) -> ArrayMesh:
	if _car_meshes.has("box_" + colour):
		return _car_meshes["box_" + colour]
	var kit := MeshKit.new()
	T101Materials.apply(kit, [colour, "glass_clear", "rubber", "chrome", "black_metal", "emissive_sign_red", "emissive_white"])
	kit.collide = false
	kit.box(colour, Vector3(0, 0.62, 0), Vector3(1.78, 0.62, 4.45))
	kit.loft(colour, T101Plan.rect(Vector2(0, -0.25), Vector2(0.86, 1.35)), 0.93, T101Plan.rect(Vector2(0, -0.35), Vector2(0.72, 0.95)), 1.42, false, true)
	kit.box("black_metal", Vector3(0, 1.18, 0.75), Vector3(1.5, 0.42, 0.06), Basis(Vector3.RIGHT, -0.55))
	kit.box("black_metal", Vector3(0, 1.18, -1.48), Vector3(1.4, 0.4, 0.06), Basis(Vector3.RIGHT, 0.5))
	for sx : float in [-0.84, 0.84]:
		for sz : float in [-1.4, 1.4]:
			kit.cylinder("rubber", Vector3(sx - 0.12 * signf(sx), 0.33, sz), 0.33, 0.33, 0.24, 8)
	kit.box("emissive_white", Vector3(-0.6, 0.72, 2.23), Vector3(0.35, 0.12, 0.02))
	kit.box("emissive_white", Vector3(0.6, 0.72, 2.23), Vector3(0.35, 0.12, 0.02))
	kit.box("emissive_sign_red", Vector3(-0.65, 0.78, -2.23), Vector3(0.3, 0.1, 0.02))
	kit.box("emissive_sign_red", Vector3(0.65, 0.78, -2.23), Vector3(0.3, 0.1, 0.02))
	var m := kit.commit()
	_car_meshes["box_" + colour] = m
	return m


static func _lights(kit: MeshKit, root: Node3D, f: int, y: float, h: float) -> void:
	kit.collide = false
	var z := AREA.position.y + 0.4 + 8.2
	while z < AREA.end.y:
		var x := AREA.position.x + 4.0
		while x < AREA.end.x - 2.0:
			if !_blocked(Vector2(x, z), f):
				kit.box("emissive_white", Vector3(x, y + h - 0.45, z), Vector3(1.2, 0.05, 0.12))
			x += 6.0
		z += 16.4
	kit.collide = true
	# Fill lights on a ~30 m grid along the aisles (E: stands in for rows of fluorescent tubes).
	var lz := AREA.position.y + 0.4 + 8.2
	while lz < AREA.end.y:
		var lx := AREA.position.x + 18.0
		while lx < AREA.end.x:
			if !_blocked(Vector2(lx, lz), f):
				T101Fit.fill_light(root, Vector3(lx, y + h - 0.7, lz), 2.0, 22.0, Color(0.92, 0.96, 1.0))
			lx += 30.0
		lz += 32.8


## Whether two cars' footprints (w x l, long in local z) overlap on the ground: a separating-axis test on the two
## rectangles. Used so the outbreak's abandoned cars and the kerb's parked cars never stand inside each other (47
## pairs did, found by the WP-193 scene audit).
static func cars_overlap(a: Transform3D, b: Transform3D, w := 1.9, l := 4.6) -> bool:
	var axes := []
	for t in [a, b]:
		var x : Vector3 = t.basis.x
		var z : Vector3 = t.basis.z
		axes.append(Vector2(x.x, x.z).normalized())
		axes.append(Vector2(z.x, z.z).normalized())
	var ca := _corners(a, w, l)
	var cb := _corners(b, w, l)
	for ax in axes:
		var amin := INF
		var amax := -INF
		var bmin := INF
		var bmax := -INF
		for c in ca:
			var d : float = (ax as Vector2).dot(c)
			amin = minf(amin, d)
			amax = maxf(amax, d)
		for c in cb:
			var d : float = (ax as Vector2).dot(c)
			bmin = minf(bmin, d)
			bmax = maxf(bmax, d)
		if amax < bmin or bmax < amin:
			return false
	return true


static func _corners(t: Transform3D, w: float, l: float) -> Array:
	var out := []
	for sx in [-0.5, 0.5]:
		for sz in [-0.5, 0.5]:
			var p := t * Vector3(sx * w, 0, sz * l)
			out.append(Vector2(p.x, p.z))
	return out
