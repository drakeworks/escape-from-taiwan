class_name SafehouseInterior
extends Node3D
## Starting safehouse (WP-035, D-038): the 4-storey walk-up east of Lane A (x -34..-12, z 155..176).
## Built by XinyiSouth under its navigation region.
## - 1F: street door from Lane A (z 160) into a narrow lobby, stair core next to it.
## - Stair (1.5 m flights, 1.8 m landings, D-037) up to 4F; the 2F/3F flats are barricaded (sealed), but for Mrs. Chou's (3F east, WP-215).
## - 4F east flat = the safehouse: bolt on the inside of the door, storage chest and fridge (player
##   storage, never respawns loot), a bed that saves, a map whiteboard, battery lanterns, and an open
##   balcony on the north facade facing Taipei 101 (the shell's opening, XinyiSouthBuilder "openings").
## - SafeZone over the flat. New Game starts on the balcony (connector XinyiSouthSafehouse).
## The rear of the building (z > 167) and the rest of each floor are sealed.

const GROUND := XinyiSouthBuilder.GROUND
const SH := 3.0
const STOREYS := 4
const X_IN := -33.75            # inner face of the west facade (Lane A)
const X_OUT := -12.25           # inner face of the east facade
const Z_IN := 155.25            # inner face of the north facade
const Z_END := 167.0            # partition to the sealed rear
const CX0 := -30.4              # stair core (inside faces): 1.5 m flights + 0.2 spine
const CX1 := -27.2
const SPINE := -28.8
const LZ := 157.05              # landing depth line
const FZ := 159.45              # top of flight A / mid landing start
const CZ1 := 161.25             # core south wall
const SLAB := 0.25
const STOREY := 3               # the safehouse flat is on 4F (storey index 3)
const UNIT_X := -27.0           # west face of the flat (core east wall)
const W := X_OUT - UNIT_X       # flat width along the facade
const D := Z_END - Z_IN         # flat depth
## Mrs. Chou's, third floor east (WP-215): one room of it, for the General and whoever feeds him.
const CHOU := Vector2(6.4, 5.35)
const CHOU_STOREY := 2
const CHOU_TABLE := Vector2(3.35, 2.75)
const CHOU_CHAIR := Vector2(2.62, 2.75)            # the one the General comes down by
const CHOU_SEAT := Vector2(5.55, 4.35)             # the one in the dark corner
## Start point on the balcony (player origin) and the point it faces (Taipei 101).
const START := Vector3(-18.0, GROUND + STOREY * SH + 1.15, 156.05)

var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var doors := {}                 # "street", "flat" -> Cogito door
var lock : SafehouseLock
var bed : SafehouseBed
## Workbench (WP-045): crafting from the inventory and this flat's storage.
var workbench : Workbench
var storage : Array = []        # player storage containers (chest, fridge)
var safe_zone : SafeZone
var home : HomeKit              # what the flat is furnished with (WP-204)
var stair : HomeKit             # the lobby and the stair
var chou : HomeKit
var lanterns : Array = []
var upgrades : SafehouseUpgrades
var household : Household


func _ready() -> void:
	name = "SafehouseInterior"
	_materials()
	for k in [shell, furn, deco]:   # layout audit (WP-136): test_eft_interior_layout reads box_log
		k.log_boxes = true
	furn.log_tag = "furn"
	deco.log_tag = "deco"
	_core_and_slabs()
	_lobby()
	_flat()
	_chou()
	_linings_and_windows()
	home.finish(self, "Rooms")
	chou.finish(self, "RoomsChou")
	stair.finish_hall(self, "StairRooms", Rect2(X_IN, Z_IN, UNIT_X - X_IN, D), GROUND, level(STOREYS))
	shell.build_into(self, "Shell", true, 1)
	furn.build_into(self, "Furniture", true, 1)
	deco.collide = false
	deco.build_into(self, "Detail", false)
	InteriorCull.apply(self)


func level(storey: int) -> float:
	return GROUND + storey * SH


func landing_point(storey: int) -> Vector3:
	return Vector3((CX0 + CX1) * 0.5, level(storey), (Z_IN + LZ) * 0.5)


## Floor point in the flat: u east of the core wall, v south of the facade.
func flat_point(u: float, v: float, y := 0.0) -> Vector3:
	return Vector3(UNIT_X + u, level(STOREY) + y, Z_IN + v)


## The flat's floor area (world XZ).
func flat_rect() -> Rect2:
	return Rect2(UNIT_X, Z_IN, W, D)


