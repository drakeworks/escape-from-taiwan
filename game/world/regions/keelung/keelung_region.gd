class_name KeelungRegion
extends Node3D
## WP-080 (D-138): Keelung (基隆), the harbour city at the end of the expressway tunnel. Reached from Taipei by
## Freeway 3, by vehicle (the vehicle Zhen drove here stands at the arrival: WP-065 stage 2, Vehicles; a stand-in for a direct load).
## Stage 1 (checkpoint 0125): the road and the harbour head.
## Stage 2 (checkpoint 0126): the port. The Port Authority's gate stands open: its yard (a sandbag chicane, tents,
## crates, a truck), the West Passenger Terminal (its hall entered), the evacuation ship's boarding area (the
## gangway raised), the old fort on its terrace at the harbour mouth (白米甕砲台). The Harbour Crew's fence is
## broken open: the container terminal (stacks in blocks, aisles), three quay cranes, the Crew's portacabin
## office, the Orient Star moored (gangway raised). Cliffs either side; railings along the quays' edges and the
## mouth. The people (Colonel Ho, Boss Fei, Victor) are WP-081's.
## Stage 3 (checkpoint 0127): the hillside town. Rensan Road (仁三路) opened: Miaokou's night market (廟口夜市),
## the stalls' double row under their numbered yellow lanterns between arcaded shophouses (five shops open), the
## arch at its north end, the lane west to the alley; Aisi Road across its south end; Dianji Temple (奠濟宮)
## at its head, its hall entered; the stair streets up the hillside: three terraces (y 4, 8, 12) with houses
## (two entered) and the lookout's pavilion over the harbour; Zhongzheng Park's white Guanyin on the sign's hill.
## - The freeway's last kilometre (國道三號): a jam of abandoned cars between sound barriers, a bus, a
##   jackknifed truck; the gantry for the tunnel. The arrival at its west end; the way back to Taipei there.
## - The service area (WP-152 stage 2, D-220): through a gap in the freeway's south sound barrier near the
##   arrival, a car park walled in by barriers: a FamiWay from the store kit (the service-area variant) with its
##   toilet block, painted bays, a tour bus and cars left in them, lamps; a green freeway sign at the slip road.
## - The tunnel (基隆隧道) through the hill: 140 m, tiled, half its lights dead, cars left in it.
## - The harbour head: the road east along the basin's south end; the Ocean Plaza at the water; Keelung
##   Station south of the road. Across the water the Port Authority's perimeter, floodlit (a wall of containers,
##   masts, the terminal behind: stage 2 opens it), the Harbour Crew's fence on the east quay (stage 2), the
##   KEELUNG sign on its hill (east). Rensan Road into Miaokou (stage 3) south of the road.
## x east, z south (north is -z); the ground at y 0; the inner harbour runs north from the plaza.

const G := 0.0
const FREEWAY := Rect2(-560.0, -12.0, 230.0, 24.0)   # x -560..-330
const HILL := Rect2(-330.0, -140.0, 140.0, 280.0)    # x -330..-190: the tunnel's hill
const HILL_H := 45.0
const BORE_W := 14.0                                 # the tunnel: z -7..7
const BORE_H := 7.5
const ROAD := Rect2(-190.0, -12.0, 340.0, 24.0)      # the road from the tunnel to the sign's hill, x -190..150
const BASIN := Rect2(-60.0, -420.0, 120.0, 390.0)    # the inner harbour: x -60..60, z -420..-30
const PLAZA := Rect2(-60.0, -30.0, 120.0, 18.0)      # the Ocean Plaza, z -30..-12
const STATION := Rect2(-104.0, 18.0, 80.0, 30.0)     # Keelung Station: x -104..-24, z 18..48
const AUTHORITY_Z := -16.0                           # the Port Authority's perimeter (west quay), x -190..-60
const AUTHORITY_X := Vector2(-190.0, -60.0)
const AUTHORITY_GATE := Vector2(-110.0, -98.0)
const CREW_Z := -16.0                                # the Harbour Crew's fence (east quay), x 60..150
const CREW_X := Vector2(60.0, 150.0)
const SIGN_HILL := Rect2(150.0, -60.0, 150.0, 200.0) # the KEELUNG sign's hill, x 150..300
const SIGN_HILL_H := 60.0
const HARBOUR_STEPS := Vector2(44.0, 52.0)          # the steps into the water, in the plaza's railing (x; WP-215)
const RENSAN := Vector2(60.0, 70.0)                  # Rensan Road into Miaokou: its asphalt's middle (stage 3 opened it)
const SEA_Y := -1.6
const ARRIVAL := Vector3(-545.0, 1.0, 2.5)   # WP-156 (KI-046): in the lane; at z 0 it stood on the median barrier
## WP-152 stage 2 (D-220): the service area south of the freeway, its slip road through the sound barrier.
const SERVICE := Rect2(-524.0, 14.0, 76.0, 44.5)     # x -524..-448, z 14..58.5
const SLIP := Vector2(-516.0, -500.0)                # the gap in the south barrier (x)
const SERVICE_LAYOUT := "res://game/world/stores/layouts/famiway_service_area.tres"
const SERVICE_FRONT := Vector3(-480.0, G + 0.01, 44.0)   # facing north (-z); 1 cm up: its floor flush with the ground flickered (0205 full QA)
const CAR_POS := Vector3(-532.0, 0.9, 6.0)
const PUMP_POS := Vector3(-524.0, G, -9.0)   # WP-058: the fuel pump on the shoulder
const EXIT_X := -553.0
const PORTAL_EAST := Vector3(-186.0, G, 0.0)         # the tunnel's east mouth: the harbour comes into view
## Solid blocks of the town (not entered): rect, height, colour index.
## (Stage 3 replaced the three east of the alley with Miaokou: _row, _south_blocks.)
const BLOCKS := [[Rect2(-188.0, 16.0, 80.0, 110.0), 18.0, 0], [Rect2(-104.0, 52.0, 80.0, 74.0), 14.0, 3]]
const SOUTH_Z := 128.0                               # the town's south edge (a hoarding)
## The Port Authority's terminal and buildings behind its wall (stage 2 opens them): rect, height.
const AUTHORITY_BLOCKS := [[Rect2(-186.0, -120.0, 30.0, 90.0), 10.0]]   # the barracks (the terminal is built: _terminal)
## Stage 2: the port.
const QUAY_N := -420.0                               # the quays' north end, the harbour mouth
const TERMINAL := Rect2(-150.0, -200.0, 80.0, 80.0)  # the West Passenger Terminal: x -150..-70, z -200..-120
const TERMINAL_H := 7.0                              # its hall's height; the upper storey above (to 15)
const TERMINAL_DOORS := [Vector2(-175.0, -169.0), Vector2(-151.0, -145.0)]   # in its east wall (z ranges)
const TERMINAL_DOOR_S := Vector2(-116.0, -104.0)     # in its south wall (x range), to the yard
const BERTH := Rect2(-92.0, -370.0, 30.0, 140.0)     # the evacuation ship's boarding area on the quay
const FORT_TERRACE := Rect2(-190.0, -420.0, 70.0, 50.0)   # x -190..-120, z -420..-370
const FORT_H := 8.0
const FORT_RAMP := Rect2(-150.0, -370.0, 8.0, 40.0)  # x -150..-142, z -370..-330, up to the terrace
const CREW_GATE := Vector2(98.0, 110.0)              # the gap broken in the Crew's fence
const STACK_GROUPS := [82.8, 110.0]                  # the container blocks' west edges (6 columns of 2.6 m each)
const CRANES := [-350.0, -260.0, -170.0]             # the quay cranes (z)
const CREW_OFFICE := Rect2(126.0, -58.0, 14.0, 14.0)
const WEST_CLIFF := Rect2(-260.0, -420.0, 70.0, 280.0)
const EAST_CLIFF := Rect2(150.0, -420.0, 110.0, 360.0)
## Stage 3: the hillside town, Miaokou (廟口).
const MARKET := Rect2(56.0, 12.0, 18.0, 68.0)        # Rensan Road (仁三路), the night market: x 56..74, z 12..80
const ARCADE := 3.0                                  # the arcades (亭仔腳) under the shophouses either side
const STOREY_H := 3.6
const GF := 3.6              # the ground floor's height of the town's houses, and their storeys' (WP-208)
const ST := 3.3
const SHOP_D := 8.0
const STALL_ROW := Vector2(62.0, 68.0)               # the stalls' double row down the street's middle (x)
const STALL_Z := Vector2(20.0, 76.0)                 # four groups of four carts a side, crossings between
const DISHES := ["鼎邊趖", "天婦羅", "泡泡冰", "豆簽羹", "魯肉飯", "蚵仔煎", "油飯", "香腸", "炒米粉", "甜不辣", "肉圓", "米糕"]
## Shophouse rows on the market: [back x, front x, z0, z1, side (+1: the front faces east), open shops (their z)].
const ROWS := [[-20.0, 53.0, 16.0, 40.0, 1.0, [28.0]], [-20.0, 53.0, 44.0, 80.0, 1.0, [50.0, 68.0]], [150.0, 77.0, 16.0, 80.0, -1.0, [28.0, 58.0]]]
## WP-124 stage 3 (D-209): a 7GO from the store kit (the harbour variant) in the corner block's face on the harbour
## road, facing north across the road to the Ocean Plaza and the water; the block's ground storey is cut away for it.
const STORE_LAYOUT := "res://game/world/stores/layouts/7go_harbour.tres"
const STORE_FRONT := Vector3(25.0, G, 16.02)   # 2 cm in, so the store's parapet sits behind the upper storey's face (0195 full QA)
const STORE_CARVE := Rect2(20.0, 16.0, 10.0, 12.0)   # x 20..30, z 16..28
const LANE_W := Rect2(-20.0, 40.0, 73.0, 4.0)        # the lane west from the market's arcade to the alley
const ALLEY := Rect2(-24.0, 16.0, 4.0, 112.0)        # the alley behind (x -24..-20), from the road to the hill
const AISI := Rect2(-24.0, 80.0, 174.0, 12.0)        # Aisi Road (愛四路): x -24..150, z 80..92
const COURT := Rect2(50.0, 92.0, 30.0, 12.0)         # Dianji Temple's forecourt
const TEMPLE := Rect2(54.0, 104.0, 22.0, 20.0)       # Dianji Temple (奠濟宮): the hall, x 54..76, z 104..124, open north
const TEMPLE_H := 7.0
const SOUTH_BLOCKS := [[-20.0, 34.0], [38.0, 50.0], [80.0, 112.0], [116.0, 150.0]]   # south of Aisi Road (x), z 92..128
const SOUTH_H := 8.0
const STAIR_LANES := [Vector2(34.0, 38.0), Vector2(112.0, 116.0)]   # from Aisi Road between the blocks to T1
const T1 := Rect2(20.0, 128.0, 130.0, 16.0)          # the terraces: y 4, 8, 12
const T2 := Rect2(20.0, 144.0, 130.0, 16.0)
const T3 := Rect2(20.0, 160.0, 130.0, 24.0)
const HILL_S := 26.0                                 # the hill round the terraces
## Stairs: [x0, x1, z where they start on the lower level, from y, to y]; they climb towards +z (uphill).
const STAIRS := [[34.0, 38.0, 122.0, 0.0, 4.0], [112.0, 116.0, 122.0, 0.0, 4.0], [60.0, 64.0, 138.0, 4.0, 8.0], [124.0, 128.0, 138.0, 4.0, 8.0],
	[40.0, 44.0, 154.0, 8.0, 12.0], [96.0, 100.0, 154.0, 8.0, 12.0]]
const LOOKOUT := Rect2(76.0, 160.0, 12.0, 8.0)       # the pavilion (涼亭) on T3's edge
## Abandoned cars on the freeway and in the tunnel: [x, z, yaw, colour index].
const JAM := [[-520, -7.5, 0.1, 0], [-512, -2.4, -0.2, 1], [-504, 3.0, 0.3, 2], [-497, 8.0, 0.0, 3], [-488, -8.0, 0.05, 1],
	[-480, -3.0, 0.6, 0], [-470, 2.4, -0.1, 2], [-462, 7.6, 0.2, 0], [-452, -7.2, -0.3, 3], [-441, 3.2, 0.1, 1],
	[-430, 8.4, -0.4, 2], [-420, -6.8, 0.0, 0], [-410, -1.8, 0.9, 3], [-398, 7.8, 0.15, 1], [-386, -7.6, -0.1, 2],
	[-376, 2.8, 0.2, 0], [-364, 8.2, 0.0, 3], [-354, -6.6, 0.35, 1], [-342, 1.6, -0.2, 2],
	[-300, -3.2, 0.05, 0], [-282, 3.4, -0.1, 3], [-248, -3.6, 0.2, 1], [-220, 2.8, 0.0, 2]]
## Containers: [id, prefab, pos, facing, table, label].
const CONTAINERS := [["kl_car_1", "car_boot", Vector3(-512.0, G, 0.0), Vector3(-1, 0, 0), "car_boot", "Car boot"],
	["kl_car_2", "car_boot", Vector3(-452.0, G, -4.8), Vector3(-1, 0, 0), "car_boot", "Car boot"],
	["kl_car_3", "car_boot", Vector3(-398.0, G, 10.2), Vector3(-1, 0, 0), "car_boot", "Car boot"],
	["kl_bus", "bag", Vector3(-436.0, G, -9.0), Vector3(0, 0, 1), "bag", "A passenger's bag"],
	["kl_tunnel_cabinet", "cabinet", Vector3(-260.0, G, -6.6), Vector3(0, 0, 1), "medicine_cabinet", "Tunnel emergency cabinet", [&"syringe_regen", &"formula_regenerate", &"serum_sample"]],   # WP-108: Regenerate
	["kl_car_4", "car_boot", Vector3(-282.0, G, 5.6), Vector3(-1, 0, 0), "car_boot", "Car boot"],
	["kl_station_kiosk", "shelf", Vector3(-64.0, G, 17.0), Vector3(0, 0, -1), "convenience_shelf", "Station kiosk shelf"],
	["kl_plaza_stall", "cabinet", Vector3(30.0, G, -20.0), Vector3(0, 0, 1), "stall", "Plaza snack stall"],
	# Stage 2: the port.
	["kl_terminal_desk", "drawer_unit", Vector3(-120.0, G, -198.6), Vector3(0, 0, 1), "office_desk", "Ticket office drawers"],
	["kl_authority_locker", "locker", Vector3(-71.0, G, -196.0), Vector3(-1, 0, 0), "police_locker", "Coast guard locker"],
	["kl_yard_crates", "cabinet", Vector3(-160.0, G, -36.4), Vector3(0, 0, 1), "police_locker", "Supply crate"],
	["kl_berth_bag", "bag", Vector3(-80.0, G, -240.0), Vector3(1, 0, 0), "bag", "A bag left in the queue"],
	["kl_fort_store", "locker", Vector3(-174.6, G + FORT_H, -384.0), Vector3(1, 0, 0), "police_locker", "Fort store"],
	["kl_crew_locker", "locker", Vector3(125.4, G, -48.0), Vector3(-1, 0, 0), "gang_stash", "Crew locker"],
	["kl_crew_tools", "cabinet", Vector3(125.4, G, -54.0), Vector3(-1, 0, 0), "industrial", "Crew tool cabinet"],
	["kl_yard_parcels", "shelf", Vector3(104.0, G, -230.0), Vector3(1, 0, 0), "store_parcel_shelf", "Parcels from a burst container"],
	# Stage 3: the hillside town.
	["kl_stall", "cabinet", Vector3(61.4, G, 21.5), Vector3(-1, 0, 0), "stall", "Stall cupboard"],
	["kl_herbal", "shelf", Vector3(45.6, G, 31.0), Vector3(1, 0, 0), "pharmacy_shelf", "Herbal pharmacy shelf"],
	["kl_dingbian", "cabinet", Vector3(45.6, G, 53.0), Vector3(1, 0, 0), "kitchen", "Dingbiancuo kitchen"],
	["kl_tea", "cabinet", Vector3(45.6, G, 71.0), Vector3(1, 0, 0), "store_drinks", "Tea shop fridge"],
	["kl_corner_shop", "shelf", Vector3(84.4, G, 31.0), Vector3(-1, 0, 0), "convenience_shelf", "Corner shop shelf"],
	["kl_tempura", "shelf", Vector3(84.4, G, 61.0), Vector3(-1, 0, 0), "kitchen", "Tempura shop shelf"],
	["kl_temple_drawer", "drawer_unit", Vector3(69.6, G, 119.4), Vector3(0, 0, -1), "store_counter", "Offering table drawer"],
	["kl_step_house", "cabinet", Vector3(88.0, G + 4.0, 143.4), Vector3(0, 0, -1), "apartment_bedroom", "A house on the steps"],
	["kl_hill_kitchen", "cabinet", Vector3(120.0, G + 8.0, 159.4), Vector3(0, 0, -1), "kitchen", "A hillside kitchen"],
	["kl_lookout", "cabinet", Vector3(91.0, G + 12.0, 163.6), Vector3(0, 0, -1), "store_drinks", "Lookout drinks cooler"]]
