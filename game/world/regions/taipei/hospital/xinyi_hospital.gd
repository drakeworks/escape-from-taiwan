class_name XinyiHospital
extends Node3D
## WP-074 stage 1: Xinyi General Hospital (信義綜合醫院), where PB-7's trial ran and the outbreak began.
## South of Xinyi South, in the big block between Shifu and Songzhi roads (as Taipei Medical University
## Hospital lies south of Xinyi Road; the prologue's porter ran from here to the FamiWay).
## - Outside: a forecourt with the main entrance and the ER's ambulance bay under canopies, two ambulances,
##   a triage tent, police cars and tape; the name on the roof.
## - 1F: the lobby (reception, benches), the ER (beds, nurses' station: the pharmacy key), a security office;
##   across the corridor radiology (its X-ray room locked from inside: where Jun hides, WP-076), the
##   pharmacy (locked; doses among the medicines) and a utility room.
## - The stair core runs from 1F to 9F. Floors 2-7 and 9 are sealed: their fire doors are jammed.
## - 8F: the clinical trial ward: three patient rooms, the nurses' station, the trial lab (PB-7S doses), a
##   treatment room, the staff room and the records room, where the care-home report lies (evidence 2,
##   flag a2_evidence_2; its lines are WP-076's).
## Built at runtime (MeshKit, the Taipei 101 materials) under its own navigation region, every floor baked;
## its infected zones join Xinyi South's population.
## Stage 2 (D-115): the dangers inside and Jun's hooks.
## - Dark: inside, the sky's light dims (T101Lighting.indoor_dim), most on the trial ward, where the blinds
##   are down and the emergency lights flicker.
## - The trial patients (variant patient): they see as well in the dark, hear more, and PB-7 regrows them
##   when left alone (regen). The trial ward's zones are theirs.
## - Two ambushes: a shut door (the 8F treatment room, the 1F utility room) bursts open as the player
##   passes and its infected rush out; each fires once (flag). The doors stand outside the navigation
##   region, so the mesh runs on through the doorway.
## - Jun (WP-076 decides which, by how fast the player comes): place_jun(true) puts him alive behind the
##   X-ray room's door (open_xray() lets him out); place_jun(false) opens the room: empty, his staff badge
##   (jun_badge) on the floor.

const G := T101SiteLayout.SIDEWALK_HEIGHT
const SITE := Rect2(-185.0, 196.0, 80.0, 90.0)       # the hospital's ground (the site leaves its surface out)
const B := Rect2(-170.0, 214.0, 54.0, 30.0)          # the building (outer faces)
const FT := 0.3                                      # facade thickness
const XI0 := -169.7                                  # inner faces
const XI1 := -116.3
const ZI0 := 214.3
const ZI1 := 243.7
const SH := 3.6
const STOREYS := 9
const SLAB := 0.25
const GF1 := G + 0.1                                 # 1F floor (a 10 cm slab on the forecourt)
const ROOF := GF1 + STOREYS * SH                     # roof slab top
const CORR := Vector2(227.5, 230.5)                  # corridor (z), every open floor
const CX0 := -124.2                                  # stair core (inner faces): two 2 m flights and a spine
const CX1 := -119.8
const LZ := 233.0                                    # landing (corridor side) to the flights
const FZ := 239.0                                    # flights' far end / mid landing
const CZ1 := 241.5                                   # core back wall
const CORE_DOOR := Vector2(-123.0, -121.0)           # landing door in the corridor's south wall (x)
const SHAFT := Rect2(-119.6, 230.7, 3.3, 13.0)       # the dead lifts (solid)
const ENTRANCES := [Vector2(-160.0, -154.0), Vector2(-142.0, -137.0)]   # the main one, the emergency one (x, north wall)
const YARD := Rect2(-184.0, 247.0, 78.0, 32.0)       # the staff's yard behind (x, z)
const OPEN_FLOORS := [0, 7]                          # 1F and 8F (storey index)
const TRIAL := 7
const DRIED := Color(0.17, 0.035, 0.025)             # what dried on the floors
const TILES := "clinic"                               # the white tiles outside (StreetKit.WALLS)
const SIGNAGE := "res://game/world/regions/taipei/hospital/hospital_signage.json"
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const REPORT_TEXT := "A report from a care home in Wanhua, on Penglai paper. \"Resident in PB-7 early access attacked a night nurse; restrained by four staff; aggression, fever, wound closing within hours.\" Stamped in red: DO NOT FILE. Dated five months ago."
const JAMMED_TEXT := "The fire door is jammed. Something heavy is piled against the other side."
const INDOOR_DIM := 0.45                             # how far the sky's light dims inside (T101Lighting)
const TRIAL_DIM := 0.75                              # on the trial ward
## Ambushes: [id, door x0 (hinge), door x1, storey, trigger (x0, x1 along the corridor), spawn rect, count, variant].
## The doors are in the corridor's south wall; the rooms are behind them.
const AMBUSHES := [
	[&"hospital_ambush_treatment", -149.8, -148.0, TRIAL, Vector2(-157.0, -141.0), Rect2(-152.5, 233.0, 8.0, 9.0), 3, "patient"],
	[&"hospital_ambush_utility", -134.2, -132.4, 0, Vector2(-140.0, -126.0), Rect2(-138.5, 232.0, 7.0, 9.0), 2, ""],
]
const JUN_SPOT := Vector3(-167.6, GF1, 242.2)          # the X-ray room's far corner

## Loot: [id, prefab, position, facing, loot table, label, guaranteed items].
static func _containers() -> Array:
	var l8 := level(TRIAL)
	return [
		["hospital/lobby_desk", "drawer_unit", Vector3(-152.4, GF1, 224.3), Vector3(1, 0, 0), "office_desk", "Reception drawers", []],
		["hospital/er_station", "drawer_unit", Vector3(-139.6, GF1, 225.3), Vector3(-1, 0, 0), "medicine_cabinet", "ER nurses' station", [&"key_hospital_pharmacy"]],
		["hospital/er_cabinet", "cabinet", Vector3(-146.0, GF1, 220.0), Vector3(1, 0, 0), "medicine_cabinet", "ER supply cabinet", []],
		["hospital/security_locker", "locker", Vector3(-117.0, GF1, 216.0), Vector3(-1, 0, 0), "police_locker", "Security locker", []],
		["hospital/radiology_desk", "drawer_unit", Vector3(-157.8, GF1, 233.2), Vector3(0, 0, -1), "office_desk", "Radiology desk", []],
		["hospital/pharmacy_shelf_0", "shelf", Vector3(-153.2, GF1, 236.0), Vector3(1, 0, 0), "pharmacy_shelf", "Pharmacy shelf", []],
		["hospital/pharmacy_shelf_1", "shelf", Vector3(-140.0, GF1, 236.0), Vector3(-1, 0, 0), "pharmacy_shelf", "Pharmacy shelf", []],
		["hospital/pharmacy_shelf_2", "shelf", Vector3(-146.0, GF1, 243.1), Vector3(0, 0, -1), "pharmacy_shelf", "Pharmacy shelf", []],
		["hospital/pharmacy_fridge", "fridge", Vector3(-142.5, GF1, 243.1), Vector3(0, 0, -1), "medicine_cabinet", "Pharmacy fridge", [&"suppressant"]],
		["hospital/utility_shelf", "shelf", Vector3(-125.2, GF1, 238.0), Vector3(-1, 0, 0), "store_back_room", "Utility shelf", []],
		["hospital/8f_bedside_0", "drawer_unit", Vector3(-165.4, l8, 215.0), Vector3(0, 0, 1), "apartment_bedroom", "Bedside cabinet", []],
		["hospital/8f_bedside_1", "drawer_unit", Vector3(-153.1, l8, 215.0), Vector3(0, 0, 1), "apartment_bedroom", "Bedside cabinet", []],
		["hospital/8f_bedside_2", "drawer_unit", Vector3(-142.3, l8, 215.0), Vector3(0, 0, 1), "apartment_bedroom", "Bedside cabinet", []],
		["hospital/8f_station", "drawer_unit", Vector3(-124.0, l8, 221.0), Vector3(-1, 0, 0), "medicine_cabinet", "Nurses' station drawers", []],
		["hospital/8f_trial_fridge", "fridge", Vector3(-168.9, l8, 233.5), Vector3(1, 0, 0), "medicine_cabinet", "Trial lab fridge", [&"suppressant", &"suppressant"]],
		["hospital/8f_treatment", "cabinet", Vector3(-148.0, l8, 243.1), Vector3(0, 0, -1), "medicine_cabinet", "Treatment cabinet", []],
		["hospital/8f_staff_locker", "locker", Vector3(-137.0, l8, 243.1), Vector3(0, 0, -1), "office_desk", "Staff locker", []],
		["hospital/8f_records_0", "cabinet", Vector3(-135.3, l8, 236.0), Vector3(1, 0, 0), "office_desk", "Filing cabinet", []],
		["hospital/8f_records_1", "cabinet", Vector3(-135.3, l8, 239.0), Vector3(1, 0, 0), "t101_office", "Filing cabinet", []],
		["hospital/ambulance_0", "vehicle_boot", Vector3(-139.5, G, 203.4), Vector3(0, 0, -1), "medicine_cabinet", "Ambulance kit", []],
		["hospital/ambulance_1", "vehicle_boot", Vector3(-128.7, G, 198.87), Vector3(-0.247, 0, -0.969), "medicine_cabinet", "Ambulance kit", []],
	]

## Infected zones: [id, rect, storey (-1 = the forecourt), count, respawn, variant].
const SPAWN_ZONES := [
	[&"hospital_forecourt", Rect2(-182.0, 198.0, 58.0, 12.0), -1, 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"hospital_lobby", Rect2(-168.0, 216.0, 18.0, 9.0), 0, 2, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"hospital_er", Rect2(-144.0, 218.0, 12.0, 7.0), 0, 2, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"hospital_corridor_1f", Rect2(-160.0, 228.2, 30.0, 1.6), 0, 1, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"hospital_8f_rooms", Rect2(-168.0, 218.0, 32.0, 7.0), TRIAL, 3, InfectedSpawnZone.Respawn.NEVER, "patient"],
	[&"hospital_8f_corridor", Rect2(-165.0, 228.2, 38.0, 1.6), TRIAL, 2, InfectedSpawnZone.Respawn.NEVER, "patient"],
]

