class_name YongheTown
extends Node3D
## WP-077 stage 1 (D-129): Yonghe, built out west from the WP-063 landing at the foot of the Fuhe Bridge.
## - Yonghe Road runs on west from the landing to a crossroads with Zhulin Road (竹林路, north-south).
## - Walk-up rows on the four corners: four to six storeys in tile and plaster, iron window cages, air
##   conditioners, water tanks on the roofs; scooters along the fronts; cars left on the roads; lamp posts.
## - Shops open behind rolled-up shutters, with loot: a breakfast shop and a pharmacy on Yonghe Road, a
##   traditional grocery (柑仔店) on the corner, an incense and joss-paper shop by the temple lane, a hardware
##   store and a fireworks shop on Yonghe Road's south side, a produce shop in the market lane.
## - The Fu'an Temple (福安宮) quarter, home of the Temple Watch (WP-078): a paifang over the temple lane off
##   Zhulin Road; the Watch's barricade across the lane with a gate; the plaza with the great censer, the
##   joss-paper furnace, a banyan, lantern strings, two fireworks hives (炮城, for Beehive Blast) and the
##   Watch's camp; the opera stage facing the temple; the main hall on its platform (altar, deities, offering
##   table) with its swallowtail roof; two wings; the market lane, barricaded at Yonghe Road. No infected
##   inside the walls.
## - A parking lot behind Zhulin Road. Zhulin Road ends north in a jam and a hoarding, and runs on south to the
##   school, the hospital and Honglu Mountain (stage 3, ZhongheSouth, D-131); Yonghe Road runs on west into the
##   Zhonghe industrial park (stage 2, ZhongheIndustrial, D-130).
## Built at runtime with MeshKit and the Taipei 101 materials. Its collision goes under the landing's
## navigation region ([member nav_root]), so one bake covers the landing and the town; its infected zones
## join the landing's population. x east (the bridge), z south..north, ground at y 0.

const G := 0.0
const GF := 3.6                                        # ground-floor height
const ST := 3.0                                        # upper storeys
const ROOM_D := 8.0                                    # an open shop's depth
const AREA := Rect2(-296.0, -72.0, 154.0, 160.0)       # x -296..-142, z -72..88
const ZHULIN := Rect2(-158.0, -70.2, 12.0, 140.4)      # Zhulin Road's asphalt, x -158..-146
const YONGHE_W := Rect2(-294.0, -8.0, 136.0, 16.0)     # Yonghe Road west of the landing, x -294..-158
const MARKET_LANE := Rect2(-262.0, 12.0, 6.0, 18.0)    # x -262..-256, z 12..30
const PLAZA := Rect2(-262.0, 30.0, 64.0, 32.0)         # x -262..-198, z 30..62
const TEMPLE_LANE := Rect2(-198.0, 44.0, 34.0, 8.0)    # x -198..-164, z 44..52
const PLATFORM := Rect2(-245.0, 63.0, 30.0, 22.0)      # the hall's stone platform, x -245..-215, z 63..85
const PH := 0.45                                       # its height (three steps of 0.15 at the front)
const HALL := Rect2(-242.0, 69.0, 24.0, 13.0)          # the hall's walls, x -242..-218, z 69..82
const PORCH_Z := 66.2                                  # the porch columns
const HALL_H := 7.0
const DOOR := Vector2(-231.6, -228.4)                  # the main door (open), 3.2 m wide
const ROOF_RISE := 5.2                                 # eaves to ridge: steep enough to read from the plaza
const DOOR_H := 3.8
const WINGS := [Rect2(-262.0, 64.0, 17.0, 22.0), Rect2(-215.0, 64.0, 17.0, 22.0)]   # behind a 2 m porch
const WING_H := 4.5
const BACK_WALL_Z := 86.0
const STAGE := Rect2(-238.0, 30.0, 24.0, 7.0)          # the opera stage, facing the temple
const STAGE_H := 1.4
const STAGE_STAIR := Rect2(-241.0, 33.6, 3.0, 2.4)     # seven steps up its west side, in front of its wing
const CENSER := Vector3(-230.0, G, 57.0)
const FURNACE := Vector3(-205.0, G, 57.5)
const BANYAN := Vector3(-253.0, G, 53.0)
const CAMP := Rect2(-255.0, 33.0, 10.0, 8.0)
const RACKS := [Vector3(-244.0, G, 47.0), Vector3(-216.0, G, 47.0)]
const BARRICADE_X := -186.0
const GATE := Vector2(46.8, 49.2)                      # the gap in the Watch's barricade (z)
const PAIFANG_X := -165.0
const ALTAR := Vector3(-182.6, G, 51.3)                # the Watch's altar for strangers, outside the gate (WP-078)
const STALL := Vector3(-260.6, G, 36.0)                # the Watch's quartermaster's table, by the market lane (WP-078)
const LOT := Rect2(-296.0, -72.0, 104.0, 40.0)         # the parking lot, x -296..-192, z -72..-32
## WP-124 stage 2 (D-208): a FamiWay from the store kit (the suburban variant) at the lot's west end, its back to
## the lot's west wall, facing east down the aisle between the rows; its bays in front.
const STORE_LAYOUT := "res://game/world/stores/layouts/famiway_suburban.tres"
const STORE_FRONT := Vector3(-283.6, G, -52.0)
const DRIVEWAY := Vector2(-58.0, -50.0)                # the lot's way in off Zhulin Road (z)
const END_Z := 70.2                                    # Zhulin Road's jams, north and south (and the landing's hoardings)
const WEST_END_X := -294.0
const SIGNAGE := "res://game/world/regions/new_taipei/yonghe/yonghe_signage.json"
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const DETAIL_RANGE := 400.0   # one mesh for the town: measured from its middle, so it stays drawn from the bridge

## Rows of plots: [axis (0: the plots run along x and the face is a z; 1: along z, the face an x), face, back,
## out (the facade's normal along the face's axis), plots [a0, a1, storeys, facade, kind]]. Kinds: closed
## (shutter), gate (a walk-up's iron gate), plain (windows, no shop), blank (built against something), or an
## open shop: breakfast, pharmacy, grocery, incense, produce, hardware, fireworks.
const ROWS := [
	[0, 12.0, 30.0, -1.0, [   # Yonghe Road's north side, west of the market lane
		[-256.0, -246.0, 5, "xs_tile_cream", "closed"], [-246.0, -236.0, 4, "xs_plaster", "breakfast"],
		[-236.0, -226.0, 5, "xs_tile_red", "gate"], [-226.0, -214.0, 6, "xs_mosaic", "pharmacy"],
		[-214.0, -206.0, 5, "xs_plaster", "closed"], [-206.0, -198.0, 4, "xs_tile_cream", "gate"]]],
	[1, -164.0, -198.0, 1.0, [   # Zhulin Road's west side, north of Yonghe Road (the temple lane at z 44..52)
		[12.0, 24.0, 5, "xs_tile_red", "grocery"], [24.0, 34.0, 4, "xs_plaster", "closed"],
		[34.0, 44.0, 5, "xs_tile_cream", "gate"], [52.0, 62.0, 4, "xs_mosaic", "incense"],
		[62.0, 70.0, 5, "xs_tile_red", "closed"], [70.0, 88.0, 6, "xs_plaster", "plain"]]],
	[1, -262.0, -296.0, 1.0, [   # facing the market lane and the plaza from the west
		[12.0, 21.0, 4, "xs_tile_red", "closed"], [21.0, 30.0, 5, "xs_tile_cream", "produce"],
		[30.0, 40.0, 4, "xs_mosaic", "gate"], [40.0, 51.0, 5, "xs_plaster", "closed"],
		[51.0, 64.0, 4, "xs_tile_red", "gate"], [64.0, 88.0, 5, "xs_tile_cream", "blank"]]],
	[0, -12.0, -32.0, 1.0, [   # Yonghe Road's south side
		[-296.0, -284.0, 4, "xs_tile_cream", "closed"], [-284.0, -272.0, 5, "xs_tile_red", "hardware"],
		[-272.0, -260.0, 4, "xs_plaster", "gate"], [-260.0, -248.0, 5, "xs_mosaic", "fireworks"],
		[-248.0, -236.0, 4, "xs_tile_red", "closed"], [-236.0, -224.0, 6, "xs_tile_cream", "gate"],
		[-224.0, -212.0, 5, "xs_plaster", "closed"], [-212.0, -200.0, 4, "xs_mosaic", "gate"],
		[-200.0, -188.0, 5, "xs_tile_red", "closed"], [-188.0, -176.0, 4, "xs_plaster", "gate"],
		[-176.0, -164.0, 5, "xs_tile_cream", "closed"]]],
	[1, -164.0, -192.0, 1.0, [   # Zhulin Road's west side, south of Yonghe Road (the lot's driveway at z -58..-50)
		[-72.0, -58.0, 4, "xs_tile_red", "closed"], [-50.0, -41.0, 5, "xs_tile_cream", "gate"],
		[-41.0, -32.0, 4, "xs_mosaic", "closed"]]],
]