## Infected zones: [id, rect, count, respawn, variant].
const SPAWN_ZONES := [
	[&"kl_jam_west", Rect2(-520.0, -10.0, 80.0, 20.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"kl_jam_east", Rect2(-420.0, -10.0, 80.0, 20.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"kl_service_area", Rect2(-516.0, 18.0, 56.0, 16.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],   # WP-152 stage 2
	[&"kl_tunnel", Rect2(-310.0, -5.0, 100.0, 10.0), 5, InfectedSpawnZone.Respawn.NEVER, "crawler"],
	[&"kl_harbour_road", Rect2(-170.0, -10.0, 150.0, 20.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"kl_plaza", Rect2(-50.0, -28.0, 100.0, 14.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"kl_station", Rect2(-100.0, 12.0, 70.0, 5.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	# Stage 2: the port (the fort's on its terrace: level FORT_H).
	[&"kl_authority_yard", Rect2(-180.0, -60.0, 110.0, 36.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"kl_terminal", Rect2(-145.0, -195.0, 70.0, 70.0), 4, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"kl_berth", Rect2(-92.0, -370.0, 30.0, 140.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"kl_fort", Rect2(-185.0, -415.0, 60.0, 40.0), 3, InfectedSpawnZone.Respawn.NEVER, "", FORT_H],
	[&"kl_containers", Rect2(76.0, -400.0, 70.0, 300.0), 6, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"kl_cranes", Rect2(62.0, -380.0, 14.0, 240.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	# Stage 3: the hillside town (the terraces' at their levels).
	[&"kl_market", Rect2(57.0, 18.0, 16.0, 58.0), 5, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"kl_lane_w", Rect2(-18.0, 40.5, 68.0, 3.0), 2, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"kl_aisi", Rect2(-20.0, 81.0, 166.0, 10.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"kl_temple", Rect2(52.0, 93.0, 26.0, 28.0), 3, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"kl_t1", Rect2(22.0, 129.0, 126.0, 7.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, "", 4.0],
	[&"kl_t2", Rect2(22.0, 145.0, 126.0, 7.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, "", 8.0],
	[&"kl_t3", Rect2(22.0, 168.0, 126.0, 8.0), 2, InfectedSpawnZone.Respawn.NEVER, "", 12.0]]
## Points of interest: [id, name, where, look at].
const POIS := [["kl_freeway", "Keelung – the freeway's end", ARRIVAL, Vector3(-450.0, 1.0, 0.0)],
	["kl_tunnel", "Keelung – the tunnel", Vector3(-320.0, 1.0, 0.0), Vector3(-200.0, 2.0, 0.0)],
	["kl_harbour", "Keelung – the harbour head", Vector3(0.0, 1.0, -20.0), Vector3(0.0, 4.0, -200.0)],
	["kl_station", "Keelung – the station", Vector3(-64.0, 1.0, 6.0), Vector3(-64.0, 4.0, 30.0)],
	["kl_authority", "Keelung – the Port Authority's yard", Vector3(-104.0, 1.0, -30.0), Vector3(-110.0, 4.0, -120.0)],
	["kl_terminal", "Keelung – the West Passenger Terminal", Vector3(-110.0, 1.0, -160.0), Vector3(-70.0, 3.0, -160.0)],
	["kl_berth", "Keelung – the evacuation ship's berth", Vector3(-80.0, 1.0, -230.0), Vector3(-48.0, 8.0, -300.0)],
	["kl_fort", "Keelung – the old fort", Vector3(-146.0, FORT_H + 1.0, -380.0), Vector3(-170.0, FORT_H + 2.0, -405.0)],
	["kl_containers", "Keelung – the container terminal", Vector3(104.0, 1.0, -100.0), Vector3(104.0, 3.0, -300.0)],
	["kl_orient_star", "Keelung – the Orient Star", Vector3(68.0, 1.0, -230.0), Vector3(48.0, 8.0, -250.0)],
	["kl_miaokou", "Keelung – Miaokou night market", Vector3(65.0, 1.0, 10.0), Vector3(65.0, 3.0, 60.0)],
	["kl_dianji", "Keelung – Dianji Temple", Vector3(65.0, 1.0, 94.0), Vector3(65.0, 4.0, 115.0)],
	["kl_steps", "Keelung – the stair streets", Vector3(36.0, 1.0, 100.0), Vector3(36.0, 4.0, 128.0)],
	["kl_lookout", "Keelung – the lookout over the harbour", Vector3(82.0, 13.0, 166.0), Vector3(0.0, 4.0, -150.0)]]
## Stage 2 of WP-088 (D-145): where the ship and the freighter leave from (RouteDeparture, story mode).
const SHIP_DEPARTURE := Vector3(-66.2, G, -293.5)        # by the evacuation ship's gangway landing
const FREIGHTER_DEPARTURE := Vector3(62.0, G, -222.0)    # the Orient Star's quay, between two cranes
## The navigation bake: the freeway, the tunnel, the harbour head (stage 1); the port (stage 2); the town and its
## terraces (stage 3).
const NAV_BOUNDS := Rect2(-566.0, -426.0, 722.0, 612.0)   # stage 3: to T3's back (z 186)
const SIGNAGE := "res://game/world/regions/keelung/keelung_signage.json"
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const DETAIL_RANGE := 560.0   # stage 3: the detail layer spans 720 x 600 m; the limiter measures from its middle (D-136)
const ARRIVAL_HINT := "Keelung: the freeway's last kilometre, jammed solid. The tunnel through the hill is ahead; the harbour is beyond it. The way back to Taipei is behind you: you need a vehicle for it."

var dressing : RouteDressing   # WP-169 stage 1
var weather : Weather   # WP-093 stage 4 (D-182; story mode)
var shell := MeshKit.new()
var furn := MeshKit.new()
var _boots := {}   # a searched car's container: id -> where its boot is (VehicleModels.spot)
var deco := MeshKit.new()
var far := MeshKit.new()       # the water and the far landscape: not range-limited (D-136)
var navigation : NavigationAutoBaker
var geo : Node3D
var exit : TravelExit
var car : DrivableCar
var pump : FuelPump
var zones : Array[InfectedSpawnZone] = []
var containers : Array[LootContainer] = []
## WP-124 stage 3: the 7GO on the harbour road.
var store : StoreInstance
var service_store : StoreInstance   # WP-152 stage 2: the FamiWay at the service area
var labels : Array[Label3D] = []
var floodlights := 0
var jam_cars := 0
var stacks := 0          # container stacks (stage 2)
var cranes := 0
var departures : Array[RouteDeparture] = []   # WP-088 stage 2 (story mode)
var searchlight : SpotLight3D                 # the fort's, over the harbour (WP-082 stage 2 puts it out)
var street : StreetKit   # the fronts, ships, hills, stalls, signs, wires (WP-208)
var small : SmallScenes
var stall : Stall56      # number 56, in the lane (WP-215)
var stalls := 0          # stage 3: the market's carts, their lanterns, open shops, terrace houses, flights of stairs
var lanterns := 0
var _parked := []        # scooters along the kerbs (VehicleModels.scooters)
var open_shops := 0
var houses := 0
var steps := 0


func _ready() -> void:
	name = "Keelung"
	add_to_group(&"keelung_region")
	var mats := ["concrete", "concrete_dark", "white_paint", "steel_brushed", "black_metal", "glass_clear", "asphalt", "paving", "paving_dark",
		"road_marking", "road_marking_yellow", "curb", "car_paint_white", "car_paint_silver", "car_paint_blue", "car_paint_red", "car_glass",
		"foliage", "foliage_dark", "bark", "grass", "water", "emissive_amber", "emissive_warm", "wood_light", "wood_dark", "terrazzo",
		"corrugated_blue", "corrugated_grey", "rubber", "fabric_red", "yellow_paint", "stone_grey",
		"xs_tile_red", "xs_tile_cream", "xs_mosaic", "xs_plaster", "corrugated_red", "ornament_gold", "arcade_tiles", "soil", "ornament_bronze"]
	for k in [shell, furn, deco, far]:
		T101Materials.apply(k, mats)
	deco.collide = false
	far.collide = false
	for t in [["sea", Color(0.1, 0.18, 0.22), 0.2, 0.15], ["tile_tunnel", Color(0.82, 0.8, 0.72), 0.0, 0.5], ["window", Color(0.2, 0.26, 0.32), 0.4, 0.2],
			["container_red", Color(0.62, 0.16, 0.12), 0.3, 0.7], ["container_blue", Color(0.14, 0.28, 0.5), 0.3, 0.7],
			["container_green", Color(0.18, 0.4, 0.26), 0.3, 0.7], ["hill", Color(0.24, 0.34, 0.2), 0.0, 0.95], ["rock", Color(0.42, 0.4, 0.36), 0.0, 0.95],
			["glare", Color(1.0, 0.97, 0.86), 0.0, 0.3], ["sandbag", Color(0.62, 0.56, 0.42), 0.0, 0.95], ["tarp_orange", Color(0.85, 0.42, 0.12), 0.0, 0.8],
			["ship_grey", Color(0.5, 0.53, 0.56), 0.2, 0.6], ["hull_dark", Color(0.16, 0.2, 0.26), 0.2, 0.7], ["army_green", Color(0.3, 0.36, 0.24), 0.0, 0.9],
			["crane_red", Color(0.72, 0.16, 0.1), 0.3, 0.6],
			["temple_red", Color(0.6, 0.09, 0.06), 0.0, 0.6], ["tile_orange", Color(0.86, 0.46, 0.14), 0.0, 0.6], ["tile_green", Color(0.18, 0.42, 0.28), 0.0, 0.6],
			["retaining", Color(0.58, 0.57, 0.53), 0.0, 0.95], ["moss", Color(0.3, 0.38, 0.2), 0.0, 0.95],
			["lantern", Color(1.0, 0.8, 0.22), 0.0, 0.6], ["lantern_red", Color(0.9, 0.12, 0.06), 0.0, 0.6],
			["sign_green", Color(0.08, 0.42, 0.24), 0.0, 0.6]]:   # WP-152 stage 2: the freeway's signs
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.metallic = t[2]
		m.roughness = t[3]
		if t[0] in ["glare", "lantern", "lantern_red"]:
			m.emission_enabled = true
			m.emission = t[1]
			m.emission_energy_multiplier = 3.0 if t[0] == "glare" else 0.9
		for k in [shell, furn, deco, far]:
			k.set_material(t[0], m)
	# WP-191 (D-259), WP-221: the hills are painted with woods (tools/textures/make_hillside.py), mapped in world space so every face of a box hill reads as a
	# slope of trees; the houses on them are built (_hills).
	var hill := HillsideMaterial.make()
	for k in [shell, furn, deco, far]:
		k.set_material("hill", hill)
	# Containers in corrugated steel, tinted (stage 2's picture check: flat colours read as blocks).
	for t in [["container_red", Color(0.78, 0.24, 0.18)], ["container_blue", Color(0.24, 0.4, 0.68)], ["container_green", Color(0.3, 0.55, 0.36)]]:
		var cm := SurfaceTextures.standard("CorrugatedSteel005", 2.4, t[1], 0.8, 0.4)
		for k in [shell, furn, deco, far]:
			k.set_material(t[0], cm)
	var fp := SurfaceTextures.standard("PavingStones136", 3.0, Color(0.50, 0.50, 0.58))   # the fort's old flags
	for k in [shell, furn, deco, far]:
		k.set_material("fort_paving", fp)
	for k in [shell, furn, deco, far]:
		k.set_material("chainlink", StreetKit.fence_material())
	# WP-208: this harbour's walls: rain falls two days in three, so they are the blackest of all
	StreetKit.clothe([shell, furn, deco, far], GF, ST, G, {"concrete_dark": "raw", "retaining": "stone", "stone_grey": "stone", "corrugated_grey": "tin_grey", "terminal_wall": "paint_white", "tile_tunnel": "tunnel"})
	for k : MeshKit in [shell, furn, deco, far]:
		k.set_material("sea", StreetKit.water_material(Color(0.038, 0.072, 0.080), Color(0.12, 0.15, 0.13), 0.42))
		k.set_material("granite_walk", StreetKit.pavement(Color(0.32, 0.31, 0.29), "square", 6.0))
		k.set_material("grass", StreetKit.ground_material("grass", 0.55))
		k.set_material("plank", StreetKit.pavement(Color(0.36, 0.29, 0.21), "plank", 3.0))
		k.set_material("quay_slabs", StreetKit.slabs(Color(0.40, 0.395, 0.375), Vector2(4.5, 6.0)))   # WP-221: poured slabs, not the pavement's picture blown up
	street = StreetKit.new(furn, 2080)
	street.plates = "kl"
	street.ground = G
	street.gf = GF
	street.st = ST
	street.use_storeys()
	street.lit_share = 0.4
	street.homes_lit = 0.05
	for i in 5:
		var m := StandardMaterial3D.new()
		m.albedo_color = [Color(0.7, 0.7, 0.68), Color(0.62, 0.64, 0.66), Color(0.78, 0.72, 0.64), Color(0.66, 0.68, 0.62), Color(0.74, 0.7, 0.7)][i]
		m.roughness = 0.9
		for k in [shell, furn, deco, far]:
			k.set_material("block_%d" % i, m)
	navigation = NavigationAutoBaker.new()
	navigation.name = "Navigation"
	navigation.bake_bounds = AABB(Vector3(NAV_BOUNDS.position.x, -4.0, NAV_BOUNDS.position.y), Vector3(NAV_BOUNDS.size.x, 24.0, NAV_BOUNDS.size.y))
	add_child(navigation)
	geo = Node3D.new()
	geo.name = "Geometry"
	navigation.add_child(geo)
	_freeway()
	_service_area()
	_tunnel()
	_harbour_head()
	_station()
	_perimeters()
	_town()
	_authority_yard()
	_terminal()
	_berth()
	_fort()
	_container_terminal()
	KeelungYards.build(self)   # WP-221
	KeelungHall.build(self)
	SceneGroups.build(self, &"keelung", furn)   # WP-253
	_port_edges()
	_market()
	stall = Stall56.new()
	geo.add_child(stall)
	for r in ROWS:
		_row(r[0], r[1], r[2], r[3], r[4], r[5])
	_aisi()
	_temple()
	_south_blocks()
	_hillside()
	_hills()
	_signs()
	_ship_names()
	shell.build_into(geo, "Shell", true, 1)
	furn.build_into(geo, "Furniture", true, 1)
	var d := Node3D.new()
	d.name = "Detail"
	add_child(d)
	deco.build_into(d, "Detail", false)
	VisibilityLimiter.attach(d, DETAIL_RANGE)
	far.build_into(self, "Far", false)
	VehicleModels.scooters(self, _parked)
	street.build_into(self, "Street")
	for c in CONTAINERS:
		var g : Array[StringName] = []
		if c.size() > 6:
			g.assign(c[6])
		var at_ := VehicleModels.spot(c, _boots)
		containers.append(InteriorKit.container(geo, at_[0], at_[1], at_[2], c[0], load("res://game/items/loot_tables/%s.tres" % c[4]), c[5], g))
	# WP-117: the parcel locker in the Harbour Crew's yard, between their locker and tool cabinet.
	ParcelLocker.make(geo, "keelung_crew", Vector3(125.4, G, -51.0), Vector3(-1, 0, 0))
	# WP-124 stage 3: the 7GO on the harbour road, under the navigation geometry, facing north (-z).
	store = StoreBuilder.build(load(STORE_LAYOUT), null, true)   # Keelung is only ever seen in the outbreak
	store.name = "SevenGoHarbour"
	store.transform = Transform3D(Basis(Vector3.UP, PI), STORE_FRONT)
	geo.add_child(store)
	store.set_meta(&"district", "keelung")
	StoreOutpost.attach(store)
	# WP-152 stage 2: the FamiWay at the service area, facing north across its car park.
	service_store = StoreBuilder.build(load(SERVICE_LAYOUT), null, true)
	service_store.name = "FamiWayServiceArea"
	service_store.transform = Transform3D(Basis(Vector3.UP, PI), SERVICE_FRONT)
	geo.add_child(service_store)
	service_store.set_meta(&"district", "keelung")
	StoreOutpost.attach(service_store)
	_exit()
	car = DrivableCar.new()   # the car Zhen came in: a stand-in, replaced by the vehicle he drives here (WP-065 stage 2)
	car.name = "KeelungCar"
	car.stand_in = true   # a car driven here replaces it (WP-065 stage 2, Vehicles)
	car.fuel = 25.0
	# WP-058 (D-160): a pump on the freeway's shoulder by the arrival (the road back needs fuel).
	pump = FuelPump.place(self, "FreewayPump", PUMP_POS, PI * 0.5)
	car.position = CAR_POS
	car.rotation.y = PI * 0.5   # nose east, toward the tunnel
	add_child(car)
	if GameMode.is_story():
		# WP-088 stage 2: the departures from Keelung (the evacuation ship's gangway landing, the Orient Star's quay).
		departures.append(RouteDeparture.place(self, &"ship", SHIP_DEPARTURE))
		departures.append(RouteDeparture.place(self, &"freighter", FREIGHTER_DEPARTURE))
		# WP-080: Act 3's road to Keelung (story mode only).
		var director := Act3Keelung.new()
		director.name = "Act3Keelung"
		add_child(director)
		small = SmallScenes.new()   # (WP-215: its side stories)
		small.name = "SmallScenes"
		small.region = self
		small.region_id = &"keelung"
		add_child(small)
	# WP-169 stage 1 (D-245): the outbreak along the harbour road and Aisi Road (the freeway is jammed already).
	dressing = RouteDressing.build(geo, [{"rect": ROAD, "y": G}, {"rect": AISI, "y": G, "cars": 0.3}],
		[RouteDressing.around(ARRIVAL), RouteDressing.around(PUMP_POS, 10.0), MARKET.grow(4.0), STORE_CARVE.grow(6.0),
		Rect2(ROAD.position.x - 2.0, ROAD.position.y - 2.0, 40.0, ROAD.size.y + 4.0)], 1692)   # the tunnel mouth
	_zones.call_deferred()
	weather = RegionWeather.setup(self, [ROAD, FREEWAY, AISI], G)   # WP-093 stage 4: the story clock and the weather here too
	# WP-196 (D-268): the harbour (quay walls 4 m) and the sea past its mouth.
	WorldEdge.setup(self, Rect2(-570.0, -480.0, 880.0, 670.0), "nesw", [[BASIN, SEA_Y], [Rect2(-1200.0, QUAY_N - 1200.0, 2400.0, 1200.0), SEA_Y]], -14.0)
	ShaderWarmup.begin(self)      # (WP-240)
	_arrive.call_deferred()


#region The freeway
## The last kilometre of Freeway 3: six lanes and a median barrier between sound barriers; the jam; a bus, a
## jackknifed truck; the gantry for the tunnel.
func _freeway() -> void:
	var f := FREEWAY
	shell.box("paving_dark", Vector3(f.get_center().x, G - 0.25, 0.0), Vector3(f.size.x, 0.5, f.size.y + 4.0))
	deco.box("asphalt", Vector3(f.get_center().x, G + 0.006, 0.0), Vector3(f.size.x, 0.012, f.size.y))
	var white := Color(0.80, 0.79, 0.74)
	for z in [-8.0, -4.0, 4.0, 8.0]:   # lane lines
		for k in int(f.size.x / 10.0):
			street.mark("", Vector3(f.position.x + 5.0 + k * 10.0, G + 0.018, z), 0.0, white, Vector2(4.0, 0.15), 0.8)
	for z in [-11.4, 11.4, -0.75, 0.75]:   # the shoulders' lines, the median's in yellow
		for k in int(f.size.x / 5.0):
			street.mark("", Vector3(f.position.x + 2.5 + k * 5.0, G + 0.018, z), 0.0, white if absf(z) > 2.0 else Color(0.86, 0.64, 0.14), Vector2(5.0, 0.15), 0.82)
	for k in 26:   # tyre marks, patches
		var at := Vector3(f.position.x + 6.0 + _rand(Vector3(k, 1, 0), 81) * (f.size.x - 12.0), G + 0.016, (_rand(Vector3(k, 2, 0), 81) - 0.5) * 20.0)
		if k % 2:          # somebody braked: two wheels' worth
			var long := 3.0 + 9.0 * _rand(at, 82)
			for side : float in [-0.75, 0.75]:
				street.mark("", at + Vector3(0, 0, side), 0.0, Color(0.045, 0.045, 0.048), Vector2(long, 0.2), 0.9)
		else:              # the road mended: a shade darker or lighter, not black (WP-238: they looked like soot)
			street.mark("", at, 0.12 * sin(k * 3.0), StreetKit.MENDED if k % 3 else StreetKit.MENDED_OLD, Vector2(3.0 + 9.0 * _rand(at, 82), 2.0), 0.1)
	furn.solid_box("concrete", Vector3(f.get_center().x, 0.45, 0.0), Vector3(f.size.x, 0.9, 0.6))   # the median barrier
	for k in int(f.size.x / 4.0):
		street.part("guard_rail", Transform3D(Basis.IDENTITY, Vector3(f.position.x + 2.0 + k * 4.0, G, 0.0)), Color.WHITE, 0.5)
	# The sound barriers; the south one open at the service area's slip road (WP-152 stage 2).
	shell.solid_box("corrugated_grey", Vector3(f.get_center().x, 2.25, f.position.y - 0.25), Vector3(f.size.x, 4.5, 0.3))
	for r in [Vector2(f.position.x, SLIP.x), Vector2(SLIP.y, f.end.x)]:
		shell.solid_box("corrugated_grey", Vector3((r.x + r.y) * 0.5, 2.25, f.end.y + 0.25), Vector3(r.y - r.x, 4.5, 0.3))
	for k in int(f.size.x / 4.0) + 1:
		var x := f.position.x + 2.0 + k * 4.0
		if x < f.end.x:
			street.part("noise_wall", Transform3D(Basis.IDENTITY, Vector3(x, G, f.position.y - 0.25)), Color.WHITE, 0.5)
			if x < SLIP.x + 0.1 or x > SLIP.y - 0.1:
				street.part("noise_wall", Transform3D(Basis(Vector3.UP, PI), Vector3(x, G, f.end.y + 0.25)), Color.WHITE, 0.5)
		if k % 5 == 2:
			street.part("weeds", Transform3D(Basis.IDENTITY, Vector3(x, G, f.position.y + 0.02)), Color.WHITE, 0.4)
			street.part("drain", Transform3D(Basis.IDENTITY, Vector3(x, G + 0.012, f.position.y + 0.5)), Color.WHITE, 0.6)
			street.part("weeds", Transform3D(Basis(Vector3.UP, PI), Vector3(x + 1.0, G, f.end.y - 0.02)), Color.WHITE, 0.4)
	for k in 10:   # lamps on the median
		var x := f.position.x + 12.0 + k * 22.0
		street.part("lamp_road", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0.85, 0.0)), Color.WHITE, 0.4)
		if k % 2 == 0:
			street._light(Vector3(x, 9.6, 1.5), Color(1.0, 0.82, 0.55), 20.0, 2.0)
	_wild_banks()
	var cols := ["car_paint_white", "car_paint_silver", "car_paint_red", "car_paint_blue"]
	for c in JAM:
		var p := Vector3(c[0], G, c[1])
		var b := Basis(Vector3.UP, float(c[2]))
		VehicleModels.leave_searched(self, furn, Transform3D(b * Basis(Vector3.UP, PI * 0.5), p), cols[int(c[3])], CONTAINERS, _boots)
		jam_cars += 1
	# A bus and a jackknifed truck across two lanes.
	VehicleModels.leave(self, furn, VehicleModels.along_x(Vector3(-436.0, G, -6.2)), "bus")
	var trailer := Basis(Vector3.UP, 0.7)
	VehicleModels.leave(self, furn, Transform3D(trailer * Basis(Vector3.UP, PI * 0.5), Vector3(-395.0, G, -1.0) + trailer.x * 4.6), "semi", "", Color(0.45, 0.10, 0.07))
	# The gantry for the tunnel.
	for z in [f.position.y + 0.6, f.end.y - 0.6]:
		furn.solid_box("steel_brushed", Vector3(-470.0, 4.0, z), Vector3(0.4, 8.0, 0.4))
		for dx in [-0.4, 0.4]:
			furn.cylinder("steel_brushed", Vector3(-470.0 + dx, G, z), 0.13, 0.13, 8.4, 8)
		for k in 6:
			deco.tube("steel_brushed", Vector3(-470.4, 0.6 + k * 1.3, z), Vector3(-469.6, 1.9 + k * 1.3, z), 0.045, 5)
	for dy in [0.0, 0.9]:
		for dx in [-0.4, 0.4]:
			deco.tube("steel_brushed", Vector3(-470.0 + dx, 7.35 + dy, f.position.y + 0.6), Vector3(-470.0 + dx, 7.35 + dy, f.end.y - 0.6), 0.08, 6)
	for k in 18:
		var z := f.position.y + 0.6 + k * (f.size.y - 1.2) / 18.0
		deco.tube("steel_brushed", Vector3(-470.0 + (0.4 if k % 2 else -0.4), 7.35, z), Vector3(-470.0 + (0.4 if k % 2 else -0.4), 8.25, z + (f.size.y - 1.2) / 18.0), 0.035, 5)
	# The way back west: the road's end past the exit.
	shell.box("concrete", Vector3(f.position.x - 0.2, 2.25, 0.0), Vector3(0.4, 4.5, f.size.y + 1.0))


## Wooded banks beyond the freeway's sound barriers, and round the service area.
func _wild_banks() -> void:
	for b : Array in [[Rect2(-620.0, -110.0, 290.0, 96.0), 34.0, {"s": 2.4}], [Rect2(-446.0, 14.0, 116.0, 120.0), 30.0, {"n": 2.4, "w": 2.4}], [Rect2(-620.0, 60.0, 176.0, 110.0), 32.0, {"n": 3.0}],
			[Rect2(-620.0, 14.0, 95.0, 46.5), 14.0, {"n": 2.4, "e": 3.0}]]:
		var m := StreetKit.hillside(b[0], b[1], b[2], [], 7.0)
		m.name = "Bank"
		add_child(m)
		add_child(StreetKit.hill_woods(b[0], b[1], b[2], [], [], [], 46.0))
		street.hill_foot(b[0], G - 0.2, b[1], b[2], {}, 26, 20.0)
#endregion


#region The service area
## The service area (WP-152 stage 2, D-220): the slip road through the barrier, the car park (asphalt, bays
## along its west and east sides, a tour bus and three cars left in them), barriers round it, two lamps, and the
## green sign on the freeway's shoulder before the slip road. The store is built with the rest (_ready).
func _service_area() -> void:
	var a := SERVICE
	shell.box("paving_dark", Vector3(a.get_center().x, G - 0.25, a.get_center().y), Vector3(a.size.x, 0.5, a.size.y))
	# The asphalt stops short of the store's front (z 42, its awning's edge): it ran into the sales floor (0205).
	var az0 := a.position.y + 1.0
	var az1 := SERVICE_FRONT.z - 2.0
	deco.box("asphalt", Vector3(a.get_center().x, G + 0.006, (az0 + az1) * 0.5), Vector3(a.size.x - 2.0, 0.012, az1 - az0))
	deco.box("asphalt", Vector3((SLIP.x + SLIP.y) * 0.5, G + 0.006, FREEWAY.end.y + 1.0), Vector3(SLIP.y - SLIP.x, 0.012, 2.0))   # the slip road
	# Barriers round it (west, south, east), up to the freeway's.
	var z0 := FREEWAY.end.y + 0.1
	for x in [a.position.x - 0.15, a.end.x + 0.15]:
		shell.solid_box("corrugated_grey", Vector3(x, 2.25, (z0 + a.end.y) * 0.5), Vector3(0.3, 4.5, a.end.y - z0))
		for k in 12:
			street.part("noise_wall", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3((a.end.y - z0) / 48.0, 1, 1)), Vector3(x, G, z0 + (k + 0.5) * (a.end.y - z0) / 12.0)), Color.WHITE, 0.5)
	shell.solid_box("corrugated_grey", Vector3(a.get_center().x, 2.25, a.end.y + 0.15), Vector3(a.size.x + 0.6, 4.5, 0.3))
	for k in 19:
		street.part("noise_wall", Transform3D(Basis.IDENTITY, Vector3(a.position.x + 2.0 + k * 4.0, G, a.end.y + 0.15)), Color.WHITE, 0.5)
	# Bays along the west and east sides: lines every 2.6 m, 5 m deep.
	for side in [[a.position.x + 1.0, 1.0], [a.end.x - 1.0, -1.0]]:
		for k in 8:
			street.mark("", Vector3(side[0] + side[1] * 2.5, G + 0.018, a.position.y + 6.0 + k * 2.6), 0.0, Color(0.80, 0.79, 0.74), Vector2(5.0, 0.12), 0.8)
	# A tour bus nose-in at the west side, three cars left in the east bays.
	VehicleModels.leave(self, furn, Transform3D(Basis.IDENTITY, Vector3(a.position.x + 7.0, G, a.position.y + 12.0)), "bus")
	var cols := ["car_paint_silver", "car_paint_blue", "car_paint_red"]
	for k in 3:
		var p := Vector3(a.end.x - 3.6, G, a.position.y + 7.3 + [0, 2, 5][k] * 2.6)
		var b := Basis(Vector3.UP, PI * 0.5 + [0.04, -0.06, 0.1][k])
		VehicleModels.leave(self, furn, Transform3D(b * Basis(Vector3.UP, PI * 0.5), p), cols[k])
	# Two lamps.
	for x in [a.position.x + 24.0, a.end.x - 20.0]:
		street.part("lamp_road", Transform3D(Basis.from_scale(Vector3(1.0, 0.85, 1.0)), Vector3(x, G, a.position.y + 20.0)), Color.WHITE, 0.4)
		furn.solid_box("steel_brushed", Vector3(x, 2.0, a.position.y + 20.0), Vector3(0.26, 4.0, 0.26))
		street._light(Vector3(x, 8.2, a.position.y + 20.0), Color(1.0, 0.86, 0.62), 18.0, 2.0)
	for k in 3:   # trees in the corners, a drinks machine, bins
		_tree(Vector3([a.position.x + 3.0, a.end.x - 3.0, a.position.x + 4.0][k], G, [a.end.y - 4.0, a.end.y - 5.0, a.position.y + 36.0][k]), 1.0)
	street.part("vending", Transform3D(Basis(Vector3.UP, PI), Vector3(SERVICE_FRONT.x + 9.6, G, SERVICE_FRONT.z + 0.4)), Color(0.70, 0.10, 0.08), 0.3)
	furn.solid_box("steel_brushed", Vector3(SERVICE_FRONT.x + 9.6, 0.95, SERVICE_FRONT.z + 0.4), Vector3(1.0, 1.9, 0.8))
	# The green sign on the south shoulder before the slip road, facing the traffic from the west.
	var sx := SLIP.x - 14.0
	var sz := FREEWAY.end.y - 1.4
	for dz in [-1.3, 1.3]:
		furn.box("steel_brushed", Vector3(sx, 1.6, sz + dz), Vector3(0.15, 3.2, 0.15))
	furn.box("sign_green", Vector3(sx, 3.8, sz), Vector3(0.1, 1.6, 3.4))
	var l := Label3D.new()
	l.name = "ServiceAreaSign"
	l.text = "服務區\nSERVICE AREA  →"
	l.font = FONT
	l.font_size = 72
	l.pixel_size = 0.0045
	l.position = Vector3(sx - 0.07, 3.8, sz)
	l.rotation.y = -PI * 0.5
	add_child(l)
	labels.append(l)
#endregion


#region The tunnel and its hill
## The hill: around the bore and over it. The bore: asphalt, tiled walls, a lit strip down the ceiling (every
## other lamp dead), emergency niches; the portals.
func _tunnel() -> void:
	var h := HILL
	var hz := BORE_W * 0.5
	for r in [Rect2(h.position.x, h.position.y, h.size.x, h.size.y * 0.5 - hz), Rect2(h.position.x, hz, h.size.x, h.size.y * 0.5 - hz)]:
		shell.solid_box("hill", Vector3(r.get_center().x, HILL_H * 0.5, r.get_center().y), Vector3(r.size.x, HILL_H, r.size.y))   # its wooded slopes: _hills
	shell.solid_box("hill", Vector3(h.get_center().x, (BORE_H + HILL_H) * 0.5, 0.0), Vector3(h.size.x, HILL_H - BORE_H, BORE_W))
	shell.box("asphalt", Vector3(h.get_center().x, G - 0.25, 0.0), Vector3(h.size.x, 0.5, BORE_W))
	for z in [-hz + 0.01, hz - 0.01]:
		deco.box("tile_tunnel", Vector3(h.get_center().x, 2.2, z), Vector3(h.size.x, 4.4, 0.02))
		# Above the tiles to the ceiling, bare concrete: the hill's painted hillside showed there (WP-193).
		if BORE_H > 4.45:
			deco.box("concrete_dark", Vector3(h.get_center().x, (4.4 + BORE_H) * 0.5, z), Vector3(h.size.x, BORE_H - 4.4 - 0.02, 0.02))
	deco.box("concrete_dark", Vector3(h.get_center().x, BORE_H - 0.01, 0.0), Vector3(h.size.x, 0.02, BORE_W))
	for k in int(h.size.x / 12.0):
		var x := h.position.x + 6.0 + k * 12.0
		var lit := k % 2 == 0
		deco.box("glare" if lit else "black_metal", Vector3(x, BORE_H - 0.06, 0.0), Vector3(2.4, 0.08, 0.4))
		if lit:
			_light(Vector3(x, BORE_H - 0.5, 0.0), Color(1.0, 0.86, 0.6), 0.9, 11.0)
	for x in [h.position.x + 40.0, h.end.x - 40.0]:   # emergency niches (a phone, a red light)
		deco.box("fabric_red", Vector3(x, 1.4, -hz + 0.03), Vector3(0.6, 0.8, 0.04))
	for dz in [-0.12, 0.12]:
		for k in int(h.size.x / 5.0):
			street.mark("", Vector3(h.position.x + 2.5 + k * 5.0, G + 0.018, dz), 0.0, Color(0.86, 0.64, 0.14), Vector2(5.0, 0.11), 0.85)
	for z in [-hz + 0.36, hz - 0.36]:   # a kerb along the walls, a cable tray above the tiles, exit lights
		deco.box("concrete", Vector3(h.get_center().x, 0.11, z), Vector3(h.size.x, 0.22, 0.66))
		deco.box("steel_brushed", Vector3(h.get_center().x, 4.75, z * 1.035), Vector3(h.size.x, 0.12, 0.22))
		deco.tube("black_metal", Vector3(h.position.x, 4.88, z * 1.03), Vector3(h.end.x, 4.88, z * 1.03), 0.045, 5)
		for k in 7:
			street.mark("", Vector3(h.position.x + 10.0 + k * 20.0, G + 0.018, z * 0.91), 0.0, Color(0.80, 0.79, 0.74), Vector2(5.0, 0.12), 0.8)
	for x in [h.position.x, h.end.x]:   # the portals' concrete faces, and 14 m of concrete behind them under the hill
		var inward := 1.0 if x == h.position.x else -1.0
		street.walls.box(street._m("raw"), Vector3(x + inward * 7.0, 12.06, 0.0), Vector3(14.0, 0.24, BORE_W + 8.0))
		for z in [-hz - 4.0, hz + 4.0]:
			street.walls.box(street._m("raw"), Vector3(x + inward * 7.0, 8.0, z), Vector3(14.0, 8.0, 0.24))
			street.walls.box(street._m("raw"), Vector3(x - inward * 0.24, 6.1, z + signf(z) * 2.4), Vector3(0.48, 12.2, 4.8))   # wing walls against the slope
		var s := -1.0 if x == h.position.x else 1.0
		shell.box("concrete", Vector3(x + s * 0.3, (BORE_H + 12.0) * 0.5, 0.0), Vector3(0.6, 12.0 - BORE_H, BORE_W + 8.0))
		for z in [-hz - 2.0, hz + 2.0]:
			shell.box("concrete", Vector3(x + s * 0.3, 6.0, z), Vector3(0.6, 12.0, 4.0))
#endregion


#region The harbour head
## The road from the tunnel along the harbour head; the plaza at the water; the inner harbour, its quays, the
## sea beyond its mouth; the hills around it.
func _harbour_head() -> void:
	var r := ROAD
	# The ground from the quays' walls (z -16) to the town's south edge: the road, pavements, forecourt, lanes.
	shell.box("paving", Vector3(r.get_center().x, G - 0.25, (AUTHORITY_Z + SOUTH_Z) * 0.5), Vector3(r.size.x, 0.5, SOUTH_Z - AUTHORITY_Z))
	deco.box("asphalt", Vector3(r.get_center().x, G + 0.006, 0.0), Vector3(r.size.x, 0.012, r.size.y))
	street.road(Rect2(r.position.x, r.position.y, r.size.x, r.size.y), G + 0.018, true)
	for z in [-6.0, 6.0]:
		for k in int(r.size.x / 10.0):
			street.mark("", Vector3(r.position.x + 5.0 + k * 10.0, G + 0.018, z), 0.0, Color(0.80, 0.79, 0.74), Vector2(4.0, 0.14), 0.8)
	for x in [-100.0, 14.0, 62.0]:   # crossings: the Authority's gate, the plaza, the market
		for k in 18:
			street.mark("", Vector3(x, G + 0.019, -10.6 + k * 1.25), 0.0, Color(0.80, 0.79, 0.74), Vector2(3.6, 0.55), 0.78)
	for m : Array in [["慢", -170.0, 3.0, -PI * 0.5], ["30", 100.0, 3.0, -PI * 0.5], ["慢", 120.0, -3.0, PI * 0.5]]:
		street.mark(m[0], Vector3(m[1], G + 0.018, m[2]), m[3])
	for z in [r.position.y, r.end.y]:   # astride the asphalt's edge (WP-093: an edge flush with it flickered)
		deco.box("curb", Vector3(r.get_center().x, G + 0.02, z), Vector3(r.size.x, 0.04, 0.2))
	# The plaza, its railing along the water.
	var p := PLAZA
	# From the harbour wall's outer face: the wall's top is the plaza's edge (WP-093).
	shell.box("paving", Vector3(p.get_center().x, G - 0.25, (p.position.y + 0.5 + AUTHORITY_Z) * 0.5), Vector3(p.size.x, 0.5, AUTHORITY_Z - p.position.y - 0.5))
	deco.box("granite_walk", Vector3(p.get_center().x, G + 0.01, p.get_center().y), Vector3(p.size.x, 0.02, p.size.y))
	deco.box("plank", Vector3(p.get_center().x, G + 0.022, p.position.y + 3.2), Vector3(p.size.x - 0.6, 0.02, 5.4))   # a boardwalk along the water
	for rail : Vector2 in [Vector2(p.position.x, HARBOUR_STEPS.x), Vector2(HARBOUR_STEPS.y, p.end.x)]:
		street.railing(Vector3(rail.x, G, p.position.y + 0.3), Vector3(rail.y, G, p.position.y + 0.3))
	for k in 8:   # broad steps down into the water, where one lets a lantern go
		var y := G - 0.22 * (k + 1)
		shell.box("granite_walk", Vector3((HARBOUR_STEPS.x + HARBOUR_STEPS.y) * 0.5, y - 1.0, p.position.y - 0.21 - 0.42 * k), Vector3(HARBOUR_STEPS.y - HARBOUR_STEPS.x, 2.0, 0.42))
	for x : float in [HARBOUR_STEPS.x - 0.16, HARBOUR_STEPS.y + 0.16]:
		shell.box("concrete", Vector3(x, -1.7, p.position.y - 1.75), Vector3(0.32, 3.6, 3.5))
	for k in 6:
		var at := Vector3(p.position.x + 10.0 + k * 20.0, G, p.end.y - 3.0)
		_tree(at, 1.0, "palm" if k % 2 else "tree_camphor")
		street.walls.box(street._m("raw"), at + Vector3(0, 0.12, 0), Vector3(2.4, 0.24, 2.4))
		street.part("park_bench", Transform3D(Basis(Vector3.UP, PI), Vector3(p.position.x + 20.0 + k * 20.0, G + 0.02, p.position.y + 3.0)), Color.WHITE, 0.4)
		furn.solid_box("wood_dark", Vector3(p.position.x + 20.0 + k * 20.0, 0.25, p.position.y + 3.0), Vector3(1.8, 0.5, 0.5))
		street.part("lamp_river", Transform3D(Basis.from_scale(Vector3(1.0, 1.1, 1.0)), Vector3(p.position.x + 4.0 + k * 20.0, G, p.position.y + 1.1)), Color.WHITE, 0.4)
		street._light(Vector3(p.position.x + 4.0 + k * 20.0, 4.2, p.position.y + 1.6), Color(1.0, 0.90, 0.72), 13.0, 1.4)
		if k % 2 == 0:
			street.part("lifebuoy", Transform3D(Basis(Vector3.UP, PI), Vector3(p.position.x + 13.0 + k * 20.0, G, p.position.y + 0.42)), Color.WHITE, 0.3)
		street.part("bollard", Transform3D(Basis(Vector3.UP, k * 1.3), Vector3(p.position.x + 8.0 + k * 20.0, G, p.position.y + 0.75)), Color.WHITE, 0.4)
	street.part("kiosk", Transform3D(Basis.IDENTITY, Vector3(30.0, G, -21.4)), Color(0.80, 0.36, 0.08), 0.35)   # the snack stall
	furn.solid_box("white_paint", Vector3(30.0, 1.25, -21.4), Vector3(3.0, 2.5, 2.2))
	for k in 3:
		street.part("parasol", Transform3D(Basis(Vector3.UP, k * 0.8), Vector3(35.0 + k * 4.2, G, -19.0 - (k % 2) * 2.6)), [Color(0.10, 0.34, 0.58), Color(0.72, 0.36, 0.06)][k % 2], 0.35)
		furn.solid_box("wood_light", Vector3(35.0 + k * 4.2, 0.38, -19.0 - (k % 2) * 2.6), Vector3(0.7, 0.76, 0.7))
	for k in 5:   # fishing boats and a sampan tied up under the plaza
		street.part("boat_fishing" if k != 2 else "boat_small", Transform3D(Basis(Vector3.UP, 0.08 * sin(k * 2.0) + (PI if k % 2 else 0.0)), Vector3(-44.0 + k * 19.0, SEA_Y, p.position.y - 2.8 - (k % 2) * 0.5)), [Color(0.60, 0.16, 0.10), Color(0.08, 0.30, 0.34), Color(0.70, 0.55, 0.14), Color(0.10, 0.24, 0.50), Color(0.12, 0.34, 0.26)][k], 0.5)
	# The inner harbour: the water, its bed, the quay walls down to it; the sea past the mouth.
	var b := BASIN
	far.box("sea", Vector3(b.get_center().x, SEA_Y, b.get_center().y), Vector3(b.size.x, 0.05, b.size.y))
	far.box("sea", Vector3(0.0, SEA_Y - 0.01, b.position.y - 600.0), Vector3(2400.0, 0.05, 1200.0))
	shell.box("concrete_dark", Vector3(b.get_center().x, -4.25, b.get_center().y), Vector3(b.size.x, 0.5, b.size.y))
	shell.box("concrete", Vector3(b.get_center().x, -2.0, b.end.y + 0.25), Vector3(b.size.x, 4.0, 0.5))
	for x in [b.position.x - 0.25, b.end.x + 0.25]:
		shell.box("concrete", Vector3(x, -2.0, b.get_center().y), Vector3(0.5, 4.0, b.size.y))
	# The quays either side of the water (their land: the Authority's west, the Crew's east; stage 2).
	# They stop at the quay walls' outer faces: the walls' tops are the quays' edges (WP-093: they overlapped and flickered).
	for x in [AUTHORITY_X.x, CREW_X.x]:
		var w : float = (b.position.x - 0.5 - AUTHORITY_X.x) if x == AUTHORITY_X.x else (CREW_X.y - b.end.x - 0.5)
		var cx : float = (AUTHORITY_X.x + b.position.x - 0.5) * 0.5 if x == AUTHORITY_X.x else (b.end.x + 0.5 + CREW_X.y) * 0.5
		shell.box("quay_slabs", Vector3(cx, G - 0.25, (b.position.y + AUTHORITY_Z) * 0.5), Vector3(w, 0.5, AUTHORITY_Z - b.position.y))
	# Ships at the quays: the evacuation ship (west: a white coast guard cutter, bow to the sea), the Orient Star (east, stern to the sea).
	street.part("ship_cutter", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-48.4, SEA_Y, -300.0)), Color.WHITE, 0.3)
	street.part("ship_freighter", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(47.6, SEA_Y, -250.0)), Color.WHITE, 0.55)
	for k in 8:   # deck lights along both ships
		far.box("glare", Vector3(-54.2, 6.9, -352.0 + k * 11.0), Vector3(0.3, 0.3, 0.6))
		far.box("emissive_amber", Vector3(56.4, 6.6, -296.0 + k * 15.0), Vector3(0.3, 0.3, 0.6))
	_light(Vector3(-48.0, 14.0, -300.0), Color(1.0, 0.97, 0.9), 2.0, 40.0, true)
	for z in [-352.0, -330.0, -262.0, -244.0]:   # mooring lines to the quay's bollards
		street.cable(Vector3(-57.0, 5.6, z), Vector3(-61.0, 0.4, z + (9.0 if z < -300.0 else -9.0)), 0.5, 0.045)
	for z in [-316.0, -300.0, -204.0, -186.0]:
		street.cable(Vector3(57.2, 5.2, z), Vector3(61.0, 0.4, z + (9.0 if z < -250.0 else -9.0)), 0.5, 0.045)
	for z in [-340.0, -290.0, -240.0]:   # floodlights over the berth
		street.part("mast_light", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.6, 0.5, 0.6)), Vector3(-88.0, G, z)), Color.WHITE, 0.4)
		furn.solid_box("black_metal", Vector3(-88.0, 2.0, z), Vector3(0.4, 4.0, 0.4))
		deco.box("glare", Vector3(-87.5, G + 9.2, z), Vector3(0.10, 0.6, 1.7))
		_light(Vector3(-84.0, G + 8.5, z), Color(1.0, 0.95, 0.85), 2.2, 30.0, true)
	_light(Vector3(48.0, 10.0, -250.0), Color(1.0, 0.8, 0.5), 1.6, 34.0, true)
	for side in [-1.0, 1.0]:   # the gangways, raised against the hulls: treads, rails, wheels
		var foot := Vector3(side * 61.2, 1.2, (-300.0 if side < 0.0 else -260.0) + 5.0)
		var head := Vector3(side * 57.6, 5.9, (-300.0 if side < 0.0 else -260.0) - 4.6)
		var d := head - foot
		var turn := Basis.looking_at(d, Vector3.UP)
		street.walls.box(street._m("tin_grey"), (foot + head) * 0.5, Vector3(1.1, 0.10, d.length()), turn)
		for sx in [-0.55, 0.55]:
			for h in [0.55, 1.05]:
				street.walls.wire("cable", foot + turn * Vector3(sx, h, 0), head + turn * Vector3(sx, h, 0), 0.028)
			for k in 7:
				var q := foot.lerp(head, k / 6.0) + turn * Vector3(sx, 0, 0)
				street.walls.wire("cable", q, q + turn * Vector3(0, 1.05, 0), 0.022)


## Keelung Station: a long glass-fronted hall south of the road, its forecourt, the bus shelter.
func _station() -> void:
	var s := STATION
	shell.box("terminal_wall", Vector3(s.get_center().x, 7.0, s.get_center().y), Vector3(s.size.x, 14.0, s.size.y))
	var at := StreetKit.along_x(s.position.x, s.end.x, s.position.y, -1.0)
	for k in 18:   # a hall of glass, its doors in the middle
		street.part("glazing_door" if k in [4, 8, 9, 13] else "glazing", StreetKit.at_wall(at, 6.0 + k * 4.0, G, 0.06), Color.WHITE, 0.45)
	for k in 27:   # upright fins of timber-coloured steel over the glass
		street._box(at, "station_fin", Vector3(3.6 + k * 2.72, 7.6, 0.0), Vector3(3.76 + k * 2.72, 13.2, 0.55))
	var fin := StandardMaterial3D.new()
	fin.albedo_color = Color(0.42, 0.28, 0.17)
	fin.roughness = 0.7
	street.walls.set_material("station_fin", fin)
	street._box(at, "paint_white", Vector3(2.0, 7.02, 0.0), Vector3(78.0, 7.6, 1.6))
	street._box(at, "paint_white", Vector3(2.0, 13.2, 0.0), Vector3(78.0, 13.7, 1.2))
	for e : Array in [[s.position.x, -1.0], [s.end.x, 1.0]]:
		for k in 5:
			for f in 3:
				street.part("win_strip" if (k + f) % 2 else "win_strip_b", StreetKit.at_wall(StreetKit.along_z(s.position.y, s.end.y, e[0], e[1]), 3.4 + k * 5.6, 2.4 + f * 3.9, 0.05), Color.WHITE, 0.5)
	deco.box("concrete_dark", Vector3(s.get_center().x, 14.2, s.get_center().y), Vector3(s.size.x + 2.0, 0.4, s.size.y + 2.0))
	for k in 5:
		street.part("ac_stack", Transform3D(Basis.from_scale(Vector3(2.0, 1.2, 1.6)), Vector3(s.position.x + 12.0 + k * 14.0, 14.4, s.get_center().y + 4.0 * (k % 2))), Color.WHITE, 0.5)
	deco.box("granite_walk", Vector3(s.get_center().x, G + 0.01, (ROAD.end.y + s.position.y) * 0.5), Vector3(s.size.x, 0.02, s.position.y - ROAD.end.y))
	street.part("bus_shelter", Transform3D(Basis(Vector3.UP, PI), Vector3(-11.0, G, 14.8)), Color.WHITE, 0.4)   # the bus shelter (clear of the alley's mouth)
	furn.solid_box("steel_brushed", Vector3(-11.0, 1.3, 15.42), Vector3(5.2, 2.6, 0.12))
	furn.solid_box("steel_brushed", Vector3(-13.5, 1.2, 14.8), Vector3(0.16, 2.1, 1.3))
	street.part("counter_kitchen", Transform3D(Basis(Vector3.UP, PI), Vector3(-64.0, G, 15.6)), Color.WHITE, 0.4)     # the kiosk's counter, its awning
	furn.solid_box("wood_light", Vector3(-64.0, 0.5, 15.6), Vector3(2.8, 1.0, 0.8))
	street.part("tarp", Transform3D(Basis.from_scale(Vector3(0.60, 0.6, 0.24)), Vector3(-64.0, 2.75, 16.4)), Color(0.70, 0.12, 0.09), 0.4)
	for x in [-65.8, -62.2]:
		furn.box("black_metal", Vector3(x, 1.3, 15.3), Vector3(0.06, 2.6, 0.06))
	for k in 5:   # what was left before the doors when the last train had gone
		street.part(["litter_case", "bags", "litter_box", "seats", "barricade"][k], Transform3D(Basis(Vector3.UP, k * 1.2), Vector3([-90.0, -84.5, -52.0, -40.0, -71.0][k], G + 0.02, [15.4, 16.6, 16.2, 16.9, 14.2][k])), Color(0.3, 0.12, 0.1), 0.4)
	for k in 11:
		_parked.append([Transform3D(Basis(Vector3.UP, 0.32 + 0.08 * sin(k * 2.0)), Vector3(-46.0 + k * 0.85, G + 0.01, 13.4)), ["car_paint_white", "black_metal", "car_paint_red", "car_paint_silver", "car_paint_blue"][k % 5]])
#endregion


#region The perimeters, the town, the edges
## The Port Authority's wall of containers along the west quay's head, floodlit (the gate shut: stage 2);
## the Harbour Crew's fence along the east quay's (stage 2); Rensan Road barricaded (stage 3).
func _perimeters() -> void:
	var cols := ["container_red", "container_blue", "container_green"]
	var x := AUTHORITY_X.x
	var k := 0
	while x < AUTHORITY_X.y - 0.1:
		var w := minf(12.2, AUTHORITY_X.y - x)
		if x + w > AUTHORITY_GATE.x and x < AUTHORITY_GATE.y:   # the gate: open (stage 2), its two leaves swung in, a beam over it
			var gw := AUTHORITY_GATE.y - AUTHORITY_GATE.x
			for side in [0.0, 1.0]:
				var hinge := Vector3(AUTHORITY_GATE.x if side == 0.0 else AUTHORITY_GATE.y, 2.0, AUTHORITY_Z - 0.4)
				var dir := Vector3(0, 0, -1)   # swung inward, against the containers' ends
				furn.box("steel_brushed", hinge + dir * gw * 0.25 + Vector3(0.3 if side == 0.0 else -0.3, 0, 0), Vector3(0.2, 4.0, gw * 0.5))
			for gx in [AUTHORITY_GATE.x, AUTHORITY_GATE.y]:
				furn.box("black_metal", Vector3(gx, 2.9, AUTHORITY_Z), Vector3(0.4, 5.8, 0.4))
			furn.box("black_metal", Vector3((AUTHORITY_GATE.x + AUTHORITY_GATE.y) * 0.5, 5.05, AUTHORITY_Z), Vector3(gw, 1.2, 0.3))
			x = AUTHORITY_GATE.y
			continue
		w = minf(w, (AUTHORITY_GATE.x - x) if x < AUTHORITY_GATE.x else w)
		shell.solid_box(cols[k % 3], Vector3(x + w * 0.5, 1.3, AUTHORITY_Z - 1.2), Vector3(w - 0.02, 2.6, 2.4))
		_container(Vector3(x + w * 0.5, G, AUTHORITY_Z - 1.2), 0.0, w - 0.04, k)
		if k % 2 == 0:
			_container(Vector3(x + w * 0.5, 2.6, AUTHORITY_Z - 1.2), 0.02, w - 0.1, k + 1)
		for i in 5:   # wire along the top
			street.walls.wire("cable", Vector3(x + w * i / 5.0, 2.65 + (2.6 if k % 2 == 0 else 0.0), AUTHORITY_Z - 0.4 + 0.3 * (i % 2)), Vector3(x + w * (i + 1) / 5.0, 2.95 + (2.6 if k % 2 == 0 else 0.0), AUTHORITY_Z - 0.1 - 0.3 * (i % 2)), 0.02)
		for s in 5:
			street.part("sandbags", Transform3D(Basis(Vector3.UP, PI * (s % 2)), Vector3(x + 1.2 + s * 2.3, G, AUTHORITY_Z + 0.5)), Color.WHITE, 0.4)
		furn.solid_box("sandbag", Vector3(x + w * 0.5, 0.45, AUTHORITY_Z + 0.5), Vector3(w - 0.6, 0.9, 0.7))
		x += w
		k += 1
	for m in 7:   # the floodlight masts behind the wall (lit like a fortress)
		var mx := AUTHORITY_X.x + 10.0 + m * 19.0
		street.part("mast_light", Transform3D(Basis.IDENTITY, Vector3(mx, G, AUTHORITY_Z - 8.0)), Color.WHITE, 0.4)
		furn.solid_box("steel_brushed", Vector3(mx, 3.0, AUTHORITY_Z - 8.0), Vector3(0.6, 6.0, 0.6))
		for lx in [-1.0, 0.0, 1.0]:
			for ly in [17.86, 18.86]:
				deco.box("glare", Vector3(mx + lx, ly, AUTHORITY_Z - 7.42), Vector3(0.66, 0.50, 0.03), Basis(Vector3.RIGHT, 0.49))
		var l := SpotLight3D.new()
		l.position = Vector3(mx, 17.6, AUTHORITY_Z - 7.0)
		l.rotation = Vector3(-0.7, PI, 0.0)   # down, and out over the wall toward the road
		l.light_color = Color(1.0, 0.97, 0.88)
		l.light_energy = 14.0
		l.spot_range = 90.0
		l.spot_angle = 52.0
		l.shadow_enabled = false
		add_child(l)
		StreetLights.at_dusk(l)
		floodlights += 1
	for m in 4:   # the wash of light over the wall and the terminal behind it
		_light(Vector3(AUTHORITY_X.x + 20.0 + m * 32.0, 10.0, AUTHORITY_Z - 14.0), Color(1.0, 0.95, 0.85), 2.5, 40.0, true)
	for b in AUTHORITY_BLOCKS:   # the terminal and its buildings behind (not reached yet)
		var r : Rect2 = b[0]
		shell.box("terminal_wall", Vector3(r.get_center().x, b[1] * 0.5, r.get_center().y), Vector3(r.size.x, b[1], r.size.y))
		for f4 in 2:
			for k4 in 6:
				street.part("win_strip", StreetKit.at_wall(StreetKit.along_x(r.position.x, r.end.x, r.end.y, 1.0), 3.0 + k4 * 4.8, 1.9 + f4 * 4.0, 0.05), Color.WHITE, 0.5)
		for k4 in 7:   # the barracks' windows on the yard
			for f4 in 2:
				street.part("win_strip" if (k4 + f4) % 2 else "win_strip_b", StreetKit.at_wall(StreetKit.along_z(r.position.y, r.end.y, r.end.x, 1.0), 8.0 + k4 * 12.0, 1.9 + f4 * 4.0, 0.05), Color.WHITE, 0.5)
	# The Harbour Crew's fence: chain-link on posts, a padlocked gate.
	for r in [Vector2(CREW_X.x, CREW_GATE.x), Vector2(CREW_GATE.y, CREW_X.y)]:   # broken open between (stage 2)
		shell.box("chainlink", Vector3((r.x + r.y) * 0.5, 1.6, CREW_Z), Vector3(r.y - r.x, 3.2, 0.06))
		deco.box("steel_brushed", Vector3((r.x + r.y) * 0.5, 3.25, CREW_Z), Vector3(r.y - r.x, 0.1, 0.1))
	for k2 in int((CREW_X.y - CREW_X.x) / 3.0) + 1:
		var px := CREW_X.x + k2 * 3.0
		if px > CREW_GATE.x + 0.1 and px < CREW_GATE.y - 0.1:
			continue
		furn.box("steel_brushed", Vector3(px, 1.6, CREW_Z), Vector3(0.08, 3.2, 0.08))
	deco.box("black_metal", Vector3(CREW_GATE.x + 3.0, 0.03, CREW_Z - 1.4), Vector3(5.6, 0.06, 1.2), Basis(Vector3.UP, 0.4))   # the gate, flat
	deco.box("steel_brushed", Vector3(CREW_GATE.x + 1.2, 0.05, CREW_Z + 0.8), Vector3(1.4, 0.05, 0.05))                           # its chain
	for k3 in 4:   # container stacks behind it
		for lay in 1 + (k3 % 2) * 2:
			_container(Vector3(80.0 + k3 * 16.0, G + lay * 2.6, -40.0), 0.0, 12.19, k3 + lay)
	# Rensan Road into Miaokou: its barricade (stage 1) is gone; the market's arch stands there (stage 3, _market).


## The town's blocks south of the road; the sign's hill at the road's east end, KEELUNG on its face.
func _town() -> void:
	for b in BLOCKS:
		var r : Rect2 = b[0]
		var h : float = b[1]
		var n := roundi(r.size.x / 8.0)
		for k in n:
			var x0 := r.position.x + k * r.size.x / n
			var opt := {"kind": "gate" if k % 3 == 1 else "closed", "over": [0.0, 1.0, 0.8][k % 3], "style": int(_rand(Vector3(x0, h, 2), 7) * 900.0), "clutter": 0.6, "rear": ""}
			if k == 0:
				opt["side0"] = ""
			if k == n - 1:
				opt["side1"] = ""
			street.house(0, x0, x0 + r.size.x / n, r.position.y, r.position.y + 13.0, -1.0, clampi(roundi((h - GF) / ST) + 1 - int(_rand(Vector3(x0, h, 3), 7) * 2.2), 3, 6), opt)
		_mass(Rect2(r.position.x, r.position.y + 13.0, r.size.x, r.size.y - 13.0), h - 5.0, "ew")
	var hr := SIGN_HILL
	shell.solid_box("hill", Vector3(hr.get_center().x, SIGN_HILL_H * 0.5, hr.get_center().y), Vector3(hr.size.x, SIGN_HILL_H, hr.size.y))
	var l := Label3D.new()   # the KEELUNG sign: white letters on the hill's face over the harbour
	l.text = "KEELUNG"
	l.font = FONT
	l.font_size = 120
	l.pixel_size = 0.11
	l.modulate = Color(0.98, 0.98, 0.96)
	l.outline_size = 0
	l.shaded = false
	l.double_sided = false
	var sign_x := hr.position.x + 46.0   # on scaffolding on the slope, over the quays: seen over the town's blocks
	var sign_y := StreetKit.hill_height(Vector2(sign_x, -22.0), EAST_HILL, EAST_HIGH, EAST_OPEN) + 9.5
	l.position = Vector3(sign_x, sign_y, -22.0)
	for k in 12:
		var z := -47.0 + k * 4.6
		var y := StreetKit.hill_height(Vector2(sign_x + 0.6, z), EAST_HILL, EAST_HIGH, EAST_OPEN)
		far.tube("steel_brushed", Vector3(sign_x + 0.6, y - 1.0, z), Vector3(sign_x + 0.6, sign_y + 5.0, z), 0.16, 5)
		far.tube("steel_brushed", Vector3(sign_x + 0.6, sign_y + 4.0, z), Vector3(sign_x + 6.0, StreetKit.hill_height(Vector2(sign_x + 6.0, z), EAST_HILL, EAST_HIGH, EAST_OPEN) - 0.5, z), 0.11, 5)
	l.rotation.y = -PI * 0.5
	add_child(l)
	labels.append(l)
	# The edges: the road ends at the hill's foot; the station's side closed off; the plaza's ends railed.
	for x in [PLAZA.position.x, PLAZA.end.x]:
		street.railing(Vector3(x, G, PLAZA.position.y), Vector3(x, G, AUTHORITY_Z))
	shell.box("concrete", Vector3((ROAD.position.x + ALLEY.position.x) * 0.5, 1.6, SOUTH_Z + 0.1), Vector3(ALLEY.position.x - ROAD.position.x, 3.2, 0.2))   # the south edge (west of the hillside, stage 3)
#endregion



#region The port (stage 2)
## The Port Authority's yard inside its gate: a sandbag chicane, field tents, crates, a truck, a radio mast.
func _authority_yard() -> void:
	var gx := (AUTHORITY_GATE.x + AUTHORITY_GATE.y) * 0.5
	for k in 3:   # the chicane: alternate sandbag walls across the way in
		var off := -4.0 if k % 2 == 0 else 4.0
		furn.solid_box("sandbag", Vector3(gx + off, 0.55, AUTHORITY_Z - 22.0 - k * 6.0), Vector3(8.0, 1.1, 0.8))
		for i in 4:
			street.part("sandbags", Transform3D(Basis(Vector3.UP, PI * (i % 2)) * Basis.from_scale(Vector3(1.06, 1.15, 1.1)), Vector3(gx + off - 3.0 + i * 2.0, G, AUTHORITY_Z - 22.0 - k * 6.0)), Color.WHITE, 0.4)
	street.part("guard_booth", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(1.2, 1.05, 1.0)), Vector3(gx + 9.0, G, AUTHORITY_Z - 26.0)), Color.WHITE, 0.4)   # the checkpoint booth
	furn.solid_box("white_paint", Vector3(gx + 9.0, 1.3, AUTHORITY_Z - 26.0), Vector3(3.0, 2.6, 2.4))
	street.part("boom", Transform3D(Basis.IDENTITY, Vector3(gx + 6.6, G, AUTHORITY_Z - 26.0)), Color.WHITE, 0.4)
	for t in [Vector3(-165.0, G, -48.0), Vector3(-150.0, G, -48.0), Vector3(-135.0, G, -48.0)]:   # field tents
		furn.solid_box("army_green", t + Vector3(0, 1.1, 0), Vector3(6.0, 2.2, 4.0))
		street.part("tent_army", Transform3D(Basis.IDENTITY, t), Color.WHITE, 0.4)
	for k in 6:   # supplies: crates, pallets, drums
		var at := Vector3(-168.0 + k * 1.6, G, -38.0)
		street.part(["pallet", "crates", "drum", "crates", "pallet", "drum"][k], Transform3D(Basis(Vector3.UP, 0.1 * sin(k * 2.0)), at), [Color.WHITE, Color.WHITE, Color(0.20, 0.27, 0.16)][k % 3], 0.4)
		furn.solid_box("wood_dark", at + Vector3(0, 0.45, 0), Vector3(1.2, 0.9, 1.0))
	VehicleModels.leave(self, furn, Transform3D(Basis.from_scale(Vector3.ONE * 0.84), Vector3(-80.0, G, -40.0)), "lorry_army", "", Color(0.16, 0.19, 0.11))   # the truck
	furn.solid_box("army_green", Vector3(-80.0, 1.6, -35.2), Vector3(2.3, 2.2, 2.4))   # stores under a tarpaulin, behind the lorry
	street.part("cargo_tarp", Transform3D(Basis.from_scale(Vector3(1.0, 1.2, 1.0)), Vector3(-80.0, G + 0.01, -35.2)), Color(0.13, 0.16, 0.08), 0.5)
	furn.solid_box("steel_brushed", Vector3(-176.0, 3.0, -70.0), Vector3(1.4, 6.0, 1.4))   # the radio mast: a lattice, red and white
	for k in 12:
		var a := 0.62 * (1.0 - k / 13.5)
		var b := 0.62 * (1.0 - (k + 1) / 13.5)
		var y := k * 2.1
		var c := Vector3(-176.0, G, -70.0)
		for q in 4:
			var u := Vector3([-1, 1, 1, -1][q], 0, [-1, -1, 1, 1][q])
			var v := Vector3([1, 1, -1, -1][q], 0, [-1, 1, 1, -1][q])
			deco.tube("white_paint" if k % 2 else "fabric_red", c + u * a + Vector3(0, y, 0), c + u * b + Vector3(0, y + 2.1, 0), 0.05, 5)
			deco.tube("white_paint" if k % 2 else "fabric_red", c + u * a + Vector3(0, y, 0), c + v * b + Vector3(0, y + 2.1, 0), 0.025, 4)
	deco.box("fabric_red", Vector3(-176.0, 25.4, -70.0), Vector3(0.3, 0.3, 0.3))


## The West Passenger Terminal: a hall 7 m high under its upper storey, entered from the quay (east) and the
## yard (south); rows of seats, the ticket counter, the coast guard's processing desks by the east doors.
func _terminal() -> void:
	var t := TERMINAL
	shell.box("terminal_wall", Vector3(t.get_center().x, TERMINAL_H + 4.0, t.get_center().y), Vector3(t.size.x, 8.0, t.size.y))   # the upper storey (to 15)
	shell.box("terminal_wall", Vector3(t.position.x + 0.15, TERMINAL_H * 0.5, t.get_center().y), Vector3(0.3, TERMINAL_H, t.size.y))   # the west wall
	shell.box("terminal_wall", Vector3(t.get_center().x, TERMINAL_H * 0.5, t.position.y + 0.15), Vector3(t.size.x, TERMINAL_H, 0.3))   # the north wall
	_wall_with_gaps(Vector2(t.position.x, t.end.x), t.end.y - 0.15, true, [TERMINAL_DOOR_S])                                     # the south wall
	_wall_with_gaps(Vector2(t.position.y, t.end.y), t.end.x - 0.15, false, TERMINAL_DOORS)                                      # the east wall
	deco.set_material("hall_floor", StreetKit.room_tiles(Color(0.60, 0.56, 0.49), 0.8, Color(0.30, 0.28, 0.25), 0.35, 0.2))
	deco.box("hall_floor", Vector3(t.get_center().x, G + 0.01, t.get_center().y), Vector3(t.size.x - 0.6, 0.02, t.size.y - 0.6))
	# Its walls from within in stone sheets, the ceiling and its beams painted; what stands along the walls of such a hall.
	deco.set_material("hall_stone", StreetKit.wall_material("indoor_metro_stone", TERMINAL_H, TERMINAL_H, G))
	deco.set_material("hall_ceiling", StreetKit.room_tiles(Color(0.66, 0.655, 0.63), 0.6, Color(0.40, 0.40, 0.385), 0.4, 0.0))
	var gaps := [["s", TERMINAL_DOOR_S.x, TERMINAL_DOOR_S.y, G, 4.0]]
	for d : Vector2 in TERMINAL_DOORS:
		gaps.append(["e", d.x, d.y, G, 4.0])
	StreetKit.line_room(deco, "hall_stone", t.grow(-0.3), G, TERMINAL_H, gaps)
	deco.box("hall_ceiling", Vector3(t.get_center().x, TERMINAL_H - 0.012, t.get_center().y), Vector3(t.size.x - 0.6, 0.02, t.size.y - 0.6))
	for k in 4:   # drinks, lockers, the harbour's map and notices along the west wall
		furn.solid_box("white_paint", Vector3(-149.3, 0.95, -186.0 + k * 1.15), Vector3(0.8, 1.9, 1.05))
		street.part("vending", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-149.3, G + 0.02, -186.0 + k * 1.15)), Color.WHITE, -0.3)
	for k in 3:
		furn.solid_box("white_paint", Vector3(-149.25, 0.95, -176.0 + k * 2.7), Vector3(0.9, 1.9, 2.7))
		street.part("mrt_lockers", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-149.25, G + 0.02, -176.0 + k * 2.7)), Color.WHITE, -0.3)
	for k in 3:
		street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(1.3, 1.3, 1.0)), Vector3(-149.67, 1.7, -160.0 + k * 3.0)), Color.WHITE, -0.3)
	for z in [-150.0, -138.0, -126.0]:
		furn.solid_box("foliage", Vector3(-148.8, 0.4, z), Vector3(0.6, 0.8, 0.6))
		street.part("tree_pot", Transform3D(Basis(Vector3.UP, z), Vector3(-148.8, G + 0.02, z)), Color.WHITE, -0.3)
	street.part("fids", Transform3D(Basis.IDENTITY, Vector3(-118.0, 3.6, -199.4)), Color.WHITE, -0.2)   # the ferries' times over the counter
	street.part("mrt_bins", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-70.6, G + 0.02, -163.0)), Color.WHITE, -0.3)
	furn.solid_box("steel_brushed", Vector3(-70.6, 0.5, -163.0), Vector3(0.45, 1.0, 1.35))
	street.part("mrt_hydrant", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-70.32, G + 0.9, -180.0)), Color.WHITE, -0.3)
	deco.set_material("hall_beam", StreetKit.wall_material("indoor_home_white", G + 16.0, 16.0, G))
	for k in 9:
		deco.box("hall_beam", Vector3(t.position.x + 8.0 + k * 8.0, TERMINAL_H - 0.35, t.get_center().y), Vector3(0.5, 0.7, t.size.y - 0.62))
	for row in 6:   # rows of seats
		for k in 2:
			furn.solid_box("corrugated_blue", Vector3(-140.0 + k * 22.0 + 9.0, 0.45, -180.0 + row * 7.0), Vector3(18.0, 0.9, 0.7))
			for i in 7:
				if _rand(Vector3(row, k, i), 9) > 0.06:
					street.part("seats", Transform3D(Basis(Vector3.UP, (PI if row % 2 else 0.0) + 0.02 * sin(i * 3.0 + row)), Vector3(-140.0 + k * 22.0 + 1.2 + i * 2.6, G + 0.02, -180.0 + row * 7.0)), [Color(0.10, 0.28, 0.52), Color(0.75, 0.36, 0.10)][k], -0.3)
	furn.solid_box("wood_light", Vector3(-118.0, 0.55, -196.8), Vector3(40.0, 1.1, 1.0))   # the ticket counter, along the north wall
	for k in 9:
		street.walls.box(street._m("indoor_tile"), Vector3(-135.8 + k * 4.45, 0.52, -196.8), Vector3(4.3, 1.04, 0.9))
		street.walls.box(street._m("raw"), Vector3(-135.8 + k * 4.45, 1.08, -196.75), Vector3(4.45, 0.07, 1.1))
		deco.box("glass_clear", Vector3(-135.8 + k * 4.45, 1.7, -196.35), Vector3(3.9, 1.1, 0.03))
		if k % 3:
			street.sign_at("led_open", Transform3D(Basis.IDENTITY, Vector3(-135.8 + k * 4.45, 2.7, -196.4)), 0.06, 1.4)
	for k in 3:   # the processing desks by the east doors, and the queue's posts
		furn.solid_box("white_paint", Vector3(-78.0, 0.45, -170.0 + k * 10.0), Vector3(1.2, 0.9, 3.0))
		for i in 2:
			street.part("school_desk", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-78.0, G, -170.8 + k * 10.0 + i * 1.6)), Color.WHITE, -0.4)
	for k in 8:
		furn.cylinder("steel_brushed", Vector3(-86.0, G, -176.0 + k * 4.0), 0.03, 0.03, 1.0, 8)
		deco.cylinder("steel_brushed", Vector3(-86.0, G, -176.0 + k * 4.0), 0.17, 0.15, 0.04, 12)
		if k < 7:
			deco.box("fabric_red", Vector3(-86.0, 0.92, -174.0 + k * 4.0), Vector3(0.015, 0.05, 4.0))
	for k in 16:   # what thousands left who waited here
		var at := Vector3(-142.0 + _rand(Vector3(k, 4, 4), 5) * 58.0, G + 0.02, -190.0 + _rand(Vector3(k, 5, 5), 5) * 62.0)
		street.part(["litter_case", "litter_bag", "litter_paper", "litter_box"][k % 4], Transform3D(Basis(Vector3.UP, k * 1.7), at), [Color(0.10, 0.12, 0.16), Color(0.36, 0.08, 0.09), Color(0.16, 0.28, 0.34)][k % 3], 0.4)
	for k in 6:   # cots along the south wall: it was a clinic at the end
		street.part("cot", Transform3D(Basis(Vector3.UP, 0.04 * sin(k * 2.0)), Vector3(-144.0 + k * 2.4, G + 0.02, t.end.y - 2.0)), Color.WHITE, -0.4)
		furn.solid_box("wood_light", Vector3(-144.0 + k * 2.4, 0.25, t.end.y - 2.0), Vector3(0.8, 0.5, 1.9))
	# WP-229: they slept here for days: tents, mattresses, baggage between the rows and along the way to the doors.
	var keep := [Vector3(-120.0, -198.0, 3.0), Vector3((TERMINAL_DOOR_S.x + TERMINAL_DOOR_S.y) * 0.5, t.end.y, 5.0)]
	for q in [Vector2(-141.0, -127.0), Vector2(-136.0, -128.0), Vector2(-130.0, -127.0), Vector2(-126.0, -190.0), Vector2(-104.0, -190.0), Vector2(-96.0, -186.0), Vector2(-90.5, -156.0), Vector2(-93.0, -140.6), Vector2(-110.0, -123.5)]:
		keep.append(Vector3(q.x, q.y, 1.0))      # where people of the blue line stand (BlueLine)
	street.scatter(Rect2(t.position.x + 3.0, t.position.y + 8.0, 56.0, t.size.y - 12.0), G + 0.02, "hall", 34, keep, 1.2, -0.35)
	for k in 12:   # the hall's lights, a grid of 4 by 3
		_light(Vector3(t.position.x + 10.0 + (k % 4) * 20.0, TERMINAL_H - 0.6, t.position.y + 14.0 + (k / 4) * 26.0), Color(0.92, 0.95, 1.0), 1.4, 22.0)
	for side : Array in [[StreetKit.along_z(t.position.y, t.end.y, t.end.x, 1.0), t.size.y], [StreetKit.along_x(t.position.x, t.end.x, t.end.y, 1.0), t.size.x]]:   # the upper storeys' windows, a canopy round the hall
		KeelungYards.strips(self, side[0], side[1])
		for k in 6 if side[0].basis.x.x > 0.5 else 0:   # what stands on the roof
			street.part(["ac_stack", "tank", "ac_stack", "antenna", "roof_frame", "tank"][k], Transform3D(Basis.from_scale(Vector3.ONE * 1.7), Vector3(t.position.x + 9.0 + k * 12.5, TERMINAL_H + 8.0, t.end.y - 16.0 - (k % 3) * 17.0)), Color(0.6, 0.6, 0.58), 0.5)
		street._box(side[0], "raw", Vector3(0.0, TERMINAL_H - 1.3, 0.0), Vector3(side[1], TERMINAL_H - 0.95, 3.2))
		street._box(side[0], "white_long", Vector3(0.0, TERMINAL_H + 0.05, 0.0), Vector3(side[1], TERMINAL_H + 7.6, 0.035))   # tiled, not bare concrete (WP-221)
		street._box(side[0], "raw", Vector3(0.0, TERMINAL_H + 7.6, 0.0), Vector3(side[1], TERMINAL_H + 8.7, 0.35))
		for k in 16:
			street._box(side[0], "white_long", Vector3(4.6 + k * 4.8, TERMINAL_H + 0.2, 0.0), Vector3(4.9 + k * 4.8, TERMINAL_H + 7.6, 0.22))


