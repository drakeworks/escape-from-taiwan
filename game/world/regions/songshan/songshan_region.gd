class_name SongshanRegion
extends Node3D
## WP-082 stage 4a (D-149): Taipei Songshan Airport (臺北松山機場), a region of its own north of the city, where the
## light-aircraft route leaves from (the bible's section 8). Reached from Taipei by Keelung Road north (on foot or
## by car); the way back is Dunhua North Road, south from the terminal's forecourt. Built empty of story: stage 4b
## brings Amy Lo, the aviation fuel and the repair (Act4Songshan, D-150), 4c the runway.
## - Landside, south: the road along the airport (Minquan East Road, z 48..64), Dunhua North Road south to the exit,
##   the forecourt and the car park.
## - The terminal (z 0..28): one hall open to walk through, landside doors south, gate doors north; check-in
##   islands, seats, the convenience store, a pharmacy kiosk, the airline counters.
## - Airside, north: the apron with two airliners left at their stands, the taxiway, runway 10/28 (520 m here; the
##   map is compressed), grass between; the control tower east of the terminal.
## - The general-aviation corner, east: the flight school's hangar, open to the apron, and the four-seat plane in
##   it ([constant PLANE]: Amy's, stage 4b); the fuel farm beside it (aviation fuel, 100LL).
## - A chain-link fence between landside and airside, a gate in it by the tower; hoardings round the edge.
## x east, z south (north is -z); the ground at y 0.

const G := 0.0
const AREA := Rect2(-300.0, -150.0, 600.0, 260.0)        # x -300..300, z -150..110
const RUNWAY := Rect2(-260.0, -120.0, 520.0, 40.0)       # z -120..-80; 10 at the west end, 28 at the east
const TAXIWAY := Rect2(-240.0, -62.0, 480.0, 16.0)       # z -62..-46
const LINKS := [-220.0, 0.0, 220.0]                      # taxiway-runway links (x)
const APRON := Rect2(-150.0, -46.0, 330.0, 46.0)         # z -46..0, to the hangar and the fuel farm
const TERMINAL := Rect2(-140.0, 0.0, 150.0, 28.0)        # x -140..10, z 0..28
const TERMINAL_H := 9.0
const LAND_DOORS := [-110.0, -65.0, -20.0]               # the landside doors (x centres), 4 m wide
const GATE_DOORS := [-100.0, -40.0]                      # the doors out to the apron
const DOOR_W := 4.0
const DOOR_H := 3.2
const FORECOURT := Rect2(-150.0, 28.0, 170.0, 20.0)      # z 28..48
const CAR_PARK := Rect2(30.0, 30.0, 90.0, 18.0)          # x 30..120, z 30..48
const ROAD := Rect2(-300.0, 48.0, 600.0, 16.0)           # Minquan East Road, z 48..64
const DUNHUA := Rect2(-52.0, 64.0, 24.0, 46.0)           # Dunhua North Road, south to the edge (x -52..-28)
const FENCE_Z := 28.0                                    # the airside fence, west and east of the terminal
const FENCE_GATE := Vector2(56.0, 70.0)                  # its vehicle gate by the tower (x)
const TOWER := Vector3(40.0, G, 14.0)
const TOWER_H := 32.0
const HANGAR := Rect2(110.0, -40.0, 44.0, 36.0)          # x 110..154, z -40..-4; open to the north
const HANGAR_H := 11.0
const PLANE := Vector3(132.0, G, -20.0)                  # Amy's plane, nose north, in the hangar
const FUEL_FARM := Rect2(170.0, -36.0, 40.0, 30.0)       # x 170..210, z -36..-6
const AIRLINERS := [Vector3(-100.0, G, -24.0), Vector3(-40.0, G, -24.0)]   # nose south, to the gate doors
const EXIT_Z := 104.0
const GF := 3.6                                          # the city's houses along the south edge: the ground floor, the storeys (WP-208)
const ST := 3.2
const ARRIVAL := Vector3(-40.0, 1.0, 96.0)
## The navigation bake: all of it (the terminal's roof is not walked).
const NAV_BOUNDS := Rect2(-304.0, -154.0, 608.0, 268.0)
## Containers: [id, prefab, pos, facing, table, label, (items always in it)].
const CONTAINERS := [["ss_store_shelf", "shelf", Vector3(-6.0, G, 24.5), Vector3(0, 0, -1), "convenience_shelf", "Convenience store shelf"],
	["ss_store_fridge", "fridge", Vector3(-1.0, G, 26.6), Vector3(0, 0, -1), "store_drinks", "Convenience store fridge"],
	["ss_pharmacy", "shelf", Vector3(-134.0, G, 20.0), Vector3(1, 0, 0), "pharmacy_shelf", "Pharmacy kiosk"],
	["ss_counter_1", "cabinet", Vector3(-88.0, G, 12.6), Vector3(0, 0, 1), "store_counter", "Airline counter"],
	["ss_counter_2", "cabinet", Vector3(-44.0, G, 12.6), Vector3(0, 0, 1), "store_counter", "Airline counter"],
	["ss_lost_bag_1", "bag", Vector3(-118.0, G + 0.1, 6.0), Vector3(0, 0, 1), "bag", "Left luggage", [&"syringe_puppet", &"formula_puppet", &"serum_sample"]],   # WP-108: Puppet, in a Penglai courier's bag
	["ss_lost_bag_2", "bag", Vector3(-30.0, G + 0.1, 22.0), Vector3(0, 0, -1), "bag", "Left luggage"],
	["ss_hangar_locker", "locker", Vector3(152.6, G, -30.0), Vector3(-1, 0, 0), "industrial", "Flight school locker"],
	["ss_hangar_tools", "cabinet", Vector3(152.6, G, -14.0), Vector3(-1, 0, 0), "industrial", "Tool cabinet", [&"crowbar"]],   # 4b: the parts cage
	["ss_fuel_office", "cabinet", Vector3(203.3, G, -9.0), Vector3(-1, 0, 0), "store_back_room", "Fuel farm office"],
	["ss_car_1", "car_boot", Vector3(53.0, G, 38.5), Vector3(0, 0, 1), "car_boot", "Car boot"],
	["ss_car_2", "car_boot", Vector3(-120.0, G, 43.5), Vector3(0, 0, 1), "car_boot", "Car boot"]]
