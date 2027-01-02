class_name TamsuiRegion
extends Node3D
## WP-079 stage 2 (D-136): Tamsui (淡水), a region of its own on the north coast, where the Tamsui River meets
## the sea. Reached from New Taipei by road with the truck (Zhulin Road's north end); the road back is the
## same one (a vehicle again: the vehicle Zhen drove here stands at the arrival, WP-065 stage 2; the truck
## placed there is a stand-in for a direct load).
## - Zhongzheng Road (中正路) runs west from MRT Tamsui Station (the arrival, the exit east) along the old
##   street: arcaded shophouses both sides (亭仔腳), a few open (the pharmacy, the a-gei and fish-ball shops,
##   the convenience store...), lanes north to the town behind and to the hill.
## - MRT Tamsui Station's front on its plaza: a FamiWay from the store kit at its west end (WP-152 stage 1, D-218).
## - The riverside promenade south of the old street: banyans, benches, kiosks, the ferry pier.
## - Fort San Domingo (紅毛城) on a terrace on the hill (6 m), up a ramped lane.
## - Fisherman's Wharf (漁人碼頭) at the west end: the harbour basin, Lover's Bridge (情人橋) across it, the
##   wharf hall (a chandlery, a tackle shop), the car park.
## - The beach at the river mouth, sloping into the sea; the Golden Harvest (金滿漁號) beached on it, Captain
##   Chen's boat (stage 3 brings him).
## x east, z south (north is -z); the ground at y 0; the river south of z 58, the sea west of x -235.

const G := 0.0
const LAND := Rect2(-235.0, -110.0, 425.0, 168.0)     # x -235..190, z -110..58
const BANK_Z := 58.0
const ROAD := Rect2(-235.0, -5.0, 432.0, 10.0)        # Zhongzheng Road, x -235..197 (the stub past the exit)
const ROAD_END := 197.0
## The old street: shophouse runs (x from..to) north and south of the road, the lanes between them.
const NORTH_SEGS := [Vector2(-130.0, -44.0), Vector2(-36.0, 60.0), Vector2(68.0, 120.0)]
const SOUTH_SEGS := [Vector2(-130.0, -86.0), Vector2(-80.0, 36.0), Vector2(44.0, 120.0)]
const FRONT := 6.0       # the facade line (|z|)
const ARCADE := 2.5      # the arcade's depth behind it
const BACK := 20.0       # the back walls (|z|)
const GROUND_H := 3.6    # the ground floor's height (the arcade's ceiling)
const STOREY := 3.0
const PROMENADE := Rect2(-150.0, 22.0, 290.0, 36.0)
const PIER := Rect2(36.0, 58.0, 8.0, 34.0)
const STATION := Rect2(136.0, -44.0, 38.0, 18.0)      # x 136..174, z -44..-26
const STATION_H := 8.0
const PLAZA := Rect2(128.0, -26.0, 52.0, 21.0)        # z -26..-5
## WP-152 stage 1 (D-218): a FamiWay from the store kit (the station variant) in the station's front at its west
## end, facing south across the plaza; the station's body cut away for it up to the store's roof.
const STORE_LAYOUT := "res://game/world/stores/layouts/famiway_station.tres"
const STORE_FRONT := Vector3(141.5, G + 0.01, -26.0)   # 1 cm up: its floor flush with the ground flickered (0205 full QA)
const STORE_CARVE := Rect2(137.0, -38.0, 9.0, 12.0)   # x 137..146, z -38..-26
const TERRACE := Rect2(-70.0, -105.0, 60.0, 45.0)     # x -70..-10, z -105..-60
const TERRACE_H := 6.0
const RAMP := Rect2(-44.0, -60.0, 8.0, 36.0)          # x -44..-36, z -60..-24, up to the terrace
const FORT := Rect2(-52.0, -96.0, 24.0, 20.0)         # x -52..-28, z -96..-76
const FORT_H := 9.0
const BASIN := Rect2(-215.0, 18.0, 30.0, 40.0)        # the harbour basin, x -215..-185, z 18..58
const BRIDGE_Z := 34.0
const WHARF_HALL := Rect2(-178.0, 12.0, 26.0, 18.0)   # x -178..-152, z 12..30
const CAR_PARK := Rect2(-232.0, -60.0, 80.0, 52.0)    # x -232..-152, z -60..-8
const BEACH := Rect2(-320.0, -110.0, 85.0, 170.0)     # x -320..-235
const BEACH_DROP := 1.94                              # the sand falls 1.94 m from x -235 to x -320
const SEA_Y := -1.2
## The Golden Harvest: midships on the sand, bow east (to the land), listing a little to the south.
const BOAT := Vector3(-276.0, G, -14.0)
const BOAT_LEN := 22.0
const BOAT_BEAM := 5.4
const BOAT_LIST := 0.07
## The plank up onto the deck (WP-079 stage 3): where along the hull (local x) and how far it runs out (world).
const PLANK_X := -0.3
const PLANK_RUN := 3.6
const EXIT_X := 186.0
const ARRIVAL := Vector3(170.0, 1.0, 0.0)
const TRUCK_POS := Vector3(160.0, 0.5, -2.6)
const PUMP_POS := Vector3(150.0, G, 8.0)   # WP-058: the fuel pump on the pavement
## The navigation bake: all of it, the sand and the ferry pier included (y -4..20).
const NAV_BOUNDS := Rect2(-326.0, -114.0, 528.0, 210.0)   # z -114..96: the ferry pier too
## Solid blocks of the town behind the old street (not entered): rect, height, colour.
const BLOCKS := [[Rect2(-128.0, -100.0, 50.0, 30.0), 14.0, Color(0.78, 0.74, 0.66)], [Rect2(-128.0, -62.0, 50.0, 34.0), 10.0, Color(0.7, 0.72, 0.68)],
	[Rect2(-4.0, -100.0, 56.0, 34.0), 16.0, Color(0.66, 0.68, 0.72)], [Rect2(-4.0, -58.0, 56.0, 32.0), 11.0, Color(0.82, 0.76, 0.68)],
	[Rect2(76.0, -100.0, 44.0, 40.0), 13.0, Color(0.72, 0.7, 0.62)], [Rect2(76.0, -52.0, 44.0, 26.0), 9.0, Color(0.8, 0.72, 0.66)],
	[Rect2(130.0, -106.0, 52.0, 50.0), 12.0, Color(0.64, 0.66, 0.62)]]
## The open shops: [row (-1 north, 1 south), x, container id, prefab, loot table, label].
const SHOPS := [[-1, -100.0, "ts_pharmacy", "shelf", "pharmacy_shelf", "Pharmacy shelf"],
	[-1, -20.0, "ts_agei", "fridge", "kitchen", "A-gei shop fridge"],
	[-1, 90.0, "ts_iron_eggs", "shelf", "snacks", "Iron-egg shop shelf"],
	[1, -110.0, "ts_fishballs", "cabinet", "kitchen", "Fish-ball shop cabinet"],
	[1, 0.0, "ts_convenience", "shelf", "convenience_shelf", "Convenience store shelf"],
	[1, 80.0, "ts_cake", "cabinet", "store_counter", "Cake shop counter"]]
## Other containers: [id, prefab, pos, facing, table, label].
## (The convenience store's drinks fridge is placed with its shop: _containers.)
const CONTAINERS := [["ts_chandlery", "locker", Vector3(-153.0, G, 16.0), Vector3(-1, 0, 0), "industrial", "Ship chandler's locker", [&"syringe_shove", &"formula_brute_shove", &"serum_sample"]],   # WP-108: Brute Shove
	["ts_tackle", "shelf", Vector3(-153.0, G, 26.0), Vector3(-1, 0, 0), "store_back_room", "Tackle shop shelf"],
	["ts_station_kiosk", "cabinet", Vector3(150.0, G, -24.0), Vector3(0, 0, 1), "stall", "Station kiosk"],
	["ts_fort_shop", "cabinet", Vector3(-20.0, G + TERRACE_H, -66.0), Vector3(0, 0, 1), "store_counter", "Fort gift shop"],
	["ts_car_1", "car_boot", Vector3(-206.0, G, -51.5), Vector3(0, 0, 1), "car_boot", "Car boot"],
	["ts_car_2", "car_boot", Vector3(-177.5, G, -19.5), Vector3(0, 0, 1), "car_boot", "Car boot"],
	["ts_bench_bag", "bag", Vector3(-54.6, G + 0.5, 40.0), Vector3(0, 0, 1), "bag", "Abandoned bag"],
	["ts_pier_case", "bag", Vector3(41.5, G + 0.02, 89.5), Vector3(0, 0, -1), "bag", "A case at the end of the pier"],   # WP-251: a good find (GoodFinds)
	["ts_fort_chest", "locker", Vector3(-46.0, G + TERRACE_H, -96.32), Vector3(0, 0, -1), "garage", "The gardener's locker"]]