## Cars on the roads: [position, rotation, paint, loot id or ""].
const CARS := [
	[Vector3(-200.0, G, -3.5), 0.2, "car_paint_white", "yonghe/car_0"], [Vector3(-238.0, G, 3.0), -0.15, "car_paint_silver", ""],
	[Vector3(-271.0, G, -2.0), 0.6, "car_paint_red", "yonghe/car_1"], [Vector3(-152.0, G, 30.0), 1.65, "car_paint_blue", ""],
	[Vector3(-150.5, G, -40.0), 1.45, "car_paint_white", "yonghe/car_2"], [Vector3(-153.0, G, 57.0), 1.35, "car_paint_silver", ""],
	# The jams at the roads' ends.
	[Vector3(-153.0, G, -66.5), 0.45, "car_paint_red", ""], [Vector3(-148.5, G, -64.0), 2.6, "car_paint_silver", ""],
	[Vector3(-154.0, G, 66.0), -0.5, "car_paint_white", ""], [Vector3(-148.0, G, 64.5), 2.9, "car_paint_blue", ""],
	[Vector3(-286.0, G, -5.0), 1.2, "car_paint_silver", ""]]

## Infected zones: [id, rect, count, respawn, variant].
const SPAWN_ZONES := [
	[&"yh_road_west", Rect2(-284.0, -7.0, 100.0, 14.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"yh_zhulin_north", Rect2(-157.0, 14.0, 10.0, 50.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"yh_zhulin_south", Rect2(-157.0, -64.0, 10.0, 50.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"yh_parking", Rect2(-276.0, -66.0, 70.0, 26.0), 3, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"yh_temple_gate", Rect2(-183.0, 45.0, 16.0, 6.0), 2, InfectedSpawnZone.Respawn.NEVER, "runner"],
	[&"yh_pharmacy", Rect2(-224.0, 6.0, 8.0, 0.0), 1, InfectedSpawnZone.Respawn.NEVER, ""],   # set from the room
]

## Points of interest (for free roam and the world map, WP-064): [id, label, player position, look at].
const POIS := [
	["nt_bridge_foot", "Yonghe – the foot of the Fuhe Bridge", Vector3(30.0, 1.0, 0.0), Vector3(-40.0, 1.0, 0.0)],
	["yh_crossroads", "Yonghe – Yonghe Rd and Zhulin Rd", Vector3(-140.0, 1.0, 4.0), Vector3(-200.0, 1.0, 0.0)],
	["yh_temple_gate", "Fu'an Temple – the Temple Watch's gate", Vector3(-176.0, 1.0, 48.0), Vector3(-186.0, 1.0, 48.0)],
	["yh_temple_plaza", "Fu'an Temple – the plaza", Vector3(-200.0, 1.0, 48.0), Vector3(-230.0, 2.0, 66.0)],
	["yh_temple_hall", "Fu'an Temple – the main hall", Vector3(-230.0, 1.45, 71.0), Vector3(-230.0, 2.0, 81.0)],
	["yh_market_lane", "Yonghe Market lane (inside the Watch's walls)", Vector3(-258.0, 1.0, 28.0), Vector3(-258.0, 1.0, 14.0)],
	["yh_pharmacy", "Yonghe – Chang-an Pharmacy", Vector3(-220.0, 1.0, 9.0), Vector3(-220.0, 1.0, 16.0)],
	["yh_hardware", "Yonghe – Yong-xing Hardware", Vector3(-278.0, 1.0, -9.0), Vector3(-278.0, 1.0, -16.0)],
	["yh_parking", "Yonghe – the parking lot off Zhulin Rd", Vector3(-170.0, 1.0, -54.0), Vector3(-230.0, 1.0, -54.0)],
]

## The landing's navigation geometry node: the town's collision is built under it (set before add_child).
var nav_root : Node3D
var geo : Node3D
var detail : Node3D
var shell := MeshKit.new()
var furn := MeshKit.new()
var _parked := []   # the scooters along the fronts (VehicleModels.scooters)
var deco := MeshKit.new()
var street : StreetKit             # the fronts, the temple's ornament, signs, wires, plants (WP-208)
var containers : Array[LootContainer] = []
## WP-124 stage 2: the FamiWay on the lot.
var store : StoreInstance
var zones : Array[InfectedSpawnZone] = []
var labels : Array[Label3D] = []
var lights : Array[OmniLight3D] = []
var plots : Array = []          # [axis, a0, a1, face, back, out, storeys, kind] (tests)
var rooms : Dictionary = {}     # kind -> [axis, a0, a1, face, out] of the open shops (tests, zones)
var cages := 0
var tanks := 0
var scooters := 0
var lanterns := 0
var _loot : Array = []          # [id, prefab, position, facing, table, label]
var _pharmacy_zone := Rect2()


func _ready() -> void:
	name = "YongheTown"
	add_to_group(&"yonghe_town")
	var mats := ["concrete", "concrete_dark", "terrazzo", "white_paint", "steel_brushed", "black_metal", "glass_clear",
		"wood_light", "wood_dark", "xs_tile_red", "xs_tile_cream", "xs_mosaic", "xs_plaster", "corrugated_red",
		"corrugated_blue", "corrugated_grey", "paving", "paving_dark", "fabric_red", "cloth_mid", "car_paint_red", "car_paint_white",
		"car_paint_blue", "car_paint_silver", "car_paint_yellow", "yellow_paint", "rubber", "granite_dark", "stone_grey",
		"ornament_gold", "ornament_bronze", "fabric_dark", "bark", "emissive_amber", "neighbour_tile_red"]
	T101Materials.apply(shell, mats)
	T101Materials.apply(furn, mats)
	deco.collide = false
	T101Materials.apply(deco, mats + ["asphalt", "road_marking", "road_marking_yellow", "neighbour_glass_silver", "frame_metal",
		"car_glass"])
	shell.set_material("paving", StreetKit.pavement())   # each shop laid its own tiles
	deco.set_material("stage_boards", StreetKit.pavement(Color(0.40, 0.30, 0.20), "plank", 3.0))   # WP-221
	deco.set_material("paving_dark", StreetKit.pavement(Color(0.30, 0.285, 0.26), "square", 6.0))   # the plaza's granite slabs
	for t in [["cage_white", Color(0.86, 0.86, 0.83)], ["cage_alu", Color(0.68, 0.7, 0.72)], ["cage_green", Color(0.16, 0.32, 0.22)],
			["cage_rust", Color(0.36, 0.2, 0.12)], ["pot", Color(0.55, 0.3, 0.2)], ["temple_red", Color(0.6, 0.09, 0.06)],
			["door_red", Color(0.5, 0.06, 0.05)], ["tile_orange", Color(0.86, 0.46, 0.14)], ["tile_green", Color(0.18, 0.42, 0.28)],
			["dragon_green", Color(0.1, 0.55, 0.35)], ["dragon_blue", Color(0.12, 0.35, 0.7)], ["sandbag", Color(0.55, 0.5, 0.36)],
			["tarp_blue", Color(0.14, 0.34, 0.68)], ["tarp_orange", Color(0.88, 0.45, 0.12)], ["barrel_blue", Color(0.1, 0.3, 0.65)],
			["fruit_orange", Color(0.95, 0.55, 0.1)], ["fruit_yellow", Color(0.92, 0.82, 0.2)], ["joss_gold", Color(0.85, 0.68, 0.25)],
			["hoarding", Color(0.2, 0.45, 0.3)], ["hoarding_white", Color(0.88, 0.88, 0.85)], ["cabbage", Color(0.45, 0.7, 0.3)],
			["bus_white", Color(0.9, 0.9, 0.88)]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.roughness = 0.65 if String(t[0]).begins_with("tile_") or String(t[0]).begins_with("dragon_") else 0.8
		for k in [shell, furn, deco]:
			k.set_material(t[0], m)
	var lantern := StandardMaterial3D.new()   # red paper lanterns, lit
	lantern.albedo_color = Color(0.85, 0.12, 0.08)
	lantern.emission_enabled = true
	lantern.emission = Color(0.9, 0.2, 0.08)
	lantern.emission_energy_multiplier = 0.6
	deco.set_material("lantern", lantern)
	geo = Node3D.new()
	geo.name = "YongheGeometry"
	(nav_root if nav_root else self).add_child(geo)
	detail = Node3D.new()
	detail.name = "Detail"
	add_child(detail)
	for k : MeshKit in [shell, furn, deco]:   # weathered concrete, corrugated sheet, the temple's red (WP-208)
		k.set_material("concrete", StreetKit.wall_material("raw", GF, ST, G))
		k.set_material("temple_red", StreetKit.wall_material("paint_temple", GF, ST, G))
		for c : String in ["red", "blue", "grey"]:
			k.set_material("corrugated_" + c, StreetKit.wall_material("tin_" + c, GF, ST, G))
		k.set_material("hoarding_white", StreetKit.wall_material("tin_cream", GF, ST, G))
	street = StreetKit.new(furn, 77)
	street.plates = "yh"
	street.ground = G
	street.gf = GF
	street.st = ST
	street.use_storeys()
	street.lit_share = 0.35
	street.homes_lit = 0.05          # the quarter has emptied; the Watch keeps the temple's lamps
	street.lanterns_lit = 0.85
	_ground()
	for i in ROWS.size():
		_row(i)
	_temple()
	_plaza()
	_stage()
	_market_lane()
	_gate()
	_lot()
	_streets()
	_ends()
	_signs()
	shell.build_into(geo, "Shell", true, 1)
	VehicleModels.scooters(self, _parked)
	furn.build_into(geo, "Furniture", true, 1)
	deco.build_into(detail, "Detail", false)
	street.build_into(self, "Street")
	cages = street.cages
	lanterns = (street.parts.get("lantern", []) as Array).size()
	VisibilityLimiter.attach(detail, DETAIL_RANGE)
	for c in _loot:
		containers.append(InteriorKit.container(geo, c[1], c[2], c[3], c[0], load("res://game/items/loot_tables/%s.tres" % c[4]), c[5]))
	# WP-117: the parcel locker at the Watch's camp, at the back by the stools, its doors to the camp.
	ParcelLocker.make(geo, "yonghe_camp", Vector3(CAMP.position.x + 6.5, G, CAMP.position.y + 0.3), Vector3(0, 0, 1))
	# WP-124 stage 2: the FamiWay on the lot (under the navigation geometry, so the bake covers it), facing east.
	store = StoreBuilder.build(load(STORE_LAYOUT), null, true)   # New Taipei is only ever seen in the outbreak
	store.name = "FamiWayYongheLot"
	store.transform = Transform3D(Basis(Vector3.UP, PI * 0.5), STORE_FRONT)
	geo.add_child(store)
	store.set_meta(&"district", "yonghe")
	StoreOutpost.attach(store)


## Adds the town's infected zones to [param pop] (the landing calls it once the population exists).
func add_zones_to(pop: Node) -> void:
	for z in SPAWN_ZONES:
		var zone := InfectedSpawnZone.new()
		zone.name = String(z[0])
		zone.zone_id = z[0]
		var r : Rect2 = _pharmacy_zone if z[0] == &"yh_pharmacy" else z[1]
		zone.size = Vector3(r.size.x, 3.0, r.size.y)
		zone.max_count = z[2]
		zone.respawn = z[3]
		if z[4] != "":
			zone.settings = load("res://game/characters/infected/variants/%s.tres" % z[4])
		pop.add_child(zone)
		zone.global_position = Vector3(r.get_center().x, G + 1.5, r.get_center().y)
		zones.append(zone)


## The walls the Temple Watch keeps (WP-078): the plaza, the market lane, the temple and the lane inside the
## barricade (x -198..-186).
static func inside_walls(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	return PLAZA.has_point(q) or MARKET_LANE.grow_side(SIDE_TOP, -1.4).has_point(q) \
		or Rect2(PLAZA.position.x, PLAZA.end.y, PLAZA.size.x, BACK_WALL_Z - PLAZA.end.y).has_point(q) \
		or Rect2(PLAZA.end.x, TEMPLE_LANE.position.y, BARRICADE_X - PLAZA.end.x, TEMPLE_LANE.size.y).has_point(q)


static func pois() -> Array[Dictionary]:
	var list : Array[Dictionary] = []
	for p in POIS:
		list.append({"id": p[0], "label": p[1], "pos": p[2], "look": p[3], "keys": []})
	return list


## A deterministic 0..1 per position and salt (cages, plants, colours).
static func _rand(p: Vector3, salt: int) -> float:
	var h := hash(Vector3i(roundi(p.x * 10.0), roundi(p.y * 10.0), roundi(p.z * 10.0)) + Vector3i(salt * 7919, salt, 0))
	return float(absi(h) % 10007) / 10007.0


#region Row geometry: along (a), across (c), the axis swapped for rows that run along z
static func _w(axis: int, a: float, c: float, y: float) -> Vector3:
	return Vector3(a, y, c) if axis == 0 else Vector3(c, y, a)


static func _sz(axis: int, sa: float, sc: float, sy: float) -> Vector3:
	return Vector3(sa, sy, sc) if axis == 0 else Vector3(sc, sy, sa)


static func _along(axis: int) -> Vector3:
	return Vector3(1, 0, 0) if axis == 0 else Vector3(0, 0, 1)


## The facade's frame: x along the face, y up, z out of it (right-handed).
static func _frame(axis: int, out: float) -> Basis:
	var n := Vector3(0, 0, out) if axis == 0 else Vector3(out, 0, 0)
	var t := Vector3(out, 0, 0) if axis == 0 else Vector3(0, 0, -out)
	return Basis(t, Vector3.UP, n)
#endregion


#region Ground, roads
func _ground() -> void:
	shell.box("paving", Vector3(AREA.get_center().x, G - 0.15, AREA.get_center().y), Vector3(AREA.size.x, 0.3, AREA.size.y))
	for r in [ZHULIN, YONGHE_W]:
		deco.box("asphalt", Vector3(r.get_center().x, G + 0.006, r.get_center().y), Vector3(r.size.x, 0.012, r.size.y))
	# Yonghe Road between the crossroads and the landing's road (x -146..-140, on the landing's ground).
	deco.box("asphalt", Vector3(-143.0, G + 0.006, 0.0), Vector3(6.0, 0.012, YONGHE_W.size.y))
	_road_paint()
	deco.box("paving_dark", Vector3(PLAZA.get_center().x, G + 0.005, PLAZA.get_center().y), Vector3(PLAZA.size.x - 0.2, 0.01, PLAZA.size.y - 0.2))
	deco.box("paving_dark", Vector3(TEMPLE_LANE.get_center().x, G + 0.005, TEMPLE_LANE.get_center().y), Vector3(TEMPLE_LANE.size.x, 0.01, TEMPLE_LANE.size.y - 0.2))
	deco.box("paving_dark", Vector3(MARKET_LANE.get_center().x, G + 0.005, MARKET_LANE.get_center().y), Vector3(MARKET_LANE.size.x - 0.2, 0.01, MARKET_LANE.size.y))
#endregion


#region The rows of walk-ups
## Yonghe's own look (WP-208): the densest town of all, so narrow old houses, two to a plot; Yonghe Road's north side and Zhulin Road stand on
## arcades with the scooters before them, the south side leans out over its pavement; signs of every shop that ever was here.
const ROW_LOOK := [{"over": 2.2, "arcade": true}, {"over": 2.2, "arcade": true}, {}, {"over": 0.9}, {"over": 0.9}]
const SIGN_OF := {"breakfast": "yh_breakfast", "pharmacy": "yh_pharmacy", "grocery": "yh_grocery", "incense": "yh_incense", "produce": "yh_produce", "hardware": "yh_hardware", "fireworks": "yh_fireworks"}


func _row(index: int) -> void:
	var r : Array = ROWS[index]
	var axis : int = r[0]
	var face : float = r[1]
	var back : float = r[2]
	var out : float = r[3]
	var row_plots : Array = r[4]
	for i in row_plots.size():
		var pv : Array = row_plots[i]
		var a0 : float = pv[0]
		var a1 : float = pv[1]
		var kind : String = pv[4]
		plots.append([axis, a0, a1, face, back, out, pv[2], kind])
		tanks += 1
		var opt : Dictionary = (ROW_LOOK[index] as Dictionary).duplicate()
		opt.merge({"kind": kind, "style": int(_rand(Vector3(a0, 1, face), 22) * 900.0), "clutter": 0.75})
		if i == 0 or !is_equal_approx((row_plots[i - 1] as Array)[1], a0):
			opt["side0"] = ""
		if i == row_plots.size() - 1 or !is_equal_approx((row_plots[i + 1] as Array)[0], a1):
			opt["side1"] = ""
		if index != 2:
			opt["rear"] = ""   # seen from the plaza and the car park
		if SIGN_OF.has(kind):
			_shop_loot(axis, a0, a1, face, out, kind)
			rooms[kind] = [axis, a0, a1, face, out]
			opt["shop"] = "yonghe:" + SIGN_OF[kind]
			opt["depth"] = ROOM_D
			opt["keep"] = _loot.map(func(c: Array) -> Vector3: return c[2])
		street.house(axis, a0, a1, face, back, out, pv[2], opt)


## What can be searched in an open shop, and the lamp that burns in the incense shop.
func _shop_loot(axis: int, a0: float, a1: float, face: float, out: float, kind: String) -> void:
	var ac := (a0 + a1) * 0.5
	var A := _along(axis)
	var nrm := _frame(axis, out).z
	var p := func(a: float, d: float) -> Vector3:   # a point d m in from the shop front
		return YongheTown._w(axis, a, face - out * d, G)   # a lambda has no self: name the class
	match kind:
		"breakfast":
			_loot.append(["yonghe/breakfast_fridge", "fridge", p.call(a1 - 0.7, ROOM_D - 0.7), -A, "store_fresh", "Breakfast shop fridge"])
			_loot.append(["yonghe/breakfast_drawers", "drawer_unit", p.call(a0 + 0.7, ROOM_D - 0.7), A, "kitchen", "Counter drawers"])
		"pharmacy":
			_loot.append(["yonghe/pharmacy_shelf_0", "shelf", p.call(a0 + 0.6, 2.0), A, "pharmacy_shelf", "Pharmacy shelf"])
			_loot.append(["yonghe/pharmacy_shelf_1", "shelf", p.call(a1 - 0.6, 2.0), -A, "pharmacy_shelf", "Pharmacy shelf"])
			_loot.append(["yonghe/pharmacy_cabinet", "cabinet", p.call(a0 + 1.2, ROOM_D - 0.6), nrm, "medicine_cabinet", "Dispensary cabinet"])
			var zc := p.call(ac, 3.0) as Vector3
			_pharmacy_zone = Rect2(zc.x - 1.5, zc.z - 1.5, 3.0, 3.0)
		"grocery":   # a 柑仔店
			_loot.append(["yonghe/grocery_shelf", "shelf", p.call(a0 + 0.6, 4.0), A, "convenience_shelf", "Grocery shelf"])
			_loot.append(["yonghe/grocery_fridge", "fridge", p.call(a1 - 0.7, ROOM_D - 0.7), -A, "store_drinks", "Drinks fridge"])
			_loot.append(["yonghe/grocery_counter", "drawer_unit", p.call(a1 - 0.6, 3.2), -A, "store_counter", "Grocery counter"])
		"incense":
			_loot.append(["yonghe/incense_cabinet", "cabinet", p.call(ac + 1.6, ROOM_D - 0.6), nrm, "store_back_room", "Back-room cabinet"])
			# The shop's altar lamp, always lit: a red glow on the incense (and on the bundle left for Zhen, WP-078).
			var lamp : Vector3 = p.call(ac, ROOM_D - 0.25) + Vector3(0, 2.3, 0)
			deco.box("lantern", lamp, _sz(axis, 0.5, 0.2, 0.3))
			_light(lamp + nrm * 1.5, Color(1.0, 0.45, 0.3), 0.8, 7.0)
		"produce":
			_loot.append(["yonghe/produce_crate", "bag", p.call(a1 - 0.8, 2.5), -A, "store_fresh", "Produce crate"])
		"hardware":
			_loot.append(["yonghe/hardware_shelf_0", "shelf", p.call(a0 + 0.6, 4.0), A, "mrt_maintenance", "Hardware shelf"])
			_loot.append(["yonghe/hardware_shelf_1", "shelf", p.call(a1 - 0.6, 4.0), -A, "mrt_maintenance", "Hardware shelf"])
		"fireworks":
			_loot.append(["yonghe/fireworks_cabinet", "cabinet", p.call(ac, ROOM_D - 0.6), nrm, "store_back_room", "Stockroom cabinet"])


## Worn paint: centre lines, zebras at the crossroads, red kerbs, waiting boxes for scooters, SLOW; patches, drains, manholes.
func _road_paint() -> void:
	var y := G + 0.018
	var white := Color(0.80, 0.79, 0.74)
	var yellow := Color(0.86, 0.64, 0.14)
	var red := Color(0.70, 0.16, 0.12)
	var x := YONGHE_W.position.x + 6.0
	while x < ZHULIN.position.x - 10.0:
		street.mark("", Vector3(x, y, 0.0), 0.0, white, Vector2(4.0, 0.15), 0.75)
		x += 10.0
	x = YONGHE_W.position.x + 4.0
	while x < ZHULIN.position.x - 6.0:
		for z : float in [-7.75, 7.75]:
			street.mark("", Vector3(x + 2.0, y, z), 0.0, red if _rand(Vector3(x, 0, z), 31) < 0.5 else white, Vector2(4.0, 0.12), 0.8)
		x += 4.0
	var z := ZHULIN.position.y + 6.0
	while z < ZHULIN.end.y - 4.0:
		if absf(z) > 14.0:
			for dx : float in [-0.12, 0.12]:
				street.mark("", Vector3(ZHULIN.get_center().x + dx, y, z), 0.0, yellow, Vector2(0.11, 5.0), 0.8)
			for ex : float in [ZHULIN.position.x + 0.25, ZHULIN.end.x - 0.25]:
				street.mark("", Vector3(ex, y, z), 0.0, red if absf(z) < 26.0 else white, Vector2(0.12, 5.0), 0.8)
		z += 5.2
	for k in 9:   # zebras
		street.mark("", Vector3(-161.0, y, -6.8 + k * 1.7), 0.0, white, Vector2(4.0, 0.75), 0.8)
	for k in 7:
		for zz : float in [11.0, -11.0]:
			street.mark("", Vector3(-157.0 + k * 1.75, y, zz), 0.0, white, Vector2(0.8, 3.6), 0.8)
	for m : Array in [["moto", -166.5, 4.0, PI * 0.5], ["moto", -166.5, 6.2, PI * 0.5], ["慢", -185.0, 4.0, PI * 0.5], ["慢", -245.0, -4.0, -PI * 0.5], ["arrow", -174.0, 4.0, PI * 0.5], ["arrow", -205.0, -4.0, -PI * 0.5],
			["moto", -149.0, -15.5, 0.0], ["moto", -155.0, 15.5, PI], ["慢", -149.2, -34.0, 0.0], ["慢", -155.0, 36.0, PI], ["停", -178.0, -51.8, PI * 0.5]]:
		street.mark(m[0], Vector3(m[1], y, m[2]), m[3], white)
	for k in 34:
		var along := k < 22
		var at := Vector3(lerpf(-290.0, -164.0, _rand(Vector3(k, 0, 1), 3)), y - 0.004, lerpf(-6.5, 6.5, _rand(Vector3(k, 1, 0), 4))) if along else Vector3(lerpf(-156.5, -147.5, _rand(Vector3(k, 0, 1), 3)), y - 0.004, lerpf(-64.0, 64.0, _rand(Vector3(k, 1, 0), 4)))
		var size := Vector2(lerpf(1.0, 7.0, _rand(at, 5)), lerpf(0.8, 2.0, _rand(at, 6)))
		street.mark("", at, 0.0, Color(0.055, 0.055, 0.058) if k % 3 else Color(0.16, 0.155, 0.145), size if along else Vector2(size.y, size.x), 0.95)
	for k in 12:
		for side : float in [-1.0, 1.0]:
			street.part("drain", Transform3D(Basis.IDENTITY, Vector3(-288.0 + k * 11.0, G + 0.012, side * 7.4)), Color.WHITE, 0.6)
	for h : Vector2 in [Vector2(-280.0, 2.5), Vector2(-247.0, 1.8), Vector2(-216.0, -2.2), Vector2(-182.0, 2.0), Vector2(-150.0, 2.4), Vector2(-151.0, 33.0), Vector2(-154.0, -44.0)]:
		street.part("manhole", Transform3D(Basis.IDENTITY, Vector3(h.x, G + 0.012, h.y)), Color.WHITE, 0.6)
#endregion


#region The Fu'an Temple
func _temple() -> void:
	var cx := HALL.get_center().x
	# The platform, three steps of 0.15 at the front.
	for k in 3:
		var z0 := PLATFORM.position.y - (2 - k) * 0.5
		shell.box("stone_grey", Vector3(PLATFORM.get_center().x, (k + 1) * 0.075, (z0 + PLATFORM.end.y) * 0.5), Vector3(PLATFORM.size.x, (k + 1) * 0.15, PLATFORM.end.y - z0))
	var top := PH + HALL_H
	var h := HALL
	# Walls: back, sides, the front with the main door; a ceiling under the roof.
	shell.box("temple_red", Vector3(cx, (PH + top) * 0.5, h.end.y - 0.15), Vector3(h.size.x, HALL_H, 0.3))
	for x in [h.position.x + 0.15, h.end.x - 0.15]:
		shell.box("temple_red", Vector3(x, (PH + top) * 0.5, h.get_center().y), Vector3(0.3, HALL_H, h.size.y))
	for seg in [[h.position.x, DOOR.x], [DOOR.y, h.end.x]]:
		shell.box("temple_red", Vector3((seg[0] + seg[1]) * 0.5, (PH + top) * 0.5, h.position.y + 0.15), Vector3(seg[1] - seg[0], HALL_H, 0.3))
	shell.box("temple_red", Vector3(cx, (PH + DOOR_H + top) * 0.5, h.position.y + 0.15), Vector3(DOOR.y - DOOR.x, top - PH - DOOR_H, 0.3))
	# 2 cm below the walls' tops and inside their outer faces (WP-093: flush with them, it flickered).
	deco.box("wood_dark", Vector3(cx, top - 0.12, (PORCH_Z - 1.0 + h.end.y - 0.02) * 0.5), Vector3(h.size.x - 0.04, 0.2, h.end.y - 0.02 - PORCH_Z + 1.0))
	deco.box("terrazzo", Vector3(cx, PH + 0.006, h.get_center().y), Vector3(h.size.x - 0.6, 0.012, h.size.y - 0.6))
	for s in [-1.0, 1.0]:   # the donors' names on both side walls (WP-204)
		for z in [h.position.y + 3.0, h.position.y + 6.4]:
			street.part("donor_wall", Transform3D(Basis(Vector3.UP, -PI * 0.5 * s) * Basis.from_scale(Vector3(1.1, 1.1, 1.0)), Vector3(h.get_center().x + s * (h.size.x * 0.5 - 0.3), PH + 1.0, z)), Color.WHITE, -0.15)
	# The open door's leaves, folded back inside; door gods' panels and gold studs on the closed side doors.
	for s in [-1.0, 1.0]:
		var hinge := DOOR.x if s < 0 else DOOR.y
		furn.box("door_red", Vector3(hinge - s * 0.08, PH + DOOR_H * 0.5, h.position.y + 0.3 + 0.8), Vector3(0.1, DOOR_H - 0.05, 1.6))
	# The front, looking north to the plaza: side doors with their guardians, carved stone between them with round windows, couplets by the door.
	var at := StreetKit.along_x(h.position.x, h.end.x, h.position.y, -1.0)
	var mid := h.size.x * 0.5
	for sx : float in [-1.0, 1.0]:
		street.part("temple_doors", StreetKit.at_wall(at, mid + sx * 7.0, PH, 0.02) * Transform3D(Basis.from_scale(Vector3(1.28, 1.20, 1.0)), Vector3.ZERO), Color.WHITE, 0.2)
		street.part("temple_wall", StreetKit.at_wall(at, mid + sx * 3.60, PH, 0.03) * Transform3D(Basis.from_scale(Vector3(1.36, 1.20, 1.0)), Vector3.ZERO), Color.WHITE, 0.2)
		street.part("temple_wall", StreetKit.at_wall(at, mid + sx * 10.25, PH, 0.03) * Transform3D(Basis.from_scale(Vector3(1.30, 1.20, 1.0)), Vector3.ZERO), Color.WHITE, 0.2)
		street.sign_at("p_couplet", StreetKit.at_wall(at, mid + sx * 1.82, PH + 2.0, 0.10), 0.04, 2.3)
		street.part("lion", StreetKit.at_wall(at, mid + sx * 2.9, PH, 1.4) * Transform3D(Basis.from_scale(Vector3.ONE * 1.25), Vector3.ZERO), Color.WHITE, 0.25)
		furn.solid_box("stone_grey", at * Vector3(mid + sx * 2.9, PH + 0.9, 1.4), Vector3(0.8, 1.8, 1.0))
	deco.box("ornament_gold", Vector3(cx, PH + DOOR_H + 0.08, h.position.y - 0.02), Vector3(DOOR.y - DOOR.x + 0.4, 0.16, 0.04))
	# The porch: six columns, the middle four stone with a dragon wound round each; the painted beam over them.
	for k in 6:
		var x : float = [-240.6, -236.4, -232.4, -227.6, -223.6, -219.4][k]
		if k > 0 and k < 5:
			street.part("temple_pillar", Transform3D(Basis(Vector3.UP, PI + k * 0.9) * Basis.from_scale(Vector3(1.35, HALL_H / 3.6, 1.35)), Vector3(x, PH, PORCH_Z)), Color.WHITE, 0.2)
			furn.solid_box("stone_grey", Vector3(x, PH + HALL_H * 0.5, PORCH_Z), Vector3(0.7, HALL_H, 0.7))
		else:
			furn.cylinder("stone_grey", Vector3(x, PH, PORCH_Z), 0.42, 0.42, 0.35, 12)
			furn.cylinder("temple_red", Vector3(x, PH + 0.35, PORCH_Z), 0.3, 0.28, HALL_H - 0.35, 14)
	for k in 3:
		street.part("temple_beam", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.80, 1.35, 1.2)), Vector3(cx + (k - 1) * 8.0, top - 0.62, PORCH_Z - 0.32)), Color.WHITE, 0.2)
	# Lanterns between the porch columns and warm lights: the hall faces away from the sun, and a temple's
	# lamps are never out.
	for x in [-238.5, -234.4, -225.6, -221.5]:
		street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 2.3), Vector3(x, top - 0.75, PORCH_Z)), 1.0)
	for x in [-236.0, -224.0]:
		_light(Vector3(x, top - 1.2, PORCH_Z - 0.8), Color(1.0, 0.72, 0.48), 1.6, 13.0)
	_light(Vector3(cx, top - 1.5, HALL.position.y + 4.0), Color(1.0, 0.62, 0.4), 1.4, 11.0)
	_light(Vector3(cx, PH + 2.6, HALL.end.y - 4.0), Color(1.0, 0.55, 0.35), 1.2, 8.0)
	_hall_roof(cx, top)
	_altar(cx)
	# The wings: a porch of red columns on the plaza, rooms behind (closed), their own roofs.
	for wr in WINGS:
		var r : Rect2 = wr
		shell.box("temple_red", Vector3(r.get_center().x, WING_H * 0.5, r.get_center().y), Vector3(r.size.x, WING_H, r.size.y))
		for k in 4:
			furn.cylinder("temple_red", Vector3(r.position.x + 1.5 + k * (r.size.x - 3.0) / 3.0, G, PLAZA.end.y + 0.4), 0.22, 0.22, WING_H, 10)
		var wat := StreetKit.along_x(r.position.x, r.end.x, r.position.y, -1.0)
		for k in 5:
			street.part("temple_doors" if k == 2 else "temple_wall", StreetKit.at_wall(wat, r.size.x * 0.5 + (k - 2) * 3.0, G + 0.02, 0.02) * Transform3D(Basis.from_scale(Vector3(1.15, 1.05, 1.0)), Vector3.ZERO), Color.WHITE, 0.25)
		for k in 2:
			street.part("temple_beam", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.82, 1.0, 1.0)), Vector3(r.get_center().x + (k - 0.5) * 8.2, WING_H - 0.42, PLAZA.end.y + 0.2)), Color.WHITE, 0.2)
			street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 1.5), Vector3(r.get_center().x + (k - 0.5) * 5.0, WING_H - 0.4, PLAZA.end.y + 0.9)))
		street.temple_roofs(Transform3D(Basis(Vector3.UP, PI), Vector3(r.get_center().x, WING_H, PLAZA.end.y - 0.7)), r.size.x + 0.4, 11.0, 2, 0.0, 1.0)
	# The compound's back wall.
	shell.box("temple_red", Vector3(PLAZA.get_center().x, 1.5, BACK_WALL_Z + 0.2), Vector3(PLAZA.size.x, 3.0, 0.4))
	deco.box("tile_green", Vector3(PLAZA.get_center().x, 3.1, BACK_WALL_Z + 0.2), Vector3(PLAZA.size.x - 0.04, 0.2, 0.8))   # its ends 2 cm off the wings' walls (WP-093)