## Infected zones: [id, rect, count, respawn, variant].
const SPAWN_ZONES := [
	[&"ss_terminal", Rect2(-134.0, 4.0, 136.0, 20.0), 6, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"ss_forecourt", Rect2(-146.0, 30.0, 160.0, 14.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"ss_road", Rect2(-280.0, 50.0, 560.0, 12.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"ss_apron", Rect2(-146.0, -42.0, 230.0, 36.0), 6, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"ss_hangar", Rect2(100.0, -44.0, 110.0, 8.0), 3, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"ss_taxiway", Rect2(-230.0, -60.0, 460.0, 12.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"ss_runway_west", Rect2(-250.0, -116.0, 240.0, 32.0), 5, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"ss_runway_east", Rect2(10.0, -116.0, 240.0, 32.0), 5, InfectedSpawnZone.Respawn.AFTER_TIME, ""]]
## Points of interest: [id, name, where, look at].
const POIS := [["ss_arrival", "Songshan – Dunhua North Road", ARRIVAL, Vector3(-40.0, 4.0, 30.0)],
	["ss_terminal", "Songshan – the terminal", Vector3(-65.0, 1.0, 40.0), Vector3(-65.0, 4.0, 14.0)],
	["ss_apron", "Songshan – the apron", Vector3(-70.0, 1.0, -6.0), Vector3(-70.0, 4.0, -30.0)],
	["ss_hangar", "Songshan – the flight school's hangar", Vector3(132.0, 1.0, -48.0), PLANE + Vector3(0, 2.0, 0)],
	["ss_fuel_farm", "Songshan – the fuel farm", Vector3(190.0, 1.0, -44.0), Vector3(190.0, 2.0, -20.0)],
	["ss_runway", "Songshan – runway 10", Vector3(-250.0, 1.0, -100.0), Vector3(0.0, 1.0, -100.0)]]
const SIGNAGE := "res://game/world/regions/songshan/songshan_signage.json"
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const DETAIL_RANGE := 500.0
const ARRIVAL_HINT := "Songshan Airport: the terminal is ahead, past Minquan East Road; the runway beyond it. The flight school's hangar and the fuel farm are at the east end of the apron. Dunhua North Road behind you goes back into the city."

var dressing : RouteDressing   # WP-169 stage 1
var lin : LinHouse             # Grandma Lin's, in the lane behind the fence (WP-215)
var small : SmallScenes
var weather : Weather   # WP-093 stage 4 (D-182; story mode)
var departure : RouteDeparture   # WP-088 stage 2: the plane's (story mode)
var shell := MeshKit.new()
var furn := MeshKit.new()
var _boots := {}   # a searched car's container: id -> where its boot is (VehicleModels.spot)
var deco := MeshKit.new()
## The far landscape (Yangmingshan, the river): never range-limited.
var far := MeshKit.new()
var navigation : NavigationAutoBaker
var geo : Node3D
var exit : TravelExit
var zones : Array[InfectedSpawnZone] = []
var containers : Array[LootContainer] = []
var labels : Array[Label3D] = []
var street : StreetKit   # aircraft, the city's fronts, trees, signs (WP-208)
var _parked := []        # scooters at the kerbs (VehicleModels.scooters)
var plane : Node3D   # Amy's plane, its own node (stage 4b repairs it)
var airliners : Array[Node3D] = []
var floodlights := 0   # the apron's high masts (WP-093 stage 3)


func _ready() -> void:
	name = "Songshan"
	add_to_group(&"songshan_region")
	var mats := ["concrete", "concrete_dark", "white_paint", "steel_brushed", "black_metal", "glass_clear", "asphalt", "paving", "paving_dark",
		"road_marking", "road_marking_yellow", "curb", "car_paint_white", "car_paint_silver", "car_paint_blue", "car_paint_red", "car_glass",
		"foliage", "foliage_dark", "bark", "grass", "emissive_amber", "emissive_warm", "wood_light", "wood_dark", "terrazzo", "corrugated_grey",
		"corrugated_blue", "rubber", "fabric_red", "fabric_dark", "yellow_paint", "stone_grey", "screen"]
	for k in [shell, furn, deco, far]:
		T101Materials.apply(k, mats)
	deco.collide = false
	far.collide = false
	for t in [["window", Color(0.22, 0.3, 0.36), 0.4, 0.2], ["livery_blue", Color(0.1, 0.26, 0.55), 0.2, 0.5], ["livery_white", Color(0.92, 0.93, 0.94), 0.1, 0.45],
			["hangar_grey", Color(0.62, 0.64, 0.62), 0.3, 0.6], ["tank_white", Color(0.88, 0.88, 0.85), 0.2, 0.5], ["fence", Color(0.55, 0.57, 0.58), 0.6, 0.5],
			["river", Color(0.18, 0.26, 0.28), 0.2, 0.2], ["seat_blue", Color(0.16, 0.24, 0.42), 0.0, 0.8], ["avgas_blue", Color(0.15, 0.35, 0.7), 0.0, 0.6]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.metallic = t[2]
		m.roughness = t[3]
		for k in [shell, furn, deco, far]:
			k.set_material(t[0], m)
	# WP-208: weathered walls, grass, chain-link, the river
	StreetKit.clothe([shell, furn, deco], GF, ST, G, {"corrugated_grey": "tin_grey", "concrete_dark": "raw", "hangar_grey": "tin_white", "hall_wall": "white_mosaic", "stone_band": "paint_stone"})
	for k : MeshKit in [shell, furn, deco, far]:
		k.set_material("fence", StreetKit.fence_material())
		k.set_material("grass", StreetKit.ground_material("grass", 0.30))
		k.set_material("river", StreetKit.water_material(Color(0.055, 0.080, 0.070), Color(0.20, 0.21, 0.15), 0.3))
		k.set_material("apron_slabs", StreetKit.slabs(Color(0.43, 0.425, 0.405), Vector2(7.5, 7.5), 0.55, true))
		k.set_material("granite_walk", StreetKit.pavement(Color(0.33, 0.315, 0.29), "square", 6.0))
		for t in [["hill_far", Color(0.23, 0.31, 0.25)], ["hill_near", Color(0.16, 0.23, 0.15)], ["tower_glass", Color(0.24, 0.36, 0.36)]]:
			var m := StandardMaterial3D.new()
			m.albedo_color = t[1]
			m.roughness = 1.0
			k.set_material(t[0], m)
	for t in [["town_a", Color(0.66, 0.64, 0.58)], ["town_b", Color(0.58, 0.51, 0.45)], ["town_c", Color(0.74, 0.73, 0.70)]]:
		far.set_material(t[0], StreetKit.block_material(t[1]))
	street = StreetKit.new(furn, 82)
	street.plates = "wx"
	street.ground = G
	street.gf = GF
	street.st = ST
	street.use_storeys()
	street.lit_share = 0.3
	street.homes_lit = 0.05
	navigation = NavigationAutoBaker.new()
	navigation.name = "Navigation"
	navigation.bake_bounds = AABB(Vector3(NAV_BOUNDS.position.x, -2.0, NAV_BOUNDS.position.y), Vector3(NAV_BOUNDS.size.x, 16.0, NAV_BOUNDS.size.y))
	add_child(navigation)
	geo = Node3D.new()
	geo.name = "Geometry"
	navigation.add_child(geo)
	_ground()
	_airfield()
	_terminal()
	SongshanLeft.build(self)   # WP-221
	SceneGroups.build(self, &"songshan", furn)   # WP-253
	_tower()
	_hangar()
	_apron_masts()
	_fuel_farm()
	_landside()
	lin = LinHouse.new()
	lin.nav_root = geo
	add_child(lin)
	_fence()
	_edges()
	_far()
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
	for a in AIRLINERS:
		airliners.append(_airliner(a))
	plane = _plane()
	_containers()
	_exit()
	if GameMode.is_story():
		# WP-088 stage 2 (D-145) waited for this: the plane's departure, on the hangar floor by its left wing.
		departure = RouteDeparture.place(self, &"plane", PLANE + Vector3(-7.5, 0.02, 3.0))
		# WP-082 stage 4b (D-150): Amy Lo and the plane's needs.
		var director := Act4Songshan.new()
		director.name = "Act4Songshan"
		add_child(director)
		small = SmallScenes.new()   # (WP-215: its side stories)
		small.name = "SmallScenes"
		small.region = self
		small.region_id = &"songshan"
		add_child(small)
	# WP-169 stage 1 (D-245): the outbreak along Minquan East and Dunhua North Roads (after the collision
	# above, which it keeps clear of; before the bake).
	dressing = RouteDressing.build(geo, [{"rect": ROAD, "y": G}, {"rect": DUNHUA, "y": G}],
		[RouteDressing.around(ARRIVAL), Rect2(DUNHUA.position.x - 4.0, EXIT_Z - 16.0, DUNHUA.size.x + 8.0, 30.0),
		Rect2(-34.0, 50.0, 28.0, 12.0)], 1691)   # the bus at the stop
	_zones.call_deferred()
	weather = RegionWeather.setup(self, [APRON, TAXIWAY], G)   # WP-093 stage 4: the story clock and the weather here too
	WorldEdge.setup(self, Rect2(AREA.position, AREA.size + Vector2(0.0, 5.0)), "nesw", [], -12.0)   # WP-196 (D-268): over the hoardings
	ShaderWarmup.begin(self)      # (WP-240)
	_arrive.call_deferred()


#region The ground, the airfield
func _ground() -> void:
	# The whole site, grass; the paved parts lie on it (their collision is the ground's).
	shell.box("grass", Vector3(AREA.get_center().x, G - 0.25, AREA.get_center().y), Vector3(AREA.size.x, 0.5, AREA.size.y))


func _airfield() -> void:
	var y := G + 0.008
	deco.box("asphalt", Vector3(RUNWAY.get_center().x, y, RUNWAY.get_center().y), Vector3(RUNWAY.size.x, 0.016, RUNWAY.size.y))
	deco.box("asphalt", Vector3(TAXIWAY.get_center().x, y, TAXIWAY.get_center().y), Vector3(TAXIWAY.size.x, 0.016, TAXIWAY.size.y))
	for x in LINKS:
		deco.box("asphalt", Vector3(x, y, (RUNWAY.end.y + TAXIWAY.position.y) * 0.5), Vector3(16.0, 0.016, TAXIWAY.position.y - RUNWAY.end.y))
	deco.box("apron_slabs", Vector3(APRON.get_center().x, y, APRON.get_center().y), Vector3(APRON.size.x, 0.016, APRON.size.y))
	# The runway's paint: the centreline, the edges, the threshold bars, the numbers (10 west, 28 east), the aiming points.
	var cz := RUNWAY.get_center().y
	var m := y + 0.01
	for k in int((RUNWAY.size.x - 80.0) / 30.0):
		deco.box("road_marking", Vector3(RUNWAY.position.x + 55.0 + k * 30.0, m, cz), Vector3(18.0, 0.006, 0.6))
	for z in [RUNWAY.position.y + 1.0, RUNWAY.end.y - 1.0]:
		deco.box("road_marking", Vector3(RUNWAY.get_center().x, m, z), Vector3(RUNWAY.size.x - 4.0, 0.006, 0.5))
	for end in [[RUNWAY.position.x + 6.0, 1.0], [RUNWAY.end.x - 6.0, -1.0]]:
		for k in 8:
			var bz := RUNWAY.position.y + 4.0 + k * 4.5
			if absf(bz - cz) < 3.0:
				continue
			deco.box("road_marking", Vector3(end[0], m, bz), Vector3(10.0, 0.006, 1.6))
		deco.box("road_marking", Vector3(end[0] + end[1] * 60.0, m, cz - 6.0), Vector3(16.0, 0.006, 3.0))
		deco.box("road_marking", Vector3(end[0] + end[1] * 60.0, m, cz + 6.0), Vector3(16.0, 0.006, 3.0))
	_runway_number("10", Vector3(RUNWAY.position.x + 22.0, m, cz), 1.0)
	_runway_number("28", Vector3(RUNWAY.end.x - 22.0, m, cz), -1.0)
	# The taxiway's yellow centreline and the links' lead-ins.
	deco.box("road_marking_yellow", Vector3(TAXIWAY.get_center().x, m, TAXIWAY.get_center().y), Vector3(TAXIWAY.size.x, 0.006, 0.3))
	for x in LINKS:
		deco.box("road_marking_yellow", Vector3(x, m, (RUNWAY.end.y + TAXIWAY.get_center().y) * 0.5), Vector3(0.3, 0.006, TAXIWAY.get_center().y - RUNWAY.end.y))
	# The stands' lead-in lines on the apron, and the edge lights along the runway (unlit: the power is off).
	for a in AIRLINERS:
		deco.box("road_marking_yellow", Vector3(a.x, m, (APRON.position.y + a.z) * 0.5 - 4.0), Vector3(0.3, 0.006, 30.0))
	for k in 27:
		for z in [RUNWAY.position.y - 1.5, RUNWAY.end.y + 1.5]:
			furn.cylinder("yellow_paint", Vector3(RUNWAY.position.x + k * 20.0, G, z), 0.09, 0.06, 0.32, 8)
			deco.sphere("tank_white", Vector3(RUNWAY.position.x + k * 20.0, G + 0.38, z), 0.10, 5, 8)
	# Rubber where wheels came down, cracks filled with tar, grass in the joints
	for k in 40:
		var end := 1.0 if k % 2 else -1.0
		var at := Vector3(RUNWAY.get_center().x + end * (150.0 + 60.0 * _rand(Vector3(k, 1, 0), 21)), y + 0.012, cz + (_rand(Vector3(k, 2, 0), 21) - 0.5) * 9.0)
		street.mark("", at, 0.02 * sin(k * 3.0), Color(0.035, 0.035, 0.037), Vector2(16.0 + 30.0 * _rand(at, 22), 0.32), 0.86)
	for k in 46:
		var at := Vector3(APRON.position.x + 6.0 + _rand(Vector3(k, 3, 0), 21) * (APRON.size.x - 12.0), y + 0.012, APRON.position.y + 3.0 + _rand(Vector3(k, 4, 0), 21) * (APRON.size.y - 6.0))
		street.mark("", at, _rand(at, 23) * PI, Color(0.07, 0.065, 0.06), Vector2(0.8 + 3.0 * _rand(at, 24), 0.5 + 1.6 * _rand(at, 25)), 0.7)
	for a in AIRLINERS:   # each stand: its box, its number, the walk to the gate
		for sx in [-18.5, 18.5]:
			street.mark("", Vector3(a.x + sx, m + 0.004, a.z), 0.0, Color(0.70, 0.12, 0.09), Vector2(0.22, 40.0), 0.8)
		for k in 7:
			street.mark("", Vector3(a.x, m + 0.004, -5.4 + k * 0.85), 0.0, Color(0.80, 0.79, 0.74), Vector2(3.0, 0.42), 0.8)
	street.part("windsock", Transform3D(Basis(Vector3.UP, 0.6), Vector3(-196.0, G, -72.0)), Color.WHITE, 0.3)
	street.part("windsock", Transform3D(Basis(Vector3.UP, 0.6), Vector3(204.0, G, -72.0)), Color.WHITE, 0.3)
	for x in [-196.0, 204.0]:
		furn.solid_box("white_paint", Vector3(x, 1.5, -72.0), Vector3(0.14, 3.0, 0.14))
	# On the apron: luggage carts, stairs, cones, pallets
	for v : Array in [["airstairs", Vector3(-94.4, G, -13.4), PI, Vector3(6.4, 2.2, 1.8)], ["airstairs", Vector3(-24.0, G, -8.0), 0.4, Vector3(6.4, 2.2, 1.8)], ["bag_carts", Vector3(-68.0, G, -17.0), 0.35, Vector3(8.4, 1.6, 1.6)], ["bag_carts", Vector3(-120.0, G, -7.6), -0.1, Vector3(8.4, 1.6, 1.6)]]:
		street.part(v[0], Transform3D(Basis(Vector3.UP, v[2]), v[1]), Color.WHITE, 0.4)
		furn.solid_box("steel_brushed", (v[1] as Vector3) + Vector3(0, (v[3] as Vector3).y * 0.5, 0), v[3], Basis(Vector3.UP, v[2]))
	for k in 14:
		var a : Vector3 = AIRLINERS[k % 2]
		street.part("cone", Transform3D(Basis(Vector3.UP, k * 1.0), a + Vector3([-16.6, 16.6, -8.2, 8.2, 0.0, -3.0, 3.0][k / 2], 0.02, [-2.0, -2.0, 7.4, 7.4, 20.4, -17.0, -17.0][k / 2])), Color.WHITE, 0.4)
	for k in 5:
		street.part(["litter_case", "litter_bag", "litter_case", "litter_paper", "litter_box"][k], Transform3D(Basis(Vector3.UP, k * 1.4), Vector3([-96.0, -88.0, -44.0, -36.0, -71.0][k], G + 0.02, [-6.0, -11.0, -5.0, -9.0, -12.6][k])), [Color(0.10, 0.12, 0.16), Color(0.36, 0.08, 0.09)][k % 2], 0.4)


## A runway number painted in bars, read from the end it is at ([param dir] 1: read looking east).
func _runway_number(text: String, at: Vector3, dir: float) -> void:
	# Each digit as a 7-segment figure, 12 m long (along the runway), 6 m wide.
	var segs := {"0": "abcdef", "1": "bc", "2": "abged", "8": "abcdefg"}
	var w := 6.0
	var h := 12.0
	var gap := 8.0
	for i in text.length():
		var c := text[i]
		# Digits run across the runway, the first on the reader's left.
		var cz := at.z + dir * (-(text.length() - 1) * gap * 0.5 + i * gap)
		var lines := {"a": [Vector2(h * 0.5, 0), Vector2(0.8, w)], "g": [Vector2(0, 0), Vector2(0.8, w)], "d": [Vector2(-h * 0.5, 0), Vector2(0.8, w)],
			"b": [Vector2(h * 0.25, w * 0.5), Vector2(h * 0.5, 0.8)], "c": [Vector2(-h * 0.25, w * 0.5), Vector2(h * 0.5, 0.8)],
			"f": [Vector2(h * 0.25, -w * 0.5), Vector2(h * 0.5, 0.8)], "e": [Vector2(-h * 0.25, -w * 0.5), Vector2(h * 0.5, 0.8)]}
		for s in segs.get(c, ""):
			var l : Array = lines[s]
			var off : Vector2 = l[0]
			var sz : Vector2 = l[1]
			deco.box("road_marking", Vector3(at.x + dir * off.x, at.y, cz + dir * off.y), Vector3(sz.x, 0.006, sz.y))
#endregion


#region The terminal
func _terminal() -> void:
	var t := TERMINAL
	var cx := t.get_center().x
	# The floor between the end walls' inner faces (WP-093: its ends were flush with the walls' and flickered).
	shell.box("terrazzo", Vector3(cx, G + 0.05, t.get_center().y), Vector3(t.size.x - 0.4, 0.1, t.size.y))
	# The landside wall (south), glass above the doors; the airside wall (north), the gate doors.
	_wall_x(t.end.y, t.position.x, t.end.x, LAND_DOORS)
	_wall_x(t.position.y, t.position.x, t.end.x, GATE_DOORS)
	for x in [t.position.x, t.end.x]:
		shell.box("hall_wall", Vector3(x, TERMINAL_H * 0.5, t.get_center().y), Vector3(0.4, TERMINAL_H, t.size.y))
	shell.box("concrete", Vector3(cx, TERMINAL_H + 0.3, t.get_center().y), Vector3(t.size.x + 2.0, 0.6, t.size.y + 4.0))   # the roof, its eaves
	street.walls.box(street._m("paint_stone"), Vector3(cx, TERMINAL_H + 0.75, t.get_center().y), Vector3(t.size.x + 2.3, 0.5, t.size.y + 4.3))
	deco.box("white_paint", Vector3(cx, TERMINAL_H - 0.1, t.get_center().y), Vector3(t.size.x - 0.8, 0.05, t.size.y - 0.8))   # the ceiling, coffers of beams across it
	for k in 29:
		deco.box("white_paint", Vector3(t.position.x + 5.0 + k * 5.0, TERMINAL_H - 0.35, t.get_center().y), Vector3(0.22, 0.45, t.size.y - 0.8))
	# The hall's lower walls from inside: pale stone sheets under the glass, a steel rail; what hangs and stands along them (WP-204: it was the
	# bare wall of the outside).
	deco.set_material("hall_stone", StreetKit.wall_material("indoor_metro", TERMINAL_H, TERMINAL_H, G))
	var hall := Rect2(t.position.x + 0.2, t.position.y + 0.2, t.size.x - 0.4, t.size.y - 0.4)
	var open := []
	for d : float in LAND_DOORS:
		open.append(["s", d - DOOR_W * 0.5, d + DOOR_W * 0.5, G, DOOR_H])
	for d : float in GATE_DOORS:
		open.append(["n", d - DOOR_W * 0.5, d + DOOR_W * 0.5, G, DOOR_H])
	StreetKit.line_room(deco, "hall_stone", hall, G + 0.1, DOOR_H, open)
	for x : float in [hall.position.x + 0.005, hall.end.x - 0.005]:
		deco.box("hall_stone", Vector3(x, (DOOR_H + TERMINAL_H) * 0.5, hall.get_center().y), Vector3(0.01, TERMINAL_H - DOOR_H, hall.size.y))
	var land_in := StreetKit.along_x(t.position.x, t.end.x, hall.end.y, -1.0)
	var gate_in := StreetKit.along_x(t.position.x, t.end.x, hall.position.y, 1.0)
	for v : Array in [[6.0, "mrt_lockers", 0.0, 0.0], [9.2, "mrt_lockers", 0.0, 0.0], [20.0, "mrt_ad_tea", 1.55, 0.0], [38.5, "vending", 0.0, 0.0], [39.7, "vending", 0.0, 0.0], [45.0, "mrt_ad_clinic", 1.55, 0.0],
			[54.0, "st_atm", 0.0, 0.0], [55.2, "st_atm", 0.0, 0.0], [62.0, "mrt_hydrant", 0.0, 0.0], [83.0, "mrt_ad_tea", 1.55, 0.0], [90.0, "mrt_phone", 1.1, 0.0], [96.0, "mrt_ad_clinic", 1.55, 0.0], [110.0, "mrt_hydrant", 0.0, 0.0]]:
		_along_hall(land_in, t.size.x - float(v[0]) if land_in.basis.x.x < 0.0 else float(v[0]), v[1], v[2])
	for v : Array in [[14.0, "mrt_ad_tea", 1.55], [26.0, "mrt_hydrant", 0.0], [52.0, "mrt_ad_clinic", 1.55], [66.0, "mrt_aed", 1.0], [78.0, "mrt_ad_tea", 1.55], [88.0, "mrt_phone", 1.1], [112.0, "mrt_ad_clinic", 1.55], [122.0, "mrt_hydrant", 0.0]]:
		_along_hall(gate_in, t.size.x - float(v[0]) if gate_in.basis.x.x < 0.0 else float(v[0]), v[1], v[2])
	for k in 9:   # what stands on the roof
		street.part(["ac_stack", "tank", "antenna", "ac_stack", "roof_frame", "tank"][k % 6], Transform3D(Basis.from_scale(Vector3.ONE * 1.6), Vector3(t.position.x + 9.0 + k * 16.5, TERMINAL_H + 1.0, 8.0 + (k % 3) * 5.0)), Color(0.62, 0.62, 0.58), 0.5)
	for k in 7:   # the columns, clad in small tiles
		for z in [9.0, 19.0]:
			furn.solid_box("white_paint", Vector3(t.position.x + 15.0 + k * 20.0, TERMINAL_H * 0.5, z), Vector3(0.8, TERMINAL_H, 0.8))
			street.walls.cylinder(street._m("indoor_tile"), Vector3(t.position.x + 15.0 + k * 20.0, G + 0.1, z), 0.46, 0.46, TERMINAL_H - 0.4, 16, false)
			street.walls.cylinder(street._m("paint_stone"), Vector3(t.position.x + 15.0 + k * 20.0, G + 0.1, z), 0.52, 0.52, 0.22, 16)
			if k % 2 == 0:
				street.sign_at("p_health", Transform3D(Basis.IDENTITY, Vector3(t.position.x + 15.0 + k * 20.0, 1.7, z + 0.47)), 0.01, 1.2)
	# Check-in islands: desks, the belt behind, the airline's board over them.
	for ix in [-88.0, -44.0]:
		furn.solid_box("white_paint", Vector3(ix, G + 0.55, 12.0), Vector3(16.0, 1.1, 1.0))
		furn.box("rubber", Vector3(ix, G + 0.35, 10.6), Vector3(16.0, 0.5, 0.86))
		for s in [-0.47, 0.47]:   # the belt's steel sides and its feet
			deco.box("steel_brushed", Vector3(ix, G + 0.42, 10.6 + s), Vector3(16.0, 0.44, 0.08))
		for k in 5:   # bags that never flew
			var bag := 2.9 * k + 1.4 * _rand(Vector3(ix, k, 3), 17)
			street.part("litter_case", Transform3D(Basis(Vector3.UP, 1.4 + 0.5 * _rand(Vector3(ix, k, 4), 17)), Vector3(ix - 7.0 + bag, G + 0.61, 10.6)), [Color(0.10, 0.12, 0.16), Color(0.36, 0.08, 0.07), Color(0.12, 0.22, 0.30), Color(0.30, 0.27, 0.20)][k % 4], -0.3)
		deco.box("livery_blue", Vector3(ix, G + 3.2, 10.1), Vector3(16.0, 1.2, 0.1))
		for x in [-7.8, 7.8]:
			deco.box("steel_brushed", Vector3(ix + x, G + 3.3, 10.1), Vector3(0.10, 6.5, 0.10))
		for k in 6:
			street.part("checkin", Transform3D(Basis.IDENTITY, Vector3(ix - 6.6 + k * 2.64, G + 0.1, 12.05)), Color.WHITE, -0.3)
		for k in 5:   # the queue's posts and tapes
			for z in [15.0, 16.6]:
				deco.cylinder("steel_brushed", Vector3(ix - 6.0 + k * 3.0, G + 0.1, z), 0.03, 0.03, 0.95, 8)
				deco.cylinder("steel_brushed", Vector3(ix - 6.0 + k * 3.0, G + 0.1, z), 0.17, 0.15, 0.04, 12)
				if k < 4:
					deco.box("livery_blue", Vector3(ix - 4.5 + k * 3.0, G + 0.98, z), Vector3(3.0, 0.05, 0.012))
	# Rows of seats.
	for r in 4:
		for x in [-125.0, -112.0, -20.0, -7.0]:
			var z := 3.0 + r * 1.6
			furn.solid_box("black_metal", Vector3(x, G + 0.35, z), Vector3(8.0, 0.7, 0.5))
			for i in 3:
				street.part("seats", Transform3D(Basis(Vector3.UP, PI), Vector3(x - 2.65 + i * 2.65, G + 0.1, z)), Color(0.13, 0.24, 0.46) if (r + i) % 5 else Color(0.40, 0.40, 0.38), -0.3)
	for k in 15:   # what was left in the hall
		var at := Vector3(-130.0 + _rand(Vector3(k, 6, 1), 31) * 116.0, G + 0.11, 14.0 + _rand(Vector3(k, 7, 1), 31) * 12.0)
		if absf(at.x + 118.0) > 2.0 and absf(at.x + 30.0) > 2.0:
			street.part(["litter_case", "litter_paper", "litter_bag", "litter_case", "litter_box"][k % 5], Transform3D(Basis(Vector3.UP, k * 1.9), at), [Color(0.10, 0.12, 0.16), Color(0.36, 0.08, 0.09), Color(0.16, 0.28, 0.34)][k % 3], 0.4)
	for v : Array in [[Vector3(-118.0, G + 0.1, 25.6), 0.0], [Vector3(-57.0, G + 0.1, 25.8), 0.0], [Vector3(-26.0, G + 0.1, 17.0), 0.8]]:
		street.part("trolleys", Transform3D(Basis(Vector3.UP, v[1]), v[0]), Color.WHITE, 0.3)
		furn.solid_box("steel_brushed", (v[0] as Vector3) + Vector3(0.7, 0.45, 0), Vector3(2.6, 0.9, 0.6), Basis(Vector3.UP, v[1]))
	for k in 4:   # potted trees by the doors, machines for drinks
		street.part("tree_pot", Transform3D(Basis(Vector3.UP, k * 1.7), Vector3([-114.0, -106.0, -69.0, -61.0][k], G + 0.1, 26.6)), Color.WHITE, 0.3)
		furn.solid_box("wood_dark", Vector3([-114.0, -106.0, -69.0, -61.0][k], 0.4, 26.6), Vector3(0.6, 0.8, 0.6))
	for k in 3:
		street.part("vending", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(t.position.x + 0.7, G + 0.1, 8.0 + k * 1.15)), [Color(0.70, 0.10, 0.08), Color(0.10, 0.28, 0.55), Color(0.66, 0.65, 0.60)][k], 0.3)
	furn.solid_box("steel_brushed", Vector3(t.position.x + 0.7, 1.0, 9.15), Vector3(0.8, 1.9, 3.4))
	# The convenience store in the east corner: its glass front, counter, shelves (containers).
	var s := Rect2(-12.0, 20.0, 21.0, 7.6)
	for seg in [[s.position.x, s.position.x + 6.0], [s.position.x + 9.0, s.end.x]]:
		shell.box("glass_clear", Vector3((seg[0] + seg[1]) * 0.5, 1.6, s.position.y), Vector3(seg[1] - seg[0], 3.2, 0.1))
	shell.box("white_paint", Vector3(s.position.x, 1.6, s.get_center().y), Vector3(0.2, 3.2, s.size.y))
	furn.solid_box("white_paint", Vector3(2.0, G + 0.5, 22.0), Vector3(3.0, 1.0, 0.8))
	street.part("counter_glass", Transform3D(Basis.from_scale(Vector3(1.6, 1.0, 1.2)), Vector3(2.0, G + 0.1, 22.0)), Color.WHITE, 0.2)
	for k in 5:
		street.part("shelf_grocery" if k % 2 == 0 else "shelf_daily", Transform3D(Basis(Vector3.UP, PI), Vector3(1.6 + k * 1.3, G + 0.1, 27.2)), Color.WHITE, -0.3)
		if k < 3:
			street.part("shelf_daily" if k == 1 else "shelf_grocery", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(8.4, G + 0.1, 22.0 + k * 1.3)), Color.WHITE, -0.3)
	for v : Array in [["mrt_ad_tea", Vector3(s.position.x - 0.112, G + 1.65, 22.0), -PI * 0.5], ["mrt_ad_clinic", Vector3(s.position.x - 0.112, G + 1.65, 25.4), -PI * 0.5], ["st_magazines", Vector3(s.position.x + 0.36, G + 0.1, 24.8), PI * 0.5],
			["st_cooler", Vector3(s.position.x + 0.45, G + 0.1, 22.0), PI * 0.5], ["st_baskets", Vector3(-1.4, G + 0.1, 20.9), 0.2]]:
		street.part(v[0], Transform3D(Basis(Vector3.UP, v[2]), v[1]), Color.WHITE, -0.3)
	furn.solid_box("steel_brushed", Vector3(s.position.x + 0.45, 0.95, 23.4), Vector3(0.7, 1.7, 4.0))
	furn.solid_box("wood_light", Vector3(4.2, 0.95, 27.2), Vector3(6.6, 1.8, 0.4))
	furn.solid_box("wood_light", Vector3(8.4, 0.95, 23.3), Vector3(0.4, 1.8, 3.9))
	# The departures board over the gate doors.
	street.part("fids", Transform3D(Basis.IDENTITY, Vector3(-70.0, G + 5.0, 0.6)), Color.WHITE, -0.2)
	for x in [-75.0, -65.0]:
		deco.box("steel_brushed", Vector3(x, 7.6, 0.6), Vector3(0.08, 2.8, 0.08))
	for k in 6:   # the hall's lights (a few, dim: the emergency circuit)
		_light(Vector3(t.position.x + 15.0 + k * 24.0, TERMINAL_H - 1.0, t.get_center().y), Color(1.0, 0.95, 0.85), 0.8, 16.0)


## Something along the terminal's inside wall [param at]: [param u] metres along it, [param y] above the floor.
func _along_hall(at: Transform3D, u: float, what: String, y: float) -> void:
	var deep : float = {"vending": 0.42, "st_atm": 0.32, "mrt_lockers": 0.30}.get(what, 0.0)
	street.part(what, StreetKit.at_wall(at, u, G + 0.1 + y, 0.012 + deep), Color.WHITE, -0.3)
	if deep > 0.0:
		var size : Vector3 = {"vending": Vector3(1.0, 1.85, 0.8), "st_atm": Vector3(0.7, 1.7, 0.6), "mrt_lockers": Vector3(2.7, 1.9, 0.58)}[what]
		furn.solid_box("steel_brushed", at * Vector3(u, G + 0.1 + size.y * 0.5, 0.012 + deep), size)


## A wall along x at [param z] from [param x0] to [param x1], with doors (centres) and glass over the ground floor.
func _wall_x(z: float, x0: float, x1: float, doors: Array) -> void:
	var cuts := [x0]
	for d in doors:
		cuts.append(d - DOOR_W * 0.5)
		cuts.append(d + DOOR_W * 0.5)
	cuts.append(x1)
	for i in range(0, cuts.size(), 2):
		var a : float = cuts[i]
		var b : float = cuts[i + 1]
		shell.box("hall_wall", Vector3((a + b) * 0.5, DOOR_H * 0.5, z), Vector3(b - a, DOOR_H, 0.4))
		var land := z > 14.0
		var at := StreetKit.along_x(a, b, z + (0.2 if land else -0.2), 1.0 if land else -1.0)
		for k in int((b - a) / 4.4):   # dark windows with sills in the lower wall, grilles, posters between
			var x := 2.4 + k * 4.4
			if x > b - a - 1.8:
				break
			street.part("win_strip" if k % 2 else "win_strip_b", StreetKit.at_wall(at, x, 1.05, 0.06), Color.WHITE, 0.45)
			if k % 3 == 1:
				street.sign_at(street.next_sign("poster"), StreetKit.at_wall(at, x + 2.15, 1.7, 0.012), 0.008)
			if k % 4 == 2:
				street.part("ac_split", StreetKit.at_wall(at, x, 0.12, 0.0), Color.WHITE, 0.6)
	shell.box("glass_clear", Vector3((x0 + x1) * 0.5, (DOOR_H + TERMINAL_H) * 0.5, z), Vector3(x1 - x0, TERMINAL_H - DOOR_H, 0.2))
	for k in int((x1 - x0) / 2.0):   # mullions, every third a concrete fin; transoms
		var x := x0 + 1.0 + k * 2.0
		if k % 3 == 0:
			deco.box("stone_band", Vector3(x, (DOOR_H + TERMINAL_H) * 0.5, z), Vector3(0.26, TERMINAL_H - DOOR_H, 0.9))
		else:
			deco.box("steel_brushed", Vector3(x, (DOOR_H + TERMINAL_H) * 0.5, z), Vector3(0.07, TERMINAL_H - DOOR_H, 0.24))
	for y in [DOOR_H + 0.06, 5.2, 7.1, TERMINAL_H - 0.06]:
		deco.box("steel_brushed", Vector3((x0 + x1) * 0.5, y, z), Vector3(x1 - x0 - 0.4, 0.09, 0.26))
	for d in doors:   # sliding doors pushed open, a steel hood over them
		deco.box("steel_brushed", Vector3(d, DOOR_H + 0.16, z), Vector3(DOOR_W + 0.5, 0.34, 0.8))
		for sx in [-1.0, 1.0]:
			deco.box("glass_clear", Vector3(d + sx * (DOOR_W * 0.5 - 0.35), DOOR_H * 0.5, z), Vector3(0.7, DOOR_H - 0.1, 0.03))
			deco.box("steel_brushed", Vector3(d + sx * (DOOR_W * 0.5 - 0.72), DOOR_H * 0.5, z), Vector3(0.06, DOOR_H - 0.05, 0.06))
#endregion


#region The tower, the hangar, the fuel farm
func _tower() -> void:
	shell.box("hall_wall", TOWER + Vector3(0, 3.0, 0), Vector3(12.0, 6.0, 12.0))
	shell.box("concrete", TOWER + Vector3(0, (6.0 + TOWER_H) * 0.5, 0), Vector3(5.0, TOWER_H - 6.0, 5.0))
	shell.solid_box("concrete_dark", TOWER + Vector3(0, TOWER_H + 2.6, 0), Vector3(10.0, 5.2, 10.0))
	street.part("tower_cab", Transform3D(Basis(Vector3.UP, 0.0), TOWER + Vector3(0, TOWER_H, 0)), Color.WHITE, 0.35)
	for side in 4:   # its foot: windows, a door, pipes; slits up the shaft
		var at := Transform3D(Basis(Vector3.UP, side * PI * 0.5), TOWER) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 6.0))
		for k in 3:
			for f in 2:
				if !(side == 0 and k == 1 and f == 0):
					street.part("win_strip" if (k + f + side) % 2 else "win_strip_b", at * Transform3D(Basis.IDENTITY, Vector3(-3.9 + k * 3.9, 1.0 + f * 2.7, 0.05)), Color.WHITE, 0.45)
		street.walls.box(street._m("paint_stone"), at * Vector3(0, 6.1, -5.9 + 5.95), Vector3(12.3, 0.35, 0.3), at.basis)
		for f in 7:
			street.part("win_small", at * Transform3D(Basis.IDENTITY, Vector3(1.2 if f % 2 else -1.2, 8.0 + f * 3.4, -3.44)), Color.WHITE, 0.5)
		street.part("pipe", at * Transform3D(Basis.IDENTITY, Vector3(5.4, G, 0.0)), Color(0.5, 0.5, 0.48), 0.6)
		street.part("pipe", at * Transform3D(Basis.IDENTITY, Vector3(5.4, 3.0, 0.0)), Color(0.5, 0.5, 0.48), 0.6)
	street.part("gate_steel", Transform3D(Basis.IDENTITY, TOWER + Vector3(0, 0.01, 6.02)), Color(0.24, 0.30, 0.34), 0.5)