var navigation : NavigationAutoBaker
var geo : Node3D
var detail : Node3D
var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var street : StreetKit               # WP-208: the street's walls, windows and parts
var rooms : RoomKit
var containers : Array[LootContainer] = []
var zones : Array[InfectedSpawnZone] = []
var doors := {}                       # "pharmacy", "xray" -> Cogito door
var props : Array[StaticBody3D] = []
var labels : Array[Label3D] = []
var boards := 0                          # signs hung as boards and letters
var lights : Array[OmniLight3D] = []
var flicker : Array[OmniLight3D] = []    # the trial ward's
var ambushes := {}                       # id -> {door, trigger: AABB, room: Rect2, y, count, variant, fired, spawned}
var _parked := []                        # scooters
var jun : Survivor
var jun_badge : Node3D
var jun_state := &""                     # "", "alive", "gone"
var _poll := 0.0
var _flick := 0.0


static func level(storey: int) -> float:
	return GF1 + storey * SH


## A point on the stair landing of [param storey].
static func landing_point(storey: int) -> Vector3:
	return Vector3((CX0 + CX1) * 0.5, level(storey), (CORR.y + 0.2 + LZ) * 0.5)


func _ready() -> void:
	name = "XinyiHospital"
	add_to_group(&"xinyi_hospital")
	var mats := ["concrete", "concrete_dark", "terrazzo", "white_paint", "steel_brushed", "black_metal", "glass_clear",
		"wood_light", "wood_dark", "xs_tile_cream", "xs_plaster", "paving", "cloth_mid", "car_paint_red", "car_paint_white",
		"car_paint_blue", "yellow_paint", "rubber", "granite_dark", "fabric_red", "fabric_dark", "car_glass", "screen",
		"wall_plaster", "frame_metal"]
	T101Materials.apply(shell, mats + ["neighbour_glass_silver"])
	T101Materials.apply(furn, mats)
	deco.collide = false
	T101Materials.apply(deco, mats + ["road_marking", "neighbour_glass_silver", "emissive_sign_red", "emissive_sign_green",
		"emissive_amber", "asphalt", "foliage"])
	for t in [["tarp_green", Color(0.28, 0.36, 0.22)], ["tape", Color(0.95, 0.82, 0.1)], ["stain", Color(0.28, 0.06, 0.05)],
			["blind", Color(0.36, 0.4, 0.44)], ["mint", Color(0.72, 0.84, 0.8)],
			["ceiling_tile", Color(0.78, 0.78, 0.76)]]:   # not the T101 "ceiling" (it glows: no power here)
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.roughness = 0.85
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		for k in [shell, furn, deco]:
			k.set_material(t[0], m)
	street = StreetKit.new(furn, 612)
	street.gf = level(1)
	street.st = SH
	street.ground = G
	street.homes_lit = 0.0
	street.use_storeys()
	StreetKit.clothe([shell, furn, deco], level(1), SH, G, {"xs_tile_cream": TILES, "wall_plaster": "indoor_floors", "piers": "sand_upright", "columns": "indoor_tile"})
	var floor_tiles := StreetKit.room_tiles(Color(0.55, 0.53, 0.47), 0.3, Color(0.33, 0.32, 0.29), 0.55, 0.85)
	for k : MeshKit in [shell, furn, deco]:
		k.set_material("terrazzo", floor_tiles)
		k.set_material("ceiling_tile", StreetKit.room_tiles(Color(0.68, 0.67, 0.63), 0.6, Color(0.40, 0.40, 0.38), 0.45, 0.0))
	rooms = RoomKit.new(street, furn, deco)
	navigation = NavigationAutoBaker.new()
	navigation.name = "Navigation"
	navigation.bake_bounds = AABB(Vector3(SITE.position.x - 2.0, G - 1.0, SITE.position.y - 2.0), Vector3(SITE.size.x + 4.0, ROOF + 3.0 - G, SITE.size.y + 4.0))
	# Nine storeys over one footprint and a stair spiralling up through them: watershed regions wrap over
	# themselves and the bake breaks (polygons from 1F to 9F). Layers keeps the levels apart (as WP-034's
	# apartment stairs).
	navigation.partition_type = NavigationMesh.SAMPLE_PARTITION_LAYERS
	add_child(navigation)
	geo = Node3D.new()
	geo.name = "Geometry"
	navigation.add_child(geo)
	detail = Node3D.new()
	detail.name = "Detail"
	add_child(detail)
	_ground()
	_facades()
	_slabs_and_core()
	_floor_1f()
	_floor_trial()
	_outside()
	_signs()
	shell.build_into(geo, "Shell", true, 1)
	furn.build_into(geo, "Furniture", true, 1)
	deco.build_into(detail, "Detail", false)
	VisibilityLimiter.attach(detail, 260.0)
	VehicleModels.scooters(self, _parked)
	street.build_into(self)
	for c in _containers():
		var g : Array[StringName] = []
		for it in c[6]:
			g.append(it)
		var lc := InteriorKit.container(geo, c[1], c[2], c[3], c[0], load("res://game/items/loot_tables/%s.tres" % c[4]), c[5], g)
		containers.append(lc)
	_doors()
	_ambush_doors()
	_props()
	_lights()
	_markers()


## Adds the hospital's spawn zones to a population manager (Xinyi South's: one budget).
func add_zones_to(pop: PopulationManager) -> void:
	for z in SPAWN_ZONES:
		var zone := InfectedSpawnZone.new()
		zone.name = String(z[0])
		zone.zone_id = z[0]
		var r : Rect2 = z[1]
		var floor_y : float = G if z[2] < 0 else level(z[2])
		zone.size = Vector3(r.size.x, 2.5, r.size.y)
		zone.max_count = z[3]
		zone.respawn = z[4]
		if z[5] != "":
			zone.settings = load("res://game/characters/infected/variants/%s.tres" % z[5])
		pop.add_child(zone)
		zone.global_position = Vector3(r.get_center().x, floor_y + 1.25, r.get_center().y)
		zones.append(zone)


#region Ground, facades, slabs and the stair core
func _ground() -> void:
	shell.box("paving", Vector3(SITE.get_center().x, G - 0.15, SITE.get_center().y), Vector3(SITE.size.x, 0.3, SITE.size.y))
	shell.box("terrazzo", Vector3(B.get_center().x, (G + GF1) * 0.5, B.get_center().y), Vector3(XI1 - XI0, GF1 - G, ZI1 - ZI0))
	# The ambulance bay's lane and its markings, the drop-off kerb line; the staff's yard behind.
	deco.box("asphalt", Vector3(-136.0, G + 0.006, 203.0), Vector3(22.0, 0.012, 12.0))
	for x in [-146.5, -125.5]:
		deco.box("road_marking", Vector3(x, G + 0.016, 203.0), Vector3(0.15, 0.008, 12.0))
	deco.box("asphalt", Vector3(YARD.get_center().x, G + 0.006, YARD.get_center().y), Vector3(YARD.size.x, 0.012, YARD.size.y))
	for k in 5:
		street.mark("hatch", Vector3(-144.0 + k * 4.0, G + 0.014, 197.9), 0.0, Color(0.75, 0.60, 0.10), Vector2(4.0, 1.6), 0.5)   # no parking
	for w : Array in [["慢", -141.8], ["停", -130.6]]:
		street.mark(w[0], Vector3(w[1], G + 0.014, 208.4 if w[0] == "慢" else 207.4), PI)


## The four facades, storey by storey: the open floors (1F, 8F) with windows in real openings, the sealed ones tiled in front of dark
## glass; ledges at every floor with the air conditioners over them, piers of darker tiles from 2F up; a parapet round the roof.
func _facades() -> void:
	for k in STOREYS:
		var y0 := G - 0.05 if k == 0 else level(k)
		var y1 := level(k + 1)
		var doors_n : Array = ENTRANCES if k == 0 else []
		_side(true, B.position.y + FT * 0.5, B.position.x, B.end.x, -1.0, y0, y1, doors_n, k)
		_side(true, B.end.y - FT * 0.5, B.position.x, B.end.x, 1.0, y0, y1, [], k)
		_side(false, B.position.x + FT * 0.5, ZI0, ZI1, -1.0, y0, y1, [], k)
		_side(false, B.end.x - FT * 0.5, ZI0, ZI1, 1.0, y0, y1, [], k)
	var py := ROOF + 0.6
	for e in [[true, B.position.y + FT * 0.5, B.position.x, B.end.x], [true, B.end.y - FT * 0.5, B.position.x, B.end.x],
			[false, B.position.x + FT * 0.5, ZI0, ZI1], [false, B.end.x - FT * 0.5, ZI0, ZI1]]:
		var c := Vector3((e[2] + e[3]) * 0.5, py, e[1]) if e[0] else Vector3(e[1], py, (e[2] + e[3]) * 0.5)
		var sz := Vector3(e[3] - e[2], 1.2, FT) if e[0] else Vector3(FT, 1.2, e[3] - e[2])
		shell.box("xs_tile_cream", c, sz)
	for k in range(1, STOREYS + 1):   # the floors' ledges, outside; the roof's coping
		var y := level(k) - 0.08 if k < STOREYS else ROOF + 1.26
		var o := 0.32 if k > 1 else 0.7
		var deep := o + 0.05 if k < STOREYS else o + FT + 0.05
		for s in [-1.0, 1.0]:
			deco.box("concrete", Vector3(B.get_center().x, y, (B.position.y - o + deep * 0.5) if s < 0.0 else (B.end.y + o - deep * 0.5)), Vector3(B.size.x + o * 2.0, 0.12, deep))
			deco.box("concrete", Vector3((B.position.x - o + deep * 0.5) if s < 0.0 else (B.end.x + o - deep * 0.5), y, B.get_center().y), Vector3(deep, 0.12, B.size.y))
	# Piers between every second pair of windows.
	var high := ROOF + 1.2 - level(1)
	for i in 8:
		var x := -164.6 + i * 7.2 - 3.6
		if x > B.position.x + 3.0 and x < B.end.x - 3.0:
			for s in [-1.0, 1.0]:
				deco.box("piers", Vector3(x, level(1) + high * 0.5, (B.position.y - 0.18) if s < 0.0 else (B.end.y + 0.18)), Vector3(0.62, high, 0.40))
	for x in [B.position.x + 0.3, B.end.x - 0.3]:
		for z in [B.position.y + 0.25, B.end.y - 0.25]:
			deco.box("piers", Vector3(x, level(1) + high * 0.5, z), Vector3(1.4, high, 1.3))
	# The plinth of dark stone, clear of the doors.
	for sp in [[B.position.x, ENTRANCES[0].x], [ENTRANCES[0].y, ENTRANCES[1].x], [ENTRANCES[1].y, B.end.x]]:
		deco.box("granite_dark", Vector3((sp[0] + sp[1]) * 0.5, G + 0.35, B.position.y - 0.02), Vector3(sp[1] - sp[0], 0.7, 0.06))
	deco.box("granite_dark", Vector3(B.get_center().x, G + 0.35, B.end.y + 0.02), Vector3(B.size.x, 0.7, 0.06))
	for x in [B.position.x - 0.02, B.end.x + 0.02]:
		deco.box("granite_dark", Vector3(x, G + 0.35, B.get_center().y), Vector3(0.06, 0.7, B.size.y))
	# The cross over the emergency entrance: a light box on the wall.
	for sz : Vector3 in [Vector3(3.0, 0.9, 0.30), Vector3(0.9, 3.0, 0.31)]:
		deco.box("car_paint_red", Vector3(-139.4, level(2) + 1.75, B.position.y - 0.50), sz)