## The main hall's roofs (WP-208): over the porch and the front hall three with the middle one raised, behind them three more, higher: glazed tiles,
## swallowtail ridges set with cut porcelain, dragons after the pearl.
func _hall_roof(cx: float, top: float) -> void:
	var z0 := PORCH_Z - 1.6
	street.temple_roofs(Transform3D(Basis(Vector3.UP, PI), Vector3(cx, top, z0)), HALL.size.x + 3.0, 9.4, 3, 1.0, 1.15)
	deco.box("temple_red", Vector3(cx, top + 1.0, HALL.end.y - 4.4), Vector3(HALL.size.x - 0.4, 2.0, 8.6))
	street.temple_roofs(Transform3D(Basis(Vector3.UP, PI), Vector3(cx, top + 2.0, HALL.end.y - 9.6)), HALL.size.x + 2.6, 11.0, 3, 1.1, 1.35)


## Inside the hall: the shrine with three seated gods, the altar, the offering table (fruit, a censer),
## kneeling cushions, hanging lanterns, side altars; the donation drawer.
func _altar(cx: float) -> void:
	var zb := HALL.end.y - 0.3
	furn.solid_box("temple_red", Vector3(cx, PH + 1.6, zb - 0.6), Vector3(9.0, 3.2, 1.2))
	deco.box("ornament_gold", Vector3(cx, PH + 3.9, zb - 0.25), Vector3(13.6, 0.35, 0.1))
	for k in 3:   # the gods in their niches, the Lord of Fu'an in the middle
		var big := 1.0 if k == 1 else 0.82
		street.part("altar", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(1.95 * big, 1.55 * big, 1.55)), Vector3(cx + (k - 1) * 4.4, PH, zb - 0.85)), Color.WHITE, -0.12)
	furn.solid_box("wood_dark", Vector3(cx, PH + 0.55, zb - 2.2), Vector3(6.0, 1.1, 1.2))
	for k in 3:
		street.part("offering_table", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(1.0, 1.30, 1.40)), Vector3(cx + (k - 1) * 2.0, PH, zb - 2.2)), Color.WHITE, 0.12)
	for k in 6:   # oil lamps along the altar
		deco.box("emissive_amber", Vector3(cx - 2.5 + k * 1.0, PH + 1.22, zb - 2.0), Vector3(0.05, 0.20, 0.05))
	furn.solid_box("wood_dark", Vector3(cx, PH + 0.5, zb - 4.0), Vector3(1.6, 1.0, 1.4))
	street.part("censer", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * 1.1), Vector3(cx, PH, zb - 4.0)), Color.WHITE, 0.15)
	for k in 3:
		deco.box("fabric_red", Vector3(cx - 1.4 + k * 1.4, PH + 0.08, zb - 6.0), Vector3(0.6, 0.16, 0.45))
	for x in [cx - 6.0, cx + 6.0]:
		street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 2.8), Vector3(x, PH + HALL_H - 0.4, HALL.position.y + 3.0)), 1.0)
		var side : float = x + (-3.8 if x < cx else 3.8)
		furn.solid_box("temple_red", Vector3(side, PH + 1.0, zb - 2.0), Vector3(1.6, 2.0, 1.0))
		street.part("altar", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.75, 1.25, 1.2)), Vector3(side, PH, zb - 2.0)), Color.WHITE, -0.15)
	_loot.append(["yonghe/temple_drawer", "drawer_unit", Vector3(cx + 2.6, PH, zb - 3.2), Vector3(0, 0, -1), "store_counter", "Offering table drawer"])
