class_name ZhongheIndustrial
extends Node3D
## WP-077 stage 2 (D-130): the Zhonghe industrial park (中和工業區), west of Yonghe town along Jian 1st Road
## (建一路, Yonghe Road's line carried on). Act 3's shopping list is here: fuel, engine parts and a truck that
## starts (a3_industrial, WP-079; the escape routes' chains, WP-088).
## - The park's gantry over the road and the guard booth; the road west to the flood wall at the Tucheng end.
## - North of the road:
##   - Warehouse A (永豐物流), open: a roll-up door and a side door; four rows of pallet racks, a forklift in the
##     main aisle, the office in the corner, a workbench; skylights in the roof.
##   - Warehouse B, shut, with a box truck backed up to its dock.
##   - The container yard behind both, stacks two high.
##   - Ta-Fa Auto Repair (大發汽車修理廠): three bays (a car up on a lift, an engine on a stand, oil drums), tool
##     cabinets and parts shelves along the back; workshops and a scrap yard behind.
## - South of the road, behind chain-link fences with gates:
##   - The diesel depot: two tanks inside a bund wall, the pump canopy by the gate, the pump house (a locker
##     with a fuel can in it).
##   - The truck yard: box trucks, a tractor and trailer, containers (one open), the gatehouse.
##   - Hsin-Yi Precision Metal's factory, shut.
## Story points for WP-079 (STORY_POINTS): the forklift, the diesel pump, the truck, the engine parts.
## Built like YongheTown: a child of the landing, its collision under the landing's navigation region
## ([member nav_root]); its infected zones join the landing's population. x east, ground at y 0.

const G := 0.0
const AREA := Rect2(-476.0, -72.0, 180.0, 160.0)      # x -476..-296, z -72..88
const ROAD := Rect2(-476.0, -8.0, 182.0, 16.0)        # Jian 1st Road, x -476..-294 (meets Yonghe Road's asphalt)
const GANTRY_X := -300.0
const FENCE_Z := -10.0                                # the south lots' fence along the road
const WEST_X := -476.0                                # the flood wall
const WH_A := Rect2(-398.0, 20.0, 58.0, 40.0)         # warehouse A (open), x -398..-340, z 20..60
const WH_B := Rect2(-470.0, 20.0, 58.0, 40.0)         # warehouse B (shut)
const WH_H := 8.0
const WH_RIDGE := 9.6
const WH_DOOR := Vector2(-385.0, -380.5)              # A's open roll-up door (x), 4.5 m wide
const WH_DOOR_H := 4.5
const WH_SIDE_DOOR := Vector2(44.0, 45.8)             # A's side door in its east wall (z), 1.8 m
const RACK_ROWS := [28.0, 34.0, 46.0, 52.0]
const RACK_SEGS := [Vector2(-386.0, -372.0), Vector2(-368.0, -346.0)]
const OFFICE := Rect2(-397.6, 53.0, 8.6, 6.6)
const OFFICE_DOOR := Vector2(-396.0, -394.2)
const GARAGE := Rect2(-334.0, 16.0, 26.0, 18.0)        # x -334..-308, z 16..34
const GARAGE_H := 5.5
const BAYS := [Vector2(-332.0, -326.0), Vector2(-324.0, -318.0), Vector2(-316.0, -310.0)]
const BAY_H := 4.2
const WORKSHOPS := OldHouses.WORKS                     # behind the garage and the two old houses (WP-215: OldHouses)
const SCRAP := OldHouses.YARD
const DEPOT := Rect2(-470.0, -70.0, 60.0, 58.0)        # x -470..-410, z -70..-12
const BUND := Rect2(-466.0, -64.0, 52.0, 36.0)        # the bund wall, x -466..-414, z -64..-28
const BUND_GAP := Vector2(-444.0, -441.0)             # its way in (north side, x)
const TANKS := [Vector3(-452.0, G, -46.0), Vector3(-428.0, G, -46.0)]
const TANK_R := 6.0
const CANOPY := Rect2(-464.0, -24.0, 18.0, 8.0)
const PUMP_HOUSE := Rect2(-436.0, -24.0, 8.0, 8.0)
const PUMP_DOOR := Vector2(-433.2, -431.4)
const YARD := Rect2(-404.0, -70.0, 64.0, 58.0)          # the truck yard, x -404..-340
const FACTORY := Rect2(-334.0, -66.0, 34.0, 52.0)
const GATES := [Vector2(-460.0, -444.0), Vector2(-382.0, -366.0)]   # in the south fence (x): the depot, the yard
const LOT_FENCES := [-407.0, -338.0]                  # between the south lots (x), from the fence to the south wall
const SIGNAGE := "res://game/world/regions/new_taipei/industrial/industrial_signage.json"
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const DETAIL_RANGE := 400.0

## For WP-079: where its beats stand (each on the ground, in reach).
const STORY_POINTS := {
	"forklift": Vector3(-370.0, G, 42.2),
	"diesel_pump": Vector3(-458.0, G, -18.2),
	"truck": Vector3(-377.2, G, -51.4),
	"engine_parts": Vector3(-321.0, G, 23.5),
}

## WP-079 stage 1 (D-135), the shopping list: the box truck that can be made to run (a DrivableCar, the delivery
## body, nose north to the yard's gate); the battery crate's slot on the top beam of warehouse A's rack (row
## z 46, east run, first bay: left empty of boxes), and where the forklift sets it down in the aisle; the
## forklift's keys on the office desk; the forklift's controls (its south side, facing the aisle).
const TRUCK_POS := Vector3(-372.5, 0.9, -48.0)
const BATTERY_SLOT := Vector3(-366.625, 4.92, 46.0)
const CRATE_FLOOR := Vector3(-366.6, G, 42.6)
const BATTERY_FLOOR := Vector3(-366.6, G + 0.25, 41.5)   # the battery, out of the crate, in front of it
const KEYS_SPOT := Vector3(-395.3, 0.8, 58.9)
const FORKLIFT_PANEL := Vector3(-369.9, 0.92, 39.40)   # on its side, by the seat