## One storey of one facade. [param along_x]: the wall runs along x at z = [param fixed] (else along z at
## x = fixed), from s0 to s1; [param out] = the outward sign on the other axis.
func _side(along_x: bool, fixed: float, s0: float, s1: float, out: float, y0: float, y1: float, door_spans: Array, k: int) -> void:
	var fl := y0 if k > 0 else GF1
	var sill := fl + 1.0
	var head := fl + 2.6
	# Window centres every 3.6 m, kept clear of the doors.
	var wins : Array[float] = []
	var blank := func(c: float) -> bool:   # no windows in front of the lift shaft or the stair core's back
		if !along_x and out > 0.0 and c > SHAFT.position.y - 1.2:
			return true
		return along_x and out > 0.0 and c > CX0 - 1.2
	var n := int((s1 - s0 - 1.5) / 3.6)
	var st := s0 + (s1 - s0 - (n - 1) * 3.6) * 0.5
	for i in n:
		var c := st + i * 3.6
		if !blank.call(c) and !door_spans.any(func(d: Vector2) -> bool: return c + 1.5 > d.x and c - 1.5 < d.y):
			wins.append(c)
	var face := fixed + out * FT * 0.5
	var at := StreetKit.along_x(s0, s1, face, out) if along_x else StreetKit.along_z(s0, s1, face, out)
	var loc := func(s: float) -> float: return (s - s0) if (along_x == (out > 0.0)) else (s1 - s)
	var w := s1 - s0
	for i in range(0, n, 2):   # rainwater and drains down every other bay
		var x : float = loc.call(st + (i + 0.5) * 3.6 + 0.62)
		if k > 0 and x > 0.3 and x < w - 0.3 and (out > 0.0 or !along_x):
			street.part("pipe" if i % 4 else "pipe_branch", StreetKit.at_wall(at, x, y0, 0.0) * Transform3D(Basis.from_scale(Vector3(1.0, SH / 3.0, 1.0)), Vector3.ZERO), Color(0.62, 0.61, 0.57), 0.5)
	for c in wins:
		if k > 0 and street.rng.randf() < (0.55 if k != TRIAL else 0.35):
			street.part("ac_split", StreetKit.at_wall(at, loc.call(c) + street.rng.randf_range(-0.4, 0.3), y0 + 0.16, 0.0), Color.WHITE, 0.5)
	if OPEN_FLOORS.has(k):
		var holes := []
		for d : Vector2 in door_spans:
			holes.append([d.x, d.y, y0, fl + 3.0])
		for c in wins:
			holes.append([c - 1.0, c + 1.0, sill, head])
			if k == TRIAL:   # the ward's blinds, mostly down
				var inside := fixed - out * (FT * 0.5 + 0.05)
				var down := 1.0 if street.rng.randf() < 0.6 else street.rng.randf_range(0.5, 1.3)
				street.part("blind_ward", Transform3D(Basis(Vector3.UP, 0.0 if along_x else PI * 0.5) * Basis.from_scale(Vector3(1.03, down, 1.0)), Vector3(c, head + 0.03, inside) if along_x else Vector3(inside, head + 0.03, c)), Color.WHITE, -0.3)
		holes.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
		rooms.outer_wall(shell, along_x, fixed, s0, s1, y0, y1, out, holes, "xs_tile_cream", "wall_plaster", FT)
		return
	# A sealed storey: dark glass, the tiles before it with the windows' openings.
	var back := fixed - out * 0.085
	shell.box("neighbour_glass_silver", Vector3((s0 + s1) * 0.5, (y0 + y1) * 0.5, back) if along_x else Vector3(back, (y0 + y1) * 0.5, (s0 + s1) * 0.5), Vector3(w, y1 - y0, FT - 0.17) if along_x else Vector3(FT - 0.17, y1 - y0, w))
	var x0 := 0.0
	var mids := wins.map(func(c: float) -> float: return loc.call(c))
	mids.sort()
	for m : float in mids:
		if m - 1.8 > x0 + 0.01:
			street._face(at, TILES, x0, m - 1.8, y0, y1, 0.0)
		var from := maxf(m - 1.8, x0)
		x0 = minf(m + 1.8, w)
		street._pierced(at, TILES, from, x0, y0, y1, 0.0, m - 1.0, m + 1.0, sill, head)
		street.part("win_strip" if street.rng.randf() < 0.65 else "win_strip_b", StreetKit.at_wall(at, m, sill, -0.09) * Transform3D(Basis.from_scale(Vector3(2.0 / 2.6, 1.02, 1.0)), Vector3.ZERO), Color.WHITE, 0.5)
	if x0 < w - 0.01:
		street._face(at, TILES, x0, w, y0, y1, 0.0)


