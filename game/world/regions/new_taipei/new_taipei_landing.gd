class_name NewTaipeiLanding
extends Node3D
## WP-063: the New Taipei landing (D-128), the far side of the river: Yonghe at the foot of the Fuhe Bridge.
## A stand-in for Act 3's New Taipei (WP-077 builds the region out from here): Yonghe Road west from the
## bridge, apartment blocks with shops either side, the riverside strip, the bridge ramp and deck, and the
## exit back to Taipei at the deck's far end. Infected on the road; navigation over it all.
## WP-077 stage 1 (D-129): Yonghe town (YongheTown) carries on west of the landing: Zhulin Road, the Fu'an
## Temple quarter, shops and a parking lot. Its collision is built under this landing's navigation region,
## so one bake covers both (NAV_BOUNDS); hoardings close the landing's open edges (z +-70.2). Stage 2 (D-130):
## the Zhonghe industrial park (ZhongheIndustrial) west of the town, built the same way. Stage 3 (D-131): the
## south (ZhongheSouth: the school, the hospital, Honglu Mountain's terraces, the tunnel) down Zhulin Road.
## WP-079 stage 2 (D-136): the road north to Tamsui at Zhulin Road's north end (exit_tamsui; a vehicle: the
## shopping list's truck); the way back arrives at ZhulinRoadNorth, by the temple lane.
## x along Yonghe Road (the bridge east, +x), z across; the ground at y 0.

const BOUNDS := Rect2(-142.0, -72.0, 254.0, 144.0)
const ROAD := Rect2(-140.0, -8.0, 180.0, 16.0)       # Yonghe Road, x -140..40
const BANK_X := 62.0                                  # the river from here east
const RAMP := Vector2(40.0, 70.0)                     # the bridge ramp (x), up to the deck
const DECK_Y := 5.0
const DECK_END := 110.0
const BRIDGE_W := 16.0
const ARRIVAL := Vector3(30.0, 1.0, 0.0)
## The navigation bake: the landing, Yonghe town, the Zhonghe industrial park and the south (WP-077), x -478..112,
## z -218..90, y -4..24 (the terraces reach 12 m).
const NAV_BOUNDS := Rect2(-478.0, -218.0, 590.0, 308.0)
const EDGE_Z := 70.2
const TAMSUI_EXIT := Vector3(-152.0, 1.5, 63.0)   # WP-079 stage 2: Zhulin Road's north end, z 57..69
## [x0, x1, depth, height, colour] per lot, north side (z 12 up) then south side (z -12 down).
const NORTH := [[-130.0, -104.0, 20.0, 18.0, Color(0.78, 0.74, 0.66)], [-100.0, -78.0, 18.0, 24.0, Color(0.62, 0.66, 0.7)],
	[-74.0, -50.0, 22.0, 15.0, Color(0.8, 0.68, 0.6)], [-46.0, -22.0, 20.0, 21.0, Color(0.7, 0.72, 0.64)],
	[-18.0, 6.0, 18.0, 14.0, Color(0.84, 0.8, 0.72)], [10.0, 34.0, 20.0, 26.0, Color(0.6, 0.62, 0.66)]]
const SOUTH := [[-130.0, -106.0, 18.0, 22.0, Color(0.66, 0.68, 0.72)], [-102.0, -80.0, 20.0, 15.0, Color(0.82, 0.76, 0.68)],
	[-76.0, -50.0, 18.0, 19.0, Color(0.72, 0.7, 0.62)], [-46.0, -20.0, 22.0, 24.0, Color(0.64, 0.66, 0.62)],
	[-16.0, 8.0, 18.0, 13.0, Color(0.8, 0.72, 0.66)], [12.0, 34.0, 20.0, 17.0, Color(0.7, 0.74, 0.76)]]
