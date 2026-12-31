class_name AnheLanes
extends Node3D
## WP-075 stage 1: the Anhe lanes (安和巷弄), a residential corner of Daan in the block west of Keelung
## Road and south of Xinyi Road, by Xinyi Anhe station (where the MRT runs on past Songshou's flood gates,
## D-111) and across Xinyi Road from the night market (D-112).
## - Lane 78 of Anhe Road (east-west, off Keelung Road) and two alleys (south off Xinyi Road): walk-ups of
##   four to seven storeys in tile and plaster, iron window cages (some with plants or laundry), air
##   conditioners, water tanks and tin sheds on the roofs; scooters parked along the fronts, a few cars,
##   convex mirrors at the blind corners, green pedestrian strips, unlit lamp posts.
## - Four shops open (a breakfast shop and a grocery on Xinyi Road; a laundromat and a hardware store on
##   the lane) with loot; the other ground floors shuttered or behind iron gates.
## - A pocket park with a banyan, benches, exercise machines and a small Earth God shrine (福德正神).
## - Xinyi Anhe station's exit 2 on the corner: its shutter down; WP-076 brings the player up the MRT's
##   escape stair to it, and the shutter opens from inside (flag anhe_exit_open; a navigation link then
##   joins the stair's mesh to the lanes').
## - Stage 2: the parking garage (安和立體停車場, four decks, car ramps, a camp lost on 3F) and one
##   walk-up to climb (Lane 78 No. 9: its stair to a hut on the roof, plants and a shelter up there).
## Built at runtime (MeshKit, the Taipei 101 materials) under its own navigation region (Layers, ready for
## stage 2's garage levels); its infected zones join Xinyi South's population.

const G := T101SiteLayout.SIDEWALK_HEIGHT
const AREA := Rect2(-694.0, 101.0, 148.0, 110.0)      # x -694..-546, z 101..211
const LANE := Rect2(-694.0, 150.0, 148.0, 6.0)        # Lane 78 (z 150..156), off Keelung Road
const ALLEYS := [Rect2(-650.0, 101.0, 4.0, 110.0), Rect2(-600.0, 101.0, 4.0, 110.0)]
const GARAGE_SITE := Rect2(-692.0, 158.0, 40.0, 51.0)
const PARK := Rect2(-646.0, 158.0, 20.0, 22.0)
const PLAZA := Rect2(-564.0, 101.0, 18.0, 24.0)       # Xinyi Anhe station exit 2
const EXIT := Rect2(-554.4, 105.8, 4.8, 11.4)         # the exit's enclosure (opening north) over the escape stair (MrtStation.ESC_SHAFT, WP-076)
const GF := 3.3
const ST := 3.0
const ROOM_D := 8.0
## Stage 2: the garage (x -691..-653, z 159..208): four decks 3 m apart, the car ramps [rect, its low end's z]
## between them (each rises through a hole in the deck above), the entrance and a door for people on the lane.
const GARAGE := Rect2(-691.0, 159.0, 38.0, 49.0)
const DECKS := 4
const DECK_H := 3.0
const DECK_PAINT := ["car_paint_blue", "cage_green", "car_paint_red", "yellow_paint"]   # each floor's colour, on its columns
const SLAB := 0.3
const RAMPS := [[Rect2(-690.7, 168.0, 5.7, 24.0), 168.0], [Rect2(-658.7, 168.0, 5.1, 24.0), 192.0], [Rect2(-690.7, 168.0, 5.7, 24.0), 168.0]]
const GARAGE_ENTRY := Vector2(-662.0, -656.0)
const GARAGE_DOOR := Vector2(-688.0, -686.0)
const BOOTH := Rect2(-667.6, 159.3, 3.4, 2.6)
const COLUMN_X := [-684.4, -672.0, -659.0]
const COLUMN_Z := [162.0, 170.0, 178.0, 186.0, 194.0, 202.0]
const CAR_Z0 := 163.4
const CAR_STEP := 2.7
const CAR_SLOTS := 16
const CAR_COLS := ["car_paint_white", "car_paint_silver", "car_paint_red", "car_paint_blue", "black_metal", "car_paint_yellow"]
const CAMP := Rect2(-690.4, 195.0, 13.0, 12.4)   # on 3F
## Stage 2: the walk-up you can climb, Lane 78 No. 9 (x -626..-613, facing the lane): its stair, its gate.
const WALKUP := Rect2(-626.0, 158.0, 13.0, 22.0)
const STAIR := Rect2(-625.6, 158.2, 4.4, 10.8)
const WALKUP_GATE := Vector2(-625.4, -623.2)
const WALKUP_ROOF := GF + ST * 3.0 + 0.9
const ROOF_SHELTER := Rect2(-617.5, 172.5, 4.0, 5.0)
## WP-076 stage 2: Lulu's studio, the top flat east of the stair (interior), its door off the top landing (z),
## its windows on the lane (x), the desk, the sofa, Dr. Lin's bed, the aerial on the roof.
const STUDIO := Rect2(-620.9, 158.2, 7.6, 13.6)
const STUDIO_DOOR := Vector2(158.6, 160.2)
const STUDIO_WINDOWS := [Vector2(-618.7, -617.1), Vector2(-615.4, -613.8)]
const STUDIO_DESK_Z := 164.0
const STUDIO_SOFA_Z := 166.5
const STUDIO_COT := Vector3(-619.2, 0.0, 170.3)
const AERIAL := Vector3(-615.0, 0.0, 166.0)
## WP-215 (side_order): Lane 78 No. 21, five storeys, its gate open, its stair up to the fifth floor: Auntie Fang's one room there, her door off the
## top landing (z), her windows on the lane (x), the one on the right over her stove.
const HOUSE_5F := Rect2(-574.0, 158.0, 14.0, 22.0)
const STAIR_5F := Rect2(-573.6, 158.2, 4.4, 10.8)
const FANG := Rect2(-568.9, 158.3, 7.5, 6.3)
const FANG_DOOR := Vector2(158.9, 159.9)
const FANG_CHAIR := Vector2(1.45, 1.10)                # hers, just inside, facing the door (u, v in her room)
const FANG_WINDOWS := [Vector2(-567.6, -566.0), Vector2(-563.4, -561.8)]
## A delivery rider's scooter, leaning against the wall of the lane (WP-215, Order 2291): its box is clean and empty, his phone still in the holder.
const RIDER := Vector3(-603.6, 0.0, 157.42)
const SIGNAGE := "res://game/world/regions/taipei/anhe/anhe_signage.json"
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const DETAIL_RANGE := 220.0
## Pavement kept clear of the site's street trees and lamps: the lane's mouth on Keelung Road, the alleys'
## mouths and the plaza on Xinyi Road (T101SiteBuilder.prop_clear).
const CLEAR := [Rect2(-550.0, 146.0, 12.0, 14.0), Rect2(-653.0, 93.0, 10.0, 10.0), Rect2(-603.0, 93.0, 10.0, 10.0), Rect2(-566.0, 93.0, 22.0, 10.0)]

## Rows of plots: [face z, back z, out (+1 = the facade faces +z), plots [x0, x1, storeys, facade, kind]].
## Kinds: closed (shutter), gate (a walk-up's iron gate), plain (no shop front), walkup (stage 2: the one
## you can climb), or a shop: breakfast, grocery, laundromat, hardware.
const ROWS := [
	[105.0, 125.0, -1.0, [   # set back 4 m from Xinyi Road: room to walk behind the parked scooters
		[-694.0, -683.0, 5, "xs_tile_red", "closed"], [-683.0, -672.0, 5, "xs_tile_cream", "gate"],
		[-672.0, -661.0, 4, "xs_mosaic", "breakfast"], [-661.0, -650.0, 5, "xs_plaster", "closed"],
		[-646.0, -635.0, 4, "xs_tile_cream", "gate"], [-635.0, -623.0, 5, "xs_tile_red", "closed"],
		[-623.0, -611.0, 5, "xs_plaster", "grocery"], [-611.0, -600.0, 4, "xs_mosaic", "closed"],
		[-596.0, -585.0, 5, "xs_tile_red", "gate"], [-585.0, -574.0, 4, "xs_plaster", "closed"],
		[-574.0, -564.0, 5, "xs_tile_cream", "closed"]]],
	[148.0, 125.0, 1.0, [
		[-694.0, -683.0, 4, "xs_plaster", "gate"], [-683.0, -672.0, 4, "xs_tile_red", "closed"],
		[-672.0, -661.0, 5, "xs_tile_cream", "gate"], [-661.0, -650.0, 4, "xs_mosaic", "laundromat"],
		[-646.0, -635.0, 5, "xs_plaster", "closed"], [-635.0, -623.0, 4, "xs_tile_cream", "gate"],
		[-623.0, -611.0, 4, "xs_mosaic", "closed"], [-611.0, -600.0, 5, "xs_tile_red", "gate"],
		[-596.0, -585.0, 4, "xs_tile_cream", "closed"], [-585.0, -574.0, 5, "xs_mosaic", "hardware"],
		[-574.0, -560.0, 4, "xs_tile_red", "gate"], [-560.0, -546.0, 5, "xs_plaster", "closed"]]],
	[158.0, 180.0, -1.0, [
		[-626.0, -613.0, 4, "xs_tile_red", "walkup"], [-613.0, -600.0, 5, "xs_plaster", "closed"],
		[-596.0, -585.0, 5, "xs_mosaic", "gate"], [-585.0, -574.0, 4, "xs_tile_cream", "closed"],
		[-574.0, -560.0, 5, "xs_tile_red", "walkup"], [-560.0, -546.0, 4, "xs_plaster", "closed"]]],
	[209.0, 180.0, 1.0, [
		[-646.0, -623.0, 7, "xs_tile_cream", "plain"], [-623.0, -600.0, 6, "xs_plaster", "plain"],
		[-596.0, -571.0, 7, "xs_mosaic", "plain"], [-571.0, -546.0, 6, "xs_tile_red", "plain"]]],
]

## Loot: [id, prefab, position, facing, loot table, label].
const CONTAINERS := [
	["anhe/breakfast_fridge", "fridge", Vector3(-661.6, G, 108.0), Vector3(-1, 0, 0), "store_fresh", "Breakfast shop fridge"],
	["anhe/breakfast_drawers", "drawer_unit", Vector3(-661.6, G, 111.0), Vector3(-1, 0, 0), "kitchen", "Counter drawers"],
	["anhe/grocery_shelf", "shelf", Vector3(-622.4, G, 109.0), Vector3(1, 0, 0), "convenience_shelf", "Grocery shelf"],
	["anhe/grocery_fridge", "fridge", Vector3(-611.6, G, 109.0), Vector3(-1, 0, 0), "store_drinks", "Drinks fridge"],
	["anhe/grocery_counter", "drawer_unit", Vector3(-617.0, G, 112.5), Vector3(0, 0, -1), "snacks", "Grocery counter"],
	["anhe/laundry_bag_0", "bag", Vector3(-651.0, G, 145.5), Vector3(-1, 0, 0), "apartment_bedroom", "Laundry bag"],
	["anhe/laundry_bag_1", "bag", Vector3(-651.0, G, 143.0), Vector3(-1, 0, 0), "apartment_bedroom", "Laundry bag"],
	["anhe/laundry_cabinet", "cabinet", Vector3(-655.5, G, 140.5), Vector3(0, 0, 1), "store_back_room", "Supply cabinet"],
	["anhe/hardware_shelf_0", "shelf", Vector3(-584.4, G, 144.0), Vector3(1, 0, 0), "mrt_maintenance", "Hardware shelf"],
	["anhe/hardware_shelf_1", "shelf", Vector3(-574.6, G, 144.0), Vector3(-1, 0, 0), "mrt_maintenance", "Hardware shelf"],
	["anhe/hardware_cabinet", "cabinet", Vector3(-576.2, G, 140.5), Vector3(0, 0, 1), "store_back_room", "Back-room cabinet"],
	["anhe/park_bag", "bag", Vector3(-631.0, G, 178.6), Vector3(0, 0, -1), "snacks", "Left on a bench"],
	["anhe/car_0", "car_boot", Vector3(-631.6, G, 154.9), Vector3(-1, 0, 0), "car_boot", "Car boot"],
	["anhe/car_1", "car_boot", Vector3(-578.6, G, 154.9), Vector3(-1, 0, 0), "car_boot", "Car boot"],
	["anhe/scooter_0", "bag", Vector3(-640.0, G, 148.9), Vector3(0, 0, 1), "snacks", "Scooter seat box"],
	["anhe/scooter_1", "bag", Vector3(-590.0, G, 157.1), Vector3(0, 0, -1), "apartment_bedroom", "Scooter seat box"],
	["anhe/garage_booth", "drawer_unit", Vector3(-667.15, G, 160.6), Vector3(1, 0, 0), "store_counter", "Attendant's drawer"],
	["anhe/garage_car_0", "car_boot", Vector3(-677.2, G, 182.3), Vector3(-1, 0, 0), "car_boot", "Car boot"],
	["anhe/garage_car_1", "car_boot", Vector3(-667.0, G + 3.0, 171.5), Vector3(1, 0, 0), "car_boot", "Car boot"],
	["anhe/garage_camp_bag", "bag", Vector3(-687.5, G + 6.0, 204.5), Vector3(1, 0, 0), "apartment_bedroom", "Sleeping bag"],
	["anhe/garage_camp_supplies", "cabinet", Vector3(-690.2, G + 6.0, 199.0), Vector3(1, 0, 0), "store_back_room", "Camp supplies"],
	["anhe/garage_car_3", "car_boot", Vector3(-677.2, G + 9.0, 190.4), Vector3(-1, 0, 0), "car_boot", "Car boot"],
	["anhe/walkup_shoes", "drawer_unit", Vector3(-625.1, GF, 159.3), Vector3(1, 0, 0), "apartment_bedroom", "Shoe cabinet"],
	["anhe/walkup_roof_cabinet", "cabinet", Vector3(-614.0, WALKUP_ROOF, 175.0), Vector3(-1, 0, 0), "store_back_room", "Rooftop shelter"],
	["anhe/walkup_roof_bag", "bag", Vector3(-618.5, WALKUP_ROOF, 178.5), Vector3(0, 0, -1), "snacks", "Left on the roof"]
]