## Floor slabs (2F up, the roof) round the stair void; the core: flights, mid landings, walls, the landing
## doors; the lift shaft (solid); floor numbers.
func _slabs_and_core() -> void:
	for k in range(1, STOREYS + 1):
		var top := level(k) if k < STOREYS else ROOF
		var thick := SLAB if k < STOREYS else 0.3
		var y := top - thick * 0.5
		var key := "concrete" if k == STOREYS else "terrazzo"
		shell.box(key, Vector3((XI0 + CX0 - 0.2) * 0.5, y, (ZI0 + ZI1) * 0.5), Vector3(CX0 - 0.2 - XI0, thick, ZI1 - ZI0))
		shell.box(key, Vector3((CX0 - 0.2 + SHAFT.position.x) * 0.5, y, (ZI0 + LZ) * 0.5), Vector3(SHAFT.position.x - CX0 + 0.2, thick, LZ - ZI0))
		shell.box(key, Vector3((SHAFT.position.x + XI1) * 0.5, y, (ZI0 + SHAFT.position.y) * 0.5), Vector3(XI1 - SHAFT.position.x, thick, SHAFT.position.y - ZI0))
		if k == STOREYS:   # the roof closes the core too
			shell.box(key, Vector3((CX0 - 0.2 + SHAFT.position.x) * 0.5, y, (LZ + ZI1) * 0.5), Vector3(SHAFT.position.x - CX0 + 0.2, thick, ZI1 - LZ))
	shell.box("wall_plaster", Vector3(SHAFT.get_center().x, (GF1 + ROOF) * 0.5, SHAFT.get_center().y), Vector3(SHAFT.size.x, ROOF - GF1, SHAFT.size.y))
	shell.box("wall_plaster", Vector3((CX0 - 0.2 + SHAFT.position.x) * 0.5, (GF1 + ROOF - 0.3) * 0.5, (CZ1 + 0.2 + ZI1) * 0.5), Vector3(SHAFT.position.x - CX0 + 0.2, ROOF - 0.3 - GF1, ZI1 - CZ1 - 0.2))
	for k in STOREYS - 1:   # flights up to 9F
		var y0 := level(k)
		var y1 := level(k + 1)
		var mid := (y0 + y1) * 0.5
		InteriorKit.flight(geo, deco, "terrazzo", Vector3(CX0 + 1.0, y0, LZ), Vector3(CX0 + 1.0, mid, FZ), 2.0, 11)   # ramps baked
		InteriorKit.flight(geo, deco, "terrazzo", Vector3(CX1 - 1.0, mid, FZ), Vector3(CX1 - 1.0, y1, LZ), 2.0, 11)
		shell.box("terrazzo", Vector3((CX0 + CX1) * 0.5, mid - SLAB * 0.5, (FZ + CZ1) * 0.5), Vector3(CX1 - CX0, SLAB, CZ1 - FZ))
		shell.box("wall_plaster", Vector3((CX0 + CX1) * 0.5, (y0 + y1 - InteriorKit.TOP_GAP) * 0.5, (LZ + FZ) * 0.5), Vector3(0.4, y1 - InteriorKit.TOP_GAP - y0, FZ - LZ))
	# Under 1F's second flight: filled (a cupboard under the stair). Left open, the floor there is clear of
	# the flight near the landing and joined it: a low walkable pocket under the stair, which with the
	# watershed bake gave Godot's "already-merged edge" error. Its top stays under 2 m from the flight.
	shell.box("wall_plaster", Vector3((CX1 - 2.0 + SHAFT.position.x) * 0.5, (GF1 + 1.8) * 0.5, (LZ + FZ) * 0.5), Vector3(SHAFT.position.x - CX1 + 2.0, 1.8 - GF1, FZ - LZ))
	for k in STOREYS:
		var y0 := level(k)
		var y1 := (level(k + 1) if k < STOREYS - 1 else ROOF - 0.3) - InteriorKit.TOP_GAP
		InteriorKit.wall(shell, "wall_plaster", Vector2(CX0 - 0.1, CORR.y + 0.2), Vector2(CX0 - 0.1, CZ1), y0, y1, 0.2)
		InteriorKit.wall(shell, "wall_plaster", Vector2(CX0 - 0.2, CZ1 + 0.1), Vector2(SHAFT.position.x, CZ1 + 0.1), y0, y1, 0.2)
		# The corridor's south wall across the core, with the landing door.
		rooms.wall(shell, "wall_plaster", Vector2(CX0 - 0.2, CORR.y + 0.1), Vector2(SHAFT.position.x, CORR.y + 0.1), y0, y1, 0.2,
			[[CORE_DOOR.x - CX0 + 0.2, CORE_DOOR.y - CX0 + 0.2, 2.4]])
		if !OPEN_FLOORS.has(k):   # jammed fire door
			furn.box("black_metal", Vector3((CORE_DOOR.x + CORE_DOOR.y) * 0.5, y0 + 1.2, CORR.y + 0.1), Vector3(CORE_DOOR.y - CORE_DOOR.x, 2.4, 0.08))
			for e in 2:   # its leaves, and what holds them
				street.part("leaf_ward", Transform3D(Basis(Vector3.UP, 0.0 if e == 0 else PI) * Basis.from_scale(Vector3(1.12, 1.08, 1.0)), Vector3(CORE_DOOR.x + 0.03 if e == 0 else CORE_DOOR.y - 0.03, y0, CORR.y + 0.165)), Color.WHITE, -0.5)
			for t in [0.5, -0.42]:
				deco.box("tape", Vector3((CORE_DOOR.x + CORE_DOOR.y) * 0.5, y0 + 1.3, CORR.y + 0.27 + t * 0.01), Vector3(CORE_DOOR.y - CORE_DOOR.x + 0.3, 0.08, 0.004), Basis(Vector3.FORWARD, t))
		var lbl := _label("%dF" % (k + 1), Vector3(CX0 + 0.02, y0 + 1.9, (CORR.y + LZ) * 0.5 + 0.2), Vector3(1, 0, 0), 120, Color(0.1, 0.1, 0.1))
		lbl.name = "Floor%d" % (k + 1)
		deco.box("white_paint", Vector3(CX0 + 0.005, y0 + 1.9, (CORR.y + LZ) * 0.5 + 0.2), Vector3(0.01, 0.6, 0.8))
	# The lift doors on each open floor.
	for k in OPEN_FLOORS:
		var lx := SHAFT.get_center().x
		var ly := level(k)
		deco.box("frame_steel", Vector3(lx, ly + 1.14, SHAFT.position.y - 0.012), Vector3(2.0, 2.28, 0.02))
		for side in [-1.0, 1.0]:   # they stopped a hand's width open
			deco.box("steel_brushed", Vector3(lx + side * (0.47 if side < 0.0 else 0.52), ly + 1.08, SHAFT.position.y - 0.03), Vector3(0.86, 2.14, 0.02))
		deco.box("hole", Vector3(lx + 0.025, ly + 1.08, SHAFT.position.y - 0.026), Vector3(0.13, 2.14, 0.012))
		deco.box("frame_steel", Vector3(lx - 1.25, ly + 1.15, SHAFT.position.y - 0.02), Vector3(0.12, 0.32, 0.03))
		deco.box("emissive_sign_green", Vector3((CORE_DOOR.x + CORE_DOOR.y) * 0.5, ly + 2.62, CORR.y - 0.03), Vector3(0.62, 0.24, 0.05))   # the way out
#endregion


#region 1F
func _floor_1f() -> void:
	var y0 := GF1
	var y1 := level(1) - InteriorKit.TOP_GAP
	var top := y1 - 0.25
	# Corridor walls: the lobby is open to it; doors to the ER and security; radiology, pharmacy, utility.
	rooms.wall(shell, "wall_plaster", Vector2(-146.6, CORR.x - 0.1), Vector2(XI1, CORR.x - 0.1), y0, y1, 0.2,
		[[5.5, 8.5, 2.4, -1], [19.8, 21.6, 2.4, -1]])   # doorways agents use: 1.6 m+ wide, 2.25 m+ tall (D-111)
	rooms.wall(shell, "wall_plaster", Vector2(XI0, CORR.y + 0.1), Vector2(CX0 - 0.2, CORR.y + 0.1), y0, y1, 0.2,
		[[5.7, 8.7, 2.4, 1], [22.7, 23.7, 2.2], [35.5, 37.3, 2.4]])
	# Partitions meet the facades on the piers between windows (none shows a pane on both sides).
	for x in [-146.6, -132.2]:
		InteriorKit.wall(shell, "wall_plaster", Vector2(x, ZI0), Vector2(x, CORR.x - 0.2), y0, y1, 0.2)
	for x in [-153.8, -139.4]:
		InteriorKit.wall(shell, "wall_plaster", Vector2(x, CORR.y + 0.2), Vector2(x, ZI1), y0, y1, 0.2)
	# Radiology: the X-ray room behind a lead door.
	rooms.wall(shell, "wall_plaster", Vector2(XI0, 234.0), Vector2(-161.0, 234.0), y0, y1, 0.3, [[5.2, 6.4, 2.2]])
	InteriorKit.wall(shell, "wall_plaster", Vector2(-161.0, 233.85), Vector2(-161.0, ZI1), y0, y1, 0.3)
	deco.box("frame_steel", Vector3(-161.0, y0 + 1.6, 238.0), Vector3(0.33, 0.92, 2.12))   # lead-glass window (dark behind)
	deco.box("screen", Vector3(-161.0, y0 + 1.6, 238.0), Vector3(0.34, 0.8, 2.0))
	for r in [Rect2(XI0, ZI0, 23.0, 13.2), Rect2(-146.5, ZI0, 14.2, 13.0), Rect2(-132.1, ZI0, 15.8, 13.0), Rect2(XI0, 227.5, 53.4, 3.0), Rect2(-160.85, 230.7, 6.95, 13.0), Rect2(XI0, 230.7, 8.85, 3.15),
			Rect2(XI0, 234.15, 8.55, 9.55), Rect2(-153.7, 230.7, 14.2, 13.0), Rect2(-139.3, 230.7, 14.9, 13.0)]:
		rooms.ceiling(r, top)
	for x in [-158.2, -151.6]:   # the lobby's columns, on the corridor's line
		shell.box("columns", Vector3(x, (y0 + y1) * 0.5, CORR.x - 0.1), Vector3(0.55, y1 - y0, 0.55))
	_entrances(y0)
	# Lobby: reception, benches, a plant, a gurney left there.
	for k in 2:
		rooms.put("nurse_counter", Vector3(-156.75 + k * 2.5, y0, 224.3), PI)
	for r in 3:
		for c in 2:
			var moved : Array = [[0.0, 0.0], [0.08, 0.02], [-0.2, -0.3], [0.03, 0.0], [0.0, 0.1], [0.5, 0.25]][r * 2 + c]
			rooms.put("seats", Vector3(-166.0 + c * 4.0 + moved[1], y0, 217.5 + r * 2.2), PI + moved[0], Color(0.13, 0.32, 0.50) if (r + c) % 3 else Color(0.16, 0.40, 0.36), 0.3)
	rooms.put("tree_pot", Vector3(-148.0, y0, 216.0), 0.4)
	rooms.put("tree_pot", Vector3(-168.9, y0, 226.4), 2.0)
	rooms.put("gurney", Vector3(-152.0, y0, 221.0), 0.6)
	rooms.put("wheelchair", Vector3(-161.6, y0, 226.6), -0.7)
	rooms.put("vending", Vector3(-147.2, y0, 223.6), -PI * 0.5)
	for p : Array in [[Vector3(-153.4, y0, 215.0), 0.0], [Vector3(-136.6, y0, 215.0), 0.0], [Vector3(-160.6, y0, 215.0), 0.2]]:
		street.part("dispenser", Transform3D(Basis(Vector3.UP, PI + float(p[1])), p[0]), Color.WHITE, -0.2)
	street.part("noticeboard", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-146.72, y0 + 1.55, 220.2)), Color.WHITE, -0.2)
	street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(XI0 + 0.02, y0 + 1.55, 224.2)), Color.WHITE, -0.2)
	rooms.papers(Rect2(-160.0, 217.0, 11.0, 6.5), y0, 26)
	street.mark("drag", Vector3(-150.6, y0 + 0.012, 218.2), 0.35, DRIED, Vector2(0.75, 4.4), 0.7)
	# ER: beds on both sides under their monitors, curtains, the nurses' station; the way from the doors left free.
	for b : Array in [[Vector3(-145.35, y0, 216.5), PI * 0.5], [Vector3(-145.35, y0, 223.4), PI * 0.5], [Vector3(-133.45, y0, 216.5), -PI * 0.5], [Vector3(-133.45, y0, 219.5), -PI * 0.5], [Vector3(-133.45, y0, 222.5), -PI * 0.5]]:
		rooms.put("bed_ward", b[0], b[1])
		var wall_x := -146.49 if b[1] > 0.0 else -132.31
		street.part("vitals", Transform3D(Basis(Vector3.UP, b[1]), Vector3(wall_x, y0, b[0].z)), Color.WHITE, -0.2)
	for c : Array in [[-145.2, 218.1, 0.0], [-133.55, 218.0, PI], [-133.55, 221.0, PI], [-145.2, 221.6, 0.0]]:
		street.part("curtain_ward", Transform3D(Basis(Vector3.UP, c[2]), Vector3(c[0], y0 + 0.1, c[1])), Color.WHITE, -0.3)
	for k in 2:
		rooms.put("nurse_counter", Vector3(-137.75 + k * 2.5, y0, 225.3), PI)
	rooms.put("med_cart", Vector3(-143.6, y0, 226.6), PI)
	rooms.put("gurney", Vector3(-143.3, y0, 218.9), 1.9)
	street.part("iv_stand", Transform3D(Basis(Vector3.RIGHT, 1.45), Vector3(-136.4, y0 + 0.16, 217.4)), Color.WHITE, -0.2)
	for m : Array in [["splat", Vector3(-139.6, y0 + 0.012, 220.6), 0.4, Vector2(1.7, 1.4)], ["splat", Vector3(-134.9, y0 + 0.012, 220.4), 2.0, Vector2(1.0, 0.8)], ["drag", Vector3(-139.4, y0 + 0.012, 223.6), -0.1, Vector2(0.8, 4.6)]]:
		street.mark(m[0], m[1], m[2], DRIED, m[3], 0.75)
	rooms.papers(Rect2(-142.5, 219.0, 7.0, 5.0), y0, 14)
	# Security office.
	for k in 2:
		rooms.put("desk", Vector3(-124.8 + k * 1.64, y0, 221.0))
	rooms.put("file_cabinets", Vector3(-131.3, y0, 217.5), PI * 0.5)
	rooms.put("server_rack", Vector3(-119.6, y0, 214.9))
	rooms.put("sofa", Vector3(-121.0, y0, 226.7), PI)
	street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-132.09, y0 + 1.55, 221.6)), Color.WHITE, -0.2)
	# Radiology: the control desk at its window; in the X-ray room the table and its tube.
	rooms.put("desk", Vector3(-155.7, y0, 234.0), PI)
	rooms.put("control_desk", Vector3(-160.45, y0, 238.0), PI * 0.5)
	rooms.put("seats", Vector3(-154.3, y0, 239.0), -PI * 0.5)
	rooms.put("xray_table", Vector3(-165.5, y0, 239.5))
	furn.solid_box("frame_steel", Vector3(-166.55, y0 + 1.2, 239.3), Vector3(0.3, 2.4, 0.34))
	rooms.put("cabinet", Vector3(-161.55, y0, 242.4), -PI * 0.5)
	# Pharmacy: the counter and back shelves; utility: what a cleaner left.
	for k in 2:
		rooms.put("counter_drug", Vector3(-147.4 + k * 2.6, y0, 233.2))
	for i in 2:
		for k in 2:
			for side in 2:
				rooms.put("shelf_drug" if k % 2 == 0 else "shelf_clinic", Vector3(-149.0 + i * 6.0 + (0.21 if side else -0.21), y0, 238.3 + k * 1.26), PI * 0.5 if side else -PI * 0.5)
	rooms.put("med_cart", Vector3(-130.0, y0, 238.0), 0.7)
	rooms.put("shelf_store", Vector3(-139.05, y0, 235.2), PI * 0.5)
	rooms.put("shelf_clinic", Vector3(-139.05, y0, 236.7), PI * 0.5)
	rooms.put("crates", Vector3(-137.4, y0, 243.2), PI)
	street.part("bags", Transform3D(Basis(Vector3.UP, 0.6), Vector3(-131.6, y0, 242.6)), Color.WHITE, -0.3)
	# The corridor: a wheelchair, a trolley, papers.
	rooms.put("wheelchair", Vector3(-150.0, y0, 229.0), 0.8)
	rooms.put("med_cart", Vector3(-134.0, y0, 228.2), 0.1)
	rooms.put("gurney", Vector3(-130.4, y0, 230.05), PI * 0.5)
	rooms.papers(Rect2(-162.0, 227.9, 36.0, 2.2), y0, 30)
	street.mark("drag", Vector3(-139.7, y0 + 0.012, 228.9), 1.4, DRIED, Vector2(0.8, 3.4), 0.7)
	rooms.handrail(true, -146.6, XI1, CORR.x, 1.0, y0, [Vector2(-141.2, -138.0), Vector2(-126.9, -124.9)])
	rooms.handrail(true, XI0, CX0 - 0.2, CORR.y, -1.0, y0, [Vector2(-164.1, -160.9), Vector2(-147.1, -145.9), Vector2(-134.3, -132.3)])
	_fill_ground(y0)