## Infected zones: [id, rect, count, respawn, variant, level].
const SPAWN_ZONES := [
	[&"ts_street_west", Rect2(-120.0, -4.0, 100.0, 8.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, "", 0.0],
	[&"ts_street_east", Rect2(0.0, -4.0, 110.0, 8.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, "", 0.0],
	[&"ts_promenade", Rect2(-146.0, 26.0, 280.0, 26.0), 5, InfectedSpawnZone.Respawn.AFTER_TIME, "", 0.0],
	[&"ts_station", Rect2(130.0, -22.0, 46.0, 14.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, "", 0.0],
	[&"ts_fort", Rect2(-66.0, -74.0, 52.0, 12.0), 3, InfectedSpawnZone.Respawn.NEVER, "", TERRACE_H],
	[&"ts_wharf", Rect2(-180.0, 34.0, 30.0, 20.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, "", 0.0],
	[&"ts_car_park", Rect2(-230.0, -58.0, 76.0, 48.0), 3, InfectedSpawnZone.Respawn.NEVER, "", 0.0],
	[&"ts_beach", Rect2(-262.0, -80.0, 22.0, 120.0), 4, InfectedSpawnZone.Respawn.NEVER, "", -0.4]]
## Points of interest (free roam, the map): [id, name, where, look at].
const POIS := [["ts_station", "Tamsui – the MRT station", ARRIVAL, Vector3(120.0, 1.0, 0.0)],
	["ts_old_street", "Tamsui – the old street", Vector3(-20.0, 1.0, 0.0), Vector3(-80.0, 1.0, 0.0)],
	["ts_promenade", "Tamsui – the riverside promenade", Vector3(40.0, 1.0, 40.0), Vector3(-40.0, 1.0, 40.0)],
	["ts_fort", "Tamsui – Fort San Domingo", Vector3(-40.0, TERRACE_H + 1.0, -66.0), Vector3(-40.0, TERRACE_H + 4.0, -86.0)],
	["ts_wharf", "Tamsui – Fisherman's Wharf", Vector3(-170.0, 1.0, 40.0), Vector3(-200.0, 2.0, BRIDGE_Z)],
	["ts_beach", "Tamsui – the beach and the Golden Harvest", Vector3(-245.0, 1.0, -14.0), BOAT + Vector3(0, 2.0, 0)]]
const SIGNAGE := "res://game/world/regions/tamsui/tamsui_signage.json"
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const DETAIL_RANGE := 400.0
const ARRIVAL_HINT := "Tamsui: Zhongzheng Road runs west from the MRT station along the old street to Fisherman's Wharf and the beach at the river mouth. Fort San Domingo is up the lane on the hill. The road back to Yonghe is behind you: you need the truck for it."

var dressing : RouteDressing   # WP-169 stage 1
var weather : Weather   # WP-093 stage 4 (D-182; story mode)
var departure : RouteDeparture   # WP-088 stage 2 (story mode)
var shell := MeshKit.new()
var furn := MeshKit.new()
var _boots := {}   # a searched car's container: id -> where its boot is (VehicleModels.spot)
var deco := MeshKit.new()
## The water and the far landscape (Guanyin Mountain, the far shore): their own node, never range-limited
## (the detail's limiter measures from its bounds' middle, which these would pull hundreds of metres away).
var far := MeshKit.new()
var navigation : NavigationAutoBaker
var geo : Node3D
var exit : TravelExit
var truck : DrivableCar
var pump : FuelPump
var store : StoreInstance   # WP-152 stage 1: the FamiWay in the station's front
var zones : Array[InfectedSpawnZone] = []
var containers : Array[LootContainer] = []
var labels : Array[Label3D] = []
var lots := 0              # shophouses built
var open_lots := 0         # of them, open shops
var cages := 0             # iron window cages on the old street (WP-093 stage 3)
var street : StreetKit     # the fronts, boats, trees, signs, wires (WP-208)
var _parked := []          # scooters along the old street's kerbs (VehicleModels.scooters)
var small : SmallScenes
var agei : AgeiHouse       # Mrs. Yeh's on the old street (WP-215)
var boat : Node3D          # the Golden Harvest's own node
var hold : HarvestHold     # its hatch and hold (WP-210)
var plank_top : Vector3    # the plank's ends (WP-079 stage 3)
var plank_foot : Vector3


func _ready() -> void:
	name = "Tamsui"
	add_to_group(&"tamsui_region")
	var mats := ["concrete", "concrete_dark", "white_paint", "steel_brushed", "black_metal", "glass_clear", "asphalt", "paving", "paving_dark",
		"road_marking", "road_marking_yellow", "curb", "car_paint_white", "car_paint_silver", "car_paint_blue", "car_paint_red", "car_glass",
		"foliage", "foliage_dark", "bark", "grass", "water", "emissive_amber", "emissive_warm", "wood_light", "wood_dark", "terrazzo",
		"arcade_tiles", "xs_tile_red", "xs_plaster", "neighbour_tile_red", "corrugated_blue", "corrugated_grey", "rubber", "fabric_red",
		"yellow_paint", "stone_grey"]
	for k in [shell, furn, deco, far]:
		T101Materials.apply(k, mats)
	deco.collide = false
	far.collide = false
	for t in [["shopfront", Color(0.1, 0.12, 0.14), 0.3, 0.3], ["hull_white", Color(0.88, 0.88, 0.84), 0.0, 0.6], ["hill_far", Color(0.23, 0.31, 0.25), 0.0, 1.0],
			["hill_near", Color(0.16, 0.23, 0.15), 0.0, 1.0]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.metallic = t[2]
		m.roughness = t[3]
		for k in [shell, furn, deco, far]:
			k.set_material(t[0], m)
	# WP-208: weathered walls, tiled roofs, grass, sand, boards and water that move and shine
	StreetKit.clothe([shell, furn, deco], GROUND_H, STOREY, G, {"stone_grey": "stone", "corrugated_grey": "tin_grey", "roof_tile": "roof_tile", "station_wall": "old_brick",
		"stone_band": "paint_stone", "hall_wall": "white_long"})
	for k : MeshKit in [shell, furn, deco]:
		k.set_material("concrete_dark", StreetKit.wall_material("raw", GROUND_H, STOREY, G))
		k.set_material("fort_red", StreetKit.wall_material("paint_fort", TERRACE_H + 4.3, 4.3, TERRACE_H))
		k.set_material("fort_stone", StreetKit.wall_material("paint_stone", TERRACE_H + 4.3, 4.3, TERRACE_H))
		k.set_material("sand", StreetKit.ground_material("sand", 0.0, SEA_Y))
		k.set_material("grass", StreetKit.ground_material("grass", 0.42))
		k.set_material("plank", StreetKit.pavement(Color(0.36, 0.29, 0.21), "plank", 3.0))
		k.set_material("granite_walk", StreetKit.pavement(Color(0.33, 0.315, 0.29), "square", 6.0))
		k.set_material("granite_red", StreetKit.pavement(Color(0.34, 0.23, 0.185), "long", 3.2))
	for k : MeshKit in [deco, far]:
		k.set_material("sea", StreetKit.water_material(Color(0.050, 0.085, 0.082), Color(0.21, 0.22, 0.165), 0.5))
	for t in [["town_a", Color(0.66, 0.64, 0.58)], ["town_b", Color(0.58, 0.51, 0.45)], ["town_c", Color(0.74, 0.73, 0.70)]]:
		far.set_material(t[0], StreetKit.block_material(t[1]))
	far.set_material("sand", StreetKit.ground_material("sand", 0.0, SEA_Y))
	street = StreetKit.new(furn, 208)
	street.plates = "ts"
	street.ground = G
	street.gf = GROUND_H
	street.st = STOREY
	street.use_storeys()
	street.lit_share = 0.35
	street.homes_lit = 0.04
	street.lanterns_lit = 0.5
	street.glass_share = 0.45        # souvenir shops, cafés: glass, not shutters
	navigation = NavigationAutoBaker.new()
	navigation.name = "Navigation"
	navigation.bake_bounds = AABB(Vector3(NAV_BOUNDS.position.x, -4.0, NAV_BOUNDS.position.y), Vector3(NAV_BOUNDS.size.x, 24.0, NAV_BOUNDS.size.y))
	add_child(navigation)
	geo = Node3D.new()
	geo.name = "Geometry"
	navigation.add_child(geo)
	_ground()
	_road()
	agei = AgeiHouse.new()
	agei.nav_root = geo
	add_child(agei)
	for s in NORTH_SEGS:
		_row(s, -1.0)
	for s in SOUTH_SEGS:
		_row(s, 1.0)
	_temple()
	_blocks()
	_promenade()
	_station()
	_hill()
	_wharf()
	_beach()
	_golden_harvest()
	SceneGroups.build(self, &"tamsui", furn, func(x: float, _z: float) -> float: return TamsuiRegion.sand_y(x) if x < BEACH.end.x else G)   # WP-253
	_edges()
	_signs()
	shell.build_into(geo, "Shell", true, 1)
	VehicleModels.scooters(self, _parked)
	furn.build_into(geo, "Furniture", true, 1)
	var d := Node3D.new()
	d.name = "Detail"
	add_child(d)
	deco.build_into(d, "Detail", false)
	VisibilityLimiter.attach(d, DETAIL_RANGE)
	far.build_into(self, "Far", false)
	street.build_into(self, "Street")
	cages = street.cages
	_containers()
	# WP-152 stage 1: the FamiWay in the station's front, under the navigation geometry, facing south (+z).
	store = StoreBuilder.build(load(STORE_LAYOUT), null, true)   # Tamsui is only ever seen in the outbreak
	store.name = "FamiWayTamsuiStation"
	store.position = STORE_FRONT
	geo.add_child(store)
	store.set_meta(&"district", "tamsui")
	StoreOutpost.attach(store)
	_exit()
	truck = DrivableCar.new()   # the truck Zhen came in: a stand-in, replaced by the vehicle he drives here (WP-065 stage 2)
	truck.name = "TamsuiTruck"
	truck.stand_in = true   # a vehicle driven here replaces it (WP-065 stage 2, Vehicles)
	truck.fuel = 25.0
	# WP-058 (D-160): a pump on the pavement by the arrival (the road back needs fuel).
	pump = FuelPump.place(self, "StationPump", PUMP_POS, PI * 0.5)
	truck.body_kind = &"delivery"
	truck.position = TRUCK_POS
	truck.rotation.y = -PI * 0.5   # nose west, along the road into town
	add_child(truck)
	if GameMode.is_story():
		# WP-088 stage 2 (D-145): the Golden Harvest's departure, on the sand by her stern quarter.
		var at := boat.to_global(Vector3(-2.0, 0.0, BOAT_BEAM * 0.5)) + Vector3(0, 0, 1.6)
		departure = RouteDeparture.place(self, &"boat", Vector3(at.x, sand_y(at.x) + 0.02, at.z))
		# WP-079 stage 3: Captain Chen and the Golden Harvest (story mode only).
		var director := Act3Tamsui.new()
		director.name = "Act3Tamsui"
		add_child(director)
		small = SmallScenes.new()   # (WP-215: its side stories)
		small.name = "SmallScenes"
		small.region = self
		small.region_id = &"tamsui"
		add_child(small)
	# WP-169 stage 1 (D-245): the outbreak along Zhongzheng Road (narrow: cars on one side, few).
	dressing = RouteDressing.build(geo, [{"rect": ROAD, "y": G, "cars": 0.2, "scooters": 0.5}],
		[RouteDressing.around(ARRIVAL), RouteDressing.around(TRUCK_POS, 12.0), RouteDressing.around(PUMP_POS, 8.0)], 1693)
	_zones.call_deferred()
	weather = RegionWeather.setup(self, [Rect2(ROAD.position.x, ROAD.position.y, ROAD_END - ROAD.position.x, ROAD.size.y), PROMENADE], G)   # WP-093 stage 4: the story clock and the weather here too
	# WP-196 (D-268): the wharf's basin (quay walls 3.5 m), the river along the bank and the sea off the beach.
	WorldEdge.setup(self, Rect2(-330.0, -112.0, 545.0, 260.0), "nesw", [[BASIN, SEA_Y], [Rect2(-1200.0, BANK_Z, 2400.0, 1200.0), SEA_Y],
		[Rect2(-1200.0, -600.0, 1200.0 + LAND.position.x, 1200.0), SEA_Y]], -12.0)
	ShaderWarmup.begin(self)      # (WP-240)
	_arrive.call_deferred()


#region The ground, the water, the road
func _ground() -> void:
	# The land, cut around the harbour basin; the stub of the road past the exit.
	# Up to the basin walls' outer faces: their tops are the quay's edge (WP-093: they overlapped and flickered).
	for r in [Rect2(LAND.position.x, LAND.position.y, BASIN.position.x - 0.5 - LAND.position.x, LAND.size.y),
			Rect2(BASIN.position.x - 0.5, LAND.position.y, BASIN.size.x + 1.0, BASIN.position.y - 0.5 - LAND.position.y),
			Rect2(BASIN.end.x + 0.5, LAND.position.y, LAND.end.x - BASIN.end.x - 0.5, LAND.size.y),
			Rect2(LAND.end.x, ROAD.position.y - 1.0, ROAD_END - LAND.end.x, ROAD.size.y + 2.0)]:
		shell.box("paving", Vector3(r.get_center().x, G - 0.25, r.get_center().y), Vector3(r.size.x, 0.5, r.size.y))
	# The river: its bank wall, its bed, the water out to the far shore (and Guanyin Mountain beyond it).
	for r in [Vector2(LAND.position.x, BASIN.position.x - 0.5), Vector2(BASIN.end.x + 0.5, LAND.end.x)]:   # open at the basin's mouth
		shell.box("concrete", Vector3((r.x + r.y) * 0.5, G - 1.75, BANK_Z + 0.25), Vector3(r.y - r.x, 3.5, 0.5))
	shell.box("concrete_dark", Vector3(-60.0, G - 3.75, BANK_Z + 40.5), Vector3(560.0, 0.5, 80.0))
	far.box("sea", Vector3(-60.0, SEA_Y, 220.01), Vector3(900.0, 0.05, 323.98))   # 2 cm off the bank wall's face (WP-093)
	far.box("sea", Vector3(-480.0, SEA_Y - 0.01, -31.0), Vector3(320.0, 0.05, 178.0))   # the open sea, west (z -120..58)
	far.box("sea", Vector3(-277.5, SEA_Y, -31.0), Vector3(85.0, 0.05, 178.0))           # over the sand's lower half
	_far_shore()


## Across the river: Guanyin Mountain (觀音山, 616 m, 3 km off), its long back like someone lying down, the hills before it, Bali's waterfront of trees and blocks.
func _far_shore() -> void:
	StreetKit.ridge(far, "hill_far", 3000.0, -2600.0, 2400.0, [[-300.0, 616.0, 420.0], [-820.0, 470.0, 380.0], [250.0, 440.0, 330.0], [900.0, 260.0, 500.0], [-1500.0, 240.0, 520.0]], 14.0, 1.3)
	StreetKit.ridge(far, "hill_far", 1500.0, -1600.0, 1500.0, [[-500.0, 120.0, 420.0], [350.0, 95.0, 380.0], [-1100.0, 60.0, 300.0], [1000.0, 60.0, 300.0]], 7.0, 4.7)
	StreetKit.ridge(far, "hill_near", 440.0, -560.0, 440.0, [[-300.0, 9.0, 240.0], [160.0, 8.0, 260.0]], 1.6, 2.2)
	# Behind the town and on up the river (WP-219, KI-063): its other streets, the beach going on north, the hills, and the Datun mountains (大屯山) over them.
	CityFabric.beyond(self, Rect2(LAND.position.x, -640.0, 960.0, 640.0 + BANK_Z), [LAND], [Rect2(LAND.end.x, ROAD.position.y, 540.0, ROAD.size.y)], 53)
	far.quad("sand", Vector3(-322.0, SEA_Y - 0.4, -640.0), Vector3(-234.0, -0.06, -640.0), Vector3(-234.0, -0.06, -111.0), Vector3(-322.0, SEA_Y - 0.4, -111.0), Vector3(-0.02, 1.0, 0.0).normalized())
	StreetKit.ridge(far, "hill_near", -900.0, -1100.0, 1500.0, [[-100.0, 46.0, 260.0], [520.0, 88.0, 330.0], [1100.0, 60.0, 260.0]], 6.0, 2.7)
	StreetKit.ridge(far, "hill_far", -3400.0, -2600.0, 3600.0, [[500.0, 860.0, 760.0], [1500.0, 1010.0, 700.0], [-700.0, 420.0, 700.0], [2500.0, 700.0, 600.0]], 22.0, 6.1)
	for i in 34:   # Bali's blocks behind the trees along its bank
		var x := -470.0 + i * 25.0 + _rand(Vector3(i, 0, 0), 71) * 14.0
		var h := 9.0 + pow(_rand(Vector3(i, 0, 0), 72), 2.2) * 46.0
		var w := 10.0 + _rand(Vector3(i, 0, 0), 73) * 12.0
		far.box(["town_a", "town_b", "town_c"][i % 3], Vector3(x, h * 0.5 - 1.0, 432.0 + (i % 4) * 9.0), Vector3(w, h, 12.0))
		if h > 24.0:
			far.box("town_b", Vector3(x, h + 0.4, 432.0 + (i % 4) * 9.0), Vector3(w * 0.4, 3.0, 5.0))


## Zhongzheng Road: worn yellow lines, patches and drains; a row of parked scooters here and there; iron lamps; red lanterns strung over it.
func _road() -> void:
	deco.box("asphalt", Vector3((ROAD.position.x + ROAD_END) * 0.5, G + 0.006, 0.0), Vector3(ROAD_END - ROAD.position.x, 0.012, ROAD.size.y))
	street.road(Rect2(ROAD.position.x, ROAD.position.y, ROAD_END - ROAD.position.x, ROAD.size.y), G + 0.018, true)
	for m : Array in [["慢", -150.0, 2.4, -PI * 0.5], ["30", 126.0, 2.4, -PI * 0.5], ["慢", -30.0, -2.4, PI * 0.5], ["30", -140.0, -2.4, PI * 0.5]]:
		street.mark(m[0], Vector3(m[1], G + 0.018, m[2]), m[3])
	for x : float in [-40.0, 64.0, 124.0]:   # crossings at the lanes
		for k in 8:
			street.mark("", Vector3(x, G + 0.019, -4.2 + k * 1.2), 0.0, Color(0.80, 0.79, 0.74), Vector2(3.4, 0.55), 0.78)
	for z : float in [-5.1, 5.1]:   # kerbs along the old street (gapped at the lanes by the arcades' floors)
		deco.box("curb", Vector3((ROAD.position.x + ROAD_END) * 0.5, G + 0.02, z), Vector3(ROAD_END - ROAD.position.x, 0.04, 0.2))
	for k in 18:   # street lamps
		var x := -220.0 + k * 22.0
		var z := -5.62 if k % 2 == 0 else 5.62
		street.part("lamp_river", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(1.0, 1.18, 1.0)), Vector3(x, G, z)), Color.WHITE, 0.4)
		furn.solid_box("black_metal", Vector3(x, 2.2, z), Vector3(0.18, 4.4, 0.18))
		street._light(Vector3(x, 4.3, z * 0.86), Color(1.0, 0.90, 0.72), 13.0, 1.5)
	for k in 14:   # lanterns over the old street, from front to front
		var x := -122.0 + k * 17.6
		if absf(x + 40.0) < 5.0 or absf(x - 64.0) < 5.0 or absf(x + 83.0) < 4.0 or absf(x - 40.0) < 5.0:
			continue
		var a := Vector3(x, 5.9, -5.9)
		var b := Vector3(x + 1.2, 5.9, 5.9)
		street.cable(a, b, 0.55, 0.010)
		for i in range(1, 8):
			var t := i / 8.0
			street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 0.95), a.lerp(b, t) - Vector3(0, 0.55 * 4.0 * t * (1.0 - t), 0)))
	var parked := 0
	for run : Array in [[-118.0, -104.0, -1], [-72.0, -56.0, 1], [-12.0, 2.0, -1], [22.0, 34.0, 1], [38.0, 50.0, -1], [96.0, 112.0, 1], [74.0, 84.0, -1]]:
		var x : float = run[0]
		while x < run[1]:
			if _rand(Vector3(x, 1, 1), 81) < 0.8 and _lamp_free(x, run[2]):
				_parked.append([Transform3D(Basis(Vector3.UP, (0.0 if run[2] > 0 else PI) + 0.35 + 0.12 * _rand(Vector3(x, 0, 0), 82)), Vector3(x, G + 0.01, run[2] * 4.05)), ["car_paint_white", "black_metal", "car_paint_red", "car_paint_silver", "car_paint_blue"][parked % 5]])
				parked += 1
			x += 0.86