## Infected zones: [id, rect, count, respawn, variant].
const SPAWN_ZONES := [
	[&"anhe_lane_west", Rect2(-690.0, 150.5, 40.0, 5.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"anhe_lane_east", Rect2(-596.0, 150.5, 46.0, 5.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"anhe_alley_west", Rect2(-649.5, 104.0, 3.0, 40.0), 2, InfectedSpawnZone.Respawn.NEVER, "runner"],
	[&"anhe_park", Rect2(-642.0, 162.0, 12.0, 12.0), 2, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"anhe_xinyi_front", Rect2(-690.0, 103.0, 120.0, 1.6), 2, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"anhe_laundromat", Rect2(-659.0, 141.0, 6.0, 5.0), 1, InfectedSpawnZone.Respawn.NEVER, ""],
	# Stage 2: [.., the floor's height]
	[&"anhe_garage_ground", Rect2(-684.0, 164.0, 7.0, 38.0), 2, InfectedSpawnZone.Respawn.AFTER_TIME, "", G],
	[&"anhe_garage_2f", Rect2(-667.0, 164.0, 7.5, 38.0), 2, InfectedSpawnZone.Respawn.AFTER_TIME, "", G + 3.0],
	[&"anhe_garage_camp", Rect2(-689.0, 196.0, 10.0, 10.0), 3, InfectedSpawnZone.Respawn.NEVER, "", G + 6.0],
	[&"anhe_garage_roof", Rect2(-667.0, 162.0, 7.5, 40.0), 1, InfectedSpawnZone.Respawn.NEVER, "runner", G + 9.0],
	[&"anhe_walkup_roof", Rect2(-620.5, 170.5, 6.0, 8.0), 1, InfectedSpawnZone.Respawn.NEVER, "", WALKUP_ROOF]
]

var navigation : NavigationAutoBaker
var geo : Node3D
var detail : Node3D
var shell := MeshKit.new()
var furn := MeshKit.new()
var _boots := {}   # a searched car's container: id -> where its boot is (VehicleModels.spot)
var deco := MeshKit.new()
var street : StreetKit             # the fronts, signs, wires and paint (WP-208)
var containers : Array[LootContainer] = []
var zones : Array[InfectedSpawnZone] = []
var labels : Array[Label3D] = []
var boards := 0                   # signs the street kit hangs
var _fronts := {}                 # [x0, face] -> [arcade, how far the upper storeys stand out]
var plots : Array = []          # [x0, x1, face, back, out, storeys, kind] (tests, stage 2)
var cages := 0
var tanks := 0
var scooters := 0
var garage_cars := 0
## WP-076: exit 2's shutter, its chain and the navigation link through it.
var exit_shutter : Node3D
var exit_slats : Node3D
var exit_chain : StaticBody3D
var exit_link : NavigationLink3D
var exit_open := false
## WP-076 stage 2: the studio's lamps, the cat.
var studio_lights : Array[OmniLight3D] = []
var cat : StaticBody3D
var cat_petted := 0
## WP-215: Auntie Fang's room on the fifth floor, her door.
var rider_phone : Node3D            # what its screen shows
var rider_mark : Marker3D
var fang : SideFlat
var fang_door : Node3D
var _flag_poll := 0.0


func _ready() -> void:
	name = "AnheLanes"
	add_to_group(&"anhe_lanes")
	var mats := ["concrete", "concrete_dark", "terrazzo", "white_paint", "steel_brushed", "black_metal", "glass_clear",
		"wood_light", "wood_dark", "xs_tile_red", "xs_tile_cream", "xs_mosaic", "xs_plaster", "corrugated_red",
		"corrugated_blue", "corrugated_grey", "paving", "fabric_red", "cloth_mid", "car_paint_red", "car_paint_white",
		"car_paint_blue", "car_paint_silver", "car_paint_yellow", "yellow_paint", "rubber", "granite_dark", "neighbour_tile_red",
		"ornament_gold", "fabric_dark", "bark", "screen", "emissive_sign_green", "emissive_amber", "emissive_sign_red"]
	shell.hides = true
	T101Materials.apply(shell, mats)
	T101Materials.apply(furn, mats)
	deco.collide = false
	T101Materials.apply(deco, mats + ["asphalt", "road_marking", "neighbour_glass_silver", "frame_metal", "car_glass",
		"foliage", "foliage_dark"])
	for t in [["cage_white", Color(0.86, 0.86, 0.83)], ["cage_alu", Color(0.68, 0.7, 0.72)], ["cage_green", Color(0.16, 0.32, 0.22)],
			["cage_rust", Color(0.36, 0.2, 0.12)], ["green_lane", Color(0.25, 0.5, 0.3)], ["mirror", Color(0.8, 0.85, 0.9)],
			["mirror_pole", Color(0.95, 0.5, 0.1)], ["hoarding", Color(0.2, 0.45, 0.3)], ["hoarding_white", Color(0.88, 0.88, 0.85)],
			["youbike", Color(0.95, 0.65, 0.1)], ["mrt_blue", Color(0.1, 0.35, 0.7)], ["pot", Color(0.55, 0.3, 0.2)]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.roughness = 0.7 if t[0] != "mirror" else 0.1
		m.metallic = 0.6 if t[0] == "mirror" else 0.0
		for k in [shell, furn, deco]:
			k.set_material(t[0], m)
	for k : Array in [["xs_tile_red", "oxblood"], ["xs_tile_cream", "cream_long"], ["xs_mosaic", "grey_square"], ["xs_plaster", "plaster"]]:   # WP-208
		for kit in [shell, furn, deco]:
			kit.set_material(k[0], StreetKit.wall_material(k[1], GF, ST, G))
	for kit in [shell, deco]:
		kit.set_material("paving", StreetKit.pavement())
	var tin := StandardMaterial3D.new()   # shutters rolled up over the open shops
	tin.albedo_color = Color(0.50, 0.50, 0.47)
	tin.roughness = 0.7
	deco.set_material("corrugated_grey", tin)
	navigation = NavigationAutoBaker.new()
	navigation.name = "Navigation"
	navigation.bake_bounds = AABB(Vector3(AREA.position.x - 2.0, G - 1.0, AREA.position.y - 2.0), Vector3(AREA.size.x + 4.0, 30.0, AREA.size.y + 4.0))
	navigation.partition_type = NavigationMesh.SAMPLE_PARTITION_LAYERS   # stage 2's garage levels (D-114)
	add_child(navigation)
	geo = Node3D.new()
	geo.name = "Geometry"
	navigation.add_child(geo)
	detail = Node3D.new()
	detail.name = "Detail"
	add_child(detail)
	street = StreetKit.new(furn, 78)
	street.ground = G
	street.gf = GF
	street.st = ST
	_ground()
	for r in ROWS:
		_row(r[0], r[1], r[2], r[3])
	_gables()
	_park()
	_plaza()
	_garage()
	_lane_dressing()
	_rider()
	_signs()
	_corners()
	shell.build_into(geo, "Shell", true, 1)
	furn.build_into(geo, "Furniture", true, 1)
	deco.build_into(detail, "Detail", false)
	VisibilityLimiter.attach(detail, DETAIL_RANGE)
	street.build_into(self, "Street")
	cages += street.cages
	tanks += street.tanks
	for c in CONTAINERS:
		var at_ := VehicleModels.spot(c, _boots)
		var lc := InteriorKit.container(geo, at_[0], at_[1], at_[2], c[0], load("res://game/items/loot_tables/%s.tres" % c[4]), c[5])
		containers.append(lc)
	_markers()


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
		zone.global_position = Vector3(r.get_center().x, (z[5] if z.size() > 5 else G) + 1.5, r.get_center().y)
		zones.append(zone)


## A deterministic 0..1 per position and salt (cages, plants, colours).
static func _rand(p: Vector3, salt: int) -> float:
	var h := hash(Vector3i(roundi(p.x * 10.0), roundi(p.y * 10.0), roundi(p.z * 10.0)) + Vector3i(salt * 7919, salt, 0))
	return float(absi(h) % 10007) / 10007.0


#region Ground and the rows of walk-ups
func _ground() -> void:
	var a := AREA
	for r in _around(a, MrtStation.ESC_SHAFT):   # open over the MRT's escape stair
		shell.box("paving", Vector3(r.get_center().x, G - 0.15, r.get_center().y), Vector3(r.size.x, 0.3, r.size.y))
	deco.box("asphalt", Vector3(LANE.get_center().x, G + 0.006, LANE.get_center().y), Vector3(LANE.size.x, 0.012, LANE.size.y))
	for al in ALLEYS:   # the alleys' asphalt stops at the lane's
		var r : Rect2 = al
		for zs in [Vector2(r.position.y, LANE.position.y), Vector2(LANE.end.y, r.end.y)]:
			deco.box("asphalt", Vector3(r.get_center().x, G + 0.006, (zs.x + zs.y) * 0.5), Vector3(r.size.x, 0.012, zs.y - zs.x))
	_paint()


## The paint on the lane and the alleys: red kerb lines (no stopping), the walkers' strip in green by the south side, 30, slow, stop,
## the white box round a manhole, gratings in the gutters (WP-208).
func _paint() -> void:
	var y := G + 0.016
	var red := Color(0.62, 0.12, 0.10)
	var white := Color(0.80, 0.79, 0.74)
	var yellow := Color(0.86, 0.60, 0.08)
	var green := Color(0.15, 0.31, 0.26)
	var spans := [Vector2(LANE.position.x + 0.2, ALLEYS[0].position.x), Vector2(ALLEYS[0].end.x, ALLEYS[1].position.x), Vector2(ALLEYS[1].end.x, LANE.end.x - 0.2)]
	for sp : Vector2 in spans:
		var x := sp.x
		while x < sp.y - 0.1:   # in pieces, each worn its own way
			var l := minf(4.0, sp.y - x)
			var c := x + l * 0.5
			street.mark("", Vector3(c, y, LANE.position.y + 0.22), 0.0, red, Vector2(l, 0.13), 0.9)
			street.mark("", Vector3(c, y, LANE.end.y - 0.10), 0.0, red, Vector2(l, 0.13), 0.9)
			street.mark("", Vector3(c, y, LANE.end.y - 0.86), 0.0, green, Vector2(l, 1.30), 0.75)
			street.mark("", Vector3(c, y + 0.002, LANE.end.y - 1.56), 0.0, white, Vector2(l, 0.13), 0.8)
			x += l
	for m : Array in [["30", -684.0, 152.6, 0.0], ["慢", -662.0, 152.6, 0.0], ["30", -618.0, 152.6, PI], ["慢", -574.0, 152.6, PI], ["30", -556.0, 152.6, 0.0], ["停", -653.6, 152.0, PI], ["停", -596.0 + 3.0, 153.0, 0.0]]:
		street.mark(m[0], Vector3(m[1], y, m[2]), PI * 0.5 + m[3], yellow if m[0] == "30" else white)
	for al : Rect2 in ALLEYS:
		for z in [112.0, 138.0, 172.0, 198.0]:
			street.mark("慢" if z < 150.0 else "30", Vector3(al.get_center().x, y, z), 0.0 if z < 150.0 else PI, white if z < 150.0 else yellow)
		for zs : Vector2 in [Vector2(al.position.y + 0.3, LANE.position.y), Vector2(LANE.end.y, al.end.y)]:
			var z := zs.x
			while z < zs.y - 0.1:
				var l := minf(4.0, zs.y - z)
				for sx : float in [al.position.x + 0.14, al.end.x - 0.14]:
					street.mark("", Vector3(sx, y, z + l * 0.5), 0.0, red, Vector2(0.12, l), 0.85)
				z += l
	# Darker patches where the road was opened, gratings, manholes
	for k in 26:
		var on_lane := k < 16
		var al : Rect2 = LANE if on_lane else ALLEYS[k % 2]
		var at := Vector3(lerpf(al.position.x + 2.0, al.end.x - 2.0, _rand(Vector3(k, 0, 1), 3)), y - 0.004, lerpf(al.position.y + 1.2, al.end.y - 1.2, _rand(Vector3(k, 1, 0), 4)))
		street.mark("", at, 0.0, StreetKit.MENDED if k % 3 else StreetKit.MENDED_OLD, Vector2(lerpf(0.8, 5.0, _rand(at, 5)), lerpf(0.7, 1.6, _rand(at, 6))) if on_lane else Vector2(lerpf(0.7, 1.8, _rand(at, 5)), lerpf(0.9, 5.0, _rand(at, 6))), 0.1)
	var gx := LANE.position.x + 6.0
	while gx < LANE.end.x - 4.0:
		if !(ALLEYS[0] as Rect2).grow(1.0).has_point(Vector2(gx, 150.0)) and !(ALLEYS[1] as Rect2).grow(1.0).has_point(Vector2(gx, 150.0)):
			street.part("drain", Transform3D(Basis.IDENTITY, Vector3(gx, G + 0.012, LANE.position.y + 0.55)), Color.WHITE, 0.6)
		gx += 11.0
	for mh : Vector3 in [Vector3(-672.0, 0, 151.6), Vector3(-631.0, 0, 153.4), Vector3(-606.0, 0, 151.8), Vector3(-566.0, 0, 152.2), Vector3(-648.0, 0, 122.0), Vector3(-598.0, 0, 186.0)]:
		street.part("manhole", Transform3D(Basis.IDENTITY, Vector3(mh.x, G + 0.010, mh.z)), Color.WHITE, 0.6)
		if int(mh.x) % 2 == 0:
			street.mark("box", Vector3(mh.x, y, mh.z), 0.0, white)


func _row(face: float, back: float, out: float, row_plots: Array) -> void:
	var i := 0
	for pv in row_plots:
		var p : Array = pv
		var x0 : float = p[0]
		var x1 : float = p[1]
		var n : int = p[2]
		var mat : String = p[3]
		var kind : String = p[4]
		plots.append([x0, x1, face, back, out, n, kind])
		var cx := (x0 + x1) * 0.5
		var w := x1 - x0
		var top := GF + ST * (n - 1)
		var depth := absf(face - back)
		var zc := (face + back) * 0.5
		if kind == "walkup":
			_roof(x0, x1, top + 0.9, face, back, i)
			if x0 == HOUSE_5F.position.x:
				_walkup(x0, x1, n, face, back, mat, STAIR_5F)
				_walkup_front(x0, x1, n, face, out, STAIR_5F, FANG_WINDOWS)
			else:
				_walkup(x0, x1, n, face, back, mat)
				_walkup_front(x0, x1, n, face, out)
			i += 1
			continue
		# WP-208: the front, built out over the pavement, on pillars (an arcade) or not; behind it the block, solid.
		var pick := _rand(Vector3(x0, 0, face), 21)
		var shop : String = {"breakfast": "anhe:breakfast", "grocery": "anhe:grocery", "laundromat": "anhe:laundry", "hardware": "anhe:hardware"}.get(kind, "")
		var arcade := kind != "plain" and pick < 0.45
		var deep := 2.2 if face == ROWS[0][0] else 1.55   # on Xinyi Road the pavement is 4 m wide
		var over := deep if arcade else (0.9 if pick < 0.85 and kind != "plain" else 0.0)
		var style := int(_rand(Vector3(x0, 1, face), 22) * 900.0)
		var at := StreetKit.along_x(x0, x1, face, out)
		var doors : Array = [Vector2(0.6, 3.2)] if kind == "gate" else ([Vector2(0.0, w)] if shop != "" else [])
		shell.solid_box("concrete", Vector3(cx, (GF + top) * 0.5, zc), Vector3(w, top - GF, depth))
		shell.solid_box("concrete", Vector3(cx, top + 0.45, zc), Vector3(w, 0.9, depth))
		var inner := face - out * 1.05
		var bx := Vector2(x0 + (1.05 if is_equal_approx(x0, AREA.position.x) else 0.0), x1 - (1.05 if is_equal_approx(x1, AREA.end.x) else 0.0))   # room for a corner house's other front (_corners)
		street.walls.box("raw", Vector3((bx.x + bx.y) * 0.5, (GF + top) * 0.5, (inner + back) * 0.5), Vector3(bx.y - bx.x, top - GF, absf(inner - back)))
		for side : float in [x0 + 0.09, x1 - 0.09]:   # the roof's parapet, back and sides
			if bx.x > x0 and side < cx or bx.y < x1 and side > cx:
				continue
			street.walls.box("raw", Vector3(side, top + 0.45, (inner + back) * 0.5), Vector3(0.18, 0.9, absf(inner - back)))
		street.walls.box("raw", Vector3(cx, top + 0.45, back + out * 0.09), Vector3(w - 0.36, 0.9, 0.18))
		street.choose_board(w, "closed" if kind == "plain" else kind, shop)
		street.front(at, w, n, style, over, arcade, {"gaps": doors if shop != "" else []})
		var old := 0.3 + 0.5 * _rand(Vector3(x0, 2, face), 23)
		if shop != "":
			_room(x0, x1, face, back, out, kind)
		else:
			shell.solid_box("xs_plaster", Vector3(cx, (G + GF) * 0.5, zc), Vector3(w, GF - G, depth))
			var gx := Vector2(x0 + (0.3 if bx.x > x0 else 0.0), x1 - (0.3 if bx.y < x1 else 0.0))
			street.walls.box("raw", Vector3((gx.x + gx.y) * 0.5, (G + GF) * 0.5, (face - out * 0.3 + back) * 0.5), Vector3(gx.y - gx.x, GF - G, depth - 0.3))
			street.ground_floor(at, w, style, "gate" if kind == "gate" else "closed", old)
		street.dress(at, w, n, over, arcade, "closed" if kind == "plain" else kind, shop, old)
		street.clutter(at, w, doors, 0.8 if kind == "gate" else 0.55)
		_fronts[Vector2(x0, face)] = [arcade, over]
		i += 1


## The side walls along the alleys (WP-208).
func _gables() -> void:
	var banners := {Vector2(-650.0, 148.0): "w_estate", Vector2(-646.0, 105.0): "w_thanks", Vector2(-600.0, 158.0): "w_estate", Vector2(-596.0, 148.0): "w_estate", Vector2(-600.0, 105.0): "w_break"}
	for r in ROWS:
		for pv : Array in r[3]:
			for e : Array in [[pv[0], -1.0], [pv[1], 1.0]]:
				var on_alley := false
				for al : Rect2 in ALLEYS:
					on_alley = on_alley or absf(e[0] - (al.end.x if e[1] < 0.0 else al.position.x)) < 0.05
				if on_alley and pv[4] != "walkup":
					street.gable(StreetKit.along_z(minf(r[0], r[1]), maxf(r[0], r[1]), e[0], e[1]), absf(r[0] - r[1]), GF + ST * (pv[2] - 1), banners.get(Vector2(e[0], r[0]), ""))


## The end houses' other fronts, on Keelung Road and on the street at the lane's far end: they are corner houses.
## (2.5 cm proud: the lane fronts' ends lie in the same plane.)
func _corners() -> void:
	var k := 0
	for r : Array in ROWS:
		for pv : Array in r[3]:
			for e : Array in [[pv[0], -1.0, AREA.position.x], [pv[1], 1.0, AREA.end.x]]:
				if is_equal_approx(e[0], e[2]):
					var z0 := minf(r[0], r[1]) + (0.02 if r[2] < 0.0 else 0.0)
					street.corner(StreetKit.along_z(z0, maxf(r[0], r[1]) - (0.02 if r[2] > 0.0 else 0.0), e[0] + e[1] * 0.025, e[1]), absf(r[0] - r[1]) - 0.02, pv[2], 11 + k * 5, 0.4 + 0.1 * (k % 4), Vector2.ZERO, (r[2] > 0.0) == (e[1] > 0.0))
					k += 1
	street.gable(StreetKit.along_z(105.0, 125.0, PLAZA.position.x, 1.0), 20.0, GF + ST * 4.0, "w_break")   # the walls round the station's plaza
	street.gable(StreetKit.along_x(-564.0, -560.0, 125.0, -1.0), 4.0, GF + ST * 3.0, "", "raw")
	street.gable(StreetKit.along_x(-560.0, -546.0, 125.0, -1.0), 14.0, GF + ST * 4.0, "w_thanks", "tin_green")
	# The garage's two blind walls: streaked concrete, a band at each deck, pipes, a tall board on the street.
	var high := deck(DECKS - 1) + 1.2
	for w : Array in [[StreetKit.along_z(GARAGE.position.y, GARAGE.end.y, GARAGE.position.x, -1.0), GARAGE.size.y], [StreetKit.along_x(GARAGE.position.x, GARAGE.end.x, GARAGE.end.y, 1.0), GARAGE.size.x]]:
		street._box(w[0], "raw", Vector3(-0.03, G, 0.0), Vector3(w[1] + 0.03, high + 0.02, 0.03))
		for d in DECKS:
			if d > 0:
				street._box(w[0], "raw", Vector3(-0.05, deck(d) - SLAB, 0.0), Vector3(w[1] + 0.05, deck(d) + 0.04, 0.08))
		var x := 4.0
		while x < w[1] - 2.0:
			for f in DECKS:
				street.part("pipe", StreetKit.at_wall(w[0], x, minf(G + 3.0 * f, high - 3.05), 0.05), StreetKit.PVC[f % 2], 0.7)
			x += 12.2
		street.sign_at("w_estate", StreetKit.at_wall(w[0], w[1] * 0.42, high - 3.4, 0.12), 0.05, 1.7)
		street.sign_at("b_parking", StreetKit.at_wall(w[0], w[1] - 1.2, high - 1.6, 0.9, PI * 0.5), 0.2, 2.0)


## The climbable walk-up's front (its walls and real windows are _walkup's): cages over its windows, made-up windows on the solid
## part's lower storeys, pipes, cables, signs (WP-208).
func _walkup_front(x0: float, x1: float, n: int, face: float, out: float, s := STAIR, windows := STUDIO_WINDOWS) -> void:
	var at := StreetKit.along_x(x0, x1, face, out)
	var lx := func(x: float) -> float: return x1 - x   # the front looks to -z
	var real := []
	for f in range(1, n):
		real.append(Vector3(lx.call(s.position.x + 2.9), GF + ST * (f - 1) + 1.0, 1.4))
	for w : Vector2 in windows:
		real.append(Vector3(lx.call((w.x + w.y) * 0.5), GF + ST * (n - 2) + 0.9, w.y - w.x))
	street.cover(at, real, 0.6)
	for f in range(1, n - 1):
		for w : Vector2 in windows:
			var c : float = lx.call((w.x + w.y) * 0.5)
			var y := GF + ST * (f - 1) + 0.95
			street.part("win_a" if f % 2 else "win_c", StreetKit.at_wall(at, c, y, 0.15), Color.WHITE, 0.6)
			street.cover(at, [Vector3(c, y, 1.6)], 0.6)
	for f in range(0, n):
		street.part("pipe", StreetKit.at_wall(at, 0.3, maxf(GF + ST * (f - 1), G), 0.0), Color(0.5, 0.5, 0.47), 0.6)
		street.part("pipes_thin", StreetKit.at_wall(at, 6.6, maxf(GF + ST * (f - 1), G), 0.0), Color.WHITE, 0.6)
	for k in 2:
		street.part("shutter", StreetKit.at_wall(at, 2.2 + k * 3.7, G, 0.03) * Transform3D(Basis.from_scale(Vector3(1.12, 0.93, 1.0)), Vector3.ZERO), StreetKit.SHUTTER[k * 2], 0.5)
	street.dress(at, x1 - x0, n, 0.0, false, "gate", "", 0.6)
	if s == STAIR:
		street.gable(StreetKit.along_z(WALKUP.position.y, WALKUP.end.y, x0, -1.0), WALKUP.size.y, GF + ST * (n - 1), "w_thanks")   # its side, on the park


## Roofs: a stainless water tank on a stand on each, a tin shed on some.
func _roof(x0: float, x1: float, y: float, face: float, back: float, i: int) -> void:
	var c := Vector3(x0 + (x1 - x0) * (0.3 + 0.4 * _rand(Vector3(x0, y, face), 3)), y, lerpf(face, back, 0.6))
	for dx in [-0.45, 0.45]:
		for dz in [-0.45, 0.45]:
			deco.box("black_metal", c + Vector3(dx, 0.45, dz), Vector3(0.06, 0.9, 0.06))
	deco.box("black_metal", c + Vector3(0, 0.92, 0), Vector3(1.05, 0.06, 1.05))
	deco.cylinder("steel_brushed", c + Vector3(0, 0.95, 0), 0.62, 0.62, 1.35, 12)
	tanks += 1
	if i % 3 == 1:
		var sc := Vector3(lerpf(x0, x1, 0.5), y, lerpf(face, back, 0.3))
		var size := Vector3(minf(x1 - x0 - 2.0, 6.0), 2.4, 4.0)
		deco.box("corrugated_blue" if i % 2 == 0 else "corrugated_red", sc + Vector3(0, size.y * 0.5, 0), size)
		deco.box("corrugated_grey", sc + Vector3(0, size.y + 0.06, 0), Vector3(size.x + 0.4, 0.06, size.z + 0.4), Basis(Vector3.RIGHT, 0.06))


## An open shop behind its rolled-up shutter, ROOM_D deep, fitted by [param kind].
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
	deco.box("corrugated_grey", Vector3(cx, GF - 0.35, front + out * 0.2), Vector3(w - 0.6, 0.45, 0.3))
	deco.box("terrazzo", Vector3(cx, G + 0.006, (rb + front) * 0.5), Vector3(w - 0.4, 0.012, ROOM_D))
	var at := StreetKit.along_x(x0, x1, front, out)
	var keep := []   # where the loot stands
	for c : Array in CONTAINERS:
		var q : Vector3 = at.affine_inverse() * (c[2] as Vector3)
		if q.x > 0.0 and q.x < w and q.z < 0.5 and q.z > -ROOM_D - 0.5:
			keep.append(q)
	street.fit_shop(at, w, ROOM_D, kind, keep)
#endregion


#region Park, plaza, garage site, the lane's things
## The pocket park: a banyan, benches, exercise machines, the Earth God's shrine against the alley side.
func _park() -> void:
	var r := PARK
	deco.set_material("park_brick", StreetKit.pavement(Color(0.36, 0.22, 0.17), "long", 2.6))   # brick pavers
	deco.set_material("park_rubber", StreetKit.room_tiles(Color(0.16, 0.30, 0.20), 0.5, Color(0.10, 0.18, 0.13), 0.8, 0.05))   # rubber tiles under the slide and the machines
	deco.set_material("park_rubber_red", StreetKit.room_tiles(Color(0.42, 0.17, 0.13), 0.5, Color(0.24, 0.11, 0.09), 0.8, 0.05))
	deco.box("park_brick", Vector3(r.get_center().x, G + 0.006, r.get_center().y), Vector3(r.size.x, 0.012, r.size.y))
	deco.box("park_rubber", Vector3(r.position.x + 8.0, G + 0.014, r.position.y + 5.2), Vector3(4.0, 0.016, 5.5))
	deco.box("park_rubber_red", Vector3(r.end.x - 2.2, G + 0.014, r.position.y + 5.8), Vector3(3.5, 0.016, 7.5))
	# Low railing along the lane, with a gap.
	for seg in [[r.position.x + 0.3, r.get_center().x - 1.5], [r.get_center().x + 1.5, r.end.x - 0.3]]:
		furn.box("cage_green", Vector3((seg[0] + seg[1]) * 0.5, G + 0.45, r.position.y + 0.2), Vector3(seg[1] - seg[0], 0.9, 0.06))
	# The banyan
	var tc := Vector3(r.get_center().x + 2.0, G, r.get_center().y + 2.0)
	furn.solid_box("bark", tc + Vector3(0, 1.5, 0), Vector3(0.9, 3.0, 0.9))
	street.part("banyan", Transform3D(Basis(Vector3.UP, 0.6) * Basis.from_scale(Vector3(1.25, 1.12, 1.25)), tc), Color.WHITE, 0.3)
	for k in 5:
		street.part("bush", Transform3D(Basis.IDENTITY, Vector3(r.position.x + 1.4 + k * 1.5, G, r.position.y + 0.75)), Color.WHITE, 0.4)
	# Benches, exercise machines, a slide.
	for b in [Vector3(r.position.x + 5.0, G, r.end.y - 1.0), Vector3(r.position.x + 11.0, G, r.end.y - 1.0)]:
		furn.solid_box("wood_light", b + Vector3(0, 0.23, 0), Vector3(1.8, 0.46, 0.5))
		street.part("park_bench", Transform3D(Basis(Vector3.UP, PI), b), Color.WHITE, 0.5)
	for k in 2:
		street.part("play_machines", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(r.end.x - 2.0, G, r.position.y + 4.0 + k * 3.6)), Color.WHITE, 0.45)
	furn.solid_box("yellow_paint", Vector3(r.position.x + 8.0, G + 0.7, r.position.y + 5.0), Vector3(0.7, 0.08, 2.6), Basis(Vector3.RIGHT, 0.55))
	street.part("play_slide", Transform3D(Basis.IDENTITY, Vector3(r.position.x + 8.0, G, r.position.y + 5.0)), Color.WHITE, 0.45)
	# The Earth God's shrine (福德正神), facing east into the park.
	var s := Vector3(r.position.x + 0.9, G, 169.0)
	furn.solid_box("concrete", s + Vector3(0, 0.35, 0), Vector3(1.3, 0.7, 1.4))
	furn.solid_box("concrete", s + Vector3(0, 1.25, 0), Vector3(1.1, 1.1, 1.2))
	street.part("shrine_lane", Transform3D(Basis(Vector3.UP, PI * 0.5), s), Color.WHITE, 0.25)
	street.part("offering_table", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.6, 0.62, 0.55)), s + Vector3(1.25, 0, 0)), Color.WHITE, 0.3)
	for z in [-1.35, 1.35]:
		street.part("tree_pot", Transform3D(Basis(Vector3.UP, z), s + Vector3(0.3, 0, z)), Color.WHITE, 0.3)


