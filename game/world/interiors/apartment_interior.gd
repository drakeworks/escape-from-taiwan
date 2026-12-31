class_name ApartmentInterior
extends Node3D
## Walk-up apartment interior (WP-034a, D-037): the west stairwell section of the Xinyi South apartment
## block (x -107.75..-76, z 155.25..167; 5 storeys of 3 m). Built by XinyiSouth under its navigation
## region so every floor is baked.
## - 1F: lobby with mailboxes behind the street gate (metal gate, unlocked), scooter store to the west.
## - 2F-5F: two flats per floor off the stair landing (W and E); some front doors locked, their keys in
##   containers nearby. Each flat: hall, kitchen, bathroom, storage, living room, two bedrooms, laundry
##   balcony on the street side; furniture and five loot containers.
## - Stair continues to a rooftop bulkhead with a door onto the roof.
## The rest of the block (behind z 167 and east of x -76, the east stairwell) is sealed.

const GROUND := XinyiSouthBuilder.GROUND
const SH := 3.0
const STOREYS := 5
const ROOF := GROUND + STOREYS * SH + 0.3       # roof surface (the shell's slab is 0.3 thick)
const X_IN := -107.75                           # inner face of the west facade
const Z_IN := 155.25                            # inner face of the north facade
const X_END := -76.0                            # partition to the sealed east half
const Z_END := 167.0                            # partition to the sealed rear flats
const CX0 := -91.6                              # stair core (inside faces); 1.5 m flights + 0.2 spine
const CX1 := -88.4
const LZ := 157.05                              # landing depth line (1.8 m landings: the navmesh needs them)
const FZ := 159.45                              # top of flight A / mid landing start
const CZ1 := 161.25                             # core south wall
const SLAB := 0.25
const LOCKED := {"3W": "key_apt_3w", "4E": "key_apt_4e", "5W": "key_apt_5w"}
## Where each key is: container id -> key item.
const KEY_SPOTS := {"apartment/2E/bedside": "key_apt_3w", "apartment/1F/bag_0": "key_apt_4e", "apartment/4W/bathroom": "key_apt_5w"}

var shell := MeshKit.new()       # walls, slabs, landings (collision)
var furn := MeshKit.new()        # furniture (collision)
var deco := MeshKit.new()        # steps, window glass, laundry, small things (no collision)
var doors := {}                  # "street_gate", "roof", "2W".."5E" -> Cogito door
var units := {}                  # "2W" -> {storey, side, origin: Vector2, sx, width}
var rng := RandomNumberGenerator.new()
var tables := {}
var home : HomeKit              # what the flats are furnished with (WP-204)
var stair : HomeKit             # the lobby, the stair and the landings


func _ready() -> void:
	name = "ApartmentInterior"
	rng.seed = 34034
	tables = {
		"kitchen": load("res://game/items/loot_tables/kitchen.tres"),
		"bedroom": load("res://game/items/loot_tables/apartment_bedroom.tres"),
		"medicine": load("res://game/items/loot_tables/medicine_cabinet.tres"),
		"living": load("res://game/items/loot_tables/office_desk.tres"),
		"boot": load("res://game/items/loot_tables/car_boot.tres"),
	}
	_materials()
	for k in [shell, furn, deco]:   # layout audit (WP-136): test_eft_interior_layout reads box_log
		k.log_boxes = true
	furn.log_tag = "furn"
	deco.log_tag = "deco"
	_core_and_slabs()
	_ground_floor()
	for k in range(1, STOREYS):
		for side in ["W", "E"]:
			_unit(k, side)
	_roof()
	stair.finish_hall(self, "StairRooms", Rect2(X_IN, Z_IN, X_END - X_IN, Z_END - Z_IN), GROUND, ROOF)
	shell.build_into(self, "Shell", true, 1)
	furn.build_into(self, "Furniture", true, 1)
	deco.collide = false
	deco.build_into(self, "Detail", false)
	InteriorCull.apply(self)   # WP-190: furniture and detail drawn within 80 m


func level(storey: int) -> float:
	return GROUND + storey * SH