func _lamp_free(x: float, side: int) -> bool:
	for k in 18:
		if absf(x - (-220.0 + k * 22.0)) < 0.7 and (k % 2 == 0) == (side < 0):
			return false
	return true
#endregion


#region The old street
## Tamsui's own look (WP-208): low houses on arcades, every third one of brick from 1910 with a pediment, souvenir shops between them; the south side's
## backs are fronts too, on the river. Closed lots are shuttered or glazed; open lots (SHOPS) can be entered.
const SIGN_OF := {"ts_pharmacy": "pharmacy", "ts_agei": "kitchen", "ts_iron_eggs": "grocery", "ts_fishballs": "noodle", "ts_convenience": "store", "ts_cake": "tea"}
## Closed shops with a name: [row, x, sign].
const NAMED := [[-1, 32.0, "ts_books"], [-1, 107.0, "ts_optician"], [1, -59.3, "ts_tea"], [1, 101.0, "ts_gold"]]
## Fuyou Temple (福佑宮), Mazu's, between the shops of the north side: its forecourt opens on the street.
const TEMPLE := Rect2(4.0, -20.0, 16.0, 14.0)


func _row(seg: Vector2, side: float) -> void:
	var n := maxi(1, int(round((seg.y - seg.x) / 8.0)))
	var w := (seg.y - seg.x) / n
	for i in n:
		var x0 := seg.x + i * w
		var cx := x0 + w * 0.5
		lots += 1
		if side < 0.0 and cx > TEMPLE.position.x and cx < TEMPLE.end.x:
			continue
		if side < 0.0 and cx > AgeiHouse.X.x and cx < AgeiHouse.X.y:   # Mrs. Yeh's is a house of its own
			deco.box("arcade_tiles", Vector3(cx, G + 0.01, side * (FRONT + ARCADE * 0.5)), Vector3(w - 0.02, 0.02, ARCADE))
			open_lots += 1
			continue
		deco.box("arcade_tiles", Vector3(cx, G + 0.01, side * (FRONT + ARCADE * 0.5)), Vector3(w - 0.02, 0.02, ARCADE))
		var tall := 2 + int(_rand(Vector3(cx, side, 1), 1) * 2.6)   # storeys
		var old := _rand(Vector3(cx, side, 2), 2) < 0.36
		var opt := {"over": ARCADE, "arcade": true, "style": StreetKit.OLD if old else int(_rand(Vector3(cx, side, 3), 3) * 900.0), "clutter": 0.35, "fronts": 1}
		if old:
			tall = mini(tall, 3)
		for s : Array in SHOPS:
			if int(s[0]) == int(side) and absf(_lot_centre(float(s[1]), side) - cx) < 0.01:
				opt["kind"] = SIGN_OF[s[2]]
				opt["shop"] = "tamsui:" + String(s[2])
				opt["depth"] = BACK - FRONT - ARCADE - 0.2
				opt["keep"] = [Vector3(cx - 1.6, G, side * (BACK - 0.6)), Vector3(cx - 3.4, G, side * (BACK - 0.6))]
				open_lots += 1
				_light(Vector3(cx, GROUND_H - 0.4, side * (FRONT + ARCADE + BACK) * 0.5), Color(1.0, 0.9, 0.75), 0.7, 9.0)
		for s : Array in NAMED:
			if int(s[0]) == int(side) and absf(_lot_centre(float(s[1]), side) - cx) < 0.01:
				opt["shop"] = "tamsui:" + String(s[2])
		if i == 0 or (side < 0.0 and absf(x0 - TEMPLE.end.x) < 0.1):
			opt["side0"] = ""
		if i == n - 1 or (side < 0.0 and absf(x0 + w - TEMPLE.position.x) < 0.1):
			opt["side1"] = ""
		if side < 0.0:
			opt["rear"] = ""
		street.house(0, x0, x0 + w, side * (FRONT + ARCADE), side * BACK, -side, tall, opt)
		if side > 0.0:   # the riverside: another row of small fronts
			street.over_wall(StreetKit.along_x(x0, x0 + w, BACK, 1.0), w, tall, StreetKit.OLD if _rand(Vector3(cx, 9, 9), 9) < 0.2 else int(_rand(Vector3(cx, 8, 3), 3) * 900.0), 0.9, {"bare_roof": true, "clutter": 0.6})


## The temple of the sailors' goddess: a forecourt of granite, the hall open behind two dragon pillars, her altar, the offerings left on the last day.
func _temple() -> void:
	var t := TEMPLE
	var hall := Rect2(t.position.x + 0.3, t.position.y, t.size.x - 0.6, 8.6)
	var y0 := G + 0.02
	var top := 5.0
	deco.box("granite_walk", Vector3(t.get_center().x, G + 0.013, t.get_center().y), Vector3(t.size.x, 0.022, t.size.y))
	for w : Array in [[Vector3(hall.get_center().x, top * 0.5, hall.position.y + 0.15), Vector3(hall.size.x, top, 0.3)], [Vector3(hall.position.x + 0.15, top * 0.5, hall.get_center().y), Vector3(0.3, top, hall.size.y)],
			[Vector3(hall.end.x - 0.15, top * 0.5, hall.get_center().y), Vector3(0.3, top, hall.size.y)]]:
		shell.box("temple_red", w[0], w[1])
	street.temple(hall, 1.0, y0, top, [Vector2(hall.position.x, hall.position.x + 3.1), Vector2(hall.end.x - 3.1, hall.end.x)])
	for sx : float in [-1.0, 1.0]:   # the wings beside the open middle are walled
		furn.solid_box("temple_red", Vector3(hall.get_center().x + sx * (hall.size.x * 0.5 - 1.55), top * 0.5, hall.end.y), Vector3(3.1, top, 0.24))
	deco.box("temple_red", Vector3(hall.get_center().x, top - 0.05, hall.get_center().y), Vector3(hall.size.x - 0.6, 0.1, hall.size.y - 0.3))
	var c := hall.get_center().x
	var zb := hall.position.y + 0.3
	street.part("altar", Transform3D(Basis.from_scale(Vector3(1.9, 1.5, 1.4)), Vector3(c, y0, zb + 0.75)), Color.WHITE, -0.12)
	furn.solid_box("wood_dark", Vector3(c, 0.75, zb + 0.7), Vector3(4.2, 1.5, 1.1))
	for k in 2:
		street.part("altar", Transform3D(Basis.from_scale(Vector3(0.95, 1.2, 1.1)), Vector3(c + (k * 2 - 1) * 4.9, y0, zb + 0.6)), Color.WHITE, -0.15)
		furn.solid_box("wood_dark", Vector3(c + (k * 2 - 1) * 4.9, 0.6, zb + 0.55), Vector3(2.1, 1.2, 0.9))
		street.part("offering_table", Transform3D(Basis.IDENTITY, Vector3(c + (k * 2 - 1) * 1.15, y0, zb + 2.6)), Color.WHITE, 0.15)
		street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 1.9), Vector3(c + (k * 2 - 1) * 2.6, top - 0.35, hall.end.y - 2.6)), 1.0)
	furn.solid_box("wood_light", Vector3(c, 0.45, zb + 2.6), Vector3(4.4, 0.9, 0.8))
	street.part("censer", Transform3D(Basis.from_scale(Vector3.ONE * 1.25), Vector3(c, y0, hall.end.y + 2.6)), Color.WHITE, 0.2)
	furn.solid_box("granite_dark", Vector3(c, 0.7, hall.end.y + 2.6), Vector3(1.3, 1.4, 1.0))
	street._light(Vector3(c, 3.6, zb + 2.4), Color(1.0, 0.72, 0.42), 10.0, 2.4, 1.0)
	street.hang("tamsui:ts_temple", Vector3(c, top - 1.15, hall.end.y + 0.55), Vector3(0, 0, 1), 3.4, 0.04)
	for k in 3:   # red lanterns over the forecourt
		var a := Vector3(t.position.x + 0.4, 4.6, hall.end.y + 1.4 + k * 1.4)
		var b := Vector3(t.end.x - 0.4, 4.6, hall.end.y + 1.4 + k * 1.4)
		street.cable(a, b, 0.5, 0.010)
		for i in range(1, 10):
			var q := i / 10.0
			street.lantern(Transform3D(Basis.IDENTITY, a.lerp(b, q) - Vector3(0, 2.0 * q * (1.0 - q), 0)))


## The shop containers: in each open lot, against its back wall, facing the street.
func _containers() -> void:
	for s in SHOPS:
		var side := float(s[0])
		var x := _lot_centre(float(s[1]), side)
		var pos := Vector3(x - 1.6, G, side * (BACK - 0.6))
		containers.append(InteriorKit.container(geo, s[3], pos, Vector3(0, 0, -side), s[2], load("res://game/items/loot_tables/%s.tres" % s[4]), s[5]))
	var cv := _lot_centre(0.0, 1.0)   # the convenience store's drinks fridge, by its west party wall
	containers.append(InteriorKit.container(geo, "fridge", Vector3(cv - 3.4, G, BACK - 0.6), Vector3(0, 0, -1), "ts_convenience_drinks",
		load("res://game/items/loot_tables/store_drinks.tres"), "Drinks fridge"))
	for c in CONTAINERS:
		var g : Array[StringName] = []
		if c.size() > 6:
			g.assign(c[6])
		var at_ := VehicleModels.spot(c, _boots)
		containers.append(InteriorKit.container(geo, at_[0], at_[1], at_[2], c[0], load("res://game/items/loot_tables/%s.tres" % c[4]), c[5], g))


## The centre of the lot that holds [param x] in the row on [param side].
func _lot_centre(x: float, side: float) -> float:
	for seg in (NORTH_SEGS if side < 0.0 else SOUTH_SEGS):
		if x >= seg.x and x <= seg.y:
			var n := maxi(1, int(round((seg.y - seg.x) / 8.0)))
			var w : float = (seg.y - seg.x) / n
			return seg.x + (floor((x - seg.x) / w) + 0.5) * w
	return x


## The town behind the old street: walk-ups in rows, lanes between them; the gardens below the fort.
func _blocks() -> void:
	for i in BLOCKS.size():
		var r : Rect2 = BLOCKS[i][0]
		var n := maxi(1, roundi(r.size.x / 9.0))
		var w := r.size.x / n
		for k in n:
			var x0 := r.position.x + k * w
			var tall := clampi(roundi((float(BLOCKS[i][1]) - GROUND_H) / STOREY) + 1 + int(_rand(Vector3(x0, i, 5), 6) * 2.4) - 1, 2, 5)
			var opt := {"kind": "gate" if k % 3 == 1 else "closed", "over": 0.9 if (k + i) % 3 else 0.0, "style": int(_rand(Vector3(x0, i, 5), 7) * 900.0), "clutter": 0.6, "rear": ""}
			if k == 0:
				opt["side0"] = ""
			if k == n - 1:
				opt["side1"] = ""
			street.house(0, x0, x0 + w, r.end.y, r.position.y, 1.0, tall, opt)
	for lane : Array in [[Vector2(-126.0, -78.0), -25.0], [Vector2(0.0, 52.0), -23.0], [Vector2(78.0, 120.0), -23.0]]:   # poles and wires behind the old street
		var feet := []
		var x : float = lane[0].x + 4.0
		while x < lane[0].y:
			feet.append(Vector3(x, G, lane[1]))
			x += 21.0
		street.side_line(feet, Vector3(0, 0, -1))
	# A garden between the town and the hill, either side of the lane up; trees.
	for r in [Rect2(-70.0, -60.0, 26.0, 36.0), Rect2(-36.0, -60.0, 26.0, 36.0)]:
		deco.box("grass", Vector3(r.get_center().x, G + 0.01, r.get_center().y), Vector3(r.size.x, 0.02, r.size.y))
		street.lawn(r, G + 0.02, [], 0.55)
		for k in 5:
			var at := Vector3(r.position.x + 4.0 + _rand(Vector3(k, r.position.x, 0), 31) * (r.size.x - 8.0), G, r.position.y + 5.0 + k * 6.6)
			_tree(at, ["tree_camphor", "tree_slim", "palm", "tree_camphor", "tree_slim"][k], 0.85 + 0.3 * _rand(at, 32))
		for k in 4:
			var b := Vector3(r.position.x + 3.0 + k * 6.6, G, r.end.y - 1.2)
			street.part("hedge", Transform3D(Basis.IDENTITY, b), Color.WHITE, 0.4)
	street.part("park_bench", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-46.2, G, -36.0)), Color.WHITE, 0.4)
	street.part("park_bench", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-33.8, G, -44.0)), Color.WHITE, 0.4)