## Xinyi Anhe station's exit 2: a glass-roofed enclosure over the stairs down, its shutter down; a blue
## pylon; YouBikes in their rack.
func _plaza() -> void:
	var r := PLAZA
	deco.set_material("plaza_slabs", StreetKit.room_tiles(Color(0.40, 0.395, 0.38), 0.6, Color(0.21, 0.205, 0.195), 1.0, 0.12))
	for pr in _around(r, MrtStation.ESC_SHAFT):
		deco.box("plaza_slabs", Vector3(pr.get_center().x, G + 0.006, pr.get_center().y), Vector3(pr.size.x, 0.012, pr.size.y))
	# The enclosure: glass in steel frames on a plinth of granite, a broad flat roof; the open side has the shutter.
	var e := EXIT
	var sh := MrtStation.ESC_SHAFT
	var h := 3.0
	var yb := G - 0.05
	# The walls stand 5 cm back from the opening: their inner faces clear of the pavement's cut edge.
	for w : Array in [[Vector3(e.position.x + 0.05, 0, e.get_center().y), Vector3(0.2, 0, e.size.y)], [Vector3(e.end.x - 0.05, 0, e.get_center().y), Vector3(0.2, 0, e.size.y)], [Vector3(sh.get_center().x, 0, e.end.y - 0.05), Vector3(sh.size.x + 0.1, 0, 0.2)]]:
		var c : Vector3 = w[0]
		var size : Vector3 = w[1]
		shell.solid_box("steel_brushed", c + Vector3.UP * (yb + G + h) * 0.5, size + Vector3.UP * (G + h - yb))
		street.walls.box(street._m("panel_grey"), c + Vector3.UP * (yb + G + 0.95) * 0.5, size + Vector3.UP * (G + 0.95 - yb))
		var long := maxf(size.x, size.z)
		var along := Vector3.RIGHT if size.x > size.z else Vector3.BACK
		var thin := Vector3(0.012, 0, 0.012) + along * (long - 0.02)
		deco.box("glass_clear", c + Vector3.UP * (G + 0.95 + (h - 0.95) * 0.5), thin + Vector3.UP * (h - 0.95))
		var n := roundi(long / 1.9)
		for k in n + 1:
			deco.box("steel_brushed", c + along * (long * (float(k) / n - 0.5) * 0.985) + Vector3.UP * (G + 0.95 + (h - 0.95) * 0.5), Vector3(0.07, h - 0.95, 0.07))
		for y : float in [0.97, 2.1, h - 0.06]:
			deco.box("steel_brushed", c + Vector3.UP * (G + y), Vector3(0.09, 0.07, 0.09) + along * (long - 0.09))
	shell.solid_box("steel_brushed", Vector3(e.get_center().x, G + h + 0.05, e.get_center().y), Vector3(e.size.x + 0.4, 0.1, e.size.y + 0.4))
	street._box(Transform3D.IDENTITY, "panel_white", Vector3(e.position.x - 0.5, G + h + 0.02, e.position.y + 0.02), Vector3(e.end.x + 0.5, G + h + 0.26, e.end.y + 0.3))
	deco.box("black_metal", Vector3(e.get_center().x, G + h - 0.15, e.position.y + 0.2), Vector3(sh.size.x, 0.3, 0.4))   # the shutter's box
	_exit_shutter()
	furn.solid_box("mrt_blue", Vector3(r.position.x + 1.2, G + 1.8, r.position.y + 2.0), Vector3(0.6, 3.6, 0.4))
	street.part("metro_totem", Transform3D(Basis.IDENTITY, Vector3(r.position.x + 1.2, G, r.position.y + 2.0)), Color.WHITE, 0.3)
	for k in 6:   # city bicycles for hire
		var b := Vector3(r.position.x + 1.75, G, r.position.y + 8.0 + k * 1.2)
		furn.solid_box("youbike", b + Vector3(0.1, 0.55, 0), Vector3(1.9, 1.1, 0.3))
		if k != 3:
			street.part("bike_share", Transform3D(Basis(Vector3.UP, PI), b), Color(0.93, 0.52, 0.05), 0.35)
	# Along the back: a hedge in its bed, a bench, a bin of bags nobody fetched.
	street._box(Transform3D.IDENTITY, "panel_grey", Vector3(r.position.x + 5.2, G, r.end.y - 1.1), Vector3(r.end.x - 0.6, G + 0.42, r.end.y - 0.25))
	furn.solid_box("granite_dark", Vector3((r.position.x + r.end.x) * 0.5 + 2.3, G + 0.6, r.end.y - 0.68), Vector3(r.size.x - 5.8, 1.2, 0.85))
	for k in 10:
		street.part("hedge" if k % 4 != 2 else "bush", Transform3D(Basis(Vector3.UP, 0.12 * (k % 3 - 1)) * Basis.from_scale(Vector3(0.62, 0.62, 0.62)), Vector3(r.position.x + 5.9 + k * 1.22, G + 0.36, r.end.y - 0.68)), Color.WHITE, 0.35)
	street.part("park_bench", Transform3D(Basis(Vector3.UP, PI), Vector3(r.get_center().x, G, r.end.y - 2.0)), Color.WHITE, 0.4)
	furn.solid_box("wood_light", Vector3(r.get_center().x, G + 0.23, r.end.y - 2.0), Vector3(2.0, 0.46, 0.5))
	street.part("bags", Transform3D(Basis(Vector3.UP, 0.7), Vector3(r.position.x + 0.9, G, r.end.y - 1.0)), Color.WHITE, 0.5)


