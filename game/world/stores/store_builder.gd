class_name StoreBuilder
extends RefCounted
## Builds a convenience store from a StoreLayout + StoreBrand (WP-033, D-036). Everything brand-specific
## comes from the StoreBrand; nothing here checks a brand id.
##
## Geometry is merged per material with MeshKit (shell, fixtures, exterior), product stock is one
## MultiMesh per product label, so a full store stays well under 60 draw calls. Lootable fixtures are
## LootContainers (collision only, the fixture mesh is part of the merged geometry); appliances are
## StoreAppliances. Lit parts (sign, ceiling panels, fridge glow, lights) are separate so StoreInstance
## can switch power.

## Module sizes (WP-033 table), metres: x = length along its row, y = height, z = depth.
const SHELF := Vector3(1.0, 1.8, 0.4)
const FRIDGE := Vector3(1.2, 2.0, 0.75)
const CHILLER := Vector3(1.2, 1.6, 0.75)
const COUNTER := Vector3(2.5, 1.0, 0.8)
const TABLE := Vector3(0.8, 0.75, 0.8)
const WALL_T := 0.2
const SHELF_LEVELS := [0.12, 0.55, 0.98, 1.41]
const CONTAINER_LAYER := 3
## Walking room (WP-137): a player is a 0.4 m-radius capsule, so passages are at least 1.0 m clear.
const STAFF_GAP := 1.05          # behind the counter, between the counter and the bench
const STAFF_DOOR_W := 1.2        # the back room doorway
const SEATING_DEPTH := 1.4       # extra front aisle depth when the store has tables


static func staff_door_x(hw: float) -> float:
	return hw - 1.5

var layout : StoreLayout
var brand : StoreBrand
var store : StoreInstance
var rng := RandomNumberGenerator.new()
var dice := RandomNumberGenerator.new()   # for the goods alone: which shelves fall and what is looted stays as it was
var shell := MeshKit.new()     # walls, floor, ceiling, fixtures (collision)
var loose := MeshKit.new()     # fixtures without trimesh collision (lootable: their container collides)
var lit := MeshKit.new()       # ceiling panels (switch with power)
var glow := MeshKit.new()      # fridge interiors (switch with power)
var goods : Array = []         # what lies on the shelves and about: [StoreGoods id, Transform3D] (WP-204)
var parts : StreetKit          # the fixtures (tools/assets/street/modules_store.py)
var _glass : StandardMaterial3D
var door_x := 0.0  # layout.door_x clamped to the shop front
var outbreak := false
var stock := 1.0
var _fallen := {}             # gondola module index -> true
var _module_index := 0


## [param in_outbreak]: the outbreak state (no power, doors stuck part-open, low stock, knocked-over
## shelves, litter, some containers already looted). Deterministic for a layout.
static func build(l: StoreLayout, brand_override: StoreBrand = null, in_outbreak := false) -> StoreInstance:
	var b := StoreBuilder.new()
	return b._build(l, brand_override if brand_override else l.brand, in_outbreak)


func _build(l: StoreLayout, br: StoreBrand, in_outbreak := false) -> StoreInstance:
	layout = l
	brand = br
	outbreak = in_outbreak
	stock = l.outbreak_stock if in_outbreak else l.stock
	rng.seed = hash(l.store_id) ^ l.seed
	dice.seed = rng.seed + 1
	door_x = clampf(l.door_x, -l.width * 0.5 + 0.5 + l.door_width * 0.5, l.width * 0.5 - 0.5 - l.door_width * 0.5)
	store = StoreInstance.new()
	store.name = "Store_" + l.store_id
	store.brand = br
	store.layout = l
	store.outbreak = in_outbreak
	store.set_meta(&"store_id", l.store_id)
	parts = StreetKit.new(null, rng.seed & 0xffff)
	_materials()
	_shell()
	_exterior()
	_interior()
	if !l.in_building:
		StoreOutside.build(self)   # WP-221: sides, back and roof of a store that stands by itself
	shell.build_into(store, "Shell", true, 1)
	loose.collide = false
	loose.build_into(store, "Fixtures", false)
	var panels := lit.build_into(store, "CeilingPanels", false)
	_lit_surface(panels, br.ceiling_accent_material)
	var g := glow.build_into(store, "FridgeGlow", false)
	_lit_surface(g, g.mesh.surface_get_material(0) if g.mesh.get_surface_count() > 0 else null)
	if outbreak:
		_litter()
	_lights()
	if outbreak:
		store.set_power(false)
		store.set_door_open(l.stuck_door_open)
	else:
		store.set_door_open(0.0)
	StorePaths.add(store)      # behind the counter and through the staff door (WP-247)
	StorePower.attach(store)   # power, appliances and doors (WP-115)
	InteriorCull.apply(store)   # WP-190: fixtures and goods drawn within 80 m
	_draw_fittings()
	return store


## The fixtures and the goods, each one mesh: in full near the shop, simply from down the street (WP-204).
func _draw_fittings() -> void:
	var set_ := RoomSet.new()
	set_.name = "Stock"
	set_.rect = Rect2(-layout.width * 0.5, -layout.depth, layout.width, layout.depth)
	set_.to_y = layout.ceiling_height
	set_.near_by = 9.0
	set_.far_by = 70.0
	set_.set_meta(&"goods", goods.size())
	store.add_child(set_)
	var old := 0.22 if outbreak else 0.06
	var drawn := parts.build_rooms(set_, "Fixtures", old)
	set_.full.append(drawn[0])
	set_.simple.append(drawn[1])
	for far : bool in [false, true]:
		var g := StoreGoods.drawn(goods, far, old)
		set_.add_child(g)
		(set_.simple if far else set_.full).append(g)


## A fixture standing at [param at], its front turned by [param b].
func _part(what: String, at: Vector3, b := Basis.IDENTITY, own := Color(0, 0, 0, 0)) -> void:
	parts.part(what, Transform3D(b, at), own if own.a > 0.0 else brand.primary, -0.2)


## Something of the shop's goods, its foot at [param t]'s origin.
func _good(id: String, t: Transform3D) -> void:
	goods.append([id, t])


## One of them lying on the floor (or on its side) at [param p].
func _dropped(id: String, p: Vector3) -> void:
	var size := StoreGoods.size(id)
	var on_side := size.y > size.z * 1.3
	var b := Basis(Vector3.UP, dice.randf() * TAU)
	if on_side:
		_good(id, Transform3D(b * Basis(Vector3.RIGHT, -PI * 0.5 if dice.randf() < 0.7 else PI * 0.5), p + Vector3(0, size.z * 0.5 + 0.002, 0)))
	else:
		_good(id, Transform3D(b, p))