#endregion


#region The promenade and the station
func _promenade() -> void:
	var p := PROMENADE
	deco.box("granite_red", Vector3(p.get_center().x, G + 0.01, BANK_Z - 4.0), Vector3(p.size.x, 0.02, 6.0))   # the riverside walk
	deco.box("granite_walk", Vector3(p.get_center().x, G + 0.012, BANK_Z - 0.55), Vector3(p.size.x, 0.024, 0.9))
	for k in 14:   # banyans in stone rings, benches, lamps
		var x := p.position.x + 10.0 + k * 20.0
		var tree := Vector3(x, G, 30.0 + 1.6 * sin(k * 2.1))
		var big := 1.05 + 0.4 * _rand(tree, 41)
		_tree(tree, "banyan" if k % 5 != 3 else "tree_camphor", big)
		for a in 8:   # the ring of stone to sit on
			var ang := a * PI * 0.25
			street.walls.box(street._m("paint_stone"), tree + Vector3(cos(ang) * 1.62, 0.21, sin(ang) * 1.62), Vector3(0.42, 0.42, 1.38), Basis(Vector3.UP, -ang))
			furn.solid_box("concrete", tree + Vector3(cos(ang) * 1.62, 0.21, sin(ang) * 1.62), Vector3(0.42, 0.42, 1.38), Basis(Vector3.UP, -ang))
		street.walls.cylinder(street._m("raw"), tree + Vector3(0, 0.02, 0), 1.5, 1.5, 0.26, 12)
		street.part("park_bench", Transform3D(Basis(Vector3.UP, PI if k % 2 else 0.0), Vector3(x + 6.0, G, 40.0)), Color.WHITE, 0.4)
		furn.solid_box("wood_dark", Vector3(x + 6.0, 0.25, 40.0), Vector3(1.8, 0.5, 0.5))
		street.part("lamp_river", Transform3D(Basis.IDENTITY, Vector3(x + 10.0, G, BANK_Z - 0.62)), Color.WHITE, 0.4)      # at the railing: nobody between them
		furn.solid_box("black_metal", Vector3(x + 10.0, 2.0, BANK_Z - 0.62), Vector3(0.16, 4.0, 0.16))
		street._light(Vector3(x + 10.0, 3.8, BANK_Z - 1.6), Color(1.0, 0.90, 0.72), 11.0, 1.2)
		if k % 4 == 2:
			street.part("lifebuoy", Transform3D(Basis(Vector3.UP, PI), Vector3(x + 4.0, G, BANK_Z - 0.55)), Color.WHITE, 0.3)
		if k % 3 == 1:   # bicycles left against the railing
			for b in 3:
				street.part("bicycle", Transform3D(Basis(Vector3.UP, 0.12 * b), Vector3(x - 4.0 + b * 1.1, G, BANK_Z - 0.9 - 0.12 * b)), [Color(0.80, 0.42, 0.06), Color(0.10, 0.30, 0.52), Color(0.62, 0.62, 0.60)][(b + k) % 3], 0.3)
	# The railing along the bank, open at the ferry pier.
	for r in [Vector2(BASIN.end.x + 0.3, PIER.position.x), Vector2(PIER.end.x, LAND.end.x)]:
		street.railing(Vector3(r.x, G, BANK_Z - 0.3), Vector3(r.y, G, BANK_Z - 0.3), 1.1, "rail_green")
	# Two snack kiosks and the ferry's ticket booth.
	for k in [[Vector3(-40.0, G, 46.0), Color(0.72, 0.10, 0.08)], [Vector3(96.0, G, 46.0), Color(0.08, 0.28, 0.55)], [Vector3(40.0, G, 50.0), Color(0.06, 0.38, 0.32)]]:
		street.part("kiosk", Transform3D(Basis(Vector3.UP, PI), k[0]), k[1], 0.35)
		furn.solid_box("white_paint", (k[0] as Vector3) + Vector3(0, 1.25, 0), Vector3(3.0, 2.5, 2.3))
		street.sign_at("m_drink", Transform3D(Basis.IDENTITY, (k[0] as Vector3) + Vector3(-0.55, 1.55, 1.13)), 0.04)
		street.sign_at("p_show", Transform3D(Basis.IDENTITY, (k[0] as Vector3) + Vector3(0.85, 1.45, 1.11)), 0.01)
	for k in 8:   # parasols by the kiosks
		var at := Vector3([-46.0, -34.5, -49.0, 90.5, 102.0, 105.0, 33.0, -31.0][k], G, [44.0, 45.5, 48.0, 44.5, 46.5, 43.0, 46.5, 48.5][k])
		street.part("parasol", Transform3D(Basis(Vector3.UP, k * 0.7), at), [Color(0.70, 0.14, 0.10), Color(0.10, 0.34, 0.58), Color(0.10, 0.42, 0.30)][k % 3], 0.35)
		furn.solid_box("wood_light", at + Vector3(0, 0.38, 0), Vector3(0.7, 0.76, 0.7))
	var carts := ["cart_grill", "cart_fry", "cart_drink", "cart_darts", "cart_steam", "cart_grill", "cart_fruit", "cart_clothes"]
	for k in carts.size():   # snack carts under the backs of the old street, facing the walk
		var at := Vector3([-72.0, -64.0, -22.0, -12.0, 18.0, 54.0, 62.0, 84.0][k], G, 25.6)
		street.part(carts[k], Transform3D(Basis(Vector3.UP, 0.10 * sin(k * 3.0)), at), Color(0.62, 0.12, 0.08), 0.4)
		furn.solid_box("steel_brushed", at + Vector3(0, 0.6, 0), Vector3(2.3, 1.2, 1.2))
	for k in 5:
		street.part(["net_heap", "bollard", "litter_box", "net_heap", "bags"][k], Transform3D(Basis(Vector3.UP, k * 1.3), Vector3([-120.0, 34.8, 20.0, 118.0, -58.0][k], G, [54.4, 57.2, 53.0, 54.6, 43.0][k])), Color.WHITE, 0.4)
	# The ferry pier out into the river, and the ferry tied up alongside.
	shell.box("concrete", Vector3(PIER.get_center().x, G - 0.215, PIER.get_center().y + 0.25), Vector3(PIER.size.x, 0.37, PIER.size.y - 0.5))
	shell.box("plank", Vector3(PIER.get_center().x, G - 0.015, PIER.get_center().y + 0.25), Vector3(PIER.size.x + 0.06, 0.03, PIER.size.y - 0.5))
	for k in 6:
		for x in [PIER.position.x + 0.3, PIER.end.x - 0.3]:
			furn.cylinder("concrete", Vector3(x, -3.5, PIER.position.y + 3.0 + k * 6.0), 0.24, 0.24, 3.1, 10)
	for x in [PIER.position.x + 0.1, PIER.end.x - 0.1]:
		street.railing(Vector3(x, G, PIER.position.y + 1.0), Vector3(x, G, PIER.end.y), 1.1, "rail_green")
	street.railing(Vector3(PIER.position.x + 0.1, G, PIER.end.y - 0.1), Vector3(PIER.end.x - 0.1, G, PIER.end.y - 0.1), 1.1, "rail_green")
	for k in 4:
		street.part("bollard", Transform3D(Basis(Vector3.UP, k * 1.9), Vector3(PIER.end.x - 0.6, G, PIER.position.y + 6.0 + k * 8.0)), Color.WHITE, 0.4)
	street.part("lifebuoy", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(PIER.position.x + 0.35, G, 76.0)), Color.WHITE, 0.3)
	street.part("lamp_river", Transform3D(Basis.IDENTITY, Vector3(PIER.get_center().x - 1.6, G, PIER.end.y - 0.9)), Color.WHITE, 0.4)   # (Two Tickets: she waits under it)
	furn.solid_box("black_metal", Vector3(PIER.get_center().x - 1.6, 2.0, PIER.end.y - 0.9), Vector3(0.16, 4.0, 0.16))
	var f := Vector3(PIER.end.x + 3.4, SEA_Y, 76.0)
	street.part("ferry", Transform3D(Basis(Vector3.UP, -PI * 0.5), f + Vector3(0, 0.05, 0)), Color.WHITE, 0.4)
	furn.solid_box("hull_white", f + Vector3(0, 0.5, 0), Vector3(5.4, 1.2, 18.0))
	furn.solid_box("hull_white", f + Vector3(0, 2.1, -1.8), Vector3(4.4, 2.0, 11.6))
	for k in 9:   # sampans and fishing boats moored off the bank
		var small := k % 3 != 1
		var at := Vector3([-136.0, -112.0, -88.0, -52.0, -20.0, 8.0, 74.0, 104.0, 138.0][k], SEA_Y, [62.0, 66.0, 61.4, 63.0, 67.0, 61.6, 62.6, 68.0, 62.2][k])
		street.part("boat_small" if small else "boat_fishing", Transform3D(Basis(Vector3.UP, 0.25 * sin(k * 2.7) + (PI if k % 2 else 0.0)) * Basis(Vector3.RIGHT, 0.03 * sin(k)), at + Vector3(0, 0.06 if small else 0.0, 0)),
			[Color(0.10, 0.28, 0.50), Color(0.55, 0.14, 0.10), Color(0.12, 0.36, 0.28), Color(0.70, 0.52, 0.12)][k % 4], 0.45)
		if at.z < 64.0:
			street.part("bollard", Transform3D(Basis(Vector3.UP, k * 0.8), Vector3(at.x + 2.6, G, BANK_Z - 0.75)), Color.WHITE, 0.4)
			street.cable(Vector3(at.x + 2.6, G + 0.3, BANK_Z - 0.75), Vector3(at.x + 2.2, SEA_Y + 0.6, at.z - 0.6), 0.15, 0.016)
	# The bus bays east of the promenade: markings and two buses left where they stopped.
	for k in 3:
		street.mark("", Vector3(130.0 + k * 18.0, G + 0.012, 14.0), 0.0, Color(0.80, 0.79, 0.74), Vector2(14.0, 0.15), 0.75)
		street.mark("", Vector3(130.0 + k * 18.0, G + 0.012, 21.0), 0.0, Color(0.80, 0.79, 0.74), Vector2(14.0, 0.15), 0.75)
	for b in [Vector3(140.0, G, 18.0), Vector3(164.0, G, 30.0)]:
		VehicleModels.leave(self, furn, VehicleModels.along_x(b), "bus")