## Scooters along the fronts, a few cars, fallen scooters, rubbish, mirrors, lamp posts, potted plants.
func _lane_dressing() -> void:
	# Mostly white, grey and black, as they are
	var cols := ["car_paint_white", "black_metal", "car_paint_silver", "car_paint_white", "car_paint_blue", "black_metal", "car_paint_silver", "car_paint_red", "car_paint_white", "black_metal"]
	var parked := []
	# Each scooter row runs along a row of plots: kept clear of the shop doors and the walk-ups' gates.
	for row in [[148.9, 1, LANE.position.x + 1.0, LANE.end.x - 1.0], [157.1, 2, -626.0, LANE.end.x - 1.0], [102.0, 0, AREA.position.x + 1.0, PLAZA.position.x - 1.0]]:
		var z : float = row[0]
		var x : float = row[2]
		var clear : Array[Vector2] = []
		if row[1] == 2:
			clear.append(Vector2(RIDER.x - 1.5, RIDER.x + 1.5))
		for pv in ROWS[row[1]][3]:
			var kind : String = pv[4]
			if kind == "gate":
				clear.append(Vector2(pv[0] + 0.9, pv[0] + 3.1))
			elif kind == "walkup":
				clear.append(Vector2(pv[0] + 0.2, pv[0] + 3.0))
			elif kind not in ["closed", "plain"]:
				clear.append(Vector2(pv[0] - 0.5, pv[1] + 0.5))
			var fr : Array = _fronts.get(Vector2(pv[0], ROWS[row[1]][0]), [false, 0.0])
			if fr[0]:   # an arcade's pillars
				for px : float in [pv[0] + 0.22, (pv[0] + pv[1]) * 0.5, pv[1] - 0.22]:
					clear.append(Vector2(px - 0.28, px + 0.28))
		while x < row[3]:
			var skip := false
			for cr in clear:
				if x > cr.x - 0.4 and x < cr.y + 0.4:
					skip = true
			for al in ALLEYS:
				if x > (al as Rect2).position.x - 1.0 and x < (al as Rect2).end.x + 1.0:
					skip = true
			if absf(x - (-640.0)) < 0.8 or absf(x - (-590.0)) < 0.8 or _rand(Vector3(x, 0, z), 9) < 0.2:
				skip = true
			if !skip:
				var c : String = cols[int(_rand(Vector3(x, 1, z), 5) * 60.0) % cols.size()]
				var b := Basis(Vector3.UP, (_rand(Vector3(x, 2, z), 6) - 0.5) * 0.3)
				furn.solid_box(c, Vector3(x, G + 0.45, z), Vector3(0.6, 0.7, 1.7), b)
				parked.append([Transform3D(b, Vector3(x, G, z)), c])
				scooters += 1
			x += 0.85
	VehicleModels.scooters(self, parked)
	for cv in [[Vector3(-629.0, G, 154.9), "car_paint_silver"], [Vector3(-576.0, G, 154.9), "car_paint_white"], [Vector3(-676.0, G, 154.9), "car_paint_blue"]]:
		var p : Vector3 = cv[0]
		VehicleModels.leave_searched(self, furn, VehicleModels.along_x(p), cv[1], CONTAINERS, _boots)
	var fallen := []
	for k in 4:   # fallen scooters in the lane
		var fb := Basis(Vector3.UP, 0.9 * k) * Basis(Vector3.FORWARD, 1.36)
		var at := Vector3(-680.0 + k * 33.0, G, 151.6 + (k % 2) * 1.6)
		furn.solid_box(cols[k], at + Vector3(0, 0.3, 0), Vector3(1.1, 0.6, 1.7), Basis(Vector3.UP, 0.9 * k))
		fallen.append([Transform3D(fb, at + Vector3(0, 0.30, 0)), cols[k]])
	VehicleModels.scooters(self, fallen, "Fallen")
	for m in [[Vector3(-646.3, G, 157.0), Vector3(1, 0, -1)], [Vector3(-595.7, G, 149.0), Vector3(-1, 0, 1)]]:
		var b : Vector3 = m[0]
		var dir : Vector3 = (m[1] as Vector3).normalized()
		deco.cylinder("mirror_pole", b, 0.04, 0.04, 2.6, 8)
		var mb := Basis(Vector3.UP, atan2(dir.x, dir.z))   # the face looks along dir
		deco.box("mirror_pole", b + Vector3(0, 2.75, 0), Vector3(0.72, 0.72, 0.05), mb)
		deco.box("mirror", b + Vector3(0, 2.75, 0) + dir * 0.03, Vector3(0.62, 0.62, 0.02), mb)
	# Power poles between the scooters and the lane's edge, their cables over it (WP-208)
	street.power_line([Vector3(-690.5, G, 157.0), Vector3(-662.6, G, 157.0), Vector3(-627.4, G, 157.0), Vector3(-601.2, G, 157.0), Vector3(-573.8, G, 157.0), Vector3(-548.5, G, 157.0)], Vector3.RIGHT, Vector2(8.4, 1.4))
	street.power_line([Vector3(-649.74, G, 102.0), Vector3(-649.74, G, 126.0), Vector3(-649.74, G, 148.6)], Vector3.BACK, Vector2(3.6, 0.4))
#endregion