## Infected zones: [id, rect, count, respawn, variant].
const SPAWN_ZONES := [
	[&"zh_road", Rect2(-460.0, -7.0, 150.0, 14.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"zh_warehouse", Rect2(-396.0, 38.0, 48.0, 6.0), 4, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"zh_truck_yard", Rect2(-400.0, -46.0, 50.0, 30.0), 4, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"zh_depot", Rect2(-462.0, -26.0, 14.0, 8.0), 2, InfectedSpawnZone.Respawn.NEVER, "brute"],
	[&"zh_garage", Rect2(-330.0, 18.0, 18.0, 6.0), 2, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"zh_containers", Rect2(-466.0, 62.5, 110.0, 3.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, "runner"],
]

## Points of interest (free roam, the world map): [id, label, player position, look at].
const POIS := [
	["zh_gate", "Zhonghe industrial park – the gate on Jian 1st Rd", Vector3(-292.0, 1.0, 0.0), Vector3(-330.0, 1.0, 0.0)],
	["zh_warehouse", "Zhonghe – Yong-feng warehouse A", Vector3(-382.8, 1.0, 23.0), Vector3(-370.0, 1.0, 40.0)],
	["zh_forklift", "Zhonghe – the forklift in warehouse A", Vector3(-372.0, 1.0, 40.0), Vector3(-370.0, 1.0, 42.2)],
	["zh_garage", "Zhonghe – Ta-Fa Auto Repair", Vector3(-321.0, 1.0, 12.0), Vector3(-321.0, 1.0, 30.0)],
	["zh_depot", "Zhonghe – the diesel depot", Vector3(-452.0, 1.0, -12.0), Vector3(-452.0, 1.0, -40.0)],
	["zh_truck_yard", "Zhonghe – the truck yard", Vector3(-374.0, 1.0, -14.0), Vector3(-380.0, 1.0, -50.0)],
	["zh_containers", "Zhonghe – the container yard", Vector3(-405.0, 1.0, 62.0), Vector3(-440.0, 1.0, 72.0)],
	["zh_west_end", "Zhonghe – the flood wall at the Tucheng end", Vector3(-462.0, 1.0, 2.0), Vector3(-476.0, 1.0, 0.0)],
]

## Loot: [id, prefab, position, facing, table, label, guaranteed].
const CONTAINERS := [
	["zhonghe/wh_rack_0", "shelf", Vector3(-387.2, G, 28.0), Vector3(-1, 0, 0), "industrial", "Pallet rack", []],
	["zhonghe/wh_rack_1", "shelf", Vector3(-345.2, G, 34.0), Vector3(1, 0, 0), "industrial", "Pallet rack", []],
	["zhonghe/wh_rack_2", "cabinet", Vector3(-387.2, G, 52.0), Vector3(-1, 0, 0), "industrial", "Parts bin", []],
	["zhonghe/wh_bench", "drawer_unit", Vector3(-341.0, G, 38.6), Vector3(-1, 0, 0), "industrial", "Workbench drawers", []],
	["zhonghe/wh_office", "drawer_unit", Vector3(-393.4, G, 58.9), Vector3(0, 0, -1), "office_desk", "Office desk", []],
	["zhonghe/garage_tools_0", "cabinet", Vector3(-331.0, G, 33.3), Vector3(0, 0, -1), "garage", "Tool cabinet", []],
	["zhonghe/garage_tools_1", "cabinet", Vector3(-327.8, G, 33.3), Vector3(0, 0, -1), "garage", "Tool cabinet", []],
	["zhonghe/garage_parts_0", "shelf", Vector3(-319.0, G, 33.3), Vector3(0, 0, -1), "garage", "Parts shelf", []],
	["zhonghe/garage_parts_1", "shelf", Vector3(-315.0, G, 33.3), Vector3(0, 0, -1), "garage", "Parts shelf", []],
	["zhonghe/garage_desk", "drawer_unit", Vector3(-309.0, G, 32.4), Vector3(-1, 0, 0), "store_counter", "Workshop desk", []],
	["zhonghe/pump_house", "cabinet", Vector3(-432.0, G, -23.2), Vector3(0, 0, 1), "garage", "Pump house locker", [&"fuel_can"]],
	["zhonghe/truck_0", "vehicle_boot", Vector3(-395.05, G, -52.6), Vector3(1, 0, 0), "car_boot", "Truck cab", []],
	["zhonghe/truck_1", "vehicle_boot", Vector3(-379.05, G, -52.6), Vector3(1, 0, 0), "car_boot", "Truck cab", []],
	["zhonghe/gate_booth", "drawer_unit", Vector3(-303.0, G, 11.6), Vector3(0, 0, -1), "store_counter", "Guard booth drawer", []],
	["zhonghe/gatehouse", "drawer_unit", Vector3(-362.0, G, -16.0), Vector3(0, 0, -1), "office_desk", "Gatehouse desk", []],
	["zhonghe/container_bag", "bag", Vector3(-352.6, G + 0.1, -30.0), Vector3(1, 0, 0), "industrial", "Left in a container", []],
]

var nav_root : Node3D
var geo : Node3D
var detail : Node3D
var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var street : StreetKit             # containers, racks, pallets, windows, signs, wires (WP-208)
var boards := 0
var glass := MeshKit.new()    # the warehouses' skylights: no shadows, so daylight comes through
var containers : Array[LootContainer] = []
var zones : Array[InfectedSpawnZone] = []
var labels : Array[Label3D] = []
var lights : Array[OmniLight3D] = []
var trucks := 0
var stacked := 0              # shipping containers
var truck : DrivableCar       # the box truck (WP-079): story mode locks it until it runs


func _ready() -> void:
	name = "ZhongheIndustrial"
	add_to_group(&"zhonghe_industrial")
	var mats := ["concrete", "concrete_dark", "white_paint", "steel_brushed", "black_metal", "glass_clear", "wood_light", "wood_dark",
		"corrugated_red", "corrugated_blue", "corrugated_grey", "paving", "paving_dark", "parking_floor", "car_paint_red", "car_paint_white",
		"car_paint_blue", "car_paint_silver", "car_paint_yellow", "yellow_paint", "rubber", "cloth_mid", "emissive_amber", "fabric_red", "xs_plaster"]
	T101Materials.apply(shell, mats)
	T101Materials.apply(furn, mats)
	deco.collide = false
	T101Materials.apply(deco, mats + ["asphalt", "road_marking", "road_marking_yellow", "frame_metal", "car_glass"])
	glass.collide = false
	for t in [["shed_white", Color(0.82, 0.83, 0.8)], ["shed_blue", Color(0.24, 0.38, 0.55)], ["shed_trim", Color(0.18, 0.3, 0.45)],
			["rack_blue", Color(0.12, 0.3, 0.6)], ["rack_orange", Color(0.92, 0.45, 0.1)], ["cardboard", Color(0.62, 0.47, 0.3)],
			["forklift_yellow", Color(0.95, 0.72, 0.08)], ["tank_white", Color(0.88, 0.88, 0.86)], ["oil_drum", Color(0.15, 0.32, 0.55)],
			["container_red", Color(0.62, 0.16, 0.1)], ["container_blue", Color(0.12, 0.28, 0.5)], ["container_green", Color(0.18, 0.4, 0.28)],
			["container_grey", Color(0.5, 0.52, 0.52)], ["scrap", Color(0.35, 0.27, 0.2)], ["tyre", Color(0.08, 0.08, 0.08)],
			["engine", Color(0.3, 0.32, 0.34)], ["sandbag", Color(0.55, 0.5, 0.36)]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.roughness = 0.75
		m.metallic = 0.3 if String(t[0]).begins_with("shed") or String(t[0]).begins_with("container") or String(t[0]).begins_with("tank") else 0.0
		for k in [shell, furn, deco]:
			k.set_material(t[0], m)
	var chain := StandardMaterial3D.new()   # chain-link: see-through
	chain.albedo_color = Color(0.55, 0.58, 0.6, 0.35)
	chain.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	chain.cull_mode = BaseMaterial3D.CULL_DISABLED
	furn.set_material("chain", chain)
	var sky := StandardMaterial3D.new()
	sky.albedo_color = Color(0.75, 0.85, 0.9, 0.3)
	sky.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.set_material("skylight", sky)
	StreetKit.clothe([shell, furn, deco], 4.0, 4.0, G, {"shed_white": "tin_white", "shed_blue": "tin_blue", "white_paint": "paint_white"})
	street = StreetKit.new(furn, 80)
	street.plates = "zh"
	street.ground = G
	street.gf = 4.0
	street.st = 3.4
	street.use_storeys()
	street.lit_share = 0.25
	geo = Node3D.new()
	geo.name = "ZhongheGeometry"
	(nav_root if nav_root else self).add_child(geo)
	detail = Node3D.new()
	detail.name = "Detail"
	add_child(detail)
	_ground()
	_gate()
	_warehouse(WH_A, true)
	_warehouse(WH_B, false)
	_racks()
	_container_yard()
	_garage()
	_back_lots()
	_depot()
	_yard()
	_factory()
	_fences()
	_edges()
	_signs()
	shell.build_into(geo, "Shell", true, 1)
	furn.build_into(geo, "Furniture", true, 1)
	deco.build_into(detail, "Detail", false)
	street.build_into(self, "Street")
	var sk := glass.build_into(detail, "Skylights", false)
	if sk:
		sk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	VisibilityLimiter.attach(detail, DETAIL_RANGE)
	for c in CONTAINERS:
		var g : Array[StringName] = []
		for it in c[6]:
			g.append(it)
		containers.append(InteriorKit.container(geo, c[1], c[2], c[3], c[0], load("res://game/items/loot_tables/%s.tres" % c[4]), c[5], g))
	truck = DrivableCar.new()
	truck.name = "YardTruck"
	truck.fuel = 30.0   # what was left in the tank (WP-058)
	truck.body_kind = &"delivery"
	truck.position = TRUCK_POS   # nose north (the car's front is its +Z)
	add_child(truck)


func add_zones_to(pop: Node) -> void:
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


static func pois() -> Array[Dictionary]:
	var list : Array[Dictionary] = []
	for p in POIS:
		list.append({"id": p[0], "label": p[1], "pos": p[2], "look": p[3], "keys": []})
	return list


static func _rand(p: Vector3, salt: int) -> float:
	var h := hash(Vector3i(roundi(p.x * 10.0), roundi(p.y * 10.0), roundi(p.z * 10.0)) + Vector3i(salt * 7919, salt, 0))
	return float(absi(h) % 10007) / 10007.0


#region Ground, the road, the gate
func _ground() -> void:
	shell.box("paving", Vector3(AREA.get_center().x, G - 0.15, AREA.get_center().y), Vector3(AREA.size.x, 0.3, AREA.size.y))
	deco.box("asphalt", Vector3(ROAD.get_center().x, G + 0.006, 0.0), Vector3(ROAD.size.x, 0.012, ROAD.size.y))
	street.road(ROAD, G + 0.018)
	for r in [YARD, Rect2(WH_B.position.x, 10.0, WH_A.end.x - WH_B.position.x, 10.0)]:   # the yard; the warehouses' aprons
		deco.box("asphalt" if r == YARD else "concrete_dark", Vector3(r.get_center().x, G + 0.006, r.get_center().y), Vector3(r.size.x, 0.012, r.size.y))
	for r in [Rect2(GARAGE.position.x, 10.0, GARAGE.size.x, GARAGE.position.y - 10.0), Rect2(DEPOT.position.x, CANOPY.position.y, 36.0, FENCE_Z - CANOPY.position.y)]:
		deco.box("concrete_dark", Vector3(r.get_center().x, G + 0.006, r.get_center().y), Vector3(r.size.x, 0.012, r.size.y))
	for r in [WH_A, WH_B, GARAGE]:   # concrete floors inside
		deco.box("parking_floor", Vector3(r.get_center().x, G + 0.006, r.get_center().y), Vector3(r.size.x - 0.4, 0.012, r.size.y - 0.4))
	# Parking bays in the yard.
	for k in 8:
		deco.box("road_marking", Vector3(YARD.position.x + 4.0 + k * 8.0, G + 0.016, -58.0), Vector3(0.12, 0.006, 10.0))


## The park's gantry over the road (the sign), the guard booth, its barrier arm up; three lamp posts.
func _gate() -> void:
	for z in [-9.6, 9.6]:
		furn.box("shed_trim", Vector3(GANTRY_X, 3.4, z), Vector3(0.6, 6.8, 0.6))
	deco.box("shed_trim", Vector3(GANTRY_X, 6.2, 0.0), Vector3(0.6, 1.4, 19.8))
	furn.solid_box("white_paint", Vector3(-303.0, 1.25, 13.6), Vector3(2.6, 2.5, 2.4))
	street.part("guard_booth", Transform3D(Basis(Vector3.UP, PI), Vector3(-303.0, G, 13.6)), Color.WHITE, 0.4)
	street.part("boom", Transform3D(Basis(Vector3.UP, PI), Vector3(-301.2, G, 9.0)), Color.WHITE, 0.4)   # the arm, up
	furn.box("steel_brushed", Vector3(-302.0, 1.6, -9.4), Vector3(0.1, 3.2, 0.1))   # the street-name pole
	var poles := []
	for k in 7:
		var x := -316.0 - k * 24.0
		poles.append(Vector3(x, G, -8.9))
		street._light(Vector3(x, 5.6, -7.2), Color(1.0, 0.86, 0.62), 13.0, 1.6)
	street.side_line(poles, Vector3(0, 0, 1))
#endregion


#region The warehouses, the racks, the container yard
## A steel shed: walls of profiled sheet on a concrete plinth, a low gable roof with skylight strips, roll-up
## doors on the road side. The open one (A) has its first door up, a side door and an office; B is shut.
func _warehouse(r: Rect2, open: bool) -> void:
	var h := WH_H
	var z0 := r.position.y
	var z1 := r.end.y
	var x0 := r.position.x
	var x1 := r.end.x
	var wall := "shed_white" if open else "shed_blue"
	# The road-side wall, A's open door cut out.
	var front := [[x0, x1]] if !open else [[x0, WH_DOOR.x], [WH_DOOR.y, x1]]
	for seg in front:
		shell.box(wall, Vector3((seg[0] + seg[1]) * 0.5, h * 0.5, z0 + 0.1), Vector3(seg[1] - seg[0], h, 0.2))
	if open:
		shell.box(wall, Vector3((WH_DOOR.x + WH_DOOR.y) * 0.5, (WH_DOOR_H + h) * 0.5, z0 + 0.1), Vector3(WH_DOOR.y - WH_DOOR.x, h - WH_DOOR_H, 0.2))
		deco.box("corrugated_grey", Vector3((WH_DOOR.x + WH_DOOR.y) * 0.5, WH_DOOR_H + 0.35, z0 - 0.25), Vector3(WH_DOOR.y - WH_DOOR.x + 0.3, 0.6, 0.5))   # the rolled-up door
	shell.box(wall, Vector3((x0 + x1) * 0.5, h * 0.5, z1 - 0.1), Vector3(x1 - x0, h, 0.2))
	shell.box(wall, Vector3(x0 + 0.1, h * 0.5, (z0 + z1) * 0.5), Vector3(0.2, h, z1 - z0))
	if open:
		for seg in [[z0, WH_SIDE_DOOR.x], [WH_SIDE_DOOR.y, z1]]:
			shell.box(wall, Vector3(x1 - 0.1, h * 0.5, (seg[0] + seg[1]) * 0.5), Vector3(0.2, h, seg[1] - seg[0]))
		shell.box(wall, Vector3(x1 - 0.1, (2.4 + h) * 0.5, (WH_SIDE_DOOR.x + WH_SIDE_DOOR.y) * 0.5), Vector3(0.2, h - 2.4, WH_SIDE_DOOR.y - WH_SIDE_DOOR.x))
	else:
		shell.box(wall, Vector3(x1 - 0.1, h * 0.5, (z0 + z1) * 0.5), Vector3(0.2, h, z1 - z0))
	# Plinth and trim; the shut roll-up doors (deco on the wall).
	for sgn in [-1.0, 1.0]:
		deco.box("concrete", Vector3((x0 + x1) * 0.5, 0.5, (z0 - 0.02) if sgn < 0 else (z1 + 0.02)), Vector3(x1 - x0, 1.0, 0.02))
	deco.box("shed_trim", Vector3((x0 + x1) * 0.5, h - 0.2, z0 - 0.03), Vector3(x1 - x0, 0.4, 0.03))
	var doors := [x0 + 37.25] if open else [x0 + 10.0, x0 + 24.0, x0 + 38.0]   # A's first door is the open one
	for d in doors:
		street.part("shutter", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(1.5, WH_DOOR_H / 2.75, 1.0)), Vector3(d + 2.25, G, z0 - 0.06)), StreetKit.SHUTTER[int(absf(d)) % StreetKit.SHUTTER.size()], 0.5)
		for bx : float in [-0.1, 4.6]:   # bollards by the door
			furn.cylinder("yellow_paint", Vector3(d + bx, G, z0 - 0.7), 0.09, 0.09, 1.0, 10)
		deco.box("shed_trim", Vector3(d + 2.25, WH_DOOR_H + 0.1, z0 - 0.04), Vector3(4.9, 0.2, 0.04))
	# The roof: two shallow slopes along x, skylight strips set in, a ridge cap; ceiling beams inside.
	var run := (z1 - z0) * 0.5 + 0.6
	var ang := atan2(WH_RIDGE - h, run)
	var len := sqrt(run * run + (WH_RIDGE - h) * (WH_RIDGE - h))
	var zr := (z0 + z1) * 0.5
	for sgn in [-1.0, 1.0]:
		var cz : float = zr + sgn * run * 0.5
		var b := Basis(Vector3.RIGHT, ang if sgn > 0 else -ang)
		var c := Vector3((x0 + x1) * 0.5, (h + WH_RIDGE) * 0.5 + 0.05, cz)
		# Sheet roof in five panels, four skylight strips between them.
		var span := x1 - x0 + 1.0
		var panel := (span - 4.0 * 2.0) / 5.0
		for k in 5:
			var px := x0 - 0.5 + panel * 0.5 + k * (panel + 2.0)
			deco.box(wall if open else "shed_trim", Vector3(px, c.y, c.z), Vector3(panel, 0.12, len), b)
		for k in 4:
			var gx := x0 - 0.5 + panel + 1.0 + k * (panel + 2.0)
			glass.box("skylight", Vector3(gx, c.y, c.z), Vector3(2.0, 0.04, len), b)
	deco.box("shed_trim", Vector3((x0 + x1) * 0.5, WH_RIDGE + 0.12, zr), Vector3(x1 - x0 + 1.0, 0.25, 0.6))
	for x in [x0, x1]:   # the gables
		var nx := -1.0 if x == x0 else 1.0
		shell.face(wall, [Vector3(x, h, z0), Vector3(x, h, z1), Vector3(x, WH_RIDGE, zr)], Vector3(nx, 0, 0))
		deco.face(wall, [Vector3(x, h, z0), Vector3(x, h, z1), Vector3(x, WH_RIDGE, zr)], Vector3(-nx, 0, 0))   # one-sided: the inside too
	for x in range(int(x0) + 6, int(x1), 10):
		deco.box("black_metal", Vector3(x, h - 0.3, zr), Vector3(0.25, 0.5, z1 - z0 - 0.4))
	if open:
		# The office in the north-west corner: low walls, glass above, a door; the desk, a filing cabinet.
		# Each wall: a low wall, glass above it, a top rail; the door a full-height gap.
		var o := OFFICE
		for kit : MeshKit in [shell, deco]:
			kit.set_material("office_wall", StreetKit.wall_material("indoor_office", G + 2.6, 2.6, G))
		var walls := [[Vector3((o.position.x + OFFICE_DOOR.x) * 0.5, 0, o.position.y + 0.06), Vector3(OFFICE_DOOR.x - o.position.x, 0, 0.12)],
			[Vector3((OFFICE_DOOR.y + o.end.x) * 0.5, 0, o.position.y + 0.06), Vector3(o.end.x - OFFICE_DOOR.y, 0, 0.12)],
			[Vector3(o.end.x - 0.06, 0, o.get_center().y), Vector3(0.12, 0, o.size.y)]]
		for wv in walls:
			var c : Vector3 = wv[0]
			var sz : Vector3 = wv[1]
			shell.box("office_wall", c + Vector3(0, 0.5, 0), sz + Vector3(0, 1.0, 0))
			furn.box("glass_clear", c + Vector3(0, 1.7, 0), sz * Vector3(1, 0, 1) * 0.98 + Vector3(0, 1.4, 0) - (Vector3(0, 0, 0.08) if sz.z < 1.0 else Vector3(0.08, 0, 0)))
			shell.box("office_wall", c + Vector3(0, 2.5, 0), sz + Vector3(0, 0.2, 0))
		deco.box("white_paint", Vector3(o.get_center().x, 2.65, o.get_center().y), Vector3(o.size.x, 0.1, o.size.y))
		# Lined and painted, a tiled floor, a panel ceiling (WP-204: it was the warehouse's own streaked wall).
		deco.set_material("office_floor", StreetKit.room_tiles(Color(0.58, 0.60, 0.60), 0.45, Color(0.42, 0.43, 0.43), 0.6, 0.3))
		deco.box("office_wall", Vector3(o.get_center().x, G + 1.3, o.end.y - 0.004), Vector3(o.size.x, 2.6, 0.008))
		deco.box("office_wall", Vector3(o.position.x + 0.004, G + 1.3, o.get_center().y), Vector3(0.008, 2.6, o.size.y))
		deco.box("office_wall", Vector3(o.get_center().x, 2.595, o.get_center().y), Vector3(o.size.x - 0.2, 0.01, o.size.y - 0.2))
		deco.box("office_floor", Vector3(o.get_center().x, G + 0.014, o.get_center().y), Vector3(o.size.x - 0.12, 0.012, o.size.y - 0.12))
		street.part("office_lamp", Transform3D(Basis.IDENTITY, Vector3(o.get_center().x, 2.585, o.get_center().y)), Color.WHITE, -0.3)
		street.part("sofa_home", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(o.position.x + 0.5, G + 0.01, o.position.y + 2.2)), Color(0.20, 0.26, 0.30), -0.4)
		furn.solid_box("cloth_mid", Vector3(o.position.x + 0.5, 0.35, o.position.y + 2.2), Vector3(0.85, 0.7, 1.9))
		street.part("tea_table", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(o.position.x + 1.65, G + 0.01, o.position.y + 2.2)), Color.WHITE, -0.4)
		street.part("office_cooler", Transform3D(Basis(Vector3.UP, PI), Vector3(o.end.x - 1.5, G + 0.01, o.end.y - 0.25)), Color.WHITE, -0.3)
		street.part("whiteboard", Transform3D(Basis(Vector3.UP, PI), Vector3(o.position.x + 5.2, 1.6, o.end.y - 0.012)), Color.WHITE, -0.3)
		street.part("calendar", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(o.position.x + 0.012, 1.7, o.position.y + 4.4)), Color.WHITE, -0.3)
		street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI), Vector3(o.position.x + 2.6, 1.7, o.end.y - 0.012)), Color.WHITE, -0.3)
		furn.solid_box("wood_light", Vector3(o.position.x + 2.6, 0.38, o.end.y - 0.7), Vector3(1.6, 0.76, 0.8))
		street.part("desk", Transform3D(Basis(Vector3.UP, PI), Vector3(o.position.x + 2.6, G + 0.01, o.end.y - 0.7)), Color.WHITE, -0.4)
		furn.solid_box("steel_brushed", Vector3(o.end.x - 0.6, 0.65, o.end.y - 0.5), Vector3(0.6, 1.3, 0.6))
		street.part("file_cabinets", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.62, 0.95, 0.8)), Vector3(o.end.x - 0.62, G + 0.01, o.end.y - 0.45)), Color.WHITE, -0.4)
		_light(Vector3(o.get_center().x, 2.3, o.get_center().y), Color(0.92, 0.95, 1.0), 0.8, 7.0)   # the office's tube light (WP-079: the keys)
		# A workbench by the side door, an oil drum or two.
		furn.solid_box("wood_dark", Vector3(x1 - 0.7, 0.45, 40.6), Vector3(0.9, 0.9, 2.6))
		for s in [-0.68, 0.68]:
			street.part("workbench_home", Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis.from_scale(Vector3(0.95, 0.99, 1.2)), Vector3(x1 - 0.7, G + 0.01, 40.6 + s)), Color.WHITE, -0.6)
		for k in 2:
			_drum(Vector3(x1 - 0.8, G, 47.6 + k * 0.7), k)
		_forklift(Vector3(-370.0, G, 40.0), 0.0)
		_light(Vector3(-370.0, 6.0, 30.0), Color(0.85, 0.9, 1.0), 0.6, 22.0)   # daylight through the skylights, filled in
		_light(Vector3(-370.0, 6.0, 50.0), Color(0.85, 0.9, 1.0), 0.6, 22.0)
	else:
		# A box truck backed up to B's middle door.
		_truck(Vector3(-444.0, G, 15.0), PI * 0.5, "car_paint_white", false)   # forward -z: its back to the door