## A wall along x (along_x) or z at [param at], from span.x to span.y, open over [param gaps] (ranges along
## it, each 4 m tall with a lintel above to the hall's ceiling).
func _wall_with_gaps(span: Vector2, at: float, along_x: bool, gaps: Array) -> void:
	var cuts := [span.x]
	for g in gaps:
		cuts.append(g.x)
		cuts.append(g.y)
	cuts.append(span.y)
	for i in range(0, cuts.size(), 2):
		var a : float = cuts[i]
		var b : float = cuts[i + 1]
		if b - a > 0.01:
			var c := (a + b) * 0.5
			shell.box("terminal_wall", Vector3(c, TERMINAL_H * 0.5, at) if along_x else Vector3(at, TERMINAL_H * 0.5, c),
				Vector3(b - a, TERMINAL_H, 0.3) if along_x else Vector3(0.3, TERMINAL_H, b - a))
	for g in gaps:
		var c : float = (g.x + g.y) * 0.5
		shell.box("terminal_wall", Vector3(c, (4.0 + TERMINAL_H) * 0.5, at) if along_x else Vector3(at, (4.0 + TERMINAL_H) * 0.5, c),
			Vector3(g.y - g.x, TERMINAL_H - 4.0, 0.3) if along_x else Vector3(0.3, TERMINAL_H - 4.0, g.y - g.x))