#region Stage 2: the parking garage and the walk-up
## 安和立體停車場: four decks (ground, two covered, the roof) joined by car ramps that alternate sides: the
## west ramp from the ground to 2F, the east one to 3F, the west again to the roof. Each ramp rises through
## a hole in the deck above, railed on the deck; under each ramp the space is filled in steps (a low
## walkable pocket under a ramp breaks the bake, D-114). A full wall to the west and south; parapets and
## columns on the lane and park sides. Cars in two rows down the middle; the attendant's booth by the
## entrance; on 3F a camp someone held and lost (its barricade broken, its people turned).
func _garage() -> void:
	var g := GARAGE
	var x0 := g.position.x
	var x1 := g.end.x
	var z0 := g.position.y
	var z1 := g.end.y
	# The ground deck's floor and its walls (sunk 5 cm under the floor's overlay).
	deco.box("concrete_dark", Vector3(g.get_center().x, G + 0.006, g.get_center().y), Vector3(g.size.x - 0.6, 0.012, g.size.y - 0.6))
	var h0 := deck(1) - SLAB
	var yb := G - 0.05
	shell.box("concrete", Vector3(x0 + 0.15, (yb + h0) * 0.5, g.get_center().y), Vector3(0.3, h0 - yb, g.size.y))      # west
	shell.box("concrete", Vector3((x0 + 0.3 + x1) * 0.5, (yb + h0) * 0.5, z1 - 0.15), Vector3(g.size.x - 0.3, h0 - yb, 0.3))  # south
	shell.box("concrete", Vector3(x1 - 0.15, (yb + h0) * 0.5, g.get_center().y), Vector3(0.3, h0 - yb, g.size.y - 0.6))  # east (the alley side)
	for k in 5:   # vents in the east wall
		deco.box("black_metal", Vector3(x1 + 0.006, G + 2.0, z0 + 8.0 + k * 8.5), Vector3(0.012, 0.6, 2.4))
	# North wall on the lane: the car entrance (6 m) and a door for people.
	var north := [[x0 + 0.3, GARAGE_DOOR.x], [GARAGE_DOOR.y, GARAGE_ENTRY.x], [GARAGE_ENTRY.y, x1]]
	for seg in north:
		shell.box("concrete", Vector3((seg[0] + seg[1]) * 0.5, (yb + h0) * 0.5, z0 + 0.15), Vector3(seg[1] - seg[0], h0 - yb, 0.3))
	shell.box("concrete", Vector3((GARAGE_ENTRY.x + GARAGE_ENTRY.y) * 0.5, (G + 2.6 + h0) * 0.5, z0 + 0.15), Vector3(GARAGE_ENTRY.y - GARAGE_ENTRY.x, h0 - G - 2.6, 0.3))
	shell.box("concrete", Vector3((GARAGE_DOOR.x + GARAGE_DOOR.y) * 0.5, (G + 2.4 + h0) * 0.5, z0 + 0.15), Vector3(GARAGE_DOOR.y - GARAGE_DOOR.x, h0 - G - 2.4, 0.3))
	deco.box("yellow_paint", Vector3((GARAGE_ENTRY.x + GARAGE_ENTRY.y) * 0.5, G + 2.45, z0 - 0.006), Vector3(GARAGE_ENTRY.y - GARAGE_ENTRY.x, 0.3, 0.012))   # height bar
	# The barrier arm, broken: the post by the booth, the arm on the ground.
	furn.box("yellow_paint", Vector3(GARAGE_ENTRY.x - 0.5, G + 0.5, z0 + 1.0), Vector3(0.35, 1.0, 0.35))
	deco.box("white_paint", Vector3(GARAGE_ENTRY.x + 2.6, G + 0.05, z0 + 2.2), Vector3(4.2, 0.08, 0.08), Basis(Vector3.UP, 0.25))
	_booth()

	# The decks above, their railings, parapets; columns between the decks.
	for k in range(1, DECKS):
		var y := deck(k)
		var hole : Rect2 = RAMPS[k - 1][0]
		_slab(y, hole)
		var top := y + (1.2 if k == DECKS - 1 else 1.1)
		var h_wall := (deck(k + 1) - SLAB) if k < DECKS - 1 else top
		shell.box("concrete", Vector3(x0 + 0.15, (y + h_wall) * 0.5, g.get_center().y), Vector3(0.3, h_wall - y, g.size.y))   # west: full height
		shell.box("concrete", Vector3((x0 + 0.3 + x1) * 0.5, (y + h_wall) * 0.5, z1 - 0.15), Vector3(g.size.x - 0.3, h_wall - y, 0.3))   # south
		shell.box("concrete", Vector3((x0 + 0.3 + x1) * 0.5, (y + top) * 0.5, z0 + 0.15), Vector3(g.size.x - 0.3, top - y, 0.3))   # north parapet
		shell.box("concrete", Vector3(x1 - 0.15, (y + top) * 0.5, g.get_center().y), Vector3(0.3, top - y, g.size.y - 0.6))   # east parapet
		deco.box("yellow_paint", Vector3(g.get_center().x, top - 0.1, z0 - 0.006), Vector3(g.size.x - 0.6, 0.2, 0.012))
		# Railings round the hole the ramp comes up through: its long inner side and its low end.
		var low_z : float = RAMPS[k - 1][1]
		var inner_x := hole.end.x if hole.position.x < g.get_center().x else hole.position.x
		var rx := inner_x + (0.1 if inner_x == hole.end.x else -0.1)
		shell.box("concrete", Vector3(rx, y + 0.55, hole.get_center().y), Vector3(0.2, 1.1, hole.size.y))
		shell.box("concrete", Vector3(hole.get_center().x, y + 0.55, low_z + (-0.1 if low_z == hole.position.y else 0.1)), Vector3(hole.size.x, 1.1, 0.2))
	for k in DECKS - 1:   # columns
		var y0 := deck(k) + (-0.05 if k == 0 else 0.0)
		var y1 := deck(k + 1) - SLAB
		for cx in COLUMN_X:
			for cz in COLUMN_Z:
				shell.box("concrete", Vector3(cx, (y0 + y1) * 0.5, cz), Vector3(0.6, y1 - y0, 0.6))
				deco.box(DECK_PAINT[k % DECK_PAINT.size()], Vector3(cx, deck(k) + 1.55, cz), Vector3(0.612, 0.5, 0.612))   # the floor's colour round it
				for sx in [-1.0, 1.0]:   # yellow and black guards on its corners
					for sz in [-1.0, 1.0]:
						for b in 5:
							deco.box("yellow_paint" if b % 2 == 0 else "rubber", Vector3(cx + sx * 0.265, deck(k) + 0.12 + b * 0.2, cz + sz * 0.265), Vector3(0.1, 0.2, 0.1))
		if k > 0:   # the open faces' columns
			for cx in [-684.4, -672.0, -659.0, x1 - 0.3]:
				shell.box("concrete", Vector3(cx, (y0 + y1) * 0.5, z0 + 0.3), Vector3(0.5, y1 - y0, 0.5))
			for cz in COLUMN_Z:
				shell.box("concrete", Vector3(x1 - 0.3, (y0 + y1) * 0.5, cz), Vector3(0.5, y1 - y0, 0.5))
	# The ramps.
	for k in RAMPS.size():
		var r : Rect2 = RAMPS[k][0]
		var low_z : float = RAMPS[k][1]
		var high_z := r.end.y if low_z == r.position.y else r.position.y
		_ramp(r, low_z, high_z, deck(k), deck(k + 1))
	# Bays and cars on every deck; lamp posts on the roof.
	for k in DECKS:
		var y := deck(k)
		if k < DECKS - 1:   # tube lights and the fire main under the deck above
			var under := deck(k + 1) - SLAB
			for i in 6:
				for x in [-680.4, -663.2]:   # over the lanes on both sides
					street.part("troffer", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(1.0, 1.0, 0.36)), Vector3(x, under - 0.02, CAR_Z0 + i * 7.0)), Color.WHITE, -0.6)
				street.part("mrt_pipe", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(-679.2, under, CAR_Z0 + 2.0 + i * 6.0)), Color.WHITE, -0.6)
		var lift := 0.0 if k > 0 else 0.012
		for row in [[-674.6, -1.0], [-669.4, 1.0]]:
			for i in CAR_SLOTS + 1:
				deco.box("road_marking", Vector3(row[0], y + lift + 0.008, CAR_Z0 + CAR_STEP * i - CAR_STEP * 0.5), Vector3(4.8, 0.004, 0.1))
			for i in CAR_SLOTS:
				var cz := CAR_Z0 + CAR_STEP * i
				var at := Vector3(row[0], y, cz)
				var forced := false
				for c in CONTAINERS:
					if c[1] == "car_boot" and Vector2(c[2].x, c[2].z).distance_to(Vector2(at.x + row[1] * 2.6, at.z)) < 0.5 and absf(c[2].y - y) < 0.5:
						forced = true
				if forced or _rand(at, 11) < (0.65 if k < DECKS - 1 else 0.3):
					_car(at, row[1], CAR_COLS[int(_rand(at, 12) * 60.0) % CAR_COLS.size()])
	for p in [Vector3(-684.4, deck(DECKS - 1), 175.0), Vector3(-659.0, deck(DECKS - 1), 199.0), Vector3(-672.0, deck(DECKS - 1), 162.5)]:
		furn.box("black_metal", p + Vector3(0, 2.5, 0), Vector3(0.16, 5.0, 0.16))
		deco.box("white_paint", p + Vector3(0, 4.95, 0), Vector3(0.6, 0.08, 0.3))
	_camp()


## A deck's slab (2F up), round the hole its ramp comes up through.
func _slab(y: float, hole: Rect2) -> void:
	var g := GARAGE
	var c := y - SLAB * 0.5
	shell.box("concrete", Vector3(g.get_center().x, c, (g.position.y + hole.position.y) * 0.5), Vector3(g.size.x, SLAB, hole.position.y - g.position.y))
	shell.box("concrete", Vector3(g.get_center().x, c, (hole.end.y + g.end.y) * 0.5), Vector3(g.size.x, SLAB, g.end.y - hole.end.y))
	for xs in [Vector2(g.position.x, hole.position.x), Vector2(hole.end.x, g.end.x)]:
		if xs.y - xs.x > 0.01:
			shell.box("concrete", Vector3((xs.x + xs.y) * 0.5, c, hole.get_center().y), Vector3(xs.y - xs.x, SLAB, hole.size.y))


## A car ramp over [param r] from [param y_low] at [param low_z] to [param y_high] at [param high_z]: the
## sloping slab, a kerb wall on its open side, and the space under it filled in steps.
func _ramp(r: Rect2, low_z: float, high_z: float, y_low: float, y_high: float) -> void:
	var s := signf(high_z - low_z)
	var run := absf(high_z - low_z)
	var rise := y_high - y_low
	var a := -atan2(rise, run) * s
	var b := Basis(Vector3.RIGHT, a)
	var n := b * Vector3.UP
	var mid := Vector3(r.get_center().x, (y_low + y_high) * 0.5, (low_z + high_z) * 0.5)
	var length := sqrt(run * run + rise * rise)
	shell.box("concrete_dark", mid - n * 0.15, Vector3(r.size.x, 0.3, length), b)
	# The kerb wall on the open side (the side away from the garage's outer wall).
	var open_x := r.end.x - 0.1 if r.get_center().x < GARAGE.get_center().x else r.position.x + 0.1
	shell.box("concrete", Vector3(open_x, mid.y, mid.z) + n * 0.5, Vector3(0.2, 1.0, length), b)
	var steps := 6
	for i in range(1, steps):
		var za := low_z + s * run * i / steps
		var zb := low_z + s * run * (i + 1) / steps
		var top := y_low + rise * i / steps - 0.35
		var bottom := y_low - (0.05 if y_low < G + 0.5 else 0.0)
		if top > bottom + 0.05:
			shell.box("concrete", Vector3(r.get_center().x, (bottom + top) * 0.5, (za + zb) * 0.5), Vector3(r.size.x, top - bottom, absf(zb - za)))
	for i in 3:   # arrows up the ramp
		var t := (i + 1) / 4.0
		var p := Vector3(r.get_center().x, y_low + rise * t, low_z + s * run * t) + n * 0.008
		deco.box("road_marking", p, Vector3(0.25, 0.004, 1.6), b)
		for sx in [-1.0, 1.0]:
			deco.box("road_marking", p + b * Vector3(sx * 0.3, 0, s * 0.6), Vector3(0.12, 0.004, 0.8), b * Basis(Vector3.UP, sx * s * 0.7))


func _car(at: Vector3, back: float, col: String) -> void:
	VehicleModels.leave_searched(self, furn, VehicleModels.along_x(at, 0.0, back > 0.0), col, CONTAINERS, _boots)
	garage_cars += 1


## The attendant's booth inside the entrance: glazed towards the cars, a door on its south side.
func _booth() -> void:
	var b := BOOTH
	var y0 := G - 0.05
	var y1 := G + 2.4
	shell.set_material("booth_wall", StreetKit.wall_material("paint_white", y1, 3.0, G))
	shell.box("booth_wall", Vector3(b.position.x + 0.05, (y0 + y1) * 0.5, b.get_center().y), Vector3(0.1, y1 - y0, b.size.y))   # west
	shell.box("booth_wall", Vector3(b.end.x - 0.05, (y0 + G + 1.0) * 0.5, b.get_center().y), Vector3(0.1, G + 1.0 - y0, b.size.y))   # east, low
	shell.box("glass_clear", Vector3(b.end.x - 0.05, G + 1.7, b.get_center().y), Vector3(0.06, 1.4, b.size.y))
	shell.box("booth_wall", Vector3(b.get_center().x, (y0 + y1) * 0.5, b.position.y + 0.05), Vector3(b.size.x - 0.2, y1 - y0, 0.1))   # north
	shell.box("booth_wall", Vector3(b.position.x + 0.6, (y0 + y1) * 0.5, b.end.y - 0.05), Vector3(1.0, y1 - y0, 0.1))   # south, the door beside it
	shell.box("booth_wall", Vector3(b.end.x - 0.6, (y0 + y1) * 0.5, b.end.y - 0.05), Vector3(1.0, y1 - y0, 0.1))
	shell.box("booth_wall", Vector3(b.get_center().x, y1 + 0.05, b.get_center().y), Vector3(b.size.x + 0.2, 0.1, b.size.y + 0.2))
	deco.box("terrazzo", Vector3(b.get_center().x, G + 0.02, b.get_center().y), Vector3(b.size.x - 0.2, 0.012, b.size.y - 0.2))
	furn.solid_box("wood_light", Vector3(b.end.x - 0.45, G + 0.8, b.get_center().y), Vector3(0.6, 0.05, b.size.y - 0.4))
	street.part("office_chair", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.4), Vector3(b.end.x - 1.25, G + 0.026, b.get_center().y - 0.1)), Color.WHITE, -0.5)
	street.part("calendar", Transform3D(Basis.IDENTITY, Vector3(b.get_center().x - 0.4, G + 1.55, b.position.y + 0.115)), Color.WHITE, -0.4)
	street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(b.position.x + 0.115, G + 1.5, b.get_center().y - 0.2)), Color.WHITE, -0.4)
	street.part("litter_paper", Transform3D(Basis(Vector3.UP, 1.1), Vector3(b.get_center().x, G + 0.032, b.get_center().y + 0.4)), Color.WHITE, -0.4)
	street.part("terminal_kvm", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(b.end.x - 0.42, G + 0.01, b.get_center().y)), Color.WHITE, -0.5)


## On 3F, the south-west corner: a camp behind a ring of cars and pallets, broken on the ramp side;
## mattresses, a tent, a stove, water, and a sign painted on the wall.
func _camp() -> void:
	var y := deck(2)
	var c := CAMP
	for m in [Vector3(c.position.x + 1.5, y, c.position.y + 6.5), Vector3(c.position.x + 1.5, y, c.position.y + 8.6)]:
		furn.solid_box("cloth_mid", m + Vector3(0, 0.1, 0), Vector3(1.9, 0.2, 0.9))
		street.part("mattress", Transform3D(Basis(Vector3.UP, 0.05), m), Color(0.42, 0.13, 0.10) if m.z < c.position.y + 7.0 else Color(0.20, 0.26, 0.34), -0.6)
	var t := Vector3(c.position.x + 6.0, y, c.end.y - 1.8)   # the tent
	street.part("tent_dome", Transform3D(Basis(Vector3.UP, PI), t), Color.WHITE, -0.4)
	furn.solid_box("black_metal", Vector3(c.position.x + 4.0, y + 0.25, c.position.y + 4.0), Vector3(0.5, 0.5, 0.5))   # the stove on a crate
	street.part("camp_stove", Transform3D(Basis(Vector3.UP, 0.7), Vector3(c.position.x + 4.0, y, c.position.y + 4.0)), Color.WHITE, -0.4)
	street.part("stools", Transform3D(Basis(Vector3.UP, 0.4), Vector3(c.position.x + 3.6, y, c.position.y + 5.1)), Color.WHITE, -0.4)
	street.part("water_jugs", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(c.position.x + 0.5, y, c.position.y + 4.2)), Color.WHITE, -0.3)
	for k in 6:   # water bottles
		deco.cylinder("glass_clear", Vector3(c.position.x + 0.5 + (k % 3) * 0.2, y, c.position.y + 3.0 + (k / 3) * 0.2), 0.05, 0.05, 0.3, 8)
	for k in 4:   # pallets, knocked over towards the ramp
		furn.solid_box("wood_light", Vector3(c.end.x - 0.6, y + 0.6, c.position.y + 1.0 + k * 1.4), Vector3(0.15, 1.2, 1.2), Basis(Vector3.FORWARD, 0.3 * (k % 2)))
		street.part("pallet", Transform3D(Basis(Vector3.FORWARD, 0.3 * (k % 2)) * Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(1.0, 0.16, 1.15)), Vector3(c.end.x - 0.52, y + 0.6, c.position.y + 1.0 + k * 1.4)), Color.WHITE, -0.5)