const CARS := [[Vector3(-96.0, 0, -3.0), 0.3, "car_paint_white"], [Vector3(-58.0, 0, 3.5), -0.2, "car_paint_red"],
	[Vector3(-20.0, 0, -2.0), 1.3, "car_paint_silver"], [Vector3(14.0, 0, 4.0), 0.1, "car_paint_blue"]]
## [zone id, rect, count]
const ZONES := [[&"nt_road_west", Rect2(-120.0, -7.0, 40.0, 14.0), 3], [&"nt_road_east", Rect2(-40.0, -7.0, 40.0, 14.0), 3]]
const SIGNAGE := "res://game/world/regions/new_taipei/new_taipei_signage.json"
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const ARRIVAL_HINT := "New Taipei: Yonghe, at the foot of the Fuhe Bridge. Yonghe Road runs west to Zhulin Road and the Fu'an Temple, and on to the Zhonghe industrial park; Zhulin Road runs south to Honglu Mountain. The bridge back to Taipei is behind you."

var dressing : RouteDressing   # WP-169 stage 1
var weather : Weather   # WP-093 stage 4 (D-182; story mode)
var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var street : StreetKit             # the fronts, signs, wires, trees (WP-208)
var navigation : NavigationAutoBaker
var geo : Node3D
var exit : TravelExit
var exit_tamsui : TravelExit      # WP-079 stage 2: north to Tamsui
var zones : Array[InfectedSpawnZone] = []
var labels : Array[Label3D] = []
## WP-077: Yonghe town, west of the landing; stage 2: the Zhonghe industrial park, west of the town.
var town : YongheTown
var industrial : ZhongheIndustrial
var south : ZhongheSouth
## WP-215: Yonghe High, across Zhulin Road from the temple lane.
var high : YongheHigh
## WP-215: the two old houses behind the garage in Zhonghe, and the factory yard.
var old : OldHouses
## WP-213 to WP-216: the short scenes and the side stories on this side of the river.
var small : SmallScenes