## The evacuation ship's boarding area: a fenced pen of queue barriers on the quay, the gangway's landing.
func _berth() -> void:
	var b := BERTH
	for x in [b.position.x, b.end.x - 0.5]:
		furn.solid_box("yellow_paint", Vector3(x, 0.5, b.get_center().y), Vector3(0.1, 1.0, b.size.y))
		for k in 47:
			street.part("barricade", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.03 * sin(k * 5.0)), Vector3(x, G, b.position.y + 1.5 + k * 2.98)), Color.WHITE, 0.3 + 0.4 * _rand(Vector3(x, 0, k), 3))
	for k in 6:   # queue rails across it
		var z := b.position.y + 12.0 + k * 20.0
		street.railing(Vector3(b.position.x + 1.0, G, z), Vector3(b.end.x - 9.0, G, z), 1.0)
	furn.box("concrete", Vector3(-63.5, 0.4, -300.0), Vector3(3.0, 0.8, 8.0))   # the gangway's landing
	for k in 10:   # bollards along the quay's edge
		furn.solid_box("black_metal", Vector3(-61.2, 0.35, -400.0 + k * 38.0), Vector3(0.5, 0.7, 0.5))
		street.part("bollard", Transform3D(Basis(Vector3.UP, k * 1.1) * Basis.from_scale(Vector3.ONE * 1.25), Vector3(-61.2, G, -400.0 + k * 38.0)), Color.WHITE, 0.5)
	# WP-229: what a working quay has standing about, along the shed's side and between the pen and the terminal.
	street.scatter(Rect2(-148.0, -330.0, 52.0, 122.0), G + 0.01, "quay", 26, [Vector3(-77.0, -236.0, 6.0), Vector3(-146.0, -330.0, 12.0)], 3.0, 0.5)
	street.scatter(Rect2(-92.0, -228.0, 26.0, 24.0), G + 0.01, "quay", 4, [Vector3(-77.0, -236.0, 7.0)], 3.0, 0.5)
	for k in 26:   # what was left on the quay when the ship could take no more
		var at := Vector3(b.position.x + 2.0 + _rand(Vector3(k, 1, 7), 5) * (b.size.x - 5.0), G + 0.01, b.position.y + 4.0 + _rand(Vector3(k, 2, 7), 5) * (b.size.y - 8.0))
		if absf(at.z + 293.5) > 4.0:
			street.part(["litter_case", "litter_bag", "litter_paper", "litter_case", "litter_box"][k % 5], Transform3D(Basis(Vector3.UP, k * 2.3), at), [Color(0.10, 0.12, 0.16), Color(0.36, 0.08, 0.09), Color(0.16, 0.28, 0.34), Color(0.42, 0.26, 0.10)][k % 4], 0.4)