## Warehouse A's pallet racks: rows along x, blue uprights, orange beams, pallets of boxes; the bottom level is
## solid (it is a block of pallets to the agents and the player).
func _racks() -> void:
	for z in RACK_ROWS:
		for sv in RACK_SEGS:
			var s : Vector2 = sv
			var cx := (s.x + s.y) * 0.5
			var len := s.y - s.x
			furn.solid_box("cardboard", Vector3(cx, 0.7, z), Vector3(len, 1.4, 1.1))
			var n := int(len / 2.7)
			for k in n:
				var bx := s.x + (k + 0.5) * len / n
				street.part("rack_bay", Transform3D(Basis.from_scale(Vector3(len / n / 2.7, 1.0, 1.0)), Vector3(bx, G, z)), Color.WHITE, 0.4)
				street.part("pallet", Transform3D(Basis(Vector3.UP, PI * float(int(_rand(Vector3(bx, 0, z), 3) * 2.0))) * Basis.from_scale(Vector3(1.0, 1.18, 0.98)), Vector3(bx - 0.62, G + 0.01, z)), Color.WHITE, 0.4)
				street.part("pallet", Transform3D(Basis(Vector3.UP, PI * float(int(_rand(Vector3(bx, 1, z), 3) * 2.0))) * Basis.from_scale(Vector3(0.96, 1.18, 0.98)), Vector3(bx + 0.62, G + 0.01, z)), Color.WHITE, 0.4)
				for y : float in [1.6, 3.2, 4.8]:
					if z == BATTERY_SLOT.z and s == RACK_SEGS[1] and k == 0 and y == 4.8:
						continue   # the battery crate's bay (WP-079): the story puts its own crate here
					if _rand(Vector3(s.x + k, y, z), 2) < 0.7:
						street.part("pallet", Transform3D(Basis(Vector3.UP, 0.05 * (_rand(Vector3(bx, y, z), 4) - 0.5)), Vector3(bx + (0.6 if _rand(Vector3(bx, y, z), 5) < 0.5 else -0.5), y + 0.06, z)), Color.WHITE, 0.4)
			street.part("rack_bay", Transform3D(Basis.from_scale(Vector3(0.001, 1.0, 1.0)), Vector3(s.y, G, z)), Color.WHITE, 0.4)   # the last upright