## A point on the stair landing of [param storey] (0 = 1F lobby).
func landing_point(storey: int) -> Vector3:
	return Vector3((CX0 + CX1) * 0.5, level(storey) if storey < STOREYS else ROOF, (Z_IN + LZ) * 0.5)


## Floor point in a unit: u along the facade away from the core, v away from the facade.
func unit_point(unit: String, u: float, v: float, y := 0.0) -> Vector3:
	var d : Dictionary = units[unit]
	return Vector3(d.origin.x + d.sx * u, level(d.storey) + y, d.origin.y + v)


func containers() -> Array:
	return find_children("*", "", true, false).filter(func(c): return c is LootContainer)


#region Materials
func _flat(c: Color, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m


func _materials() -> void:
	var mats := {
		"plaster": _flat(Color(0.86, 0.85, 0.8)), "plaster_dirty": _flat(Color(0.7, 0.68, 0.62)),
		"concrete": _flat(Color(0.55, 0.55, 0.53), 0.95), "terrazzo": _flat(Color(0.62, 0.6, 0.56), 0.6),
		"wood_floor": _flat(Color(0.52, 0.38, 0.25), 0.7), "tile": _flat(Color(0.8, 0.82, 0.8), 0.4),
		"tile_dark": _flat(Color(0.36, 0.4, 0.42), 0.5), "wood": _flat(Color(0.46, 0.32, 0.2), 0.7),
		"fabric": _flat(Color(0.32, 0.36, 0.45), 0.95), "fabric_red": _flat(Color(0.55, 0.22, 0.2), 0.95),
		"white": _flat(Color(0.92, 0.92, 0.9), 0.4), "metal": _flat(Color(0.5, 0.52, 0.54), 0.5),
		"dark": _flat(Color(0.12, 0.12, 0.13), 0.5), "bedding": _flat(Color(0.78, 0.8, 0.84), 0.95),
		"cardboard": _flat(Color(0.62, 0.48, 0.32), 0.9), "green_metal": _flat(Color(0.25, 0.4, 0.3), 0.6),
		"cloth_a": _flat(Color(0.8, 0.3, 0.3), 0.95), "cloth_b": _flat(Color(0.3, 0.5, 0.75), 0.95), "cloth_c": _flat(Color(0.9, 0.85, 0.5), 0.95),
	}
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_color = Color(0.62, 0.68, 0.74)
	mats["window"] = glass
	SurfaceTextures.upgrade_interior(mats)   # plaster, concrete, terrazzo and tiles with photo textures (WP-132)
	for k in [shell, furn, deco]:
		for n in mats:
			k.set_material(n, mats[n])
	HomeKit.clothe([shell, furn, deco], level(1), SH, GROUND)
	home = HomeKit.new(furn, deco, 340)
	stair = HomeKit.new(furn, deco, 341)
#endregion


#region Stair core and slabs
func _core_and_slabs() -> void:
	# 1F floor slab of the section.
	shell.box("terrazzo", Vector3((X_IN + X_END) * 0.5, GROUND - 0.1, (Z_IN + Z_END) * 0.5), Vector3(X_END - X_IN, 0.2, Z_END - Z_IN))
	for k in range(1, STOREYS):
		var y := level(k) - SLAB * 0.5
		shell.box("concrete", Vector3((X_IN + CX0 - 0.2) * 0.5, y, (Z_IN + Z_END) * 0.5), Vector3(CX0 - 0.2 - X_IN, SLAB, Z_END - Z_IN))
		shell.box("concrete", Vector3((CX1 + 0.2 + X_END) * 0.5, y, (Z_IN + Z_END) * 0.5), Vector3(X_END - CX1 - 0.2, SLAB, Z_END - Z_IN))
		shell.box("terrazzo", Vector3((CX0 + CX1) * 0.5, y, (Z_IN + LZ) * 0.5), Vector3(CX1 - CX0 + 0.4, SLAB, LZ - Z_IN))
		shell.box("concrete", Vector3((CX0 + CX1) * 0.5, y, (CZ1 + 0.03 + Z_END) * 0.5), Vector3(CX1 - CX0 + 0.4, SLAB, Z_END - CZ1 - 0.03))   # its edge behind the wall's face (it flickered)
	# Flights: storey k goes from level(k) to level(k+1) (to the roof surface for the last storey).
	for k in STOREYS:
		var y0 := level(k)
		var y1 := level(k + 1) if k < STOREYS - 1 else ROOF
		var mid := (y0 + y1) * 0.5
		InteriorKit.flight(self, deco, "terrazzo", Vector3(CX0 + 0.75, y0, LZ), Vector3(CX0 + 0.75, mid, FZ), 1.5)
		InteriorKit.flight(self, deco, "terrazzo", Vector3(CX1 - 0.75, mid, FZ), Vector3(CX1 - 0.75, y1, LZ), 1.5)
		shell.box("terrazzo", Vector3((CX0 + CX1) * 0.5, mid - SLAB * 0.5, (FZ + CZ1) * 0.5), Vector3(CX1 - CX0, SLAB, CZ1 - FZ))
		# Spine wall between the flights, core walls with unit doors, side walls behind the core.
		shell.box("plaster_dirty", Vector3(-90.0, (y0 + y1 - InteriorKit.TOP_GAP) * 0.5, (LZ + FZ) * 0.5), Vector3(0.2, y1 - InteriorKit.TOP_GAP - y0, FZ - LZ))
		var door_ops := [[0.25, 1.25, 2.1]] if k > 0 else [[0.25, 1.45, 2.3]]
		InteriorKit.wall(shell, "plaster_dirty", Vector2(-91.7, Z_IN), Vector2(-91.7, CZ1), y0, y1 - InteriorKit.TOP_GAP, 0.2, door_ops)
		InteriorKit.wall(shell, "plaster_dirty", Vector2(-88.3, Z_IN), Vector2(-88.3, CZ1), y0, y1 - InteriorKit.TOP_GAP, 0.2, door_ops if k > 0 else [])
		InteriorKit.wall(shell, "plaster_dirty", Vector2(CX0 - 0.1, CZ1 + 0.1), Vector2(CX1 + 0.1, CZ1 + 0.1), y0, y1 - InteriorKit.TOP_GAP, 0.2)   # ends inside the side walls (WP-140)
		InteriorKit.wall(shell, "plaster", Vector2(-91.7, CZ1), Vector2(-91.7, Z_END), y0, y1 - InteriorKit.TOP_GAP, 0.2)
		InteriorKit.wall(shell, "plaster", Vector2(-88.3, CZ1), Vector2(-88.3, Z_END), y0, y1 - InteriorKit.TOP_GAP, 0.2)
		# Section partitions (the rest of the block is sealed).
		InteriorKit.wall(shell, "plaster", Vector2(X_IN, Z_END + 0.1), Vector2(X_END, Z_END + 0.1), y0, y1 - InteriorKit.TOP_GAP, 0.2)
		InteriorKit.wall(shell, "plaster", Vector2(X_END + 0.1, Z_IN), Vector2(X_END + 0.1, Z_END), y0, y1 - InteriorKit.TOP_GAP, 0.2)
		# Dim stair light (no power: emergency-style).
		var l := OmniLight3D.new()
		l.light_color = Color(0.8, 0.85, 0.9)
		l.light_energy = 0.4
		l.omni_range = 5.0
		l.position = Vector3((CX0 + CX1) * 0.5, y0 + 2.4, (Z_IN + LZ) * 0.5)
		add_child(l)
	# Street gate (metal bars) in the facade opening at x -90.6..-89.4.
	var gate_mat := _flat(Color(0.22, 0.3, 0.26), 0.5)
	# Hinged on the east jamb, swings out onto the lane (an inward leaf would block the first flight).
	var gate := InteriorKit.door(Vector3(-89.4, GROUND, 155.125), 1.2, 2.2, -90.0, -180.0, gate_mat)
	gate.name = "StreetGate"
	HomeKit.hang_door(gate, 1.2, 2.2, Color(0.34, 0.44, 0.40))
	add_child(gate)
	doors["street_gate"] = gate
#endregion


#region 1F
func _ground_floor() -> void:
	# The front walls from inside (the shell's own face is the street's tiles), round the gate.
	var top := level(1) - SLAB
	deco.box("plaster_dirty", Vector3(X_IN + 0.004, (GROUND + top) * 0.5, (Z_IN + Z_END) * 0.5), Vector3(0.008, top - GROUND, Z_END - Z_IN))
	for w : Array in [[X_IN, CX0 - 0.2, GROUND, top], [CX0, -90.6, GROUND, top], [-89.4, CX1, GROUND, top], [-90.6, -89.4, GROUND + 2.2, top], [CX0, CX1, top, ROOF - 0.3]]:
		deco.box("plaster_dirty", Vector3((float(w[0]) + float(w[1])) * 0.5, (float(w[2]) + float(w[3])) * 0.5, Z_IN + 0.004), Vector3(float(w[1]) - float(w[0]), float(w[3]) - float(w[2]), 0.008))
	# Lobby: mailboxes on the east core wall.
	stair.street.part("mailboxes", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(CX1 - 0.012, GROUND + 1.0, 156.05)), Color.WHITE, -0.4)
	stair.street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI), Vector3(-101.5, GROUND + 1.55, Z_END - 0.012)), Color.WHITE, -0.4)
	stair.street.part("litter_paper", Transform3D(Basis.IDENTITY, Vector3(-89.2, GROUND, 156.6)), Color.WHITE, -0.4)
	# Scooter store west of the lobby: open hall with parked scooters and two bags.
	var smat := _flat(Color(0.7, 0.15, 0.12), 0.6)
	var mesh := TaipeiOutbreakDressing.scooter_mesh(smat)
	for i in 6:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		var p := Vector3(-94.0 - i * 1.1, GROUND, 160.5 + (i % 2) * 0.4)
		mi.position = p + Vector3(0, TaipeiOutbreakDressing.SCOOTER_STAND, 0)   # on its wheels, side by side
		mi.rotation.y = rng.randf_range(-0.15, 0.15)
		add_child(mi)
		var body := StaticBody3D.new()  # collision proxy
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(1.3, 0.9, 0.4)
		cs.shape = bs
		body.add_child(cs)
		body.position = p + Vector3(0, 0.45, 0)
		body.rotation.y = mi.rotation.y - PI * 0.5
		add_child(body)
	for i in 2:
		InteriorKit.container(self, "bag", Vector3(-104.0 + i * 3.0, GROUND, 165.8), Vector3(0, 0, -1), "apartment/1F/bag_%d" % i, tables.boot, "Bag",
			_guaranteed("apartment/1F/bag_%d" % i))
	stair.street.part("bicycle", Transform3D(Basis(Vector3.UP, 1.45), Vector3(-101.6, GROUND, 160.6)), Color(0.46, 0.24, 0.22), -0.5)
	stair.street.part("boxes_home", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(X_IN + 0.4, GROUND, 157.4)), Color.WHITE, -0.5)
	stair.street.part("litter_bag", Transform3D(Basis.IDENTITY, Vector3(-106.9, GROUND, 159.4)), Color.WHITE, -0.4)
	stair.street.part("crates", Transform3D(Basis(Vector3.UP, PI), Vector3(-99.0, GROUND, Z_END - 0.35)), Color.WHITE, -0.4)
	for i in 3:
		stair.street.part("meters", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-91.82, GROUND + 1.5, 157.6 + i * 1.25)), Color.WHITE, -0.4)
	var l := OmniLight3D.new()
	l.light_color = Color(0.75, 0.8, 0.9)
	l.light_energy = 0.35
	l.omni_range = 9.0
	l.position = Vector3(-99.0, GROUND + 2.4, 161.0)
	add_child(l)