#endregion


#region The plaza, the stage, the market lane, the Watch's gate
func _plaza() -> void:
	# The great censer (天公爐) under a little roof on four posts.
	var c := CENSER
	furn.solid_box("stone_grey", c + Vector3(0, 0.9, 0), Vector3(1.8, 1.8, 1.8))
	street.part("censer", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * 1.75), c), Color.WHITE, 0.2)
	for dx in [-1.35, 1.35]:
		for dz in [-1.1, 1.1]:
			furn.cylinder("temple_red", c + Vector3(dx, 0, dz), 0.10, 0.10, 3.4, 8)
	street.part("temple_beam", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.29, 0.7, 0.8)), c + Vector3(0, 3.08, -1.1)), Color.WHITE, 0.2)
	street.part("temple_roof", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.36, 0.48, 0.56)), c + Vector3(0, 3.4, 0)), Color.WHITE, 0.2)
	# Two offering tables before it.
	for dx in [-4.0, 4.0]:
		var t := CENSER + Vector3(dx, 0, -3.0)
		furn.solid_box("wood_light", t + Vector3(0, 0.45, 0), Vector3(2.0, 0.9, 0.8))
		street.part("offering_table", Transform3D(Basis(Vector3.UP, PI), t), Color.WHITE, 0.15)
	# The joss-paper furnace (金爐).
	furn.solid_box("temple_red", FURNACE + Vector3(0, 1.5, 0), Vector3(2.0, 3.0, 2.0))
	street.part("furnace", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * 1.6), FURNACE), Color.WHITE, 0.3)
	# The banyan in the west corner, a seat of stone round it.
	var tc := BANYAN
	furn.solid_box("bark", tc + Vector3(0, 1.6, 0), Vector3(1.3, 3.2, 1.3))
	street.part("banyan", Transform3D(Basis(Vector3.UP, 1.9) * Basis.from_scale(Vector3(1.55, 1.42, 1.55)), tc), Color.WHITE, 0.3)
	for k in 6:
		var a := TAU * k / 6.0
		furn.box("stone_grey", tc + Vector3(cos(a) * 1.9, 0.21, sin(a) * 1.9), Vector3(0.42, 0.42, 1.9), Basis(Vector3.UP, -a))
	for k in 5:
		street.part("tree_pot", Transform3D(Basis(Vector3.UP, k * 1.3), Vector3([-247.6, -212.4, -200.2, -199.6, -214.0][k], G, [62.6, 62.6, 53.6, 33.0, 38.2][k])), Color.WHITE, 0.3)
	# Lantern strings from the hall's eaves to the stage's roof.
	for x in [-240.0, -235.0, -230.0, -225.0, -220.0]:
		var a := Vector3(x, PH + HALL_H - 0.3, PORCH_Z - 1.4)
		var b := Vector3(x, STAGE_H + 4.5, STAGE.end.y + 0.4)
		street.cable(a, b, 1.0, 0.012)
		for k in range(1, 12):
			var t := k / 12.0
			street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 1.15), a.lerp(b, t) - Vector3(0, 4.0 * t * (1.0 - t), 0)))
	for x in [-236.0, -224.0]:   # two lights in the plaza: the lanterns' glow
		_light(Vector3(x, 4.2, 48.0), Color(1.0, 0.55, 0.35), 0.9, 16.0)
	# Two fireworks hives (炮城): racks of rockets facing the stage (WP-218: as Yanshui builds them; they empty when they are fired).
	for rv : Vector3 in RACKS:
		furn.solid_box("wood_dark", rv + Vector3(0, 1.4, 0), Vector3(2.4, 2.8, 1.3))
		var hive := BeehiveRack.new(0.92, true)
		hive.position = rv
		hive.spent_flag = &"a3_hives_lit"
		add_child(hive)
	# The quartermaster's stall by the market lane: a long table under a tarp, the Watch's stores on it and
	# behind it, a chalked price board on the wall (WP-078 stage 2).
	var st := STALL
	furn.solid_box("wood_light", st + Vector3(0, 0.425, 0), Vector3(1.0, 0.85, 2.4))
	street.part("produce_stand", Transform3D(Basis(Vector3.UP, PI * 0.5), st + Vector3(0, 0.01, 0)), Color.WHITE, 0.3)
	for z : float in [-0.95, 0.95]:   # the Watch's stores against the wall
		street.part("shelf_grocery" if z < 0.0 else "shelf_store", Transform3D(Basis(Vector3.UP, PI * 0.5), st + Vector3(-1.12, 0, z)), Color.WHITE, -0.3)
	street.part("crates", Transform3D(Basis(Vector3.UP, PI * 0.5), st + Vector3(0.1, 0, 2.1)), Color.WHITE, 0.4)
	for z in [-1.3, 1.3]:
		deco.box("steel_brushed", st + Vector3(0.45, 1.3, z), Vector3(0.05, 2.6, 0.05))
	street.part("tarp", Transform3D(Basis.from_scale(Vector3(0.36, 0.5, 0.36)), st + Vector3(-0.2, 2.72, 0)), Color(0.88, 0.42, 0.12), 0.4)
	deco.box("black_metal", st + Vector3(0.0, 2.36, 0), Vector3(0.01, 0.3, 0.01))   # a bulb on a flex under the tarp
	deco.sphere("emissive_amber", st + Vector3(0.0, 2.17, 0), 0.07, 8, 6)
	_light(st + Vector3(0.1, 2.0, 0), Color(1.0, 0.82, 0.58), 1.5, 6.5)
	deco.box("fabric_dark", st + Vector3(-1.37, 1.7, 0), Vector3(0.02, 0.9, 1.4))   # the price board
	for k in 5:
		deco.box("white_paint", st + Vector3(-1.35, 1.95 - k * 0.14, -0.1), Vector3(0.01, 0.025, 0.9 - (k % 3) * 0.2))
	# The Watch's camp: a tarp on poles, cots, a gas ring and a pot, water barrels, stools and a table.
	var cp := CAMP
	for x in [cp.position.x, cp.end.x]:
		for z in [cp.position.y, cp.end.y]:
			furn.box("steel_brushed", Vector3(x, 1.4, z), Vector3(0.08, 2.8, 0.08))
	street.part("tarp", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(1.42, 0.8, 1.18)), Vector3(cp.get_center().x, 2.95, cp.get_center().y)), Color(0.14, 0.34, 0.68), 0.4)
	for k in 4:
		var ct := Vector3(cp.position.x + 1.2 + k * 2.4, G, cp.end.y - 1.4)
		furn.solid_box("cloth_mid", ct + Vector3(0, 0.25, 0), Vector3(0.8, 0.5, 1.9))
		street.part("cot", Transform3D(Basis(Vector3.UP, 0.06 * (k - 1)), ct), Color.WHITE, -0.4)
	var tb := Vector3(cp.position.x + 2.0, G, cp.position.y + 1.6)
	furn.solid_box("wood_light", tb + Vector3(0, 0.38, 0), Vector3(1.0, 0.76, 0.62))
	street.part("table_set", Transform3D(Basis(Vector3.UP, 0.2), tb), Color.WHITE, -0.3)
	for k in 3:
		furn.solid_box("barrel_blue", Vector3(cp.end.x - 0.8, 0.45, cp.position.y + 0.8 + k * 0.9), Vector3(0.66, 0.9, 0.66))
		street.part("water_barrel", Transform3D(Basis(Vector3.UP, k * 1.3), Vector3(cp.end.x - 0.8, G + 0.01, cp.position.y + 0.8 + k * 0.9)), Color.WHITE, 0.4)
	street.part("crates", Transform3D(Basis.IDENTITY, Vector3(cp.position.x + 4.6, G, cp.position.y + 0.7)), Color.WHITE, 0.4)
	street.part("clutter", Transform3D(Basis.IDENTITY, Vector3(cp.end.x - 2.2, G, cp.position.y + 0.8)), Color.WHITE, 0.4)
	# A bulb on a flex under the tarp, so the camp is not dark at night (WP-078 stage 3).
	var bulb := Vector3(cp.get_center().x, 2.5, cp.get_center().y)
	deco.box("black_metal", bulb + Vector3(0, 0.16, 0), Vector3(0.01, 0.32, 0.01))
	deco.sphere("emissive_amber", bulb, 0.08, 8, 6)
	_light(bulb + Vector3(0, -0.2, 0), Color(1.0, 0.8, 0.55), 1.4, 9.0)