#region Materials
func _flat_mat(c: Color, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m


func _materials() -> void:
	var mats := {
		"plaster": _flat_mat(Color(0.87, 0.85, 0.8)), "plaster_dirty": _flat_mat(Color(0.68, 0.66, 0.6)),
		"concrete": _flat_mat(Color(0.55, 0.55, 0.53), 0.95), "terrazzo": _flat_mat(Color(0.6, 0.58, 0.54), 0.6),
		"wood_floor": _flat_mat(Color(0.55, 0.4, 0.26), 0.7), "tile": _flat_mat(Color(0.8, 0.82, 0.8), 0.4),
		"tile_dark": _flat_mat(Color(0.36, 0.4, 0.42), 0.5), "wood": _flat_mat(Color(0.46, 0.32, 0.2), 0.7),
		"fabric": _flat_mat(Color(0.3, 0.4, 0.36), 0.95), "white": _flat_mat(Color(0.92, 0.92, 0.9), 0.4),
		"metal": _flat_mat(Color(0.5, 0.52, 0.54), 0.5), "dark": _flat_mat(Color(0.12, 0.12, 0.13), 0.5),
		"bedding": _flat_mat(Color(0.82, 0.78, 0.68), 0.95), "cardboard": _flat_mat(Color(0.62, 0.48, 0.32), 0.9),
		"plank": _flat_mat(Color(0.5, 0.4, 0.28), 0.9), "water": _flat_mat(Color(0.55, 0.7, 0.85), 0.2),
		"plant": _flat_mat(Color(0.22, 0.45, 0.2), 0.9), "pot": _flat_mat(Color(0.6, 0.32, 0.2), 0.8),
		"board": _flat_mat(Color(0.95, 0.95, 0.93), 0.3), "plastic": _flat_mat(Color(0.2, 0.45, 0.7), 0.6),
	}
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_color = Color(0.62, 0.68, 0.74)
	mats["window"] = glass
	SurfaceTextures.upgrade_interior(mats)   # concrete and terrazzo with photo textures (WP-132)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(1.0, 0.85, 0.6)
	mats["lantern"] = glow
	for k in [shell, furn, deco]:
		for n in mats:
			k.set_material(n, mats[n])
	HomeKit.clothe([shell, furn, deco], level(1), SH, GROUND)
	home = HomeKit.new(furn, deco, 135)
	stair = HomeKit.new(furn, deco, 136)
	chou = HomeKit.new(furn, deco, 137)
#endregion


#region Core, slabs, lobby
func _core_and_slabs() -> void:
	shell.box("terrazzo", Vector3((X_IN + X_OUT) * 0.5, GROUND - 0.1, (Z_IN + Z_END) * 0.5), Vector3(X_OUT - X_IN, 0.2, Z_END - Z_IN))
	for k in range(1, STOREYS):
		var y := level(k) - SLAB * 0.5
		shell.box("concrete", Vector3((X_IN + CX0 - 0.2) * 0.5, y, (Z_IN + Z_END) * 0.5), Vector3(CX0 - 0.2 - X_IN, SLAB, Z_END - Z_IN))
		shell.box("concrete", Vector3((CX1 + 0.2 + X_OUT) * 0.5, y, (Z_IN + Z_END) * 0.5), Vector3(X_OUT - CX1 - 0.2, SLAB, Z_END - Z_IN))
		shell.box("terrazzo", Vector3((CX0 + CX1) * 0.5, y, (Z_IN + LZ) * 0.5), Vector3(CX1 - CX0 + 0.4, SLAB, LZ - Z_IN))
		shell.box("concrete", Vector3((CX0 + CX1) * 0.5, y, (CZ1 + 0.03 + Z_END) * 0.5), Vector3(CX1 - CX0 + 0.4, SLAB, Z_END - CZ1 - 0.03))   # its edge behind the wall's face (it flickered)
	for k in STOREYS:
		var y0 := level(k)
		var y1 := level(k + 1)
		if k < STOREYS - 1:
			var mid := (y0 + y1) * 0.5
			InteriorKit.flight(self, deco, "terrazzo", Vector3(CX0 + 0.75, y0, LZ), Vector3(CX0 + 0.75, mid, FZ), 1.5)
			InteriorKit.flight(self, deco, "terrazzo", Vector3(CX1 - 0.75, mid, FZ), Vector3(CX1 - 0.75, y1, LZ), 1.5)
			shell.box("terrazzo", Vector3((CX0 + CX1) * 0.5, mid - SLAB * 0.5, (FZ + CZ1) * 0.5), Vector3(CX1 - CX0, SLAB, CZ1 - FZ))
			shell.box("plaster_dirty", Vector3(SPINE, (y0 + y1 - InteriorKit.TOP_GAP) * 0.5, (LZ + FZ) * 0.5), Vector3(0.2, y1 - InteriorKit.TOP_GAP - y0, FZ - LZ))
		else:
			# 4F: railing over the stairwell (no flight continues up).
			shell.box("metal", Vector3((CX0 + SPINE - 0.1) * 0.5, y0 + 0.525, LZ), Vector3(SPINE - 0.1 - CX0, 1.05, 0.06))
			shell.box("plaster_dirty", Vector3(SPINE, y0 + 0.525, (LZ + FZ) * 0.5), Vector3(0.2, 1.05, FZ - LZ))
		var west_ops := [[0.25, 1.45, 2.3]] if k == 0 else []
		var east_ops := [[0.25, 1.25, 2.1]] if k in [STOREY, CHOU_STOREY] else []
		InteriorKit.wall(shell, "plaster_dirty", Vector2(CX0 - 0.1, Z_IN), Vector2(CX0 - 0.1, CZ1), y0, y1 - InteriorKit.TOP_GAP, 0.2, west_ops)
		InteriorKit.wall(shell, "plaster_dirty", Vector2(CX1 + 0.1, Z_IN), Vector2(CX1 + 0.1, CZ1), y0, y1 - InteriorKit.TOP_GAP, 0.2, east_ops)
		InteriorKit.wall(shell, "plaster_dirty", Vector2(CX0 - 0.1, CZ1 + 0.1), Vector2(CX1 + 0.1, CZ1 + 0.1), y0, y1 - InteriorKit.TOP_GAP, 0.2)   # ends inside the side walls (WP-140)
		InteriorKit.wall(shell, "plaster", Vector2(CX0 - 0.1, CZ1), Vector2(CX0 - 0.1, Z_END), y0, y1 - InteriorKit.TOP_GAP, 0.2)
		InteriorKit.wall(shell, "plaster", Vector2(CX1 + 0.1, CZ1), Vector2(CX1 + 0.1, Z_END), y0, y1 - InteriorKit.TOP_GAP, 0.2)
		InteriorKit.wall(shell, "plaster", Vector2(X_IN, Z_END + 0.1), Vector2(X_OUT, Z_END + 0.1), y0, y1 - InteriorKit.TOP_GAP, 0.2)
		# Barricaded flat doors on 2F/3F (both sides) and the west flat on 4F: planks over a door leaf.
		if k > 0:
			for side : float in ([-1.0, 1.0] if k < CHOU_STOREY else [-1.0]):
				stair.boarded_door(Vector3((CX0 if side < 0 else CX1) - side * 0.03, y0, Z_IN + 0.75), Vector3(-side, 0, 0), HomeKit.DOORS[(k * 2 + int(side > 0)) % 5])
			stair.street.part("switch_wall", Transform3D(Basis(Vector3.UP, 0.0), Vector3(CX0 + 1.5, y0, Z_IN + 0.004)), Color.WHITE, -0.4)
			if k == 1:
				stair.street.part("gas", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(CX0 + 0.2, y0, LZ - 0.35)), Color.WHITE, -0.4)
		var l := OmniLight3D.new()
		l.light_color = Color(0.8, 0.85, 0.9)
		l.light_energy = 0.35
		l.omni_range = 5.0
		l.position = Vector3((CX0 + CX1) * 0.5, y0 + 2.4, (Z_IN + LZ) * 0.5)
		add_child(l)