## MRT Tamsui Station: a long red-tiled hall north of the plaza, arched along its front; the plaza with
## planters and a bus shelter.
func _station() -> void:
	var s := STATION
	# The body, with the store's footprint cut out below its roof (WP-152 stage 1).
	var cut := STORE_CARVE
	var roof := G + (load(STORE_LAYOUT) as StoreLayout).ceiling_height + 0.9   # the store's roof top
	for r in [Rect2(s.position.x, s.position.y, cut.position.x - s.position.x, s.size.y), Rect2(cut.end.x, s.position.y, s.end.x - cut.end.x, s.size.y),
			Rect2(cut.position.x, s.position.y, cut.size.x, cut.position.y - s.position.y)]:
		shell.box("station_wall", Vector3(r.get_center().x, STATION_H * 0.5, r.get_center().y), Vector3(r.size.x, STATION_H, r.size.y))
	shell.box("station_wall", Vector3(cut.get_center().x, (roof + STATION_H) * 0.5, cut.get_center().y), Vector3(cut.size.x, STATION_H - roof, cut.size.y))
	# Brick, bands of washed stone, a tiled roof, gables (after Fort San Domingo's consulate, as the real one is)
	street.pitched_roof(s, STATION_H, 4.0, 1.1, true, "old_brick")
	for z : float in [s.position.y - 0.06, s.end.y + 0.06]:
		for y : float in [STATION_H - 0.18, 5.05]:
			if y < 6.0 and z > s.end.y:
				street.walls.box(street._m("paint_stone"), Vector3((cut.end.x + s.end.x) * 0.5 + 0.1, y, z), Vector3(s.end.x - cut.end.x, 0.28, 0.24))
			else:
				street.walls.box(street._m("paint_stone"), Vector3(s.get_center().x, y, z), Vector3(s.size.x + 0.3, 0.36 if y > 6.0 else 0.28, 0.24))
	for x : float in [s.position.x - 0.06, s.end.x + 0.06]:
		for y : float in [STATION_H - 0.18, 5.05]:
			street.walls.box(street._m("paint_stone"), Vector3(x, y, s.get_center().y), Vector3(0.24, 0.30, s.size.y + 0.2))
		for k in 4:
			street.part("win_old", Transform3D(Basis(Vector3.UP, PI * 0.5 * signf(x - s.get_center().x)), Vector3(x + signf(x - s.get_center().x) * 0.10, 5.45, s.position.y + 2.6 + k * 4.3)), Color.WHITE, 0.3)
	var at := StreetKit.along_x(cut.end.x + 0.3, s.end.x, s.end.y, 1.0)   # the arcade: brick arches a metre before the glass
	var w := s.end.x - cut.end.x - 0.3
	const BAYS := 6
	var pw := w / BAYS
	for k in BAYS + 1:
		var x := clampf(pw * k - 0.3, 0.0, w - 0.6)
		street._box(at, "old_brick", Vector3(x, G, 0.0), Vector3(x + 0.6, 4.95, 0.98))
		street._box(at, "paint_stone", Vector3(x - 0.05, G, 0.0), Vector3(x + 0.65, 0.5, 1.03))
		street._box(at, "paint_stone", Vector3(x - 0.05, 2.62, 0.0), Vector3(x + 0.65, 2.80, 1.04))
		furn.solid_box("concrete", at * Vector3(x + 0.3, 2.4, 0.5), Vector3(0.6, 4.8, 1.0))
		if k < BAYS:
			var x1 := clampf(pw * (k + 1) - 0.3, 0.0, w - 0.6)
			street.arch(at, x + 0.6, x1, 2.80, 4.95, 0.30, 0.95, "old_brick")
			street.part("shopfront" if k % 2 else "shopfront_b", at * Transform3D(Basis.from_scale(Vector3((x1 - x - 0.6) / 3.0, 1.35, 1.0)), Vector3((x + 0.6 + x1) * 0.5, G, 0.14)), Color(0.20, 0.24, 0.24), 0.3)
			street.part("win_old", StreetKit.at_wall(at, (x + 0.6 + x1) * 0.5 - 0.9, 5.45, 0.16), Color.WHITE, 0.3)
			street.part("win_old", StreetKit.at_wall(at, (x + 0.6 + x1) * 0.5 + 0.9, 5.45, 0.16), Color.WHITE, 0.3)
	street._box(at, "paint_stone", Vector3(-0.1, 4.95, 0.0), Vector3(w + 0.1, 5.20, 1.10))
	for k in 3:
		street.part("win_old", Transform3D(Basis.IDENTITY, Vector3(cut.position.x + 1.6 + k * 2.9, 5.55, s.end.y + 0.16)), Color.WHITE, 0.3)
	var pz := PLAZA
	deco.box("granite_walk", Vector3(pz.get_center().x, G + 0.01, pz.get_center().y - 0.1), Vector3(pz.size.x, 0.02, pz.size.y - 0.2))   # up to the kerb (WP-093)
	for k in 4:   # planters, a hedge and a palm in each
		var c := Vector3(pz.position.x + 6.0 + k * 13.0, G, -12.0)
		street.walls.box(street._m("paint_stone"), c + Vector3(0, 0.27, 0), Vector3(3.2, 0.54, 1.5))
		street.walls.box(street._m("raw"), c + Vector3(0, 0.555, 0), Vector3(3.3, 0.07, 1.6))
		furn.solid_box("concrete", c + Vector3(0, 0.3, 0), Vector3(3.2, 0.6, 1.5))
		for sx : float in [-0.72, 0.72]:
			street.part("hedge", Transform3D(Basis.from_scale(Vector3(0.58, 0.7, 1.05)), c + Vector3(sx, 0.52, 0)), Color.WHITE, 0.3)
		if k != 1:
			street.part("palm", Transform3D(Basis(Vector3.UP, k * 1.7) * Basis.from_scale(Vector3.ONE * (0.85 + 0.1 * k)), c + Vector3(0, 0.4, 0)), Color.WHITE, 0.3)
	for x : float in [133.0, 151.0, 178.0]:
		street.part("lamp_river", Transform3D(Basis.from_scale(Vector3(1.0, 1.15, 1.0)), Vector3(x, G, -8.0 if x > 140.0 else -18.0)), Color.WHITE, 0.4)
		furn.solid_box("black_metal", Vector3(x, 2.2, -8.0 if x > 140.0 else -18.0), Vector3(0.18, 4.4, 0.18))
		street._light(Vector3(x, 4.2, -9.0 if x > 140.0 else -18.6), Color(1.0, 0.90, 0.72), 15.0, 1.6)
	street.part("bus_shelter", Transform3D(Basis(Vector3.UP, PI), Vector3(170.0, G, -8.2)), Color.WHITE, 0.3)
	furn.solid_box("steel_brushed", Vector3(170.0, 1.3, -7.6), Vector3(5.2, 2.6, 0.12))
	furn.solid_box("steel_brushed", Vector3(167.5, 1.2, -8.2), Vector3(0.16, 2.1, 1.3))
	furn.solid_box("steel_brushed", Vector3(171.2, 0.25, -7.92), Vector3(2.2, 0.5, 0.4))
	for k in 7:   # bicycles for hire
		street.part("bicycle", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.05 * sin(k * 5.0)), Vector3(131.0 + k * 0.72, G, -23.6)), Color(0.78, 0.44, 0.05), 0.3)
	furn.solid_box("steel_brushed", Vector3(133.2, 0.5, -23.6), Vector3(4.9, 1.0, 1.4))
	street.part("cabinet", Transform3D(Basis.IDENTITY, Vector3(129.6, G, -24.2)), Color.WHITE, 0.4)
	street.part("counter_kitchen", Transform3D(Basis(Vector3.UP, 0.0), Vector3(150.0, G, -22.6)), Color.WHITE, 0.3)      # the kiosk's counter, its awning
	furn.solid_box("wood_light", Vector3(150.0, 0.5, -22.6), Vector3(2.8, 1.0, 1.0))
	street.part("tarp", Transform3D(Basis.from_scale(Vector3(0.62, 0.6, 0.27)), Vector3(150.0, 2.62, -22.4)), Color(0.70, 0.12, 0.09), 0.4)
	for x in [148.2, 151.8]:
		furn.box("black_metal", Vector3(x, 1.25, -21.2), Vector3(0.06, 2.5, 0.06))
	for k in 5:
		street.part(["litter_case", "litter_bag", "litter_box", "litter_paper", "seats"][k], Transform3D(Basis(Vector3.UP, k * 1.1), Vector3([158.0, 137.0, 147.0, 163.0, 156.0][k], G + 0.02, [-17.0, -9.0, -18.5, -21.0, -23.9][k])), Color(0.2, 0.3, 0.4), 0.4)
#endregion


#region The hill and Fort San Domingo
## The terrace (6 m), its retaining walls, the ramped lane up from the old street, the fort and its lawn.
func _hill() -> void:
	var t := TERRACE
	shell.box("stone_grey", Vector3(t.get_center().x, TERRACE_H * 0.5 - 0.25, t.get_center().y), Vector3(t.size.x, TERRACE_H + 0.5, t.size.y))
	street.walls.box(street._m("paint_stone"), Vector3(t.get_center().x, TERRACE_H - 0.12, t.end.y + 0.06), Vector3(t.size.x + 0.3, 0.24, 0.24))
	deco.box("grass", Vector3(t.get_center().x, TERRACE_H + 0.01, t.get_center().y - 6.0), Vector3(t.size.x - 2.0, 0.02, t.size.y - 14.0))
	street.lawn(Rect2(t.position.x + 1.0, t.position.y + 1.0, t.size.x - 2.0, t.size.y - 14.0), TERRACE_H + 0.02, [FORT, Rect2(RAMP.get_center().x - 2.5, FORT.end.y, 5.0, 40.0)], 0.52)
	deco.box("granite_red", Vector3(t.get_center().x, TERRACE_H + 0.012, t.end.y - 4.0), Vector3(t.size.x - 2.0, 0.024, 6.0))
	deco.box("granite_red", Vector3(RAMP.get_center().x, TERRACE_H + 0.014, (FORT.end.y + t.end.y - 7.0) * 0.5), Vector3(5.0, 0.028, t.end.y - 7.0 - FORT.end.y))
	# The lane up: a ramp from the old street's lane (z -24) to the terrace's edge (z -60), railed.
	var run := RAMP.size.y
	var len := sqrt(run * run + TERRACE_H * TERRACE_H)
	var ang := atan2(TERRACE_H, run)
	var nrm := Vector3(0, cos(ang), sin(ang))   # the slab's top normal (it rises to -z)
	var top_mid := Vector3(RAMP.get_center().x, TERRACE_H * 0.5, RAMP.get_center().y)
	shell.box("granite_red", top_mid - nrm * 0.2, Vector3(RAMP.size.x, 0.4, len), Basis(Vector3.RIGHT, ang))
	for i in 12:   # stone under it, a slice per 3 m (each just below the slab's underside at its low end)
		var z0 := RAMP.end.y - i * 3.0
		var hgt := TERRACE_H * (i * 3.0) / run - 0.5
		if hgt > 0.05:
			shell.box("stone_grey", Vector3(RAMP.get_center().x, hgt * 0.5, z0 - 1.5), Vector3(RAMP.size.x, hgt, 3.0))
	for x in [RAMP.position.x - 0.1, RAMP.end.x + 0.1]:   # a kerb and a railing either side, along the slope
		street.railing(Vector3(x, G + 0.02, RAMP.end.y), Vector3(x, TERRACE_H + 0.02, RAMP.position.y), 1.1, "rail_green")
		street.walls.box(street._m("paint_stone"), top_mid + Vector3(x - top_mid.x, 0, 0) + nrm * 0.03, Vector3(0.24, 0.5, len), Basis(Vector3.RIGHT, ang))
	# Railings round the terrace's edge, open at the top of the lane.
	for r in [Vector2(t.position.x, RAMP.position.x), Vector2(RAMP.end.x, t.end.x)]:
		street.railing(Vector3(r.x, TERRACE_H, t.end.y - 0.2), Vector3(r.y, TERRACE_H, t.end.y - 0.2), 1.1, "rail_green")
	_fort()
	# The lawn: old guns that look down the river, big trees, a hedge along the path.
	for k in 4:
		var x : float = [-64.0, -58.5, -24.0, -17.5][k]
		street.part("cannon", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, TERRACE_H + 0.02, -69.5)), Color.WHITE, 0.4)
		furn.solid_box("granite_dark", Vector3(x, TERRACE_H + 0.45, -69.5), Vector3(0.9, 0.9, 2.3))
	for tr : Array in [[Vector3(-62.0, TERRACE_H, -82.0), "banyan", 1.25], [Vector3(-64.0, TERRACE_H, -97.0), "tree_camphor", 1.2], [Vector3(-17.0, TERRACE_H, -84.0), "tree_camphor", 1.3],
			[Vector3(-19.0, TERRACE_H, -98.0), "banyan", 1.1], [Vector3(-56.0, TERRACE_H, -73.6), "palm", 1.0], [Vector3(-24.4, TERRACE_H, -73.6), "palm", 1.1]]:
		_tree(tr[0], tr[1], tr[2])
	for k in 5:
		for x : float in [-43.6, -36.4]:
			if k < 4:
				street.part("hedge", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.82, 0.6, 0.7)), Vector3(x, TERRACE_H, -69.0 - k * 1.9)), Color.WHITE, 0.3)
	# The gift shop's kiosk by the lane's top.
	street.part("kiosk", Transform3D(Basis.IDENTITY, Vector3(-20.0, TERRACE_H, -67.6)), Color(0.55, 0.13, 0.09), 0.3)
	furn.solid_box("white_paint", Vector3(-20.0, TERRACE_H + 1.25, -67.6), Vector3(3.0, 2.5, 2.2))


## The fort: thick red walls on a batter, blind arches, small deep windows, a parapet with turrets at its corners; the flags of all who held it.
func _fort() -> void:
	var f := FORT
	var y0 := TERRACE_H
	var top := TERRACE_H + FORT_H
	shell.box("fort_red", Vector3(f.get_center().x, y0 + FORT_H * 0.5, f.get_center().y), Vector3(f.size.x, FORT_H, f.size.y))
	var red := StreetKit.wall_material("paint_fort", y0 + 4.3, 4.3, y0)
	var pale := StreetKit.wall_material("paint_stone", y0 + 4.3, 4.3, y0)
	street.walls.set_material("fort", red)
	street.walls.set_material("fort_trim", pale)
	for side in 4:
		var long := f.size.x if side % 2 == 0 else f.size.y
		var at : Transform3D = [StreetKit.along_x(f.position.x, f.end.x, f.end.y, 1.0), StreetKit.along_z(f.position.y, f.end.y, f.end.x, 1.0), StreetKit.along_x(f.position.x, f.end.x, f.position.y, -1.0),
			StreetKit.along_z(f.position.y, f.end.y, f.position.x, -1.0)][side]
		const N := 5
		var pw := long / N
		for k in N + 1:   # buttresses that lean in
			var x := clampf(pw * k, 0.45, long - 0.45)
			street._box(at, "fort", Vector3(x - 0.45, y0, 0.0), Vector3(x + 0.45, y0 + 4.02, 0.50))
			street._box(at, "fort_trim", Vector3(x - 0.50, y0, 0.0), Vector3(x + 0.50, y0 + 0.35, 0.56))
			furn.solid_box("concrete", at * Vector3(x, y0 + 2.0, 0.25), Vector3(0.9, 4.0, 0.5), at.basis)
			if k < N:
				var a := x + 0.45
				var b := clampf(pw * (k + 1), 0.45, long - 0.45) - 0.45
				street.arch(at, a, b, y0 + 2.1, y0 + 4.02, 0.02, 0.44, "fort", "fort_trim")
				var c := (a + b) * 0.5
				if k == 2 and side == 0:
					street.part("gate_red", StreetKit.at_wall(at, c, y0, 0.05) * Transform3D(Basis.from_scale(Vector3(1.3, 1.25, 1.0)), Vector3.ZERO), Color(0.10, 0.26, 0.18), 0.4)
				else:
					street._box(at, "fort_trim", Vector3(c - 0.62, y0 + 0.95, 0.0), Vector3(c + 0.62, y0 + 2.95, 0.06))
					street._box(at, "shopfront_dark", Vector3(c - 0.48, y0 + 1.08, 0.0), Vector3(c + 0.48, y0 + 2.80, 0.075))
					for bar in 4:
						street._box(at, "fort_iron", Vector3(c - 0.36 + bar * 0.24 - 0.02, y0 + 1.08, 0.075), Vector3(c - 0.36 + bar * 0.24 + 0.02, y0 + 2.80, 0.11))
				street.part("win_old", StreetKit.at_wall(at, c, y0 + 5.3, 0.16), Color.WHITE, 0.4)
		street._box(at, "fort_trim", Vector3(-0.1, y0 + 4.02, 0.0), Vector3(long + 0.1, y0 + 4.28, 0.62))
		street._box(at, "fort_trim", Vector3(-0.1, y0 + FORT_H - 0.42, 0.0), Vector3(long + 0.1, y0 + FORT_H - 0.12, 0.28))
		var m := int(long / 1.5)
		for k in m:   # the parapet's teeth
			var x := long * (k + 0.5) / m
			street._box(at, "fort", Vector3(x - 0.42, y0 + FORT_H, -0.55), Vector3(x + 0.42, y0 + FORT_H + 0.95, 0.10))
			street._box(at, "fort_trim", Vector3(x - 0.46, y0 + FORT_H + 0.95, -0.59), Vector3(x + 0.46, y0 + FORT_H + 1.05, 0.14))
		street._box(at, "fort", Vector3(0.0, y0 + FORT_H - 0.02, -0.55), Vector3(long, y0 + FORT_H + 0.32, 0.06))
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.03, 0.035, 0.04)
	dark.roughness = 0.35
	street.walls.set_material("shopfront_dark", dark)
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.10, 0.09, 0.085)
	iron.roughness = 0.7
	street.walls.set_material("fort_iron", iron)
	for c : Vector3 in [Vector3(f.position.x + 0.1, top - 0.55, f.end.y - 0.1), Vector3(f.end.x - 0.1, top - 0.55, f.end.y - 0.1), Vector3(f.end.x - 0.1, top - 0.55, f.position.y + 0.1), Vector3(f.position.x + 0.1, top - 0.55, f.position.y + 0.1)]:
		street.part("bartizan", Transform3D(Basis.from_scale(Vector3.ONE * 1.15), c), Color.WHITE, 0.35)
	var flags := [Color(0.72, 0.55, 0.10), Color(0.72, 0.16, 0.08), Color(0.80, 0.66, 0.16), Color(0.12, 0.18, 0.46), Color(0.78, 0.77, 0.72), Color(0.10, 0.22, 0.50), Color(0.66, 0.08, 0.08)]
	for k in flags.size():
		street.part("flag", Transform3D(Basis(Vector3.UP, 0.35 + 0.08 * sin(k * 2.0)) * Basis.from_scale(Vector3(1.0, 0.95, 1.0)), Vector3(-62.0 + k * 3.1 + (12.0 if k > 3 else 0.0), y0, -63.2)), flags[k], 0.4)