## WP-093 stage 3 (D-181): high-mast floodlights along the apron's terminal side, clear of the airliners' wings, lit
## like Keelung's harbour (the apron read black at night: the airliners could not be seen).
const MASTS := [-130.0, -70.0, -10.0, 60.0]
const MAST_Z := -3.0
const MAST_H := 20.0


func _apron_masts() -> void:
	for mx in MASTS:
		street.part("mast_light", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(1.0, MAST_H / 18.5, 1.0)), Vector3(mx, G, MAST_Z)), Color.WHITE, 0.4)
		furn.solid_box("steel_brushed", Vector3(mx, 3.0, MAST_Z), Vector3(0.6, 6.0, 0.6))
		for lx in [-1.0, 0.0, 1.0]:
			for ly in [17.86, 18.86]:
				deco.box("emissive_warm", Vector3(mx + lx, ly * MAST_H / 18.5, MAST_Z - 0.60), Vector3(0.66, 0.50, 0.03), Basis(Vector3.RIGHT, -0.49))
		var l := SpotLight3D.new()
		l.position = Vector3(mx, MAST_H - 0.4, MAST_Z - 1.0)
		l.rotation = Vector3(-0.75, 0.0, 0.0)   # down and out over the apron (north)
		l.light_color = Color(1.0, 0.96, 0.86)
		l.light_energy = 12.0
		l.spot_range = 80.0
		l.spot_angle = 55.0
		l.shadow_enabled = false
		add_child(l)
		StreetLights.at_dusk(l)
		floodlights += 1