func _lobby() -> void:
	# The front walls from inside (the shell's own face is the street's tiles).
	deco.box("plaster_dirty", Vector3((CX0 + CX1) * 0.5, (GROUND + level(STOREYS)) * 0.5, Z_IN + 0.004), Vector3(CX1 - CX0, level(STOREYS) - GROUND, 0.008))
	var top := level(1) - SLAB
	for w : Array in [[Z_IN, 159.4, GROUND, top], [160.6, Z_END, GROUND, top], [159.4, 160.6, GROUND + 2.2, top]]:
		deco.box("plaster_dirty", Vector3(X_IN + 0.004, (float(w[2]) + float(w[3])) * 0.5, (float(w[0]) + float(w[1])) * 0.5), Vector3(0.008, float(w[3]) - float(w[2]), float(w[1]) - float(w[0])))
	deco.box("plaster_dirty", Vector3((X_IN + CX0 - 0.2) * 0.5, (GROUND + top) * 0.5, Z_IN + 0.004), Vector3(CX0 - 0.2 - X_IN, top - GROUND, 0.008))
	# Street door in the west facade opening (z 159.4..160.6); swings into the lobby.
	var street := InteriorKit.door(Vector3(-33.875, GROUND, 159.4), 1.2, 2.2, 0.0, 90.0, _flat_mat(Color(0.3, 0.33, 0.35), 0.5))
	street.name = "StreetDoor"
	add_child(street)
	doors["street"] = street
	InteriorKit.iron(street, true)
	HomeKit.hang_door(street, 1.2, 2.2, Color(0.34, 0.40, 0.42))
	stair.street.part("mailboxes", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-30.62, GROUND + 1.0, 163.4)), Color.WHITE, -0.4)
	stair.street.part("noticeboard", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-30.62, GROUND + 1.55, 165.6)), Color.WHITE, -0.4)
	stair.street.part("bicycle", Transform3D(Basis(Vector3.UP, 0.12), Vector3(-32.4, GROUND, 166.5)), Color(0.30, 0.44, 0.52), -0.5)
	stair.street.part("litter_paper", Transform3D(Basis.IDENTITY, Vector3(-32.0, GROUND, 162.4)), Color.WHITE, -0.4)
	stair.street.part("litter_bag", Transform3D(Basis.IDENTITY, Vector3(-33.2, GROUND, 165.4)), Color.WHITE, -0.4)
	var l := OmniLight3D.new()
	l.light_color = Color(0.75, 0.8, 0.9)
	l.light_energy = 0.3
	l.omni_range = 7.0
	l.position = Vector3(-32.2, GROUND + 2.4, 160.0)
	add_child(l)