## Goods of [param list] along a shelf: [param from] its middle (on the board), [param along] and [param out] its directions, [param w] long,
## [param d] deep, [param high] free above it. A kind takes one to three places side by side, and stands two deep where it can.
func _row(list: Array[String], from: Vector3, b: Basis, w: float, d: float, high: float, share: float) -> void:
	var x := -w * 0.5 + 0.02
	while x < w * 0.5 - 0.05 and !list.is_empty():
		var id := list[dice.randi() % list.size()]
		var size := StoreGoods.size(id)
		if size.y > high or size.z > d:
			list = list.filter(func(q: String) -> bool: return q != id)
			continue
		var wide := maxf(float(StoreGoods.info()[id]["wide"]), size.x + 0.008)
		var faces := dice.randi_range(1, 3)
		for k in faces:
			if x + wide > w * 0.5:
				break
			var deep := mini(int(d / (size.z + 0.015)), 3)
			for q in deep:
				if dice.randf() > share * (1.0 if q == 0 else 0.75):
					continue
				var at := Vector3(x + wide * 0.5 + dice.randf_range(-0.006, 0.006), 0.001, d * 0.5 - size.z * 0.5 - 0.008 - q * (size.z + 0.015))
				_good(id, Transform3D(b * Basis(Vector3.UP, dice.randf_range(-0.07, 0.07) * (2.5 if outbreak else 1.0)), from + b * at))
			x += wide
		x += dice.randf_range(0.0, 0.03)