func _hangar() -> void:
	var h := HANGAR
	shell.box("concrete", Vector3(h.get_center().x, G + 0.04, h.get_center().y - 0.2), Vector3(h.size.x - 0.8, 0.08, h.size.y - 0.4))   # between the walls (WP-093)
	shell.box("hangar_grey", Vector3(h.get_center().x, HANGAR_H * 0.5, h.end.y - 0.2), Vector3(h.size.x, HANGAR_H, 0.4))   # the back (south)
	for x in [h.position.x + 0.2, h.end.x - 0.2]:
		shell.box("hangar_grey", Vector3(x, HANGAR_H * 0.5, h.get_center().y), Vector3(0.4, HANGAR_H, h.size.y))
	# The roof, closed (the picture check found sky between three planes): a flat roof and a raised ridge on it; the
	# door's lintel over the open north side.
	furn.box("corrugated_grey", Vector3(h.get_center().x, HANGAR_H, h.get_center().y), Vector3(h.size.x + 0.6, 0.3, h.size.y + 0.6))
	furn.box("corrugated_grey", Vector3(h.get_center().x, HANGAR_H + 0.7, h.get_center().y), Vector3(h.size.x / 3.0, 1.1, h.size.y + 0.6))
	shell.box("hangar_grey", Vector3(h.get_center().x, HANGAR_H - 0.8, h.position.y), Vector3(h.size.x, 1.6, 0.4))
	# The sliding doors, pushed back to the sides.
	for x in [h.position.x + 2.0, h.end.x - 2.0]:
		shell.box("corrugated_blue", Vector3(x, (HANGAR_H - 1.6) * 0.5, h.position.y - 0.6), Vector3(4.0, HANGAR_H - 1.6, 0.3))
	# From inside: painted blocks to 3.2 m, clean sheets over them, a rail between (WP-204: it was the weathered outside, moss at its foot).
	deco.set_material("hangar_low", StreetKit.wall_material("indoor_school", G + 3.2, 3.2, G))
	deco.set_material("hangar_high", StreetKit.wall_material("tin_white", 40.0, 40.0, -40.0))
	var inside := Rect2(h.position.x + 0.4, h.position.y + 0.2, h.size.x - 0.8, h.size.y - 0.6)
	for band : Array in [["hangar_low", G, 3.2], ["hangar_high", 3.2, HANGAR_H - 0.15]]:
		StreetKit.line_room(deco, band[0], inside, band[1], band[2], [["n", inside.position.x, inside.end.x, band[1], band[2]]])
	for x : float in [inside.position.x + 0.04, inside.end.x - 0.04]:
		deco.box("steel_brushed", Vector3(x, 3.2, inside.get_center().y), Vector3(0.06, 0.09, inside.size.y))
	deco.box("steel_brushed", Vector3(inside.get_center().x, 3.2, inside.end.y - 0.04), Vector3(inside.size.x, 0.09, 0.06))
	# Its frame: portals of steel, purlins under the roof, a gantry crane's rail, windows high in the back wall; pipes outside
	for k in 6:
		var z := h.position.y + 3.0 + k * 6.0
		for x in [h.position.x + 0.62, h.end.x - 0.62]:
			deco.box("steel_brushed", Vector3(x, (HANGAR_H - 0.6) * 0.5, z), Vector3(0.42, HANGAR_H - 0.6, 0.22))
		deco.box("steel_brushed", Vector3(h.get_center().x, HANGAR_H - 0.5, z), Vector3(h.size.x - 1.0, 0.14, 0.24))
		deco.box("steel_brushed", Vector3(h.get_center().x, HANGAR_H - 1.7, z), Vector3(h.size.x - 1.0, 0.14, 0.24))
		for i in 21:
			var x0 := h.position.x + 1.0 + i * 2.0
			deco.tube("steel_brushed", Vector3(x0, HANGAR_H - (0.5 if i % 2 else 1.7), z), Vector3(x0 + 2.0, HANGAR_H - (1.7 if i % 2 else 0.5), z), 0.05, 5)
	for i in 9:
		deco.box("steel_brushed", Vector3(h.position.x + 4.0 + i * 4.5, HANGAR_H - 0.3, h.get_center().y), Vector3(0.10, 0.18, h.size.y - 1.0))
	for i in 7:
		street.part("win_strip" if i % 2 else "win_strip_b", Transform3D(Basis(Vector3.UP, PI), Vector3(h.position.x + 4.0 + i * 6.0, 6.4, h.end.y - 0.45)), Color.WHITE, 0.6)
		street.part("win_strip", Transform3D(Basis.IDENTITY, Vector3(h.position.x + 4.0 + i * 6.0, 6.4, h.end.y + 0.05)), Color.WHITE, 0.6)
	for x in [h.position.x - 0.02, h.end.x + 0.02]:
		var out := -1.0 if x < h.get_center().x else 1.0
		var at := StreetKit.along_z(h.position.y, h.end.y, x, out)
		for k in 6:
			street.part("pipe", StreetKit.at_wall(at, 3.0 + k * 6.0, G, 0.0) * Transform3D(Basis.from_scale(Vector3(1, 3.4, 1)), Vector3.ZERO), Color(0.5, 0.5, 0.48), 0.6)
			street.part("weeds", StreetKit.at_wall(at, 1.4 + k * 6.0, G, 0.05), Color.WHITE, 0.4)
	for k in 4:   # oil on the floor, the plane's box painted on it
		street.mark("", Vector3(h.position.x + 8.0 + k * 8.0, G + 0.092, h.position.y + 9.0 + (k % 3) * 8.0), k * 0.9, Color(0.05, 0.045, 0.04), Vector2(1.0 + 0.5 * k, 0.8 + 0.3 * k), 0.8)
	for e : Array in [[Vector3(PLANE.x, G + 0.09, PLANE.z - 4.6), Vector2(12.6, 0.12)], [Vector3(PLANE.x, G + 0.09, PLANE.z + 6.6), Vector2(12.6, 0.12)], [Vector3(PLANE.x - 6.3, G + 0.09, PLANE.z + 1.0), Vector2(0.12, 11.2)], [Vector3(PLANE.x + 6.3, G + 0.09, PLANE.z + 1.0), Vector2(0.12, 11.2)]]:
		street.mark("", e[0], 0.0, Color(0.86, 0.64, 0.14), e[1], 0.8)
	# Inside: a workbench along the east wall, an engine hoist, spare wheels, oil drums, the lights.
	furn.solid_box("wood_dark", Vector3(h.end.x - 1.0, G + 0.45, -22.0), Vector3(1.0, 0.9, 6.0))
	for k in 3:
		street.part("shelf_tools", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(h.end.x - 0.72, G + 0.08, -24.0 + k * 1.3)), Color.WHITE, -0.4)
	street.walls.box(street._m("plank"), Vector3(h.end.x - 1.05, G + 0.92, -20.2), Vector3(0.9, 0.07, 2.6))
	for x in [-0.36, 0.36]:
		for z in [-1.2, 0.0, 1.2]:
			street.walls.box(street._m("tin_grey"), Vector3(h.end.x - 1.05 + x, G + 0.5, -20.2 + z), Vector3(0.06, 0.84, 0.06))
	street.part("crates", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(h.end.x - 1.05, G + 0.10, -20.6)), Color.WHITE, 0.4)
	street.part("engine", Transform3D(Basis(Vector3.UP, 0.3), Vector3(h.position.x + 5.0, G + 0.08, -12.0)), Color.WHITE, 0.4)      # the engine that waits on its stand
	furn.solid_box("yellow_paint", Vector3(h.position.x + 4.8, G + 0.8, -12.0), Vector3(2.0, 1.6, 1.2))
	street.part("tyres", Transform3D(Basis.IDENTITY, Vector3(h.position.x + 2.0, G + 0.08, -34.0)), Color.WHITE, 0.5)
	furn.solid_box("rubber", Vector3(h.position.x + 2.0, 0.5, -34.0), Vector3(0.7, 1.0, 0.7))
	for k in 3:
		street.part("drum", Transform3D(Basis(Vector3.UP, k * 1.0), Vector3(h.end.x - 2.0 - k * 0.8, G + 0.08, -6.5)), Color(0.10, 0.27, 0.55), 0.4)
	furn.solid_box("avgas_blue", Vector3(h.end.x - 2.8, 0.5, -6.5), Vector3(2.3, 1.0, 0.7))
	street.part("rack_bay", Transform3D(Basis.from_scale(Vector3(1.0, 0.62, 0.8)), Vector3(h.position.x + 14.0, G + 0.08, h.end.y - 1.2)), Color.WHITE, 0.4)
	street.part("pallet", Transform3D(Basis.IDENTITY, Vector3(h.position.x + 13.6, G + 0.08, h.end.y - 1.2)), Color.WHITE, 0.4)
	furn.solid_box("wood_light", Vector3(h.position.x + 13.8, 0.8, h.end.y - 1.2), Vector3(2.8, 1.6, 1.0))
	street.part("table_set", Transform3D(Basis(Vector3.UP, 0.4), Vector3(h.position.x + 20.0, G + 0.08, h.end.y - 2.2)), Color.WHITE, -0.3)
	furn.solid_box("wood_light", Vector3(h.position.x + 20.0, 0.4, h.end.y - 2.2), Vector3(0.9, 0.8, 0.6))
	for k in 3:
		_light(Vector3(h.get_center().x, HANGAR_H - 1.2, h.position.y + 8.0 + k * 10.0), Color(1.0, 0.95, 0.85), 2.2, 18.0)   # the work lights (2.2: the plane read black at 0.9)
	deco.box("yellow_paint", Vector3(h.get_center().x, G + 0.02, h.position.y + 0.5), Vector3(h.size.x - 1.0, 0.01, 0.3))
	for x in [PLANE.x - 7.0, PLANE.x + 7.0]:   # lamps on stands either side of the plane (overhead light left its sides black)
		furn.cylinder("black_metal", Vector3(x, G, PLANE.z - 4.0), 0.06, 0.06, 3.2, 6)
		deco.box("emissive_warm", Vector3(x, G + 3.3, PLANE.z - 4.0), Vector3(0.5, 0.35, 0.35))
		_light(Vector3(x, G + 3.0, PLANE.z - 4.0), Color(1.0, 0.93, 0.8), 1.6, 14.0)