func _ready() -> void:
	name = "Landing"
	add_to_group(&"new_taipei_landing")
	var mats := ["concrete", "concrete_dark", "white_paint", "steel_brushed", "black_metal", "glass_clear", "asphalt", "paving",
		"road_marking", "car_paint_white", "car_paint_silver", "car_paint_blue", "car_paint_red", "car_glass", "foliage", "emissive_amber"]
	T101Materials.apply(shell, mats)
	T101Materials.apply(furn, mats)
	deco.collide = false
	T101Materials.apply(deco, mats)
	for t in [["grass", Color(0.32, 0.45, 0.22), 0.0], ["water", Color(0.16, 0.26, 0.28), 0.0], ["shopfront", Color(0.1, 0.12, 0.14), 0.3],
			["window", Color(0.2, 0.26, 0.32), 0.4]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.metallic = t[2]
		m.roughness = 0.2 if t[0] == "water" or t[0] == "window" else 0.85
		for k in [shell, furn, deco]:
			k.set_material(t[0], m)
	deco.set_material("grass", StreetKit.ground_material("grass", 0.45))
	deco.set_material("water", StreetKit.water_material(Color(0.055, 0.080, 0.070), Color(0.20, 0.21, 0.15), 0.3))
	StreetKit.clothe([shell, furn, deco], 3.6, 3.0, 0.0)
	for k : MeshKit in [shell, furn, deco]:
		k.set_material("hoarding", StreetKit.wall_material("tin_cream", 3.6, 3.0, 0.0))
	street = StreetKit.new(furn, 63)
	street.plates = "yh"
	street.ground = 0.0
	street.gf = 3.6
	street.st = 3.0
	street.use_storeys()
	street.lit_share = 0.3
	street.homes_lit = 0.04
	navigation = NavigationAutoBaker.new()
	navigation.partition_type = NavigationMesh.SAMPLE_PARTITION_MONOTONE   # the old houses' stairs stand flight over flight (KI-055); LAYERS never finishes here
	navigation.name = "Navigation"
	navigation.bake_bounds = AABB(Vector3(NAV_BOUNDS.position.x, -4.0, NAV_BOUNDS.position.y), Vector3(NAV_BOUNDS.size.x, 28.0, NAV_BOUNDS.size.y))
	add_child(navigation)
	geo = Node3D.new()
	geo.name = "Geometry"
	navigation.add_child(geo)
	_ground()
	_bridge()
	for i in NORTH.size():
		_block(NORTH[i], 1.0, i)
	for i in SOUTH.size():
		_block(SOUTH[i], -1.0, i)
	_street()
	for t in [["granite_path", StreetKit.pavement(Color(0.33, 0.315, 0.29), "square", 6.0)], ["rubber_tiles", StreetKit.pavement(Color(0.34, 0.13, 0.09), "square", 4.8)], ["soil", StreetKit.ground_material("grass", 1.15)],
			["sand_heap", StreetKit.ground_material("sand", 0.0)], ["garden_net", StreetKit.fence_material()], ["wood_post", SurfaceTextures.standard("Wood049", 1.0, Color(0.5, 0.42, 0.34)) if SurfaceTextures.tex("Wood049", "Color") else StreetKit.wall_material("plank")]]:
		deco.set_material(t[0], t[1])
	LandingBacks.build(self, NORTH, SOUTH)   # WP-221
	_edges()
	_signs()
	_beyond()
	shell.build_into(geo, "Shell", true, 1)
	furn.build_into(geo, "Furniture", true, 1)
	var d := Node3D.new()
	d.name = "Detail"
	add_child(d)
	deco.build_into(d, "Detail", false)
	street.build_into(self, "Street")
	_exit()
	town = YongheTown.new()
	town.nav_root = geo   # built before the bake (deferred), so one navigation mesh covers both
	add_child(town)
	industrial = ZhongheIndustrial.new()
	industrial.nav_root = geo
	add_child(industrial)
	south = ZhongheSouth.new()
	south.nav_root = geo
	add_child(south)
	high = YongheHigh.new()
	high.nav_root = geo
	add_child(high)
	old = OldHouses.new()
	old.nav_root = geo
	add_child(old)
	if GameMode.is_story():
		# WP-078: Act 3 picks up here when Act 2 is over (the Temple Watch first).
		var director := Act3Director.new()
		director.name = "Act3Director"
		add_child(director)
		small = SmallScenes.new()
		small.name = "SmallScenes"
		small.region = self
		small.region_id = &"new_taipei"
		add_child(small)
	# WP-169 stage 1 (D-245): the outbreak along Yonghe, Zhulin, Nanshan and Jian 1st Roads (after the
	# districts' collision, which it keeps clear of; before the bake).
	dressing = RouteDressing.build(geo, [
		{"rect": ROAD, "y": 0.0}, {"rect": YongheTown.YONGHE_W, "y": YongheTown.G}, {"rect": YongheTown.ZHULIN, "y": YongheTown.G},
		{"rect": ZhongheSouth.ZHULIN, "y": ZhongheSouth.G}, {"rect": ZhongheSouth.NANSHAN, "y": ZhongheSouth.G, "cars": 0.25},
		{"rect": ZhongheIndustrial.ROAD, "y": ZhongheIndustrial.G}],
		[RouteDressing.around(ARRIVAL), RouteDressing.around(ZhongheIndustrial.TRUCK_POS, 12.0), YongheTown.MARKET_LANE.grow(4.0)]
		+ _industrial_gates(), 1694)
	_zones.call_deferred()
	weather = RegionWeather.setup(self, [YongheTown.YONGHE_W, YongheTown.ZHULIN], YongheTown.G)   # WP-093 stage 4: the story clock and the weather here too
	# WP-196 (D-268): the river cannot be climbed out of (its wall is 2.5 m), and its bed and the bridge end at x 112.
	WorldEdge.setup(self, NAV_BOUNDS, "nesw", [[Rect2(BANK_X, -400.0, 400.0, 800.0), -1.2]], -12.0)
	ShaderWarmup.begin(self)      # (WP-240)
	_arrive.call_deferred()


## WP-169: the depot's and the yard's gates in the industrial road's south fence, and the garage's bays on
## its north side, stay clear of the dressing.
func _industrial_gates() -> Array[Rect2]:
	var out : Array[Rect2] = []
	var r := ZhongheIndustrial.ROAD
	for g in ZhongheIndustrial.GATES:
		out.append(Rect2(g.x - 4.0, r.position.y - 2.0, g.y - g.x + 8.0, r.size.y * 0.5 + 2.0))
	out.append(Rect2(ZhongheIndustrial.GARAGE.position.x - 3.0, r.get_center().y, ZhongheIndustrial.GARAGE.size.x + 6.0, r.size.y))
	return out


func _ground() -> void:
	# The town side up to the bank; the river bed below, the bank wall, the water.
	var w := BANK_X - BOUNDS.position.x
	shell.box("paving", Vector3(BOUNDS.position.x + w * 0.5, -0.25, 0.0), Vector3(w, 0.5, BOUNDS.size.y))
	var rw := BOUNDS.end.x - BANK_X
	shell.box("concrete_dark", Vector3(BANK_X + rw * 0.5, -2.75, 0.0), Vector3(rw, 0.5, BOUNDS.size.y))
	shell.box("concrete", Vector3(BANK_X + 0.5, -1.25, 0.0), Vector3(1.0, 2.5, BOUNDS.size.y))
	deco.box("water", Vector3(BANK_X + 1.0 + (rw - 1.0) * 0.5, -1.2, 0.0), Vector3(rw - 1.0, 0.05, BOUNDS.size.y))
	deco.box("asphalt", Vector3(ROAD.get_center().x, 0.006, 0.0), Vector3(ROAD.size.x, 0.012, ROAD.size.y))
	street.road(ROAD, 0.018)
	deco.box("grass", Vector3((RAMP.x + BANK_X) * 0.5 - 1.0, 0.006, 36.0), Vector3(BANK_X - RAMP.x - 2.0, 0.012, 56.0))
	deco.box("grass", Vector3((RAMP.x + BANK_X) * 0.5 - 1.0, 0.006, -36.0), Vector3(BANK_X - RAMP.x - 2.0, 0.012, 56.0))
	for side : float in [8.0, -64.0]:
		street.lawn(Rect2(RAMP.x, side, BANK_X - RAMP.x - 2.0, 56.0), 0.012, [], 0.50)
	# The railing along the bank, on under the bridge (3 m of headroom there; WP-196: it was open, one walked into the river).
	for z in [[-BOUNDS.size.y * 0.5, BOUNDS.size.y * 0.5]]:
		street.railing(Vector3(BANK_X - 0.3, 0.0, z[0]), Vector3(BANK_X - 0.3, 0.0, z[1]), 1.1, "rail_green")
	for k in 6:   # trees in the riverside strip
		var p := Vector3(46.0 + (k % 3) * 6.0, 0.0, 16.0 + (k / 3) * 30.0 * (1 if k % 2 == 0 else -1) - (30.0 if k % 2 else 0.0))
		furn.solid_box("bark", p + Vector3(0, 1.5, 0), Vector3(0.4, 3.0, 0.4))
		street.part("tree_camphor", Transform3D(Basis(Vector3.UP, k * 1.7) * Basis.from_scale(Vector3.ONE * (0.85 + 0.06 * k)), p), Color.WHITE, 0.3)
	for k in 14:   # a hedge and benches along the bank's path
		for side : float in [-1.0, 1.0]:
			street.part("hedge", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(BANK_X - 1.2, 0.0, side * (11.0 + k * 2.05))), Color.WHITE, 0.3)
	for z : float in [18.0, 27.0, -18.0, -27.0]:
		street.part("park_bench", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(BANK_X - 2.4, 0.0, z)), Color.WHITE, 0.4)