## The entrances' sliding doors, stopped open: glass at both sides, a transom over them.
func _entrances(y0: float) -> void:
	for e : Vector2 in ENTRANCES:
		var z := B.position.y + FT * 0.5
		for s in [-1.0, 1.0]:
			var x := (e.x + 0.55) if s < 0.0 else (e.y - 0.55)
			furn.box("glass_clear", Vector3(x, y0 + 1.2, z), Vector3(1.06, 2.36, 0.02))
			for q : Array in [[x - 0.53, 1.2, 0.05, 2.4], [x + 0.53, 1.2, 0.05, 2.4], [x, 0.05, 1.06, 0.1], [x, 2.38, 1.06, 0.06], [x, 1.05, 1.06, 0.05]]:
				deco.box("frame_steel", Vector3(q[0], y0 + q[1], z), Vector3(q[2], q[3], 0.06))
		deco.box("frame_steel", Vector3((e.x + e.y) * 0.5, y0 + 2.5, z), Vector3(e.y - e.x, 0.2, 0.16))
		deco.box("glass_clear", Vector3((e.x + e.y) * 0.5, y0 + 2.76, z), Vector3(e.y - e.x, 0.34, 0.02))
		deco.box("frame_steel", Vector3((e.x + e.y) * 0.5, y0 + 2.96, z), Vector3(e.y - e.x, 0.08, FT + 0.04))
		deco.box("hole", Vector3((e.x + e.y) * 0.5, y0 + 0.004, z), Vector3(e.y - e.x - 2.2, 0.008, 1.1))   # the mat


## Doors, what is searched and where somebody waits or comes from, to be left free on the floor [param y] (Vector3: x, z, how far round).
func _clear_of(y: float, more: Array) -> Array:
	var keep := more.duplicate()
	for c in _containers():
		if absf((c[2] as Vector3).y - y) < 0.5:
			var p : Vector3 = c[2]
			var q : Vector3 = p + (c[3] as Vector3) * 0.8
			keep.append_array([Vector3(p.x, p.z, 0.6), Vector3(q.x, q.z, 0.55)])
	return keep


## The rooms were halls with one table in them (WP-229): each filled along its walls and in rows.
func _fill_ground(y0: float) -> void:
	var north := CORR.x - 0.1
	var south := CORR.y + 0.1
	for f : Array in [[Rect2(XI0, ZI0, 23.0, 13.0), "lobby", "nw", "s", [Vector3(-157.0, 214.5, 3.8), Vector3(-157.0, 219.0, 1.6)], 0.8], [Rect2(-146.5, ZI0, 14.2, 13.0), "treatment", "n", "", [Vector3(-139.5, 214.5, 3.4), Vector3(-139.6, north, 2.4), Vector3(-139.6, 220.0, 1.6)], 0.8],
			[Rect2(-132.1, ZI0, 15.8, 13.0), "security", "ne", "", [Vector3(-125.9, north, 1.9)], 0.85], [Rect2(-153.7, 230.7, 14.2, 13.0), "pharmacy", "s", "", [Vector3(-146.5, south, 1.9)], 0.9],
			[Rect2(-139.3, 230.7, 14.9, 13.0), "utility", "s", "", [Vector3(-133.3, south, 2.0), Vector3(-134.6, 236.4, 2.2)], 0.9]]:
		rooms.fill_room(f[0], y0, f[1], _clear_of(y0, f[4]), f[2], f[3], f[5])


func _fill_trial(y0: float) -> void:
	var north := CORR.x - 0.1
	var south := CORR.y + 0.1
	for f : Array in [[Rect2(XI0, ZI0, 12.2, 13.0), "ward", "nw", "", [Vector3(-163.9, north, 1.8)]], [Rect2(-157.3, ZI0, 10.6, 13.0), "ward", "n", "", [Vector3(-151.9, north, 1.8)]], [Rect2(-146.5, ZI0, 10.6, 13.0), "ward", "n", "", [Vector3(-139.9, north, 1.8)]],
			[Rect2(-135.7, ZI0, 19.4, 13.0), "ward", "ne", "s", []], [Rect2(XI0, 230.7, 15.8, 13.0), "lab", "sw", "", [Vector3(-161.9, south, 1.8), Vector3(XI0, 238.5, 1.7)]], [Rect2(-153.7, 230.7, 10.6, 13.0), "treatment", "s", "", [Vector3(-148.9, south, 1.8), Vector3(-148.5, 237.5, 2.6)]],
			[Rect2(-142.9, 230.7, 7.0, 13.0), "staff", "s", "", [Vector3(-138.4, south, 1.7)]], [Rect2(-135.7, 230.7, 11.3, 13.0), "records", "s", "", [Vector3(-132.2, south, 1.7), Vector3(-127.5, 240.6, 1.7)]]]:
		rooms.fill_room(f[0], y0, f[1], _clear_of(y0, f[4]), f[2], f[3], 0.85)
#endregion