#endregion


#region Flats
func _guaranteed(id: String) -> Array[StringName]:
	var out : Array[StringName] = []
	if KEY_SPOTS.has(id):
		out.append(StringName(KEY_SPOTS[id]))
	return out


func _unit(k: int, side: String) -> void:
	var name_ := "%d%s" % [k + 1, side]
	var sx := -1.0 if side == "W" else 1.0
	var origin := Vector2(-91.8 if side == "W" else -88.2, Z_IN)
	var width := (origin.x - X_IN) if side == "W" else (X_END - origin.x)
	units[name_] = {"storey": k, "side": side, "origin": origin, "sx": sx, "width": width}
	var y0 := level(k)
	var y1 := level(k + 1) - (SLAB if k < STOREYS - 1 else 0.0)  # top storey: up to the shell's roof slab
	var W := width
	var D := Z_END - Z_IN
	var mid := 3.2 + (W - 3.2) * 0.5
	home.begin(Vector3(origin.x, y0, origin.y), sx, W, D, y1 - y0, k * 2 + int(side == "E"))
	var before := get_child_count()
	# The inner walls: hall and kitchen | living, hall | kitchen, kitchen | bathroom, bathroom | storage, bathroom and storage | bedroom 1,
	# balcony | living, living | bedrooms, bedroom | bedroom.
	home.partitions(shell, [
		[3.2, 0.0, 3.2, 6.6, [[1.7, 2.7, 2.1], [4.0, 5.2, 2.1]]],
		[0.0, 3.0, 3.2, 3.0, [[1.0, 2.0, 2.1]]],
		[0.0, 6.6, 3.2, 6.6, [[1.1, 1.9, 2.1]]],
		[0.0, 9.0, 3.2, 9.0, []],
		[3.2, 6.6, 3.2, D, [[3.0, 3.8, 2.1]]],
		[3.2, 1.4, W, 1.4, [[0.8, 3.2, 2.2]]],
		[3.2, 6.0, W, 6.0, [[0.8, 1.7, 2.1], [mid - 3.2 + 0.8, mid - 3.2 + 1.7, 2.1]]],
		[mid, 6.0, mid, D, []],
	], y1)
	home.linings()
	home.hall_and_kitchen()
	home.bathroom(false)
	home.storage()
	_windows(k, side)
	# Front door (COGITO) in the core wall; swings into the flat.
	var locked := LOCKED.has(name_)
	var key_item : Resource = ItemDatabase.get_item(StringName(LOCKED[name_])) if locked else null
	var dmat := _flat(Color(0.35, 0.22, 0.15), 0.6)
	var hinge := Vector3(-91.7 if side == "W" else -88.3, y0, Z_IN + 0.25)
	# Leaf along +Z when closed; open swings it into the flat (-X for W flats, +X for E flats).
	var door := InteriorKit.door(hinge, 1.0, 2.1, 0.0, 90.0 * sx, dmat, locked, key_item, "Locked. The key must be somewhere nearby." if locked else "")
	door.name = "Door_" + name_
	HomeKit.hang_door(door, 1.0, 2.1, HomeKit.DOORS[(k * 2 + int(side == "E")) % HomeKit.DOORS.size()])
	add_child(door)
	doors[name_] = door
	deco.box("metal", Vector3(hinge.x - sx * 0.12, y0 + 2.25, Z_IN + 0.75), Vector3(0.02, 0.12, 0.3))  # number plate
	var id := "apartment/%s/" % name_
	InteriorKit.container(self, "fridge", unit_point(name_, 0.4, 6.15), Vector3(sx, 0, 0), id + "fridge", tables.kitchen, "Fridge", _guaranteed(id + "fridge"))
	# The bathroom's cabinet (loot) hangs over the basin.
	InteriorKit.container(self, "cabinet", unit_point(name_, 0.13, 7.15, 1.2), Vector3(sx, 0, 0), id + "bathroom", tables.medicine, "Bathroom Cabinet", _guaranteed(id + "bathroom"))
	# Balcony: the washing machine, the heater, washing on its pole.
	home.plate("tile_dark", 3.2, 0.0, W, 1.4)
	home.plate(home.paint, 3.2, 0.0, W, 1.4, home.high - 0.012)
	home.thing("washer_home", W - 0.6, 0.42, Vector2(0, 1))
	home.thing("heater_gas", 3.6, 1.33, Vector2(0, -1))
	for i in int((W - 5.4) / 2.1):
		home.thing("laundry", 4.6 + i * 2.1, 0.72, Vector2(0, 1), 2.18, HomeKit.QUILTS[(k + i) % HomeKit.QUILTS.size()])
	if k % 2 == 0:
		home.thing("pots_row", 5.2, 0.32, Vector2(0, 1))
	# Living room: the sofa between the two bedroom doorways (WP-136), the television clear of the balcony's doorway.
	var lc := (5.2 + mid + 0.5) * 0.5
	home.living(lc, mid)
	home.thing("tv_home", maxf(lc, 7.5), 1.72, Vector2(0, 1))
	home.thing("fan_floor", 3.75, 5.45 if k % 2 else 3.4, Vector2(1, -0.3))
	if W > 14.0:   # the west flats' long end
		home.thing("bookcase", W - 4.0, 5.72, Vector2(0, -1))
		home.thing("rug_home", W - 3.4, 3.4, Vector2(0, 1), 0.0, HomeKit.CUSHIONS[(k + 2) % HomeKit.CUSHIONS.size()])
		home.thing("tree_pot", W - 0.75, 1.95, Vector2(0, 1), 0.0, Color.WHITE, false, 0.8)
	if k % 2 == 1:
		home.thing("pictures", 3.27, 3.35, Vector2(1, 0), 1.72)
	InteriorKit.container(self, "shelf", unit_point(name_, W - 0.25, 3.7), Vector3(-sx, 0, 0), id + "shelf", tables.living, "Shelf", _guaranteed(id + "shelf"))
	# Bedrooms: beds, bedside drawers (loot), wardrobe (loot).
	var b1 := 3.2 + (mid - 3.2) * 0.5
	var b2 := mid + (W - mid) * 0.5
	home.bedrooms(mid)
	home.thing("bed_home", b1, D - 1.02, Vector2(0, -1), 0.0, HomeKit.QUILTS[(k + int(side == "E")) % HomeKit.QUILTS.size()])
	home.thing("bed_home" if k % 2 else "bed_floor", b2, D - 1.04, Vector2(0, -1), 0.0, HomeKit.QUILTS[(k + 2) % HomeKit.QUILTS.size()])
	home.thing("pictures", b2, D - 0.01, Vector2(0, -1), 1.66)
	home.thing("clothes_heap", b2 + 0.4, 8.2 + 0.3 * k, Vector2(0.6, -1), 0.0, HomeKit.CUSHIONS[k % HomeKit.CUSHIONS.size()])
	InteriorKit.container(self, "drawer_unit", unit_point(name_, b1 + 1.15, D - 0.35), Vector3(0, 0, -1), id + "bedside", tables.bedroom, "Bedside Drawers", _guaranteed(id + "bedside"))
	InteriorKit.container(self, "locker", unit_point(name_, W - 0.3, 6.9), Vector3(-sx, 0, 0), id + "wardrobe", tables.bedroom, "Wardrobe", _guaranteed(id + "wardrobe"))
	# Dim daylight from the windows (no power).
	for p in [Vector2(lc, 3.5), Vector2(b1, D - 2.5), Vector2(b2, D - 2.5), Vector2(1.6, 4.5)]:
		var l := OmniLight3D.new()
		l.light_color = Color(0.72, 0.78, 0.88)
		l.light_energy = 0.32
		l.omni_range = 6.0
		l.position = unit_point(name_, p.x, p.y, 2.3)
		add_child(l)
	var lights : Array[Node3D] = []
	for i in range(before, get_child_count()):
		if get_child(i) is OmniLight3D:
			lights.append(get_child(i))
	home.finish(self, "Rooms_" + name_, lights)