## Lane 78 No. 9, four storeys: its iron gate open, the stair up through the middle to a hut on the
## roof. Flights of 2 m either side of a wall, landings front and back (the hospital's core, D-114); flat
## doors locked on every landing; the space under the ground floor's second flight filled; windows on the
## lane at each landing. On the roof: parapets, plants, a tin-roofed shelter, the water tank.
## [param s]: its stair; any other than [constant STAIR] ends at the top floor's landing, before the door of Auntie Fang (WP-215): no hut, no studio.
func _walkup(x0: float, x1: float, n: int, face: float, back: float, mat: String, s := STAIR) -> void:
	var hut := s == STAIR
	var gate := Vector2(s.position.x + 0.2, s.position.x + 2.4)
	var way := STUDIO_DOOR if hut else FANG_DOOR
	var lv := walkup_levels(n)
	var roof : float = lv[lv.size() - 1]
	var top := roof - 0.9
	# The block, solid round the stair.
	for r in [Rect2(x0, face, s.position.x - x0, back - face), Rect2(s.position.x, s.end.y, s.size.x, back - s.end.y)]:
		_solid(r, mat, G, roof)
	if hut:
		_studio(Rect2(s.end.x, face, x1 - s.end.x, back - face), mat, lv)   # east of the stair: Lulu's studio on top (WP-076)
	else:
		_fang(Rect2(s.end.x, face, x1 - s.end.x, back - face), mat, lv)
	# Paint lining the stairwell, cream over a green dado (the block shows its facade's tiles otherwise).
	shell.set_material("stair_wall", StreetKit.wall_material("indoor_school", GF, ST, G))
	var lined := roof if hut else top   # (under the roof's slab)
	for lr in [Rect2(s.position.x, s.position.y, 0.05, s.size.y), Rect2(s.end.x - 0.05, way.y, 0.05, s.end.y - way.y),
			Rect2(s.end.x - 0.05, s.position.y, 0.05, way.x - s.position.y), Rect2(s.position.x + 0.05, s.end.y - 0.05, s.size.x - 0.1, 0.05)]:
		shell.box("stair_wall", Vector3(lr.get_center().x, (G + lined) * 0.5, lr.get_center().y), Vector3(lr.size.x, lined - G, lr.size.y))
	var sd : float = lv[lv.size() - 2]   # by the studio's door: below it and above it
	for yy in [Vector2(G, sd), Vector2(sd + (2.4 if hut else 2.1), lined)]:
		shell.box("stair_wall", Vector3(s.end.x - 0.025, (yy.x + yy.y) * 0.5, (way.x + way.y) * 0.5), Vector3(0.05, yy.y - yy.x, way.y - way.x))
	# The front wall: the gate on the ground, a window at each landing.
	var fw := Rect2(s.position.x, face, s.size.x, s.position.y - face)
	_wall_with_hole(fw, "xs_plaster", G - 0.05, GF, gate, G - 0.05, G + 2.4)
	for k in range(1, lv.size() - 1):
		var y0 : float = lv[k]
		var y1 : float = lv[k + 1] if k + 1 < lv.size() - 1 else top
		_wall_with_hole(fw, mat, y0, y1, Vector2(s.position.x + 2.2, s.position.x + 3.6), y0 + 1.0, y0 + 2.1)
		for b in 6:
			deco.box("black_metal", Vector3(s.position.x + 2.3 + b * 0.24, y0 + 1.55, face - 0.05), Vector3(0.025, 1.1, 0.025))
	shell.box("concrete", Vector3(fw.get_center().x, (top + roof) * 0.5, fw.get_center().y), Vector3(fw.size.x, roof - top, fw.size.y))
	# Landings and flights.
	var fl := s.position.y + 2.3   # the flights' front ends
	var bl := fl + 6.0             # their back ends
	var ax := s.position.x + 1.0
	var bx := s.end.x - 1.0
	for k in lv.size() - (1 if hut else 2):
		var y0 : float = lv[k]
		var y1 : float = lv[k + 1]
		var mid := (y0 + y1) * 0.5
		InteriorKit.flight(geo, deco, "terrazzo", Vector3(ax, y0, fl), Vector3(ax, mid, bl), 2.0, 11)
		InteriorKit.flight(geo, deco, "terrazzo", Vector3(bx, mid, bl), Vector3(bx, y1, fl), 2.0, 11)
		if k == 0:   # the ground's back landing, solid; and under the second flight
			shell.box("terrazzo", Vector3(s.get_center().x, (G - 0.05 + mid) * 0.5, (bl + s.end.y) * 0.5), Vector3(s.size.x, mid - G + 0.05, s.end.y - bl))
			shell.box("concrete", Vector3(bx, (G - 0.05 + mid) * 0.5, (fl + bl) * 0.5), Vector3(2.0, mid - G + 0.05, bl - fl))
		else:
			shell.box("terrazzo", Vector3(s.get_center().x, mid - 0.1, (bl + s.end.y) * 0.5), Vector3(s.size.x, 0.2, s.end.y - bl))
		shell.box("terrazzo", Vector3(s.get_center().x, y1 - 0.1, (s.position.y + fl) * 0.5), Vector3(s.size.x, 0.2, fl - s.position.y))
		shell.box("stair_wall", Vector3((ax + bx) * 0.5, (y0 + y1 - InteriorKit.TOP_GAP) * 0.5, (fl + bl) * 0.5), Vector3(0.4, y1 - InteriorKit.TOP_GAP - y0, bl - fl))
		if k + 1 < lv.size() - 2:   # the flat doors on the next landing, locked (the top one is the studio's, open)
			var dy := y1
			var mz := (s.position.y + fl) * 0.5
			street.part("door_steel", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s.end.x - 0.055, dy, mz - 0.5)), [Color(0.36, 0.10, 0.08), Color(0.20, 0.24, 0.26), Color(0.16, 0.28, 0.24)][k % 3], -0.5)
			deco.box("fabric_red", Vector3(s.end.x - 0.6, dy + 0.006, mz), Vector3(0.6, 0.012, 0.8))
			street.part("shoe_cabinet", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s.position.x + 0.24, dy + 0.01, mz)), Color.WHITE, -0.5)
			furn.solid_box("wood_light", Vector3(s.position.x + 0.24, dy + 0.5, mz), Vector3(0.36, 1.0, 1.0))
		for f in 2:   # a lamp over each landing
			street.part("lamp_room", Transform3D(Basis.IDENTITY, Vector3(s.get_center().x, (y1 - 0.205) if f == 0 else (mid - 0.205 if k > 0 else y1 - 0.205), (s.position.y + fl) * 0.5 if f == 0 else (bl + s.end.y) * 0.5)), Color.WHITE, -0.4)
	# Inside the front wall, over its windows' heights: the same paint.
	for k in range(1, lv.size() - 1):
		_wall_with_hole(Rect2(s.position.x + 0.05, s.position.y, s.size.x - 0.1, 0.012), "stair_wall", lv[k], lv[k + 1] if k + 1 < lv.size() - 1 else top, Vector2(s.position.x + 2.2, s.position.x + 3.6), lv[k] + 1.0, lv[k] + 2.1)
	# The hall: the gate swung open against the wall, the mailboxes, the meters.
	street.part("gate_steel", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s.position.x + 0.12, G + 0.01, s.position.y + 1.2)), Color.WHITE, 0.4)
	street.part("mailboxes", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s.end.x - 0.06, G + 1.05, s.position.y + 1.0)), Color.WHITE, -0.5)
	if !hut:   # the ceiling of the top landing, and the roof on it
		shell.box("concrete", Vector3(s.get_center().x, (top + roof) * 0.5, s.get_center().y), Vector3(s.size.x, roof - top, s.size.y))
		street.part("lamp_room", Transform3D(Basis.IDENTITY, Vector3(s.get_center().x, top - 0.005, (s.position.y + fl) * 0.5)), Color.WHITE, -0.4)
		furn.solid_box("black_metal", Vector3(ax, sd + 0.5, fl + 0.03), Vector3(2.0, 1.0, 0.04))   # where the next flight would go up
		for b in 9:
			deco.box("black_metal", Vector3(ax - 0.96 + b * 0.24, sd + 0.5, fl + 0.03), Vector3(0.02, 1.0, 0.02))
		deco.box("wood_dark", Vector3(ax, sd + 1.02, fl + 0.03), Vector3(2.0, 0.05, 0.06))
		return
	# The hut over the stair on the roof; its door east onto the roof.
	var hy := roof + 2.6
	shell.box("xs_plaster", Vector3(x0 + 0.2, (roof + hy) * 0.5, (face + s.end.y + 0.2) * 0.5), Vector3(0.4, hy - roof, s.end.y + 0.2 - face))
	shell.box("xs_plaster", Vector3((x0 + s.end.x + 0.3) * 0.5, (roof + hy) * 0.5, s.end.y + 0.1), Vector3(s.end.x + 0.3 - x0, hy - roof, 0.2))
	shell.box("xs_plaster", Vector3((x0 + s.end.x + 0.3) * 0.5, (roof + hy) * 0.5, face + 0.1), Vector3(s.end.x + 0.3 - x0, hy - roof, 0.2))
	var door := Vector2(face + 0.3, fl - 0.1)
	shell.box("xs_plaster", Vector3(s.end.x + 0.15, (roof + hy) * 0.5, (door.y + s.end.y) * 0.5), Vector3(0.3, hy - roof, s.end.y - door.y))
	shell.box("xs_plaster", Vector3(s.end.x + 0.15, (roof + 2.4 + hy) * 0.5, (door.x + door.y) * 0.5), Vector3(0.3, hy - roof - 2.4, door.y - door.x))
	shell.box("xs_plaster", Vector3(s.end.x + 0.15, (roof + hy) * 0.5, (face + 0.2 + door.x) * 0.5), Vector3(0.3, hy - roof, door.x - face - 0.2))
	shell.box("concrete", Vector3((x0 + s.end.x + 0.3) * 0.5, hy + 0.1, (face + s.end.y + 0.2) * 0.5), Vector3(s.end.x + 0.3 - x0, 0.2, s.end.y + 0.2 - face))
	deco.box("black_metal", Vector3(s.end.x + 0.33, roof + 1.2, door.x - 0.4), Vector3(0.04, 2.3, 0.9), Basis(Vector3.UP, 1.2))   # its door, open
	# Parapets where the roof meets the lane and the park; the neighbours' walls stand higher elsewhere.
	shell.box("concrete", Vector3((s.end.x + 0.3 + x1) * 0.5, roof + 0.5, face + 0.1), Vector3(x1 - s.end.x - 0.3, 1.0, 0.2))
	shell.box("concrete", Vector3(x0 + 0.1, roof + 0.5, (s.end.y + 0.2 + back) * 0.5), Vector3(0.2, 1.0, back - s.end.y - 0.2))
	# The shelter: four posts and a tin roof; plants along the parapet, laundry.
	var sh := ROOF_SHELTER
	for p in [sh.position, Vector2(sh.end.x, sh.position.y), Vector2(sh.position.x, sh.end.y), sh.end]:
		furn.box("black_metal", Vector3(p.x, roof + 1.15, p.y), Vector3(0.1, 2.3, 0.1))
	deco.box("corrugated_blue", Vector3(sh.get_center().x, roof + 2.35, sh.get_center().y), Vector3(sh.size.x + 0.4, 0.06, sh.size.y + 0.4), Basis(Vector3.RIGHT, 0.06))
	furn.solid_box("wood_light", Vector3(sh.get_center().x, roof + 0.38, sh.get_center().y + 1.0), Vector3(1.4, 0.76, 0.8))
	street.part("table_set", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(sh.get_center().x, roof + 0.01, sh.get_center().y + 1.0)), Color.WHITE, 0.4)
	for k in 6:
		var p := Vector3(s.end.x + 2.4 + k * 1.0, roof, face + 0.55)
		deco.cylinder("pot", p, 0.22, 0.27, 0.45, 10)
		T101Fit.leaves(deco, "foliage" if k % 2 == 0 else "foliage_dark", p + Vector3(0, 0.42, 0), 0.42, 0.7)
	deco.box("steel_brushed", Vector3(x0 + 3.0, roof + 1.8, 176.0), Vector3(0.02, 0.02, 6.0))
	for k in 2:
		street.part("wash_line", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x0 + 3.0, roof + 1.8, 174.6 + k * 2.5)), [Color(0.42, 0.13, 0.10), Color(0.24, 0.32, 0.38)][k], 0.4)


## A wall over [param r] from [param y0] to [param y1], with an opening across [param hx] from [param oy0] to [param oy1].
func _wall_with_hole(r: Rect2, mat: String, y0: float, y1: float, hx: Vector2, oy0: float, oy1: float) -> void:
	var zc := r.get_center().y
	var d := r.size.y
	if hx.x > r.position.x + 0.01:
		shell.box(mat, Vector3((r.position.x + hx.x) * 0.5, (y0 + y1) * 0.5, zc), Vector3(hx.x - r.position.x, y1 - y0, d))
	if r.end.x > hx.y + 0.01:
		shell.box(mat, Vector3((hx.y + r.end.x) * 0.5, (y0 + y1) * 0.5, zc), Vector3(r.end.x - hx.y, y1 - y0, d))
	if oy0 > y0 + 0.01:
		shell.box(mat, Vector3((hx.x + hx.y) * 0.5, (y0 + oy0) * 0.5, zc), Vector3(hx.y - hx.x, oy0 - y0, d))
	if y1 > oy1 + 0.01:
		shell.box(mat, Vector3((hx.x + hx.y) * 0.5, (oy1 + y1) * 0.5, zc), Vector3(hx.y - hx.x, y1 - oy1, d))


## A walk-up's solid block over [param r]: plaster on the ground floor, its facade's material above, the
## concrete roof slab.
func _solid(r: Rect2, mat: String, y0: float, roof: float) -> void:
	var c := r.get_center()
	shell.box("xs_plaster", Vector3(c.x, (y0 + GF) * 0.5, c.y), Vector3(r.size.x, GF - y0, r.size.y))
	shell.box(mat, Vector3(c.x, (GF + roof - 0.9) * 0.5, c.y), Vector3(r.size.x, roof - 0.9 - GF, r.size.y))
	shell.box("concrete", Vector3(c.x, roof - 0.45, c.y), Vector3(r.size.x, 0.9, r.size.y))


## Floor levels of the walk-up: the ground, each storey, the roof.
static func walkup_levels(n: int) -> Array:
	var lv := [G]
	for s in range(1, n):
		lv.append(GF + ST * (s - 1))
	lv.append(GF + ST * (n - 1) + 0.9)
	return lv


static func deck(k: int) -> float:
	return G + DECK_H * k
#endregion


#region Auntie Fang's (WP-215)
func _rider() -> void:
	var bike := Node3D.new()
	bike.name = "RiderScooter"
	add_child(bike)
	bike.transform = Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.10) * Basis(Vector3.BACK, 0.16), Vector3(RIDER.x, G + 0.335, RIDER.z))
	var body := MeshInstance3D.new()
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.10, 0.11, 0.12)
	body.mesh = TaipeiOutbreakDressing.scooter_mesh(paint)
	bike.add_child(body)
	for q : Array in [["rider_box", Vector3(0, 0.47, -0.80), 0.0], ["helmet_rider", Vector3(-0.27, 0.80, 0.42), 0.5], ["phone_mount", Vector3(-0.02, 0.81, 0.27), PI], ["phone_order", Vector3(-0.02, 0.81, 0.27), PI]]:
		var n := StreetKit.single(q[0], Color.WHITE, -0.3)
		n.position = q[1]
		n.rotation.y = q[2]
		bike.add_child(n)
		if q[0] == "phone_order":
			rider_phone = n
	var lit := OmniLight3D.new()
	lit.light_color = Color(0.80, 0.92, 1.0)
	lit.light_energy = 0.35
	lit.omni_range = 0.9
	lit.position = Vector3(0, 0.22, -0.14)
	rider_phone.add_child(lit)
	rider_mark = Marker3D.new()
	rider_mark.name = "RiderPhone"
	rider_mark.position = Vector3(-0.02, 0.98, 0.26)
	bike.add_child(rider_mark)
	furn.solid_box("rubber", Vector3(RIDER.x, G + 0.55, RIDER.z), Vector3(1.8, 1.1, 0.6))