## Behind the warehouses: shipping containers in rows, some stacked two high.
func _container_yard() -> void:
	var cols := ["container_red", "container_blue", "container_green", "container_grey", "corrugated_red"]
	for row in [[67.0, -470.0], [72.0, -468.0], [80.0, -466.0], [84.6, -470.0]]:
		var z : float = row[0]
		var x : float = row[1]
		var i := 0
		while x < -348.0:
			var long := _rand(Vector3(x, 0, z), 3) < 0.6
			var l := 12.2 if long else 6.1
			if _rand(Vector3(x, 1, z), 4) < 0.8:
				var c : String = cols[(i + int(z)) % cols.size()]
				_container(Vector3(x + l * 0.5, G, z), l, c)
				if _rand(Vector3(x, 2, z), 5) < 0.4:
					_container(Vector3(x + l * 0.5, G + 2.6, z), l, cols[(i + 2) % cols.size()])
			x += l + 1.6
			i += 1


const CONTAINER_PAINT := {"container_red": Color(0.50, 0.13, 0.09), "container_blue": Color(0.10, 0.23, 0.42), "container_green": Color(0.14, 0.33, 0.24), "container_grey": Color(0.48, 0.50, 0.50), "corrugated_red": Color(0.62, 0.30, 0.10)}


func _container(c: Vector3, l: float, col: String) -> void:
	furn.solid_box("container_red", c + Vector3(0, 1.3, 0), Vector3(l, 2.6, 2.44))
	street.part("container_40" if l > 9.0 else "container_20", Transform3D(Basis(Vector3.UP, PI if _rand(c, 7) < 0.4 else 0.0), c), CONTAINER_PAINT[col], 0.3 + 0.5 * _rand(c, 8))
	stacked += 1


