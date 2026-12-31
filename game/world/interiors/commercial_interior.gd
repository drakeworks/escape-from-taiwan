class_name CommercialInterior
extends Node3D
## Commercial building interior (WP-034b, D-037): the Xinyi South commercial building (x -108..-82,
## z 99..145, 4 storeys of 3.3 m, qilou arcade 3.5 m deep on Xinyi Rd). Built by XinyiSouth under its
## navigation region.
## - 1F clinic and pharmacy behind the arcade: waiting area, pharmacy counter and shelves, a locked
##   dispensary behind the counter, consultation and treatment rooms off a central corridor, a staff
##   room, and a storeroom with the alley door (Alley C).
## - Stair (1.5 m flights, 1.8 m landings, D-037) to 2F: a small office (desks, manager's office with the
##   dispensary key, meeting room, pantry, toilet, storage).
## - 3F/4F and the rear of the building (z > 131) are sealed.

const GROUND := XinyiSouthBuilder.GROUND
const SH := 3.3
const X_IN := -107.75       # inner face of the west wall
const X_OUT := -82.25       # inner face of the east wall (Alley C)
const Z_1F := 102.75        # inner face of the set-back ground-floor front (arcade)
const Z_2F := 99.25         # inner face of the upper front wall
const Z_END := 131.0        # rear partition (sealed beyond)
const CX0 := -85.45         # stair core inside faces (east side = the building's east wall)
const CX1 := X_OUT
const CZ0 := 119.5
const LZ := 121.3
const FZ := 123.7
const CZ1 := 125.5
const SLAB := 0.25
const KEY_SPOTS := {"commercial/2F/manager_desk": "key_clinic_dispensary"}

var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var doors := {}
var rooms := {}  # name -> [storey, Rect2 (x, z)]
var tables := {}
var home : HomeKit              # the clinic's and the office's things (WP-204)


func _ready() -> void:
	name = "CommercialInterior"
	tables = {
		"pharmacy": load("res://game/items/loot_tables/pharmacy_shelf.tres"),
		"storage": load("res://game/items/loot_tables/clinic_storage.tres"),
		"medicine": load("res://game/items/loot_tables/medicine_cabinet.tres"),
		"office": load("res://game/items/loot_tables/office_desk.tres"),
		"kitchen": load("res://game/items/loot_tables/kitchen.tres"),
		"personal": load("res://game/items/loot_tables/apartment_bedroom.tres"),
		"boot": load("res://game/items/loot_tables/car_boot.tres"),
	}
	_materials()
	for k in [shell, furn, deco]:   # layout audit (WP-136): test_eft_interior_layout reads box_log
		k.log_boxes = true
	furn.log_tag = "furn"
	deco.log_tag = "deco"
	_structure()
	# Each storey's panes come after its walls, trimmed clear of the partitions (WP-136); its things are drawn as one set.
	_office()
	_windows(1)
	home.finish_hall(self, "Rooms2F", Rect2(X_IN, Z_2F, X_OUT - X_IN, Z_END - Z_2F), level(1), level(2))
	_ground_floor()
	_windows(0)
	home.finish_hall(self, "Rooms1F", Rect2(X_IN, Z_1F, X_OUT - X_IN, Z_END - Z_1F), level(0), level(1))
	_lights()
	shell.build_into(self, "Shell", true, 1)
	furn.build_into(self, "Furniture", true, 1)
	deco.collide = false
	deco.build_into(self, "Detail", false)
	InteriorCull.apply(self)   # WP-190: furniture and detail drawn within 80 m


func level(storey: int) -> float:
	return GROUND + storey * SH


func room_center(room: String) -> Vector3:
	var r : Array = rooms[room]
	var rect : Rect2 = r[1]
	return Vector3(rect.get_center().x, level(r[0]), rect.get_center().y)


## A point on clear floor in [param room] (the centre, unless furniture stands there).
func nav_probe(room: String) -> Vector3:
	var probes := {"waiting": Vector2(-98.3, 104.2), "meeting": Vector2(-102.0, 124.4)}
	if probes.has(room):
		var p2 : Vector2 = probes[room]
		return Vector3(p2.x, level(rooms[room][0]), p2.y)
	return room_center(room)


func landing_point(storey: int) -> Vector3:
	return Vector3((CX0 + CX1) * 0.5, level(storey), (CZ0 + LZ) * 0.5)


func containers() -> Array:
	return find_children("*", "", true, false).filter(func(c): return c is LootContainer)