## The opera stage (戲台) on the plaza's south side, facing the temple: the platform, its back wall and
## wings, posts, a roof with upturned corners, the backdrop; seven steps up the west side.
func _stage() -> void:
	var s := STAGE
	shell.box("concrete", Vector3(s.get_center().x, STAGE_H * 0.5, s.get_center().y), Vector3(s.size.x, STAGE_H, s.size.y))
	deco.box("stage_boards", Vector3(s.get_center().x, STAGE_H + 0.006, s.get_center().y), Vector3(s.size.x - 0.2, 0.012, s.size.y - 0.2))
	deco.box("temple_red", Vector3(s.get_center().x, STAGE_H * 0.5, s.end.y + 0.01), Vector3(s.size.x, STAGE_H, 0.02))
	var roof := STAGE_H + 4.5
	shell.box("temple_red", Vector3(s.get_center().x, (STAGE_H + roof) * 0.5, s.position.y + 0.40), Vector3(s.size.x, roof - STAGE_H, 0.8))   # (thick enough for what hangs on the houses' backs)
	for x in [s.position.x + 0.15, s.end.x - 0.15]:
		shell.box("temple_red", Vector3(x, (STAGE_H + roof) * 0.5, s.position.y + 1.5), Vector3(0.3, roof - STAGE_H, 3.0))
		furn.box("temple_red", Vector3(x, (STAGE_H + roof) * 0.5, s.end.y - 0.3), Vector3(0.35, roof - STAGE_H, 0.35))
	shell.solid_box("temple_red", Vector3(s.get_center().x, roof + 0.2, s.get_center().y), Vector3(s.size.x, 0.4, s.size.y))
	deco.box("temple_red", Vector3(s.get_center().x, roof - 0.06, s.get_center().y), Vector3(s.size.x - 0.1, 0.1, s.size.y - 0.1))
	street.temple_roofs(Transform3D(Basis.IDENTITY, Vector3(s.get_center().x, roof, s.end.y + 0.8)), s.size.x + 1.8, s.size.y + 1.6, 3, 0.7, 1.0)
	for k in 3:
		street.part("temple_beam", Transform3D(Basis.from_scale(Vector3(0.80, 1.2, 1.0)), Vector3(s.get_center().x + (k - 1) * 8.0, roof - 0.52, s.end.y - 0.2)), Color.WHITE, 0.2)
	deco.box("dragon_blue", Vector3(s.get_center().x, STAGE_H + 2.1, s.position.y + 0.81), Vector3(s.size.x - 1.2, 3.4, 0.02))   # the backdrop
	for k in 5:   # painted screens before it
		street.part("temple_doors" if k == 1 or k == 3 else "temple_wall", Transform3D(Basis.from_scale(Vector3(1.3, 1.12, 1.0)), Vector3(s.get_center().x + (k - 2) * 4.3, STAGE_H + 0.02, s.position.y + 0.86)), Color.WHITE, 0.15)
	# WP-221: one table and two chairs, all an opera needs; the musicians' stools and their cases at the side, as they left them
	for v : Array in [["table_home", -228.0, 33.0, 0.0], ["chair_wood", -229.7, 32.9, PI * 0.5], ["chair_wood", -226.3, 32.9, -PI * 0.5], ["chair_wood", -216.2, 33.0, -1.9], ["chair_wood", -215.8, 34.4, -1.3],
			["speaker_wall", -214.8, 32.0, -0.6], ["litter_case", -217.4, 31.6, 0.4], ["litter_case", -216.4, 31.4, 1.2]]:
		street.part(v[0], Transform3D(Basis(Vector3.UP, v[3]), Vector3(v[1], STAGE_H + 0.012, v[2])), Color(0.62, 0.12, 0.10) if v[0] == "table_home" else Color(0.12, 0.10, 0.09), 0.2)
	furn.solid_box("temple_red", Vector3(-228.0, STAGE_H + 0.38, 33.0), Vector3(1.3, 0.76, 0.8))
	var st := STAGE_STAIR
	for k in 7:   # one slice per step, so no two boxes share a face
		var t := st.size.x / 7.0
		var x0 := st.position.x + k * t
		shell.box("concrete", Vector3(x0 + t * 0.5, (k + 1) * 0.1, st.get_center().y), Vector3(t, (k + 1) * 0.2, st.size.y))