#endregion


#region Fisherman's Wharf and the beach
## The harbour basin (water down at the sea's level), its quay walls, Lover's Bridge across it, boats in it;
## the wharf hall with a chandlery and a tackle shop; the car park north of the road.
func _wharf() -> void:
	var b := BASIN
	shell.box("concrete_dark", Vector3(b.get_center().x, G - 3.75, b.get_center().y), Vector3(b.size.x, 0.5, b.size.y))
	deco.box("sea", Vector3(b.get_center().x, SEA_Y, b.get_center().y), Vector3(b.size.x, 0.05, b.size.y))
	for w in [[Vector3(b.position.x - 0.25, G - 1.75, b.get_center().y), Vector3(0.5, 3.5, b.size.y)],
			[Vector3(b.end.x + 0.25, G - 1.75, b.get_center().y), Vector3(0.5, 3.5, b.size.y)],
			[Vector3(b.get_center().x, G - 1.75, b.position.y - 0.25), Vector3(b.size.x + 1.0, 3.5, 0.5)]]:
		shell.box("concrete", w[0], w[1])
	# The railings round the basin, open at the bridge's ends.
	for x : float in [b.position.x - 0.3, b.end.x + 0.3]:
		street.railing(Vector3(x, G, b.position.y), Vector3(x, G, BRIDGE_Z - 2.2))
		street.railing(Vector3(x, G, BRIDGE_Z + 2.2), Vector3(x, G, b.end.y))
	street.railing(Vector3(b.position.x, G, b.position.y - 0.3), Vector3(b.end.x, G, b.position.y - 0.3))
	street.railing(Vector3(LAND.position.x, G, BANK_Z - 0.3), Vector3(b.position.x - 0.3, G, BANK_Z - 0.3))   # the bank's railing west of the basin (the promenade's runs east)
	for x : float in [b.position.x - 0.25, b.end.x + 0.25]:   # the quay's coping, tyres hung on its wall
		street.walls.box(street._m("paint_stone"), Vector3(x, G - 0.108, b.get_center().y), Vector3(0.62, 0.24, b.size.y))
		for k in 6:
			street.part("tyres", Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(0.9, 0.22, 0.9)), Vector3(x + (0.27 if x < b.get_center().x else -0.52), G - 0.75, b.position.y + 4.0 + k * 6.2)), Color.WHITE, 0.5)
	# Lover's Bridge: a deck across the basin (2 cm proud of the quays) of boards, white rails, a pylon like a sail leaning over it, its stays.
	var x0 := b.position.x - 2.0
	var x1 := b.end.x + 2.0
	shell.box("white_paint", Vector3((x0 + x1) * 0.5, G - 0.245, BRIDGE_Z), Vector3(x1 - x0, 0.47, 4.0))
	shell.box("plank", Vector3((x0 + x1) * 0.5, G + 0.005, BRIDGE_Z), Vector3(x1 - x0, 0.03, 3.8))
	for z in [BRIDGE_Z - 1.95, BRIDGE_Z + 1.95]:
		var white := StandardMaterial3D.new()
		white.albedo_color = Color(0.80, 0.80, 0.77)
		white.roughness = 0.5
		street.walls.set_material("bridge_white", white)
		street.walls.box("bridge_white", Vector3((x0 + x1) * 0.5, 1.08, z), Vector3(x1 - x0, 0.09, 0.12))
		street.walls.box("bridge_white", Vector3((x0 + x1) * 0.5, 0.12, z), Vector3(x1 - x0, 0.12, 0.10))
		furn.solid_box("steel_brushed", Vector3((x0 + x1) * 0.5, 0.57, z), Vector3(x1 - x0, 1.1, 0.06))
		for k in 86:
			var x := x0 + 0.2 + k * (x1 - x0 - 0.4) / 85.0
			street.walls.box("bridge_white", Vector3(x, 0.60, z), Vector3(0.028 if k % 5 else 0.09, 0.94, 0.028 if k % 5 else 0.09))
	var foot := Vector3(b.get_center().x - 2.0, SEA_Y - 2.0, BRIDGE_Z - 3.4)
	var top := Vector3(b.get_center().x + 5.0, 19.0, BRIDGE_Z - 1.6)
	var knee := Vector3(b.get_center().x - 0.6, 8.5, BRIDGE_Z - 3.6)
	var last := foot
	for k in range(1, 9):   # the pylon: a bent mast that thins upwards
		var t := k / 8.0
		var q := foot.lerp(knee, t).lerp(knee.lerp(top, t), t)
		street.walls.tube("bridge_white", last, q, lerpf(0.62, 0.24, t - 0.06), 12, true)
		if k <= 4:
			furn.solid_box("white_paint", (last + q) * 0.5, Vector3(1.0, absf(q.y - last.y) + 0.1, 1.0))
		last = q
	for z in [BRIDGE_Z - 1.95, BRIDGE_Z + 1.95]:
		for k in 9:
			var t := 0.55 + 0.05 * k
			var from := foot.lerp(knee, t).lerp(knee.lerp(top, t), t)
			street.walls.tube("bridge_white", from, Vector3(x0 + 2.0 + k * (x1 - x0 - 4.0) / 8.0, 0.15, z), 0.022, 5)
	for k in 5:   # fishing boats and sampans tied up in the basin
		var q := Vector3([-211.2, -204.6, -189.6, -196.8, -211.6][k], SEA_Y, [49.0, 50.4, 47.0, 26.0, 26.0][k])
		street.part("boat_fishing" if k < 4 else "boat_small", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.05 * sin(k * 2.0) + (PI if k == 3 else 0.0)), q), [Color(0.08, 0.30, 0.34), Color(0.60, 0.16, 0.10), Color(0.10, 0.24, 0.50), Color(0.70, 0.66, 0.56), Color(0.12, 0.34, 0.26)][k], 0.45)
	# The wharf hall: two storeys, its ground floor open to the boardwalk (west) for the two shops.
	var h := WHARF_HALL
	shell.box("hall_wall", Vector3(h.get_center().x, 3.6 + 2.4, h.get_center().y), Vector3(h.size.x, 4.8, h.size.y))
	for w in [[Vector3(h.end.x - 0.1, 1.8, h.get_center().y), Vector3(0.2, 3.6, h.size.y)],
			[Vector3(h.get_center().x, 1.8, h.position.y + 0.1), Vector3(h.size.x, 3.6, 0.2)],
			[Vector3(h.get_center().x, 1.8, h.end.y - 0.1), Vector3(h.size.x, 3.6, 0.2)],
			[Vector3(h.get_center().x, 1.8, h.get_center().y), Vector3(h.size.x, 3.6, 0.2)]]:
		shell.box("hall_wall", w[0], w[1])
	deco.box("terrazzo", Vector3(h.get_center().x, G + 0.01, h.get_center().y), Vector3(h.size.x - 0.4, 0.02, h.size.y - 0.4))
	street.pitched_roof(h, 8.4, 2.6, 1.2, true, "white_long")
	street.gable(StreetKit.along_z(h.position.y, h.end.y, h.end.x, 1.0), h.size.y, 8.4, "", "tin_blue")
	street.gable(StreetKit.along_x(h.position.x, h.end.x, h.end.y, 1.0), h.size.x, 8.4, next_banner(), "")
	street.gable(StreetKit.along_x(h.position.x, h.end.x, h.position.y, -1.0), h.size.x, 8.4, "", "")
	var hw := StreetKit.along_z(h.position.y, h.end.y, h.position.x, -1.0)
	for k in 5:   # upstairs: a balcony of windows over the shops' awnings
		street.part("win_strip" if k % 2 else "win_strip_b", StreetKit.at_wall(hw, 1.9 + k * 3.55, 5.5, 0.06), Color.WHITE, 0.4)
	for k in 2:
		street.part("tin_canopy", StreetKit.at_wall(hw, 4.6 + k * 8.8, 3.25, 0.02) * Transform3D(Basis.from_scale(Vector3(2.75, 1.0, 1.5)), Vector3.ZERO), Color(0.25, 0.42, 0.56), 0.5)
	_light(Vector3(h.position.x + 6.0, 3.0, h.position.y + 4.5), Color(1.0, 0.92, 0.8), 0.7, 9.0)
	_light(Vector3(h.position.x + 6.0, 3.0, h.end.y - 4.5), Color(1.0, 0.92, 0.8), 0.7, 9.0)
	# Inside: painted walls, a boarded ceiling, tubes; the ship chandler's to the north, the tackle shop to the south (WP-204: they were two empty halls).
	deco.set_material("wharf_wall", StreetKit.wall_material("indoor_school", G + 3.6, 3.6, G))
	for k in 2:
		var bay := Rect2(h.position.x, h.position.y + 0.2 + k * (h.size.y * 0.5 - 0.1), h.size.x - 0.2, h.size.y * 0.5 - 0.3)
		StreetKit.line_room(deco, "wharf_wall", bay, G, 3.6, [["w", bay.position.y, bay.end.y, G, 3.6]])
		deco.box("wharf_wall", Vector3(bay.get_center().x, 3.594, bay.get_center().y), Vector3(bay.size.x, 0.012, bay.size.y))
		for i in 3:
			street.part("office_lamp", Transform3D(Basis.IDENTITY, Vector3(bay.position.x + 4.5 + i * 8.0, 3.585, bay.get_center().y)), Color.WHITE, -0.35)
		var back := bay.end.x - 0.02
		var south := bay.end.y - 0.02
		if k == 0:
			for i in 3:
				street.part("chandler_goods", Transform3D(Basis(Vector3.UP, PI), Vector3(h.position.x + 9.0 + i * 3.4, G + 0.02, south)), Color.WHITE, -0.4)
				furn.solid_box("wood_dark", Vector3(h.position.x + 9.0 + i * 3.4, 0.45, south - 0.36), Vector3(2.4, 0.9, 0.7))
			for i in 2:
				street.part("engine", Transform3D(Basis(Vector3.UP, PI * 0.5 + i * 0.3) * Basis.from_scale(Vector3.ONE * 0.8), Vector3(back - 5.0, G + 0.02, bay.position.y + 3.0 + i * 1.9)), Color.WHITE, -0.4)
				furn.solid_box("engine", Vector3(back - 5.0, 0.6, bay.position.y + 3.0 + i * 1.9), Vector3(0.8, 1.2, 0.7))
				street.part("jerrycans", Transform3D(Basis(Vector3.UP, 0.4 + i), Vector3(h.position.x + 12.6 + i * 2.6, G + 0.02, bay.position.y + 4.2)), Color.WHITE, -0.4)
			street.part("lifebuoy", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(h.position.x + 4.4, G + 0.02, south - 0.4)), Color.WHITE, 0.3)
		else:
			for i in 5:
				street.part("rod_rack", Transform3D(Basis(Vector3.UP, PI), Vector3(h.position.x + 6.4 + i * 2.7, G + 0.02, south)), Color.WHITE, -0.4)
				furn.solid_box("wood_light", Vector3(h.position.x + 6.4 + i * 2.7, 0.9, south - 0.12), Vector3(2.4, 1.8, 0.24))
			for i in 2:   # bait and ice
				street.part("st_freezer", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(back - 0.36, G + 0.02, bay.position.y + 2.2 + i * 1.1)), Color.WHITE, -0.4)
				furn.solid_box("white_paint", Vector3(back - 0.36, 0.45, bay.position.y + 2.2 + i * 1.1), Vector3(0.6, 0.9, 1.0))
				street.part("table_set", Transform3D(Basis(Vector3.UP, 0.4 + i * 1.7), Vector3(h.position.x + 11.0 + i * 5.0, G + 0.02, bay.get_center().y + 0.6)), Color.WHITE, -0.4)
				furn.solid_box("wood_light", Vector3(h.position.x + 11.0 + i * 5.0, 0.38, bay.get_center().y + 0.6), Vector3(1.0, 0.76, 0.62))
			street.part("fan_floor", Transform3D(Basis(Vector3.UP, 0.8), Vector3(h.position.x + 8.4, G + 0.02, bay.position.y + 3.2)), Color.WHITE, -0.3)
		street.part("noticeboard", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(back, 1.7, bay.position.y + 2.6 + k * 0.4)), Color.WHITE, -0.4)
		street.part("calendar", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(back, 1.7, bay.position.y + 1.2)), Color.WHITE, -0.4)
		street.part("boxes_home", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(back - 0.55, G + 0.02, south - 1.6)), Color.WHITE, -0.4)
		furn.solid_box("cardboard", Vector3(back - 0.5, 0.35, south - 1.6), Vector3(0.7, 0.7, 2.0))
	for k in 2:   # the chandlery and the tackle shop: shelves, a counter, nets and boxes before them
		var z := h.position.y + 0.4 if k == 0 else h.get_center().y + 0.3
		for i in 7:
			street.part("shelf_tools" if (i + k) % 2 else "shelf_store", Transform3D(Basis.IDENTITY, Vector3(h.position.x + 5.0 + i * 1.3, G, z + 0.25)), Color.WHITE, -0.3)
		furn.solid_box("wood_light", Vector3(h.position.x + 8.9, 0.9, z + 0.25), Vector3(9.2, 1.8, 0.44))
		street.part("counter_hard", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(h.position.x + 6.0, G, z + 4.6)), Color.WHITE, 0.3)
		furn.solid_box("wood_light", Vector3(h.position.x + 6.0, 0.5, z + 4.6), Vector3(0.6, 1.0, 1.8))
		# The store room's half of each, to the back (WP-238: twelve metres of bare floor): shelves on, a pallet of boxes, nets and drums.
		for i in 5:
			street.part("shelf_store" if (i + k) % 2 else "shelf_tools", Transform3D(Basis.IDENTITY, Vector3(h.position.x + 15.2 + i * 1.3, G, z + 0.25)), Color.WHITE, -0.3)
		furn.solid_box("wood_light", Vector3(h.position.x + 17.8, 0.9, z + 0.25), Vector3(6.6, 1.8, 0.44))
		var heap := Vector3(h.position.x + 16.6, G + 0.02, z + 4.4)
		street.part("pallet", Transform3D(Basis(Vector3.UP, 0.12 - 0.3 * k), heap), Color.WHITE, -0.3)
		street.part("crates", Transform3D(Basis(Vector3.UP, 1.4 + k), heap + Vector3(1.9, 0, 0.5)), Color.WHITE, -0.3)
		furn.solid_box("wood_light", heap + Vector3(0, 0.5, 0), Vector3(1.2, 1.0, 1.1))
		furn.solid_box("wood_light", heap + Vector3(1.9, 0.4, 0.5), Vector3(0.7, 0.8, 0.7))
		street.part("net_heap", Transform3D(Basis(Vector3.UP, 2.2 - k), Vector3(h.end.x - 7.4, G + 0.02, z + 6.9)), Color.WHITE, -0.3)
		for i in 3:
			street.part("drum", Transform3D(Basis(Vector3.UP, i * 2.0), Vector3(h.end.x - 1.0 - (i % 2) * 0.66, G + 0.02, z + 0.95 + (i / 2) * 0.66)), [Color(0.12, 0.26, 0.46), Color(0.50, 0.16, 0.10), Color(0.16, 0.34, 0.24)][i], -0.3)
		furn.solid_box("black_metal", Vector3(h.end.x - 1.33, 0.45, z + 1.25), Vector3(1.2, 0.9, 1.2))
		street.part("net_heap", Transform3D(Basis(Vector3.UP, 1.2 + k), Vector3(h.position.x - 1.6, G, h.position.y + 1.8 + k * 14.4)), Color.WHITE, 0.4)
	deco.box("plank", Vector3(-170.0, G + 0.01, 44.0), Vector3(26.0, 0.02, 24.0))   # the boardwalk east of the basin
	for k in 4:
		street.part("lamp_river", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-181.6, G, 24.0 + k * 9.6)), Color.WHITE, 0.4)
		street._light(Vector3(-181.2, 3.8, 24.0 + k * 9.6), Color(1.0, 0.90, 0.72), 11.0, 1.2)
		street.part("bollard", Transform3D(Basis(Vector3.UP, k * 1.4), Vector3(-184.0, G, 38.8 + k * 5.0)), Color.WHITE, 0.4)
		street.part("parasol", Transform3D(Basis(Vector3.UP, k * 0.9), Vector3(-176.0 + k * 5.2, G, 40.0 + (k % 2) * 7.0)), [Color(0.10, 0.34, 0.58), Color(0.70, 0.14, 0.10)][k % 2], 0.35)
		furn.solid_box("wood_light", Vector3(-176.0 + k * 5.2, 0.38, 40.0 + (k % 2) * 7.0), Vector3(0.7, 0.76, 0.7))
		street.part("park_bench", Transform3D(Basis(Vector3.UP, PI), Vector3(-176.0 + k * 5.0, G, BANK_Z - 1.6)), Color.WHITE, 0.4)
		_tree(Vector3(-219.0 - (k % 2) * 6.0, G, 22.0 + k * 9.0), "palm", 0.9 + 0.1 * (k % 3))
	for k in 3:
		street.part(["net_heap", "crates", "lifebuoy"][k], Transform3D(Basis(Vector3.UP, [0.4, 2.0, PI * 0.5][k]), Vector3([-218.6, -219.0, -216.2][k], G, [52.0, 46.0, 40.0][k])), Color.WHITE, 0.4)
	# The car park north of the road.
	var c := CAR_PARK
	deco.box("asphalt", Vector3(c.get_center().x, G + 0.006, c.get_center().y), Vector3(c.size.x, 0.012, c.size.y))
	var white := Color(0.80, 0.79, 0.74)
	for k in 13:
		for z : float in [c.position.y + 6.0, c.end.y - 14.0]:
			street.mark("", Vector3(c.position.x + 1.0 + k * 6.3, G + 0.018, z), 0.0, white, Vector2(0.12, 5.2), 0.8)
	for z : float in [c.position.y + 3.4, c.end.y - 11.4]:
		street.mark("", Vector3(c.get_center().x, G + 0.018, z), 0.0, white, Vector2(c.size.x - 4.0, 0.12), 0.8)
	for k in 5:
		street.mark("", Vector3(c.position.x + 8.0 + k * 15.0, G + 0.017, c.get_center().y + 3.0 * sin(k * 2.0)), 0.0, StreetKit.MENDED, Vector2(3.0 + k, 1.6), 0.1)
	for k in 5:   # trees in the strip between the rows
		var at := Vector3(c.position.x + 8.0 + k * 16.0, G, c.position.y + 24.0)
		_tree(at, "tree_slim" if k % 2 else "tree_camphor", 0.95)
		street.walls.box(street._m("raw"), at + Vector3(0, 0.09, 0), Vector3(7.0, 0.18, 2.2))
		furn.solid_box("concrete", at + Vector3(0, 0.09, 0), Vector3(7.0, 0.18, 2.2))
		street.part("hedge", Transform3D(Basis.from_scale(Vector3(1.0, 0.7, 1.2)), at + Vector3(2.2, 0.15, 0)), Color.WHITE, 0.4)
		street.part("hedge", Transform3D(Basis.from_scale(Vector3(1.0, 0.7, 1.2)), at + Vector3(-2.2, 0.15, 0)), Color.WHITE, 0.4)
	street.part("guard_booth", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(c.end.x - 5.0, G, c.end.y - 3.4)), Color.WHITE, 0.4)
	furn.solid_box("white_paint", Vector3(c.end.x - 5.0, 1.2, c.end.y - 3.4), Vector3(2.4, 2.4, 2.4))
	street.part("boom", Transform3D(Basis.IDENTITY, Vector3(c.end.x - 7.6, G, c.end.y - 2.4)), Color.WHITE, 0.4)
	furn.solid_box("yellow_paint", Vector3(c.end.x - 7.6, 0.55, c.end.y - 2.4), Vector3(0.4, 1.1, 0.4))
	var cols := ["car_paint_white", "car_paint_silver", "car_paint_red", "car_paint_blue"]
	for k in 8:
		var p := Vector3(c.position.x + 7.0 + k * 9.5, G, c.position.y + 6.0 if k % 2 == 0 else c.end.y - 14.0)
		VehicleModels.leave_searched(self, furn, Transform3D(Basis(Vector3.UP, PI if k % 2 == 0 else 0.0), p), cols[k % 4], CONTAINERS, _boots)
	_left_in_the_car_park(c)