## The ramp from the road up to the deck over the river; railings; piers. The way back to Taipei.
func _bridge() -> void:
	var run := RAMP.y - RAMP.x
	var len := sqrt(run * run + DECK_Y * DECK_Y)
	var ang := atan2(DECK_Y, run)
	var rot := Basis(Vector3.BACK, ang)
	shell.box("asphalt", Vector3((RAMP.x + RAMP.y) * 0.5, DECK_Y * 0.5 - 0.25, 0.0), Vector3(len, 0.5, BRIDGE_W), rot)
	shell.box("asphalt", Vector3((RAMP.y + DECK_END) * 0.5, DECK_Y - 0.25, 0.0), Vector3(DECK_END - RAMP.y, 0.5, BRIDGE_W))
	# The ramp's foot is solid up to where there is headroom under it (WP-196: one could wedge oneself in there and
	# not get out): strips up to its underside, the last one its end wall.
	for k in 14:
		var x0 := RAMP.x + 2.0 + k
		var under := (x0 + 1.0 - RAMP.x) / run * DECK_Y - 0.4   # up into the slab: no light between
		if under > 0.0:
			shell.box("concrete", Vector3(x0 + 0.5, under * 0.5, 0.0), Vector3(1.0, under, BRIDGE_W - 0.1))
	for side in [-1.0, 1.0]:
		var z : float = side * (BRIDGE_W * 0.5 - 0.15)
		furn.box("concrete", Vector3((RAMP.x + RAMP.y) * 0.5, DECK_Y * 0.5 + 0.5, z), Vector3(len, 1.0, 0.3), rot)
		furn.box("concrete", Vector3((RAMP.y + DECK_END) * 0.5, DECK_Y + 0.5, z), Vector3(DECK_END - RAMP.y, 1.0, 0.3))
		for k in 6:   # lamp posts on the deck
			var p := Vector3(RAMP.y + 4.0 + k * 7.0, DECK_Y, z)
			deco.cylinder("steel_brushed", p, 0.08, 0.05, 5.6, 8)
			street.part("lamp", Transform3D(Basis(Vector3.UP, PI if side > 0.0 else 0.0), p + Vector3(0, 5.4, 0)), Color.WHITE, 0.2)
	for x in [78.0, 94.0]:
		shell.box("concrete", Vector3(x, (DECK_Y - 0.5 - 3.0) * 0.5, 0.0), Vector3(2.0, DECK_Y - 0.5 + 3.0, BRIDGE_W - 4.0))
	# Abandoned cars on the deck, one burnt.
	VehicleModels.leave(self, furn, Transform3D(Basis(Vector3.UP, 0.25 + PI * 0.5), Vector3(84.0, DECK_Y, 3.5)), "car_paint_white")
	VehicleModels.leave(self, furn, Transform3D(Basis(Vector3.UP, -0.4 + PI * 0.5), Vector3(100.0, DECK_Y, -4.0)), "hatchback", "burnt")