func _drum(p: Vector3, k: int) -> void:
	furn.solid_box("steel_brushed", p + Vector3(0, 0.45, 0), Vector3(0.55, 0.9, 0.55))
	street.part("drum", Transform3D(Basis(Vector3.UP, k * 1.1), p), [Color(0.12, 0.27, 0.46), Color(0.46, 0.12, 0.08), Color(0.16, 0.34, 0.24)][k % 3], 0.6)
#endregion


#region The garage, the workshops and the scrap yard
func _garage() -> void:
	var g := GARAGE
	var h := GARAGE_H
	var walls := [[g.position.x, BAYS[0].x], [BAYS[0].y, BAYS[1].x], [BAYS[1].y, BAYS[2].x], [BAYS[2].y, g.end.x]]
	for seg in walls:
		shell.box("white_paint", Vector3((seg[0] + seg[1]) * 0.5, h * 0.5, g.position.y + 0.1), Vector3(seg[1] - seg[0], h, 0.2))
	shell.box("white_paint", Vector3(g.get_center().x, (BAY_H + h) * 0.5, g.position.y + 0.1), Vector3(g.size.x, h - BAY_H, 0.2))
	shell.box("white_paint", Vector3(g.get_center().x, h * 0.5, g.end.y - 0.1), Vector3(g.size.x, h, 0.2))
	for x in [g.position.x + 0.1, g.end.x - 0.1]:
		shell.box("white_paint", Vector3(x, h * 0.5, g.get_center().y), Vector3(0.2, h, g.size.y))
	shell.box("corrugated_grey", Vector3(g.get_center().x, h + 0.1, g.get_center().y), Vector3(g.size.x + 0.6, 0.2, g.size.y + 0.6))
	deco.box("car_paint_red", Vector3(g.get_center().x, BAY_H + 0.08, g.position.y - 0.02), Vector3(g.size.x, 0.16, 0.03))
	for b in BAYS:
		deco.box("corrugated_grey", Vector3((b.x + b.y) * 0.5, BAY_H - 0.35, g.position.y + 0.35), Vector3(b.y - b.x, 0.55, 0.45))
	# Bay 1: a car up on a two-post lift.
	var c1 := Vector3((BAYS[0].x + BAYS[0].y) * 0.5, G, 25.0)
	for dx in [-1.6, 1.6]:
		furn.solid_box("car_paint_red", c1 + Vector3(dx, 1.4, 0), Vector3(0.3, 2.8, 0.3))
	street.part("car_lift", Transform3D(Basis.IDENTITY, c1), Color.WHITE, 0.4)
	VehicleModels.leave(self, furn, Transform3D(Basis.IDENTITY, c1 + Vector3(0, 1.55, 0)), "car_paint_silver")
	# Bay 2: an engine on a stand, a hoist over it, parts on a trolley (WP-079's engine parts).
	var c2 := Vector3((BAYS[1].x + BAYS[1].y) * 0.5, G, 26.0)
	furn.solid_box("engine", c2 + Vector3(0, 0.75, 0), Vector3(0.8, 1.5, 1.0))
	street.part("engine", Transform3D(Basis(Vector3.UP, PI * 0.5), c2), Color.WHITE, 0.4)
	deco.box("forklift_yellow", c2 + Vector3(0, 3.8, 0), Vector3(0.15, 0.15, 3.0))
	deco.box("black_metal", c2 + Vector3(0, 2.8, 0), Vector3(0.02, 2.0, 0.02))
	furn.solid_box("car_paint_red", c2 + Vector3(1.8, 0.45, -1.0), Vector3(0.6, 0.9, 1.0))
	street.part("tool_chest", Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis.from_scale(Vector3(1.25, 1, 1.1)), c2 + Vector3(1.8, 0, -1.0)), Color.WHITE, -0.4)
	# Bay 3: oil drums, tyres.
	var c3 := Vector3((BAYS[2].x + BAYS[2].y) * 0.5, G, 28.0)
	for k in 3:
		_drum(c3 + Vector3(-1.2 + k * 0.8, 0, 3.0), k)
	for k in 3:
		street.part("tyres", Transform3D(Basis(Vector3.UP, k * 2.1), c3 + Vector3(1.6, 0, -2.2 + k * 0.8)), Color.WHITE, 0.4)
	_light(Vector3(-321.0, 4.2, 25.0), Color(1.0, 0.92, 0.8), 0.9, 14.0)   # the bays' work lights (WP-079: the parts)
	# Inside: painted walls over a green dado, the floor sealed; tubes under the roof, a compressor, the notices (WP-204).
	deco.set_material("garage_wall", StreetKit.wall_material("indoor_school", G + h, h, G))
	var gaps := []
	for b in BAYS:
		gaps.append(["n", b.x, b.y, G, BAY_H])
	StreetKit.line_room(deco, "garage_wall", g.grow(-0.2), G, h, gaps)
	for b in BAYS:
		street.part("office_lamp", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(1.5, 1, 1)), Vector3((b.x + b.y) * 0.5, h - 0.01, g.get_center().y)), Color.WHITE, -0.3)
	street.part("compressor", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(g.position.x + 0.62, G, 22.2)), Color.WHITE, 0.4)
	furn.solid_box("steel_brushed", Vector3(g.position.x + 0.62, 0.45, 22.2), Vector3(0.5, 0.9, 1.3))
	street.part("noticeboard", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(g.end.x - 0.215, 1.6, 27.6)), Color.WHITE, -0.4)
	street.part("calendar", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(g.end.x - 0.215, 1.7, 26.2)), Color.WHITE, -0.4)
	street.part("switch_wall", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(g.position.x + 0.215, G, 20.4)), Color.WHITE, -0.3)
	street.part("fan_floor", Transform3D(Basis(Vector3.UP, -2.2), Vector3(g.end.x - 1.0, G, 22.4)), Color.WHITE, 0.3)
	# Along the back: tool cabinets, parts shelves; the desk in the corner.
	for k in 6:
		if k in [0, 3, 5]:
			street.part("shelf_tools", Transform3D(Basis(Vector3.UP, PI), Vector3(g.position.x + 1.5 + k * 3.0, G, g.end.y - 0.45)), Color.WHITE, -0.5)
	furn.solid_box("wood_dark", Vector3(g.end.x - 0.8, 0.38, 30.0), Vector3(1.0, 0.76, 2.0))
	street.part("desk", Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis.from_scale(Vector3(1.2, 1, 1)), Vector3(g.end.x - 0.8, G + 0.01, 30.0)), Color.WHITE, -0.6)
	# Round the walls what a workshop gathers; the bays, the car on its lift, the engine and what one searches stay free.
	var keep := [Vector3(c1.x, c1.z, 3.2), Vector3(c2.x, c2.z, 3.0), Vector3(g.end.x - 0.8, 30.0, 2.0)]
	for c : Array in CONTAINERS:
		var p : Vector3 = c[2]
		if g.has_point(Vector2(p.x, p.z)):
			var q : Vector3 = p + (c[3] as Vector3) * 0.8
			keep.append_array([Vector3(p.x, p.z, 0.65), Vector3(q.x, q.z, 0.6)])
	RoomKit.new(street, furn, deco).fill_room(g.grow(-0.22), G, "garage", keep, "", "n", 0.9)
	# Tyres stacked out front.
	for k in 3:
		street.part("tyres", Transform3D(Basis(Vector3.UP, k * 1.7), Vector3(g.end.x + 1.5, G, g.position.y + 2.0 + k * 0.9)), Color.WHITE, 0.5)