## WP-221: the last weekend's cars and coaches (it was a sheet of asphalt with eight cars on it): two more rows of bays along the trees, the day-trippers' coaches across the
## west end, a coffee van and its tables, a family's tent by their car, lamps.
func _left_in_the_car_park(c: Rect2) -> void:
	var white := Color(0.80, 0.79, 0.74)
	var y := G + 0.018
	const KINDS := ["car_paint_silver", "car_paint_white", "black_metal", "car_paint_white", "car_paint_red", "car_paint_silver", "steel_brushed", "car_paint_blue", "car_paint_yellow"]
	for row : Array in [[c.position.y + 18.0, 1.0], [c.position.y + 30.2, -1.0]]:      # noses to the trees
		for k in 25:
			street.mark("", Vector3(c.position.x + 13.0 + k * 2.62, y, row[0]), 0.0, white, Vector2(0.10, 5.0), 0.75)
		for k in 24:
			var x := c.position.x + 14.3 + k * 2.62
			var u := float(hash(Vector2i(k, roundi(row[0]))) % 997) / 997.0
			if u < 0.40:
				VehicleModels.leave(self, furn, Transform3D(Basis(Vector3.UP, (0.0 if row[1] > 0.0 else PI) + (u - 0.2) * 0.14), Vector3(x, G + 0.012, row[0] + (u - 0.2) * 0.9)), KINDS[int(u * 7919.0) % KINDS.size()], "boot" if int(u * 991.0) % 7 == 0 else "")
	for k in 2:                                                                           # the coaches, across their own long bays
		var z := c.position.y + 17.0 + k * 13.5
		VehicleModels.leave(self, furn, Transform3D(Basis(Vector3.UP, 0.02 - 0.05 * k), Vector3(c.position.x + 5.0 + k * 0.4, G + 0.012, z)), "bus")
		street.mark("", Vector3(c.position.x + 7.4, y, z), 0.0, Color(0.86, 0.64, 0.14), Vector2(0.14, 12.6), 0.75)
	for z : float in [c.position.y + 12.0, c.end.y - 21.0]:                               # which way round
		for k in 4:
			street.mark("arrow", Vector3(c.position.x + 18.0 + k * 17.0, y, z), PI * (0.5 if z < c.get_center().y else -0.5), white, Vector2.ZERO, 0.7)
	VehicleModels.leave(self, furn, Transform3D(Basis(Vector3.UP, 1.45), Vector3(c.end.x - 13.0, G + 0.012, c.end.y - 4.4)), "van", "", Color(0.62, 0.30, 0.18))
	street.part("parasol", Transform3D(Basis(Vector3.UP, 0.4), Vector3(c.end.x - 16.6, G, c.end.y - 6.6)), Color(0.75, 0.24, 0.16), 0.3)
	for k in 2:
		street.part("rest_table", Transform3D(Basis(Vector3.UP, 0.5 + k), Vector3(c.end.x - 16.6 - k * 3.2, G + 0.012, c.end.y - 6.6 + k * 0.4)), Color.WHITE, 0.4)
		furn.solid_box("concrete", Vector3(c.end.x - 16.6 - k * 3.2, 0.4, c.end.y - 6.6 + k * 0.4), Vector3(1.9, 0.8, 1.0), Basis(Vector3.UP, 0.5 + k))
	street.part("tent_dome", Transform3D(Basis(Vector3.UP, 0.7), Vector3(c.position.x + 30.0, G + 0.012, c.position.y + 38.6)), Color(0.16, 0.34, 0.40), 0.3)
	furn.solid_box("concrete", Vector3(c.position.x + 30.0, 0.6, c.position.y + 38.6), Vector3(2.0, 1.2, 1.7), Basis(Vector3.UP, 0.7))
	for v : Array in [["camp_stove", 32.2, 38.0], ["chair_garden", 32.6, 39.6], ["water_jugs", 28.0, 39.6], ["litter_case", 27.6, 37.4], ["stools", 55.0, 41.0]]:
		street.part(v[0], Transform3D(Basis(Vector3.UP, float(v[1])), Vector3(c.position.x + float(v[1]), G + 0.012, c.position.y + float(v[2]))), Color(0.16, 0.28, 0.34) if v[0] == "litter_case" else Color.WHITE, 0.4)
	for k in 3:
		street.part("lamp_road", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(c.position.x + 16.0 + k * 24.0, G, c.position.y + 24.0)), Color.WHITE, 0.4)
		furn.solid_box("concrete", Vector3(c.position.x + 16.0 + k * 24.0, 1.5, c.position.y + 24.0), Vector3(0.3, 3.0, 0.3))