## The market lane (永和市場): stalls with tarps along its west side, barricaded at Yonghe Road.
func _market_lane() -> void:
	var m := MARKET_LANE
	for k in 3:   # along the east side: the produce shop opens on the west side
		var c := Vector3(m.end.x - 0.62, G, m.position.y + 4.2 + k * 5.0)
		furn.solid_box("wood_light", c + Vector3(0, 0.42, 0), Vector3(1.1, 0.84, 2.4))
		street.part(["produce_stand", "cart_steam", "produce_stand"][k], Transform3D(Basis(Vector3.UP, -PI * 0.5), c), Color(0.80, 0.16, 0.10), 0.4)
		street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 1.1), Vector3(m.get_center().x, 3.5, c.z)))
	for k in 2:   # sheets across the lane from house to house
		street.part("tarp", Transform3D(Basis.from_scale(Vector3(0.97, 0.8, 0.86)), Vector3(m.get_center().x, 4.35, m.position.y + 6.0 + k * 7.6)), [Color(0.88, 0.42, 0.12), Color(0.14, 0.34, 0.68)][k], 0.5)
	_loot.append(["yonghe/stall_crate", "bag", Vector3(m.end.x - 0.6, G, m.position.y + 7.4), Vector3(-1, 0, 0), "store_fresh", "Stall crate"])
	_loot.append(["yonghe/stall_box", "bag", Vector3(m.end.x - 0.6, G, m.position.y + 12.4), Vector3(-1, 0, 0), "snacks", "Snack box"])
	# The barricade at the lane's mouth: corrugated sheets on a frame, tables and sandbags behind.
	shell.box("corrugated_red", Vector3(m.get_center().x, 1.4, m.position.y + 0.8), Vector3(m.size.x, 2.8, 0.1))
	for k in 4:
		deco.box("steel_brushed", Vector3(m.position.x + 0.2 + k * 1.86, 1.5, m.position.y + 0.9), Vector3(0.08, 3.0, 0.08))
	for k in 3:
		furn.solid_box("sandbag", Vector3(m.position.x + 1.0 + k * 2.0, 0.45, m.position.y + 1.3), Vector3(1.8, 0.9, 0.7))
		street.part("sandbags", Transform3D(Basis(Vector3.UP, PI * (k % 2)), Vector3(m.position.x + 1.0 + k * 2.0, G, m.position.y + 1.3)), Color.WHITE, 0.4)
	deco.box("steel_brushed", Vector3(m.get_center().x, 4.15, m.position.y - 0.05), Vector3(m.size.x, 0.08, 0.08))
	for x in [m.position.x + 0.1, m.end.x - 0.1]:
		deco.box("steel_brushed", Vector3(x, 2.1, m.position.y - 0.05), Vector3(0.1, 4.2, 0.1))


