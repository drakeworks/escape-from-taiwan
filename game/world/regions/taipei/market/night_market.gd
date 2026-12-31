class_name NightMarket
extends Node3D
## WP-073 stage 1: Linjiang night market (臨江街觀光夜市), in the block west of Keelung Road and north of
## Xinyi Road (the real street's place, near where the MRT runs on west of Songshou). Where the bible's
## Act 2 finds survivors holding a market under its tarps.
## - The street: 9 m wide, 148 m from the gate arch on Keelung Road (east) to the camp (west). Shophouses
##   of three to five storeys on both sides, with qilou arcades; most shutters down, five shops open
##   (pharmacy, tea shop, clothes shop, a 7GO from the store kit (WP-124), noodle shop) with loot. A row of stall carts down the
##   middle (food, grill, balloon darts, clothes, fruit, tea), tarps and lanterns overhead.
## - A side lane south to Xinyi Road, a car park behind the south row, an apartment block east of the lane.
## - The survivors' camp at the west end, behind a barricade with one gap: the small Fude temple (the
##   wounded lie in its hall), the clinic (Maya's, WP-076), a kitchen, a store room, a generator and string
##   lights that come on at night ("they come at night, when the lights go on"). A safe zone. Its people
##   come with WP-076.
## Built at runtime (MeshKit, the Taipei 101 materials) under its own navigation region; the infected
## zones join Xinyi South's population (one budget).
## Stage 2: three ambushes (shutters burst up as the player passes and infected rush out of the shops
## behind them; saved: each fires once) and the night raid on the camp (MarketRaid: waves come up the
## street and the lane to the barricade while the lights are on; WP-076's defence mission starts it).

const G := T101SiteLayout.SIDEWALK_HEIGHT
## The market's own ground (the site leaves its surface out here: cap_holes; no generic city on it).
const AREA := Rect2(-694.0, -40.0, 148.0, 89.0)
const STREET := Rect2(-694.0, -14.5, 148.0, 9.0)
const ARCADE := 3.0
const N_BACK := -40.0
const S_BACK := 14.0
const GF := 3.6                 # ground storey (the arcade) height above the street
const ST := 3.3                 # upper storeys
const ROOM_D := 8.0             # open shops' depth behind the arcade
const LANE := Rect2(-616.0, -5.5, 6.0, 54.5)
const LOT := Rect2(-694.0, 14.0, 78.0, 35.0)
const BLOCK_E := Rect2(-608.0, 17.0, 60.0, 30.0)
const BARRICADE_X := -656.0
const CAMP_GATE := Vector2(-10.9, -9.1)            # the barricade's gap (z)
const CAMP := Rect2(-694.0, -36.0, 38.0, 41.5)      # the camp's safe zone (x -694..-656, z -36..5.5)
const TEMPLE := Rect2(-690.0, -40.0, 22.0, 25.5)
const HALL := Rect2(-686.0, -36.0, 14.0, 12.0)
const STALL_X0 := -648.0
const STALL_STEP := 4.6
const STALL_N := 21
const ARCH_X := -547.5
const SIGNAGE := "res://game/world/regions/taipei/market/market_signage.json"
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const DETAIL_RANGE := 220.0
## The pavement in front of the gate and the lane's mouth: no street trees or lamps (T101SiteBuilder.prop_clear).
const CLEAR := [Rect2(-548.0, -20.0, 10.0, 20.0), Rect2(-620.0, 46.0, 14.0, 12.0)]

## Shophouse plots, west to east: [x0, x1, storeys, facade, kind]. Kinds: closed (shutter down), temple,
## the shops with loot (pharmacy, tea, clothes, mart, noodle), the camp's rooms (store, clinic, kitchen).
const NORTH := [
	[-694.0, -690.0, 3, "xs_plaster", "closed"],
	[-690.0, -668.0, 0, "", "temple"],
	[-668.0, -656.0, 4, "xs_tile_cream", "store"],
	[-656.0, -645.0, 3, "xs_tile_red", "closed"],
	[-645.0, -633.0, 4, "xs_mosaic", "pharmacy"],
	[-633.0, -624.0, 3, "xs_plaster", "ambush"],
	[-624.0, -612.0, 5, "xs_tile_cream", "closed"],
	[-612.0, -602.0, 3, "xs_tile_red", "tea"],
	[-602.0, -590.0, 4, "xs_plaster", "closed"],
	[-590.0, -579.0, 3, "xs_mosaic", "closed"],
	[-579.0, -567.0, 5, "xs_tile_red", "clothes"],
	[-567.0, -557.0, 3, "xs_tile_cream", "ambush"],
	[-557.0, -546.0, 4, "xs_plaster", "closed"],
]
const SOUTH := [
	[-694.0, -680.0, 3, "xs_tile_cream", "clinic"],
	[-680.0, -668.0, 4, "xs_plaster", "closed"],
	[-668.0, -656.0, 3, "xs_tile_red", "kitchen"],
	[-656.0, -644.0, 4, "xs_mosaic", "closed"],
	[-644.0, -632.0, 3, "xs_tile_cream", "kitstore"],   # WP-124: a 7GO from the store kit (was a bare mini-mart room)
	[-632.0, -616.0, 5, "xs_tile_red", "closed"],
	[-610.0, -598.0, 4, "xs_plaster", "closed"],
	[-598.0, -586.0, 3, "xs_mosaic", "ambush"],
	[-586.0, -574.0, 4, "xs_tile_cream", "noodle"],
	[-574.0, -562.0, 3, "xs_tile_red", "closed"],
	[-562.0, -546.0, 5, "xs_plaster", "closed"],
]

## Ambushes (stage 2): [id, plot x0, plot x1, north row, infected, variant]. Shutters down over a shop that
## is full of infected; walking past (TRIGGER m either side of the shop front) bursts them open.
const AMBUSHES := [
	[&"market_ambush_west", -633.0, -624.0, true, 3, ""],
	[&"market_ambush_stinky", -598.0, -586.0, false, 2, "runner"],
	[&"market_ambush_massage", -567.0, -557.0, true, 3, ""],
]
const TRIGGER := 2.5

## Loot: [id, prefab, position, facing, loot table, label].
const CONTAINERS := [
	["market/pharmacy_shelf_0", "shelf", Vector3(-644.3, G, -21.5), Vector3(1, 0, 0), "pharmacy_shelf", "Pharmacy shelf"],
	["market/pharmacy_shelf_1", "shelf", Vector3(-633.7, G, -21.5), Vector3(-1, 0, 0), "pharmacy_shelf", "Pharmacy shelf"],
	["market/pharmacy_cabinet", "cabinet", Vector3(-639.0, G, -25.1), Vector3(0, 0, 1), "medicine_cabinet", "Medicine cabinet"],
	["market/tea_fridge", "fridge", Vector3(-611.0, G, -24.9), Vector3(0, 0, 1), "store_drinks", "Tea shop fridge"],
	["market/tea_drawers", "drawer_unit", Vector3(-604.0, G, -25.0), Vector3(0, 0, 1), "kitchen", "Counter drawers"],
	["market/clothes_drawers", "drawer_unit", Vector3(-578.4, G, -21.5), Vector3(1, 0, 0), "apartment_bedroom", "Shop drawers"],
	["market/clothes_shelf", "shelf", Vector3(-567.6, G, -21.5), Vector3(-1, 0, 0), "store_snacks_household", "Shop shelf"],
	["market/noodle_fridge", "fridge", Vector3(-585.0, G, 5.0), Vector3(0, 0, -1), "store_fresh", "Kitchen fridge"],
	["market/noodle_cabinet", "cabinet", Vector3(-575.2, G, 5.1), Vector3(0, 0, -1), "kitchen", "Kitchen cabinet"],
	["market/stall_0", "drawer_unit", Vector3(-631.9, G, -10.0), Vector3(0, 0, 1), "snacks", "Stall drawers"],
	["market/stall_1", "drawer_unit", Vector3(-608.9, G, -10.0), Vector3(0, 0, -1), "store_fresh", "Stall drawers"],
	["market/stall_2", "drawer_unit", Vector3(-585.9, G, -10.0), Vector3(0, 0, 1), "snacks", "Stall drawers"],
	["market/stall_3", "drawer_unit", Vector3(-562.9, G, -10.0), Vector3(0, 0, -1), "kitchen", "Stall drawers"],
	["market/ambush_west", "cabinet", Vector3(-628.5, G, -25.1), Vector3(0, 0, 1), "store_back_room", "Back-room cabinet"],
	["market/ambush_stinky", "drawer_unit", Vector3(-592.0, G, 5.1), Vector3(0, 0, -1), "kitchen", "Kitchen drawers"],
	["market/ambush_massage", "locker", Vector3(-566.3, G, -24.9), Vector3(0, 0, 1), "office_desk", "Staff locker"],
	["market/car_0", "car_boot", Vector3(-660.0, G, 27.6), Vector3(0, 0, 1), "car_boot", "Car boot"],
	["market/car_1", "car_boot", Vector3(-641.0, G, 39.6), Vector3(0, 0, -1), "car_boot", "Car boot"],
]