#region 8F: the clinical trial ward
func _floor_trial() -> void:
	var y0 := level(TRIAL)
	var y1 := level(TRIAL + 1) - InteriorKit.TOP_GAP
	var top := y1 - 0.25
	# North: three patient rooms, then the nurses' station open to the corridor.
	rooms.wall(shell, "wall_plaster", Vector2(XI0, CORR.x - 0.1), Vector2(-135.8, CORR.x - 0.1), y0, y1, 0.2,
		[[4.9, 6.7, 2.4, -1], [16.9, 18.7, 2.4, -1], [28.9, 30.7, 2.4, -1]])
	for x in [-157.4, -146.6, -135.8]:
		InteriorKit.wall(shell, "wall_plaster", Vector2(x, ZI0), Vector2(x, CORR.x - 0.2), y0, y1, 0.2)
	# South: the trial lab, the treatment room, the staff room, the records room.
	rooms.wall(shell, "wall_plaster", Vector2(XI0, CORR.y + 0.1), Vector2(CX0 - 0.2, CORR.y + 0.1), y0, y1, 0.2,
		[[6.9, 8.7, 2.4, 1], [19.9, 21.7, 2.4], [30.4, 32.2, 2.4, 1], [36.6, 38.4, 2.4, 1]])
	for x in [-153.8, -143.0, -135.8]:
		InteriorKit.wall(shell, "wall_plaster", Vector2(x, CORR.y + 0.2), Vector2(x, ZI1), y0, y1, 0.2)
	for r in [Rect2(XI0, ZI0, 12.2, 13.0), Rect2(-157.3, ZI0, 10.6, 13.0), Rect2(-146.5, ZI0, 10.6, 13.0), Rect2(-135.7, ZI0, 19.4, 13.2), Rect2(XI0, 227.5, 53.4, 3.0), Rect2(XI0, 230.7, 15.8, 13.0), Rect2(-153.7, 230.7, 10.6, 13.0),
			Rect2(-142.9, 230.7, 7.0, 13.0), Rect2(-135.7, 230.7, 11.3, 13.0)]:
		rooms.ceiling(r, top, "ceiling_tile", Vector2(3.6, 3.0), 0.12)
	# Patient rooms: two beds each (one thrown over), their headwalls before the windows, drips, restraints cut through.
	for r in 3:
		var rx : float = [XI0, -157.4, -146.6][r]
		for b in 2:
			var bx := rx + 3.0 + b * 5.0
			deco.box("headwall", Vector3(bx, y0 + 1.42, ZI0 + 0.10), Vector3(1.9, 1.24, 0.05))
			street.part("vitals", Transform3D(Basis.IDENTITY, Vector3(bx, y0, ZI0 + 0.13)), Color.WHITE, -0.3)
			if r == 1 and b == 0:
				street.part("bed_ward", Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, 1.50), Vector3(bx + 0.5, y0 + 0.50, 217.6)), Color.WHITE, -0.4)
				furn.solid_box("frame_steel", Vector3(bx + 0.1, y0 + 0.45, 217.6), Vector3(0.9, 0.9, 2.0), Basis(Vector3.UP, 0.5))
			else:
				rooms.put("bed_ward", Vector3(bx, y0, 215.6))
				for z in [215.5, 216.1]:
					deco.box("black_metal", Vector3(bx, y0 + 0.70, z), Vector3(1.0, 0.012, 0.07), Basis(Vector3.UP, 0.12 * (z - 215.8)))   # a strap
		street.part("curtain_ward", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(rx + 5.55, y0 + 0.1, 216.4)), Color.WHITE, -0.5)
		street.mark("splat", Vector3(rx + 6.0, y0 + 0.012, 222.0), r * 1.3, DRIED, Vector2(2.2, 1.7), 0.8)
		rooms.put("wheelchair" if r == 0 else "med_cart", Vector3(rx + 1.1, y0, 221.0 + r), 0.9 - r)
		rooms.put("seats", Vector3([-158.05, -147.25, -136.45][r], y0, 223.6), -PI * 0.5, Color(0.16, 0.40, 0.36), 0.4)
		rooms.papers(Rect2(rx + 2.0, 218.0, 7.0, 6.0), y0, 8)
	# Nurses' station: an L of counter, chairs, monitors, a medicine trolley.
	for k in 2:
		rooms.put("nurse_counter", Vector3(-129.35 + k * 2.5, y0, 224.3))
	for k in 2:
		rooms.put("nurse_counter", Vector3(-131.0, y0, 219.4 + k * 2.5), -PI * 0.5)
	furn.box("headwall", Vector3(-131.0, y0 + 0.52, 223.8), Vector3(0.7, 1.05, 1.3))   # the corner
	rooms.put("med_cart", Vector3(-121.0, y0, 219.0), -1.2)
	rooms.put("file_cabinets", Vector3(-117.0, y0, 221.0), -PI * 0.5)
	rooms.put("cabinet", Vector3(-128.0, y0, 214.7))
	rooms.put("sofa", Vector3(-118.0, y0, 215.0))
	street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-135.69, y0 + 1.6, 221.0)), Color.WHITE, -0.2)
	# Trial lab: benches, a fume hood, the whiteboard (its notice: hospital_signage.json).
	for k in 3:
		rooms.put("lab_counter", Vector3(-167.2 + k * 3.02, y0, 243.25), PI)
	rooms.put("lab_bench", Vector3(-160.0, y0, 236.5))
	rooms.put("fume_hood", Vector3(-157.0, y0, 243.2), PI)
	rooms.put("server_rack", Vector3(-154.5, y0, 239.0), -PI * 0.5)
	deco.box("frame_steel", Vector3(XI0 + 0.008, y0 + 1.6, 238.5), Vector3(0.016, 1.26, 2.26))
	deco.box("white_paint", Vector3(XI0 + 0.014, y0 + 1.6, 238.5), Vector3(0.02, 1.2, 2.2))
	# Treatment room, staff room, records room.
	rooms.put("gurney", Vector3(-146.0, y0, 238.0), 0.2)
	rooms.put("med_cart", Vector3(-144.0, y0, 236.2), -PI * 0.5)
	street.part("iv_stand", Transform3D(Basis.IDENTITY, Vector3(-146.9, y0, 237.3)), Color.WHITE, -0.3)
	street.mark("splat", Vector3(-147.0, y0 + 0.012, 238.8), 1.0, DRIED, Vector2(2.4, 1.9), 0.85)
	street.mark("drag", Vector3(-148.2, y0 + 0.012, 234.6), 0.25, DRIED, Vector2(0.9, 4.2), 0.8)
	rooms.put("table_set", Vector3(-137.0, y0, 237.0), 0.1)
	rooms.put("sofa", Vector3(-142.4, y0, 240.6), PI * 0.5)
	rooms.put("vending", Vector3(-142.4, y0, 233.6), PI * 0.5)
	rooms.put("desk", Vector3(-127.5, y0, 241.5))   # the records desk (the report: _props)
	for i in 3:
		rooms.put("bookcase", Vector3(-134.6 + i * 1.6, y0, 243.45), PI)
	for i in 2:
		rooms.put("file_cabinets", Vector3(-124.85, y0, 233.6 + i * 1.5), -PI * 0.5)
	rooms.papers(Rect2(-134.0, 233.0, 8.0, 8.0), y0, 40)
	rooms.papers(Rect2(-165.0, 232.0, 9.0, 3.2), y0, 12)
	# The corridor
	rooms.put("gurney", Vector3(-145.4, y0, 227.95), PI * 0.5)
	rooms.put("wheelchair", Vector3(-133.6, y0, 229.8), 2.2)
	rooms.papers(Rect2(-166.0, 227.9, 40.0, 2.2), y0, 30)
	street.mark("drag", Vector3(-154.0, y0 + 0.012, 229.0), 1.5, DRIED, Vector2(0.9, 5.4), 0.8)
	street.mark("splat", Vector3(-136.8, y0 + 0.012, 228.8), 0.3, DRIED, Vector2(1.6, 1.2), 0.8)
	rooms.handrail(true, XI0, -135.7, CORR.x, 1.0, y0, [Vector2(-164.9, -162.9), Vector2(-152.9, -150.9), Vector2(-140.9, -138.9)])
	rooms.handrail(true, XI0, CX0 - 0.2, CORR.y, -1.0, y0, [Vector2(-162.9, -160.9), Vector2(-149.9, -147.9), Vector2(-139.4, -137.4), Vector2(-133.2, -131.2)])
	_fill_trial(y0)
#endregion