#endregion


#region The safehouse flat
func _box(kit: MeshKit, key: String, u: float, v: float, y: float, du: float, h: float, dv: float) -> void:
	var y0 := level(STOREY)
	kit.box(key, Vector3(UNIT_X + u, y0 + y + h * 0.5, Z_IN + v), Vector3(du, h, dv))


func _flat() -> void:
	var y0 := level(STOREY)
	var y1 := level(STOREY + 1)
	var mid := 3.2 + (W - 3.2) * 0.5
	home.begin(Vector3(UNIT_X, y0, Z_IN), 1.0, W, D, y1 - y0, 0)
	# Partitions: hall and kitchen | living, hall | kitchen, kitchen | bathroom | storage, balcony | living
	# (wide glass doors), living | bedrooms, bedroom | bedroom.
	home.partitions(shell, [
		[3.2, 0.0, 3.2, 6.6, [[1.7, 2.7, 2.1], [4.0, 5.2, 2.1]]],
		[0.0, 3.0, 3.2, 3.0, [[1.0, 2.0, 2.1]]],
		[0.0, 6.6, 3.2, 6.6, [[1.1, 1.9, 2.1]]],
		[0.0, 9.0, 3.2, 9.0, []],
		[3.2, 6.6, 3.2, D, [[3.0, 3.8, 2.1]]],
		[3.2, 1.4, W, 1.4, [[0.8, 8.0, 2.3]]],
		[3.2, 6.0, W, 6.0, [[0.8, 1.7, 2.1], [mid - 3.2 + 0.8, mid - 3.2 + 1.7, 2.1]]],
		[mid, 6.0, mid, D, []],
	], y1)
	home.linings(false)
	home.hall_and_kitchen()
	home.bathroom()
	home.storage()
	# Front door with the bolt on its inside face (+X when closed).
	var door := InteriorKit.door(Vector3(CX1 + 0.1, y0, Z_IN + 0.25), 1.0, 2.1, 0.0, 90.0, _flat_mat(Color(0.42, 0.25, 0.16), 0.6))
	door.name = "SafehouseDoor"
	HomeKit.hang_door(door, 1.0, 2.1, HomeKit.DOORS[0])
	door.breakable = false   # the safehouse stays safe (WP-010): infected cannot break in, nobody forces the bolt
	door.forceable = false
	door.interaction_text_when_locked = "Bolted"
	door.key_hint = SafehouseLock.LOCKED_HINT
	add_child(door)
	doors["flat"] = door
	InteriorKit.iron(door)
	lock = SafehouseLock.new()
	lock.name = "Bolt"
	lock.door = door
	lock.collision_layer = 3
	lock.position = Vector3(0.06, 1.05, 0.85)
	var lk := MeshKit.new()
	lk.set_material("m", _flat_mat(Color(0.75, 0.7, 0.5), 0.3))
	lk.box("m", Vector3.ZERO, Vector3(0.05, 0.08, 0.14))
	var lmi := MeshInstance3D.new()
	lmi.mesh = lk.commit()
	lock.add_child(lmi)
	var lcs := CollisionShape3D.new()
	var lbs := BoxShape3D.new()
	lbs.size = Vector3(0.08, 0.14, 0.2)
	lcs.shape = lbs
	lock.add_child(lcs)
	lock.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	door.add_child(lock)
	# The kitchen's fridge is one of the player's stores.
	var fridge := (load(InteriorKit.CONTAINERS % "fridge") as PackedScene).instantiate() as LootContainer
	fridge.persistent_storage = true
	fridge.noise_radius = 0.0
	fridge.container_id = "safehouse/fridge"
	fridge.inventory_name = "Fridge"
	fridge.name = "safehouse_fridge"
	fridge.position = flat_point(0.4, 6.15)
	fridge.rotation.y = atan2(1.0, 0.0)
	add_child(fridge)
	storage.append(fridge)
	# Living room: sofa facing the balcony, coffee table with a lantern, storage chest, map whiteboard.
	# The sofa sits between the two bedroom doorways (WP-136: it stood in front of bedroom 2's).
	var mid_ := 3.2 + (W - 3.2) * 0.5
	var lc := (5.2 + mid_ + 0.5) * 0.5
	home.living(lc, mid_)
	home.thing("tv_home", 12.9, 1.72, Vector2(0, 1))
	home.thing("rug_home", 12.4, 3.35, Vector2(0, 1), 0.0, HomeKit.CUSHIONS[4])
	home.thing("fan_floor", 10.7, 1.95, Vector2(0.5, 1))
	home.thing("pictures", 3.27, 3.35, Vector2(1, 0), 1.72)
	var chest := (load("res://game/world/safehouse/storage_chest.tscn") as PackedScene).instantiate() as LootContainer
	chest.container_id = "safehouse/storage"
	chest.name = "safehouse_storage"
	chest.position = flat_point(W - 0.4, 4.4)
	chest.rotation.y = atan2(-1.0, 0.0)
	add_child(chest)
	storage.append(chest)
	_whiteboard(flat_point(6.0, 5.93, 1.6))
	# Bedroom 1: the bed that saves. Bedroom 2: mattress, boxes.
	var b1 := 3.2 + (mid - 3.2) * 0.5
	var b2 := mid + (W - mid) * 0.5
	bed = SafehouseBed.new()
	bed.name = "Bed"
	bed.door = doors.get("flat")   # sleep needs it bolted (WP-044)
	bed.collision_layer = 3
	bed.position = flat_point(b1, D - 1.05)
	var bmi := StreetKit.single("bed_home", HomeKit.QUILTS[0], -0.2)
	bmi.name = "Look"
	bmi.rotation.y = PI   # its head at the back wall
	bed.add_child(bmi)
	var bcs := CollisionShape3D.new()
	var bbs := BoxShape3D.new()
	bbs.size = Vector3(1.5, 0.6, 2.0)
	bcs.shape = bbs
	bcs.position = Vector3(0, 0.3, 0)
	bed.add_child(bcs)
	bed.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	add_child(bed)
	home.bedrooms(mid)
	home.thing("bed_floor", b2, D - 1.1, Vector2(0, -1), 0.0, Color(0.62, 0.60, 0.54))
	home.thing("bookcase", b2 - 1.95, D - 0.24, Vector2(0, -1))
	home.thing("clothes_heap", b2 + 1.3, D - 2.7, Vector2(-0.4, -1), 0.0, Color(0.52, 0.30, 0.28))
	home.thing("boxes_home", W - 0.42, 7.75, Vector2(-1, 0))
	home.thing("pictures", b1 + 1.9, D - 0.01, Vector2(0, -1), 1.62)
	# Balcony: a chair facing the tower between the two places to build on, plants at the rail, the washing machine and the heater.
	home.plate("tile_dark", 3.2, 0.0, W, 1.4)
	home.plate(home.paint, 3.2, 0.0, W, 1.4, home.high - 0.012)
	home.thing("chair_garden", 12.6, 0.80, Vector2(0.15, -1), 0.0, Color(0.20, 0.36, 0.60))
	home.thing("pots_row", 6.4, 0.32, Vector2(0, 1))   # (Zhen first stands at u 9)
	home.thing("washer_home", 3.68, 0.48, Vector2(1, 0))
	home.thing("heater_gas", 3.62, 1.33, Vector2(0, -1))
	# Battery lanterns (warm light): the only lit flat in the block.
	for p in [Vector3(lc + 0.12, 4.12, 0.412), Vector3(b1 + 1.0, D - 2.3, 0.0), Vector3(1.88, 4.98, 0.75)]:
		_box(deco, "lantern", p.x, p.y, p.z + 0.06, 0.075, 0.11, 0.075)   # what glows inside it
		home.thing("lantern_camp", p.x, p.y, Vector2(0.3, 1), p.z)
		var l := OmniLight3D.new()
		l.name = "Lantern"
		l.light_color = Color(1.0, 0.78, 0.5)
		l.light_energy = 0.9
		l.omni_range = 6.5
		l.position = flat_point(p.x, p.y, p.z + 0.5)
		add_child(l)
		lanterns.append(l)
	# The emergency torch, over the shoe cabinet by the front door (WP-246); he is told of it from the first morning on.
	TorchHook.put(self, "flat", flat_point(0.0, 2.05, 1.48), PI * 0.5, "a1_fever_done")
	# Workbench (WP-045): crafting with the flat's storage.
	workbench = Workbench.new()
	workbench.name = "Workbench"
	workbench.collision_layer = 3
	workbench.position = flat_point(W - 0.35, 2.45)   # WP-136: was through the balcony wall
	workbench.rotation.y = PI * 0.5   # long side along the east wall
	var wmi := StreetKit.single("workbench_home", Color.WHITE, -0.3)
	wmi.name = "Look"
	wmi.rotation.y = PI   # its front to the room
	workbench.add_child(wmi)
	var wcs := CollisionShape3D.new()
	var wbs := BoxShape3D.new()
	wbs.size = Vector3(1.4, 0.92, 0.6)
	wcs.shape = wbs
	wcs.position = Vector3(0, 0.46, 0)
	workbench.add_child(wcs)
	workbench.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	workbench.storages = storage
	add_child(workbench)
	# Safe zone over the whole flat, balcony included.
	safe_zone = SafeZone.new()
	safe_zone.name = "SafeZone"
	safe_zone.setup(AABB(Vector3(UNIT_X, y0 - 0.2, Z_IN), Vector3(W, SH + 0.2, D)))
	add_child(safe_zone)
	# Upgrades built from materials (WP-046): rain collector, generator and lights, barricades, medical station.
	upgrades = SafehouseUpgrades.new()
	upgrades.name = "Upgrades"
	upgrades.interior = self
	add_child(upgrades)
	# The companions living here, their roles and food (WP-054); the whiteboard is its board.
	household = Household.new()
	household.name = "Household"
	household.interior = self
	add_child(household)
	_ways_indoors()