#endregion


#region Roof and windows
func _roof() -> void:
	# Landing at roof level and the stair bulkhead with a door onto the roof (east side).
	shell.box("terrazzo", Vector3((CX0 + CX1) * 0.5, ROOF - SLAB * 0.5, (Z_IN + LZ) * 0.5), Vector3(CX1 - CX0, SLAB, LZ - Z_IN))
	# Railing at the stairwell edge of the roof landing (no flight continues up there).
	shell.box("metal", Vector3((CX0 + -90.1) * 0.5, ROOF + 0.525, LZ), Vector3(-90.1 - CX0, 1.05, 0.06))
	var top := ROOF + 2.6
	shell.box("concrete", Vector3((CX0 + CX1) * 0.5, top + 0.1, (155.0 + CZ1 + 0.2) * 0.5), Vector3(CX1 - CX0 + 0.4, 0.2, CZ1 + 0.2 - 155.0))
	InteriorKit.wall(shell, "plaster_dirty", Vector2(CX0 - 0.2, 155.12), Vector2(CX1 + 0.2, 155.12), ROOF, top, 0.25)
	InteriorKit.wall(shell, "plaster_dirty", Vector2(-91.7, 155.0), Vector2(-91.7, CZ1 + 0.2), ROOF, top, 0.2)
	InteriorKit.wall(shell, "plaster_dirty", Vector2(-88.3, Z_IN), Vector2(-88.3, CZ1 + 0.2), ROOF, top, 0.2, [[0.25, 1.25, 2.1]])
	InteriorKit.wall(shell, "plaster_dirty", Vector2(CX0 - 0.2, CZ1 + 0.1), Vector2(CX1 + 0.2, CZ1 + 0.1), ROOF, top, 0.2)
	shell.box("plaster_dirty", Vector3(-90.0, (ROOF + top) * 0.5, (LZ + FZ) * 0.5), Vector3(0.2, top - ROOF, FZ - LZ))
	# Its outside: weathered concrete over the stairwell's paint (WP-204: the green dado went on out onto the roof).
	shell.set_material("hut", StreetKit.wall_material("raw", ROOF, 2.6, ROOF))
	var hut := top + 0.1 - ROOF
	shell.box("hut", Vector3(-91.808, ROOF + hut * 0.5, (155.0 + CZ1 + 0.2) * 0.5), Vector3(0.016, hut, CZ1 + 0.2 - 155.0))
	shell.box("hut", Vector3((CX0 + CX1) * 0.5, ROOF + hut * 0.5, CZ1 + 0.208), Vector3(CX1 - CX0 + 0.42, hut, 0.016))
	for z : Array in [[155.0, Z_IN + 0.25, ROOF], [Z_IN + 1.25, CZ1 + 0.2, ROOF], [Z_IN + 0.25, Z_IN + 1.25, ROOF + 2.1]]:
		shell.box("hut", Vector3(-88.192, (float(z[2]) + top) * 0.5, (float(z[0]) + float(z[1])) * 0.5), Vector3(0.016, top - float(z[2]), float(z[1]) - float(z[0])))
	var roof_door := InteriorKit.door(Vector3(-88.3, ROOF, Z_IN + 0.25), 1.0, 2.1, 0.0, 90.0, _flat(Color(0.3, 0.32, 0.34), 0.5))
	roof_door.name = "RoofDoor"
	add_child(roof_door)
	doors["roof"] = roof_door
	var l := OmniLight3D.new()
	l.light_energy = 0.3
	l.omni_range = 4.0
	l.position = Vector3((CX0 + CX1) * 0.5, ROOF + 2.2, (Z_IN + LZ) * 0.5)
	add_child(l)


## The windows of a flat seen from inside, where the shell has them (same spacing), on storey [param k].
func _windows(k: int, side: String) -> void:
	var r : Rect2 = XinyiSouthBuilder.BUILDINGS["apartment"].rect
	var count_n := int(r.size.x / 3.5)
	var count_w := int(r.size.y / 3.5)
	var y := GROUND + k * SH + 1.5
	for i in count_n:
		var t := r.position.x + (i + 0.5) * r.size.x / count_n
		if t > X_IN + 0.8 and t < X_END - 0.8 and (t < CX0 - 0.8 if side == "W" else t > CX1 + 0.8):
			home.window(shell, Vector3(t, y, Z_IN + 0.014), false, Vector3.BACK, false)
	if side == "W":
		for i in count_w:
			var t := r.position.y + (i + 0.5) * r.size.y / count_w
			if t > Z_IN + 0.8 and t < Z_END - 0.8:
				home.window(shell, Vector3(X_IN + 0.014, y, t), true, Vector3.RIGHT)
#endregion