## Infected zones: [id, rect, count, respawn, variant].
const SPAWN_ZONES := [
	[&"market_street_west", Rect2(-652.0, -14.0, 46.0, 8.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"market_street_east", Rect2(-600.0, -14.0, 46.0, 8.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"market_lane", Rect2(-615.0, 6.0, 4.0, 38.0), 2, InfectedSpawnZone.Respawn.NEVER, "runner"],
	[&"market_lot", Rect2(-690.0, 18.0, 68.0, 27.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"market_lot_brute", Rect2(-662.0, 30.0, 8.0, 8.0), 1, InfectedSpawnZone.Respawn.NEVER, "brute"],
	[&"market_pharmacy", Rect2(-643.0, -24.5, 8.0, 5.0), 1, InfectedSpawnZone.Respawn.NEVER, ""],
]

## WP-124 stage 1: the 7GO on the south row (the night-market store variant), built from the store kit.
const STORE_LAYOUT := "res://game/world/stores/layouts/7go_night_market.tres"
var store : StoreInstance
var store_front := Vector3.ZERO
var navigation : NavigationAutoBaker
var detail : Node3D
var shell := MeshKit.new()
var furn := MeshKit.new()
var _boots := {}   # a searched car's container: id -> where its boot is (VehicleModels.spot)
var deco := MeshKit.new()
var street : StreetKit             # fronts, signs, carts, tarps, wires (WP-208)
var boards := 0                    # named signs hung by it
var _signage : Dictionary = {}
var containers : Array[LootContainer] = []
var zones : Array[InfectedSpawnZone] = []
var labels : Array[Label3D] = []
var camp_lights : Array[OmniLight3D] = []
var safe_zone : SafeZone
var stalls : Array[Vector3] = []          # (x, kind, rotation) of the carts
## Ambush state: id -> {shutter: StaticBody3D, room: Rect2 (x, z), fired: bool, spawned: Array}.
var ambushes := {}
var raid : MarketRaid
## Camp lights forced by the raid (0..1), or -1 to follow the time of day.
var lights_forced := -1.0
var _poll := 0.0
var _bulbs : StandardMaterial3D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	name = "NightMarket"
	add_to_group(&"night_market")
	_rng.seed = 73
	var solid := ["concrete", "concrete_dark", "terrazzo", "white_paint", "steel_brushed", "black_metal", "glass_clear",
		"wood_light", "wood_dark", "xs_tile_red", "xs_tile_cream", "xs_mosaic", "xs_plaster", "corrugated_red",
		"corrugated_blue", "corrugated_grey", "paving", "fabric_red", "cloth_mid", "car_paint_red", "car_paint_white",
		"car_paint_blue", "car_paint_silver", "car_paint_yellow", "yellow_paint", "rubber", "stone_beige", "granite_dark",
		"neighbour_tile_red", "ornament_bronze", "ornament_gold", "fabric_dark"]
	shell.hides = true
	T101Materials.apply(shell, solid)
	T101Materials.apply(furn, solid)
	deco.collide = false
	T101Materials.apply(deco, solid + ["arcade_tiles", "asphalt", "road_marking", "neighbour_glass_silver", "frame_metal",
		"leather_tan", "car_glass"])
	for t in [["tarp_blue", Color(0.12, 0.33, 0.68)], ["tarp_white", Color(0.86, 0.86, 0.82)], ["tarp_orange", Color(0.88, 0.45, 0.12)],
			["tarp_green", Color(0.2, 0.5, 0.3)], ["lantern", Color(0.8, 0.1, 0.07)]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.roughness = 0.85
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		deco.set_material(t[0], m)
	_bulbs = StandardMaterial3D.new()   # the camp's string lights: off by day, on at night
	_bulbs.albedo_color = Color(0.95, 0.9, 0.75)
	_bulbs.emission_enabled = true
	_bulbs.emission = Color(1.0, 0.78, 0.45)
	_bulbs.emission_energy_multiplier = 0.0
	deco.set_material("bulb", _bulbs)
	navigation = NavigationAutoBaker.new()
	navigation.name = "Navigation"
	navigation.bake_bounds = AABB(Vector3(AREA.position.x - 2.0, G - 1.0, AREA.position.y - 2.0), Vector3(AREA.size.x + 4.0, 8.0, AREA.size.y + 4.0))
	add_child(navigation)
	var geo := Node3D.new()
	geo.name = "Geometry"
	navigation.add_child(geo)
	detail = Node3D.new()   # no collision, not baked; drawn only within DETAIL_RANGE
	detail.name = "Detail"
	add_child(detail)
	street = StreetKit.new(furn, 731)
	street.plates = "lj"
	street.ground = G
	street.gf = GF
	street.st = ST
	street.lit_share = 0.5
	street.lanterns_lit = 0.4
	street.use_storeys()
	for k : Array in [["xs_tile_red", "oxblood"], ["xs_tile_cream", "cream_long"], ["xs_mosaic", "grey_square"], ["xs_plaster", "plaster"]]:
		for kit in [shell, furn, deco]:
			kit.set_material(k[0], StreetKit.wall_material(k[1], GF, ST, G))
	shell.set_material("paving", StreetKit.pavement(Color(0.25, 0.25, 0.245), "brick", 1.9))
	deco.set_material("arcade_tiles", StreetKit.pavement())
	var tin := StandardMaterial3D.new()   # shutters rolled up over the open shops
	tin.albedo_color = Color(0.50, 0.50, 0.47)
	tin.roughness = 0.7
	deco.set_material("corrugated_grey", tin)
	var read = JSON.parse_string(FileAccess.get_file_as_string(SIGNAGE))
	_signage = read if read is Dictionary else {}
	_ground()
	_row(NORTH, true)
	_row(SOUTH, false)
	_temple()
	_camp()
	_stalls()
	_tarps_and_lanterns()
	_arch()
	_lane_and_lot()
	_block_e()
	_signs()
	_corners()
	shell.build_into(geo, "Shell", true, 1)
	furn.build_into(geo, "Furniture", true, 1)
	deco.build_into(detail, "Detail", false)
	VisibilityLimiter.attach(detail, DETAIL_RANGE)
	street.build_into(self, "Street")
	for c in CONTAINERS:
		var at_ := VehicleModels.spot(c, _boots)
		var lc := InteriorKit.container(geo, at_[0], at_[1], at_[2], c[0], load("res://game/items/loot_tables/%s.tres" % c[4]), c[5])
		containers.append(lc)
	# The 7GO (WP-124): under the navigation region so its floor and fixtures are baked; facing the street (-z).
	store = StoreBuilder.build(load(STORE_LAYOUT), null, T101World.outbreak_for(self))
	store.name = "SevenGoLinjiang"
	store.transform = Transform3D(Basis(Vector3.UP, PI), store_front)
	navigation.add_child(store)
	store.set_meta(&"district", "night_market")
	StoreOutpost.attach(store)
	_lights()
	_markers()
	_ambush_shutters()
	raid = MarketRaid.new()
	raid.name = "Raid"
	raid.market = self
	add_child(raid)
	safe_zone = SafeZone.new()
	safe_zone.name = "CampSafeZone"
	safe_zone.zone_name = "Night market camp"
	safe_zone.setup(AABB(Vector3(CAMP.position.x, G - 0.2, CAMP.position.y), Vector3(CAMP.size.x, 4.6, CAMP.size.y)))
	add_child(safe_zone)
	_on_night.call_deferred(-1.0)


## Adds the market's spawn zones to a population manager (Xinyi South's: one budget for the region's streets).
func add_zones_to(pop: PopulationManager) -> void:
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
		zone.global_position = Vector3(r.get_center().x, G + 1.5, r.get_center().y)
		zones.append(zone)


#region Ground and the shophouse rows
func _ground() -> void:
	var a := AREA
	shell.box("paving", Vector3(a.get_center().x, G - 0.15, a.get_center().y), Vector3(a.size.x, 0.3, a.size.y))
	# Arcade tiles, the lot's asphalt and its bays (overlays, 1.2 cm up).
	for z in [STREET.position.y - ARCADE * 0.5, STREET.end.y + ARCADE * 0.5]:
		deco.box("arcade_tiles", Vector3(a.get_center().x, G + 0.006, z), Vector3(a.size.x, 0.012, ARCADE))
	deco.box("asphalt", Vector3(LOT.get_center().x, G + 0.006, LOT.get_center().y), Vector3(LOT.size.x - 0.2, 0.012, LOT.size.y - 0.2))
	var x := LOT.position.x + 3.0
	while x < LOT.end.x - 3.0:
		for z in [LOT.position.y + 9.0, LOT.end.y - 9.0]:
			deco.box("road_marking", Vector3(x, G + 0.016, z), Vector3(0.12, 0.008, 5.0))
		x += 2.6


func _row(plots: Array, north: bool) -> void:
	var face : float = STREET.position.y if north else STREET.end.y          # the upper storeys' street face
	var front : float = face - ARCADE if north else face + ARCADE            # the shop fronts, behind the arcade
	var back : float = N_BACK if north else S_BACK
	var out := 1.0 if north else -1.0                                        # from the buildings to the street (z)
	var i := 0
	for pv in plots:
		var p : Array = pv
		var x0 : float = p[0]
		var x1 : float = p[1]
		var n : int = p[2]
		var mat : String = p[3]
		var kind : String = p[4]
		var cx := (x0 + x1) * 0.5
		var w := x1 - x0
		if kind == "temple":
			i += 1
			continue
		var top := GF + ST * (n - 1)
		var depth := absf(face - back)
		var zc := (face + back) * 0.5
		# WP-208: the front over its arcade; behind it the block, solid.
		shell.solid_box("concrete", Vector3(cx, (GF + top) * 0.5, zc), Vector3(w, top - GF, depth))
		shell.solid_box("concrete", Vector3(cx, top + 0.45, zc), Vector3(w, 0.9, depth))
		var cut := Vector2(1.05 if is_equal_approx(x0, AREA.position.x) else 0.0, 1.05 if is_equal_approx(x1, AREA.end.x) else 0.0)   # room for a corner house's other front (_corners)
		street.block_behind(Rect2(x0 + cut.x, minf(face - out * 1.05, back), w - cut.x - cut.y, absf(face - out * 1.05 - back)), GF, top)
		deco.box("xs_plaster", Vector3(cx, GF - 0.11, (face + front) * 0.5), Vector3(w, 0.012, ARCADE))   # arcade ceiling
		var at := StreetKit.along_x(x0, x1, face, out)
		var style := int(street.rng.randi() % 97)
		var old := street.rng.randf_range(0.35, 0.8)
		var named := ""   # the board of a shop the story names, over the arcade
		for sg : Dictionary in _signage.get("signs", []):
			if sg.kind == "shop" and absf(sg.pos[2] - face) < 0.6 and sg.pos[0] > x0 and sg.pos[0] < x1:
				named = "market:" + String(sg.id)
		street.choose_board(w, "closed", named)
		street.front(at, w, n, style, 0.0, true)
		street.dress(at, w, n, 0.0, true, "closed", named, old)
		if named != "":
			boards += 1
		street.clutter(StreetKit.along_x(x0, x1, front, out), w, [] if kind == "closed" else [Vector2(0.0, w)], 0.8)
		if kind == "closed":
			shell.solid_box("xs_plaster", Vector3(cx, (G + GF) * 0.5, (front + back) * 0.5), Vector3(w, GF - G, absf(front - back)))
			street.block_behind(Rect2(x0 + minf(cut.x, 0.3), minf(front - out * 0.3, back), w - minf(cut.x, 0.3) - minf(cut.y, 0.3), absf(front - out * 0.3 - back)), G, GF)
			street.ground_floor(StreetKit.along_x(x0, x1, front, out), w, style, "closed", old)
		elif kind == "kitstore":
			_kit_store_plot(x0, x1, front, back, out)
		else:
			_room(x0, x1, front, back, out, kind)
		i += 1


## WP-124 stage 1 (D-207): the plot of the 7GO from the store kit. The store (STORE_LAYOUT, the night-market
## variant) stands centred on the plot with its front on the arcade; the rest of the plot's ground storey is
## solid: either side of it, behind its back room, and the slab between its roof and the arcade ceiling.
func _kit_store_plot(x0: float, x1: float, front: float, back: float, out: float) -> void:
	var l := load(STORE_LAYOUT) as StoreLayout
	var cx := (x0 + x1) * 0.5
	var hw := l.width * 0.5
	var sb := front - out * l.depth    # the store's back wall line
	var h := GF - G
	var y := (G + GF) * 0.5
	for side in [[x0, cx - hw], [cx + hw, x1]]:
		shell.box("xs_plaster", Vector3((side[0] + side[1]) * 0.5, y, (front + back) * 0.5), Vector3(side[1] - side[0], h, absf(back - front)))
	shell.box("xs_plaster", Vector3(cx, y, (sb + back) * 0.5), Vector3(l.width, h, absf(back - sb)))
	var roof := G + l.ceiling_height
	shell.box("xs_plaster", Vector3(cx, (roof + GF) * 0.5 + 0.05, (front + sb) * 0.5), Vector3(l.width, GF - roof - 0.1, l.depth))
	store_front = Vector3(cx, G + 0.01, front)   # 1 cm over the arcade's paving, so the floors do not fight (0195 full QA)


## The shutter over an ambush shop: its own body, outside the navigation region (the navmesh runs on
## into the shop: the infected come out when it goes up).
func _ambush_shutters() -> void:
	for a in AMBUSHES:
		var north : bool = a[3]
		var x0 : float = a[1]
		var x1 : float = a[2]
		var face : float = STREET.position.y if north else STREET.end.y
		var front : float = face - ARCADE if north else face + ARCADE
		var out := 1.0 if north else -1.0
		var b := StaticBody3D.new()
		b.name = "Shutter_" + String(a[0])
		var size := Vector3(x1 - x0 - 0.4, GF - 0.5 - G, 0.06)
		b.position = Vector3((x0 + x1) * 0.5, G + size.y * 0.5, front + out * 0.04)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		b.add_child(cs)
		var span := (size.x - 0.2) / maxf(roundf(size.x / 3.3), 1.0)   # shutters side by side, as on every closed shop
		var sx := -size.x * 0.5 + 0.1 + span * 0.5
		while sx < size.x * 0.5:
			var mi := StreetKit.single("shutter", Color(0.62, 0.62, 0.58), 0.6)
			mi.transform = Transform3D(Basis(Vector3.UP, 0.0 if out > 0.0 else PI) * Basis.from_scale(Vector3(span / 3.0, size.y / 2.75, 1)), Vector3(sx, -size.y * 0.5, 0))
			b.add_child(mi)
			sx += span
		add_child(b)
		var rb := front - out * ROOM_D
		ambushes[a[0]] = {"shutter": b, "closed_y": b.position.y, "count": a[4], "variant": a[5],
			"room": Rect2(x0 + 1.0, minf(front, rb) + 1.0, x1 - x0 - 2.0, ROOM_D - 2.0),
			"trigger": Rect2(x0 - TRIGGER, STREET.position.y - ARCADE, x1 - x0 + 2.0 * TRIGGER, STREET.size.y + 2.0 * ARCADE),
			"fired": false, "spawned": []}


## An open shop behind the arcade: a room ROOM_D deep, the shutter rolled up, fitted by [param kind].
func _room(x0: float, x1: float, front: float, back: float, out: float, kind: String) -> void:
	var cx := (x0 + x1) * 0.5
	var w := x1 - x0
	var rb := front - out * ROOM_D
	var h := GF - G
	var y := (G + GF) * 0.5
	shell.box("xs_plaster", Vector3(cx, y, (rb + back) * 0.5), Vector3(w, h, absf(back - rb)))
	for sx in [x0 + 0.1, x1 - 0.1]:
		shell.box("xs_plaster", Vector3(sx, y, (rb + front) * 0.5), Vector3(0.2, h, ROOM_D))
	shell.box("xs_plaster", Vector3(cx, GF - 0.25, front - out * 0.1), Vector3(w - 0.4, 0.5, 0.2))
	if kind != "ambush":
		deco.box("corrugated_grey", Vector3(cx, GF - 0.35, front + out * 0.2), Vector3(w - 0.6, 0.45, 0.3))   # rolled-up shutter
	deco.box("terrazzo", Vector3(cx, G + 0.006, (rb + front) * 0.5), Vector3(w - 0.4, 0.012, ROOM_D))
	var near_back := rb + out * 0.8
	var at := StreetKit.along_x(x0, x1, front, out)
	var keep := []   # where the loot stands
	for c : Array in CONTAINERS:
		var q : Vector3 = at.affine_inverse() * (c[2] as Vector3)
		if q.x > 0.0 and q.x < w and q.z < 0.5 and q.z > -ROOM_D - 0.5:
			keep.append(q)
	if kind == "ambush":   # a shop the dead were shut into: a table on its side, boxes thrown about
		street.fit_shop(at, w, ROOM_D, "empty", keep, -0.6)
		furn.solid_box("wood_light", Vector3(cx - 1.5, G + 0.45, near_back + out * 1.0), Vector3(1.6, 0.9, 0.2), Basis(Vector3.UP, 0.3))
		street.part("table_set", Transform3D(Basis(Vector3.UP, 0.3) * Basis(Vector3.RIGHT, 1.45), Vector3(cx - 1.5, G + 0.36, near_back + out * 1.2)), Color.WHITE, 0.7)
		_shut_in(x0, x1, rb, front, out)
	else:
		if kind == "clinic":   # the clinic's treatment table stands where Maya works
			furn.solid_box("steel_brushed", Vector3(cx + 3.0, G + 0.45, front - out * 2.3), Vector3(1.9, 0.9, 0.8))
			street.part("treat_table", Transform3D(Basis(Vector3.UP, 0.0 if out > 0.0 else PI), Vector3(cx + 3.0, G + 0.01, front - out * 2.3)), Color.WHITE, -0.4)
			deco.box("car_paint_red", Vector3(x1 - 0.25, G + 1.6, (rb + front) * 0.5), Vector3(0.06, 0.5, 0.5))
			keep.append(at.affine_inverse() * Vector3(cx + 3.0, 0, front - out * 2.3))
		street.fit_shop(at, w, ROOM_D, kind, keep)
#endregion


#region The temple and the camp
## Fude temple (福德宮): a courtyard open to the street, a hall with an altar under a curved tile roof.
func _temple() -> void:
	var t := TEMPLE
	var hall := HALL
	shell.box("xs_tile_red", Vector3(t.get_center().x, (G + 6.5) * 0.5, (t.position.y + hall.position.y) * 0.5), Vector3(t.size.x, 6.5 - G, hall.position.y - t.position.y))
	for wx in [[t.position.x, hall.position.x], [hall.end.x, t.end.x]]:   # side wings
		shell.box("xs_tile_red", Vector3((wx[0] + wx[1]) * 0.5, (G + 4.4) * 0.5, hall.get_center().y), Vector3(wx[1] - wx[0], 4.4 - G, hall.size.y))
		furn.box("neighbour_tile_red", Vector3((wx[0] + wx[1]) * 0.5, 4.55, hall.get_center().y), Vector3(wx[1] - wx[0], 0.3, hall.size.y))
	deco.box("stone_beige", Vector3(hall.get_center().x, G + 0.006, hall.get_center().y), Vector3(hall.size.x, 0.012, hall.size.y))
	var cy := STREET.position.y - ARCADE   # the courtyard ends where the arcade tiles start
	deco.box("granite_dark", Vector3(t.get_center().x, G + 0.006, (hall.end.y + cy) * 0.5), Vector3(t.size.x, 0.012, cy - hall.end.y))
	street.temple(hall, 1.0, G, 4.6, [Vector2(t.position.x, hall.position.x), Vector2(hall.end.x, t.end.x)])
	var ridge := hall.get_center().y
	var eave_y := 4.6
	var ridge_y := 6.6
	# The gable ends over the side wings, up to the roof's underside (KI-065: they were open to the sky).
	var front := ridge_y - (ridge_y - eave_y) * (hall.end.y - ridge) / (hall.end.y + 1.2 - ridge)
	var back := ridge_y - (ridge_y - eave_y) * (ridge - hall.position.y) / (ridge - hall.position.y + 0.2)
	for gx in [hall.position.x, hall.end.x]:
		for nx in [-1.0, 1.0]:
			shell.face("xs_tile_red", [Vector3(gx, 4.69, hall.position.y), Vector3(gx, 4.69, hall.end.y), Vector3(gx, front, hall.end.y),
				Vector3(gx, ridge_y, ridge), Vector3(gx, back, hall.position.y)], Vector3(nx, 0, 0))
	# The altar, the god's small figure, lanterns, the incense burner in the courtyard; mats for the wounded.
	furn.solid_box("wood_dark", Vector3(hall.get_center().x, G + 0.5, hall.position.y + 0.8), Vector3(3.2, 1.0, 1.0))
	street.part("altar", Transform3D(Basis.from_scale(Vector3(1.4, 1.15, 1.2)), Vector3(hall.get_center().x, G, hall.position.y + 0.7)), Color.WHITE, -0.15)
	furn.solid_box("ornament_bronze", Vector3(hall.get_center().x, G + 0.5, hall.end.y + 4.5), Vector3(1.2, 1.0, 1.2))
	street.part("censer", Transform3D(Basis.IDENTITY, Vector3(hall.get_center().x, G, hall.end.y + 4.5)), Color.WHITE, 0.2)
	furn.solid_box("ornament_bronze", Vector3(t.position.x + 1.6, G + 1.4, hall.end.y + 2.0), Vector3(1.4, 2.8, 1.4))
	street.part("furnace", Transform3D(Basis(Vector3.UP, 0.4), Vector3(t.position.x + 1.6, G, hall.end.y + 2.0)), Color.WHITE, 0.3)
	# The offerings before the altar, a smaller shrine to each side, cushions, the donors' names, lanterns under the roof; what the camp keeps here.
	var mx := hall.get_center().x
	street.part("offering_table", Transform3D(Basis.from_scale(Vector3(1.25, 1.0, 1.0)), Vector3(mx, G + 0.012, hall.position.y + 2.7)), Color.WHITE, -0.15)
	furn.solid_box("wood_dark", Vector3(mx, G + 0.45, hall.position.y + 2.7), Vector3(2.5, 0.9, 0.8))
	for sx : float in [-1.0, 1.0]:
		street.part("altar", Transform3D(Basis.IDENTITY, Vector3(mx + sx * 4.4, G + 0.012, hall.position.y + 0.55)), Color.WHITE, -0.2)
		furn.solid_box("wood_dark", Vector3(mx + sx * 4.4, G + 0.5, hall.position.y + 0.55), Vector3(2.2, 1.0, 0.75))
		for z : float in [-32.4, -28.4]:
			street.part("donor_wall", Transform3D(Basis(Vector3.UP, -PI * 0.5 * sx), Vector3(mx + sx * (hall.size.x * 0.5 - 0.02), G + 1.0, z)), Color.WHITE, -0.2)
		for z : float in [-33.0, -29.0]:
			street.part("lantern", Transform3D(Basis.from_scale(Vector3.ONE * 1.5), Vector3(mx + sx * 3.4, 4.5, z)), Color.WHITE, 2.2)   # glows; no light of its own, and no die thrown
	for k in 3:
		street.walls.box(street._m("paint_temple"), Vector3(mx - 1.0 + k, G + 0.10, hall.position.y + 4.0), Vector3(0.60, 0.17, 0.44))
	street.part("boxes_home", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(hall.end.x - 0.6, G + 0.012, -30.6)), Color.WHITE, -0.3)
	furn.solid_box("wood_dark", Vector3(hall.end.x - 0.6, G + 0.3, -30.6), Vector3(0.8, 0.6, 2.0))
	street.part("water_jugs", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(hall.position.x + 0.5, G + 0.012, -30.6)), Color.WHITE, -0.3)
	furn.solid_box("wood_dark", Vector3(hall.position.x + 0.5, G + 0.25, -30.6), Vector3(0.5, 0.5, 1.1))
	for k in 2:
		street.part("lantern_camp", Transform3D(Basis.IDENTITY, Vector3(hall.position.x + 4.7 + k * 3.5, G + 0.012, hall.get_center().y + 1.0)), Color.WHITE, -0.2)
	for k in 3:
		street.part("bed_floor", Transform3D(Basis(Vector3.UP, 0.1 * (k - 1)) * Basis.from_scale(Vector3(0.62, 0.8, 1.0)), Vector3(hall.position.x + 3.0 + k * 3.5, G + 0.012, hall.get_center().y + 1.5)), [Color(0.30, 0.36, 0.42), Color(0.44, 0.30, 0.24), Color(0.36, 0.38, 0.28)][k], -0.5)


## The barricade (one gap), the generator, string lights, tarps, tables and stores.
func _camp() -> void:
	var z0 := STREET.position.y - ARCADE
	var z1 := STREET.end.y + ARCADE
	var bx := BARRICADE_X
	for seg in [Vector2(z0, CAMP_GATE.x), Vector2(CAMP_GATE.y, z1)]:
		var a : float = seg.x
		var b : float = seg.y
		var zc := (a + b) * 0.5
		furn.box("corrugated_red" if a < -10.0 else "corrugated_blue", Vector3(bx, G + 1.15, zc), Vector3(0.12, 2.3, b - a))
		var zz := a + 0.6
		while zz < b - 0.5:   # crates and tyres in front, on the street side
			if absf(zz - zc) > 0.5 or b - a < 3.0:
				var turn := Basis(Vector3.UP, _rng.randf_range(-0.2, 0.2))
				furn.solid_box("wood_dark", Vector3(bx + 0.65, G + 0.5, zz), Vector3(1.0, 1.0, 1.0), turn)
				street.part(["crates", "drum", "sandbags"][int(absf(zz) / 1.6) % 3], Transform3D(Basis(Vector3.UP, PI * 0.5) * turn, Vector3(bx + 0.65, G + 0.01, zz)), Color.WHITE if int(absf(zz) / 1.6) % 3 != 1 else Color(0.12, 0.26, 0.46), 0.5)
			zz += 1.6
	for gz in [CAMP_GATE.x - 0.1, CAMP_GATE.y + 0.1]:   # gate posts
		furn.box("black_metal", Vector3(bx, G + 1.3, gz), Vector3(0.2, 2.6, 0.2))
	# The generator and its fuel, cables to the lights.
	var gp := Vector3(-662.0, G, -6.4)
	furn.solid_box("yellow_paint", gp + Vector3(0, 0.5, 0), Vector3(1.4, 1.0, 0.9))
	street.part("up_generator", Transform3D(Basis.from_scale(Vector3(1.6, 1.6, 1.25)), gp), Color.WHITE, 0.4)
	street.part("jerrycans", Transform3D(Basis(Vector3.UP, 0.2), gp + Vector3(-1.45, 0, 0.3)), Color.WHITE, 0.4)
	# String lights: wires zigzag across the street; the bulbs glow at night.
	var x := CAMP.position.x + 2.0
	var flip := false
	while x < bx - 2.0:
		var a := Vector3(x, 4.2, STREET.position.y + 0.1)
		var b := Vector3(x + 3.0, 4.2, STREET.end.y - 0.1)
		if flip:
			a.x += 3.0
			b.x -= 3.0
		street.cable(a, b, 0.25, 0.008)
		for k in 11:
			var p := a.lerp(b, (k + 0.5) / 11.0)
			deco.sphere("bulb", p + Vector3(0, -0.10 - 0.25 * sin(PI * (k + 0.5) / 11.0), 0), 0.045, 4, 7)
		x += 3.0
		flip = !flip
	# Tarps over the camp street.
	for k in 4:
		var tx := CAMP.position.x + 1.5 + k * 9.0
		_tarp(tx, minf(tx + 8.0, bx - 0.5), ["tarp_blue", "tarp_white", "tarp_blue", "tarp_green"][k], 5.3, 4.8)
	# Tables, stools, water barrels.
	for tv in [Vector2(-688.0, -13.0), Vector2(-677.0, -13.0), Vector2(-666.0, -12.8)]:
		var t : Vector2 = tv
		furn.solid_box("wood_light", Vector3(t.x, G + 0.38, t.y), Vector3(1.0, 0.76, 0.62))
		street.part("table_set", Transform3D(Basis(Vector3.UP, 0.1 * t.x), Vector3(t.x, G + 0.01, t.y)), Color.WHITE, 0.3)
	for k in 4:
		furn.solid_box("car_paint_blue", Vector3(-690.5 + k * 0.75, G + 0.45, -6.4), Vector3(0.6, 0.9, 0.6))
		street.part("water_barrel", Transform3D(Basis(Vector3.UP, k * 1.3), Vector3(-690.5 + k * 0.75, G + 0.01, -6.4)), Color.WHITE, 0.4)
	deco.tube("cloth_mid", Vector3(-693.5, 2.7, -6.0), Vector3(-682.0, 2.7, -6.0), 0.01, 4)   # a washing line, over head height
	for k in 5:
		street.part("wash_line", Transform3D(Basis(Vector3.UP, PI * (k % 2)), Vector3(-692.2 + k * 2.25, 2.7, -6.0)), [Color(0.42, 0.13, 0.10), Color(0.22, 0.30, 0.36), Color(0.50, 0.44, 0.30)][k % 3], 0.4)
#endregion


#region Stalls, tarps, lanterns, the arch
## The row of stall carts down the middle: food carts, grills, balloon darts, clothes rails, fruit, tea.
func _stalls() -> void:
	var cz := STREET.get_center().y
	for i in STALL_N:
		if i % 5 == 2:
			continue   # gaps to cross the street
		var x := STALL_X0 + STALL_STEP * i
		var kind := i % 6
		var rot := _rng.randf_range(-0.12, 0.12)
		if i == 9:   # knocked over
			furn.solid_box("steel_brushed", Vector3(x, G + 0.65, cz + 0.4), Vector3(2.2, 1.3, 1.1), Basis(Vector3.UP, 0.3))
			street.part("cart_fry", Transform3D(Basis(Vector3.UP, 0.3) * Basis(Vector3.RIGHT, PI * 0.5 - 0.02), Vector3(x, G + 0.60, cz - 0.55)), Color(0.72, 0.16, 0.12), 0.7)
			stalls.append(Vector3(x, -1, 0.3))
			continue
		stalls.append(Vector3(x, kind, rot))
		var back_to_back := i % 2 == 1
		var b := Basis(Vector3.UP, rot + (PI if back_to_back else 0.0))
		var c := Vector3(x, G, cz)
		var what : String = [["cart_fry", "cart_steam"][(i / 6) % 2], "cart_grill", "cart_darts", "cart_clothes", "cart_fruit", "cart_drink"][kind]
		var cloth : Color = [Color(0.72, 0.16, 0.12), Color(0.16, 0.36, 0.62), Color(0.20, 0.46, 0.30), Color(0.80, 0.50, 0.14), Color(0.62, 0.14, 0.20)][i % 5]
		furn.solid_box("steel_brushed", c + Vector3(0, 0.45, 0), Vector3(2.2, 0.9, 1.25), b)
		street.part(what, Transform3D(b, c + Vector3(0, 0.012, 0)), cloth, 0.45)
		if kind in [0, 1, 5]:   # its menu over the hood, both ways
			var menu : String = {"cart_fry": "h_fry", "cart_steam": "h_dumpling", "cart_grill": "h_soup", "cart_drink": "m_drink"}[what]
			street.sign_at(menu, Transform3D(b, c + b * Vector3(0, 2.62, 0.55)), 0.10, 0.62 if menu.begins_with("h_") else 0.9)
			if i % 3 == 0:
				street.sign_at("led_open", Transform3D(b, c + b * Vector3(0, 0.62, 0.66)), 0.05)
		street.part("crates", Transform3D(b * Basis(Vector3.UP, 0.4), c + b * Vector3(1.75, 0, -0.35)), Color.WHITE, 0.4)
		if kind in [0, 1] and i % 5 != 1:   # a table to eat at, by the arcade
			var side := -1.0 if back_to_back else 1.0
			var tp := Vector3(x + street.rng.randf_range(-0.5, 0.5), G + 0.012, cz + side * 3.35)
			street.part("table_set", Transform3D(Basis(Vector3.UP, street.rng.randf_range(-0.2, 0.2)), tp), Color.WHITE, 0.3)
			furn.solid_box("steel_brushed", tp + Vector3(0, 0.37, 0), Vector3(1.0, 0.74, 0.6))


## A tarp across the street from [param x0] to [param x1], hung at [param hi] from the fronts.
func _tarp(x0: float, x1: float, mat: String, hi: float, _lo: float) -> void:
	var colour : Color = {"tarp_blue": Color(0.10, 0.27, 0.55), "tarp_white": Color(0.74, 0.74, 0.70), "tarp_orange": Color(0.72, 0.36, 0.10), "tarp_green": Color(0.14, 0.38, 0.24)}[mat]
	street.part("tarp", Transform3D(Basis.from_scale(Vector3((x1 - x0) / 6.0, 1.0, (STREET.size.y - 0.3) / 9.0)), Vector3((x0 + x1) * 0.5, hi, STREET.get_center().y)), colour, 0.6)


func _tarps_and_lanterns() -> void:
	var x := BARRICADE_X + 2.0
	var k := 0
	while x < AREA.end.x - 4.0:
		var w := 5.0 + float((k * 3) % 4)
		if k % 5 != 3:   # a few torn down
			_tarp(x, x + w, ["tarp_blue", "tarp_white", "tarp_orange", "tarp_blue", "tarp_green"][k % 5], 5.4 + 0.2 * (k % 2), 4.9)
		x += w + 1.2
		k += 1
	# Red lanterns along the arcade edges, under the upper storeys.
	var lx := BARRICADE_X + 1.5
	while lx < AREA.end.x - 1.0:
		for z in [STREET.position.y - 0.25, STREET.end.y + 0.25]:
			street.lantern(Transform3D(Basis(Vector3.UP, lx), Vector3(lx, GF - 0.42, z)))
		lx += 3.2


## The gate arch on Keelung Road (the sign: _signs).
func _arch() -> void:
	for z in [STREET.position.y + 0.4, STREET.end.y - 0.4]:
		furn.box("car_paint_red", Vector3(ARCH_X, (G + 7.4) * 0.5, z), Vector3(0.45, 7.4 - G, 0.45))
	furn.box("car_paint_red", Vector3(ARCH_X, 7.6, STREET.get_center().y), Vector3(0.5, 0.4, STREET.size.y + 0.6))
#endregion


#region Lane, car park, the apartment block
func _lane_and_lot() -> void:
	# The car park's fence along the pavement of Xinyi Road and at its west end.
	for seg in [[Vector2(LOT.position.x + 0.2, LOT.end.y - 0.2), Vector2(LOT.end.x - 0.2, LOT.end.y - 0.2)],
			[Vector2(LOT.position.x + 0.2, LOT.position.y + 0.2), Vector2(LOT.position.x + 0.2, LOT.end.y - 0.2)]]:
		var a : Vector2 = seg[0]
		var b : Vector2 = seg[1]
		furn.wall("black_metal", a, b, G, G + 1.8, 0.06)
		var steps := int(a.distance_to(b) / 2.5)
		for i in steps + 1:
			var p := a.lerp(b, float(i) / maxf(steps, 1))
			deco.box("steel_brushed", Vector3(p.x, G + 0.95, p.y), Vector3(0.1, 1.9, 0.1))
	# Abandoned cars (two with boots to search: CONTAINERS).
	for cv in [[Vector3(-660.0, G, 25.0), 0.05, "car_paint_silver"], [Vector3(-641.0, G, 42.2), 3.1, "car_paint_white"],
			[Vector3(-675.0, G, 41.0), 2.9, "car_paint_red"], [Vector3(-628.0, G, 24.0), 0.4, "car_paint_blue"]]:
		var p : Vector3 = cv[0]
		var b := Basis(Vector3.UP, cv[1])
		VehicleModels.leave_searched(self, furn, Transform3D(b, p), cv[2], CONTAINERS, _boots)
	# Scooters fallen in the lane, rubbish bags.
	var left := []
	for k in 5:
		var s := Vector3(LANE.position.x + 0.7 + (k % 2) * 4.5, G + 0.35, 10.0 + k * 7.0)
		var lean := Basis(Vector3.FORWARD, 1.35 if k % 3 == 0 else 0.0)
		var key := "car_paint_red" if k % 2 == 0 else "car_paint_white"
		furn.solid_box(key, s, Vector3(0.6, 0.7, 1.7), lean)
		left.append([Transform3D(lean, Vector3(s.x - (0.35 if k % 3 == 0 else 0.0), G + (0.3 if k % 3 == 0 else 0.0), s.z)), key])
	VehicleModels.scooters(self, left)
	for k in 3:
		street.part("bags", Transform3D(Basis(Vector3.UP, 1.3 * k), Vector3(LANE.end.x - 0.7, G, 2.0 + k * 2.6)), Color.WHITE, 0.5)


## The apartment block east of the lane (a shell: its windows face the lane and the market's back).
func _block_e() -> void:
	var r := BLOCK_E
	var top := GF + 3.0 * 6.0
	shell.solid_box("concrete", Vector3(r.get_center().x, (G + top) * 0.5, r.get_center().y), Vector3(r.size.x, top - G, r.size.y))
	shell.solid_box("concrete", Vector3(r.get_center().x, top + 0.5, r.get_center().y), Vector3(r.size.x, 1.0, r.size.y))
	street.block_behind(Rect2(r.position.x + 1.05, r.position.y + 1.05, r.size.x - 2.1, r.size.y - 2.1), G, top)
	var west := StreetKit.along_z(r.position.y + 0.02, r.end.y, r.position.x, -1.0)
	street.front(west, r.size.y, 7, 7, 0.0)
	street.ground_floor(west, r.size.y, 7, "gate", 0.5)
	for k in 5:   # its long side, on the backs of the market's houses
		var north := StreetKit.along_x(r.position.x + k * r.size.x / 5.0 + (0.02 if k == 0 else 0.0), r.position.x + (k + 1) * r.size.x / 5.0, r.position.y, -1.0)
		street.front(north, r.size.x / 5.0 - (0.02 if k == 0 else 0.0), 7, 2 + k * 3, 0.0)
		street.ground_floor(north, r.size.x / 5.0, 2 + k * 3, "closed", 0.6)
	# The market houses' sides on the lane, their backs on the car park and the block
	for p : Array in SOUTH:
		var h : float = GF + ST * (p[2] - 1)
		if is_equal_approx(p[1], LANE.position.x) or is_equal_approx(p[0], LANE.end.x):
			var e : float = p[1] if is_equal_approx(p[1], LANE.position.x) else p[0]
			street.gable(StreetKit.along_z(STREET.end.y + ARCADE, S_BACK, e, 1.0 if e == p[1] else -1.0), S_BACK - STREET.end.y - ARCADE, h, "w_thanks" if e == p[1] else "")
		if p[4] != "kitstore":
			street.gable(StreetKit.along_x(p[0], p[1], S_BACK, 1.0), p[1] - p[0], h)
#endregion


## The fronts on the roads round the market (WP-208): the block's on Xinyi Road and Keelung Road, the end houses' other fronts.
func _corners() -> void:
	var r := BLOCK_E
	street.corner(StreetKit.along_x(r.position.x + 0.02, r.end.x - 0.02, r.end.y, 1.0), r.size.x - 0.04, 7, 5, 0.5)
	street.corner(StreetKit.along_z(r.position.y + 0.02, r.end.y - 0.02, r.end.x + 0.025, 1.0), r.size.y - 0.04, 7, 26, 0.6)
	var k := 0
	for row : Array in [NORTH, SOUTH]:
		for p : Array in row:
			for e : Array in [[p[0], -1.0, AREA.position.x], [p[1], 1.0, AREA.end.x]]:
				if is_equal_approx(e[0], e[2]) and p[4] != "temple":
					var z0 : float = N_BACK if row == NORTH else STREET.end.y
					var z1 : float = STREET.position.y if row == NORTH else S_BACK
					var w := z1 - z0 - 0.04
					var at_start : bool = (row == NORTH) == (e[1] > 0.0)   # the arcade comes out at this front's left end, or its right
					street.corner(StreetKit.along_z(z0 + 0.02, z1 - 0.02, e[0] + e[1] * 0.025, e[1]), w, p[2], 40 + k * 5, 0.4 + 0.1 * k, Vector2(0.0, ARCADE) if at_start else Vector2(w - ARCADE, w), at_start)
					k += 1
			if row == NORTH and p[4] != "temple":
				street.gable(StreetKit.along_x(p[0], p[1], N_BACK, -1.0), p[1] - p[0], GF + ST * (p[2] - 1))
#endregion


#region Signs, lights, markers, night
func _signs() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SIGNAGE))
	if data == null:
		push_error("NightMarket: cannot read %s" % SIGNAGE)
		return
	for s in data["signs"]:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var n := XinyiSouthDressing._normal(s.faces)
		var w : float = s.width
		var col := Color(s.color[0], s.color[1], s.color[2])
		var key := "sign_" + String(s.id)
		var light_ink := col.get_luminance() < 0.55
		var ink := Color(1, 0.96, 0.85) if light_ink else Color(0.1, 0.08, 0.08)
		var kind := String(s.kind)
		if kind == "shop":   # hung with the fronts (WP-208)
			continue
		if kind == "vertical":
			street.sign_at("market:" + String(s.id), Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)), pos + Vector3(0, 0, 0.35)), 0.17, 1.25)
			boards += 1
			continue
		match kind:
			"plaque":
				pos += n * 0.42 - Vector3(0, 0.62, 0)   # hung before the temple's beam, under the eaves
				deco.set_material(key, _board(col))
				deco.box(key, pos + n * 0.07, XinyiSouthDressing._oriented(n, w, 1.1, 0.12))
				var gold := Color(0.95, 0.8, 0.35)
				_label(s.zh, pos + n * 0.15 + Vector3(0, 0.18, 0), n, 150, gold if s.kind == "plaque" else ink)
				_label(s.en, pos + n * 0.15 + Vector3(0, -0.38, 0), n, 44, gold if s.kind == "plaque" else ink)
			"vertical":
				deco.set_material(key, _board(col))
				deco.box(key, pos, XinyiSouthDressing._oriented(n, w, 3.4, 0.14))
				var stacked := "\n".join(String(s.zh).split(""))
				_label(stacked, pos + n * 0.08, n, 104, Color(1, 0.95, 0.7))
				_label(stacked, pos - n * 0.08, -n, 104, Color(1, 0.95, 0.7))
			"arch":
				deco.set_material(key, _board(col))
				deco.box(key, pos, XinyiSouthDressing._oriented(n, w, 1.5, 0.04))
				_label(s.zh, pos + n * 0.03 + Vector3(0, 0.22, 0), n, 180, Color(1, 0.9, 0.5))
				_label(s.en, pos + n * 0.03 + Vector3(0, -0.48, 0), n, 52, Color(1, 0.9, 0.5))
			"banner":   # white cloth, painted red
				deco.set_material(key, _board(col))
				deco.box(key, pos + n * 0.04, XinyiSouthDressing._oriented(n, w, 1.2, 0.02))
				_label(s.zh, pos + n * 0.07 + Vector3(0, 0.15, 0), n, 150, Color(0.75, 0.06, 0.04))
				_label(s.en, pos + n * 0.07 + Vector3(0, -0.4, 0), n, 52, Color(0.75, 0.06, 0.04))
			"graffiti":
				var l := _label(String(s.zh) + "\n" + String(s.en), pos + n * 0.06, n, 64, Color(col, 0.92))
				l.rotation.z = -0.04
			"notice":
				deco.set_material(key, _board(col))
				deco.box(key, pos + n * 0.05, XinyiSouthDressing._oriented(n, w, w * 1.3, 0.01))
				_label(s.zh, pos + n * 0.07 + Vector3(0, w * 0.3, 0), n, 26, Color(0.1, 0.1, 0.1), w * 0.9)
				_label(s.en, pos + n * 0.07 + Vector3(0, -w * 0.2, 0), n, 18, Color(0.1, 0.1, 0.1), w * 0.9)