## The old fort at the harbour mouth: its terrace (8 m), the ramp up from the quay, the parapet, gun pits with
## their cannon, the stone barracks, the coast guard's searchlight.
func _fort() -> void:
	var t := FORT_TERRACE
	shell.box("stone_grey", Vector3(t.get_center().x, FORT_H * 0.5, t.get_center().y), Vector3(t.size.x, FORT_H, t.size.y))   # on the quay, not into it (WP-093)
	deco.box("fort_paving", Vector3(t.get_center().x, FORT_H + 0.01, t.get_center().y), Vector3(t.size.x - 2.0, 0.02, t.size.y - 2.0))
	for g in [Vector3(-180.0, 0, -412.0), Vector3(-150.0, 0, -392.0), Vector3(-130.0, 0, -384.0)]:   # grass in the cracks
		deco.box("grass", Vector3(g.x, FORT_H + 0.025, g.z), Vector3(9.0, 0.02, 6.0))
		street.lawn(Rect2(g.x - 4.8, g.z - 3.3, 9.6, 6.6), FORT_H + 0.03, [], 0.72)
	var run := FORT_RAMP.size.y
	var len := sqrt(run * run + FORT_H * FORT_H)
	var ang := atan2(FORT_H, run)
	var nrm := Vector3(0, cos(ang), sin(ang))   # rises to -z
	var top_mid := Vector3(FORT_RAMP.get_center().x, FORT_H * 0.5, FORT_RAMP.get_center().y)
	shell.box("stone_grey", top_mid - nrm * 0.2, Vector3(FORT_RAMP.size.x, 0.4, len), Basis(Vector3.RIGHT, ang))
	for i in int(run / 4.0):   # stone under it, a slice per 4 m
		var z0 := FORT_RAMP.end.y - i * 4.0
		var hgt := FORT_H * (i * 4.0) / run - 0.5
		if hgt > 0.05:
			shell.box("stone_grey", Vector3(FORT_RAMP.get_center().x, hgt * 0.5, z0 - 2.0), Vector3(FORT_RAMP.size.x, hgt, 4.0))
	for x in [FORT_RAMP.position.x - 0.25, FORT_RAMP.end.x + 0.25]:
		furn.box("stone_grey", top_mid + Vector3(x - top_mid.x, 0, 0) + nrm * 0.5, Vector3(0.3, 1.0, len), Basis(Vector3.RIGHT, ang))
	# The parapet round the terrace, open at the ramp's top.
	for r in [Vector2(t.position.x, FORT_RAMP.position.x), Vector2(FORT_RAMP.end.x, t.end.x)]:
		furn.box("stone_grey", Vector3((r.x + r.y) * 0.5, FORT_H + 0.5, t.end.y - 0.3), Vector3(r.y - r.x, 1.0, 0.6))
	furn.box("stone_grey", Vector3(t.get_center().x, FORT_H + 0.6, t.position.y + 0.3), Vector3(t.size.x, 1.2, 0.6))
	furn.box("stone_grey", Vector3(t.end.x - 0.3, FORT_H + 0.6, t.get_center().y), Vector3(0.6, 1.2, t.size.y))
	for g in [Vector3(-176.0, FORT_H, -406.0), Vector3(-158.0, FORT_H, -410.0), Vector3(-138.0, FORT_H, -404.0)]:   # gun pits
		for k in 8:
			var a := k * TAU / 8.0
			furn.box("stone_grey", g + Vector3(cos(a) * 3.0, 0.4, sin(a) * 3.0), Vector3(2.4, 0.8, 0.5), Basis(Vector3.UP, -a + PI * 0.5))
		street.part("cannon", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3.ONE * 1.35), g + Vector3(0, 0.02, 0)), Color.WHITE, 0.6)
		furn.solid_box("black_metal", g + Vector3(0, 0.5, 0), Vector3(1.1, 1.0, 3.2))
	shell.box("stone_grey", Vector3(-182.0, FORT_H + 2.0, -384.0), Vector3(14.0, 4.0, 16.0))   # the barracks (shut)
	var bk := StreetKit.along_z(-392.0, -376.0, -175.0, 1.0)
	for k in 5:   # a row of brick arches, an iron door, loopholes
		street._box(bk, "old_brick", Vector3(k * 4.0 - 0.35 + (0.35 if k == 0 else 0.0) - (0.35 if k == 4 else 0.0), FORT_H, 0.0), Vector3(k * 4.0 + 0.35 + (0.35 if k == 0 else 0.0) - (0.35 if k == 4 else 0.0), FORT_H + 3.9, 0.30))
		if k < 4:
			street.arch(bk, k * 4.0 + (0.7 if k == 0 else 0.35), (k + 1) * 4.0 - (0.7 if k == 3 else 0.35), FORT_H + 1.7, FORT_H + 3.9, 0.0, 0.27, "old_brick")
			if k == 2:
				street.part("gate_red", StreetKit.at_wall(bk, k * 4.0 + 2.0, FORT_H, 0.02) * Transform3D(Basis.from_scale(Vector3(0.9, 0.95, 1.0)), Vector3.ZERO), Color(0.16, 0.15, 0.13), 0.8)
			else:
				street.part("gable_window", StreetKit.at_wall(bk, k * 4.0 + 2.0, FORT_H + 1.2, 0.02), StreetKit.IRON[4], 0.8)
	for k in 9:   # trees the fort has grown, weeds along its parapet
		var at := [Vector3(-187.0, FORT_H, -399.0), Vector3(-166.0, FORT_H, -376.0), Vector3(-134.0, FORT_H, -375.0), Vector3(-186.0, FORT_H, -416.0), Vector3(-122.5, FORT_H, -397.0)][k % 5] as Vector3
		if k < 5:
			_tree(at, 0.85 + 0.12 * k, "banyan" if k % 2 else "tree_slim")
		street.part("weeds", Transform3D(Basis.IDENTITY, Vector3(-186.0 + k * 7.0, FORT_H, t.position.y + 0.66)), Color.WHITE, 0.4)
	var ft := StreetKit.along_z(t.position.y, t.end.y, t.end.x, 1.0)   # creepers down the terrace's wall over the quay
	for k in 12:
		street.part("vine", StreetKit.at_wall(ft, 2.0 + k * 4.0, FORT_H - 0.1, 0.03) * Transform3D(Basis.from_scale(Vector3(1.6, 1.5 + (k % 3) * 0.7, 1.0)), Vector3.ZERO), Color.WHITE, 0.4)
	furn.solid_box("black_metal", Vector3(-126.0, FORT_H + 2.0, -414.0), Vector3(0.3, 4.0, 0.3))   # the searchlight, over the harbour
	street.part("searchlight", Transform3D(Basis.IDENTITY, Vector3(-126.0, FORT_H, -413.75)), Color.WHITE, 0.45)
	var sl := SpotLight3D.new()
	searchlight = sl   # WP-082 stage 2: put out at night for the Crew's way through the port
	sl.position = Vector3(-126.0, FORT_H + 4.2, -413.2)
	sl.rotation = Vector3(-0.12, PI - 0.5, 0.0)   # out over the water, toward the harbour head
	sl.light_color = Color(1.0, 0.98, 0.92)
	sl.light_energy = 16.0
	sl.spot_range = 160.0
	sl.spot_angle = 9.0
	sl.shadow_enabled = false
	add_child(sl)
	var lens := MeshInstance3D.new()   # the lens: its own node, under the light, so it goes dark with it (WP-082)
	lens.name = "SearchlightLens"
	var lm := CylinderMesh.new()
	lm.top_radius = 0.45
	lm.bottom_radius = 0.45
	lm.height = 0.03
	lens.rotation.x = PI * 0.5
	lm.material = deco._materials.get("glare")
	lens.mesh = lm
	lens.top_level = true
	sl.add_child(lens)
	lens.global_position = Vector3(-126.0, FORT_H + 4.2, -413.43)