## A point in Mrs. Chou's room.
func chou_point(u: float, v: float, y := 0.0) -> Vector3:
	return Vector3(UNIT_X + u, level(CHOU_STOREY) + y, Z_IN + v)


## Mrs. Chou's front room: a table, two chairs, a sofa in the corner, the altar, everything as she left it. Its door is the story's (side_cat.gd).
func _chou() -> void:
	var y0 := level(CHOU_STOREY)
	chou.begin(Vector3(UNIT_X, y0, Z_IN), 1.0, CHOU.x, CHOU.y, SH - SLAB, 3)
	chou.partitions(shell, [[CHOU.x + 0.06, 0.0, CHOU.x + 0.06, CHOU.y + 0.12, []], [0.0, CHOU.y + 0.06, CHOU.x + 0.12, CHOU.y + 0.06, []]], level(CHOU_STOREY + 1) - SLAB)
	chou.plate("wood_floor", 0.0, 0.0, CHOU.x, CHOU.y)
	chou.plate(chou.paint, 0.0, 0.0, CHOU.x, CHOU.y, chou.high - 0.012)
	for f : Array in [[0.0, 0.0, 0.0, 0.25, 0.0, Vector2(1, 0)], [0.0, 1.25, 0.0, CHOU.y, 0.0, Vector2(1, 0)], [0.0, 0.25, 0.0, 1.25, 2.1, Vector2(1, 0)], [0.0, 0.0, CHOU.x, 0.0, 0.0, Vector2(0, 1)]]:
		chou.facing(chou.paint, f[0], f[1], f[2], f[3], f[4], chou.high, f[5], 0.004)
	chou.frame(false, CX1 + 0.1, Z_IN + 0.25, Z_IN + 1.25, y0, 2.1, 0.2)
	var b : Rect2 = XinyiSouthBuilder.BUILDINGS["safehouse"].rect
	var cn := int(b.size.x / 3.5)
	for k in cn:
		var t := b.position.x + (k + 0.5) * b.size.x / cn
		if t > UNIT_X + 0.8 and t + 0.7 < UNIT_X + CHOU.x:
			chou.window(shell, Vector3(t, y0 + 1.5, Z_IN + 0.014), false, Vector3.BACK)
	chou.thing("table_home", CHOU_TABLE.x, CHOU_TABLE.y, Vector2(0, 1))
	chou.thing("chair_wood", CHOU_CHAIR.x, CHOU_CHAIR.y, Vector2(1, 0), 0.0, HomeKit.CUSHIONS[4])
	chou.thing("chair_wood", CHOU_TABLE.x + 0.15, CHOU_TABLE.y + 0.72, Vector2(-0.1, -1), 0.0, HomeKit.CUSHIONS[4])
	chou.thing("chair_wood", CHOU_SEAT.x, CHOU_SEAT.y, Vector2(-1, -0.5), 0.0, HomeKit.CUSHIONS[0])
	chou.thing("rug_home", 3.4, 2.7, Vector2(0, 1), 0.0, HomeKit.CUSHIONS[2])
	chou.thing("tv_home", CHOU.x - 0.24, 1.7, Vector2(-1, 0))
	chou.thing("bookcase", 1.0, CHOU.y - 0.22, Vector2(0, -1))
	chou.thing("shrine_home", 3.3, CHOU.y - 0.01, Vector2(0, -1))
	chou.thing("sofa_home", 3.3, CHOU.y - 0.42, Vector2(0, -1), 0.0, HomeKit.CUSHIONS[1])
	chou.thing("calendar", 0.012, 1.9, Vector2(1, 0), 1.55)
	chou.thing("pictures", CHOU.x - 0.012, 3.6, Vector2(-1, 0), 1.62)
	chou.lamp(CHOU_TABLE.x, CHOU_TABLE.y)
	var door := InteriorKit.door(Vector3(CX1 + 0.1, y0, Z_IN + 0.25), 1.0, 2.1, 0.0, 90.0, _flat_mat(Color(0.36, 0.22, 0.18), 0.6))
	door.name = "ChouDoor"
	HomeKit.hang_door(door, 1.0, 2.1, HomeKit.DOORS[3])
	door.breakable = false
	door.forceable = false
	door.is_locked = true   # nobody answers; Ah-Hui sends Zhen (side_cat)
	door.interaction_text_when_locked = "Mrs. Chou, 3F: nobody answers"
	add_child(door)
	doors["chou"] = door
	InteriorKit.iron(door)
	var moon := OmniLight3D.new()   # what comes in at the window
	moon.name = "ChouLight"
	moon.light_color = Color(0.62, 0.72, 0.95)
	moon.light_energy = 0.55
	moon.omni_range = 6.0
	moon.position = chou_point(3.6, 0.9, 1.9)
	add_child(moon)