func _board(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.7
	m.emission_enabled = true   # a faint glow keeps the colour readable in the shade of the tarps
	m.emission = c
	m.emission_energy_multiplier = 0.15
	return m


func _label(text: String, pos: Vector3, normal: Vector3, size: int, colour: Color, wrap_width := 0.0) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = FONT
	l.font_size = size
	l.pixel_size = 0.005 if size >= 100 else 0.004
	l.modulate = colour
	l.outline_size = 0
	l.shaded = false
	l.double_sided = false
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if wrap_width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.width = wrap_width / l.pixel_size
	l.position = pos + normal * 0.02
	l.rotation.y = atan2(normal.x, normal.z)   # Label3D faces +z
	detail.add_child(l)
	labels.append(l)
	return l


## The camp's lights (generator power, at night only): the street, the clinic, the temple hall, the kitchen.
func _lights() -> void:
	var spots : Array[Vector3] = [Vector3(-689.0, 3.6, -10.0), Vector3(-679.0, 3.6, -10.0), Vector3(-668.0, 3.6, -10.0),
		Vector3(-660.0, 3.4, -10.0), Vector3(-687.0, 3.0, 1.5), Vector3(-679.0, 3.6, -30.0),
		Vector3(-661.0, 3.0, 2.0)]   # WP-076: the kitchen, where Ah-Hui makes her milk tea
	for i in spots.size():
		var l := OmniLight3D.new()
		l.name = "CampLight%d" % i
		l.light_color = Color(1.0, 0.75, 0.45)
		l.omni_range = 11.0
		l.light_energy = 0.0
		l.shadow_enabled = false
		l.position = spots[i]
		add_child(l)
		camp_lights.append(l)


func _markers() -> void:
	for m in [["MarketGate", Vector3(ARCH_X - 3.0, G + 0.1, STREET.get_center().y)],
			["MarketCamp", Vector3(-675.0, G + 0.1, -9.0)],
			["MarketClinic", Vector3(-687.0, G + 0.1, 1.5)],
			["MarketTemple", Vector3(-679.0, G + 0.1, -19.0)],
			["MarketLane", Vector3(LANE.get_center().x, G + 0.1, LANE.end.y - 2.0)]]:
		var mk := Marker3D.new()
		mk.name = m[0]
		mk.position = m[1]
		add_child(mk)


## Lights on at dusk (the Taipei lighting's lamp factor), as in the lit windows of Xinyi South.
func _on_night(night: float) -> void:
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting") if is_inside_tree() else null
	if night < 0.0:
		if lighting == null:
			return
		if !lighting.night_factor_changed.is_connected(_on_night):
			lighting.night_factor_changed.connect(_on_night)
	if lighting:
		night = float(lighting.get("lamps"))
	set_camp_lights(lights_forced if lights_forced >= 0.0 else night)


## 0 = off, 1 = full (also for the night raid, stage 2).
func set_camp_lights(f: float) -> void:
	_bulbs.emission_energy_multiplier = 2.5 * f
	for l in camp_lights:
		l.light_energy = 1.3 * f
		l.visible = f > 0.01


#region Ambushes
## What an ambush's shop sold, along its side walls, the middle left clear for who comes out (WP-204): a foot massage's chairs, a stinky tofu
## kitchen, a wholesaler's racks.
func _shut_in(x0: float, x1: float, rb: float, front: float, out: float) -> void:
	var id := ""
	for a : Array in AMBUSHES:
		if a[1] == x0:
			id = a[0]
	for side in [-1.0, 1.0]:
		var wx : float = x0 + 0.2 if side < 0.0 else x1 - 0.2
		var turned := Basis(Vector3.UP, PI * 0.5 * -side)   # its back to the side wall
		for k in 3:
			var z := lerpf(rb + out * 2.0, front - out * 1.6, k / 2.0)
			match id:
				"market_ambush_massage":
					street.part("massage_chair", Transform3D(turned * Basis(Vector3.UP, 0.12 * (k - 1)), Vector3(wx - side * 0.95, G + 0.01, z)), Color.WHITE, -0.6)
					furn.solid_box("cloth_mid", Vector3(wx - side * 0.75, G + 0.45, z), Vector3(1.2, 0.9, 0.8))
				"market_ambush_stinky":
					if k == 1:
						street.part("food_kitchen", Transform3D(turned, Vector3(wx, G + 0.01, z)), Color.WHITE, -0.6)
						furn.solid_box("steel_brushed", Vector3(wx - side * 0.55, G + 0.45, z), Vector3(1.0, 0.9, 5.0))
				_:
					street.part("s_shelf" if k % 2 else "boxes_home", Transform3D(turned, Vector3(wx - side * (0.28 if k % 2 else 0.5), G + 0.01, z)), Color.WHITE, -0.6)
					furn.solid_box("wood_light", Vector3(wx - side * 0.4, G + 0.5, z), Vector3(0.6, 1.0, 1.6))


## Fires an ambush when the player walks past its shop (story only; each fires once, saved as a flag).
func _process(delta: float) -> void:
	_poll -= delta
	if _poll > 0.0 or ambushes.is_empty():
		return
	_poll = 0.2
	var mm := get_node_or_null(^"/root/MissionManager")
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	for id in ambushes:
		var a : Dictionary = ambushes[id]
		if a.fired:
			continue
		if mm and mm.get_flag(String(id)):   # fired before this load: the shutter stays up, nobody inside
			_open_shutter(a, false)
			continue
		if p == null or GameMode.is_free_roam():
			continue
		var r : Rect2 = a.trigger
		if r.has_point(Vector2(p.global_position.x, p.global_position.z)) and absf(p.global_position.y - 1.0 - G) < 2.0:
			fire_ambush(id)


## Bursts ambush [param id] open: the shutter flies up with a crash, its infected rush the player.
func fire_ambush(id: StringName) -> Array:
	var a : Dictionary = ambushes[id]
	if a.fired:
		return []
	_open_shutter(a, true)
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.set_flag(String(id), true)
	var pop := PopulationManager.find(get_tree())
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	var room : Rect2 = a.room
	var spawned : Array = []
	if pop:
		var map := get_world_3d().navigation_map
		for k in int(a.count):
			var q := Vector3(room.position.x + room.size.x * (k + 0.5) / float(a.count), G, room.get_center().y + (k % 2) * 1.2 - 0.6)
			var nav := NavigationServer3D.map_get_closest_point(map, q)
			var inf := pop.spawn_at(nav if nav != Vector3.ZERO else q)
			if inf == null:
				continue
			if a.variant != "":
				inf.settings = load("res://game/characters/infected/variants/%s.tres" % a.variant)
				inf.apply_settings()
			if p:
				inf.perception.notice_hit(p.global_position)
			spawned.append(inf)
	a.spawned = spawned
	return spawned


func _open_shutter(a: Dictionary, loud: bool) -> void:
	a.fired = true
	var b : StaticBody3D = a.shutter
	(b.get_child(0) as CollisionShape3D).disabled = true
	var up : float = a.closed_y + (GF - 0.5 - G) - 0.25
	if loud:
		var tw := create_tween()
		tw.tween_property(b, "position:y", up, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		SideStory.sound(self, "res://assets/Audio/Taiwan/shutter_bang_%d.ogg" % (randi() % 3), b.global_position, 10.0, 3.0)
		SideStory.sound(self, "res://assets/Audio/Taiwan/shutter_up.ogg", b.global_position, 9.0, 1.0)
		var ns := get_node_or_null(^"/root/NoiseSystem")
		if ns:
			ns.emit_noise(b.global_position, 30.0, 1.0, NoiseEvent.Type.OTHER, self)
	else:
		b.position.y = up
#endregion


static func floor_at(_x: float, _z: float) -> float:
	return G
#endregion