## Behind the garage the workshops, the two old houses and the walled yard (OldHouses); its scrap, along the back of it.
func _back_lots() -> void:
	for k in OldHouses.HEAPS.size():
		var p : Vector3 = OldHouses.HEAPS[k]
		furn.solid_box("scrap", p + Vector3(0, 1.0, 0), Vector3(3.2, 2.0, 2.7), Basis(Vector3.UP, k * 0.7))
		street.part("scrap_heap", Transform3D(Basis(Vector3.UP, k * 0.7) * Basis.from_scale(Vector3.ONE * (0.9 + 0.08 * (k % 3))), p), StreetKit.CLOTH[k % StreetKit.CLOTH.size()], 0.8)
#endregion


#region The depot, the truck yard, the factory
func _depot() -> void:
	# The bund wall round the tanks, its gap on the north side.
	var b := BUND
	for seg in [[b.position.x, BUND_GAP.x], [BUND_GAP.y, b.end.x]]:
		shell.box("concrete", Vector3((seg[0] + seg[1]) * 0.5, 0.6, b.end.y - 0.2), Vector3(seg[1] - seg[0], 1.2, 0.4))
	shell.box("concrete", Vector3(b.get_center().x, 0.6, b.position.y + 0.2), Vector3(b.size.x, 1.2, 0.4))
	for x in [b.position.x + 0.2, b.end.x - 0.2]:
		shell.box("concrete", Vector3(x, 0.6, b.get_center().y), Vector3(0.4, 1.2, b.size.y))
	deco.box("concrete_dark", Vector3(b.get_center().x, G + 0.006, b.get_center().y), Vector3(b.size.x - 0.8, 0.012, b.size.y - 0.8))
	for tv in TANKS:
		var t : Vector3 = tv
		shell.cylinder("tank_white", t, TANK_R, TANK_R, 10.0, 24)
		deco.cylinder("steel_brushed", t + Vector3(0, 10.0, 0), TANK_R, 0.8, 1.2, 24)
		for y in [3.0, 6.5]:
			deco.cylinder("car_paint_red", t + Vector3(0, y, 0), TANK_R + 0.02, TANK_R + 0.02, 0.4, 24, false)
		for k in 20:   # the ladder up the north side
			deco.box("black_metal", t + Vector3(-0.3, 0.3 + k * 0.5, TANK_R + 0.25), Vector3(0.6, 0.04, 0.04))
		for dx in [-0.3, 0.3]:
			deco.box("black_metal", t + Vector3(dx - 0.3, 5.0, TANK_R + 0.25), Vector3(0.05, 10.0, 0.05))
		deco.tube("steel_brushed", t + Vector3(TANK_R * 0.7, 0.6, TANK_R * 0.7), Vector3(t.x + TANK_R * 0.7, 0.6, CANOPY.position.y), 0.15, 8)
	# The pump canopy and two pumps; the pump house with its door.
	var c := CANOPY
	for x in [c.position.x + 0.5, c.end.x - 0.5]:
		for z in [c.position.y + 0.5, c.end.y - 0.5]:
			furn.box("white_paint", Vector3(x, 2.5, z), Vector3(0.35, 5.0, 0.35))
	deco.box("white_paint", Vector3(c.get_center().x, 5.2, c.get_center().y), Vector3(c.size.x + 0.6, 0.4, c.size.y + 0.6))
	deco.box("car_paint_red", Vector3(c.get_center().x, 4.6, c.end.y + 0.31), Vector3(c.size.x + 0.6, 0.8, 0.02))
	for x in [-458.0, -452.0]:
		furn.solid_box("white_paint", Vector3(x, 0.9, -20.0), Vector3(0.9, 1.8, 0.6))
		street.part("fuel_pump", Transform3D(Basis.IDENTITY, Vector3(x, 0.2, -20.0)), Color.WHITE, 0.4)
		furn.box("concrete", Vector3(x, 0.1, -20.0), Vector3(1.6, 0.2, 2.6))
	var ph := PUMP_HOUSE
	shell.box("white_paint", Vector3(ph.get_center().x, 1.6, ph.position.y + 0.1), Vector3(ph.size.x, 3.2, 0.2))
	for x in [ph.position.x + 0.1, ph.end.x - 0.1]:
		shell.box("white_paint", Vector3(x, 1.6, ph.get_center().y), Vector3(0.2, 3.2, ph.size.y))
	for seg in [[ph.position.x, PUMP_DOOR.x], [PUMP_DOOR.y, ph.end.x]]:
		shell.box("white_paint", Vector3((seg[0] + seg[1]) * 0.5, 1.6, ph.end.y - 0.1), Vector3(seg[1] - seg[0], 3.2, 0.2))
	shell.box("white_paint", Vector3((PUMP_DOOR.x + PUMP_DOOR.y) * 0.5, 2.8, ph.end.y - 0.1), Vector3(PUMP_DOOR.y - PUMP_DOOR.x, 0.8, 0.2))
	shell.box("concrete", Vector3(ph.get_center().x, 3.3, ph.get_center().y), Vector3(ph.size.x + 0.4, 0.2, ph.size.y + 0.4))
	furn.solid_box("steel_brushed", Vector3(ph.position.x + 1.0, 0.9, ph.get_center().y), Vector3(1.2, 1.8, 2.0))   # the pump motor
	street.part("pump_motor", Transform3D(Basis.IDENTITY, Vector3(ph.position.x + 1.0, G + 0.01, ph.get_center().y)), Color.WHITE, -0.6)
	# Inside: painted over a red-brown dado, a tube light, the pump's switchboard, buckets of sand by the door (WP-204).
	deco.set_material("pump_wall", StreetKit.wall_material("indoor_school", G + 3.2, 3.2, G))
	StreetKit.line_room(deco, "pump_wall", ph.grow(-0.2), G, 3.2, [["s", PUMP_DOOR.x, PUMP_DOOR.y, G, 2.4]])
	street.part("office_lamp", Transform3D(Basis.IDENTITY, Vector3(ph.get_center().x, 3.19, ph.get_center().y)), Color.WHITE, -0.4)
	street.part("mrt_control", Transform3D(Basis.IDENTITY, Vector3(ph.position.x + 4.0, 1.25, ph.position.y + 0.35)), Color.WHITE, -0.4)
	street.part("breaker_box", Transform3D(Basis.IDENTITY, Vector3(ph.position.x + 5.2, 1.25, ph.position.y + 0.27)), Color.WHITE, -0.4)
	street.part("shelf_tools", Transform3D(Basis.IDENTITY, Vector3(ph.end.x - 1.4, G + 0.01, ph.position.y + 0.45)), Color.WHITE, -0.5)
	furn.solid_box("steel_brushed", Vector3(ph.end.x - 1.4, 0.95, ph.position.y + 0.45), Vector3(1.6, 1.9, 0.5))
	street.part("calendar", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(ph.end.x - 0.215, 1.7, ph.end.y - 1.3)), Color.WHITE, -0.4)
	deco.tube("steel_brushed", Vector3(ph.position.x + 1.0, 1.6, ph.get_center().y), Vector3(ph.position.x - 4.0, 1.6, ph.get_center().y), 0.1, 8)