## The kitchen's doorways are too narrow for the district's navmesh (its agents are of the street's size): the hall, the kitchen and the living room
## were three islands, and whoever lived here could not get to the table (WP-213). A strip of its own joins them.
func _ways_indoors() -> void:
	var nav := NavigationRegion3D.new()
	nav.name = "KitchenWay"
	var m := NavigationMesh.new()
	var at : Array[Vector2] = []
	var verts := PackedVector3Array()
	# [u0, v0, u1, v1]: neighbours share their corners.
	for q : Array in [[1.3, 2.6, 1.7, 3.4], [1.3, 3.4, 1.7, 3.85], [1.7, 3.4, 2.45, 3.85], [2.45, 3.4, 2.85, 3.85], [2.45, 3.85, 2.85, 4.4], [2.45, 4.4, 2.85, 4.8], [2.45, 4.8, 2.85, 6.2],
			[2.85, 4.4, 3.45, 4.8]]:
		var poly := PackedInt32Array()
		for c : Vector2 in [Vector2(q[0], q[1]), Vector2(q[2], q[1]), Vector2(q[2], q[3]), Vector2(q[0], q[3])]:
			var i := at.find(c)
			if i < 0:
				i = at.size()
				at.append(c)
				verts.append(flat_point(c.x, c.y, 0.35))
			poly.append(i)
		m.vertices = verts
		m.add_polygon(poly)
	nav.navigation_mesh = m
	add_child(nav)
	for w : Array in [[Vector2(1.5, 2.8), Vector2(1.5, 1.9)], [Vector2(3.3, 4.6), Vector2(4.5, 4.4)]]:
		var l := NavigationLink3D.new()
		l.start_position = flat_point(w[0].x, w[0].y, 0.35)
		l.end_position = flat_point(w[1].x, w[1].y, 0.35)
		add_child(l)