func _fuel_farm() -> void:
	var f := FUEL_FARM
	shell.box("concrete", Vector3(f.get_center().x, G + 0.05, f.get_center().y), Vector3(f.size.x, 0.1, f.size.y))
	# The bund round the tanks (open on the apron side), the two tanks on their saddles.
	shell.box("concrete", Vector3(f.get_center().x, 0.4, f.end.y - 10.0), Vector3(30.0, 0.8, 0.4))
	shell.box("concrete", Vector3(f.position.x + 5.0, 0.4, f.end.y - 19.0), Vector3(0.4, 0.8, 18.0))
	shell.box("concrete", Vector3(f.end.x - 5.0, 0.4, f.end.y - 19.0), Vector3(0.4, 0.8, 18.0))
	for z in [-31.0, -22.0]:
		street.part("fuel_tank", Transform3D(Basis.IDENTITY, Vector3(f.get_center().x, G + 0.1, z)), Color.WHITE, 0.5)
		furn.solid_box("tank_white", Vector3(f.get_center().x, 2.2, z), Vector3(25.0, 3.4, 3.4))
	# The office cabin and the pump stand by the apron.
	var office := Rect2(f.end.x - 6.0, f.end.y - 6.0, 6.0, 6.0)
	shell.solid_box("white_paint", Vector3(f.end.x - 3.0, 1.4, f.end.y - 3.0), Vector3(6.0, 2.8, 6.0))
	street.walls.box(street._m("tin_white"), Vector3(office.get_center().x, 1.42, office.get_center().y), Vector3(6.0, 2.72, 6.0))
	street.walls.box(street._m("raw"), Vector3(office.get_center().x, 2.86, office.get_center().y), Vector3(6.4, 0.16, 6.4))
	for side in 2:
		var at := StreetKit.along_x(office.position.x, office.end.x, office.position.y if side == 0 else office.end.y, -1.0 if side == 0 else 1.0)
		street.part("win_strip", StreetKit.at_wall(at, 1.9, 1.0, 0.05), Color.WHITE, 0.5)
		street.part("gate_steel" if side == 0 else "win_a", StreetKit.at_wall(at, 4.7, 0.1 if side == 0 else 1.0, 0.02 if side == 0 else 0.13) * Transform3D(Basis.from_scale(Vector3(0.7, 0.86, 1.0) if side == 0 else Vector3.ONE), Vector3.ZERO), Color(0.26, 0.32, 0.36), 0.5)
		street.part("ac_split", StreetKit.at_wall(at, 3.4, 0.3, 0.0), Color.WHITE, 0.5)
	street.part("fuel_pump", Transform3D(Basis(Vector3.UP, PI), Vector3(f.position.x + 4.0, G, f.position.y - 2.0)), Color(0.10, 0.27, 0.55), 0.4)
	furn.solid_box("steel_brushed", Vector3(f.position.x + 4.0, G + 0.8, f.position.y - 2.0), Vector3(1.2, 1.6, 0.8))
	for k in 5:
		street.part("drum", Transform3D(Basis(Vector3.UP, k * 1.3), Vector3(f.position.x + 1.4 + (k % 3) * 0.66, G + 0.1, f.end.y - 2.0 - (k / 3) * 0.66)), [Color(0.10, 0.27, 0.55), Color(0.55, 0.14, 0.08)][k % 2], 0.6)
	furn.solid_box("avgas_blue", Vector3(f.position.x + 2.0, 0.55, f.end.y - 2.3), Vector3(2.0, 1.0, 1.4))
	# A refuelling bowser on the apron.
	street.part("bowser", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(f.position.x - 8.0, G, f.get_center().y + 1.0)), Color.WHITE, 0.4)
	furn.solid_box("avgas_blue", Vector3(f.position.x - 8.0, G + 1.5, f.get_center().y + 1.2), Vector3(2.4, 2.8, 7.6))