func _yard() -> void:
	# Box trucks nose to the fence, a tractor and trailer along the back, a fuel bowser.
	for k in 3:
		_truck(Vector3(-396.0 + k * 8.0, G, -56.0), -PI * 0.5, ["car_paint_white", "car_paint_blue", "car_paint_white"][k], false)
	_truck(Vector3(-360.0, G, -66.0), 0.0, "car_paint_red", true)
	_truck(Vector3(-385.0, G, -66.0), 0.0, "car_paint_blue", true)
	for k in 3:   # a second row, nose to the road
		_truck(Vector3(-396.0 + k * 8.0, G, -30.0), -PI * 0.5, ["car_paint_blue", "car_paint_white", "car_paint_red"][k], false)
	for k in 4:   # pallets of boxes along the fence, oil drums
		var pp := Vector3(-398.0 + k * 3.0, G, -15.5)
		furn.solid_box("cardboard", pp + Vector3(0, 0.55 * (1 + k % 2), 0), Vector3(1.2, 1.1 * (1 + k % 2), 1.0))
		for up in 1 + k % 2:
			street.part("pallet", Transform3D(Basis(Vector3.UP, 0.1 * (k - 1.5)), pp + Vector3(0, up * 1.06, 0)), Color.WHITE, 0.5)
	for k in 5:
		_drum(Vector3(-345.0 + (k % 3) * 0.7, G, -56.0 + (k / 3) * 0.7), k)
	# Containers: a stack, and one 20-foot box on its own with its doors open (a bag inside).
	_container(Vector3(-356.0, G, -44.0), 12.2, "container_blue")
	_container(Vector3(-356.0, G + 2.6, -44.0), 12.2, "container_grey")
	var o := Vector3(-350.5, G, -30.0)   # open end east (+x): floor, roof, sides, the closed end
	street.part("container_open", Transform3D(Basis.IDENTITY, o), CONTAINER_PAINT["container_red"], 0.7)      # what one sees; under it, what one walks on and into:
	for v : Array in [[Vector3(0, 0.075, 0), Vector3(6.0, 0.15, 2.4)], [Vector3(0, 2.55, 0), Vector3(6.0, 0.08, 2.4)], [Vector3(0, 1.3, -1.15), Vector3(6.0, 2.5, 0.08)], [Vector3(0, 1.3, 1.15), Vector3(6.0, 2.5, 0.08)], [Vector3(-2.96, 1.3, 0), Vector3(0.08, 2.5, 2.3)]]:
		furn.solid_box("container_red", o + v[0], v[1])
	# The gatehouse inside the yard's gate.
	furn.solid_box("white_paint", Vector3(-362.0, 1.25, -14.0), Vector3(2.4, 2.5, 2.4))
	street.part("guard_booth", Transform3D(Basis.IDENTITY, Vector3(-362.0, G, -14.0)), Color.WHITE, 0.5)
	# WP-229: what a yard at work leaves about, off the lorries and the way the story's truck drives out.
	var keep := [Vector3(-360.0, -66.0, 7.5), Vector3(-385.0, -66.0, 7.5), Vector3(-356.0, -44.0, 7.0), Vector3(-350.5, -30.0, 4.0), Vector3(-346.0, -30.0, 2.5),
		Vector3(-362.0, -15.0, 3.2), Vector3(-393.5, -15.5, 6.0), Vector3(-345.0, -56.0, 2.0)]
	for k in 3:
		keep.append_array([Vector3(-396.0 + k * 8.0, -56.0, 4.6), Vector3(-396.0 + k * 8.0, -30.0, 4.6)])
	for k in 9:
		keep.append(Vector3(-375.5, -52.0 + k * 5.2, 4.6))
	street.scatter(Rect2(YARD.position.x + 1.5, YARD.position.y + 2.0, YARD.size.x - 4.0, YARD.size.y - 5.0), G + 0.01, "quay", 12, keep, 1.6, 0.5)