## One room on the fifth floor of No. 21: a chair just inside the door, facing it; her stove under the window on the lane; the table laid for two.
## What is lit and what stands on the sill is the story's (SideOrder).
func _fang(r: Rect2, mat: String, lv: Array) -> void:
	var roof : float = lv[lv.size() - 1]
	var top := roof - 0.9
	var y0 : float = lv[lv.size() - 2]
	var st := FANG
	shell.box("xs_plaster", Vector3(r.get_center().x, (G + GF) * 0.5, r.get_center().y), Vector3(r.size.x, GF - G, r.size.y))
	shell.box(mat, Vector3(r.get_center().x, (GF + y0) * 0.5, r.get_center().y), Vector3(r.size.x, y0 - GF, r.size.y))
	shell.box("concrete", Vector3(r.get_center().x, roof - 0.45, r.get_center().y), Vector3(r.size.x, 0.9, r.size.y))
	_wall_with_holes(Rect2(r.position.x, r.position.y, r.size.x, st.position.y - r.position.y), mat, y0, top, FANG_WINDOWS, y0 + 0.95, y0 + 2.25)
	shell.box(mat, Vector3((st.end.x + r.end.x) * 0.5, (y0 + top) * 0.5, st.get_center().y), Vector3(r.end.x - st.end.x, top - y0, st.size.y))
	shell.box(mat, Vector3(r.get_center().x, (y0 + top) * 0.5, (st.end.y + r.end.y) * 0.5), Vector3(r.size.x, top - y0, r.end.y - st.end.y))
	var west := Rect2(r.position.x, st.position.y, st.position.x - r.position.x, st.size.y)
	for w : Array in [[west.position.y, FANG_DOOR.x, y0, top], [FANG_DOOR.y, west.end.y, y0, top], [FANG_DOOR.x, FANG_DOOR.y, y0 + 2.1, top]]:
		shell.box("concrete", Vector3(west.get_center().x, (float(w[2]) + float(w[3])) * 0.5, (float(w[0]) + float(w[1])) * 0.5), Vector3(west.size.x, float(w[3]) - float(w[2]), float(w[1]) - float(w[0])))
	fang = SideFlat.new(st, y0, top - y0, 2, 2291)
	var openings := [["w", FANG_DOOR.x, FANG_DOOR.y, y0, y0 + 2.1]]
	for w : Vector2 in FANG_WINDOWS:
		shell.box("glass_clear", Vector3((w.x + w.y) * 0.5, y0 + 1.6, st.position.y - 0.15), Vector3(w.y - w.x, 1.3, 0.02))
		openings.append(["n", w.x, w.y, y0 + 0.95, y0 + 2.25])
		fang.window("n", w.x, w.y, 0.95, 2.25)
	fang.line(openings)
	var h := fang.home
	h.frame(false, west.get_center().x, FANG_DOOR.x, FANG_DOOR.y, y0, 2.1, west.size.x + 0.02)
	h.thing("chair_wood", FANG_CHAIR.x, FANG_CHAIR.y, Vector2(-1, 0), 0.0, HomeKit.CUSHIONS[4])
	h.thing("shoe_cabinet", 0.22, 3.0, Vector2(1, 0), 0.0, HomeKit.CUPBOARDS[1])
	h.thing("calendar", 0.012, 4.3, Vector2(1, 0), 1.55)
	h.thing("switch_wall", 0.01, 1.85, Vector2(1, 0))
	h.thing("kitchen_run", FANG_WINDOWS[1].x + 0.8 - st.position.x, 0.012, Vector2(0, 1), 0.0, HomeKit.CUPBOARDS[0])
	h.thing("rug_home", 4.2, 3.0, Vector2(0, 1), 0.0, HomeKit.CUSHIONS[2])
	h.thing("table_home", 4.5, 2.9, Vector2(0, 1))
	h.thing("chair_wood", 3.7, 2.9, Vector2(1, 0), 0.0, HomeKit.CUSHIONS[4])
	h.thing("chair_wood", 5.3, 2.9, Vector2(-1, 0), 0.0, HomeKit.CUSHIONS[4])
	h.thing("sofa_home", 2.7, st.size.y - 0.42, Vector2(0, -1), 0.0, HomeKit.CUSHIONS[2])
	h.thing("shrine_home", 2.7, st.size.y - 0.01, Vector2(0, -1))
	h.thing("tv_home", 0.26, 5.0, Vector2(1, -0.25))
	h.thing("bed_home", 6.6, 5.2, Vector2(0, -1), 0.0, HomeKit.QUILTS[1])
	h.thing("pictures", st.size.x - 0.012, 4.6, Vector2(-1, 0), 1.60)
	h.thing("fan_floor", 5.1, 5.6, Vector2(-0.4, -1))
	h.thing("boxes_home", st.size.x - 0.26, 2.5, Vector2(-1, 0))
	fang.lamp(4.3, 2.9, 1.0, 7.0)
	fang.light(FANG_WINDOWS[1].x + 0.8 - st.position.x, 0.9, 2.0, 0.8, 4.0)
	fang.finish(geo, self, "Fang")
	fang_door = InteriorKit.door(Vector3(west.get_center().x, y0, FANG_DOOR.x), 1.0, 2.1, 0.0, 90.0, StandardMaterial3D.new(), true)
	fang_door.name = "FangDoor"
	HomeKit.hang_door(fang_door, 1.0, 2.1, HomeKit.DOORS[1])
	fang_door.breakable = false
	fang_door.forceable = false
	fang_door.interaction_text_when_locked = "Lane 78, No. 21, 5F: a light under the door"
	InteriorKit.iron(fang_door)
	add_child(fang_door)
#endregion


#region Lulu's studio (WP-076 stage 2)
## Midnight Taipei: DJ Lulu's studio in No. 9's top-floor flat (D-118). The flat's door off the top landing
## stands open; two windows on the lane (lit at night: the generator); the broadcast desk, the transmitter,
## records on the back wall, a sofa, Dr. Lin's camp bed, foam on the walls, cables everywhere, and the cat.
## On the roof: the generator and the aerial. The rest of the block stays solid.
func _studio(r: Rect2, mat: String, lv: Array) -> void:
	var roof : float = lv[lv.size() - 1]
	var top := roof - 0.9
	var y0 : float = lv[lv.size() - 2]   # the top floor
	var st := STUDIO
	# Below the studio, and the roof slab over the whole block.
	shell.box("xs_plaster", Vector3(r.get_center().x, (G + GF) * 0.5, r.get_center().y), Vector3(r.size.x, GF - G, r.size.y))
	shell.box(mat, Vector3(r.get_center().x, (GF + y0) * 0.5, r.get_center().y), Vector3(r.size.x, y0 - GF, r.size.y))
	shell.box("concrete", Vector3(r.get_center().x, roof - 0.45, r.get_center().y), Vector3(r.size.x, 0.9, r.size.y))
	# The studio storey: the front wall (two windows), the side walls (the door off the landing), the block behind.
	var fw := Rect2(r.position.x, r.position.y, r.size.x, st.position.y - r.position.y)
	_wall_with_holes(fw, mat, y0, top, STUDIO_WINDOWS, y0 + 0.95, y0 + 2.25)
	for kit in [shell, deco]:
		kit.set_material("studio_wall", StreetKit.wall_material("indoor_home_green", y0, ST, y0))
	_wall_with_holes(Rect2(fw.position.x, fw.end.y, fw.size.x, 0.03), "studio_wall", y0, top, STUDIO_WINDOWS, y0 + 0.95, y0 + 2.25)   # its plaster inside
	var hm := (y0 + top) * 0.5   # painted walls round the room
	deco.box("studio_wall", Vector3(st.end.x - 0.004, hm, st.get_center().y), Vector3(0.008, top - y0, st.size.y))
	deco.box("studio_wall", Vector3(st.get_center().x, hm, st.end.y - 0.004), Vector3(st.size.x, top - y0, 0.008))
	deco.box("studio_wall", Vector3(st.position.x + 0.004, hm, (st.position.y + STUDIO_DOOR.x) * 0.5), Vector3(0.008, top - y0, STUDIO_DOOR.x - st.position.y))
	deco.box("studio_wall", Vector3(st.position.x + 0.004, hm, (STUDIO_DOOR.y + st.end.y) * 0.5), Vector3(0.008, top - y0, st.end.y - STUDIO_DOOR.y))
	deco.box("studio_wall", Vector3(st.position.x + 0.004, (y0 + 2.4 + top) * 0.5, (STUDIO_DOOR.x + STUDIO_DOOR.y) * 0.5), Vector3(0.008, top - y0 - 2.4, STUDIO_DOOR.y - STUDIO_DOOR.x))
	for z in [161.0, 165.5, 170.0]:
		street.part("troffer", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(st.get_center().x, top - 0.02, z)), Color.WHITE, -0.4)
	street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(st.position.x + 0.03, y0 + 1.55, 163.6)), Color.WHITE, -0.3)
	street.part("office_plant", Transform3D(Basis.from_scale(Vector3.ONE * 0.9), Vector3(st.end.x - 0.6, y0, st.position.y + 0.7)), Color.WHITE, -0.4)
	street.part("office_chair", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.4), Vector3(st.end.x - 1.35, y0, STUDIO_DESK_Z + 0.2)), Color.WHITE, -0.3)
	for wv in STUDIO_WINDOWS:
		var w : Vector2 = wv
		shell.box("glass_clear", Vector3((w.x + w.y) * 0.5, y0 + 1.6, fw.get_center().y), Vector3(w.y - w.x, 1.3, 0.02))
	var west := Rect2(r.position.x, st.position.y, st.position.x - r.position.x, st.size.y)
	shell.box("xs_plaster", Vector3(west.get_center().x, (y0 + top) * 0.5, (west.position.y + STUDIO_DOOR.x) * 0.5), Vector3(west.size.x, top - y0, STUDIO_DOOR.x - west.position.y))
	shell.box("xs_plaster", Vector3(west.get_center().x, (y0 + top) * 0.5, (STUDIO_DOOR.y + west.end.y) * 0.5), Vector3(west.size.x, top - y0, west.end.y - STUDIO_DOOR.y))
	shell.box("xs_plaster", Vector3(west.get_center().x, (y0 + 2.4 + top) * 0.5, (STUDIO_DOOR.x + STUDIO_DOOR.y) * 0.5), Vector3(west.size.x, top - y0 - 2.4, STUDIO_DOOR.y - STUDIO_DOOR.x))
	shell.box("xs_plaster", Vector3((st.end.x + r.end.x) * 0.5, (y0 + top) * 0.5, st.get_center().y), Vector3(r.end.x - st.end.x, top - y0, st.size.y))
	shell.box("xs_plaster", Vector3(r.get_center().x, (y0 + top) * 0.5, (st.end.y + r.end.y) * 0.5), Vector3(r.size.x, top - y0, r.end.y - st.end.y))
	# The floor, the door leaf swung in (the ON AIR plate over the door and the poster: anhe_signage.json).
	deco.set_material("studio_floor", StreetKit.boards(Color(0.40, 0.27, 0.16, 1.0), 2.4))
	deco.box("studio_floor", Vector3(st.get_center().x, y0 + 0.006, st.get_center().y), Vector3(st.size.x, 0.012, st.size.y))
	street.part("rug_home", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(st.get_center().x - 0.6, y0 + 0.012, st.get_center().y)), Color(0.42, 0.10, 0.08), -0.4)
	deco.box("black_metal", Vector3(st.position.x + 0.55, y0 + 1.05, STUDIO_DOOR.y + 0.04), Vector3(1.0, 2.1, 0.05))
	# The broadcast desk on the east wall: console, turntables, the microphone, speakers, a screen.
	var dx := st.end.x - 0.45
	var dz := STUDIO_DESK_Z
	furn.solid_box("wood_dark", Vector3(dx, y0 + 0.4, dz), Vector3(0.9, 0.8, 4.0))
	street.part("studio_desk", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(dx, y0, dz)), Color.WHITE, -0.2)
	deco.box("screen", Vector3(st.end.x - 0.09, y0 + 1.75, dz - 1.2), Vector3(0.04, 0.5, 0.8))
	for i in 4:   # foam behind the desk
		street.part("studio_foam", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(st.end.x - 0.002, y0 + 1.5, dz - 1.5 + i)), Color.WHITE, -0.2)
	# The transmitter rack, its lamps; a fuel can.
	furn.solid_box("black_metal", Vector3(st.end.x - 0.35, y0 + 0.9, dz + 3.2), Vector3(0.6, 1.8, 0.6))
	street.part("studio_rack", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(st.end.x - 0.36, y0, dz + 3.2)), Color.WHITE, -0.2)
	for k in 6:
		deco.box("emissive_sign_green" if k % 3 != 1 else "emissive_amber", Vector3(st.end.x - 0.66, y0 + 1.2 + k * 0.1, dz + 3.0 + (k % 2) * 0.2), Vector3(0.02, 0.04, 0.04))
	# Records along the back wall: shelves of sleeves.
	var bz := st.end.y - 0.3
	furn.solid_box("wood_light", Vector3(st.get_center().x, y0 + 1.1, bz), Vector3(st.size.x - 0.8, 2.2, 0.6))
	var many := maxi(1, int(round((st.size.x - 0.8) / 2.4)))
	for k in many:
		street.part("studio_records", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3((st.size.x - 0.8) / (2.4 * many), 1, 1.4)), Vector3(st.get_center().x + (st.size.x - 0.8) * ((k + 0.5) / many - 0.5), y0, st.end.y - 0.01)), Color.WHITE, -0.2)
	# The sofa by the window wall; Dr. Lin's camp bed; cables from the door to the desk.
	furn.solid_box("fabric_red", Vector3(st.position.x + 0.45, y0 + 0.22, STUDIO_SOFA_Z), Vector3(0.8, 0.44, 2.0))
	furn.solid_box("fabric_red", Vector3(st.position.x + 0.1, y0 + 0.6, STUDIO_SOFA_Z), Vector3(0.2, 0.75, 2.0))
	street.part("sofa", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(st.position.x + 0.44, y0, STUDIO_SOFA_Z)), Color(0.44, 0.10, 0.08), -0.35)
	furn.solid_box("cloth_mid", Vector3(STUDIO_COT.x, y0 + 0.2, STUDIO_COT.z), Vector3(1.9, 0.4, 0.75))
	street.part("cot", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(STUDIO_COT.x, y0, STUDIO_COT.z)), Color.WHITE, -0.4)
	for k in 3:
		deco.box("rubber", Vector3((st.position.x + dx) * 0.5, y0 + 0.02 + k * 0.004, dz - 0.8 + k * 0.35), Vector3(dx - st.position.x - 1.0, 0.025, 0.025), Basis(Vector3.UP, 0.05 * (k - 1)))
	# Warm light from the generator: a lamp over the desk and one by the sofa.
	for lp in [Vector3(dx - 0.8, y0 + 2.6, dz), Vector3(st.position.x + 1.5, y0 + 2.5, STUDIO_SOFA_Z)]:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.78, 0.5)
		l.light_energy = 1.1
		l.omni_range = 6.5
		l.shadow_enabled = false
		l.position = lp
		add_child(l)
		studio_lights.append(l)
	_cat(Vector3(st.position.x + 0.45, y0 + 0.44, STUDIO_SOFA_Z + 0.75))
	# The roof: the generator, fuel, the aerial and its stays; the cable down to the studio's window.
	var g := Vector3(-619.3, roof, 163.5)
	furn.solid_box("car_paint_yellow", g + Vector3(0, 0.38, 0), Vector3(1.1, 0.76, 0.7))
	street.part("up_generator", Transform3D(Basis.from_scale(Vector3(1.24, 1.24, 1.0)), g), Color.WHITE, 0.45)
	street.part("jerrycans", Transform3D(Basis.IDENTITY, g + Vector3(-1.3, 0, 0.1)), Color.WHITE, 0.4)
	deco.tube("rubber", g + Vector3(0.0, 0.3, -0.35), Vector3(-617.9, roof + 0.15, r.position.y + 0.4), 0.025, 5)
	deco.tube("rubber", Vector3(-617.9, roof + 0.15, r.position.y + 0.4), Vector3(-617.9, roof + 1.0, r.position.y + 0.1), 0.025, 5)
	deco.tube("rubber", Vector3(-617.9, roof + 1.0, r.position.y - 0.05), Vector3(-617.6, y0 + 2.25, r.position.y - 0.05), 0.025, 5)
	var m := AERIAL
	furn.box("black_metal", Vector3(m.x, roof + 0.1, m.z), Vector3(0.5, 0.2, 0.5))
	deco.tube("steel_brushed", Vector3(m.x, roof, m.z), Vector3(m.x, roof + 8.0, m.z), 0.05, 8)
	for k in 3:
		var y := roof + 4.5 + k * 1.2
		deco.tube("steel_brushed", Vector3(m.x - 0.9 + k * 0.15, y, m.z), Vector3(m.x + 0.9 - k * 0.15, y, m.z), 0.02, 5)
	for c in [Vector3(-3.0, 0, -3.0), Vector3(1.5, 0, -3.0), Vector3(-3.0, 0, 3.0), Vector3(1.5, 0, 3.0)]:
		deco.tube("steel_brushed", Vector3(m.x, roof + 6.0, m.z), Vector3(m.x, roof + 0.05, m.z) + c, 0.008, 4)
	deco.box("emissive_sign_red", Vector3(m.x, roof + 8.05, m.z), Vector3(0.1, 0.1, 0.1))