## The beach: one slab of sand from the wharf's edge (y 0) down into the sea; driftwood; a breakwater of
## tetrapods along its south and west edges.
func _beach() -> void:
	var b := BEACH
	var ang := atan2(BEACH_DROP, b.size.x)
	var len := sqrt(b.size.x * b.size.x + BEACH_DROP * BEACH_DROP) + 0.5
	var mid_top := Vector3(b.get_center().x + 0.25, G - BEACH_DROP * 0.5, b.get_center().y)
	var normal := Vector3(-sin(ang), cos(ang), 0.0)
	shell.box("sand", mid_top - normal * 0.5, Vector3(len, 1.0, b.size.y - 0.04), Basis(Vector3.BACK, ang))   # 2 cm short of the land's ends (WP-093)
	for k in 9:   # driftwood along the last tides' line, a sampan drawn up, nets
		var x := -262.0 - 9.0 * absf(sin(k * 1.9)) - k * 1.2
		street.part("driftwood", Transform3D(Basis(Vector3.UP, k * 1.3) * Basis.from_scale(Vector3.ONE * (0.8 + 0.12 * (k % 4))), Vector3(x, sand_y(x) - 0.02, -98.0 + k * 17.6)), Color.WHITE, 0.4)
	for k in 3:
		var x : float = [-252.0, -256.0, -249.0][k]
		var z : float = [-58.0, -64.5, 34.0][k]
		street.part("boat_small", Transform3D(Basis(Vector3.UP, 0.35 + k * 0.5) * Basis(Vector3.RIGHT, 0.10), Vector3(x, sand_y(x) + 0.18, z)), [Color(0.10, 0.28, 0.50), Color(0.60, 0.16, 0.10), Color(0.72, 0.55, 0.12)][k], 0.5)
		furn.solid_box("hull_white", Vector3(x, sand_y(x) + 0.25, z), Vector3(5.8, 0.75, 1.7), Basis(Vector3.UP, 0.35 + k * 0.5))
	street.part("net_heap", Transform3D(Basis(Vector3.UP, 2.2), Vector3(-247.0, sand_y(-247.0), -57.0)), Color.WHITE, 0.4)
	street.part("lifebuoy", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-236.4, G, -30.0)), Color.WHITE, 0.4)
	var tetra := func(at: Vector3, k: int) -> void:
		for j in 2:
			var r := Vector3(_rand(at, 51 + j), _rand(at, 53 + j), _rand(at, 55 + j))
			street.part("tetrapod", Transform3D(Basis.from_euler(r * TAU) * Basis.from_scale(Vector3.ONE * (0.82 + 0.16 * r.x)), at + Vector3((r.y - 0.5) * 1.6, -0.25 + 0.85 * j + (r.z - 0.5) * 0.5 - 0.6, (r.z - 0.5) * 1.6)), Color.WHITE, 0.3 + 0.4 * r.z)
	for k in int(b.size.y / 2.2) + 1:   # the tetrapods (overlapping, no gaps): the west edge
		var at := Vector3(b.position.x + 1.3, -0.6, b.position.y + 1.1 + k * 2.2)
		furn.solid_box("concrete", at, Vector3(2.6, 2.8, 2.6), Basis(Vector3.UP, k * 0.7))
		tetra.call(at, k)
	for k in int(b.size.x / 2.2) + 1:   # the south edge, where the river runs out
		var x := b.position.x + 1.1 + k * 2.2
		var at := Vector3(x, sand_y(x) + 0.2, b.end.y - 1.3)
		furn.solid_box("concrete", at, Vector3(2.6, 2.8, 2.6), Basis(Vector3.UP, k * 0.7))
		tetra.call(at, k)


## The sand's height at [param x] on the beach (y 0 at its east edge).
static func sand_y(x: float) -> float:
	return G - clampf((BEACH.end.x - x) / BEACH.size.x, 0.0, 1.0) * BEACH_DROP


## The Golden Harvest: a Keelung squid boat, 22 m, blue hull and white wheelhouse, beached bow to the land,
## listing a little. Its own node (stage 3 hangs the plank and Captain Chen on it).
func _golden_harvest() -> void:
	boat = Node3D.new()
	boat.name = "GoldenHarvest"
	geo.add_child(boat)   # WP-210: under the navigation's geometry, so people and the dead walk on her deck, and round her hull
	# Solid: boxes along local x (bow +x); what is seen is the modelled boat (WP-208, tools/assets/street/modules_coast.py) over them.
	var k := MeshKit.new()
	var half := BOAT_LEN * 0.5
	k.solid_box("hull_white", Vector3(-1.5, -0.6, 0), Vector3(BOAT_LEN - 5.0, 0.8, BOAT_BEAM - 1.4))            # the bottom
	k.solid_box("hull_white", Vector3(-1.5, 0.6, 0), Vector3(BOAT_LEN - 3.0, 1.6, BOAT_BEAM))                  # the topsides
	for i in 3:   # the bow, narrowing in steps
		k.solid_box("hull_white", Vector3(half - 4.0 + i * 1.5 + 0.75, 0.7 + i * 0.1, 0), Vector3(1.5, 1.8 + i * 0.2, BOAT_BEAM * (0.8 - i * 0.22)))
	k.solid_box("wood_dark", Vector3(-1.0, 1.42, 0), Vector3(BOAT_LEN - 3.6, 0.08, BOAT_BEAM - 0.4))               # the deck
	# The bulwarks; the south one (+z) gapped for the plank (WP-079 stage 3: PLANK_X, 1.4 m).
	k.solid_box("hull_white", Vector3(-1.0, 1.75, -BOAT_BEAM * 0.5 + 0.1), Vector3(BOAT_LEN - 3.6, 0.65, 0.12))
	var aft := -1.0 - (BOAT_LEN - 3.6) * 0.5
	var fore := -1.0 + (BOAT_LEN - 3.6) * 0.5
	k.solid_box("hull_white", Vector3((aft + PLANK_X - 0.7) * 0.5, 1.75, BOAT_BEAM * 0.5 - 0.1), Vector3(PLANK_X - 0.7 - aft, 0.65, 0.12))
	k.solid_box("hull_white", Vector3((PLANK_X + 0.7 + fore) * 0.5, 1.75, BOAT_BEAM * 0.5 - 0.1), Vector3(fore - PLANK_X - 0.7, 0.65, 0.12))
	k.solid_box("hull_white", Vector3(-5.5, 2.75, 0), Vector3(4.4, 2.6, 3.4))                               # the wheelhouse
	k.solid_box("hull_white", Vector3(3.3, 1.62, 0), Vector3(1.8, 0.45, 1.7))                                # the hatch
	k.build_into(boat, "Hull", true, 1)
	var seen := StreetKit.single("squid_boat", Color.WHITE, 0.45)
	seen.name = "Model"
	boat.add_child(seen)
	hold = HarvestHold.new()   # WP-210: the hatch, and what is under it
	boat.add_child(hold)
	boat.position = BOAT + Vector3(0, sand_y(BOAT.x) + 0.55, 0)
	boat.rotation = Vector3(BOAT_LIST, 0, 0.03)   # listing to the south; the bow up the sand
	# The plank (WP-079 stage 3): from the gap in the south bulwark, straight down to the sand (world south).
	var top := boat.to_global(Vector3(PLANK_X, 1.44, BOAT_BEAM * 0.5 - 0.05))
	var foot := Vector3(top.x, sand_y(top.x) + 0.02, top.z + PLANK_RUN)
	var dir := foot - top
	var pb := Basis.looking_at(dir, Vector3.UP)
	furn.box("wood_dark", (top + foot) * 0.5 - pb.y * 0.04, Vector3(0.9, 0.08, dir.length()), pb)
	furn.collide = false
	for side in [-0.43, 0.43]:   # low edge boards, to see only: with the plank they were a step too high for the infected coming on from the side (0251)
		furn.box("wood_dark", (top + foot) * 0.5 + pb.x * side + pb.y * 0.08, Vector3(0.05, 0.16, dir.length()), pb)
	furn.collide = true
	plank_top = top
	plank_foot = foot
	# Her name on the bows, on the stern with her port
	for t : Array in [["金滿漁號", Vector3(5.1, 1.80, 2.36), 0.21, 100], ["金滿漁號", Vector3(5.1, 1.80, -2.36), PI - 0.21, 100], ["金滿漁號", Vector3(-11.10, 1.80, 0.0), -PI * 0.5, 90], ["GOLDEN HARVEST · 基隆", Vector3(-11.07, 1.05, 0.0), -PI * 0.5, 52]]:
		var l := Label3D.new()
		l.text = t[0]
		l.font = FONT
		l.font_size = t[3]
		l.pixel_size = 0.005
		l.modulate = Color(0.10, 0.16, 0.36) if t[3] > 60 else Color(0.90, 0.90, 0.86)
		l.outline_size = 0
		l.shaded = true
		l.double_sided = false
		l.position = t[1]
		l.rotation.y = t[2]
		boat.add_child(l)
		labels.append(l)
#endregion


#region The edges, the way out, the signs
## Hoardings along the north and east edges; the road's stub closed past the exit.
func _edges() -> void:
	var fence := func(a: Vector2, b: Vector2) -> void:   # a concrete wall, sheet hoarding on it towards the town
		var c := (a + b) * 0.5
		var along := absf(b.x - a.x) > absf(b.y - a.y)
		var long := a.distance_to(b)
		shell.box("concrete", Vector3(c.x, 1.6, c.y), Vector3(long, 3.2, 0.2) if along else Vector3(0.2, 3.2, long))
		var n := maxi(1, roundi(long / 9.0))
		var to_town := Vector3(0, 0, -signf(c.y) if absf(c.y) > 1.0 else 1.0) if along else Vector3(-1, 0, 0)
		for i in n:
			var p := a.lerp(b, (i + 0.5) / n)
			var r := _rand(Vector3(p.x, 0, p.y), 61)
			if r < 0.55:
				var size := Vector3(long / n - 0.04, 2.5, 0.05) if along else Vector3(0.05, 2.5, long / n - 0.04)
				street.walls.box(street._m(["tin_green", "tin_blue", "tin_white", "tin_cream"][int(r * 97.0) % 4]), Vector3(p.x, 1.45, p.y) + to_town * 0.14, size)
			if r > 0.35 and r < 0.8:
				street.part("weeds", Transform3D(Basis(Vector3.UP, atan2(to_town.x, to_town.z)), Vector3(p.x, G, p.y) + to_town * 0.2), Color.WHITE, 0.4)
	fence.call(Vector2(BEACH.position.x, LAND.position.y - 0.1), Vector2(LAND.end.x, LAND.position.y - 0.1))
	for r in [Vector2(LAND.position.y, ROAD.position.y - 1.0), Vector2(ROAD.end.y + 1.0, BANK_Z)]:
		fence.call(Vector2(LAND.end.x + 0.1, r.x), Vector2(LAND.end.x + 0.1, r.y))
	for z in [ROAD.position.y - 1.1, ROAD.end.y + 1.1]:
		shell.box("concrete", Vector3((LAND.end.x + ROAD_END) * 0.5, 1.6, z), Vector3(ROAD_END - LAND.end.x, 3.2, 0.2))
	shell.box("concrete", Vector3(ROAD_END + 0.1, 1.6, 0.0), Vector3(0.2, 3.2, ROAD.size.y + 2.4))
	for k in 5:
		street.part("barricade", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.1 * sin(k * 3.0)), Vector3(ROAD_END - 1.2, G, -4.0 + k * 2.0)), Color.WHITE, 0.4)
	for k in 3:   # the jam beyond the hoarding (seen over it)
		VehicleModels.leave(self, null, VehicleModels.along_x(Vector3(ROAD_END + 3.0 + k * 5.0, G, -2.0 + k * 1.6), 0.05 * k), "car_paint_silver" if k % 2 else "car_paint_red")


func _exit() -> void:
	exit = TravelExit.new()
	exit.name = "ExitToYonghe"
	exit.destination = &"new_taipei"
	exit.arrival_connector = &"ZhulinRoadNorth"
	exit.route_title = "The road back to Yonghe"
	exit.sign_zh = "往 永和 中和"
	exit.sign_en = "To Yonghe, Zhonghe"
	exit.size = Vector3(10.0, 4.0, ROAD.size.y + 2.0)
	exit.hours_on_foot = 6.0
	exit.hours_by_car = 1.0
	exit.risk = 0.35
	exit.requires_vehicle = true
	add_child(exit)
	exit.global_position = Vector3(EXIT_X, 1.5, 0.0)
	exit.rotation.y = PI   # out is +x (local -x), the sign faces the town


func _zones() -> void:
	var pop := get_parent().get_node_or_null(^"Population")
	if pop == null:
		return
	for z in SPAWN_ZONES:
		var zone := InfectedSpawnZone.new()
		zone.name = String(z[0])
		zone.zone_id = z[0]
		var r : Rect2 = z[1]
		zone.size = Vector3(r.size.x, 3.0, r.size.y)
		zone.max_count = z[2]
		zone.respawn = z[3]
		if z[4] != "":
			zone.settings = load("res://game/characters/infected/variants/%s.tres" % z[4])
		pop.add_child(zone)
		zone.global_position = Vector3(r.get_center().x, float(z[5]) + 1.5, r.get_center().y)
		zones.append(zone)


func _arrive() -> void:
	if CogitoSceneManager.last_load_mode == CogitoSceneManager.CogitoSceneLoadMode.LOAD_SAVE:
		return   # a load is not an arrival (WP-197: every load said "the way back is behind you", wherever one stood)
	await get_tree().create_timer(2.0).timeout
	if is_inside_tree():
		StoryKit.hint(get_tree(), ARRIVAL_HINT)


func _signs() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SIGNAGE))
	if data == null:
		push_error("TamsuiRegion: cannot read %s" % SIGNAGE)
		return
	for s in data["signs"]:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var n := XinyiSouthDressing._normal(s.faces)
		var w : float = s.width
		if String(s.kind) == "shop":   # painted boards and light boxes (WP-208); the shops' hang on their fronts
			var id := String(s.id)
			if !SIGN_OF.has(id) and id != "ts_temple" and !NAMED.any(func(e: Array) -> bool: return e[2] == id):
				street.hang("tamsui:" + id, pos, n, minf(w, 9.0), 0.14)
			continue
		var col := Color(s.color[0], s.color[1], s.color[2])
		var key := "sign_" + String(s.id)
		var ink := Color(1, 0.97, 0.9) if col.get_luminance() < 0.55 else Color(0.1, 0.1, 0.12)
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.6
		deco.set_material(key, m)
		deco.box(key, pos + n * 0.02, XinyiSouthDressing._oriented(n, w, 0.55, 0.03))
		_label(s.zh, pos + n * 0.05 + Vector3(0, 0.09, 0), n, 60)
		_label(s.en, pos + n * 0.05 + Vector3(0, -0.16, 0), n, 24)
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


#region Helpers
func _tree(p: Vector3, what := "tree_camphor", scale := 1.0) -> void:
	street.part(what, Transform3D(Basis(Vector3.UP, _rand(p, 91) * TAU) * Basis.from_scale(Vector3.ONE * scale), p), Color.WHITE, 0.35)
	furn.solid_box("bark", p + Vector3(0, 1.6, 0), Vector3(0.9 if what == "banyan" else 0.42, 3.2, 0.9 if what == "banyan" else 0.42))


## A banner for a blank wall, or none.
func next_banner() -> String:
	return street.next_sign("banner")


func _light(p: Vector3, col: Color, energy: float, rng: float) -> void:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.shadow_enabled = false
	add_child(l)


## A repeatable pseudo-random number in [0, 1) for a place (the same every build).
static func _rand(v: Vector3, salt: int) -> float:
	var h := hash(Vector4(snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01), salt))
	return float(h % 10007) / 10007.0
#endregion