## Map whiteboard placeholder on the living-room wall (front faces north, -Z).
func _whiteboard(c: Vector3) -> void:
	home.thing("whiteboard", c.x - UNIT_X, c.z - Z_IN + 0.012, Vector2(0, -1), c.y - level(STOREY))
	var lines := [
		["XINYI SOUTH", Vector2(0, 0.42), 40],
		["N: Xinyi Rd + Taipei 101", Vector2(0, 0.24), 26],
		["Lane A: FamiWay (east side)", Vector2(0, 0.08), 26],
		["Clinic: Xinyi Rd, key upstairs", Vector2(0, -0.08), 26],
		["Apartments: Lane B, 3 flats locked", Vector2(0, -0.24), 26],
		["Stay off the main road", Vector2(0, -0.42), 26],
	]
	for ln in lines:
		var label := Label3D.new()
		label.text = ln[0]
		label.font_size = ln[2]
		label.pixel_size = 0.0025
		label.modulate = Color(0.12, 0.2, 0.55) if ln[2] < 40 else Color(0.6, 0.1, 0.1)
		label.outline_size = 0
		label.shaded = true
		label.position = c + Vector3(ln[1].x, ln[1].y, -0.012)
		label.rotation.y = PI
		add_child(label)
	var title := get_child(get_child_count() - lines.size()) as Label3D
	title.name = "MapBoard"
	# WP-118 stage 2 (D-163): the board is the safehouse's route map: fast travel to claimed outposts.
	var rm := RouteMap.new()
	rm.name = "RouteMap"
	rm.drawn = false
	rm.size = Vector3(2.0, 1.1, 0.04)
	rm.position = c + Vector3(0, 0, -0.09)   # its box in front of the board, clear of the wall (found by the 0150 QA)
	add_child(rm)