## The Harbour Crew's container terminal: stacks in blocks (6 columns by 2 rows, one to four high), aisles
## between; three quay cranes along the water (Boss Fei ran one); a straddle carrier; the Crew's portacabin office.
func _container_terminal() -> void:
	var cols := ["container_red", "container_blue", "container_green", "white_paint"]
	for gx in STACK_GROUPS:
		for blk in 10:
			var z0 := QUAY_N + 20.0 + blk * 34.0
			for row in 2:
				for c in 6:
					var x : float = gx + 1.3 + c * 2.6
					var z := z0 + 6.1 + row * 12.3
					var h := 1 + int(_rand(Vector3(x, z, 0), 5) * 4.0)
					shell.solid_box(cols[int(_rand(Vector3(x, z, 1), 6) * 4.0)], Vector3(x, h * 1.3, z), Vector3(2.44, h * 2.6, 12.2))
					for lay in h:
						_container(Vector3(x, G + lay * 2.6, z), PI * 0.5 + (PI if _rand(Vector3(x, z, lay), 8) < 0.5 else 0.0) + 0.006 * sin(x + lay * 3.0), 12.19, int(_rand(Vector3(x, z, lay), 6) * 97.0))
					stacks += 1
	for z in CRANES:   # the quay cranes: four legs on the rails, the beams, the boom out over the water, the cab
		for lx in [63.0, 78.0]:
			for lz in [z - 8.0, z + 8.0]:
				furn.solid_box("crane_red", Vector3(lx, 21.0, lz), Vector3(1.4, 42.0, 1.2))
		street.part("crane_quay", Transform3D(Basis.IDENTITY, Vector3(70.5, G, z)), Color(0.68, 0.22, 0.07) if z < -200.0 else Color(0.14, 0.30, 0.52), 0.5)
		cranes += 1
	for x in [63.0, 78.0]:   # their rails, sunk in the quay
		deco.box("steel_brushed", Vector3(x, G + 0.012, (QUAY_N + AUTHORITY_Z) * 0.5 - 20.0), Vector3(0.12, 0.024, AUTHORITY_Z - QUAY_N - 60.0))
	for k in 34:   # the yard's painted lanes
		street.mark("", Vector3(79.8, G + 0.014, QUAY_N + 24.0 + k * 11.0), 0.0, Color(0.86, 0.64, 0.14), Vector2(0.16, 8.0), 0.75)
		street.mark("", Vector3(104.2, G + 0.014, QUAY_N + 24.0 + k * 11.0), 0.0, Color(0.80, 0.79, 0.74), Vector2(0.14, 5.0), 0.75)
	furn.solid_box("white_paint", Vector3(104.0, 8.3, -140.0), Vector3(5.0, 1.0, 9.0))   # a straddle carrier in the aisle
	street.part("straddle", Transform3D(Basis.IDENTITY, Vector3(104.0, G, -140.0)), Color.WHITE, 0.5)
	for lx in [101.8, 106.2]:
		for lz in [-144.0, -136.0]:
			furn.solid_box("white_paint", Vector3(lx, 3.0, lz), Vector3(0.5, 6.0, 0.5))
	var o := CREW_OFFICE   # two portacabins stacked, a stair, tyres and drums round them
	furn.solid_box("container_blue", Vector3(o.get_center().x, 2.8, o.get_center().y), Vector3(o.size.x, 5.6, o.size.y))
	for lay in 2:
		street.walls.box(street._m("tin_blue" if lay == 0 else "tin_white"), Vector3(o.get_center().x, 1.4 + lay * 2.8, o.get_center().y), Vector3(o.size.x, 2.72, o.size.y))
		street.walls.box(street._m("raw"), Vector3(o.get_center().x, 2.79 + lay * 2.8, o.get_center().y), Vector3(o.size.x + 0.2, 0.12, o.size.y + 0.2))
		var of := StreetKit.along_z(o.position.y, o.end.y, o.position.x, -1.0)
		for k in 3:
			street.part("win_strip" if k % 2 else "win_strip_b", StreetKit.at_wall(of, 3.0 + k * 4.0, 1.0 + lay * 2.8, 0.05), Color.WHITE, 0.6)
			street.part("ac_split", StreetKit.at_wall(StreetKit.along_x(o.position.x, o.end.x, o.end.y, 1.0), 3.0 + k * 4.0, 0.9 + lay * 2.8, 0.0), Color.WHITE, 0.6)
	for k in 14:   # the stair up its front, on the south side
		street.walls.box(street._m("tin_grey"), Vector3(o.position.x + 1.0 + k * 0.62, 0.2 + k * 0.2, o.end.y + 0.7), Vector3(0.62, 0.05, 1.0))
	street.part("tyres", Transform3D(Basis.IDENTITY, Vector3(118.0, G, -60.0)), Color.WHITE, 0.6)
	street.part("tyres", Transform3D(Basis(Vector3.UP, 1.0), Vector3(119.2, G, -58.9)), Color.WHITE, 0.6)
	street.part("drum", Transform3D(Basis.IDENTITY, Vector3(118.2, G, -57.6)), Color(0.10, 0.26, 0.50), 0.6)
	street.part("drum", Transform3D(Basis.IDENTITY, Vector3(119.0, G, -57.0)), Color(0.55, 0.14, 0.08), 0.6)
	furn.solid_box("rubber", Vector3(118.6, 0.5, -58.6), Vector3(2.0, 1.0, 4.0))
	street.part("forklift", Transform3D(Basis(Vector3.UP, 0.7), Vector3(114.0, G, -70.0)), Color.WHITE, 0.5)
	furn.solid_box("steel_brushed", Vector3(114.0, 1.0, -70.0), Vector3(2.4, 2.0, 1.2), Basis(Vector3.UP, 0.7))
	_light(Vector3(o.position.x - 2.0, 3.0, o.get_center().y), Color(1.0, 0.85, 0.6), 1.0, 12.0)


## The port's edges: cliffs either side, railings along the quays' edges and at the harbour mouth.
func _port_edges() -> void:
	for r in [WEST_CLIFF, EAST_CLIFF]:
		shell.solid_box("hill", Vector3(r.get_center().x, 25.0, r.get_center().y), Vector3(r.size.x, 50.0, r.size.y))   # their wooded slopes: _hills
	for x in [BASIN.position.x - 0.6, BASIN.end.x + 0.6]:
		street.railing(Vector3(x, G, QUAY_N), Vector3(x, G, AUTHORITY_Z - 14.0))
	for r in [Vector2(FORT_TERRACE.end.x, BASIN.position.x), Vector2(BASIN.end.x, CREW_X.y)]:
		street.railing(Vector3(r.x, G, QUAY_N + 0.3), Vector3(r.y, G, QUAY_N + 0.3))
	for k in 20:   # the quays' coping, tyres hung for ships to lie against
		for x in [BASIN.position.x - 0.25, BASIN.end.x + 0.25]:
			street.part("tyres", Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis.from_scale(Vector3(1.5, 0.3, 1.5)), Vector3(x + (0.27 if x < 0.0 else -0.58), G - 0.9, -40.0 - k * 19.0)), Color.WHITE, 0.6)


## The wooded hills all round the harbour (WP-208): surfaces that climb from walls at their feet, trees on the lower slopes; what stops bodies there
## are the boxes built with the tunnel, the cliffs, the sign's hill and the hillside.
const WEST_HILL := Rect2(-330.0, -470.0, 140.0, 610.0)
const WEST_OPEN := {"e": 4.6, "w": 4.6, "n": 1.0}
const WEST_HIGH := 48.0
const EAST_HILL := Rect2(150.0, -470.0, 190.0, 598.0)
const EAST_OPEN := {"w": 5.0, "n": 1.0}
const EAST_HIGH := 62.0


func _hills() -> void:
	var portals := [[Rect2(-330.5, -11.2, 14.5, 22.4), 12.3], [Rect2(-204.0, -11.2, 14.5, 22.4), 12.3]]
	var gap := [[-11.0, 11.0]]
	var hills := 0
	for h : Array in [[WEST_HILL, WEST_HIGH, WEST_OPEN, portals, {"e": gap, "w": gap}, 90, G, 5.0], [EAST_HILL, EAST_HIGH, EAST_OPEN, [], {}, 80, G, 6.0],
			[Rect2(150.0, 128.0, 190.0, 300.0), 58.0, {"w": 14.5, "n": 14.5}, [], {}, 26, 4.0, 7.0], [Rect2(20.0, 184.0, 130.0, 240.0), 52.0, {"n": 15.4}, [], {}, 34, 12.0, 6.0],
			[Rect2(-190.0, 128.4, 210.0, 300.0), 46.0, {"n": 4.2, "e": 14.5}, [], {}, 46, G, 7.0]]:
		var m := StreetKit.hillside(h[0], h[1], h[2], h[3], h[7])
		m.name = "Hill"
		add_child(m)
		hills += 1
		var shy := [Vector3(EAST_HILL.position.x + 46.0, -22.0, 42.0)]          # the KEELUNG letters
		var houses := StreetKit.hill_houses(h[0], h[1], h[2], h[3], maxi(4, int((h[0] as Rect2).get_area() / 3800.0)), hills, shy)
		add_child(houses)
		add_child(StreetKit.hill_woods(h[0], h[1], h[2], h[3], houses.get_meta(&"places"), shy))
		street.hill_foot(h[0], h[6], h[1], h[2], h[4], h[5], 34.0, "stone", houses.get_meta(&"places"))


## One container, [param length] long, its floor at [param at]; [param k] picks its paint.
func _container(at: Vector3, yaw: float, length: float, k: int) -> void:
	const PAINTS := [Color(0.52, 0.13, 0.09), Color(0.10, 0.24, 0.46), Color(0.14, 0.36, 0.24), Color(0.62, 0.61, 0.57), Color(0.66, 0.30, 0.07), Color(0.24, 0.27, 0.29), Color(0.10, 0.36, 0.42), Color(0.45, 0.10, 0.13)]
	var long := length > 8.0
	street.part("container_40" if long else "container_20", Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(length / (12.19 if long else 6.06), 1.0, 1.0)), at), PAINTS[k % PAINTS.size()], 0.35 + 0.5 * _rand(at, 77))


## The dull middle of a town block behind its fronts: a lower roof of sheds and tanks. [param sides]: "e", "w" walls that are seen.
func _mass(r: Rect2, h: float, sides: String) -> void:
	shell.solid_box("concrete", Vector3(r.get_center().x, h * 0.5, r.get_center().y), Vector3(r.size.x, h, r.size.y))
	street.block_behind(r, G, h)
	if sides.contains("e"):
		street.gable(StreetKit.along_z(r.position.y, r.end.y, r.end.x, 1.0), r.size.y, h, "", "")
	if sides.contains("w"):
		street.gable(StreetKit.along_z(r.position.y, r.end.y, r.position.x, -1.0), r.size.y, h, "", "")
	for i in int(r.size.x * r.size.y / 90.0):
		var at := Vector3(r.position.x + 3.5 + _rand(Vector3(i, r.position.x, 1), 41) * (r.size.x - 7.0), h, r.position.y + 4.0 + _rand(Vector3(i, r.position.x, 2), 41) * (r.size.y - 8.0))
		street.part(["shed_tin", "tank", "roof_frame", "antenna", "tree_roof", "shed_tin"][i % 6], Transform3D(Basis(Vector3.UP, PI * 0.5 * (i % 4)), at), StreetKit.TIN[i % StreetKit.TIN.size()], 0.6)


## A repeatable pseudo-random number in [0, 1) for a place.
static func _rand(v: Vector3, salt: int) -> float:
	var h := hash(Vector4(snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01), salt))
	return float(h % 10007) / 10007.0
#endregion

## The ships' names on their hulls, facing the quays.
func _ship_names() -> void:
	for t in [["ORIENT STAR · 東方之星", Vector3(57.56, 3.6, -250.0), PI * 0.5, 100], ["PANAMA", Vector3(57.56, 1.5, -250.0), PI * 0.5, 50],
			["海巡 COAST GUARD", Vector3(-57.36, 3.5, -290.0), -PI * 0.5, 110]]:
		var l := Label3D.new()
		l.text = t[0]
		l.font = FONT
		l.font_size = t[3]
		l.pixel_size = 0.02
		l.modulate = Color(0.95, 0.95, 0.92)
		l.outline_size = 0
		l.shaded = true
		l.double_sided = false
		l.position = t[1]
		l.rotation.y = t[2]
		add_child(l)
		labels.append(l)


#region The way back, zones, arrival, signs
func _exit() -> void:
	exit = TravelExit.new()
	exit.name = "ExitToTaipei"
	exit.destination = &"taipei"
	exit.arrival_connector = &"EastFreeway"
	exit.route_title = "Freeway 3, back to Taipei"
	exit.sign_zh = "往 台北 國道三號"
	exit.sign_en = "To Taipei, Freeway 3"
	exit.size = Vector3(10.0, 4.0, FREEWAY.size.y)
	exit.hours_on_foot = 4.0
	exit.hours_by_car = 0.75
	exit.risk = 0.5
	exit.requires_vehicle = true
	add_child(exit)
	exit.global_position = Vector3(EXIT_X, 1.5, 0.0)
	exit.rotation.y = 0.0   # out is -x (local -x), the sign faces east, up the freeway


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
		zone.global_position = Vector3(r.get_center().x, G + (float(z[5]) if z.size() > 5 else 0.0) + 1.5, r.get_center().y)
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
		push_error("KeelungRegion: cannot read %s" % SIGNAGE)
		return
	for s in data["signs"]:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var n := XinyiSouthDressing._normal(s.faces)
		var w : float = s.width
		if String(s.kind) == "shop":   # painted boards and light boxes (WP-208); the shops' hang on their fronts
			if !SHOP_KIND.has(String(s.id)):
				street.hang("keelung:" + String(s.id), pos, n, minf(w, 9.0), 0.66 if s.id == "kl_station" else 0.14)
			continue
		var col := Color(s.color[0], s.color[1], s.color[2])
		var key := "sign_" + String(s.id)
		var ink := Color(1, 0.97, 0.9) if col.get_luminance() < 0.55 else Color(0.1, 0.1, 0.12)
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.6
		deco.set_material(key, m)
		var big := 2.2 if w > 5.0 else 1.0   # the tunnel's names over its mouths
		deco.box(key, pos + n * 0.02, XinyiSouthDressing._oriented(n, w, 0.55 * big, 0.03))
		_label(s.zh, pos + n * 0.05 + Vector3(0, 0.09 * big, 0), n, 60)
		_label(s.en, pos + n * 0.05 + Vector3(0, -0.16 * big, 0), n, 24)
		for i in 2:
			labels[-1 - i].pixel_size *= big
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


#region The hillside town (stage 3)
## Miaokou (廟口): Rensan Road's night market. The stalls' double row down the street's middle, each under its
## yellow lantern with its number and its dish; the arch at the north end; the lane west to the alley.
func _market() -> void:
	var m := MARKET
	deco.box("asphalt", Vector3(m.get_center().x, G + 0.006, (16.0 + m.end.y) * 0.5), Vector3(m.size.x - 0.2, 0.012, m.end.y - 16.0))
	for x in [m.position.x + 0.1, m.end.x - 0.1]:
		deco.box("curb", Vector3(x, G + 0.02, (16.0 + m.end.y) * 0.5), Vector3(0.2, 0.04, m.end.y - 16.0))
	street.road(Rect2(m.position.x + 0.3, 16.0, m.size.x - 0.6, m.end.y - 16.0), G + 0.018, false, 0.55)
	# The arch over the north end, from the harbour road: red posts wound with dragons, a temple's roof, bulbs.
	for x in [m.position.x + 0.6, m.end.x - 0.6]:
		furn.solid_box("temple_red", Vector3(x, 3.5, 13.0), Vector3(0.8, 7.0, 0.8))
		street.part("temple_pillar", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(1.4, 6.0 / 3.6, 1.4)), Vector3(x, G, 13.0)), Color.WHITE, 0.25)
	street.walls.box(street._m("paint_temple"), Vector3(m.get_center().x, 6.6, 13.0), Vector3(m.size.x - 0.2, 1.3, 0.36))
	for k in 2:
		street.part("temple_beam", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.88, 1.0, 0.8)), Vector3(m.get_center().x + (k * 2 - 1) * 4.4, 5.65, 12.86)), Color.WHITE, 0.25)
	street.temple_roofs(Transform3D(Basis(Vector3.UP, PI), Vector3(m.get_center().x, 7.35, 11.9)), m.size.x + 1.4, 2.2, 3, 0.7, 0.8)
	for x in [-5.6, 0.0, 5.6]:
		street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 1.8), Vector3(m.get_center().x + x, 5.55, 12.6)), 1.0)
	# The stalls: four groups of four carts a side, crossings between; the yellow lanterns in rows on wires before them, each with its number.
	var mid := (STALL_ROW.x + STALL_ROW.y) * 0.5
	var carts := ["cart_steam", "cart_fry", "cart_grill", "cart_drink", "cart_steam", "cart_fruit", "cart_grill", "cart_fry"]
	var paints := [Color(0.80, 0.36, 0.08), Color(0.62, 0.10, 0.08), Color(0.10, 0.26, 0.48), Color(0.10, 0.36, 0.24), Color(0.62, 0.60, 0.54)]
	for s in [-1.0, 1.0]:
		var wire : float = mid + s * 3.42
		for z in [STALL_Z.x - 0.6, STALL_Z.x + 13.0, STALL_Z.x + 27.0, STALL_Z.x + 41.0, STALL_Z.y - 0.8]:
			deco.tube("steel_brushed", Vector3(wire, G, z), Vector3(wire, 3.55, z), 0.035, 6)
			furn.solid_box("steel_brushed", Vector3(wire, 1.0, z), Vector3(0.10, 2.0, 0.10))
		for g in 4:
			street.cable(Vector3(wire, 3.5, STALL_Z.x - 0.6 + g * 14.0 - (0.4 if g else 0.0)), Vector3(wire, 3.5, minf(STALL_Z.x + 13.0 + g * 14.0, STALL_Z.y - 0.8)), 0.16, 0.012)
	for g in 4:
		for c in 4:
			var z0 := STALL_Z.x + g * 14.0 + c * 3.0
			for s in [-1.0, 1.0]:   # -1: the counter faces west; +1: east
				furn.solid_box("steel_brushed", Vector3(mid + s * 1.4, 0.5, z0 + 1.5), Vector3(2.7, 1.0, 2.9))
				var kind : String = carts[(g * 3 + c * 2 + int(s + 1.0)) % carts.size()]
				street.part(kind, Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(mid + s * (1.75 if kind != "cart_fruit" else 1.5), G, z0 + 1.5)), paints[(g + c * 2 + int(s + 1.0)) % paints.size()], 0.45)
				lanterns += 1
				var hang_ := Vector3(mid + s * 3.42, 2.92, z0 + 1.5)
				street.part("lantern_miao", Transform3D(Basis(Vector3.UP, lanterns * 0.7), hang_), Color.WHITE, 2.2 if lanterns % 3 else 0.3)
				_label("%d號\n%s" % [lanterns, DISHES[(lanterns * 7) % DISHES.size()]], hang_ + Vector3(s * 0.33, 0, 0), Vector3(s, 0, 0), 36)
				labels[-1].modulate = Color(0.55, 0.05, 0.03)
				if lanterns != 1 and lanterns % 2 == 0:   # stools in the walkway (no collision); the first cart has its cupboard
					street.part("stools", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.2 * sin(lanterns * 1.7)), Vector3(mid + s * 3.55, G + 0.012, z0 + 1.4)), Color.WHITE, 0.4)
				stalls += 1
		street.part(["gas", "crates", "gas", "bags"][g], Transform3D(Basis(Vector3.UP, g * 1.0), Vector3(mid, G, STALL_Z.x + 12.6 + g * 14.0 - (1.2 if g == 3 else 0.0))), Color.WHITE, 0.5)
		if g < 3:   # canvas over the crossings, from stall to stall
			street.part("tarp", Transform3D(Basis.from_scale(Vector3(1.0, 0.5, 0.26)), Vector3(mid, 3.15, STALL_Z.x + 13.0 + g * 14.0)), [Color(0.80, 0.36, 0.08), Color(0.10, 0.30, 0.56), Color(0.10, 0.38, 0.26)][g], 0.5)
	for z in [26.0, 40.0, 54.0, 68.0]:
		_light(Vector3(mid, 3.4, z), Color(1.0, 0.8, 0.48), 1.5, 15.0, true)
	# The lane west to the alley: crates, a string of lanterns, a lamp.
	var l := LANE_W
	deco.box("paving_dark", Vector3(l.get_center().x, G + 0.01, l.get_center().y), Vector3(l.size.x, 0.02, l.size.y))
	for k in 5:   # lanterns down the middle, hung from house to house
		var x := l.position.x + 6.0 + k * 14.0
		street.cable(Vector3(x, 4.4, l.position.y - 0.2), Vector3(x + 0.8, 4.4, l.end.y + 0.2), 0.3, 0.01)
		for i in 3:
			street.lantern(Transform3D(Basis.IDENTITY, Vector3(x + 0.2 + i * 0.2, 4.12, l.position.y + 1.0 + i)))
	for k in 3:
		var at := [Vector3(4.0, G, 40.6), Vector3(5.6, G, 40.6), Vector3(30.0, G, 43.4)][k] as Vector3
		street.part("crates", Transform3D(Basis(Vector3.UP, 0.0 if k < 2 else PI), at), Color.WHITE, 0.5)
		furn.solid_box("wood_dark", at + Vector3(0, 0.4, 0), Vector3(1.2, 0.8, 0.5))
	_light(Vector3(16.0, 3.4, l.get_center().y), Color(1.0, 0.85, 0.6), 0.9, 12.0)