#endregion


#region Landside, the fence, the edges, the far view
func _landside() -> void:
	var y := G + 0.008
	deco.box("paving", Vector3(FORECOURT.get_center().x, y, FORECOURT.get_center().y), Vector3(FORECOURT.size.x, 0.016, FORECOURT.size.y))
	deco.box("asphalt", Vector3(CAR_PARK.get_center().x, y, CAR_PARK.get_center().y), Vector3(CAR_PARK.size.x, 0.016, CAR_PARK.size.y))
	deco.box("asphalt", Vector3(ROAD.get_center().x, y, ROAD.get_center().y), Vector3(ROAD.size.x, 0.016, ROAD.size.y))
	deco.box("asphalt", Vector3(DUNHUA.get_center().x, y, DUNHUA.get_center().y), Vector3(DUNHUA.size.x, 0.016, DUNHUA.size.y))
	street.road(ROAD, y + 0.012, true)
	street.road(DUNHUA, y + 0.012, false)
	for z in [ROAD.position.y + 4.0, ROAD.end.y - 4.0]:
		for k in 60:
			street.mark("", Vector3(ROAD.position.x + 5.0 + k * 10.0, y + 0.012, z), 0.0, Color(0.80, 0.79, 0.74), Vector2(4.0, 0.14), 0.8)
	for k in 14:   # the crossing to the terminal, over Minquan East Road
		street.mark("", Vector3(-40.0, y + 0.013, ROAD.position.y + 1.0 + k * 1.1), 0.0, Color(0.80, 0.79, 0.74), Vector2(4.0, 0.55), 0.78)
	for r : Rect2 in [Rect2(ROAD.position.x, ROAD.end.y, DUNHUA.position.x - ROAD.position.x, 4.0), Rect2(DUNHUA.end.x, ROAD.end.y, ROAD.end.x - DUNHUA.end.x, 4.0), Rect2(DUNHUA.position.x - 4.0, ROAD.end.y + 4.0, 4.0, 42.0), Rect2(DUNHUA.end.x, ROAD.end.y + 4.0, 4.0, 42.0)]:
		deco.box("paving", Vector3(r.get_center().x, y + 0.004, r.get_center().y), Vector3(r.size.x, 0.024, r.size.y))   # pavements
	for z in [ROAD.position.y, ROAD.end.y]:
		deco.box("curb", Vector3((ROAD.position.x + DUNHUA.position.x) * 0.5 if z > 50.0 else 0.0, G + 0.05, z), Vector3((DUNHUA.position.x - ROAD.position.x) if z > 50.0 else ROAD.size.x, 0.10, 0.2))
	deco.box("curb", Vector3((ROAD.end.x + DUNHUA.end.x) * 0.5, G + 0.05, ROAD.end.y), Vector3(ROAD.end.x - DUNHUA.end.x, 0.10, 0.2))
	# The drop-off lane's kerb, the canopy over the doors.
	deco.box("curb", Vector3(FORECOURT.get_center().x, G + 0.08, 36.0), Vector3(FORECOURT.size.x, 0.16, 0.3))
	furn.box("concrete", Vector3(TERMINAL.get_center().x, 5.0, 33.0), Vector3(TERMINAL.size.x, 0.4, 10.0))
	street.walls.box(street._m("paint_stone"), Vector3(TERMINAL.get_center().x, 5.05, 38.06), Vector3(TERMINAL.size.x + 0.2, 0.7, 0.14))
	for k in 6:
		var x := TERMINAL.position.x + 10.0 + k * 26.0
		furn.solid_box("white_paint", Vector3(x, 2.5, 37.5), Vector3(0.5, 5.0, 0.5))
		street.walls.box(street._m("white_mosaic"), Vector3(x, 2.4, 37.5), Vector3(0.56, 4.8, 0.56))
		street.part(["park_bench", "trolleys", "barricade", "park_bench", "postbox", "bags"][k], Transform3D(Basis(Vector3.UP, PI if k == 0 or k == 3 else 0.0), Vector3(x + 4.0, G + 0.02, 34.6)), Color.WHITE, 0.4)
	street._light(Vector3(-65.0, 4.4, 33.0), Color(0.85, 0.94, 1.0), 16.0, 2.0)
	street._light(Vector3(-110.0, 4.4, 33.0), Color(0.85, 0.94, 1.0), 16.0, 1.6)
	for k in 11:   # the car park's bays, hedges round it
		for z in [CAR_PARK.position.y + 3.2, CAR_PARK.end.y - 3.2]:
			street.mark("", Vector3(CAR_PARK.position.x + 1.8 + k * 8.5, y + 0.012, z), 0.0, Color(0.80, 0.79, 0.74), Vector2(0.12, 5.0), 0.8)
			street.mark("", Vector3(CAR_PARK.position.x + 1.8 + k * 8.5 + 2.8, y + 0.012, z), 0.0, Color(0.80, 0.79, 0.74), Vector2(0.12, 5.0), 0.8)
	for k in 17:
		street.part("hedge", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(CAR_PARK.end.x + 1.2, G, CAR_PARK.position.y + 1.2 + k * 2.1)) if k < 8 else Transform3D(Basis.IDENTITY, Vector3(CAR_PARK.position.x - 6.0 + (k - 8) * 2.1 - 8.0, G, 29.4)), Color.WHITE, 0.4)
	for k in 13:
		_parked.append([Transform3D(Basis(Vector3.UP, 0.3 + 0.07 * sin(k * 2.0)), Vector3(18.0 - k * 0.86, G + 0.02, 44.6)), ["car_paint_white", "black_metal", "car_paint_red", "car_paint_silver", "car_paint_blue"][k % 5]])
	# Cars left in the car park and at the kerb; a bus at the stop.
	for k in 10:
		var x := CAR_PARK.position.x + 6.0 + k * 8.5
		var col : String = ["car_paint_white", "car_paint_silver", "car_paint_blue", "car_paint_red"][k % 4]
		if k % 3 == 1:
			continue
		_car(Vector3(x, G, 36.0 + (k % 2) * 6.0), col)
	_car(Vector3(-120.0, G, 41.0), "car_paint_silver")
	_car(Vector3(-70.0, G, 41.5), "car_paint_white")
	VehicleModels.leave(self, furn, VehicleModels.along_x(Vector3(-20.0, G, 56.0)), "bus")
	# Street trees along the road, lamps; Dunhua North Road is an avenue of camphors, crown to crown.
	for k in 40:
		var x := ROAD.position.x + 8.0 + k * 15.0
		if absf(x - DUNHUA.get_center().x) > 17.0:
			_tree(Vector3(x, G, 66.6), 0.95 + 0.2 * _rand(Vector3(x, 0, 0), 41), "tree_camphor" if k % 4 else "tree_slim")
		if k % 2 == 0:
			var p := Vector3(x + 7.5, G, 46.8)
			if p.x < -46.0 or p.x > -34.0:
				street.part("lamp_road", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.8, 0.72, 0.8)), p), Color.WHITE, 0.4)
				furn.solid_box("black_metal", p + Vector3(0, 2.0, 0), Vector3(0.24, 4.0, 0.24))
				if k % 4 == 0:
					street._light(p + Vector3(0, 6.6, 1.4), Color(1.0, 0.84, 0.58), 17.0, 1.7)
	for k in 6:
		for x in [DUNHUA.position.x - 1.6, DUNHUA.end.x + 1.6]:
			_tree(Vector3(x, G, ROAD.end.y + 5.0 + k * 7.0), 1.15 + 0.2 * _rand(Vector3(x, 0, k), 42))
	for k in 5:
		street.part(["cabinet", "postbox", "hydrant", "bus_shelter", "park_bench"][k], Transform3D(Basis(Vector3.UP, [PI, PI, 0.0, PI, PI][k]), Vector3([-64.0, -60.0, -21.0, -12.0, 20.0][k], G + 0.02, [66.0, 66.0, 65.0, 66.4, 66.8][k])), Color.WHITE, 0.4)
	furn.solid_box("steel_brushed", Vector3(-12.0, 1.3, 67.0), Vector3(5.2, 2.6, 0.12))