#endregion


#region Linings and windows
func _linings_and_windows() -> void:
	var y0 := level(STOREY)
	var y1 := level(STOREY + 1)
	# North facade inside the flat: full height west of the balcony opening, below the railing in front of it.
	var open_x : float = XinyiSouthBuilder.BUILDINGS["safehouse"].openings[0].t0
	deco.box(home.paint, Vector3((UNIT_X + open_x) * 0.5, (y0 + y1) * 0.5, Z_IN + 0.004), Vector3(open_x - UNIT_X, y1 - y0, 0.008))
	deco.box(home.paint, Vector3((open_x + X_OUT) * 0.5, y0 + 0.5, Z_IN + 0.004), Vector3(X_OUT - open_x, 1.0, 0.008))
	# Rail cap on the balcony parapet.
	shell.box("metal", Vector3((open_x + X_OUT) * 0.5, y0 + 1.03, Z_IN - 0.125), Vector3(X_OUT - open_x, 0.06, 0.3))
	var r : Rect2 = XinyiSouthBuilder.BUILDINGS["safehouse"].rect
	var cn := int(r.size.x / 3.5)
	for k in cn:
		var t := r.position.x + (k + 0.5) * r.size.x / cn
		if t > UNIT_X + 0.8 and t + 0.7 < open_x:
			home.window(shell, Vector3(t, y0 + 1.5, Z_IN + 0.014), false, Vector3.BACK)
	var ce := int(r.size.y / 3.5)
	for k in ce:
		var t := r.position.y + (k + 0.5) * r.size.y / ce
		if t > Z_IN + 0.8 and t < Z_END - 0.8:
			home.window(shell, Vector3(X_OUT - 0.014, y0 + 1.5, t), true, Vector3.LEFT)
#endregion