## A row of shophouses on the market (WP-208: narrow, tall, black with rain): 6 m plots over the arcade, five shops open; the rest of the block behind
## them has its own fronts on the harbour road, the lane, the alley and Aisi Road (_block_fronts).
const SHOP_OF := {28.0: ["kl_herbal", "kl_corner_shop"], 50.0: ["kl_dingbian", ""], 68.0: ["kl_tea", ""], 58.0: ["", "kl_tempura"]}
const SHOP_KIND := {"kl_herbal": "herbal", "kl_dingbian": "noodle", "kl_tea": "tea", "kl_corner_shop": "store", "kl_tempura": "kitchen"}


func _row(xb: float, f: float, z0: float, z1: float, s: float, shops: Array) -> void:
	var heights := [4, 5, 3, 4, 5, 3, 4]
	var ax := f + s * ARCADE
	var inner := f - s * (SHOP_D + 0.4)
	var z := z0
	var k := 0
	while z < z1 - 0.1:
		var zb := minf(z + 6.0, z1)
		var opt := {"over": ARCADE, "arcade": true, "fronts": 1, "style": int(_rand(Vector3(f, 2, z), 11) * 900.0), "clutter": 0.4, "rear": ""}
		if shops.has(z):
			var id : String = (SHOP_OF[z] as Array)[0 if s > 0.0 else 1]
			opt["kind"] = SHOP_KIND[id]
			opt["shop"] = "keelung:" + id
			opt["depth"] = SHOP_D
			opt["keep"] = CONTAINERS.map(func(c: Array) -> Vector3: return c[2])
			_light(Vector3(f - s * 4.0, 3.2, (z + zb) * 0.5), Color(1.0, 0.88, 0.7), 0.8, 9.0)
			open_shops += 1
		var tall : int = heights[(k + int(absf(f))) % heights.size()]
		for e : Array in [[k == 0, "side0", z0, -1.0, 17.0], [zb > z1 - 0.1, "side1", z1, 1.0, 79.0]]:
			if !e[0]:
				continue
			if (e[3] < 0.0 and z0 < e[4]) or (e[3] > 0.0 and z1 > e[4]):   # a corner on the harbour road or Aisi Road: a front there too, open where the arcade comes out
				var lo := minf(inner, ax)
				var hi := maxf(inner, ax)
				var at := StreetKit.along_x(lo, hi, e[2], e[3])
				var arc := [0.0, ARCADE] if (ax > inner) == (e[3] < 0.0) else [hi - lo - ARCADE, hi - lo]
				street.over_wall(at, hi - lo, tall, int(_rand(Vector3(f, 5, e[2]), 11) * 900.0), 0.9, {"bare_roof": true, "kind": "plain", "doors": [[arc[0], arc[1], ""]]})
			else:
				opt[e[1]] = ""
		street.house(1, z, zb, f, inner, s, tall, opt)
		k += 1
		z = zb
	deco.box("arcade_tiles", Vector3((f + ax) * 0.5, G + 0.012, (z0 + z1) * 0.5), Vector3(ARCADE, 0.02, z1 - z0))
	_block_fronts(Rect2(minf(xb, inner), z0, absf(inner - xb), z1 - z0))


## The fronts of a market block's other sides: houses facing north and south, 12 m deep, a lower middle between them; the 7GO's place left out of
## the ground floor on the harbour road (WP-124: STORE_CARVE), the house above it whole.
func _block_fronts(r: Rect2) -> void:
	var deep := minf(12.0, r.size.y * 0.5)
	var on_road := r.position.y < 17.0
	for side : float in [-1.0, 1.0]:
		var face := r.position.y if side < 0.0 else r.end.y
		var back := face - side * deep
		var spans := [Vector2(r.position.x, r.end.x)]
		if side < 0.0 and r.intersects(STORE_CARVE):
			spans = [Vector2(r.position.x, STORE_CARVE.position.x), Vector2(STORE_CARVE.end.x, r.end.x)]
			var l := load(STORE_LAYOUT) as StoreLayout
			var roof := G + l.ceiling_height + 0.1
			var c := STORE_CARVE
			const TALL := 4
			var top := GF + ST * (TALL - 1)
			shell.solid_box("concrete", Vector3(c.get_center().x, (roof + top) * 0.5, c.get_center().y), Vector3(c.size.x, top - roof, c.size.y))
			street.walls.box(street._m("raw"), Vector3(c.get_center().x, (roof + GF) * 0.5, c.get_center().y + 0.02), Vector3(c.size.x, GF - roof - 0.12, c.size.y - 0.04))
			street.block_behind(Rect2(c.position.x, c.position.y + 0.02, c.size.x, c.size.y - 0.02), GF, top)
			street.over_wall(StreetKit.along_x(c.position.x, c.end.x, c.position.y, -1.0), c.size.x, TALL, 7, 0.9, {"row": false, "kind": "plain"})
		for sp : Vector2 in spans:
			var n := maxi(1, roundi((sp.y - sp.x) / 8.0))
			var w := (sp.y - sp.x) / n
			for i in n:
				var x0 := sp.x + i * w
				var key := Vector3(x0, side, r.position.y)
				var opt := {"kind": "gate" if _rand(key, 12) < 0.3 else "closed", "over": 0.0 if !on_road and side > 0.0 else [0.0, 0.9, 1.0][int(_rand(key, 13) * 3.0)], "style": int(_rand(key, 14) * 900.0), "clutter": 0.6, "rear": ""}
				if side > 0.0 and x0 < STORE_CARVE.end.x and x0 + w > STORE_CARVE.position.x and back < STORE_CARVE.end.y + 1.0:
					opt.erase("rear")   # its back stands against the 7GO's: a window cage and pots came through into the store room (WP-224)
				if i == 0 and is_equal_approx(sp.x, r.position.x):
					opt["side0"] = ""
				if i == n - 1 and is_equal_approx(sp.y, r.end.x):
					opt["side1"] = ""
				street.house(0, x0, x0 + w, face, back, side, 3 + int(_rand(key, 15) * 2.7), opt)
	if r.size.y > deep * 2.0 + 0.5:
		_mass(Rect2(r.position.x, r.position.y + deep, r.size.x, r.size.y - deep * 2.0), 7.0, "w" if r.position.x < 0.0 else "")


## Aisi Road (愛四路) across the market's south end; its lamps.
func _aisi() -> void:
	var a := AISI
	deco.box("asphalt", Vector3(a.get_center().x, G + 0.006, a.get_center().y), Vector3(a.size.x, 0.012, a.size.y))
	for z in [a.position.y, a.end.y]:   # astride the asphalt's edge (WP-093)
		deco.box("curb", Vector3(a.get_center().x, G + 0.02, z), Vector3(a.size.x, 0.04, 0.2))
	street.road(a, G + 0.018, false)
	for k in 9:
		street.mark("", Vector3(65.0, G + 0.019, a.position.y + 1.2 + k * 1.2), 0.0, Color(0.80, 0.79, 0.74), Vector2(3.4, 0.55), 0.78)
	street.mark("慢", Vector3(20.0, G + 0.018, 83.4), PI * 0.5)
	street.mark("30", Vector3(118.0, G + 0.018, 88.8), -PI * 0.5)
	var feet := []
	for x in [-14.0, 6.0, 28.0, 48.0]:
		feet.append(Vector3(x, G, a.position.y + 0.55))
	street.side_line(feet, Vector3(0, 0, 1))
	feet = []
	for x in [82.0, 102.0, 122.0, 142.0]:
		feet.append(Vector3(x, G, a.position.y + 0.55))
	street.side_line(feet, Vector3(0, 0, 1))
	for x in [6.0, 28.0, 102.0, 122.0]:
		_light(Vector3(x, 5.2, a.position.y + 2.0), Color(1.0, 0.86, 0.62), 1.2, 16.0, true)
	var parked := 0
	for run : Array in [[-18.0, -6.0, 1], [10.0, 24.0, -1], [84.0, 98.0, 1], [120.0, 134.0, -1]]:
		var x : float = run[0]
		while x < run[1]:
			if _rand(Vector3(x, 1, 1), 81) < 0.8 and feet.all(func(q: Vector3) -> bool: return absf(q.x - x) > 0.8):
				_parked.append([Transform3D(Basis(Vector3.UP, (0.0 if run[2] > 0 else PI) + 0.3 + 0.12 * _rand(Vector3(x, 0, 0), 82)), Vector3(x, G + 0.01, a.get_center().y + run[2] * 4.9)), ["car_paint_white", "black_metal", "car_paint_red", "car_paint_silver", "car_paint_blue"][parked % 5]])
				parked += 1
			x += 0.86
	# The alley (x -24..-20), the market's back way.
	deco.box("paving_dark", Vector3(ALLEY.get_center().x, G + 0.01, ALLEY.get_center().y), Vector3(ALLEY.size.x, 0.02, ALLEY.size.y))


## Dianji Temple (奠濟宮), at the market's head across Aisi Road, open to the north: its forecourt (the censer,
## stone lions), the porch's red pillars, the hall (the altar, the god, the offering table, lanterns), the
## swallowtail roof.
func _temple() -> void:
	var c := COURT
	var t := TEMPLE
	deco.box("granite_walk", Vector3(c.get_center().x, G + 0.01, (c.position.y + t.end.y) * 0.5), Vector3(c.size.x, 0.02, t.end.y - c.position.y))
	street.part("censer", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * 1.65), Vector3(65.0, G + 0.02, 97.5)), Color.WHITE, 0.2)   # the censer
	furn.solid_box("ornament_bronze", Vector3(65.0, 1.0, 97.5), Vector3(1.8, 2.0, 1.4))
	street.part("furnace", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * 1.3), Vector3(53.0, G, 98.0)), Color.WHITE, 0.3)
	furn.solid_box("neighbour_tile_red", Vector3(53.0, 1.8, 98.0), Vector3(2.4, 3.6, 2.4))
	for x in [57.0, 73.0]:   # the lions
		furn.solid_box("stone_grey", Vector3(x, 0.9, 102.5), Vector3(1.0, 1.8, 1.3))
		street.part("lion", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * 1.35), Vector3(x, G, 102.5)), Color.WHITE, 0.3)
	for k in 2:   # strings of lanterns over the court
		var wa := Vector3(c.position.x + 0.6, 6.2, 95.0 + k * 4.4)
		var wb := Vector3(c.end.x - 0.6, 6.2, 95.0 + k * 4.4)
		street.cable(wa, wb, 1.0, 0.012)
		for i in range(1, 13):
			var q := i / 13.0
			street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 1.15), wa.lerp(wb, q) - Vector3(0, 4.0 * q * (1.0 - q), 0)))
	var fz := t.position.y + 3.0   # the front wall, behind the porch
	var walls := [[t.position.x, t.position.x + 0.5, fz, t.end.y], [t.end.x - 0.5, t.end.x, fz, t.end.y], [t.position.x, t.end.x, t.end.y - 0.5, t.end.y]]
	for w in walls:
		shell.box("temple_red", Vector3((w[0] + w[1]) * 0.5, TEMPLE_H * 0.5, (w[2] + w[3]) * 0.5), Vector3(w[1] - w[0], TEMPLE_H, w[3] - w[2]))
	# The front wall's three doorways: the middle one 8 m wide, 4.5 high; the sides 3 m, 3.5 high.
	var cuts := [[t.position.x + 2.0, t.position.x + 5.0, 3.5], [61.0, 69.0, 4.5], [t.end.x - 5.0, t.end.x - 2.0, 3.5]]
	var x := t.position.x + 0.5
	for cut in cuts:
		shell.box("temple_red", Vector3((x + cut[0]) * 0.5, TEMPLE_H * 0.5, fz + 0.25), Vector3(cut[0] - x, TEMPLE_H, 0.5))
		shell.box("temple_red", Vector3((cut[0] + cut[1]) * 0.5, (cut[2] + TEMPLE_H) * 0.5, fz + 0.25), Vector3(cut[1] - cut[0], TEMPLE_H - cut[2], 0.5))
		x = cut[1]
	shell.box("temple_red", Vector3((x + t.end.x - 0.5) * 0.5, TEMPLE_H * 0.5, fz + 0.25), Vector3(t.end.x - 0.5 - x, TEMPLE_H, 0.5))
	shell.box("wood_dark", Vector3(t.get_center().x, TEMPLE_H + 0.2, t.get_center().y - 1.0), Vector3(t.size.x + 2.0, 0.4, t.size.y + 2.0))   # the ceiling
	for px in [t.position.x + 1.0, 60.0, 70.0, t.end.x - 1.0]:   # the porch's pillars, dragons wound about them
		furn.solid_box("temple_red", Vector3(px, TEMPLE_H * 0.5, t.position.y + 0.5), Vector3(0.6, TEMPLE_H, 0.6))
		street.part("temple_pillar", Transform3D(Basis(Vector3.UP, PI + px) * Basis.from_scale(Vector3(1.35, (TEMPLE_H - 0.5) / 3.6, 1.35)), Vector3(px, G, t.position.y + 0.5)), Color.WHITE, 0.2)
	for p in [Vector3(58.5, G, 111.0), Vector3(71.5, G, 111.0), Vector3(58.5, G, 117.0), Vector3(71.5, G, 117.0)]:
		furn.solid_box("temple_red", p + Vector3(0, TEMPLE_H * 0.5, 0), Vector3(0.6, TEMPLE_H, 0.6))
		street.part("temple_pillar", Transform3D(Basis(Vector3.UP, p.x * 2.0 + p.z) * Basis.from_scale(Vector3(1.35, TEMPLE_H / 3.6, 1.35)), p), Color.WHITE, 0.2)
	var fat := StreetKit.along_x(t.position.x, t.end.x, fz, -1.0)   # carved panels, painted doors folded back, the plaque, beams
	for sx in [-1.0, 1.0]:
		street.part("temple_wall", StreetKit.at_wall(fat, 11.0 + sx * 5.0, G + 0.02, 0.04) * Transform3D(Basis.from_scale(Vector3(0.82, 1.45, 1.0)), Vector3.ZERO), Color.WHITE, 0.2)
		street.part("temple_wall", StreetKit.at_wall(fat, 11.0 + sx * 10.0, G + 0.02, 0.04) * Transform3D(Basis.from_scale(Vector3(0.80, 1.45, 1.0)), Vector3.ZERO), Color.WHITE, 0.2)
		street.part("temple_doors", Transform3D(Basis(Vector3.UP, PI + sx * 1.35) * Basis.from_scale(Vector3(0.72, 1.45, 0.8)), Vector3(65.0 + sx * 3.75, G + 0.02, fz + 1.55)), Color.WHITE, 0.2)
		street.sign_at("p_couplet", StreetKit.at_wall(fat, 11.0 + sx * 4.25, 2.6, 0.30), 0.04, 2.6)
	for k in 3:
		street.part("temple_beam", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.74, 1.4, 1.2)), Vector3(65.0 + (k - 1) * 7.4, TEMPLE_H - 0.66, t.position.y + 0.15)), Color.WHITE, 0.2)
	# The roofs: the porch's in three, the hall's behind and above it
	street.temple_roofs(Transform3D(Basis(Vector3.UP, PI), Vector3(65.0, TEMPLE_H + 0.42, t.position.y - 1.4)), t.size.x + 3.0, 9.0, 3, 1.0, 1.15)
	street.temple_roofs(Transform3D(Basis(Vector3.UP, PI), Vector3(65.0, TEMPLE_H + 2.3, t.position.y + 8.4)), t.size.x + 2.6, 12.6, 3, 1.1, 1.35)
	street.walls.box(street._m("paint_temple"), Vector3(65.0, TEMPLE_H + 1.4, t.position.y + 14.4), Vector3(t.size.x - 0.4, 2.0, 11.0))
	# The side walls: outside, carved panels with a round window about a slab of the donors' names; inside, two such slabs (WP-204).
	for sx in [-1.0, 1.0]:
		var outside := Basis(Vector3.UP, PI * 0.5 * sx)
		var wx : float = t.get_center().x + sx * t.size.x * 0.5
		street.part("donor_wall", Transform3D(outside * Basis.from_scale(Vector3(1.35, 1.35, 1.0)), Vector3(wx, G + 1.1, 115.5)), Color.WHITE, 0.25)
		for z in [110.4, 120.6]:
			street.part("temple_wall", Transform3D(outside * Basis.from_scale(Vector3(1.6, 1.45, 1.0)), Vector3(wx + sx * 0.02, G + 0.02, z)), Color.WHITE, 0.25)
		for z in [111.6, 116.4]:
			street.part("donor_wall", Transform3D(Basis(Vector3.UP, -PI * 0.5 * sx) * Basis.from_scale(Vector3(1.2, 1.2, 1.0)), Vector3(wx - sx * 0.5, G + 1.2, z)), Color.WHITE, -0.15)
	# Inside: the altar's platform, the god in his niche, the offering tables, cushions, lanterns.
	furn.box("wood_dark", Vector3(65.0, 0.5, t.end.y - 2.5), Vector3(10.0, 1.0, 3.6))
	for k in 3:
		var big := 1.25 if k == 1 else 1.0
		street.part("altar", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(1.5 * big, 1.6 * big, 1.5)), Vector3(65.0 + (k - 1) * 3.4, 1.0, t.end.y - 1.7)), Color.WHITE, -0.12)
	deco.box("fabric_red", Vector3(65.0, 3.4, t.end.y - 0.62), Vector3(10.0, 4.6, 0.16))
	for k in 3:
		street.part("offering_table", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(1.1, 1.05, 1.3)), Vector3(65.0 + (k - 1) * 2.25, G + 0.02, t.end.y - 6.8)), Color.WHITE, 0.15)
	furn.solid_box("temple_red", Vector3(65.0, 0.45, t.end.y - 6.8), Vector3(6.8, 0.9, 1.1))   # the offering tables
	for k in 4:   # cushions
		street.walls.box(street._m("paint_temple"), Vector3(62.0 + k * 2.0, 0.11, t.end.y - 8.8), Vector3(0.62, 0.18, 0.46))
	for q in [Vector3(60.0, 6.4, 112.0), Vector3(70.0, 6.4, 112.0), Vector3(60.0, 6.4, 118.0), Vector3(70.0, 6.4, 118.0), Vector3(62.4, 6.0, 104.0), Vector3(67.6, 6.0, 104.0)]:
		street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 2.2), q), 1.0)
	_light(Vector3(65.0, 5.5, 114.0), Color(1.0, 0.7, 0.45), 1.6, 16.0)
	_light(Vector3(65.0, 3.0, t.end.y - 3.0), Color(1.0, 0.8, 0.5), 1.0, 8.0)
	_light(Vector3(65.0, 5.2, 100.0), Color(1.0, 0.6, 0.4), 1.2, 14.0)