func _car(at: Vector3, col: String) -> void:
	VehicleModels.leave_searched(self, furn, Transform3D(Basis(Vector3.UP, PI), at), col, CONTAINERS, _boots)


## The airside fence: west of the terminal and east of it to the edge, along z 28; its gate by the tower stands open.
func _fence() -> void:
	for seg in [[AREA.position.x, TERMINAL.position.x], [TERMINAL.end.x, FENCE_GATE.x], [FENCE_GATE.y, LinHouse.GAP.x], [LinHouse.GAP.y, AREA.end.x]]:
		var a : float = seg[0]
		var b : float = seg[1]
		shell.box("fence", Vector3((a + b) * 0.5, 1.4, FENCE_Z), Vector3(b - a, 2.8, 0.05))
		for k in int((b - a) / 3.0) + 1:
			furn.cylinder("steel_brushed", Vector3(a + k * 3.0, G, FENCE_Z), 0.05, 0.05, 2.9, 6)
	# One panel has been folded back for years: everybody in the lane behind goes through there (WP-215).
	deco.box("fence", Vector3(LinHouse.GAP.y + 0.55, 1.4, FENCE_Z - 1.2), Vector3(3.0, 2.8, 0.05), Basis(Vector3.UP, 1.15))
	# The gate's leaves, swung open against the fence.
	for x in [FENCE_GATE.x - 3.5, FENCE_GATE.y + 3.5]:
		deco.box("fence", Vector3(x, 1.4, FENCE_Z - 0.3), Vector3(7.0, 2.8, 0.05))


func _edges() -> void:
	var a := AREA
	var hoard := func(p: Vector2, q: Vector2, town: Vector3) -> void:   # a concrete wall, sheets and posters on it, weeds at its foot
		var c := (p + q) * 0.5
		var along := absf(q.x - p.x) > absf(q.y - p.y)
		var long := p.distance_to(q)
		shell.box("concrete", Vector3(c.x, 1.6, c.y), Vector3(long, 3.2, 0.2) if along else Vector3(0.2, 3.2, long))
		var n := maxi(1, roundi(long / 9.0))
		for i in n:
			var o := p.lerp(q, (i + 0.5) / n)
			var r := _rand(Vector3(o.x, 0, o.y), 61)
			if r < 0.55:
				street.walls.box(street._m(["tin_green", "tin_blue", "tin_white", "tin_cream"][int(r * 97.0) % 4]), Vector3(o.x, 1.45, o.y) + town * 0.14, Vector3(long / n - 0.04, 2.5, 0.05) if along else Vector3(0.05, 2.5, long / n - 0.04))
			elif r < 0.8:
				street.sign_at(street.next_sign("poster"), Transform3D(Basis(Vector3.UP, atan2(town.x, town.z)), Vector3(o.x, 1.7, o.y) + town * 0.115), 0.01)
			if r > 0.3:
				street.part("weeds", Transform3D(Basis(Vector3.UP, atan2(town.x, town.z)), Vector3(o.x + 1.0, G, o.y) + town * 0.2), Color.WHITE, 0.4)
	hoard.call(Vector2(a.position.x, a.position.y - 0.1), Vector2(a.end.x, a.position.y - 0.1), Vector3(0, 0, 1))
	hoard.call(Vector2(a.position.x - 0.1, a.position.y), Vector2(a.position.x - 0.1, a.end.y), Vector3(1, 0, 0))
	hoard.call(Vector2(a.end.x + 0.1, a.position.y), Vector2(a.end.x + 0.1, a.end.y), Vector3(-1, 0, 0))
	# The south edge, with Dunhua North Road's gap: the hoarding at the road's end beyond the exit; the city's houses look over it.
	for seg in [[a.position.x, DUNHUA.position.x], [DUNHUA.end.x, a.end.x]]:
		hoard.call(Vector2(seg[0], a.end.y + 0.1), Vector2(seg[1], a.end.y + 0.1), Vector3(0, 0, -1))
		var n := roundi((seg[1] - seg[0]) / 9.5)
		var w : float = (seg[1] - seg[0]) / n
		for i in n:
			var x0 : float = seg[0] + i * w
			var opt := {"kind": "closed", "over": [0.0, 0.9, 1.0][int(_rand(Vector3(x0, 1, 1), 52) * 3.0)], "style": int(_rand(Vector3(x0, 1, 1), 53) * 900.0), "clutter": 0.0, "fronts": 1}
			if i == 0 or i == n - 1:
				opt["side0" if i == 0 else "side1"] = ""
			street.house(0, x0, x0 + w, a.end.y + 2.6, a.end.y + 15.0, -1.0, 4 + int(_rand(Vector3(x0, 1, 1), 54) * 3.8), opt)
	shell.box("concrete", Vector3(DUNHUA.get_center().x, 1.6, a.end.y + 4.0), Vector3(DUNHUA.size.x + 0.4, 3.2, 0.2))
	for x in [DUNHUA.position.x, DUNHUA.end.x]:
		shell.box("concrete", Vector3(x, 1.6, a.end.y + 2.0), Vector3(0.2, 3.2, 4.0))
	deco.box("asphalt", Vector3(DUNHUA.get_center().x, G + 0.008, a.end.y + 2.0), Vector3(DUNHUA.size.x, 0.016, 4.0))
	shell.box("grass", Vector3(DUNHUA.get_center().x, G - 0.25, a.end.y + 2.0), Vector3(DUNHUA.size.x, 0.5, 4.0))