func _factory() -> void:
	var f := FACTORY
	shell.box("shed_blue", Vector3(f.get_center().x, 5.0, f.get_center().y), Vector3(f.size.x, 10.0, f.size.y))
	for k in 6:   # the sawtooth roof
		deco.box("corrugated_grey", Vector3(f.get_center().x, 10.8, f.position.y + 4.3 + k * 8.6), Vector3(f.size.x - 0.04, 0.15, 5.0), Basis(Vector3.RIGHT, 0.55))
		glass.box("skylight", Vector3(f.get_center().x, 10.8, f.position.y + 7.6 + k * 8.6), Vector3(f.size.x, 1.6, 0.04))
	var at := StreetKit.along_x(f.position.x, f.end.x, f.end.y, 1.0)
	var mid := f.size.x * 0.5
	street.part("shutter", StreetKit.at_wall(at, mid - 6.0, G, 0.02) * Transform3D(Basis.from_scale(Vector3(2.0, 5.0 / 2.75, 1.0)), Vector3.ZERO), StreetKit.SHUTTER[1], 0.6)
	street.part("gate_steel", StreetKit.at_wall(at, mid + 8.0, G, 0.02) * Transform3D(Basis.from_scale(Vector3(0.72, 0.95, 1.0)), Vector3.ZERO), Color.WHITE, 0.5)
	for k in int(f.size.x / 4.2):   # the offices over the works
		street._pane("win_strip" if k % 3 else "win_strip_b", StreetKit.at_wall(at, 2.4 + k * 4.2, 5.4, 0.08) * Transform3D(Basis.from_scale(Vector3(1.4, 0.75, 1.0)), Vector3.ZERO), 0.5)
		if k % 2 == 0:
			street.part("ac_split", StreetKit.at_wall(at, 2.4 + k * 4.2, 4.6, 0.02), Color.WHITE, 0.6)


## Chain-link on posts along the south lots' road side (gates left open) and between them.
func _fences() -> void:
	var segs := []
	var a := WEST_X + 0.2
	for g in GATES:
		segs.append(Vector2(a, (g as Vector2).x))
		a = (g as Vector2).y
	segs.append(Vector2(a, AREA.end.x))
	for sv in segs:
		_fence(Vector3(sv.x, G, FENCE_Z), Vector3(sv.y, G, FENCE_Z))
	for lx in LOT_FENCES:
		_fence(Vector3(lx, G, FENCE_Z), Vector3(lx, G, AREA.position.y + 0.4))


func _fence(a: Vector3, b: Vector3) -> void:
	var d := b - a
	var len := d.length()
	var basis := Basis(Vector3.UP, atan2(-d.z, d.x))
	var c := (a + b) * 0.5
	furn.box("chain", c + Vector3(0, 1.1, 0), Vector3(len, 2.2, 0.04), basis)
	deco.box("steel_brushed", c + Vector3(0, 2.2, 0), Vector3(len, 0.05, 0.06), basis)   # 1 cm proud of the mesh each side (WP-093)
	for k in int(len / 3.0) + 1:
		deco.box("steel_brushed", a + d * (k * 3.0 / len) + Vector3(0, 1.15, 0), Vector3(0.06, 2.3, 0.06))


## The flood wall at the Tucheng end, the north and south walls; a jam of trucks and cars before the flood wall.
func _edges() -> void:
	shell.box("concrete", Vector3(WEST_X - 0.2, 2.5, AREA.get_center().y), Vector3(0.4, 5.0, AREA.size.y))
	for z in [AREA.position.y + 0.2, AREA.end.y - 0.2]:
		shell.box("concrete", Vector3(AREA.get_center().x, 1.5, z), Vector3(AREA.size.x, 3.0, 0.4))
	_truck(Vector3(-468.0, G, -3.0), 0.35, "car_paint_blue", false)
	VehicleModels.leave(self, furn, Transform3D(Basis(Vector3.UP, -0.6 + PI * 0.5), Vector3(-462.0, G, 4.0)), "car_paint_silver")
	for k in 8:   # what grows along the walls
		street.part("vine", Transform3D(Basis.from_scale(Vector3(1.6, 1.0, 1.0)), Vector3(-470.0 + k * 21.0, 3.0, AREA.position.y + 0.42)), Color.WHITE, 0.5)
		street.part("tree_roof", Transform3D(Basis(Vector3.UP, k), Vector3(-465.0 + k * 20.0, G, AREA.position.y + 1.2)), Color.WHITE, 0.5)
	for k in 4:
		furn.box("concrete", Vector3(-472.5, 0.4, -6.0 + k * 3.6), Vector3(0.5, 0.8, 2.8))
#endregion


#region Vehicles
## A truck, forward along its local +x: the cab, a box body (or, as a tractor, a 12 m trailer), wheels.
func _truck(p: Vector3, rot: float, col: String, tractor: bool) -> void:
	var r := Basis(Vector3.UP, rot)
	var paint : Color = {"car_paint_white": Color(0.78, 0.79, 0.78), "car_paint_blue": Color(0.05, 0.17, 0.42), "car_paint_red": Color(0.46, 0.07, 0.06)}[col]
	VehicleModels.leave(self, furn, Transform3D(r * Basis(Vector3.UP, PI * 0.5), p + r * Vector3(0.1, 0, 0)), "semi" if tractor else "lorry", "", paint)
	trucks += 1


## A forklift facing local +x: body, counterweight, overhead guard, mast and forks.
func _forklift(p: Vector3, rot: float) -> void:
	var r := Basis(Vector3.UP, rot)
	furn.solid_box("forklift_yellow", p + r * Vector3(-0.1, 1.0, 0), Vector3(2.2, 2.0, 1.1), r)
	for dz in [-0.26, 0.26]:
		furn.solid_box("black_metal", p + r * Vector3(1.66, 0.12, dz), Vector3(1.1, 0.06, 0.12), r)
	street.part("forklift", Transform3D(r, p), Color.WHITE, 0.45)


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
		push_error("ZhongheIndustrial: cannot read %s" % SIGNAGE)
		return
	for s in data["signs"]:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var n := XinyiSouthDressing._normal(s.faces)
		var w : float = s.width
		if String(s.kind) == "shop":   # painted boards (WP-208)
			street.hang("industrial:" + String(s.id), pos + (n * 0.3 if s.id == "zh_park_gate" else Vector3.ZERO), n, w)
			boards += 1
			continue
		var col := Color(s.color[0], s.color[1], s.color[2])
		var key := "sign_" + String(s.id)
		var ink := Color(1, 0.95, 0.75) if col.get_luminance() < 0.55 else Color(0.1, 0.1, 0.12)
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.6
		m.emission_enabled = true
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