## A wall over [param r] from [param y0] to [param y1] with openings across each of [param holes] (x ranges)
## from [param oy0] to [param oy1].
func _wall_with_holes(r: Rect2, mat: String, y0: float, y1: float, holes: Array, oy0: float, oy1: float) -> void:
	var zc := r.get_center().y
	var d := r.size.y
	shell.box(mat, Vector3(r.get_center().x, (y0 + oy0) * 0.5, zc), Vector3(r.size.x, oy0 - y0, d))
	shell.box(mat, Vector3(r.get_center().x, (oy1 + y1) * 0.5, zc), Vector3(r.size.x, y1 - oy1, d))
	var x := r.position.x
	for hv in holes:
		var h : Vector2 = hv
		if h.x > x + 0.01:
			shell.box(mat, Vector3((x + h.x) * 0.5, (oy0 + oy1) * 0.5, zc), Vector3(h.x - x, oy1 - oy0, d))
		x = h.y
	if r.end.x > x + 0.01:
		shell.box(mat, Vector3((x + r.end.x) * 0.5, (oy0 + oy1) * 0.5, zc), Vector3(r.end.x - x, oy1 - oy0, d))


## The cat (who hates everyone): curled on the sofa's arm, its tail flicking. Petting it is a mistake.
func _cat(at: Vector3) -> void:
	cat = StaticBody3D.new()
	cat.name = "Cat"
	cat.set_script(load("res://game/world/regions/taipei/t101_prop.gd"))
	cat.set("text", "Pet the cat")
	cat.set("action", _pet_cat)
	cat.position = at
	# Its interaction: none was ever added, so the cat could not be petted in play (WP-195 interaction sweep).
	cat.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	add_child(cat)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.25, 0.25, 0.5)
	cs.shape = bs
	cs.position = Vector3(0, 0.12, 0)
	cat.add_child(cs)
	var k := MeshKit.new()
	k.collide = false
	var fur := StandardMaterial3D.new()
	fur.albedo_color = Color(0.85, 0.5, 0.2)
	fur.roughness = 0.9
	k.set_material("fur", fur)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.25, 0.15, 0.08)
	k.set_material("dark", dark)
	k.box("fur", Vector3(0, 0.1, 0), Vector3(0.22, 0.2, 0.4))
	k.box("fur", Vector3(0, 0.2, -0.24), Vector3(0.15, 0.13, 0.13))
	for sx in [-0.045, 0.045]:
		k.box("fur", Vector3(sx, 0.29, -0.25), Vector3(0.035, 0.06, 0.03), Basis(Vector3.FORWARD, sx * 6.0))
		k.box("dark", Vector3(sx, 0.21, -0.305), Vector3(0.025, 0.012, 0.01))
	for st in 3:
		k.box("dark", Vector3(0, 0.201, -0.1 + st * 0.11), Vector3(0.18, 0.004, 0.03))
	k.build_into(cat, "Body", false)
	var pivot := Node3D.new()
	pivot.name = "TailPivot"
	pivot.position = Vector3(0, 0.08, 0.2)
	cat.add_child(pivot)
	var t := MeshKit.new()
	t.collide = false
	t.set_material("fur", fur)
	t.box("fur", Vector3(0.12, 0.0, 0.05), Vector3(0.24, 0.04, 0.04), Basis(Vector3.UP, -0.4))
	t.build_into(pivot, "Tail", false)
	var tw := create_tween().set_loops()
	tw.tween_property(pivot, "rotation:y", 0.5, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(pivot, "rotation:y", -0.3, 1.1).set_trans(Tween.TRANS_SINE)


func _pet_cat(_pic = null) -> void:
	cat_petted += 1
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.set_flag("a2_cat_petted", true)
	StoryKit.hint(get_tree(), ["The cat looks at you as if you owe it money.", "The cat flattens its ears and growls. Lulu did warn you.",
		"The cat lets you, for one second. Then it bites."][(cat_petted - 1) % 3])
#endregion


#region Exit 2's shutter (WP-076)
## The shutter across the exit's mouth: a body outside the navigation region (the mesh runs under it,
## D-113) that rolls up when the chain inside is pulled. Locked from inside: from the street it does not open.
func _exit_shutter() -> void:
	var e := EXIT
	var sh := MrtStation.ESC_SHAFT
	exit_shutter = Node3D.new()
	exit_shutter.name = "ExitShutter"
	exit_shutter.position = Vector3(sh.get_center().x, 0.0, e.position.y + 0.2)
	add_child(exit_shutter)
	var k := MeshKit.new()
	T101Materials.apply(k, ["black_metal"])
	k.solid_box("black_metal", Vector3(0, G + 1.4, 0), Vector3(sh.size.x, 2.8, 0.06))
	k.box("black_metal", Vector3(0, G + 0.05, 0), Vector3(sh.size.x, 0.1, 0.1))
	k.build_into(exit_shutter, "Shutter", true, 1)
	exit_slats = StreetKit.single("shutter", Color(0.60, 0.62, 0.63), 0.45)
	exit_slats.transform = Transform3D(Basis.from_scale(Vector3(sh.size.x / 3.12, 2.8 / 3.03, 0.5)), Vector3(0, G, -0.09)) * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	exit_shutter.add_child(exit_slats)
	var b := StaticBody3D.new()
	b.name = "ExitShutterChain"
	b.set_script(load("res://game/world/regions/taipei/t101_prop.gd"))
	b.set("text", "Pull the shutter's chain")
	b.set("action", _open_exit)
	b.position = Vector3(sh.position.x + 0.1, G + 1.3, sh.position.y + 0.5)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.12, 0.9, 0.2)
	cs.shape = bs
	b.add_child(cs)
	b.add_child(StreetKit.single("shutter_chain", Color.WHITE, 0.4))
	var ot := ObjectiveTarget.new()
	ot.target_id = &"anhe_exit"
	b.add_child(ot)
	b.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	add_child(b)
	exit_chain = b
	exit_link = NavigationLink3D.new()
	exit_link.name = "ExitLink"
	exit_link.bidirectional = true
	exit_link.start_position = Vector3(sh.get_center().x, G, e.position.y - 1.4)
	exit_link.end_position = Vector3(sh.get_center().x, G, sh.position.y + 1.4)
	add_child(exit_link)   # in the tree first: a link made disabled never joins the map (Godot 4.2)
	exit_link.enabled = false


func _open_exit(_pic = null) -> void:
	if exit_open:
		return
	exit_open = true
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.set_flag("anhe_exit_open", true)
	exit_link.enabled = true
	exit_chain.set("text", "The shutter is up")
	var tw := create_tween()
	tw.tween_method(_lift_shutter, 0.0, 2.7, 2.5)
	NoiseSystem.emit_noise(exit_shutter.global_position, 20.0, 0.6, NoiseEvent.Type.DOOR, self)


## The shutter [param y] metres up: the slats that are up are rolled into the box over it.
func _lift_shutter(y: float) -> void:
	exit_shutter.position.y = y
	exit_slats.scale.y = (2.8 - y) / 3.03


## A load restores the shutter up.
func _process(delta: float) -> void:
	_flag_poll -= delta
	if _flag_poll > 0.0 or exit_open:
		return
	_flag_poll = 1.0
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm and mm.get_flag("anhe_exit_open", false):
		exit_open = true
		exit_link.enabled = true
		exit_chain.set("text", "The shutter is up")
		_lift_shutter(2.7)


## [param r] less [param hole] (which lies inside it): up to four rectangles.
static func _around(r: Rect2, hole: Rect2) -> Array[Rect2]:
	var out : Array[Rect2] = []
	if !r.intersects(hole):
		out.append(r)
		return out
	out.append(Rect2(r.position.x, r.position.y, r.size.x, hole.position.y - r.position.y))
	out.append(Rect2(r.position.x, hole.end.y, r.size.x, r.end.y - hole.end.y))
	out.append(Rect2(r.position.x, hole.position.y, hole.position.x - r.position.x, hole.size.y))
	out.append(Rect2(hole.end.x, hole.position.y, r.end.x - hole.end.x, hole.size.y))
	return out.filter(func(q: Rect2) -> bool: return q.size.x > 0.01 and q.size.y > 0.01)
#endregion


#region Signs, markers
func _signs() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SIGNAGE))
	if data == null:
		push_error("AnheLanes: cannot read %s" % SIGNAGE)
		return
	for s in data["signs"]:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var n := XinyiSouthDressing._normal(s.faces)
		var w : float = s.width
		var col := Color(s.color[0], s.color[1], s.color[2])
		var key := "sign_" + String(s.id)
		var ink := Color(1, 0.97, 0.9) if col.get_luminance() < 0.55 else Color(0.1, 0.1, 0.12)
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.6
		deco.set_material(key, m)
		match "shop_kit" if s.id in ["breakfast", "grocery", "laundry", "hardware"] else String(s.kind):
			"shop_kit":
				boards += 1   # hung with the front (WP-208)
			"shop":
				deco.box(key, pos + n * 0.07, XinyiSouthDressing._oriented(n, w, 1.1, 0.12))
				_label(s.zh, pos + n * 0.15 + Vector3(0, 0.15, 0), n, 140, ink)
				_label(s.en, pos + n * 0.15 + Vector3(0, -0.36, 0), n, 44, ink)
			"plate", "plaque":
				deco.box(key, pos + n * 0.02, XinyiSouthDressing._oriented(n, w, 0.55, 0.03))
				var gold := Color(0.95, 0.8, 0.35)
				_label(s.zh, pos + n * 0.05 + Vector3(0, 0.09, 0), n, 60, gold if s.kind == "plaque" else ink)
				_label(s.en, pos + n * 0.05 + Vector3(0, -0.16, 0), n, 24, gold if s.kind == "plaque" else ink)
			"vertical":   # out over the street on its arms (WP-208)
				var id : String = "anhe:" + String(s.id)
				street.sign_at(id, Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)), pos + Vector3(0, 0, 1.6 if pos.z > 120.0 else -1.6)), 0.17, 1.35)
				boards += 1
			"vertical_":
				deco.box(key, pos, XinyiSouthDressing._oriented(n, w, 3.4, 0.14))
				var stacked := "\n".join(String(s.zh).split(""))
				_label(stacked, pos + n * 0.08, n, 104, ink)
				_label(stacked, pos - n * 0.08, -n, 104, ink)
			"notice":
				deco.box(key, pos + n * 0.02, XinyiSouthDressing._oriented(n, w, w * 0.8, 0.01))
				_label(s.zh, pos + n * 0.04 + Vector3(0, w * 0.15, 0), n, 34, Color(0.1, 0.1, 0.1), w * 0.9)
				_label(s.en, pos + n * 0.04 + Vector3(0, -w * 0.15, 0), n, 20, Color(0.1, 0.1, 0.1), w * 0.9)
			"graffiti":
				_label(String(s.zh) + "\n" + String(s.en), pos + n * 0.03, n, 64, Color(col, 0.92))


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
	l.rotation.y = atan2(normal.x, normal.z)
	detail.add_child(l)
	labels.append(l)
	return l


func _markers() -> void:
	for m in [["AnheLaneMouth", Vector3(-549.0, G + 0.1, LANE.get_center().y)],
			["AnheStationExit", Vector3(EXIT.get_center().x, G + 0.1, EXIT.position.y - 2.0)],
			["AnhePark", Vector3(PARK.get_center().x, G + 0.1, PARK.get_center().y)],
			["AnheGarageGate", Vector3((GARAGE_ENTRY.x + GARAGE_ENTRY.y) * 0.5, G + 0.1, GARAGE.position.y - 2.5)],
			["AnheGarageRoof", Vector3(-664.0, deck(DECKS - 1) + 0.1, 185.0)],
			["AnheWalkupGate", Vector3((WALKUP_GATE.x + WALKUP_GATE.y) * 0.5, G + 0.1, WALKUP.position.y - 1.5)],
			["AnheWalkupRoof", Vector3(-616.0, WALKUP_ROOF + 0.1, 166.0)]]:
		var mk := Marker3D.new()
		mk.name = m[0]
		mk.position = m[1]
		add_child(mk)
#endregion