func _far() -> void:
	far.box("river", Vector3(0.0, -0.5, -260.0), Vector3(1600.0, 0.05, 160.0))   # the Keelung River beyond the north fence
	far.box("grass", Vector3(0.0, -0.7, -165.0), Vector3(1600.0, 0.4, 32.0))
	for k in 60:   # trees and blocks along the far bank (Dazhi)
		var x := -590.0 + k * 20.0 + 9.0 * _rand(Vector3(k, 0, 0), 71)
		var h := 14.0 + pow(_rand(Vector3(k, 0, 0), 72), 2.0) * 44.0
		far.box(["town_a", "town_b", "town_c"][k % 3], Vector3(x, h * 0.5 - 1.0, -372.0 - (k % 4) * 11.0), Vector3(12.0 + 9.0 * _rand(Vector3(k, 0, 0), 73), h, 12.0))
	StreetKit.ridge(far, "hill_near", -352.0, -900.0, 900.0, [[-400.0, 9.0, 380.0], [300.0, 9.0, 480.0]], 1.8, 0.7)
	StreetKit.ridge(far, "hill_near", -470.0, -1000.0, 1000.0, [[-330.0, 46.0, 150.0], [-90.0, 30.0, 220.0], [420.0, 58.0, 260.0], [800.0, 40.0, 200.0]], 5.0, 2.9)
	StreetKit.ridge(far, "hill_far", -2600.0, -3000.0, 3000.0, [[-500.0, 900.0, 900.0], [350.0, 760.0, 700.0], [1500.0, 560.0, 700.0], [-1700.0, 620.0, 600.0]], 22.0, 5.1)   # Yangmingshan
	street.part("palace_hotel", Transform3D(Basis(Vector3.UP, 0.35), Vector3(-330.0, 36.0, -452.0)), Color.WHITE, 0.3)   # the red palace of a hotel on its hill, over the river
	var own := [Rect2(AREA.position, AREA.size + Vector2(0.0, 18.0))]
	for k in 36:   # the city south of the road, over its first houses
		var x := -360.0 + k * 20.5 + 8.0 * _rand(Vector3(k, 1, 0), 71)
		var h := 24.0 + pow(_rand(Vector3(k, 1, 0), 72), 1.7) * 46.0
		far.box(["town_a", "town_b", "town_c"][(k * 2) % 3], Vector3(x, h * 0.5, 160.0 + (k % 5) * 24.0), Vector3(13.0 + 8.0 * _rand(Vector3(k, 1, 0), 73), h, 16.0))
		if absf(x) < 330.0:
			own.append(Rect2(x - 11.0, 151.0 + (k % 5) * 24.0, 22.0, 18.0))
	# and on all three sides, between and beyond them (WP-219, KI-063)
	CityFabric.beyond(self, Rect2(-780.0, -149.0, 1560.0, 640.0), own, [Rect2(-790.0, ROAD.position.y, 1580.0, ROAD.size.y), Rect2(DUNHUA.position.x, 100.0, DUNHUA.size.x, 420.0)], 31)
	for r : Rect2 in [Rect2(-780.0, ROAD.position.y, 478.0, ROAD.size.y), Rect2(302.0, ROAD.position.y, 478.0, ROAD.size.y)]:
		street.road(r, -0.04, true)
	# Taipei 101, four kilometres south-east, over all of it
	StreetKit.far_tower(far, Vector3(1150.0, -4.0, 2300.0))
#endregion


#region The aircraft
## An airliner left at its stand, nose south: a fuselage, wings, engines, tail, gear. Its own node (stage 4c).
func _airliner(at: Vector3) -> Node3D:
	# Solid: boxes round the modelled jet (WP-208, tools/assets/street/modules_air.py), its belly over a person's head (WP-196).
	var k := MeshKit.new()
	const Y := 3.95
	k.solid_box("livery_white", Vector3(0, Y, 1.0), Vector3(3.6, 3.6, 34.0))
	k.solid_box("livery_white", Vector3(0, Y + 0.6, -18.0), Vector3(2.2, 2.4, 6.0))
	for s in [-1.0, 1.0]:   # the wings, swept; the engines; the tailplane
		k.solid_box("livery_white", Vector3(s * 8.6, Y - 0.6, 0.0), Vector3(14.8, 0.4, 4.6), Basis(Vector3.UP, s * 0.42) * Basis(Vector3.BACK, s * 0.062))
		k.solid_box("metal", Vector3(s * 5.7, Y - 2.12, 3.6), Vector3(1.9, 1.9, 5.2))
		k.solid_box("livery_white", Vector3(s * 3.0, Y + 1.4, -19.6), Vector3(5.4, 0.25, 2.4), Basis(Vector3.UP, s * 0.4))
		k.solid_box("rubber", Vector3(s * 3.0, 1.1, -1.6), Vector3(0.9, 2.2, 1.2))
	k.solid_box("livery_blue", Vector3(0, Y + 4.4, -18.4), Vector3(0.36, 5.6, 4.0))
	k.solid_box("rubber", Vector3(0, 1.0, 13.2), Vector3(0.7, 2.0, 0.9))
	var n := Node3D.new()
	n.name = "Airliner"
	add_child(n)
	n.position = at
	k.build_into(n, "Body", true, 1)
	var far_ := StreetKit.single("airliner_far", Color.WHITE, 0.08)
	var near := StreetKit.single("airliner", Color.WHITE, 0.08)
	near.visibility_range_end = 150.0
	far_.visibility_range_begin = 150.0
	for m : MultiMeshInstance3D in [near, far_]:
		m.rotation.y = -PI * 0.5   # its nose (+x) south
		n.add_child(m)
	return n


## Amy's plane: a four-seat high-wing single, white with a blue stripe, B-07216, nose north. A StaticBody's node of
## its own (stage 4b repairs it; it sits on the hangar floor).
func _plane() -> Node3D:
	var n := AnimatableBody3D.new()   # stage 4c taxis it (it pushes what it meets)
	n.name = "AmyPlane"
	n.sync_to_physics = false   # placed directly at the threshold on a load (synced, a set position did not hold)
	add_child(n)
	n.position = PLANE
	var seen := StreetKit.single("plane_light", Color.WHITE, 0.10)   # WP-208 (modules_air.py), its nose (+x) towards -z
	seen.name = "Model"
	seen.rotation.y = PI * 0.5
	n.add_child(seen)
	for c in [[Vector3(0, 1.3, 0.6), Vector3(1.2, 1.4, 7.0)], [Vector3(0, 2.15, -0.3), Vector3(11.0, 0.2, 1.5)], [Vector3(0, 1.8, 5.4), Vector3(3.4, 1.4, 1.1)]]:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = c[1]
		cs.shape = bs
		cs.position = c[0]
		n.add_child(cs)
	return n
#endregion


#region Containers, the exit, zones, arrival, signs
func _containers() -> void:
	for c in CONTAINERS:
		var always : Array[StringName] = []
		if c.size() > 6:
			always.assign(c[6])
		var at_ := VehicleModels.spot(c, _boots)
		containers.append(InteriorKit.container(geo, at_[0], at_[1], at_[2], c[0], load("res://game/items/loot_tables/%s.tres" % c[4]), c[5], always))


func _exit() -> void:
	exit = TravelExit.new()
	exit.name = "ExitDunhuaSouth"
	exit.destination = &"taipei"
	exit.arrival_connector = &"KeelungRdNorth"
	exit.route_title = "Dunhua North Road, back into the city"
	exit.sign_zh = "往 信義 市區"
	exit.sign_en = "To Xinyi, city centre"
	exit.size = Vector3(8.0, 4.0, DUNHUA.size.x + 2.0)
	exit.hours_on_foot = 1.5
	exit.hours_by_car = 0.4
	exit.risk = 0.35
	add_child(exit)
	exit.global_position = Vector3(DUNHUA.get_center().x, 1.5, EXIT_Z)
	exit.rotation.y = PI * 0.5   # out is +z (local -x), the sign faces north, to the airport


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
		zone.global_position = Vector3(r.get_center().x, 1.5, r.get_center().y)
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
		push_error("SongshanRegion: cannot read %s" % SIGNAGE)
		return
	for s in data["signs"]:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var n := XinyiSouthDressing._normal(s.faces)
		var w : float = s.width
		if String(s.kind) == "shop":   # the airport's name over its doors, the hangar's, the fuel farm's: painted boards (WP-208)
			var id := "songshan:" + String(s.id)
			street.sign_at(id, Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)), pos + n * 0.2), 0.22, clampf(w / StreetKit.sign_size(id).x, 0.8, 2.9 if s.id == "ss_name" else 1.8))
			continue
		var col := Color(s.color[0], s.color[1], s.color[2])
		var key := "sign_" + String(s.id)
		var ink := Color(1, 0.97, 0.9) if col.get_luminance() < 0.55 else Color(0.1, 0.1, 0.12)
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.6
		deco.set_material(key, m)
		deco.box(key, pos + n * 0.03, XinyiSouthDressing._oriented(n, w, 0.7, 0.06))
		_label(s.zh, pos + n * 0.07 + Vector3(0, 0.12, 0), n, 70)
		_label(s.en, pos + n * 0.07 + Vector3(0, -0.2, 0), n, 28)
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
func _tree(p: Vector3, scale: float, what := "tree_camphor") -> void:
	street.part(what, Transform3D(Basis(Vector3.UP, _rand(p, 91) * TAU) * Basis.from_scale(Vector3.ONE * scale), p), Color.WHITE, 0.35)
	furn.solid_box("bark", p + Vector3(0, 1.6, 0), Vector3(0.42, 3.2, 0.42))


## A repeatable pseudo-random number in [0, 1) for a place.
static func _rand(v: Vector3, salt: int) -> float:
	var h := hash(Vector4(snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01), salt))
	return float(h % 10007) / 10007.0


func _light(p: Vector3, col: Color, energy: float, rng: float) -> void:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.shadow_enabled = false
	add_child(l)
#endregion