## The Watch's barricade across the temple lane (sandbags, sheets, a gate in the middle), and the paifang
## over the lane's mouth on Zhulin Road.
func _gate() -> void:
	var l := TEMPLE_LANE
	var x := BARRICADE_X
	for seg in [[l.position.y, GATE.x], [GATE.y, l.end.y]]:
		var zc : float = (seg[0] + seg[1]) * 0.5
		var len : float = seg[1] - seg[0]
		furn.solid_box("sandbag", Vector3(x + 0.2, 0.5, zc), Vector3(0.75, 1.0, len))
		for row in 2:   # sandbags against the sheets, a second row on the outside of the first at its foot
			street.part("sandbags", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(len / 1.9, 1.0 if row == 0 else 0.55, 1.0)), Vector3(x + 0.05 + row * 0.42, G, zc)), Color.WHITE, 0.4)
		shell.box("corrugated_grey", Vector3(x - 0.6, 1.3, zc), Vector3(0.08, 2.6, len))
	for z in [GATE.x - 0.08, GATE.y + 0.08]:
		furn.box("black_metal", Vector3(x - 0.3, 2.0, z), Vector3(0.15, 4.0, 0.15))
	deco.box("black_metal", Vector3(x - 0.3, 3.95, l.get_center().y), Vector3(0.12, 0.1, l.size.y - 0.4))
	# A work lamp hung from the beam over the gap: the Watch keeps a light at its gate (WP-078 stage 3).
	var gz := (GATE.x + GATE.y) * 0.5
	deco.box("black_metal", Vector3(x - 0.3, 3.8, gz), Vector3(0.01, 0.2, 0.01))
	deco.sphere("emissive_amber", Vector3(x - 0.3, 3.62, gz), 0.1, 8, 6)
	_light(Vector3(x + 0.4, 3.3, gz), Color(1.0, 0.85, 0.62), 1.6, 15.0)
	# The Watch's altar for strangers, outside the gate: a table in red cloth, a little censer, a vase.
	furn.solid_box("wood_dark", ALTAR + Vector3(0, 0.4, 0), Vector3(1.4, 0.8, 0.7))
	street.part("offering_table", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.70, 0.98, 0.86)), ALTAR), Color.WHITE, 0.2)
	for k in 3:   # scooters pushed against the sheets
		var sb := Basis(Vector3.UP, PI * 0.5 + 0.12 * (k - 1)) * Basis(Vector3.BACK, 0.10 * k)
		var sp := Vector3(x - 1.6, G, l.position.y + 0.55 + k * 0.72)
		furn.solid_box("car_paint_white", sp + Vector3(0, 0.45, 0), Vector3(1.7, 0.9, 0.6))
		_parked.append([Transform3D(sb, sp), ["car_paint_white", "black_metal", "car_paint_red"][k]])
	# The paifang: two pillars, the beam, its roof, the name board (the sign).
	var p := PAIFANG_X
	var turn := Basis(Vector3.UP, PI * 0.5)
	for z in [l.position.y + 0.5, l.end.y - 0.5]:
		furn.solid_box("stone_grey", Vector3(p, 2.9, z), Vector3(0.7, 5.8, 0.7))
		street.part("temple_pillar", Transform3D(turn * Basis.from_scale(Vector3(1.45, 5.25 / 3.6, 1.45)), Vector3(p, G, z)), Color.WHITE, 0.25)
	deco.box("temple_red", Vector3(p, 5.95, l.get_center().y), Vector3(0.42, 1.45, l.size.y - 0.3))
	for s in [1.0, -1.0]:
		street.part("temple_beam", Transform3D(Basis(Vector3.UP, PI * 0.5 * s) * Basis.from_scale(Vector3(0.80, 1.05, 0.7)), Vector3(p + 0.24 * s, 5.10, l.get_center().y)), Color.WHITE, 0.25)
	street.part("temple_roof", Transform3D(turn * Basis.from_scale(Vector3(0.98, 0.80, 0.52)), Vector3(p, 6.68, l.get_center().y)), Color.WHITE, 0.25)
	for z in [l.position.y + 1.6, l.end.y - 1.6]:
		street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 1.7), Vector3(p + 0.1, 5.05, z)), 1.0)