func _flat(c: Color, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m


func _materials() -> void:
	var mats := {
		"plaster": _flat(Color(0.88, 0.89, 0.87)), "clinic_wall": _flat(Color(0.82, 0.9, 0.88)),
		"concrete": _flat(Color(0.55, 0.55, 0.53), 0.95), "vinyl": _flat(Color(0.7, 0.74, 0.72), 0.5),
		"carpet": _flat(Color(0.35, 0.37, 0.42), 0.95), "terrazzo": _flat(Color(0.62, 0.6, 0.56), 0.6),
		"white": _flat(Color(0.93, 0.93, 0.92), 0.4), "metal": _flat(Color(0.55, 0.57, 0.6), 0.45),
		"dark": _flat(Color(0.12, 0.12, 0.13), 0.5), "wood": _flat(Color(0.55, 0.42, 0.28), 0.7),
		"counter": _flat(Color(0.25, 0.55, 0.5), 0.5), "chair": _flat(Color(0.2, 0.45, 0.6), 0.7),
		"cardboard": _flat(Color(0.62, 0.48, 0.32), 0.9), "sign": _flat(Color(0.15, 0.6, 0.35), 0.4),
	}
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_color = Color(0.62, 0.68, 0.74)
	mats["window"] = glass
	SurfaceTextures.upgrade_interior(mats)   # plaster, concrete, terrazzo and tiles with photo textures (WP-132)
	for k in [shell, furn, deco]:
		for n in mats:
			k.set_material(n, mats[n])
		k.set_material("clinic_wall", StreetKit.wall_material("indoor_lab", level(1), SH, GROUND))
		k.set_material("plaster", StreetKit.wall_material("indoor_office", level(1), SH, GROUND))
		k.set_material("vinyl", StreetKit.room_tiles(Color(0.60, 0.62, 0.58), 0.3, Color(0.52, 0.54, 0.505), 0.35, 0.85))
		k.set_material("carpet", StreetKit.room_tiles(Color(0.31, 0.34, 0.375), 0.5, Color(0.22, 0.245, 0.27), 0.5, 0.0, 0.003))
		k.set_material("ceiling_tile", StreetKit.room_tiles(Color(0.72, 0.71, 0.67), 0.6, Color(0.82, 0.82, 0.79), 0.4, 0.0))
		k.set_material("wall_tile", StreetKit.wall_material("indoor_tile_home", level(1), SH, GROUND))
	home = HomeKit.new(furn, deco, 1033)


## Axis-aligned box from (x0, z0) to (x1, z1), y0..y0+h.
func _b(kit: MeshKit, key: String, x0: float, z0: float, x1: float, z1: float, y0: float, h: float) -> void:
	kit.box(key, Vector3((x0 + x1) * 0.5, y0 + h * 0.5, (z0 + z1) * 0.5), Vector3(absf(x1 - x0), h, absf(z1 - z0)))


func _w(key: String, a: Vector2, b: Vector2, storey: int, ops: Array = [], thick := 0.12) -> void:
	home.wall(shell, key, a, b, level(storey), level(storey + 1) - SLAB, thick, ops)   # each doorway in its frame


#region Structure: slabs, stair, linings, windows
func _structure() -> void:
	# 1F floor; 2F floor (meets the arcade ceiling at the same height), stair hole; 3F slab seals above.
	_b(shell, "terrazzo", X_IN, Z_1F, X_OUT, Z_END, GROUND - 0.2, 0.2)
	var y2 := level(1) - SLAB
	_b(shell, "concrete", X_IN, 102.5, CX0 - 0.1, Z_END, y2, SLAB)
	_b(shell, "concrete", CX0 - 0.1, 102.5, X_OUT, CZ0, y2, SLAB)        # north of the core (2F)
	_b(shell, "concrete", CX0 - 0.1, CZ0, X_OUT, LZ, y2, SLAB)           # 2F landing
	_b(shell, "concrete", CX0 - 0.1, CZ1, X_OUT, Z_END, y2, SLAB)        # south of the core
	_b(shell, "concrete", X_IN, Z_2F, X_OUT, Z_END, level(2) - SLAB, SLAB)
	# Stair 1F -> 2F.
	var mid := (level(0) + level(1)) * 0.5
	InteriorKit.flight(self, deco, "terrazzo", Vector3(CX0 + 0.75, level(0), LZ), Vector3(CX0 + 0.75, mid, FZ), 1.5)
	InteriorKit.flight(self, deco, "terrazzo", Vector3(CX1 - 0.75, mid, FZ), Vector3(CX1 - 0.75, level(1), LZ), 1.5)
	_b(shell, "terrazzo", CX0, FZ, CX1, CZ1, mid - SLAB, SLAB)
	var spine := (CX0 + CX1) * 0.5
	_b(shell, "plaster", spine - 0.1, LZ, spine + 0.1, FZ, level(0), level(2) - SLAB - level(0))
	# 2F: railing along the stairwell edge where the flight from 1F leaves the landing (open drop).
	_b(shell, "metal", CX0, LZ - 0.03, spine - 0.1, LZ + 0.03, level(1), 1.05)
	for k in 2:
		# Core walls: north (dispensary side on 1F), west with the landing opening, south.
		_w("plaster", Vector2(CX0 - 0.1, CZ0 - 0.1), Vector2(X_OUT, CZ0 - 0.1), k, [], 0.2)
		_w("plaster", Vector2(CX0 - 0.1, CZ0 - 0.1), Vector2(CX0 - 0.1, CZ1 + 0.1), k, [[0.2, 1.8, 2.2]], 0.2)
		_w("plaster", Vector2(CX0 - 0.1, CZ1 + 0.1), Vector2(X_OUT, CZ1 + 0.1), k, [], 0.2)
		# Rear partition (sealed rear of the building).
		_w("plaster", Vector2(X_IN, Z_END + 0.1), Vector2(X_OUT, Z_END + 0.1), k, [], 0.2)
	# Linings on the inside of the shell (1F set-back front, 2F front, west, east).
	for k in 2:
		var y0 := level(k)
		var h := level(k + 1) - SLAB - y0
		var zf := Z_1F if k == 0 else Z_2F
		var mat := "clinic_wall" if k == 0 else "plaster"
		_b(deco, mat, X_IN, zf, X_OUT, zf + 0.008, y0, h)
		_b(deco, mat, X_IN, zf, X_IN + 0.008, Z_END, y0, h)
		_b(deco, mat, X_OUT - 0.008, zf, X_OUT, Z_END, y0, h)
	# Doors: front (arcade), alley (Alley C), roof none.
	# Opens outward under the arcade (an inward 1.6 m leaf crowds the pharmacy).
	var front := InteriorKit.door(Vector3(-95.8, GROUND, 102.625), 1.6, 2.4, 90.0, 180.0, _flat(Color(0.5, 0.62, 0.66), 0.2))
	front.name = "FrontDoor"
	HomeKit.hang_door(front, 1.6, 2.4, Color.WHITE, "door_glass")
	add_child(front)
	doors["front"] = front
	var alley := InteriorKit.door(Vector3(-82.125, GROUND, 127.4), 1.2, 2.2, 0.0, -90.0, _flat(Color(0.32, 0.34, 0.36), 0.5))
	alley.name = "AlleyDoor"
	HomeKit.hang_door(alley, 1.2, 2.2, Color(0.40, 0.42, 0.42))
	add_child(alley)
	doors["alley"] = alley
#endregion


#region 1F clinic and pharmacy
func _ground_floor() -> void:
	var y := GROUND
	rooms["waiting"] = [0, Rect2(X_IN, Z_1F, -96.5 - X_IN, 111.0 - Z_1F)]
	rooms["pharmacy"] = [0, Rect2(-93.5, Z_1F, X_OUT + 93.5, 111.0 - Z_1F)]
	rooms["consultation"] = [0, Rect2(X_IN, 111.1, -96.0 - X_IN, 6.8)]
	rooms["treatment"] = [0, Rect2(X_IN, 118.1, -96.0 - X_IN, 7.4)]
	rooms["dispensary"] = [0, Rect2(-94.0, 111.1, X_OUT + 94.0, 8.2)]
	rooms["staff"] = [0, Rect2(-94.0, 121.5, CX0 - 0.2 + 94.0, 4.0)]
	rooms["storeroom"] = [0, Rect2(X_IN, 125.7, X_OUT - X_IN, Z_END - 125.7)]
	# Walls.
	_w("clinic_wall", Vector2(X_IN, 111.0), Vector2(X_OUT, 111.0), 0, [[11.75, 13.75, 2.3], [17.75, 18.75, 2.1]])  # corridor gap, dispensary door
	_w("clinic_wall", Vector2(-96.0, 111.0), Vector2(-96.0, 125.6), 0, [[2.5, 3.5, 2.1], [10.0, 11.0, 2.1]])     # consultation, treatment
	_w("clinic_wall", Vector2(-94.0, 111.0), Vector2(-94.0, 125.6), 0, [[8.5, 10.3, 2.2], [12.0, 13.0, 2.1]])    # cross corridor, staff room
	_w("clinic_wall", Vector2(X_IN, 118.0), Vector2(-96.0, 118.0), 0)
	_w("clinic_wall", Vector2(-94.0, 119.4), Vector2(CX0 - 0.1, 119.4), 0)
	_w("clinic_wall", Vector2(-94.0, 121.4), Vector2(CX0 - 0.1, 121.4), 0)
	_w("clinic_wall", Vector2(X_IN, 125.6), Vector2(CX0 - 0.1, 125.6), 0, [[11.75, 13.75, 2.2]])                 # storeroom from the corridor
	# Floor finishes.
	_b(deco, "vinyl", X_IN, Z_1F, X_OUT, Z_END, y, 0.01)
	home.begin(Vector3(0, y, 0), 1.0, 1.0, 1.0, SH - SLAB, 0)   # places are the world's x and z
	# Hung ceilings with their dead lamps (not in the storeroom).
	home.ceiling(Rect2(X_IN, Z_1F, X_OUT - X_IN, 119.3 - Z_1F), y + 2.86)
	home.ceiling(Rect2(X_IN, 119.3, CX0 - 0.2 - X_IN, 125.5 - 119.3), y + 2.86)
	# Waiting area: three rows of seats, a low table, a board of notices, a plant, a bottle to clean hands with.
	for row in 3:
		var z := 105.2 + row * 1.6
		for x : float in [-104.7, -101.0]:
			home.thing("seats", x, z, Vector2(0, -1))
	home.thing("tea_table", -103.0, 110.0, Vector2(0, -1))
	home.thing("noticeboard", X_IN + 0.012, 107.0, Vector2(1, 0), 1.6)
	home.thing("tree_pot", -107.0, 110.2, Vector2(0, -1), 0.0, Color.WHITE, false, 0.85)
	home.thing("dispenser", -97.4, 103.2, Vector2(0, 1))
	home.thing("wheelchair", -98.6, 110.2, Vector2(-0.4, -1))
	home.thing("fan_floor", -107.2, 103.3, Vector2(1, 0.6))
	home.thing("pictures", -100.6, 110.93, Vector2(0, -1), 1.65)
	home.papers(Rect2(-104.0, 103.4, 7.0, 6.0), y + 0.01, 7)
	_b(deco, "sign", -100.5, Z_1F + 0.02, -97.0, Z_1F + 0.04, y + 2.46, 0.35)
	# Pharmacy: counter, shelves (loot), counter drawers (loot).
	home.thing("nurse_counter", -91.72, 108.95, Vector2(0, -1))
	home.thing("counter_drug", -89.55, 108.95, Vector2(0, -1))
	home.thing("counter_drug", -87.72, 108.95, Vector2(0, -1))
	for x : float in [-92.35, -91.1, -85.3, -84.05]:
		home.thing("shelf_drug" if x != -85.3 else "shelf_daily", x, 110.72, Vector2(0, -1))
	home.thing("switch_wall", -90.4, 110.93, Vector2(0, -1))
	home.thing("ac_room", X_OUT - 0.02, 108.4, Vector2(-1, 0), 2.35)
	home.thing("table_home", -84.0, 108.0, Vector2(0, 1))
	InteriorKit.container(self, "shelf", Vector3(X_OUT - 0.25, y, 104.6), Vector3(-1, 0, 0), "commercial/1F/pharmacy_shelf_0", tables.pharmacy, "Pharmacy Shelf")
	InteriorKit.container(self, "shelf", Vector3(X_OUT - 0.25, y, 106.2), Vector3(-1, 0, 0), "commercial/1F/pharmacy_shelf_1", tables.pharmacy, "Pharmacy Shelf")
	InteriorKit.container(self, "shelf", Vector3(-91.0, y, Z_1F + 0.25), Vector3(0, 0, 1), "commercial/1F/pharmacy_shelf_2", tables.pharmacy, "Pharmacy Shelf")
	InteriorKit.container(self, "drawer_unit", Vector3(-88.0, y, 110.0), Vector3(0, 0, -1), "commercial/1F/counter", tables.pharmacy, "Counter Drawers")
	# Dispensary (locked; key upstairs): medicine cabinets and a locker.
	var key_item : Resource = ItemDatabase.get_item(&"key_clinic_dispensary")
	var disp := InteriorKit.door(Vector3(-90.0, y, 111.0), 1.0, 2.1, 90.0, 0.0, _flat(Color(0.85, 0.85, 0.82), 0.5), true, key_item, "Locked. DISPENSARY - staff only.")
	disp.name = "DispensaryDoor"
	HomeKit.hang_door(disp, 1.0, 2.1, Color.WHITE, "door_wood")
	add_child(disp)
	doors["dispensary"] = disp
	InteriorKit.container(self, "cabinet", Vector3(-93.8, y + 1.1, 113.0), Vector3(1, 0, 0), "commercial/1F/dispensary_cabinet_0", tables.medicine, "Medicine Cabinet")
	InteriorKit.container(self, "cabinet", Vector3(-93.8, y + 1.1, 114.0), Vector3(1, 0, 0), "commercial/1F/dispensary_cabinet_1", tables.medicine, "Medicine Cabinet")
	InteriorKit.container(self, "locker", Vector3(-86.5, y, 118.9), Vector3(0, 0, -1), "commercial/1F/dispensary_locker", tables.storage, "Supply Locker")
	home.thing("lab_counter", -90.0, 116.4, Vector2(0, -1))
	for x : float in [-92.6, -91.35, -90.1]:
		home.thing("shelf_drug" if x < -92.0 else "shelf_clinic", x, 119.08, Vector2(0, -1))
	home.thing("med_cart", -87.2, 113.0, Vector2(-0.3, 1))
	home.thing("crates", -84.0, 111.5, Vector2(0, 1))
	home.papers(Rect2(-92.0, 112.0, 6.0, 3.5), y + 0.01, 5)
	# The corridor: rails for the patients, notices, papers on the floor.
	home.handrail(false, 112.15, 124.5, -95.94, 1.0, y, [Vector2(113.4, 114.6), Vector2(120.9, 122.1)])
	home.handrail(false, 112.15, 124.5, -94.06, -1.0, y, [Vector2(119.4, 121.4), Vector2(122.9, 124.1)])
	home.thing("noticeboard", -95.93, 117.2, Vector2(1, 0), 1.6)
	home.thing("mrt_ad_clinic", -94.07, 113.6, Vector2(-1, 0), 1.25)
	home.thing("pictures", -94.07, 117.0, Vector2(-1, 0), 1.7)
	home.thing("calendar", -95.93, 123.6, Vector2(1, 0), 1.65)
	home.papers(Rect2(-95.7, 112.0, 1.4, 12.5), y + 0.01, 9)
	# Consultation: desk, chairs, drawers (loot), examination couch.
	home.thing("desk", -102.6, 113.45, Vector2(0, 1))
	home.thing("table_set", -99.0, 116.9, Vector2(0, -1))
	home.thing("file_cabinets", -98.0, 111.42, Vector2(0, 1))
	home.thing("switch_wall", -96.07, 114.75, Vector2(-1, 0))
	home.thing("calendar", -104.6, 111.07, Vector2(0, 1), 1.6)
	InteriorKit.container(self, "drawer_unit", Vector3(-100.9, y, 113.4), Vector3(-1, 0, 0), "commercial/1F/consultation_desk", tables.office, "Desk Drawers")
	home.thing("cot", -106.6, 115.5, Vector2(1, 0))
	home.thing("curtain_ward", -105.2, 114.7, Vector2(0, 1), 0.0, Color.WHITE, false)
	# Treatment: bed, trolley, cabinet (loot).
	home.thing("bed_ward", -106.6, 120.5, Vector2(1, 0))
	home.thing("vitals", X_IN + 0.01, 120.5, Vector2(1, 0))
	home.thing("iv_stand", -106.9, 119.5, Vector2(1, 0), 0.0, Color.WHITE, false)
	home.thing("curtain_ward", -104.2, 119.0, Vector2(0, 1), 0.0, Color.WHITE, false)
	home.thing("med_cart", -102.7, 121.3, Vector2(0, -1))
	home.thing("gurney", -100.6, 124.9, Vector2(1, 0.03))
	home.thing("lab_counter", -105.7, 125.1, Vector2(0, -1))
	home.papers(Rect2(-103.0, 119.0, 5.0, 4.5), y + 0.01, 6)
	InteriorKit.container(self, "cabinet", Vector3(-96.25, y + 1.1, 120.0), Vector3(-1, 0, 0), "commercial/1F/treatment_cabinet", tables.medicine, "Treatment Cabinet")
	# Staff room: table, locker (loot).
	home.thing("table_home", -91.5, 123.0, Vector2(0, 1))
	home.thing("calendar", -89.0, 121.47, Vector2(0, 1), 1.6)
	home.thing("water_jugs", -88.6, 125.2, Vector2(0, -1))
	InteriorKit.container(self, "locker", Vector3(-86.4, y, 124.9), Vector3(0, 0, -1), "commercial/1F/staff_locker", tables.personal, "Staff Locker")
	# Storeroom: shelving (loot), boxes, a bag (loot).
	InteriorKit.container(self, "shelf", Vector3(-106.0, y, Z_END - 0.25), Vector3(0, 0, -1), "commercial/1F/store_shelf_0", tables.storage, "Supply Shelf")
	InteriorKit.container(self, "shelf", Vector3(-103.0, y, Z_END - 0.25), Vector3(0, 0, -1), "commercial/1F/store_shelf_1", tables.storage, "Supply Shelf")
	InteriorKit.container(self, "bag", Vector3(-99.0, y, 129.0), Vector3(0, 0, -1), "commercial/1F/store_bag", tables.boot, "Bag")
	home.thing("boxes_home", -90.9, 130.1, Vector2(0, -1))
	home.thing("crates", -88.3, 130.6, Vector2(0, -1))
	home.thing("wheelchair", -105.0, 127.0, Vector2(1, 0.5))
	for v : Array in [["shelf_store", -100.6, 125.98, 1], ["shelf_clinic", -99.3, 125.98, 1], ["shelf_store", -92.0, 125.98, 1], ["shelf_tools", -90.7, 126.0, 1], ["shelf_clinic", -96.0, 130.76, -1], ["shelf_store", -94.7, 130.76, -1], ["water_jugs", -93.3, 130.6, -1]]:
		home.thing(v[0], v[1], v[2], Vector2(0, v[3]))
	for v : Array in [["oxygen_bottle", -103.2, 126.02], ["oxygen_bottle", -102.8, 126.06], ["iv_stand", -102.2, 126.1], ["iv_stand", -101.8, 126.3]]:
		home.thing(v[0], v[1], v[2], Vector2(0, 1), 0.0, Color.WHITE, false)
	_fill([["consultation", "office", ""], ["treatment", "treatment", ""], ["dispensary", "pharmacy", ""], ["staff", "staff", ""], ["storeroom", "utility", ""]],
			[Vector3(-96.0, 114.0, 1.5), Vector3(-96.0, 121.5, 1.6), Vector3(-94.0, 120.4, 1.6), Vector3(-94.0, 123.5, 1.4), Vector3(-89.5, 111.0, 1.6), Vector3(-82.2, 127.4, 1.9), Vector3(-95.0, 125.6, 2.0), Vector3(CX0, 122.5, 1.4), Vector3(-84.0, 125.6, 1.6)])


## The rooms' bare walls (WP-229): filled with what each is for, clear of what one searches, the doors ([param doors_]: x, z, how far round) and the room's middle.
func _fill(which: Array, doors_: Array) -> void:
	for w : Array in which:
		var room : Array = rooms[w[0]]
		var y := level(room[0])
		var keep := doors_.duplicate()
		var c := room_center(w[0])
		keep.append(Vector3(c.x, c.z, 0.9))
		for n in get_children():
			if n is LootContainer and absf(n.position.y - y) < 1.6:
				var p : Vector3 = n.position
				var q := p + (n as Node3D).basis.z * 0.8
				keep.append_array([Vector3(p.x, p.z, 0.6), Vector3(q.x, q.z, 0.6)])
		home.fill_room((room[1] as Rect2).grow(-0.02), y, w[1], keep, w[2], "", 0.8)
#endregion


#region 2F office
func _office() -> void:
	var y := level(1)
	rooms["open_office"] = [1, Rect2(X_IN, Z_2F, -86.0 - X_IN, 117.0 - Z_2F)]
	rooms["manager"] = [1, Rect2(-91.0, Z_2F, X_OUT + 91.0, 107.0 - Z_2F)]
	rooms["meeting"] = [1, Rect2(X_IN, 117.3, -99.0 - X_IN, 8.2)]
	rooms["pantry"] = [1, Rect2(-99.0, 117.3, 5.0, 8.2)]
	rooms["toilet"] = [1, Rect2(-94.0, 121.5, CX0 - 0.2 + 94.0, 4.0)]
	rooms["office_storage"] = [1, Rect2(X_IN, 125.7, X_OUT - X_IN, Z_END - 125.7)]
	_w("plaster", Vector2(X_IN, 117.2), Vector2(CX0 - 0.1, 117.2), 1, [[3.25, 4.25, 2.1], [10.25, 11.25, 2.1], [15.75, 17.75, 2.2]])
	_w("plaster", Vector2(-99.0, 117.2), Vector2(-99.0, 125.6), 1)
	_w("plaster", Vector2(-94.0, 117.2), Vector2(-94.0, 125.6), 1)
	_w("plaster", Vector2(-94.0, 121.4), Vector2(CX0 - 0.1, 121.4), 1, [[3.0, 3.8, 2.1]])
	_w("plaster", Vector2(X_IN, 125.6), Vector2(CX0 - 0.1, 125.6), 1, [[10.25, 11.25, 2.1]])
	_w("plaster", Vector2(-91.0, 107.0), Vector2(X_OUT, 107.0), 1)
	_w("plaster", Vector2(-91.0, Z_2F), Vector2(-91.0, 107.0), 1, [[4.75, 5.75, 2.1]])
	_b(deco, "carpet", X_IN, Z_2F, X_OUT, Z_END, y, 0.01)
	home.begin(Vector3(0, y, 0), 1.0, 1.0, 1.0, SH - SLAB, 2)
	home.ceiling(Rect2(X_IN, Z_2F, X_OUT - X_IN, 117.1 - Z_2F), y + 2.80)
	home.ceiling(Rect2(X_IN, 117.3, CX0 - 0.2 - X_IN, 125.5 - 117.3), y + 2.80)
	# Open office: four desk clusters with drawers (loot): two by two, back to back.
	var n := 0
	for cx : float in [-104.5, -97.5]:
		for cz : float in [103.0, 110.0]:
			for s : float in [-1.0, 1.0]:
				for x : float in [-0.81, 0.81]:
					home.thing("desk", cx + x, cz + s * 0.41, Vector2(0, -s))
			InteriorKit.container(self, "drawer_unit", Vector3(cx + 2.0, y, cz), Vector3(-1, 0, 0), "commercial/2F/desk_%d" % n, tables.office, "Desk Drawers")
			n += 1
	home.thing("file_cabinets", -101.2, 116.80, Vector2(0, -1))
	home.thing("file_cabinets", -94.5, 116.80, Vector2(0, -1))
	home.thing("bookcase", -91.27, 101.4, Vector2(-1, 0))
	home.thing("tree_pot", -107.0, 116.4, Vector2(0, -1), 0.0, Color.WHITE, false, 0.8)
	home.thing("noticeboard", -99.4, 117.13, Vector2(0, -1), 1.6)
	home.thing("switch_wall", -89.4, 117.13, Vector2(0, -1))
	home.thing("crates", -84.0, 116.7, Vector2(0, -1))
	home.papers(Rect2(-106.0, 100.0, 14.0, 15.0), y + 0.01, 26)
	# Manager's office: desk with drawers (dispensary key), locker.
	home.thing("desk_boss", -87.0, 101.6, Vector2(0, 1))
	home.thing("sofa", -89.0, 106.4, Vector2(0, -1))
	home.thing("bookcase", -83.9, Z_2F + 0.24, Vector2(0, 1))
	home.thing("pictures", -87.0, 106.92, Vector2(0, -1), 1.65)
	home.thing("rug_home", -88.6, 104.4, Vector2(0, 1), 0.0, Color(0.34, 0.16, 0.15))
	home.papers(Rect2(-90.0, 100.2, 6.0, 5.0), y + 0.01, 6)
	InteriorKit.container(self, "drawer_unit", Vector3(-84.9, y, 102.0), Vector3(-1, 0, 0), "commercial/2F/manager_desk", tables.office, "Manager's Desk", _keys("commercial/2F/manager_desk"))
	InteriorKit.container(self, "locker", Vector3(X_OUT - 0.3, y, 105.5), Vector3(-1, 0, 0), "commercial/2F/manager_locker", tables.personal, "Locker")
	# Meeting room table and chairs.
	home.thing("meeting", -103.4, 121.0, Vector2(0, 1))
	home.thing("whiteboard", X_IN + 0.012, 120.23, Vector2(1, 0), 1.55)   # between two windows
	# Pantry: counter and fridge (loot).
	home.thing("kitchen_run", -98.93, 121.2, Vector2(1, 0), 0.0, HomeKit.CUPBOARDS[2])   # along the west wall (WP-136: it stood across the storage doorway)
	home.facing("wall_tile", -98.94, 119.4, -98.94, 122.5, 0.0, 1.55, Vector2(1, 0))
	home.thing("table_home", -95.4, 123.6, Vector2(-1, 0))
	home.thing("water_jugs", -95.0, 118.2, Vector2(-1, 0))
	InteriorKit.container(self, "fridge", Vector3(-98.55, y, 119.0), Vector3(1, 0, 0), "commercial/2F/pantry_fridge", tables.kitchen, "Fridge")
	# Toilet.
	home.thing("toilet", -93.93, 124.95, Vector2(1, 0))
	home.thing("basin", -93.93, 123.5, Vector2(1, 0))
	home.thing("mirror_bath", -93.93, 123.5, Vector2(1, 0))
	home.facing("wall_tile", -93.94, 121.46, -93.94, 125.54, 0.0, 2.1, Vector2(1, 0))
	home.facing("wall_tile", -93.94, 125.54, CX0 - 0.2, 125.54, 0.0, 2.1, Vector2(0, -1))
	# Storage: shelving (loot) and boxes.
	InteriorKit.container(self, "shelf", Vector3(-106.0, y, Z_END - 0.25), Vector3(0, 0, -1), "commercial/2F/storage_shelf_0", tables.boot, "Storage Shelf")
	InteriorKit.container(self, "shelf", Vector3(-90.0, y, Z_END - 0.25), Vector3(0, 0, -1), "commercial/2F/storage_shelf_1", tables.office, "Storage Shelf")
	home.thing("boxes_home", -98.9, 130.2, Vector2(0, -1))
	home.thing("file_cabinets", -103.0, 130.65, Vector2(0, -1))
	home.thing("server_rack", -106.9, 126.6, Vector2(1, 0))
	for v : Array in [["file_cabinets", -104.6, 126.1, 1], ["bookcase", -101.6, 125.98, 1], ["boxes_home", -94.0, 126.1, 1], ["shelf_tools", -91.6, 126.0, 1], ["fan_floor", -90.2, 126.2, 1], ["desk", -96.4, 130.4, -1], ["crates", -93.6, 130.6, -1], ["tree_pot", -88.2, 130.5, -1], ["water_jugs", -86.6, 130.6, -1]]:
		home.thing(v[0], v[1], v[2], Vector2(0, v[3]))
	_fill([["open_office", "office", "nw"], ["manager", "office", "ne"], ["meeting", "meeting", "w"], ["office_storage", "records", "we"]],
			[Vector3(-104.0, 117.2, 1.5), Vector3(-97.0, 117.2, 1.5), Vector3(-91.0, 117.2, 2.0), Vector3(-91.0, 104.5, 1.5), Vector3(-97.0, 125.6, 1.6), Vector3(-90.6, 121.4, 1.4)])


func _windows(storey: int) -> void:
	# Window panes on 2F where the shell has windows; shop windows on the 1F front.
	var r : Rect2 = XinyiSouthBuilder.BUILDINGS["commercial"].rect
	var cn := int(r.size.x / 3.5)
	for i in cn:
		var t := r.position.x + (i + 0.5) * r.size.x / cn
		if storey == 1:
			home.window(shell, Vector3(t, level(1) + 1.5, Z_2F + 0.014), false, Vector3.BACK, false)
		elif absf(t - (-95.0)) > 1.6:
			home.window(shell, Vector3(t, GROUND + 1.6, Z_1F + 0.014), false, Vector3.BACK, false, 2.4, 1.8)
	if storey == 0:
		return
	var cs := int(r.size.y / 3.5)
	for i in cs:
		var t := r.position.y + (i + 0.5) * r.size.y / cs
		if t > Z_2F + 0.8 and t < Z_END - 0.8:
			home.window(shell, Vector3(X_IN + 0.014, level(1) + 1.5, t), true, Vector3.RIGHT, false)
			if t < CZ0 - 0.8 or t > CZ1 + 0.8:
				home.window(shell, Vector3(X_OUT - 0.014, level(1) + 1.5, t), true, Vector3.LEFT, false)


func _keys(id: String) -> Array[StringName]:
	var out : Array[StringName] = []
	if KEY_SPOTS.has(id):
		out.append(StringName(KEY_SPOTS[id]))
	return out
#endregion


func _lights() -> void:
	for room in rooms:
		var c := room_center(room)
		var l := OmniLight3D.new()
		l.name = "Light_" + room
		l.light_color = Color(0.74, 0.8, 0.88)
		l.light_energy = 0.35
		l.omni_range = 8.0
		l.position = c + Vector3(0, 2.4, 0)
		add_child(l)
	var s := OmniLight3D.new()
	s.light_energy = 0.35
	s.omni_range = 5.0
	s.position = landing_point(0) + Vector3(0, 2.4, 0)
	add_child(s)