#region Outside
func _outside() -> void:
	# Canopies over the main entrance and the ER bay.
	for c in [[Rect2(-163.0, 207.0, 12.0, 7.0), 4.4], [Rect2(-144.0, 205.5, 9.0, 8.5), 4.4]]:
		var r : Rect2 = c[0]
		var h : float = c[1]
		furn.box("concrete", Vector3(r.get_center().x, h + 0.15, r.get_center().y), Vector3(r.size.x, 0.3, r.size.y))
		for e : Array in [[Vector3(r.get_center().x, h + 0.13, r.position.y - 0.03), Vector3(r.size.x + 0.12, 0.44, 0.06)], [Vector3(r.position.x - 0.03, h + 0.13, r.get_center().y), Vector3(0.06, 0.44, r.size.y)],
				[Vector3(r.end.x + 0.03, h + 0.13, r.get_center().y), Vector3(0.06, 0.44, r.size.y)]]:
			deco.box("frame_steel", e[0], e[1])
		for x in [r.position.x + 0.4, r.end.x - 0.4]:   # sunk 5 cm: their feet stand in the bay's asphalt overlay
			furn.box("piers", Vector3(x, (G - 0.05 + h) * 0.5, r.position.y + 0.5), Vector3(0.44, h - G + 0.05, 0.44))
		for i in 3:
			for k in 2:
				street.part("troffer", Transform3D(Basis.IDENTITY, Vector3(r.position.x + r.size.x * (i + 0.5) / 3.0, h, r.position.y + r.size.y * (k + 0.5) / 2.0)), Color.WHITE, 0.5)
	# Ambulances (their kits: CONTAINERS), a police car, the triage tent, tape, a wheelchair.
	for a in [[Vector3(-139.5, G, 206.0), 0.0], [Vector3(-128.0, G, 201.4), 0.25]]:
		var p : Vector3 = a[0]
		var b := Basis(Vector3.UP, a[1])
		VehicleModels.leave(self, furn, Transform3D(b, p - b.z * 0.45), "ambulance", "", Color(0.86, 0.87, 0.87))
	for pc in [[Vector3(-170.0, G, 204.0), 1.3], [Vector3(-117.0, G, 209.0), -0.4]]:
		var p : Vector3 = pc[0]
		var b := Basis(Vector3.UP, pc[1])
		VehicleModels.leave(self, furn, Transform3D(b, p), "police", "", Color(0.85, 0.86, 0.87))
	var tent := Vector3(-177.0, G, 222.0)
	street.part("tent_army", Transform3D(Basis.IDENTITY, tent), Color.WHITE, 0.4)
	for i in 4:
		rooms.put("cot", tent + Vector3(-1.7 + (i % 2) * 2.3, 0, -1.25 if i < 2 else 1.25), PI * 0.5, Color.WHITE, 0.3)
	for z : float in [-1.45, 1.45]:   # its open end looks to the building
		furn.solid_box("tarp_green", tent + Vector3(3.0, 0.9, z), Vector3(0.1, 1.8, 1.1))
	for z : float in [-2.04, 2.04]:
		furn.solid_box("tarp_green", tent + Vector3(0, 0.9, z), Vector3(6.0, 1.8, 0.1))
	furn.solid_box("tarp_green", tent + Vector3(-3.0, 0.9, 0), Vector3(0.1, 1.8, 4.1))
	rooms.put("crates", tent + Vector3(3.4, 0, 2.5), 0.2)
	for i in 5:   # those it could not help
		rooms.put("body_bag", Vector3(-181.6 + i * 0.95, G, 229.4 + 0.12 * (i % 2)), 0.06 * (i % 3 - 1), Color.WHITE, 0.3)
	for i in 3:
		rooms.put("body_bag", Vector3(-181.4 + i * 0.95, G, 231.9), 0.05 * i, Color.WHITE, 0.3)
	for t in [[Vector3(-165.0, 1.0, 205.0), Vector3(-148.0, 1.0, 205.5)], [Vector3(-148.0, 1.0, 205.5), Vector3(-146.0, 1.0, 212.0)]]:
		var a : Vector3 = t[0]
		var b : Vector3 = t[1]
		deco.box("tape", (a + b) * 0.5, Vector3(a.distance_to(b), 0.06, 0.01), Basis(Vector3.UP, -atan2(b.z - a.z, b.x - a.x)))
	for x in [-165.0, -156.5, -148.0]:
		street.part("barricade", Transform3D(Basis(Vector3.UP, 0.1 * (x + 156.0) * 0.1), Vector3(x, G, 205.2)), Color.WHITE, 0.4)
		furn.solid_box("yellow_paint", Vector3(x, G + 0.45, 205.2), Vector3(0.8, 0.9, 0.3))
	rooms.put("wheelchair", Vector3(-150.0, G, 210.0), 2.2)
	rooms.put("gurney", Vector3(-146.0, G + 0.012, 205.8), 0.5)
	for c : Vector3 in [Vector3(-147.4, G, 203.0), Vector3(-124.6, G, 207.0), Vector3(-131.5, G + 0.012, 208.8)]:
		street.part("cone", Transform3D(Basis.IDENTITY, c), Color.WHITE, 0.3)
	# Green along the forecourt and round the building, scooters by the wall.
	for x in [-181.0, -174.0, -112.0, -107.5]:
		_tree(Vector3(x, G, 198.2 if x < -150.0 else 200.0), "tree_camphor", x)
	for i in 5:
		_tree(Vector3(-183.2, G, 236.0 + i * 9.5), "tree_slim" if i % 2 else "tree_camphor", i)
		_tree(Vector3(-107.2, G, 216.0 + i * 13.0), "tree_camphor" if i % 2 else "tree_slim", i * 1.7)
	for sp : Array in [[-169.6, -161.0, 213.2], [-152.6, -143.6, 213.2], [-135.6, -117.0, 213.2]]:   # a bed of shrubs under the front's windows
		var n := int((sp[1] - sp[0]) / 2.3)
		for i in n:
			street.part("hedge" if (i + int(sp[0])) % 4 else "bush", Transform3D(Basis(Vector3.UP, 0.05 * (i % 3 - 1)) * Basis.from_scale(Vector3(0.96, 0.62, 0.8)), Vector3(sp[0] + 1.2 + i * 2.35, G, sp[2])), Color.WHITE, 0.4)
		furn.solid_box("concrete", Vector3((sp[0] + sp[1]) * 0.5, G + 0.35, sp[2]), Vector3(sp[1] - sp[0], 0.7, 0.8))
	for i in 11:
		_parked.append([Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.2 + 0.08 * sin(i * 2.3)), Vector3(-114.6, G + 0.02, 226.0 + i * 0.82)), ["car_paint_white", "black_metal", "car_paint_red", "car_paint_silver", "car_paint_blue"][i % 5]])
	_yard()
	# On the roof: cooling plant, water tanks, the lift's machine room; the name's frame on the parapet.
	for x in [-160.0, -150.0]:
		rooms.put("roof_plant", Vector3(x, ROOF, 232.0), 0.0 if x < -155.0 else PI)
	for i in 3:
		street.part("tank", Transform3D(Basis(Vector3.UP, i * 0.7), Vector3(-139.0 + i * 2.2, ROOF, 238.0)), Color.WHITE, 0.4)
	shell.box("xs_tile_cream", Vector3(-120.4, ROOF + 1.6, 236.6), Vector3(8.0, 3.2, 12.0))
	deco.box("concrete", Vector3(-120.4, ROOF + 3.26, 236.6), Vector3(8.5, 0.12, 12.5))
	for i in 9:   # on the parapet, just behind the letters
		var x := -154.6 + i * 2.9
		furn.box("black_metal", Vector3(x, ROOF + 3.4, B.position.y + 0.05), Vector3(0.10, 4.4, 0.10))
		deco.tube("black_metal", Vector3(x, ROOF + 5.0, B.position.y + 0.05), Vector3(x, ROOF + 0.05, B.position.y + 2.4), 0.04, 5)
	for y in [1.75, 3.2, 5.5]:
		deco.box("black_metal", Vector3(-143.0, ROOF + y, B.position.y + 0.02), Vector3(23.8, 0.08, 0.08))


func _tree(at: Vector3, kind: String, turn: float) -> void:
	street.part(kind, Transform3D(Basis(Vector3.UP, turn * 1.7) * Basis.from_scale(Vector3.ONE * (0.9 + 0.2 * absf(sin(turn)))), at), Color.WHITE, 0.4)
	furn.solid_box("wood_dark", at + Vector3(0, 1.0, 0), Vector3(0.36, 2.0, 0.36))


## The staff's yard behind: cars in their bays, the oxygen tank in its cage, bins and what the wards threw out.
func _yard() -> void:
	for i in 14:
		street.mark("", Vector3(-172.0 + i * 2.9, G + 0.014, 274.0), 0.0, Color(0.72, 0.71, 0.66), Vector2(0.10, 5.0), 0.5)
	var cols := ["car_paint_white", "car_paint_silver", "car_paint_blue", "car_paint_white", "car_paint_red", "black_metal"]
	for i in [0, 1, 3, 4, 7, 9, 10]:
		VehicleModels.leave(self, furn, Transform3D(Basis(Vector3.UP, PI if i % 3 else 0.0), Vector3(-170.55 + i * 2.9, G, 274.0)), cols[i % 6])
	SceneGroups.build(self, &"hospital_yard", furn, func(_x: float, _z: float) -> float: return G)   # WP-253
	var tank := Vector3(-109.5, G, 256.0)
	street.part("oxygen_tank", Transform3D(Basis(Vector3.UP, -PI * 0.5), tank), Color.WHITE, 0.3)
	furn.solid_box("steel_brushed", tank + Vector3(0, 2.0, 0.7), Vector3(3.0, 4.0, 4.6))
	rooms.put("crates", Vector3(-140.0, G, 245.1), 0.0)
	rooms.put("gurney", Vector3(-146.5, G, 246.6), 1.1)
	for p : Array in [[-151.0, 245.4, 0.3], [-149.4, 245.9, 1.7], [-152.6, 245.2, 2.6]]:
		street.part("bags", Transform3D(Basis(Vector3.UP, p[2]), Vector3(p[0], G, p[1])), Color.WHITE, 0.4)
	for i in 12:
		if i % 6 != 5:
			street.part("hedge", Transform3D(Basis.IDENTITY, Vector3(-178.0 + i * 5.6, G, 283.6)), Color.WHITE, 0.4)
#endregion


#region Doors, props, signs, lights, markers
## The locked doors: the pharmacy (its key in the ER) and the X-ray room (locked from inside; WP-076 opens it).
func _doors() -> void:
	var key := ItemDatabase.get_item(&"key_hospital_pharmacy")
	var ph := InteriorKit.door(Vector3(-147.0, GF1, CORR.y + 0.1), 1.0, 2.2, 90.0, 0.0, _flat(Color(0.82, 0.84, 0.86)), true, key, "Locked. 藥局 PHARMACY: staff only. The ER keeps a key.")
	ph.name = "PharmacyDoor"
	geo.add_child(ph)
	doors["pharmacy"] = ph
	var xr := InteriorKit.door(Vector3(-164.5, GF1, 234.0), 1.2, 2.2, 90.0, 0.0, _flat(Color(0.5, 0.52, 0.55)), true, null, "Locked from the inside. A heavy lead-lined door.")
	xr.name = "XrayDoor"
	geo.add_child(xr)
	doors["xray"] = xr


func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.6
	return m


func _props() -> void:
	var l8 := level(TRIAL)
	props.append(_prop("CareHomeReport", Vector3(-128.0, l8 + 0.775, 241.4), "Read the report", &"a2_evidence_2",
		_read_report, "report", Vector3(0.3, 0.03, 0.22)))
	for k in STOREYS:
		if OPEN_FLOORS.has(k):
			continue
		props.append(_prop("FireDoor%dF" % (k + 1), Vector3((CORE_DOOR.x + CORE_DOOR.y) * 0.5, level(k) + 1.0, CORR.y + 0.32),
			"Try the fire door", &"hospital_fire_door", _jammed, "", Vector3(0.4, 0.15, 0.1)))