## The shophouses south of Aisi Road (two storeys, under the hillside); the stair lanes between them up to T1.
func _south_blocks() -> void:
	for b in SOUTH_BLOCKS:
		var x0 : float = b[0]
		var x1 : float = b[1]
		var n := maxi(1, roundi((x1 - x0) / 7.0))
		var w := (x1 - x0) / n
		for i in n:
			var key := Vector3(x0 + i * w, 3, 92)
			var opt := {"kind": "gate" if _rand(key, 12) < 0.25 else "closed", "over": [0.0, 0.9, 1.0][int(_rand(key, 13) * 3.0)], "style": int(_rand(key, 14) * 900.0), "clutter": 0.6, "rear": ""}
			if i == 0:
				opt["side0"] = ""
			if i == n - 1:
				opt["side1"] = ""
			street.house(0, x0 + i * w, x0 + (i + 1) * w, AISI.end.y, T1.position.y, -1.0, 2 + int(_rand(key, 15) * 1.6), opt)
	for s in STAIR_LANES:
		var v : Vector2 = s
		deco.box("paving_dark", Vector3((v.x + v.y) * 0.5, G + 0.01, (AISI.end.y + 122.0) * 0.5), Vector3(v.y - v.x, 0.02, 122.0 - AISI.end.y))
		_light(Vector3((v.x + v.y) * 0.5, 3.6, 108.0), Color(1.0, 0.86, 0.62), 0.9, 12.0)
	for x in [STAIR_LANES[0].x + 0.25, STAIR_LANES[0].y - 0.25]:   # the arch at the steps' lane (the sign)
		furn.box("temple_red", Vector3(x, 2.4, AISI.end.y + 0.3), Vector3(0.3, 4.8, 0.3))
	deco.box("temple_red", Vector3((STAIR_LANES[0].x + STAIR_LANES[0].y) * 0.5, 4.6, AISI.end.y + 0.3), Vector3(4.4, 0.4, 0.3))
	street.part("temple_roof", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.50, 0.42, 0.24)), Vector3((STAIR_LANES[0].x + STAIR_LANES[0].y) * 0.5, 4.95, AISI.end.y + 0.3)), Color.WHITE, 0.25)


const OPEN_HOUSES := [[4.0, 84.0], [8.0, 116.0]]   # the plots one can enter: [their terrace, their west side]


## The hillside: three terraces (y 4, 8, 12) on retaining walls, the stairs between, houses along their backs
## (two open), railings at their edges; the lookout's pavilion on T3; the hill above, and Zhongzheng Park's
## white Guanyin on the sign's hill.
func _hillside() -> void:
	for t in [[T1, 4.0], [T2, 8.0], [T3, 12.0]]:
		var r : Rect2 = t[0]
		var y : float = t[1]
		shell.box("retaining", Vector3(r.get_center().x, y * 0.5, r.get_center().y), Vector3(r.size.x, y, r.size.y))
		deco.box("paving", Vector3(r.get_center().x, y + 0.01, r.position.y + 4.5), Vector3(r.size.x, 0.02, 9.0))
		var wall := StreetKit.along_x(r.position.x, r.end.x, r.position.y, -1.0)   # drains in the wall, creepers over its edge
		for k in int(r.size.x / 4.0):
			var x := 2.0 + k * 4.0 + 2.0 * _rand(Vector3(k, y, 0), 91)
			var wx := (wall * Vector3(x, 0, 0)).x   # (the wall's own x runs west)
			if STAIRS.any(func(q: Array) -> bool: return wx > q[0] - 1.6 and wx < q[1] + 1.6):
				continue
			var open_house := OPEN_HOUSES.any(func(q: Array) -> bool: return absf(q[0] + 4.0 - y) < 0.1 and wx > q[1] - 1.5 and wx < q[1] + 9.5)
			if _rand(Vector3(k, y, 1), 91) < 0.6 and !open_house:   # not down the back wall of a house one can enter (WP-224)
				street.part("vine", StreetKit.at_wall(wall, x, y - 0.02, 0.03) * Transform3D(Basis.from_scale(Vector3(1.3, 1.2 + _rand(Vector3(k, y, 2), 91), 1.0)), Vector3.ZERO), Color.WHITE, 0.4)
			if _rand(Vector3(k, y, 3), 91) < 0.4 and y > 4.5:
				street.part("weeds", StreetKit.at_wall(wall, x + 1.2, y - 4.0, 0.05), Color.WHITE, 0.4)
	var top := HILL_S   # what stops one leaving the terraces; the slopes that are seen: _hills
	shell.solid_box("hill", Vector3(-2.0, top * 0.5, 179.0), Vector3(44.0, top, 102.0))                      # west: x -24..20
	shell.solid_box("hill", Vector3(85.0, top * 0.5, 207.0), Vector3(130.0, top, 46.0))                      # behind T3: z 184..230
	shell.solid_box("hill", Vector3(161.0, (top + 4.0) * 0.5, 179.0), Vector3(22.0, top + 4.0, 102.0))      # east: x 150..172
	var god := Vector2(232.0, 60.0)   # the white Guanyin of Zhongzheng Park (中正公園) on the hill east of the harbour: seen from the town and the lookout
	var gy := StreetKit.hill_height(god, EAST_HILL, EAST_HIGH, EAST_OPEN)
	street.walls.box(street._m("paint_white"), Vector3(god.x, gy + 1.0, god.y), Vector3(13.0, 8.0, 13.0))
	street.walls.box(street._m("paint_stone"), Vector3(god.x, gy + 5.1, god.y), Vector3(14.2, 0.5, 14.2))
	street.part("guanyin", Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis.from_scale(Vector3.ONE * 1.25), Vector3(god.x, gy + 5.3, god.y)), Color.WHITE, 0.25)
	for s in STAIRS:
		_stairs(s[0], s[1], s[2], s[3], s[4])
	_houses(T1, OPEN_HOUSES[0][0], [[OPEN_HOUSES[0][1], "open"]])
	_houses(T2, OPEN_HOUSES[1][0], [[OPEN_HOUSES[1][1], "open"]])
	_houses(T3, 12.0, [])
	# Railings: behind the temple on T1's edge; along T2's and T3's edges, open at the stairs' heads.
	_rail(Vector3(50.0, 4.0, T1.position.y + 0.15), Vector3(80.0, 4.0, T1.position.y + 0.15))
	for t in [[T2, 8.0], [T3, 12.0]]:
		var r : Rect2 = t[0]
		var y : float = t[1]
		var a := r.position.x + 0.2
		for s in STAIRS:
			if absf(float(s[4]) - y) < 0.1 and float(s[3]) > 0.1:
				_rail(Vector3(a, y, r.position.y + 0.15), Vector3(float(s[0]) - 0.1, y, r.position.y + 0.15))
				a = float(s[1]) + 0.1
		_rail(Vector3(a, y, r.position.y + 0.15), Vector3(r.end.x - 0.2, y, r.position.y + 0.15))
	for p in [Vector3(48.0, 4.0, 129.0), Vector3(104.0, 4.0, 129.0), Vector3(30.0, 8.0, 145.0), Vector3(140.0, 8.0, 145.0), Vector3(120.0, 12.0, 161.0)]:
		furn.cylinder("steel_brushed", p, 0.09, 0.06, 4.4, 8)
		street.part("lamp", Transform3D(Basis.IDENTITY, p + Vector3(0, 4.2, 0.06)), Color.WHITE, 0.3)
		_light(p + Vector3(0, 3.9, 1.0), Color(1.0, 0.84, 0.58), 1.0, 13.0, true)
	# T3: the lookout's pavilion (涼亭), its benches and coin telescope; trees.
	var lk := LOOKOUT
	for c in [Vector2(lk.position.x + 0.4, lk.position.y + 0.9), Vector2(lk.end.x - 0.4, lk.position.y + 0.9), Vector2(lk.position.x + 0.4, lk.end.y - 0.4), Vector2(lk.end.x - 0.4, lk.end.y - 0.4)]:
		furn.cylinder("temple_red", Vector3(c.x, 12.0, c.y), 0.2, 0.2, 3.0, 12)
		deco.cylinder("stone_grey", Vector3(c.x, 12.0, c.y), 0.34, 0.28, 0.3, 12)
	deco.box("temple_red", Vector3(lk.get_center().x, 14.9, lk.get_center().y + 0.3), Vector3(lk.size.x, 0.3, lk.size.y - 1.0))
	street.temple_roofs(Transform3D(Basis(Vector3.UP, PI), Vector3(lk.get_center().x, 15.1, lk.position.y - 0.2)), lk.size.x + 1.8, lk.size.y + 1.0, 1, 0.0, 0.95)
	for x in [lk.position.x + 3.0, lk.end.x - 3.0]:
		street.part("park_bench", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(1.5, 1, 1)), Vector3(x, 12.0, lk.end.y - 1.6)), Color.WHITE, 0.4)
		furn.solid_box("wood_dark", Vector3(x, 12.25, lk.end.y - 1.6), Vector3(2.7, 0.5, 0.5))
	furn.cylinder("steel_brushed", Vector3(lk.get_center().x, 12.0, lk.position.y + 1.4), 0.07, 0.07, 1.15, 10)
	deco.box("fabric_red", Vector3(lk.get_center().x, 13.18, lk.position.y + 1.4), Vector3(0.16, 0.12, 0.2))   # a coin telescope
	deco.tube("steel_brushed", Vector3(lk.get_center().x, 13.36, lk.position.y + 1.66), Vector3(lk.get_center().x, 13.30, lk.position.y + 1.0), 0.075, 12, true)
	deco.tube("black_metal", Vector3(lk.get_center().x, 13.366, lk.position.y + 1.74), Vector3(lk.get_center().x, 13.36, lk.position.y + 1.66), 0.05, 10, true)
	_light(Vector3(lk.get_center().x, 14.6, lk.get_center().y), Color(1.0, 0.86, 0.6), 1.0, 12.0, true)
	for x in [28.0, 58.0, 108.0, 142.0]:
		_tree(Vector3(x, 12.0, 171.0), 0.95, "banyan" if x in [58.0, 142.0] else "tree_camphor")


## A flight of 0.2 m steps, 0.3 m treads, from [param z0] on the lower level towards +z (uphill, south); sloped
## parapets where it climbs between houses on a terrace (from y 4 up).
func _stairs(x0: float, x1: float, z0: float, y0: float, y1: float) -> void:
	var n := roundi((y1 - y0) / 0.2)
	for k in n:
		var za := z0 + k * 0.3
		shell.box("concrete", Vector3((x0 + x1) * 0.5, y0 + (k + 1) * 0.1, za + 0.15), Vector3(x1 - x0, (k + 1) * 0.2, 0.3))
	var run := n * 0.3
	var ang := atan2(y1 - y0, run)
	var plen := sqrt(run * run + (y1 - y0) * (y1 - y0))
	var c := Vector3(0, (y0 + y1) * 0.5, z0 + run * 0.5)
	for x in [x0 - 0.12, x1 + 0.12]:
		if y0 > 0.1:
			furn.box("retaining", c + Vector3(x, 0.3, 0), Vector3(0.24, 1.6, plen), Basis(Vector3.RIGHT, -ang))
		else:
			deco.tube("steel_brushed", Vector3(x + (0.2 if x < x0 else -0.2), y0 + 1.0, z0), Vector3(x + (0.2 if x < x0 else -0.2), y1 + 1.0, z0 + run), 0.03, 6)
	steps += 1


## Houses along a terrace's back, in 8 m plots (none where a flight of stairs climbs): one storey (平房) of
## tile or plaster with a water tank, tin shacks, gardens; [param open] plots are entered (a doorway, loot).
func _houses(r: Rect2, y: float, open: Array) -> void:
	var back := r.end.y
	var front := back - 7.0
	var kinds := ["house", "shack", "house", "garden", "house", "shack"]
	var facades := ["xs_tile_cream", "xs_plaster", "xs_tile_red", "xs_mosaic"]
	var tins := ["corrugated_blue", "corrugated_grey", "corrugated_red"]
	var x := r.position.x
	var k := 0
	while x < r.end.x - 4.0:
		var a := x
		var b := minf(x + 8.0, r.end.x)
		x = b
		k += 1
		var blocked := false
		for s in STAIRS:
			if absf(float(s[3]) - y) < 0.1 and float(s[0]) < b and float(s[1]) > a:
				blocked = true
		if blocked:
			continue
		var kind : String = kinds[(k + int(y)) % kinds.size()]
		for o in open:
			if absf(float(o[0]) - a) < 0.1:
				kind = "open"
		var cx := (a + b) * 0.5
		var w := b - a - 0.4
		var face := StreetKit.along_x(a + 0.2, b - 0.2, front, -1.0)   # the way out is north, over the town; local x runs west
		face.origin.y = y
		match kind:
			"house":
				var tall := 1 + int(_rand(Vector3(cx, y, 0), 51) * 1.7)
				var skin : String = ["cream_long", "raw", "white_mosaic", "paint_green", "paint_pink", "brown_brick"][(k * 5 + int(y)) % 6]
				var h := 3.1 * tall
				shell.solid_box("concrete", Vector3(cx, y + h * 0.5, (front + back) * 0.5), Vector3(w, h, 7.0))
				street.walls.box(_terrace_wall(skin, y), Vector3(cx, y + h * 0.5, (front + back) * 0.5), Vector3(w, h, 7.0))
				street.walls.box(_terrace_wall("raw", y), Vector3(cx, y + h + 0.2, (front + back) * 0.5), Vector3(w + 0.16, 0.4, 7.16))
				street.cottage_face(StreetKit.at_wall(face, 0.0, 0.0, 0.015), w, [w - 2.0, w - 4.4] if w > 6.5 else [w - 2.0], 1.2, houses)
				if tall > 1:
					for i in 3:
						street._pane(["win_a", "win_c", "win_d"][(i + k) % 3], StreetKit.at_wall(face, 1.6 + i * 2.2, 4.1, 0.13), 0.6)
						if (i + k) % 3 != 1:
							street.part(["cage_bars", "cage_deep", "cage_flat"][(i + k) % 3], StreetKit.at_wall(face, 1.6 + i * 2.2, 4.12, 0.03), StreetKit.IRON[(k + i) % StreetKit.IRON.size()], 0.7)
				street.part("tank" if k % 2 == 0 else "shed_tin", Transform3D(Basis(Vector3.UP, PI if k % 2 else 0.0) * Basis.from_scale(Vector3.ONE * (0.8 if k % 2 == 0 else 0.95)), Vector3(cx + (1.6 if k % 2 == 0 else 0.0), y + h + 0.4, back - 2.0 if k % 2 == 0 else front + 1.0)), StreetKit.TIN[k % StreetKit.TIN.size()], 0.6)
			"shack":
				shell.solid_box("corrugated_grey", Vector3(cx, y + 1.4, (front + back) * 0.5 + 0.5), Vector3(w, 2.8, 6.0))
				var tin : String = ["tin_green", "tin_grey", "tin_blue", "tin_red", "tin_cream"][k % 5]
				street.walls.box(_terrace_wall(tin, y), Vector3(cx, y + 1.4, (front + back) * 0.5 + 0.5), Vector3(w, 2.8, 6.0))
				street.walls.box(_terrace_wall("tin_grey", y), Vector3(cx, y + 2.98, (front + back) * 0.5 + 0.35), Vector3(w + 0.5, 0.08, 6.9), Basis(Vector3.RIGHT, 0.06))
				street.cottage_face(StreetKit.at_wall(face, 0.0, 0.0, -0.985), w, [w - 2.2], 1.4, houses)
				for i in 4:   # tyres and bricks on its roof against the typhoons
					street.part("tyres", Transform3D(Basis.from_scale(Vector3(0.8, 0.18, 0.8)), Vector3(a + 1.2 + i * 1.8, y + 3.05, front + 2.4 + (i % 2) * 2.6)), Color.WHITE, 0.6)
			"garden":
				furn.box("xs_plaster", Vector3(cx, y + 0.5, front + 0.1), Vector3(w, 1.0, 0.2))
				deco.box("soil", Vector3(cx, y + 0.02, (front + back) * 0.5), Vector3(w, 0.04, 6.6))
				for i in 3:
					street.part("veg_bed", Transform3D(Basis(Vector3.UP, PI * (i % 2)), Vector3(a + 1.5 + i * 2.4, y + 0.03, (front + back) * 0.5 + 0.4)), Color.WHITE, 0.3)
				street.part("drum", Transform3D(Basis.IDENTITY, Vector3(b - 0.8, y, back - 0.7)), Color(0.10, 0.30, 0.58), 0.5)
			"open":
				_open_house(a + 0.2, b - 0.2, front, back, y)
		if kind != "garden":
			street.part(["pots_row", "pots_corner", "clutter", "pots_row", "bicycle"][houses % 5], Transform3D(Basis(Vector3.UP, PI), Vector3(b - 1.4, y, front - 0.38)), Color.WHITE, 0.5)
		houses += 1


## A wall of the kit whose streaks and green foot stand on a terrace at [param y].
func _terrace_wall(key: String, y: float) -> String:
	var name := "%s@%.0f" % [key, y]
	street.walls.set_material(name, StreetKit.wall_material(key, y + 3.1, 3.1, y))
	return name


## A house entered: walls 0.2 m, a doorway (1.8 by 2.6 m) in its front, the roof; one room to live in: bed, bench, table, kitchen, altar.
func _open_house(x0: float, x1: float, front: float, back: float, y: float) -> void:
	var h := 3.2
	var cx := (x0 + x1) * 0.5
	shell.box("xs_plaster", Vector3(cx, y + h * 0.5, back - 0.1), Vector3(x1 - x0, h, 0.2))
	for x in [x0 + 0.1, x1 - 0.1]:
		shell.box("xs_plaster", Vector3(x, y + h * 0.5, (front + back) * 0.5), Vector3(0.2, h, back - front))
	var dw := 0.9   # half the doorway: 1.8 m wide, 2.6 m high, so the navigation's agent (0.4 m, 1.8 m: 2.0 in voxels) bakes through
	shell.box("xs_plaster", Vector3((x0 + cx - dw) * 0.5, y + h * 0.5, front + 0.1), Vector3(cx - dw - x0, h, 0.2))
	shell.box("xs_plaster", Vector3((cx + dw + x1) * 0.5, y + h * 0.5, front + 0.1), Vector3(x1 - cx - dw, h, 0.2))
	shell.box("xs_plaster", Vector3(cx, y + 2.9, front + 0.1), Vector3(dw * 2.0, 0.6, 0.2))   # the lintel: 2.6 m clear
	shell.box("concrete_dark", Vector3(cx, y + h + 0.1, (front + back) * 0.5), Vector3(x1 - x0 + 0.2, 0.2, back - front + 0.2))
	var which := int(y) / 4
	var w := x1 - x0
	HomeKit.one_room(street, furn, deco, Transform3D(Basis.IDENTITY, Vector3(x0, y, front)), w, back - front, h, Vector3(w * 0.5 - dw, w * 0.5 + dw, 2.6), which, [
		["bed_home", 1.35, 5.72, Vector2(0, -1), HomeKit.QUILTS[which % HomeKit.QUILTS.size()]], ["clothes_heap", 2.75, 4.25, Vector2(0.5, 1), null],
		["table_home", w - 1.4, 2.4, Vector2(0.3, 1), null], ["kitchen_run", w - 1.55, 6.79, Vector2(0, -1), HomeKit.CUPBOARDS[which % HomeKit.CUPBOARDS.size()]],
		["water_jugs", w - 0.5, 5.4, Vector2(-1, 0), null], ["sofa_home", 0.62, 2.2, Vector2(1, 0), HomeKit.CUSHIONS[which % HomeKit.CUSHIONS.size()]],
		["tea_table", 1.75, 2.2, Vector2(1, 0), null], ["shrine_home", w - 0.21, 4.2, Vector2(-1, 0), null], ["pictures", 0.215, 2.2, Vector2(1, 0), null, 1.75],
		["calendar", w - 0.215, 1.5, Vector2(-1, 0), null, 1.7], ["switch_wall", w * 0.5 + dw + 0.35, 0.21, Vector2(0, 1), null], ["fan_wall", w - 0.22, 2.9, Vector2(-1, 0), null, 2.35]])
	street.cottage_face(Transform3D(Basis(Vector3.UP, PI), Vector3(x1, y, front - 0.015)), x1 - x0, [], -1.0, houses)
	_light(Vector3(cx, y + 2.8, (front + back) * 0.5), Color(1.0, 0.86, 0.66), 0.7, 7.0)


func _rail(a: Vector3, b: Vector3) -> void:
	var d := b - a
	var len := d.length()
	if len < 0.3:
		return
	street.railing(a, b, 1.1, "rail_green")
#endregion

#region Helpers
func _tree(p: Vector3, scale: float, what := "tree_camphor") -> void:
	street.part(what, Transform3D(Basis(Vector3.UP, _rand(p, 91) * TAU) * Basis.from_scale(Vector3.ONE * scale), p), Color.WHITE, 0.35)
	furn.solid_box("bark", p + Vector3(0, 1.6, 0), Vector3(0.8 if what == "banyan" else 0.42, 3.2, 0.8 if what == "banyan" else 0.42))


func _light(p: Vector3, col: Color, energy: float, rng: float, dusk := false) -> void:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.shadow_enabled = false
	add_child(l)
	if dusk:
		StreetLights.at_dusk(l)
#endregion