## The parking lot behind Zhulin Road: rows of cars, the attendant's booth, the barrier arm up.
func _lot() -> void:
	var l := LOT
	# From the walls' inner faces (south and west; WP-093: its edges were flush with their outer faces).
	# ... and round the FamiWay, whose own floor would lie at the same height (WP-207).
	var x0 := l.position.x + 0.4
	for r : Rect2 in [Rect2(STORE_FRONT.x, l.position.y + 0.4, l.end.x - STORE_FRONT.x, l.size.y - 0.4), Rect2(x0, l.position.y + 0.4, STORE_FRONT.x - x0, STORE_FRONT.z - 5.5 - l.position.y - 0.4),
			Rect2(x0, STORE_FRONT.z + 5.5, STORE_FRONT.x - x0, l.end.y - STORE_FRONT.z - 5.5)]:
		deco.box("asphalt", Vector3(r.get_center().x, G + 0.006, r.get_center().y), Vector3(r.size.x, 0.012, r.size.y))
	deco.box("asphalt", Vector3(-178.0, G + 0.006, (DRIVEWAY.x + DRIVEWAY.y) * 0.5), Vector3(28.0, 0.012, DRIVEWAY.y - DRIVEWAY.x))
	var cols := ["car_paint_white", "car_paint_silver", "car_paint_red", "car_paint_blue", "black_metal", "car_paint_yellow"]
	var n := 0
	for row in [-66.5, -37.5]:
		var x := l.position.x + 6.0
		while x < l.end.x - 4.0:
			deco.box("road_marking", Vector3(x - 1.4, G + 0.014, row), Vector3(0.1, 0.006, 5.0))
			if _rand(Vector3(x, 0, row), 4) < 0.62:
				var loot := ""
				if n == 2:
					loot = "yonghe/lot_car_0"
				elif n == 9:
					loot = "yonghe/lot_car_1"
				var face_aisle := PI * 0.5 if row > -50.0 else -PI * 0.5   # nose to the wall, boot to the aisle
				_car(Vector3(x, G, row), face_aisle + (_rand(Vector3(x, 1, row), 5) - 0.5) * 0.12, cols[n % cols.size()], loot)
				n += 1
			x += 2.8
	# Two cars left in the FamiWay's bays (WP-124).
	_car(STORE_FRONT + Vector3(5.5, 0, 2.6), 0.03, "car_paint_silver", "")
	_car(STORE_FRONT + Vector3(5.5, 0, -2.6), -0.05, "car_paint_blue", "")
	furn.solid_box("white_paint", Vector3(-196.0, 1.2, -47.5), Vector3(2.0, 2.4, 2.4))   # the car park's booth
	street.part("guard_booth", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.84, 1.0, 0.72)), Vector3(-196.0, G + 0.01, -47.5)), Color.WHITE, 0.4)
	deco.box("yellow_paint", Vector3(-191.0, 2.6, -50.4), Vector3(0.1, 3.2, 0.1))   # the barrier arm, up


## Cars, lamp posts, scooters along the fronts.
func _streets() -> void:
	for c in CARS:
		_car(c[0], c[1], c[2], c[3])
	# Power poles with the lamps on them, their wires over the road's edges.
	var north : Array = []
	var south : Array = []
	for k in 5:
		north.append(Vector3(-276.0 + k * 22.0, G, 8.5))
		south.append(Vector3(-265.0 + k * 22.0, G, -9.1))
		street._light(Vector3(-276.0 + k * 22.0, 5.6, 6.8), Color(1.0, 0.86, 0.62), 13.0, 1.6)
		street._light(Vector3(-265.0 + k * 22.0, 5.6, -7.4), Color(1.0, 0.86, 0.62), 13.0, 1.6)
	street.side_line(north, Vector3(0, 0, -1))
	street.side_line(south, Vector3(0, 0, 1))
	for side : Array in [[-159.0, 1.0], [-144.9, -1.0]]:
		for part : Array in [[-60.0, -36.0, -14.5], [14.5, 36.0, 60.0]]:
			street.side_line(part.map(func(z: float) -> Vector3: return Vector3(side[0], G, z)), Vector3(side[1], 0, 0))
			for z : float in part:
				street._light(Vector3(side[0] + side[1] * 1.6, 5.6, z), Color(1.0, 0.86, 0.62), 13.0, 1.6)
	# The street-name pole at the north-west corner.
	furn.box("steel_brushed", Vector3(-162.7, 1.6, 10.7), Vector3(0.1, 3.2, 0.1))
	# Scooters parked along the fronts of the rows on the roads, clear of the shops, gates and the lanes.
	for ri in [0, 1, 3, 4]:
		var r : Array = ROWS[ri]
		var axis : int = r[0]
		var face : float = r[1]
		var out : float = r[3]
		for pv in r[4]:
			var kind : String = pv[4]
			var a : float = pv[0] + 0.8
			while a < pv[1] - 0.6:
				var skip : bool = kind not in ["closed", "plain"] and not (kind == "gate" and a > pv[0] + 3.4)
				if _rand(Vector3(a, 0, face), 9) < 0.25:
					skip = true
				for q : float in ([-276.0, -254.0, -232.0, -210.0, -188.0] if ri == 0 else ([-265.0, -243.0, -221.0, -199.0, -177.0] if ri == 3 else [-60.0, -36.0, -14.5, 14.5, 36.0, 60.0])):
					skip = skip or absf(a - q) < 0.65   # a pole
				if !skip:
					var b := Basis(Vector3.UP, (_rand(Vector3(a, 2, face), 6) - 0.5) * 0.3 + (0.0 if axis == 0 else PI * 0.5))
					var at := _w(axis, a, face + out * (3.1 if (ROW_LOOK[ri] as Dictionary).get("arcade", false) else 1.75), G)   # before the arcade, not in it
					var col : String = ["car_paint_white", "car_paint_red", "car_paint_blue", "black_metal", "car_paint_silver"][int(_rand(Vector3(a, 1, face), 5) * 50.0) % 5]
					furn.solid_box(col, at + Vector3(0, 0.45, 0), Vector3(0.6, 0.7, 1.7), b)
					_parked.append([Transform3D(b, at), col])
					scooters += 1
				a += 0.85


func _car(p: Vector3, rot: float, col: String, loot: String) -> void:
	var r := Basis(Vector3.UP, rot)
	var at := Transform3D(r * Basis(Vector3.UP, -PI * 0.5), p)
	VehicleModels.leave(self, furn, at, col, "boot" if loot != "" else "")
	if loot != "":
		_loot.append([loot] + VehicleModels.boot_of(at) + ["car_boot", "Car boot"])


## The roads' ends: a bus on its side and a hoarding across Yonghe Road (west, to the industrial area);
## hoardings and jammed cars across Zhulin Road (north; south, to Honglu Mountain); the walls round the lot.
func _ends() -> void:
	# Stage 2 (D-130): the road runs on west into the Zhonghe industrial park; the bus on its side was pushed
	# up onto the north pavement, the hoarding taken down. A pole sign points the way.
	var bb := Basis(Vector3.UP, 0.05)
	furn.solid_box("car_paint_white", Vector3(WEST_END_X + 8.0, 1.25, 9.4), Vector3(11.4, 2.5, 3.0), bb)
	var tipped := bb * Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.BACK, PI * 0.5)
	VehicleModels.leave(self, null, Transform3D(tipped, Vector3(WEST_END_X + 8.0, 1.24, 9.4) - tipped * Vector3(0, 1.55, 0)), "bus")
	furn.box("steel_brushed", Vector3(WEST_END_X + 1.0, 1.6, -10.2), Vector3(0.1, 3.2, 0.1))
	# Zhulin Road's north end stays closed; its south end opened in stage 3 (D-131): the road runs on to the
	# school, the hospital and Honglu Mountain (ZhongheSouth). The jammed cars stay; a pole sign points south.
	shell.box("hoarding_white", Vector3(-153.0, 1.6, END_Z + 0.1), Vector3(22.0, 3.2, 0.2))
	for k in 4:
		furn.box("concrete", Vector3(-162.0 + k * 3.2, 0.4, END_Z - 1.2), Vector3(2.8, 0.8, 0.5))
	furn.box("steel_brushed", Vector3(-144.6, 1.6, -68.0), Vector3(0.1, 3.2, 0.1))
	shell.box("concrete", Vector3(LOT.get_center().x, 1.5, LOT.position.y + 0.2), Vector3(LOT.size.x, 3.0, 0.4))
	shell.box("concrete", Vector3(LOT.position.x + 0.2, 1.5, LOT.get_center().y), Vector3(0.4, 3.0, LOT.size.y))


func _light(p: Vector3, col: Color, energy: float, rng: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.position = p
	add_child(l)
	lights.append(l)
#endregion


#region Signs
func _signs() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SIGNAGE))
	if data == null:
		push_error("YongheTown: cannot read %s" % SIGNAGE)
		return
	for s in data["signs"]:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var n := XinyiSouthDressing._normal(s.faces)
		var w : float = s.width
		if String(s.kind) == "shop":   # painted boards (WP-208); the shops' hang on their fronts
			if !SIGN_OF.values().has(String(s.id)):
				street.hang("yonghe:" + String(s.id), pos + (n * 0.12 if s.id in ["yh_temple", "yh_paifang"] else Vector3.ZERO), n, w)
			continue
		var col := Color(s.color[0], s.color[1], s.color[2])
		var key := "sign_" + String(s.id)
		var ink := Color(1, 0.95, 0.75) if col.get_luminance() < 0.55 else Color(0.1, 0.1, 0.12)
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.6
		m.emission_enabled = true   # a faint glow keeps the colour readable in shade (as Xinyi South's boards)
		m.emission = col
		m.emission_energy_multiplier = 0.15
		deco.set_material(key, m)
		var shop := String(s.kind) == "shop"
		var hgt := 1.1 if shop else 0.55
		deco.box(key, pos + n * (0.07 if shop else 0.02), XinyiSouthDressing._oriented(n, w, hgt, 0.12 if shop else 0.03))
		var off := n * (0.15 if shop else 0.05)
		_label(s.zh, pos + off + Vector3(0, 0.15 if shop else 0.09, 0), n, 140 if shop else 60)
		_label(s.en, pos + off + Vector3(0, -0.36 if shop else -0.16, 0), n, 44 if shop else 24)
		labels[-1].modulate = ink
		labels[-2].modulate = ink


func _label(text: String, pos: Vector3, normal: Vector3, size: int) -> void:
	var l := Label3D.new()
	l.text = text
	l.font = FONT
	l.font_size = size
	l.pixel_size = 0.005 if size >= 100 else 0.004
	l.outline_size = 0
	l.shaded = false
	l.double_sided = false
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = pos + normal * 0.02
	l.rotation.y = atan2(normal.x, normal.z)
	add_child(l)
	labels.append(l)
#endregion