func _prop(prop_name: String, at: Vector3, text: String, target: StringName, action: Callable, look: String, size: Vector3) -> StaticBody3D:
	return StoryKit.prop(self, prop_name, global_transform * at, text, target, action, look, size)


## Evidence 2 (the bible's buried care-home report): a flag; WP-076 voices it.
func _read_report(pic) -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.set_flag("a2_evidence_2", true)
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, REPORT_TEXT)


func _jammed(pic) -> void:
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, JAMMED_TEXT)


func _signs() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SIGNAGE))
	if data == null:
		push_error("XinyiHospital: cannot read %s" % SIGNAGE)
		return
	for s in data["signs"]:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var n := XinyiSouthDressing._normal(s.faces)
		var w : float = s.width
		var key := "sign_" + String(s.id)
		var id := "hospital:" + String(s.id)
		match String(s.kind):
			"roof":
				detail.add_child(StreetKit.letters(s.zh, Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)), pos + n * 0.12 + Vector3(0, 1.45, 0)), 3.2, 0.3))
				detail.add_child(StreetKit.letters(s.en, Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)), pos + n * 0.12 + Vector3(0, -0.88, 0)), 0.80, 0.12, Color(0.70, 0.70, 0.67)))
				boards += 1
				continue
			"shop":
				street.hang(id, pos + Vector3(0, 0.12, 0), n, w)
				boards += 1
				continue
			"plate":
				rooms.board(id, pos, n, w, 0.55 if s.id in ["registration", "trial", "nurses"] else 0.0)
				boards += 1
				continue
		var col := Color(s.color[0], s.color[1], s.color[2])
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.6
		deco.set_material(key, m)
		match String(s.kind):
			"notice":
				deco.box(key, pos + n * 0.02, XinyiSouthDressing._oriented(n, w, w * 0.9, 0.01))
				_label(s.zh, pos + n * 0.04 + Vector3(0, w * 0.2, 0), n, 30, Color(0.1, 0.1, 0.1), w * 0.9)
				_label(s.en, pos + n * 0.04 + Vector3(0, -w * 0.18, 0), n, 20, Color(0.1, 0.1, 0.1), w * 0.9)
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


## No power: dim emergency lights in the open floors and on every landing.
func _lights() -> void:
	var spots := []
	for k in OPEN_FLOORS:
		var y := level(k) + 2.8
		var red : bool = k == TRIAL
		for x in [-160.0, -142.0, -127.0]:
			spots.append([Vector3(x, y, (CORR.x + CORR.y) * 0.5), red])
		spots.append([Vector3(-158.0, y, 220.0), red])
		spots.append([Vector3(-138.0, y, 220.0), red])
	for k in STOREYS:
		spots.append([Vector3((CX0 + CX1) * 0.5, level(k) + 2.6, (CORR.y + LZ) * 0.5 + 0.2), false])
	for i in spots.size():
		var l := OmniLight3D.new()
		l.name = "Emergency%d" % i
		l.light_color = Color(0.85, 0.2, 0.15) if spots[i][1] else Color(1.0, 0.7, 0.4)
		l.light_energy = 0.7
		l.omni_range = 9.0
		l.shadow_enabled = false
		l.position = spots[i][0]
		add_child(l)
		lights.append(l)
		if spots[i][1]:
			flicker.append(l)


## The ambush doors: shut, locked (a hint), outside the navigation region.
func _ambush_doors() -> void:
	for a in AMBUSHES:
		var x0 : float = a[1]
		var x1 : float = a[2]
		var y := level(a[3])
		var d := InteriorKit.door(Vector3(x0, y, CORR.y + 0.1), x1 - x0, 2.3, 90.0, 0.0, _flat(Color(0.7, 0.74, 0.76)), true, null, "It won't open. Something moves on the other side.")
		d.name = "AmbushDoor_" + String(a[0])
		add_child(d)
		var t : Vector2 = a[4]
		ambushes[a[0]] = {"door": d, "trigger": AABB(Vector3(t.x, y - 0.5, CORR.x), Vector3(t.y - t.x, 3.0, CORR.y - CORR.x)),
			"room": a[5], "y": y, "count": a[6], "variant": a[7], "fired": false, "spawned": []}


var dark := false        # WP-213: the generator has run dry

const WAVER_LOW := 0.28       ## the trial ward's lamps never go out ...
const WAVER_RATE := 0.9       ## ... and change by so much a second at most: they cut out up to twenty times a second and lit the whole corridor red and black (KI-100)
var _to := {}                 # lamp -> [the brightness it goes to, seconds until the next]


## The failing lamps of the trial ward, each at its own pace.
func _waver(delta: float) -> void:
	for l in flicker:
		var w : Array = _to.get(l, [l.light_energy, 0.0])
		w[1] -= delta
		if w[1] <= 0.0:
			w = [WAVER_LOW if randf() < 0.3 else randf_range(0.5, 0.8), randf_range(0.5, 1.6)]
		_to[l] = w
		l.light_energy = move_toward(l.light_energy, w[0], delta * WAVER_RATE)


## Darkness inside, the trial ward's flicker, the ambushes.
func _process(delta: float) -> void:
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	var q := p.global_position - Vector3(0, 1.0, 0) if p else Vector3(0, -1000, 0)
	var inside := q.x > XI0 and q.x < XI1 and q.z > ZI0 and q.z < ZI1 and q.y > GF1 - 0.6 and q.y < ROOF
	var u := 0.0
	if inside:
		u = TRIAL_DIM if dark or absf(q.y - level(TRIAL)) < 1.5 else INDOOR_DIM
	if absf(u - T101Lighting.indoor_dim) > 0.01:
		T101Lighting.indoor_dim = u
		var lighting := get_tree().get_first_node_in_group(&"environment_controller")
		if lighting and lighting.has_method("refresh_atmosphere"):
			lighting.refresh_atmosphere()
	_waver(delta)
	_poll -= delta
	if _poll > 0.0:
		return
	_poll = 0.2
	var mm := get_node_or_null(^"/root/MissionManager")
	for id in ambushes:
		var a : Dictionary = ambushes[id]
		if a.fired:
			continue
		if mm and mm.get_flag(String(id)):   # fired before this load: open, nobody inside
			_open_ambush_door(a, false)
			continue
		if p and !GameMode.is_free_roam() and (a.trigger as AABB).has_point(q + Vector3(0, 0.1, 0)):
			fire_ambush(id)


func _exit_tree() -> void:
	if T101Lighting.indoor_dim != 0.0:
		T101Lighting.indoor_dim = 0.0


## Bursts ambush [param id]: the door flies open, its infected rush the player. Once (a flag).
func fire_ambush(id: StringName) -> Array:
	var a : Dictionary = ambushes[id]
	if a.fired:
		return []
	_open_ambush_door(a, true)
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
			var t := (k + 0.5) / float(a.count)
			var want := Vector3(room.position.x + room.size.x * t, a.y, room.position.y + room.size.y * (0.3 + 0.4 * (k % 2)))
			var nav := NavigationServer3D.map_get_closest_point(map, want)
			var inf := pop.spawn_at(nav if nav.distance_to(want) < 2.0 else want)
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


func _open_ambush_door(a: Dictionary, loud: bool) -> void:
	a.fired = true
	var d = a.door
	d.is_locked = false
	if loud:
		d.open_door(null)
		var ns := get_node_or_null(^"/root/NoiseSystem")
		if ns:
			ns.emit_noise(d.global_position, 30.0, 1.0, NoiseEvent.Type.OTHER, self)
	else:
		d.rotation_degrees.y = d.open_rotation_deg
		d.is_open = true


## WP-076's choice, by how fast the player came: Jun alive, hiding in the X-ray room (the door stays locked
## until open_xray()), or gone: the room open and empty, his staff badge on the floor.
func place_jun(alive: bool) -> void:
	if jun_state != &"":
		return
	if alive:
		jun_state = &"alive"
		jun = StoryKit.npc(self, "Jun", "Jun", &"jun", JUN_SPOT, &"character.jun")
		jun.protected = true
	else:
		jun_state = &"gone"
		open_xray()
		jun_badge = ItemDatabase.spawn_pickup(&"jun_badge", 1, self, JUN_SPOT + Vector3(1.0, 0.05, -1.0))


## WP-213: the generator has run dry: the emergency lamps go out, on every floor.
func power_out() -> void:
	dark = true
	flicker.clear()
	_to.clear()
	for l in lights:
		l.visible = false


## The buttons by the dead lifts on 1F; [param action] is what looking at them does (Act2Director).
func place_lift_panel(action: Callable) -> void:
	if get_node_or_null(^"LiftPanel"):
		return
	StoryKit.prop(self, "LiftPanel", Vector3(-119.95, GF1 + 1.25, CORR.y - 0.06), "The lift's buttons", &"", action, "lift_call", Vector3(0.22, 0.4, 0.12), PI)


## Opens the X-ray room's lead door (Jun lets the player in, or it was forced long ago).
func open_xray() -> void:
	var d = doors["xray"]
	d.is_locked = false
	if !d.is_open:
		d.open_door(null)


func _markers() -> void:
	var l8 := level(TRIAL)
	for m in [["HospitalEntrance", Vector3(-157.0, G + 0.1, 210.0)],
			["HospitalLobby", Vector3(-160.0, GF1 + 0.1, 221.0)],
			["HospitalRadiology", Vector3(-158.0, GF1 + 0.1, 232.5)],
			["HospitalXray", Vector3(-167.0, GF1 + 0.1, 241.0)],
			["HospitalPharmacy", Vector3(-146.0, GF1 + 0.1, 236.0)],
			["HospitalTrialWard", Vector3(-150.0, l8 + 0.1, 229.0)],
			["HospitalRecords", Vector3(-129.0, l8 + 0.1, 237.0)],
			["HospitalTrialLab", Vector3(-160.0, l8 + 0.1, 233.0)]]:
		var mk := Marker3D.new()
		mk.name = m[0]
		mk.position = m[1]
		add_child(mk)
#endregion