#region Materials
func _flat(c: Color, rough := 0.7, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


func _materials() -> void:
	for k in [shell, loose]:
		k.set_material("wall", StreetKit.wall_material("indoor_store"))
		k.set_material("floor", brand.floor_material)
		k.set_material("ceiling", StreetKit.room_tiles(Color(0.80, 0.80, 0.77), 0.6, Color(0.88, 0.88, 0.86), 0.2 if !outbreak else 0.5, 0.0))
		k.set_material("metal", _flat(Color(0.8, 0.81, 0.82), 0.45, 0.3))
		k.set_material("dark", _flat(Color(0.16, 0.17, 0.18), 0.6))
		k.set_material("label", brand.shelf_label_material)
		k.set_material("counter", _flat(brand.primary, 0.55))
		k.set_material("counter_top", _flat(brand.base.darkened(0.08), 0.35))
		k.set_material("fridge", _flat(brand.base.darkened(0.04), 0.4, 0.2))
		k.set_material("wood", _flat(Color(0.55, 0.42, 0.3), 0.75))
		k.set_material("pavement", _flat(Color(0.42, 0.42, 0.43), 0.95))
		k.set_material("cardboard", _flat(Color(0.62, 0.48, 0.32), 0.9))
		k.set_material("bin_a", _flat(Color(0.2, 0.45, 0.25), 0.6))
		k.set_material("bin_b", _flat(Color(0.25, 0.4, 0.65), 0.6))
		k.set_material("paint", _flat(Color(0.92, 0.92, 0.9), 0.8))
		k.set_material("lantern", _flat(Color(0.8, 0.1, 0.07), 0.6))
		k.set_material("salt", _flat(Color(0.62, 0.6, 0.55), 0.95))
		k.set_material("styro", _flat(Color(0.93, 0.94, 0.95), 0.9))
		k.set_material("plywood", _flat(Color(0.66, 0.52, 0.34), 0.85))
	_glass = _flat(Color(0.62, 0.76, 0.84, 0.18), 0.05, 0.3)
	_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shell.set_material("glass", _glass)
	loose.set_material("glass", _glass)
	lit.set_material("panel", brand.ceiling_accent_material)
	var inner := _flat(Color(0.95, 0.97, 1.0))
	inner.emission_enabled = true
	inner.emission = brand.light_color
	inner.emission_energy_multiplier = 0.7
	glow.set_material("inner", inner)


## Registers a mesh whose material changes with power (unpowered = darkened, no emission).
func _lit_surface(mi: MeshInstance3D, powered: Material) -> void:
	if mi == null or powered == null:
		return
	var off := powered.duplicate() as StandardMaterial3D
	if off:
		off.emission_enabled = false
		off.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		off.albedo_color = off.albedo_color.darkened(0.55)
	mi.material_override = powered
	store.lit_surfaces.append([mi, powered, off])


func _record(type: String, size: Vector3) -> void:
	store.modules.append({"type": type, "size": size})
#endregion


#region Shell and exterior
func _shell() -> void:
	var w := layout.width
	var d := layout.depth
	var h := layout.ceiling_height
	var top := h + 0.9
	var hw := w * 0.5
	# Floor and ceiling (inside the walls).
	# 16 mm above the ground it stands on: level with it, the street's paving flickered through the shop (Keelung, WP-198).
	shell.box("floor", Vector3(0, -0.034, -d * 0.5), Vector3(w - 0.02, 0.1, d - 0.02))   # its edges behind the walls' faces
	shell.box("ceiling", Vector3(0, h + 0.05, -d * 0.5), Vector3(w - 0.02, 0.1, d - 0.02))
	shell.box("wall", Vector3(0, top - 0.05, -d * 0.5), Vector3(w + 0.1, 0.1, d + 0.1))  # roof
	# Side and back walls.
	shell.box("wall", Vector3(-hw + WALL_T * 0.5, top * 0.5, -d * 0.5), Vector3(WALL_T, top, d))
	shell.box("wall", Vector3(hw - WALL_T * 0.5, top * 0.5, -d * 0.5), Vector3(WALL_T, top, d))
	shell.box("wall", Vector3(0, top * 0.5, -d + WALL_T * 0.5), Vector3(w, top, WALL_T))
	# Front: piers, sill, header; glass panes either side of the door opening.
	var dx := door_x
	var dw := layout.door_width
	var glass_top := 2.7
	shell.box("wall", Vector3(-hw + 0.25, top * 0.5, -0.1), Vector3(0.5, top, WALL_T))
	shell.box("wall", Vector3(hw - 0.25, top * 0.5, -0.1), Vector3(0.5, top, WALL_T))
	shell.box("wall", Vector3(0, (glass_top + top) * 0.5, -0.1), Vector3(w, top - glass_top, WALL_T))
	var segs := [[-hw + 0.5, dx - dw * 0.5], [dx + dw * 0.5, hw - 0.5]]
	for s in segs:
		var a : float = s[0]
		var b : float = s[1]
		if b - a < 0.3:  # too narrow for glass: solid wall
			if b - a > 0.0:
				shell.box("wall", Vector3((a + b) * 0.5, top * 0.5, -0.1), Vector3(b - a, top, WALL_T))
			continue
		shell.box("wall", Vector3((a + b) * 0.5, 0.2, -0.1), Vector3(b - a, 0.4, WALL_T))
		shell.box("glass", Vector3((a + b) * 0.5, (0.4 + glass_top) * 0.5, -0.1), Vector3(b - a, glass_top - 0.4, 0.03))
		shell.box("dark", Vector3((a + b) * 0.5, glass_top - 0.03, -0.1), Vector3(b - a, 0.06, 0.08))
		_record("window", Vector3(b - a, glass_top - 0.4, 0.03))
	# Door frame.
	for sx in [dx - dw * 0.5 - 0.036, dx + dw * 0.5 + 0.036]:   # proud of the sill's and the pane's ends
		shell.box("dark", Vector3(sx, glass_top * 0.5, -0.1), Vector3(0.08, glass_top, 0.14))
	_record("door", Vector3(dw, 2.4, 0.05))
	# Sliding door leaves: AnimatableBody3D so they move with collision.
	for i in 2:
		var leaf := StoreDoorLeaf.new()   # interactable when stuck (WP-115)
		leaf.name = "DoorLeaf%d" % i
		leaf.sync_to_physics = false
		leaf.collision_layer = CONTAINER_LAYER
		var lw := dw * 0.5
		leaf.position = Vector3(dx + (i - 0.5) * lw, 0, -0.06)
		var k := MeshKit.new()
		k.set_material("glass", _glass)
		k.set_material("dark", _flat(Color(0.16, 0.17, 0.18), 0.6))
		k.box("glass", Vector3(0, 1.2, 0), Vector3(lw - 0.04, 2.36, 0.025))
		k.box("dark", Vector3(0, 2.38, 0), Vector3(lw, 0.05, 0.05))
		k.box("dark", Vector3(0, 0.03, 0), Vector3(lw, 0.06, 0.05))
		k.box("dark", Vector3((0.5 - i) * (lw - 0.03), 1.2, 0), Vector3(0.05, 2.4, 0.05))
		var mi := MeshInstance3D.new()
		mi.mesh = k.commit()
		leaf.add_child(mi)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(lw, 2.4, 0.06)
		cs.shape = bs
		cs.position = Vector3(0, 1.2, 0)
		leaf.add_child(cs)
		leaf.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
		store.add_child(leaf)
		store.door_leaves.append(leaf)
		store._door_closed_x.append(leaf.position.x)
	# Back room partition with a staff doorway (1.2 m; WP-137: it was 0.9 m with the propped-open leaf
	# standing in the middle of it, so nobody could get through). The leaf lies open against the partition.
	var pz := -(d - layout.back_room_depth)
	var sdx := staff_door_x(hw)
	var sh := STAFF_DOOR_W * 0.5
	shell.box("wall", Vector3((-hw + sdx - sh) * 0.5, h * 0.5, pz), Vector3(sdx - sh + hw, h, 0.12))
	shell.box("wall", Vector3((sdx + sh + hw) * 0.5, h * 0.5, pz), Vector3(hw - sdx - sh, h, 0.12))
	shell.box("wall", Vector3(sdx, (2.1 + h) * 0.5, pz), Vector3(STAFF_DOOR_W, h - 2.1, 0.12))
	shell.box("dark", Vector3(sdx + sh + 0.36, 1.05, pz - 0.1), Vector3(0.68, 2.1, 0.05))  # staff door, open flat against the wall (it came out through the side wall)
	store.areas[&"back_room"] = Rect2(-hw + WALL_T, -d + WALL_T, w - 2 * WALL_T, layout.back_room_depth - WALL_T)


func _quad_node(n: String, size: Vector2, pos: Vector3, mat: Material, uv_x := 1.0, rot_x := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = n
	var q := QuadMesh.new()
	q.size = size
	m.mesh = q
	if uv_x != 1.0 and mat is StandardMaterial3D:
		mat = mat.duplicate()
		(mat as StandardMaterial3D).uv1_scale = Vector3(uv_x, 1, 1)
	m.material_override = mat
	m.position = pos
	m.rotation.x = rot_x
	store.add_child(m)
	return m


func _exterior() -> void:
	var w := layout.width
	var hw := w * 0.5
	var h := layout.ceiling_height
	var top := h + 0.9
	var fd := layout.front_depth
	if layout.with_apron:
		shell.box("pavement", Vector3(0, -0.05, fd * 0.5 + 1.0), Vector3(w + 2.0, 0.1, fd + 2.0))
	# Sign above the header; the band goes on the canopy fascia (stripes) or the header (awning).
	var sw := minf(w * 0.6, 5.2)
	var night := layout.variant == &"night_market"
	var station := layout.variant == &"station"
	var service := layout.variant == &"service_area"
	var sign_y := top - 0.55
	var sign_h := 0.95
	if night:   # under the arcade's ceiling (3.6 m): a slimmer box just above the header
		sign_y = h - 0.12
		sign_h = 0.5
	shell.box("wall", Vector3(0, sign_y, 0.12), Vector3(sw + 0.1, sign_h, 0.24))
	var face_h := minf(sw / 4.0, 0.85) if !night else sign_h - 0.08
	var face := _quad_node("SignFace", Vector2(sw if !night else face_h * 4.0, face_h), Vector3(0, sign_y, 0.26), brand.sign_material)   # 2 cm off the sign box (WP-140)
	_lit_surface(face, brand.sign_material)
	# Covered front: awning or a flat canopy with lit underside; under an arcade, neither.
	if night:
		_night_market_front(w, fd)
	elif station:   # WP-152 stage 1: flush with the station's wall, the band on the header
		_quad_node("Band", Vector2(w, 0.42), Vector3(0, 2.98, 0.02), brand.band_material, w / 4.0)
		_quad_node("BandLower", Vector2(w, 0.2), Vector3(0, 0.3, 0.02), brand.band_material, w / 4.0)
	elif brand.sign_style == StoreBrand.SignStyle.AWNING and brand.awning_material:
		# From the header (y 2.95) down to 2.15 m at the front edge.
		var drop := 0.8
		var length := sqrt(drop * drop + fd * fd)
		_quad_node("Awning", Vector2(w - 0.6, length), Vector3(0, 2.95 - drop * 0.5, 0.05 + fd * 0.5), brand.awning_material, (w - 0.6) / 2.0, -atan2(fd, drop))
		_quad_node("Band", Vector2(w, 0.45), Vector3(0, 2.98, 0.02), brand.band_material, w / 4.0)
	else:
		shell.box("wall", Vector3(0, 2.78, fd * 0.5), Vector3(w, 0.1, fd))
		shell.box("wall", Vector3(0, 2.78, fd - 0.05), Vector3(w, 0.42, 0.1))  # fascia
		_quad_node("Band", Vector2(w, 0.42), Vector3(0, 2.78, fd + 0.02), brand.band_material, w / 4.0)
		lit.box("panel", Vector3(0, 2.72, fd * 0.5), Vector3(w - 0.6, 0.02, fd - 0.4))
		_quad_node("BandLower", Vector2(w, 0.2), Vector3(0, 0.3, 0.02), brand.band_material, w / 4.0)
	# Hours sign and posters on the inside of the glass.
	_quad_node("HoursSign", Vector2(0.4, 0.4), Vector3(door_x + layout.door_width * 0.5 + 0.4, 1.6, -0.08), _tex(brand.hours_sign))
	var px := -hw + 0.9
	for i in mini(brand.posters.size(), 2):
		_quad_node("Poster%d" % i, Vector2(0.55, 0.82), Vector3(px + i * 0.7, 1.45, -0.125), _tex(brand.posters[i]))
	# Roof AC units, a wall unit on the side pier, bins, scooter bays.
	_part("ac_split", Vector3(-hw + 0.25, 2.2, 0.02))
	_record("ac_unit", Vector3(0.9, 0.7, 0.4))
	var bx := door_x - layout.door_width * 0.5 - 0.6
	_part("st_bins", Vector3(bx - 0.35, 0, 0.3))
	shell.solid_box("metal", Vector3(bx - 0.35, 0.5, 0.3), Vector3(1.2, 1.0, 0.42))
	for i in (0 if station or service else 4):   # scooter bays (not on a station's plaza or a service area's car park)
		shell.collide = false
		shell.box("paint", Vector3(-hw + 0.6 + i * 0.9, 0.003, fd + 1.0), Vector3(0.06, 0.005, 1.8))
		shell.collide = true
	# Sidewalk seating when the brand seats more people (none in a station's front).
	if brand.seating_density >= 0.5 and !station and !service:
		_table(Vector3(-hw + 1.2, 0, fd * 0.6), 2)
	store.areas[&"front"] = Rect2(-hw, 0, w, fd)
	if layout.variant == &"suburban":   # WP-124 stage 2: its forecourt, besides the usual front
		_suburban_front(w, fd)
	elif layout.variant == &"harbour":   # WP-124 stage 3
		_harbour_front(w, fd)
	elif station:   # WP-152 stage 1
		_station_front(w, fd)
	elif service:   # WP-152 stage 2
		_service_area_front(w, fd)


## The service-area front (WP-152 stage 2, D-220): three vending machines against the glass at the end away from
## the door (dark: the power is off), the toilet block built on to that side of the store (solid; two dark
## doors and its sign: StoreOutside), a picnic table on the door's side.
const RESTROOM := Vector2(4.0, 6.0)   # the toilet block's width (along the front) and depth
func _service_area_front(w: float, fd: float) -> void:
	var hw := w * 0.5
	var away := -1.0 if door_x >= 0.0 else 1.0
	for i in 3:
		var vx := away * (hw - 0.75 - i * 1.08)
		_part("vending", Vector3(vx, 0.0, 0.45), Basis.IDENTITY, [Color(0.16, 0.30, 0.58), Color(0.70, 0.10, 0.08), Color(0.12, 0.42, 0.26)][i])
		shell.solid_box("dark", Vector3(vx, 0.94, 0.45), Vector3(1.0, 1.88, 0.72))
	_record("vending_machines", Vector3(3.0, 1.8, 0.8))
	# The toilet block on the side away from the door, set back 0.5 m from the front.
	var bx := away * (hw + RESTROOM.x * 0.5)
	var bh := layout.ceiling_height + 0.5
	shell.box("wall", Vector3(bx, bh * 0.5, -0.5 - RESTROOM.y * 0.5), Vector3(RESTROOM.x, bh, RESTROOM.y))
	_record("restrooms", Vector3(RESTROOM.x, bh, RESTROOM.y))
	var wc := Label3D.new()
	wc.name = "RestroomSign"
	wc.text = "廁所 WC"
	wc.font = SIGN_FONT
	wc.font_size = 64
	wc.pixel_size = 0.005
	wc.modulate = Color(0.15, 0.35, 0.65)
	wc.position = Vector3(bx, 2.78, -0.43)
	store.add_child(wc)
	_table(Vector3(-away * (hw - 1.0), 0, fd * 0.6 + 0.4), 2)
	store.set_meta(&"service_area_front", true)


## The station front (WP-152 stage 1, D-218): a bank of coin lockers against the glass at the end away from the
## door, an umbrella stand by the door, the station's train-times screen (dark) on the pier with a printed notice
## taped beside it, and an exit sign over the front. Labels in the signage font.
const SIGN_FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
func _station_front(w: float, fd: float) -> void:
	var hw := w * 0.5
	var away := -1.0 if door_x >= 0.0 else 1.0
	# Coin lockers: 3 columns x 4 rows, 1.2 x 1.9 x 0.55 m, grey steel with dark seams and red key tags.
	var lx := away * (hw - 1.3)
	var lz := 0.33
	shell.box("metal", Vector3(lx, 0.95, lz), Vector3(1.2, 1.9, 0.55))
	shell.collide = false
	for c in 4:
		shell.box("dark", Vector3(lx - 0.6 + c * 0.4, 0.95, lz + 0.28), Vector3(0.015, 1.88, 0.01))
	for r in 5:
		shell.box("dark", Vector3(lx, 0.02 + r * 0.465, lz + 0.28), Vector3(1.18, 0.015, 0.01))
	for c in 3:
		for r in 4:
			if (c + r) % 3 != 1:   # some keys gone
				shell.box("lantern", Vector3(lx - 0.4 + c * 0.4 + 0.12, 0.25 + r * 0.465, lz + 0.29), Vector3(0.03, 0.05, 0.01))
	shell.collide = true
	_record("coin_lockers", Vector3(1.2, 1.9, 0.55))
	# The umbrella stand by the door: a steel drum and a few furled umbrellas leaning in it.
	var ux := door_x - away * (layout.door_width * 0.5 + 0.45)
	shell.cylinder("metal", Vector3(ux, 0, 0.35), 0.2, 0.2, 0.55, 10)
	shell.collide = false
	for i in 5:
		var a := TAU * i / 5.0
		var top := Vector3(ux + cos(a) * 0.12, 0.95, 0.35 + sin(a) * 0.12)
		shell.box(["lantern", "dark", "metal", "dark", "lantern"][i], Vector3(ux + cos(a) * 0.06, 0.5, 0.35 + sin(a) * 0.06), Vector3(0.05, 0.9, 0.05),
			Basis(Vector3(-sin(a), 0, cos(a)).normalized(), 0.12))
		shell.box("dark", top, Vector3(0.03, 0.1, 0.03))
	shell.collide = true
	_record("umbrella_stand", Vector3(0.4, 0.95, 0.4))
	# The train-times screen on the door-side pier, dark (the power is off), and the notice taped beside it.
	var sx := hw - 0.25 if away < 0.0 else -hw + 0.25
	shell.box("dark", Vector3(sx, 2.05, 0.06), Vector3(0.44, 0.7, 0.06))
	var times := Label3D.new()
	times.name = "TrainTimes"
	times.text = "列車時刻\nTRAINS"
	times.font = SIGN_FONT
	times.font_size = 40
	times.pixel_size = 0.0035
	times.modulate = Color(0.95, 0.6, 0.15, 0.5)
	times.position = Vector3(sx, 2.25, 0.095)
	store.add_child(times)
	_quad_node("NoticePaper", Vector2(0.3, 0.42), Vector3(sx, 1.4, 0.025), _flat(Color(0.94, 0.93, 0.88), 0.9))
	var notice := Label3D.new()
	notice.name = "Notice"
	notice.text = "捷運停駛\nMRT SERVICE\nSUSPENDED"
	notice.font = SIGN_FONT
	notice.font_size = 32
	notice.pixel_size = 0.0028
	notice.modulate = Color(0.1, 0.1, 0.1)
	notice.position = Vector3(sx, 1.42, 0.03)
	store.add_child(notice)
	# The exit sign beside the brand's sign on the door's side (the sign box spans the middle of the front):
	# a blue panel, white type, the line's red stripe.
	var sign_half := minf(w * 0.6, 5.2) * 0.5
	var ex := Vector3(-away * minf(sign_half + 0.95, hw - 0.85), layout.ceiling_height + 0.55, 0.06)
	shell.box("bin_b", ex, Vector3(1.6, 0.36, 0.06))
	shell.box("lantern", ex + Vector3(-0.68, 0, 0.035), Vector3(0.12, 0.3, 0.01))
	var exit_sign := Label3D.new()
	exit_sign.name = "ExitSign"
	exit_sign.text = "出口 EXIT  →"
	exit_sign.font = SIGN_FONT
	exit_sign.font_size = 48
	exit_sign.pixel_size = 0.0035
	exit_sign.position = ex + Vector3(0.08, 0, 0.04)
	store.add_child(exit_sign)
	store.set_meta(&"station_front", true)


## The harbour front (WP-124 stage 3, D-209): a corrugated roller shutter half down over the whole front (its
## box under the sign; the doorway kept clear above head height), plywood typhoon boards over the glass on the
## side away from the door, a salt-stained band along the foot of the front, polystyrene fish boxes stacked at
## one end and a chest freezer by the door with its ICE sign.
func _harbour_front(w: float, fd: float) -> void:
	var hw := w * 0.5
	shell.box("metal", Vector3(0, 2.62, 0.18), Vector3(w - 0.2, 0.3, 0.32))           # the shutter's box
	shell.collide = false
	shell.box("metal", Vector3(0, 2.42, 0.08), Vector3(w - 0.4, 0.12, 0.04))          # its slats, down to 2.36 m
	shell.box("salt", Vector3(0, 0.25, 0.015), Vector3(w, 0.5, 0.02))
	shell.collide = true
	# Typhoon boards on the side of the front away from the door.
	var away := -1.0 if door_x >= 0.0 else 1.0
	var bx0 := -hw + 0.3 if away < 0.0 else door_x + layout.door_width * 0.5 + 0.3
	var bx1 := door_x - layout.door_width * 0.5 - 0.3 if away < 0.0 else hw - 0.3
	if bx1 - bx0 > 1.0:
		shell.box("plywood", Vector3((bx0 + bx1) * 0.5, 1.45, 0.05), Vector3(bx1 - bx0, 1.9, 0.04))
	# Fish boxes stacked at the boarded end, a freezer by the door.
	var sx := away * (hw - 0.6)
	for i in 5:
		shell.box("styro", Vector3(sx + (i % 2) * -away * 0.62, 0.17 + (i / 2) * 0.34, fd * 0.45 + (i % 3) * 0.05), Vector3(0.58, 0.32, 0.42))
	var fx := door_x - away * (layout.door_width * 0.5 + 0.75)
	shell.box("metal", Vector3(fx, 0.42, fd * 0.35), Vector3(1.2, 0.84, 0.66))
	_record("ice_freezer", Vector3(1.2, 0.84, 0.66))
	var ice := Label3D.new()
	ice.name = "IceSign"
	ice.text = "冰 ICE"
	ice.font = preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
	ice.font_size = 64
	ice.pixel_size = 0.004
	ice.modulate = Color(0.25, 0.55, 0.9)
	ice.position = Vector3(fx, 0.62, fd * 0.35 + 0.34)
	store.add_child(ice)
	store.set_meta(&"harbour_front", true)


## The suburban forecourt (WP-124 stage 2, D-208): parking bays (painted lines and wheel stops) across the
## front, a little above a car park's own surface; bollards along the glass (not in the doorway); a pylon sign at
## the forecourt's corner with the brand's sign on both faces, lit.
const BAY_W := 2.6
const BAY_D := 5.0
func _suburban_front(w: float, fd: float) -> void:
	var hw := w * 0.5
	var n := int((w + 2.0) / BAY_W)
	var x0 := -n * BAY_W * 0.5
	var z0 := fd + 1.4
	shell.collide = false
	for i in n + 1:
		shell.box("paint", Vector3(x0 + i * BAY_W, 0.018, z0 + BAY_D * 0.5), Vector3(0.1, 0.006, BAY_D))
	shell.box("paint", Vector3(0, 0.018, z0), Vector3(n * BAY_W, 0.006, 0.1))
	for i in n:
		shell.box("metal", Vector3(x0 + (i + 0.5) * BAY_W, 0.06, z0 + 0.6), Vector3(1.6, 0.12, 0.18))   # wheel stops
	shell.collide = true
	store.areas[&"parking"] = Rect2(x0, z0, n * BAY_W, BAY_D)
	# Bollards a little out from the glass, clear of the door.
	var x := -hw + 0.5
	while x < hw - 0.3:
		if absf(x - door_x) > layout.door_width * 0.5 + 0.4:
			shell.cylinder("metal", Vector3(x, 0, fd + 0.35), 0.1, 0.1, 0.95, 8)
		x += 1.5
	# The pylon: a post and a sign box 4.6 m up, at the forecourt's corner.
	var px := hw + 1.4
	var pz := z0 - 0.4
	shell.box("wall", Vector3(px, 2.4, pz), Vector3(0.3, 4.8, 0.3))
	shell.box("wall", Vector3(px, 5.4, pz), Vector3(0.3, 1.3, 2.5))
	var k := 0
	for side in [-1.0, 1.0]:
		k += 1
		var q := _quad_node("Pylon%d" % k, Vector2(2.3, 0.575), Vector3(px + side * 0.17, 5.4, pz), brand.sign_material)
		q.rotation.y = side * PI * 0.5
		_lit_surface(q, brand.sign_material)
	store.set_meta(&"suburban_front", true)


## The night-market front (WP-124 stage 1, D-207): the brand band on the header, two lit blade signs standing
## out into the arcade at either end of the front, banners across the glass, and a row of red lanterns.
func _night_market_front(w: float, fd: float) -> void:
	var hw := w * 0.5
	_quad_node("Band", Vector2(w, 0.42), Vector3(0, 2.98, 0.02), brand.band_material, w / 4.0)
	_quad_node("BandLower", Vector2(w, 0.2), Vector3(0, 0.3, 0.02), brand.band_material, w / 4.0)
	# Blade signs: 0.3 m thick boxes out from the front at its ends, the brand's sign on both faces.
	var bi := 0
	for sx in [-hw + 0.35, hw - 0.35]:
		shell.box("wall", Vector3(sx, 2.15, 0.55), Vector3(0.24, 1.9, 0.9))
		for side in [-1.0, 1.0]:
			bi += 1
			# The brand's sign turned on its side (it reads upwards, as blade signs do), not squeezed.
			var q := _quad_node("Blade%d" % bi, Vector2(1.8, 0.45), Vector3(sx + side * 0.13, 2.15, 0.55), brand.sign_material)
			q.rotation = Vector3(0, side * PI * 0.5, PI * 0.5)
			_lit_surface(q, brand.sign_material)
	# Banners on the glass either side of the door (the brand's posters, enlarged).
	var left := door_x - layout.door_width * 0.5
	var right := door_x + layout.door_width * 0.5
	var spots : Array[float] = []
	if left - (-hw) > 1.4:
		spots.append((-hw + 0.5 + left) * 0.5)
	if hw - right > 1.4:
		spots.append((hw - 0.5 + right) * 0.5)
	for i in mini(spots.size(), brand.posters.size()):
		_quad_node("Banner%d" % i, Vector2(0.9, 1.3), Vector3(spots[i], 1.55, 0.03), _tex(brand.posters[i]))
	# Red lanterns along the header.
	var n := int(w / 1.2)
	for i in n:
		var lx := -hw + 0.6 + i * (w - 1.2) / maxf(n - 1, 1)
		shell.collide = false
		shell.cylinder("lantern", Vector3(lx, 3.05, fd * 0.55), 0.17, 0.17, 0.32, 8)
		shell.collide = true
	store.set_meta(&"night_market_front", true)


func _tex(t: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = t
	m.roughness = 0.6
	return m
#endregion


#region Interior
func _interior() -> void:
	var w := layout.width
	var d := layout.depth
	var hw := w * 0.5
	var sales := d - layout.back_room_depth
	var counter_zone := 0.45 + STAFF_GAP + COUNTER.z  # bench + staff gap + counter
	store.areas[&"sales_floor"] = Rect2(-hw + WALL_T, -sales, w - 2 * WALL_T, sales - WALL_T)

	# Counter along the +x wall (rotated: its length runs along z), bench behind with appliances.
	var cz0 := -1.9
	var cx := hw - WALL_T - 0.45 - STAFF_GAP - COUNTER.z * 0.5
	var cc := Vector3(cx, 0, cz0 - COUNTER.x * 0.5)
	var west := Basis(Vector3.UP, -PI * 0.5)   # looking to -x, at the customers
	_part("st_counter", cc, west)
	_record("counter", COUNTER)
	_container(&"counter", 0, cc + Vector3(0, 0.5, 0), Vector3(COUNTER.z, 1.0, COUNTER.x), "Counter", 6)
	var bench_x := hw - WALL_T - 0.225
	shell.box("counter_top", Vector3(bench_x, 0.45, cz0 - 1.6), Vector3(0.45, 0.9, 1.6))
	_appliance("Coffee Machine", &"coffee", Vector3(bench_x, 0.9, cz0 - 1.0), Vector3(0.4, 0.55, 0.4))
	_appliance("Microwave", &"microwave", Vector3(bench_x, 0.9, cz0 - 1.6), Vector3(0.4, 0.62, 0.5))
	_part("st_steamer", Vector3(bench_x, 0.9, cz0 - 2.14), west)
	# By the door: baskets at the counter's end, a rack of magazines against the wall.
	_part("st_baskets", Vector3(cx, 0, cz0 + 0.32), west)
	if door_x + layout.door_width * 0.5 + 0.55 < hw:
		var mr := Vector3(hw - WALL_T - 0.18, 0, -1.12)
		_part("st_magazines", mr, west)
		shell.solid_box("metal", mr + Vector3(0, 0.75, 0), Vector3(0.34, 1.5, 0.9))
		for k in 3:
			_row(StoreGoods.of("magazines", String(brand.id)), mr + west * Vector3(0, [0.19, 0.61, 1.03][k], [0.075, 0.0, -0.07][k]), west * Basis(Vector3.RIGHT, -0.2), 0.84, 0.05, 0.3, stock)
	# Parcel shelf behind the counter, by the wall.
	var ps := Vector3(bench_x - 0.03, 0, cz0 - 2.2 - SHELF.x * 0.5)
	_shelf_unit(ps, Vector3(0, -PI * 0.5, 0), false)
	_part("st_parcels", ps, west)
	_container(&"parcel_shelf", 0, ps + Vector3(0, 0.9, 0), Vector3(SHELF.z, SHELF.y, SHELF.x), "Parcel Shelf", 6)
	store.areas[&"counter"] = Rect2(hw - WALL_T - counter_zone, cz0 - COUNTER.x - 0.2, counter_zone, COUNTER.x + 0.4)
	store.areas[&"parcel_shelf"] = Rect2(ps.x - 0.3, ps.z - 0.6, 0.6, 1.2)

	# Kiosk and ATM further back on the +x wall.
	_appliance("Kiosk", &"kiosk", Vector3(hw - WALL_T - 0.3, 0, -sales + 2.6), Vector3(0.5, 1.6, 0.6), true)
	_appliance("ATM", &"atm", Vector3(hw - WALL_T - 0.35, 0, -sales + 1.7), Vector3(0.6, 1.7, 0.7), true)
	# WP-117: the parcel locker in the corner beside the staff door, its doors to the sales floor.
	ParcelLocker.make(store, layout.store_id, Vector3(hw - WALL_T - 0.25, 0, -sales + 0.75), Vector3(-1, 0, 0), store)

	# Drinks fridges along the partition (sales side), leaving the staff door free.
	var fx0 := -hw + WALL_T + 0.05
	var fx1 := staff_door_x(hw) - STAFF_DOOR_W * 0.5 - 0.1
	var n_f := int(floor((fx1 - fx0) / FRIDGE.x))
	for i in n_f:
		var c := Vector3(fx0 + FRIDGE.x * (i + 0.5), 0, -sales + 0.06 + FRIDGE.z * 0.5)
		_fridge(c, 0.0, true)
		_container(&"drinks", i, c + Vector3(0, FRIDGE.y * 0.5, 0), FRIDGE, "Drinks Fridge", 6)
	store.areas[&"drinks"] = Rect2(fx0, -sales, n_f * FRIDGE.x, FRIDGE.z + 0.6)

	# Fresh: open chillers along the -x wall; the last module is a dessert/frozen fridge with a door.
	var z0 := -1.9
	var z1 := -sales + FRIDGE.z + 1.3
	var n_c := int(floor((z0 - z1) / CHILLER.x))
	for i in n_c:
		var c := Vector3(-hw + WALL_T + CHILLER.z * 0.5, 0, z0 - CHILLER.x * (i + 0.5))
		var last := i == n_c - 1
		_fridge(c, PI * 0.5, last, CHILLER if !last else Vector3(CHILLER.x, FRIDGE.y, CHILLER.z), "fresh")
		_container(&"fresh", i, c + Vector3(0, 0.9, 0), Vector3(CHILLER.z, 1.8, CHILLER.x), "Dessert Fridge" if last else "Chiller", 6)
	store.areas[&"fresh"] = Rect2(-hw + WALL_T, z0 - n_c * CHILLER.x, CHILLER.z + 0.6, n_c * CHILLER.x)

	# Seating (decided here: tables need the front aisle deepened, WP-137).
	var bar0 := -hw + 0.6
	var bar1 := door_x - layout.door_width * 0.5 - 0.4
	var tables := (brand.seating_density >= 0.5 or layout.seating_corner) and bar1 - bar0 > 2.4
	# Gondola rows (double-sided shelves) in the middle, rows along z.
	var aisle := lerpf(1.45, 1.2, brand.shelf_density)   # WP-137: at least 1.2 m (was 1.1)
	var gx0 := -hw + WALL_T + CHILLER.z + aisle
	var gx1 := hw - WALL_T - counter_zone - aisle
	var gz0 := -2.3 - (SEATING_DEPTH if tables else 0.0)
	var gz1 := -sales + FRIDGE.z + aisle
	var pitch := SHELF.z * 2.0 + aisle
	var rows := maxi(1, int(floor((gx1 - gx0 + aisle) / pitch)))
	var mods := maxi(1, int(floor((gz0 - gz1) / SHELF.x)))
	var used := rows * pitch - aisle
	# Where the way past the counter is no wider than an aisle, the row beside it has shelves on one side only: with 1.25 m left, whether the
	# infected found a way to the back depended on how the navigation's cells happened to lie (0250).
	var tight := rows >= 2 and aisle + ((gx1 - gx0) - used) * 0.5 < 1.6
	if tight:
		used -= SHELF.z
	var start := gx0 + (0.0 if tight else ((gx1 - gx0) - used) * 0.5) + SHELF.z
	if outbreak:
		var total := rows * mods * 2
		var tries := 0
		while _fallen.size() < mini(layout.fallen_shelves, total) and tries < 50:
			_fallen[rng.randi() % total] = true
			tries += 1
	for r in rows:
		var rx := start + r * pitch
		for m in mods:
			var z := gz0 - SHELF.x * (m + 0.5)
			for side in 2:
				var tilt := deg_to_rad(32.0) if _fallen.has(_module_index) else 0.0
				_module_index += 1
				if tight and r == rows - 1 and side == 1:
					continue
				if side == 0:
					_shelf_unit(Vector3(rx - SHELF.z * 0.5, 0, z), Vector3(0, -PI * 0.5, 0), true, tilt)
				else:
					_shelf_unit(Vector3(rx + SHELF.z * 0.5, 0, z), Vector3(0, PI * 0.5, 0), true, tilt)
		_container(&"snacks_household", r, Vector3(rx - (SHELF.z * 0.5 if tight and r == rows - 1 else 0.0), 0.9, (gz0 + gz0 - mods * SHELF.x) * 0.5),
			Vector3(SHELF.z * (1.0 if tight and r == rows - 1 else 2.0), SHELF.y, mods * SHELF.x), "Shelves", 8)
	if tight and !brand.posters.is_empty():   # its plain back, to who queues: the brand's posters
		var bx := start + (rows - 1) * pitch + 0.012
		for i in mini(brand.posters.size(), mods):
			var node := _quad_node("ShelfPoster%d" % i, Vector2(0.62, 0.92), Vector3(bx, 1.02, gz0 - SHELF.x * (i + 0.5)), _tex(brand.posters[i]))
			node.rotation.y = PI * 0.5
	store.areas[&"snacks_household"] = Rect2(start - SHELF.z, gz0 - mods * SHELF.x, used, mods * SHELF.x)

	# Seating: window bar on the -x side of the door, tables when the brand seats more people.
	if bar1 - bar0 > 1.0:
		shell.solid_box("wood", Vector3((bar0 + bar1) * 0.5, 0.79, -0.42), Vector3(bar1 - bar0, 0.52, 0.42))
		var tops := maxi(roundi(bar1 - bar0), 1)
		for i in tops:
			_part("st_bar", Vector3(bar0 + (bar1 - bar0) * (i + 0.5) / tops, 0, -0.42), Basis.from_scale(Vector3((bar1 - bar0) / tops, 1, 1)) * Basis(Vector3.UP, PI))
		var n_st := int(floor((bar1 - bar0) / 0.65))
		for i in n_st:
			_stool(Vector3(bar0 + 0.33 + i * 0.65, 0, -0.8), 0.75)   # tucked under the bar (WP-137)
	store.areas[&"seating"] = Rect2(bar0, -1.3, maxf(bar1 - bar0, 0.0), 1.3)
	if tables:
		_table(Vector3(bar0 + 1.0, 0, -1.65), 2)
		if layout.seating_corner:   # downtown (WP-114): a second table for office workers
			_table(Vector3(bar0 + 2.4, 0, -1.65), 2)

	# Back room: two racks with stock boxes (lootable), boxes on the floor.
	var bz := -d + WALL_T + 0.3
	for i in 2:
		var rc := Vector3(-hw + 1.2 + i * 1.6, 0, bz)
		_part("st_rack", rc)
		_record("rack", Vector3(1.2, 2.0, 0.5))
		_container(&"back_room", i, rc + Vector3(0, 1.0, 0), Vector3(1.2, 2.0, 0.5), "Stock Rack", 8)
	_part("crates", Vector3(hw - 1.4, 0, -d + 1.55), Basis(Vector3.UP, 0.12))
	shell.solid_box("cardboard", Vector3(hw - 1.4, 0.42, -d + 1.55), Vector3(1.2, 0.84, 0.45), Basis(Vector3.UP, 0.12))
	# Along the partition, as the staff left it: their lockers, the notices, the bins; cartons, the sink by the wall.
	var front := -(d - layout.back_room_depth) - 0.06
	var turned := Basis(Vector3.UP, PI)
	for i in 3:
		_part("s_locker", Vector3(-hw + 0.52 + i * 0.52, 0, front - 0.29), turned)
	shell.solid_box("dark", Vector3(-hw + 1.04, 0.94, front - 0.28), Vector3(1.56, 1.88, 0.5))
	_part("noticeboard", Vector3(-hw + 2.95, 1.55, front - 0.012), turned, Color.WHITE)
	_part("calendar", Vector3(-hw + 4.15, 1.62, front - 0.012), turned, Color.WHITE)
	_part("st_bins", Vector3(-hw + 3.0, 0, front - 0.24), turned)
	shell.solid_box("dark", Vector3(-hw + 3.0, 0.5, front - 0.22), Vector3(1.2, 1.0, 0.4))
	if hw >= 4.5:   # the wall behind them is the staff door's own (the prologue's way out)
		_part("boxes_home", Vector3(-hw + 4.95, 0, front - 0.34), turned, Color.WHITE)
		shell.solid_box("cardboard", Vector3(-hw + 4.95, 0.32, front - 0.32), Vector3(2.0, 0.62, 0.48))


## What stands on a metre of gondola: food on most, household things on the last of every row.
func _kinds(index: int) -> String:
	return "household" if index % 7 >= 5 else "snacks"


## A single-sided shelf module facing local +Z after [param rot] (fronts face the aisle).
## [param tilt] > 0: knocked over, leaning into the aisle about its front bottom edge (outbreak).
func _shelf_unit(c: Vector3, rot: Vector3, stocked: bool, tilt := 0.0) -> void:
	var basis := Basis.from_euler(rot)
	var fwd := basis * Vector3(0, 0, 1)     # front direction
	var along := basis * Vector3(1, 0, 0)
	if tilt != 0.0:
		_fallen_shelf(c, basis, fwd, along, tilt)
		return
	_part("st_shelf", c, basis)
	if stocked:
		var list := StoreGoods.of(_kinds(_module_index), String(brand.id))
		for y : float in SHELF_LEVELS:
			if y == SHELF_LEVELS[0] and layout.bare_shelf >= 0 and _module_index - 1 == layout.bare_shelf:
				store.set_meta(&"bare_shelf", Transform3D(basis, c + Vector3(0, y + 0.011, 0)))
				continue
			_row(list, c + Vector3(0, y + 0.011, 0) + fwd * 0.005, basis, SHELF.x * 0.96, 0.34, 0.36, stock)
	_record("shelf", SHELF)


func _fallen_shelf(c: Vector3, basis: Basis, fwd: Vector3, along: Vector3, tilt: float) -> void:
	var pivot := c + fwd * (SHELF.z * 0.5)
	var rot := Basis(along, tilt)  # top falls forward, into the aisle
	var tb := rot * basis
	_part("st_shelf", pivot + rot * (c - pivot), tb)
	# Spilled stock on the floor in front of it.
	var list := StoreGoods.of(_kinds(_module_index), String(brand.id))
	for i in 14:
		_dropped(list[dice.randi() % list.size()], pivot + fwd * dice.randf_range(0.1, 1.0) + along * dice.randf_range(-0.55, 0.55))
	# Collision for the leaning unit (the standing rows use their container box).
	var body := StaticBody3D.new()
	body.name = "FallenShelf%d" % _record_count("fallen_shelf")
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(SHELF.x, SHELF.y, SHELF.z)
	cs.shape = bs
	body.add_child(cs)
	body.transform = Transform3D(tb, pivot + rot * (c + Vector3(0, SHELF.y * 0.5, 0) - pivot))
	store.add_child(body)
	_record("fallen_shelf", SHELF)


func _record_count(type: String) -> int:
	return store.modules.filter(func(m): return m.type == type).size()


## Litter: products dropped across the sales floor (outbreak).
func _litter() -> void:
	var a : Rect2 = store.areas[&"sales_floor"]
	var all := StoreGoods.of("snacks", String(brand.id)) + StoreGoods.of("drinks", String(brand.id))
	for k in 4:
		_part(["litter_paper", "litter_box"][k % 2], Vector3(dice.randf_range(a.position.x + 1.2, a.end.x - 1.8), 0.012, dice.randf_range(a.position.y + 1.4, a.end.y - 1.0)), Basis(Vector3.UP, dice.randf() * TAU), Color.WHITE)
	for i in layout.litter:
		var p := Vector3(dice.randf_range(a.position.x + 0.3, a.end.x - 0.3), 0.012, dice.randf_range(a.position.y + 0.3, a.end.y - 0.3))
		_dropped(all[dice.randi() % all.size()], p)


## Fridge or chiller module (front faces local +Z before rotation [param rot_y]). [param door]: a cooler behind glass (drinks, or
## [param what]); otherwise an open one with lunch boxes below, rice balls and sandwiches, puddings on top.
func _fridge(c: Vector3, rot_y: float, door: bool, size := FRIDGE, what := "drinks") -> void:
	var b := Basis(Vector3.UP, rot_y)
	var brand_id := String(brand.id)
	_part("st_cooler" if door else "st_chiller", c, b)
	if door:
		glow.box("inner", c + b * Vector3(0, 1.0, -0.335), Vector3(1.12, 1.62, 0.01), b)
		loose.box("glass", c + b * Vector3(0, 1.0, 0.352), Vector3(1.1, 1.56, 0.012), b)
		var list := StoreGoods.of(what, brand_id)
		for k in 4:
			_row(list, c + b * Vector3(0, [0.158, 0.641, 1.041, 1.441][k], -0.03), b, 1.10, 0.52, 0.36, stock)
	else:
		glow.box("inner", c + b * Vector3(0, 0.94, -0.315), Vector3(1.12, 1.0, 0.01), b)
		var fresh := StoreGoods.of("fresh", brand_id)
		var tilted := b * Basis(Vector3.RIGHT, 0.07)
		var pick := func(names: Array) -> Array[String]:
			var some : Array[String] = []
			some.assign(fresh.filter(func(q: String) -> bool: return names.any(func(p: String) -> bool: return q.begins_with(p))))
			return some
		_row(pick.call(["bento", "cold"]), c + b * Vector3(0, 0.431, 0.02), tilted, 1.12, 0.56, 0.34, stock)
		_row(pick.call(["onigiri", "sandwich"]), c + b * Vector3(0, 0.811, -0.10), tilted, 1.12, 0.38, 0.28, stock)
		_row(pick.call(["pudding", "salad", "mango", "milk"]), c + b * Vector3(0, 1.131, -0.15), tilted, 1.12, 0.29, 0.26, stock)
	_record("fridge" if door else "chiller", size)


func _table(c: Vector3, stools: int) -> void:
	_part("st_table", c)
	shell.solid_box("wood", c + Vector3(0, TABLE.y * 0.5, 0), Vector3(0.7, TABLE.y, 0.7))
	for i in stools:
		shell.solid_box("metal", c + Vector3((i - (stools - 1) * 0.5) * 1.3, 0.22, 0), Vector3(0.4, 0.44, 0.4))
	_record("table", TABLE)


func _stool(c: Vector3, h: float) -> void:
	_part("st_stool", c)
	shell.solid_box("metal", c + Vector3(0, h * 0.5, 0), Vector3(0.26, h, 0.26))


#endregion


#region Containers, appliances, lights
func _container(area: StringName, index: int, center: Vector3, size: Vector3, label: String, slots: int) -> void:
	var table : LootTable = layout.loot_tables.get(area)
	if table == null:
		return
	var c := StaticBody3D.new()
	c.set_script(load("res://game/systems/loot/loot_container.gd"))
	c.name = "Loot_%s_%d" % [area, index]
	c.collision_layer = CONTAINER_LAYER
	c.container_id = "%s/%s/%d" % [layout.store_id, area, index]
	c.loot_table = table
	c.inventory_name = label
	c.slots = slots
	c.search_time = 2.0 if area != &"back_room" else 3.0
	c.roll_scale = float(brand.area_loot_weights.get(area, 1.0))
	c.tag_weights = brand.food_focus
	c.set_meta(&"store_area", area)
	if outbreak and rng.randf() < layout.looted_share:
		c.searched = true  # already looted: opens empty
		c.set_meta(&"looted", true)
	c.position = center
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	c.add_child(cs)
	c.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	c.add_child(ap)
	store.add_child(c)


func _appliance(label: String, kind: StringName, pos: Vector3, size: Vector3, on_floor := false) -> void:
	var a := StoreAppliance.new()
	a.name = label.replace(" ", "")
	a.appliance_name = label
	a.kind = kind
	a.store = store
	a.collision_layer = CONTAINER_LAYER
	a.position = pos + Vector3(0, size.y * 0.5, 0)
	var look := StreetKit.single({&"coffee": "st_coffee", &"microwave": "st_microwaves", &"kiosk": "st_kiosk", &"atm": "st_atm"}[kind], brand.primary, -0.2)
	look.name = "Look"
	look.position.y = -size.y * 0.5
	look.rotation.y = -PI * 0.5   # to the shop
	a.add_child(look)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	a.add_child(cs)
	a.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	store.add_child(a)
	_record(String(kind), size)


func _lights() -> void:
	var w := layout.width
	var d := layout.depth
	var h := layout.ceiling_height
	var sales := d - layout.back_room_depth
	var nx := 2 if w >= 8.0 else 1
	var nz := clampi(int(round(sales / 4.0)), 1, 3)
	for ix in nx:
		for iz in nz:
			var x := -w * 0.5 + w * (ix + 0.5) / nx
			var z := -sales * (iz + 0.5) / nz
			lit.box("panel", Vector3(x, h - 0.02, z), Vector3(1.2, 0.03, 0.6))
			var l := OmniLight3D.new()
			l.name = "Light_%d_%d" % [ix, iz]
			l.light_color = brand.light_color
			l.light_energy = brand.light_energy * 1.15
			l.omni_range = 6.5
			l.position = Vector3(x, h - 0.3, z)
			store.add_child(l)
			store.lights.append(l)
	var back := OmniLight3D.new()
	back.name = "BackRoomLight"
	back.light_color = Color(1.0, 0.97, 0.9)
	back.light_energy = 0.8
	back.omni_range = 4.5
	back.position = Vector3(0, h - 0.3, -d + layout.back_room_depth * 0.5)
	store.add_child(back)
	store.lights.append(back)
	var sign_l := OmniLight3D.new()
	sign_l.name = "SignLight"
	sign_l.light_color = brand.primary.lerp(Color.WHITE, 0.5)
	sign_l.light_energy = brand.sign_light_energy
	sign_l.omni_range = 6.0
	sign_l.position = Vector3(0, 2.4, layout.front_depth + 0.6)
	store.add_child(sign_l)
	store.lights.append(sign_l)
	var em := OmniLight3D.new()
	em.name = "EmergencyLight"
	em.light_color = Color(1.0, 0.82, 0.55)
	em.light_energy = 0.35
	em.omni_range = 7.0
	em.position = Vector3(door_x, 2.5, -0.6)
	em.visible = false
	store.add_child(em)
	store.emergency_lights.append(em)
	lit.box("panel", Vector3(door_x, 2.62, -0.25), Vector3(0.3, 0.06, 0.1))  # exit sign housing
#endregion