## What lies beyond the walls (WP-219, KI-063; from anything higher than the walls there was nothing there): Yonghe and Zhonghe go on, block after block;
## the river comes from the south and goes north, the bridge reaches the other bank, and there is Taipei, its tower over it. All of it only for the eye.
const FAR_BANK := 318.0
func _beyond() -> void:
	var own := [BOUNDS, YongheTown.AREA, ZhongheIndustrial.AREA, ZhongheSouth.AREA]
	var roads := [Rect2(-158.0, 72.0, 12.0, 400.0), Rect2(-820.0, -8.0, 350.0, 16.0)]      # Zhulin Road and Jian 1st Road go on
	CityFabric.beyond(self, Rect2(-800.0, -560.0, BANK_X + 800.0, 1010.0), own, roads, 7)
	CityFabric.beyond(self, Rect2(FAR_BANK, -560.0, 330.0, 1010.0), [], [Rect2(FAR_BANK, -11.0, 330.0, 22.0)], 90)
	for r : Rect2 in [Rect2(-158.0, BOUNDS.end.y + 16.0, 12.0, 340.0), Rect2(-800.0, -8.0, 324.0, 16.0)]:
		street.road(r, -0.04)
	var far := MeshKit.new()
	far.collide = false
	T101Materials.apply(far, ["concrete", "asphalt", "steel_brushed"])
	far.set_material("water", StreetKit.water_material(Color(0.055, 0.080, 0.070), Color(0.20, 0.21, 0.15), 0.3))
	for t in [["hill_far", Color(0.23, 0.31, 0.25)], ["hill_near", Color(0.16, 0.23, 0.15)], ["tower_glass", Color(0.24, 0.36, 0.36)], ["grass", Color(0.24, 0.33, 0.17)]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.roughness = 1.0
		far.set_material(t[0], m)
	var z0 := -560.0
	var z1 := 450.0
	for r : Rect2 in T101Rects.subtract(Rect2(BANK_X + 1.0, z0, FAR_BANK - BANK_X - 1.0, z1 - z0), [Rect2(BANK_X + 1.0, BOUNDS.position.y, BOUNDS.end.x - BANK_X - 1.0, BOUNDS.size.y)]):
		far.box("water", Vector3(r.get_center().x, -1.2, r.get_center().y), Vector3(r.size.x, 0.05, r.size.y))
	for z in [[z0, BOUNDS.position.y], [BOUNDS.end.y, z1]]:      # this bank's wall goes on
		far.box("concrete", Vector3(BANK_X + 0.5, -1.0, (z[0] + z[1]) * 0.5), Vector3(1.0, 2.0, z[1] - z[0]))
	far.box("concrete", Vector3(FAR_BANK, -0.2, (z0 + z1) * 0.5), Vector3(1.4, 2.2, z1 - z0))
	far.box("grass", Vector3(FAR_BANK - 9.1, -0.75, (z0 + z1) * 0.5), Vector3(17.8, 1.0, z1 - z0 - 0.2))      # the meadows below the dyke
	far.box("concrete", Vector3(FAR_BANK + 5.0, 2.4, (z0 + -13.0) * 0.5), Vector3(0.6, 5.0, -13.0 - z0))   # the dyke itself, open for the bridge
	far.box("concrete", Vector3(FAR_BANK + 5.0, 2.4, (z1 + 13.0) * 0.5), Vector3(0.6, 5.0, z1 - 13.0))
	# the bridge
	var to := FAR_BANK + 30.0
	far.box("asphalt", Vector3((DECK_END + to) * 0.5, DECK_Y - 0.25, 0.0), Vector3(to - DECK_END, 0.5, BRIDGE_W - 0.04))
	for side in [-1.0, 1.0]:
		far.box("concrete", Vector3((DECK_END + to) * 0.5, DECK_Y + 0.25, side * (BRIDGE_W * 0.5 - 0.15)), Vector3(to - DECK_END, 1.5, 0.3))
		for k in 6:
			far.cylinder("steel_brushed", Vector3(DECK_END + 14.0 + k * 32.0, DECK_Y, side * (BRIDGE_W * 0.5 - 0.15)), 0.09, 0.05, 6.4, 6)
	for k in 6:
		far.box("concrete", Vector3(DECK_END + 14.0 + k * 32.0, DECK_Y * 0.5 - 1.0, 0.0), Vector3(2.2, DECK_Y + 1.6, BRIDGE_W - 4.0))
	# hills: the southern ones behind Zhonghe, Yangmingshan far north beyond Taipei
	StreetKit.ridge(far, "hill_near", -1150.0, -1700.0, 1300.0, [[-500.0, 120.0, 420.0], [300.0, 90.0, 400.0], [-1200.0, 70.0, 300.0]], 9.0, 1.9)
	StreetKit.ridge(far, "hill_far", 3000.0, -2600.0, 3000.0, [[-1500.0, 420.0, 700.0], [900.0, 760.0, 800.0], [2000.0, 560.0, 600.0]], 18.0, 3.3)
	StreetKit.far_tower(far, Vector3(1900.0, 0.0, 1250.0))
	far.build_into(self, "Beyond", false)


## An apartment block on Yonghe Road: three houses under one roof, arcades on the north side, on the south balconies out over the pavement (WP-208).
func _block(b: Array, side: float, i: int) -> void:
	var boards := []
	for s : Array in [["nt_soymilk", -6.0, 1.0], ["nt_pharmacy", -60.0, -1.0], ["nt_famiway", -88.0, 1.0], ["nt_scooter", 22.0, -1.0]]:
		if s[2] == side and s[1] > b[0] and s[1] < b[1]:
			boards.append([s[1], "new_taipei:" + s[0]])
	street.house(0, b[0], b[1], side * 12.0, side * (12.0 + float(b[2])), -side, int((float(b[3]) - 3.6) / 3.0) + 1, {"kind": "gate", "fronts": 3, "over": 2.2 if side > 0.0 else 0.95, "arcade": side > 0.0,
		"style": i * 7 + (3 if side > 0.0 else 0), "boards": boards, "side0": "", "side1": "", "rear": "raw", "clutter": 0.7})


## Cars left on the road, street lamps (lit at night), scooters by the shops.
func _street() -> void:
	for c in CARS:
		var p : Vector3 = c[0]
		var r := Basis(Vector3.UP, c[1])
		VehicleModels.leave(self, furn, Transform3D(r * Basis(Vector3.UP, -PI * 0.5), p), c[2])
	var north := []
	var south := []
	for k in 8:
		north.append(Vector3(-130.0 + k * 22.0, 0.0, 8.5))
		south.append(Vector3(-119.0 + k * 22.0, 0.0, -8.7))
		street._light(Vector3(-130.0 + k * 22.0, 5.6, 6.8), Color(1.0, 0.86, 0.62), 13.0, 1.6)
		street._light(Vector3(-119.0 + k * 22.0, 5.6, -7.0), Color(1.0, 0.86, 0.62), 13.0, 1.6)
	street.side_line(north, Vector3(0, 0, -1))
	street.side_line(south, Vector3(0, 0, 1))
	furn.box("black_metal", Vector3(39.15, 1.15, -9.0), Vector3(0.1, 2.3, 0.1))   # the bridge's name plate
	var parked := []
	for k in 60:   # in rows by the kerb, noses out, clear of the poles
		var side := 1.0 if k % 2 == 0 else -1.0
		var x := -128.0 + k * 2.65 + 0.5 * sin(k * 2.3)
		if fposmod(x + (130.0 if side > 0.0 else 119.0), 22.0) < 0.9 or fposmod(x + (130.0 if side > 0.0 else 119.0), 22.0) > 21.1 or sin(k * 12.9) > 0.45:
			continue
		var p := Vector3(x, 0.0, side * (9.0 if side > 0.0 else 10.0))
		var key : String = ["black_metal", "car_paint_silver", "car_paint_white", "car_paint_red", "car_paint_blue", "black_metal"][k % 6]
		var sb := Basis(Vector3.UP, (0.0 if side > 0.0 else PI) + 0.25 * sin(k * 3.7))
		furn.solid_box(key, p + Vector3(0, 0.45, 0), Vector3(0.6, 0.9, 1.7), sb)
		parked.append([Transform3D(sb, p), key])
	VehicleModels.scooters(self, parked)


## WP-077: hoardings along the landing's open north and south edges, from Zhulin Road's jams to the river bank.
func _edges() -> void:
	var x0 := BOUNDS.position.x
	for z in [-EDGE_Z - 0.1, EDGE_Z + 0.1]:
		shell.box("hoarding", Vector3((x0 + BANK_X) * 0.5, 1.6, z), Vector3(BANK_X - x0, 3.2, 0.12))
		for k in int((BANK_X - x0) / 6.0):
			deco.box("steel_brushed", Vector3(x0 + 3.0 + k * 6.0, 1.6, z + (0.10 if z < 0.0 else -0.10)), Vector3(0.08, 3.2, 0.06))


func _exit() -> void:
	exit = TravelExit.new()
	exit.name = "ExitFuheBridge"
	exit.destination = &"taipei"
	exit.arrival_connector = &"WestXinyiRd"
	exit.route_title = "The Fuhe Bridge, back to Taipei"
	exit.sign_zh = "往 台北 信義"
	exit.sign_en = "To Taipei, Xinyi"
	exit.size = Vector3(10.0, 4.0, BRIDGE_W)
	exit.hours_on_foot = 1.5
	exit.hours_by_car = 0.5
	exit.risk = 0.3
	add_child(exit)
	exit.global_position = Vector3(DECK_END - 5.0, DECK_Y + 1.5, 0.0)
	exit.rotation.y = PI   # out is +x (local -x), the sign faces the town
	# WP-079 stage 2: north to Tamsui up Zhulin Road, by vehicle (the box across the road, short of the jam).
	exit_tamsui = TravelExit.new()
	exit_tamsui.name = "ExitTamsui"
	exit_tamsui.destination = &"tamsui"
	exit_tamsui.arrival_connector = &"TamsuiStation"
	exit_tamsui.route_title = "North to Tamsui"
	exit_tamsui.sign_zh = "往 淡水"
	exit_tamsui.sign_en = "To Tamsui"
	exit_tamsui.size = Vector3(12.0, 4.0, 12.0)
	exit_tamsui.hours_on_foot = 6.0
	exit_tamsui.hours_by_car = 1.0
	exit_tamsui.risk = 0.35
	exit_tamsui.requires_vehicle = true
	add_child(exit_tamsui)
	exit_tamsui.global_position = TAMSUI_EXIT
	exit_tamsui.rotation.y = PI * 0.5   # out is +z (local -x: Zhulin Road's north end), the sign faces back down it


func _zones() -> void:
	var pop := get_parent().get_node_or_null(^"Population")
	if pop == null:
		return
	for z in ZONES:
		var zone := InfectedSpawnZone.new()
		zone.name = String(z[0])
		zone.zone_id = z[0]
		var r : Rect2 = z[1]
		zone.size = Vector3(r.size.x, 3.0, r.size.y)
		zone.max_count = z[2]
		pop.add_child(zone)
		zone.global_position = Vector3(r.get_center().x, 1.5, r.get_center().y)
		zones.append(zone)
	if town:
		town.add_zones_to(pop)
	if industrial:
		industrial.add_zones_to(pop)
	if south:
		south.add_zones_to(pop)


func _arrive() -> void:
	if CogitoSceneManager.last_load_mode == CogitoSceneManager.CogitoSceneLoadMode.LOAD_SAVE:
		return   # a load is not an arrival (WP-197: every load said "the way back is behind you", wherever one stood)
	await get_tree().create_timer(2.0).timeout
	if is_inside_tree():
		StoryKit.hint(get_tree(), ARRIVAL_HINT)


func _signs() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SIGNAGE))
	if data == null:
		push_error("NewTaipeiLanding: cannot read %s" % SIGNAGE)
		return
	for s in data["signs"]:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var n := XinyiSouthDressing._normal(s.faces)
		var w : float = s.width
		if String(s.kind) == "shop":   # painted boards (WP-208); the shops' hang on their fronts
			if s.id == "nt_district":
				street.hang("new_taipei:nt_district", pos, n, w)
			continue
		var col := Color(s.color[0], s.color[1], s.color[2])
		var key := "sign_" + String(s.id)
		var ink := Color(1, 0.97, 0.9) if col.get_luminance() < 0.55 else Color(0.1, 0.1, 0.12)
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.6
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
