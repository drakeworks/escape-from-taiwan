class_name ZhongheSouth
extends Node3D
## WP-077 stage 3 (D-131): Zhonghe's south, along Zhulin Road from Yonghe town to the foot of Honglu Mountain
## (烘爐地).
## - Zhu-an Elementary School (竹安國小), west of the road: two wings of classrooms with open corridors (a
##   classroom and the nurse's room open), the platform (司令台) and the flagpole, the running track, a basketball
##   court, and the gym: the district's evacuation shelter (避難收容處所), fallen: cots, Red Cross crates, the
##   shelter's kitchen, its registration table, one door barricaded.
## - An-he Hospital (安和醫院), east of the road: the emergency entrance under its canopy, ambulances, a triage
##   tent, the car park; inside, the emergency hall (reception, waiting benches, four beds behind curtains) and
##   its pharmacy. Patients inside.
## - Nanshan Road (南山路) along the foot of the hill; the hillside settlement on three terraces joined by stairs
##   (houses, shacks, gardens, three houses open), railings along the edges; on the top terrace the Fude
##   Temple (福德宮), the giant Earth God (土地公) and a lookout over the basin.
## - The Honglu road tunnel under the hill: Zhulin Road runs into it and ends, 50 m in, at a burned bus and a
##   collapse. Crawlers in the dark.
## Built like YongheTown and ZhongheIndustrial: a child of the landing, its collision under the landing's
## navigation region ([member nav_root]); its infected zones join the landing's population. x east, ground y 0.

const G := 0.0
const AREA := Rect2(-296.0, -216.0, 236.0, 144.0)      # x -296..-60, z -216..-72
const ZHULIN := Rect2(-158.0, -156.0, 12.0, 85.8)      # Zhulin Road's asphalt, z -156..-70.2
const NANSHAN := Rect2(-296.0, -156.0, 138.0, 10.0)    # Nanshan Road, x -296..-158, z -156..-146
# The school.
const SCHOOL := Rect2(-296.0, -146.0, 132.0, 74.0)     # x -296..-164, z -146..-72
const SCHOOL_GATE := Vector2(-104.0, -96.0)            # in the fence on Zhulin Road (z)
const FENCE_X := -164.3
const WING_1 := Rect2(-296.0, -146.0, 12.0, 70.0)      # classrooms (solid), x -296..-284; corridor x -284..-282
const WING_2 := Rect2(-282.0, -146.0, 68.0, 12.0)      # x -282..-214, z -146..-134; corridor z -134..-132
const STOREY := 3.6
const GF := 3.6
const SCHOOL_H := 10.8
const ROOM_A := Rect2(-270.0, -146.0, 10.0, 12.0)      # a classroom (open)
const ROOM_B := Rect2(-258.0, -146.0, 10.0, 12.0)      # the nurse's room (open)
const DOOR_A := Vector2(-268.0, -266.2)
const DOOR_B := Vector2(-256.0, -254.2)
const PODIUM := Rect2(-281.0, -110.0, 5.0, 12.0)       # 司令台
const TRACK := Vector3(-241.0, G, -104.0)              # the track's centre: straights 18 m, ends r 22
const COURT := Rect2(-205.0, -100.0, 28.0, 15.0)
const GYM := Rect2(-204.0, -142.0, 34.0, 28.0)         # the shelter, x -204..-170, z -142..-114
const GYM_H := 8.0
const GYM_DOOR := Vector2(-196.0, -193.0)              # open (x)
const GYM_DOOR_SHUT := Vector2(-181.0, -178.0)         # barricaded
# The hospital.
const HOSP_LOT := Rect2(-140.0, -156.0, 80.0, 84.0)    # x -140..-60
const HOSP := Rect2(-132.0, -148.0, 56.0, 30.0)        # x -132..-76, z -148..-118
const HOSP_H := 20.0
const DRIVEWAY := Vector2(-100.0, -88.0)               # in the lot's wall on Zhulin Road (z)
const HALL := Rect2(-128.0, -132.0, 38.0, 14.0)        # the emergency hall, x -128..-90, z -132..-118
const HALL_H := 4.0
const ER_DOOR := Vector2(-108.0, -104.0)
const LOBBY_DOOR := Vector2(-124.0, -121.0)
const PHARMACY := Rect2(-96.0, -132.0, 6.0, 10.0)      # x -96..-90, z -132..-122
const PHARMACY_DOOR := Vector2(-94.0, -92.2)
const CANOPY := Rect2(-114.0, -118.0, 16.0, 8.0)
# The hill.
const T1 := Rect2(-296.0, -174.0, 132.0, 18.0)         # terraces: y 4, 8, 12
const T2 := Rect2(-296.0, -192.0, 132.0, 18.0)
const T3 := Rect2(-296.0, -216.0, 132.0, 24.0)
const HILL_X := -164.0                                 # the hill's mass east of the terraces, to x -60, y 16
const HILL_TOP := 16.0
const TUNNEL := Rect2(-159.0, -205.0, 14.0, 49.0)      # x -159..-145, z -205..-156
const TUNNEL_H := 7.0
## Stairs: [x0, x1, z where they start on the lower level, from y, to y]; they climb towards -z.
const STAIRS := [[-232.0, -228.0, -150.0, 0.0, 4.0], [-290.0, -286.0, -150.0, 0.0, 4.0], [-250.0, -246.0, -168.0, 4.0, 8.0],
	[-182.0, -178.0, -168.0, 4.0, 8.0], [-200.0, -196.0, -186.0, 8.0, 12.0]]
## Houses: [x0, x1, kind, storeys, facade]; T1's back against T2 (z -174), T2's against T3 (z -192); 7 m deep.
## Kinds: house (solid, brick or tile), shack (tin), open (one room, a door, loot), garden. All of one storey
## (平房): their roofs stay below the next terrace's edge, so the lanes and the lookout see over them.
const T1_HOUSES := [[-295.6, -288.0, "house", 1, "xs_tile_cream"], [-287.0, -280.0, "shack", 1, "corrugated_blue"],
	[-279.0, -271.0, "open", 1, "xs_plaster"], [-270.0, -262.0, "house", 1, "xs_tile_red"], [-261.0, -253.0, "garden", 0, ""],
	[-243.0, -235.0, "house", 1, "xs_mosaic"], [-234.0, -226.0, "open", 1, "xs_tile_cream"], [-225.0, -217.0, "shack", 1, "corrugated_red"],
	[-216.0, -206.0, "house", 1, "xs_plaster"], [-205.0, -197.0, "garden", 0, ""], [-196.0, -186.0, "house", 1, "xs_tile_cream"],
	[-175.0, -164.4, "house", 1, "xs_tile_red"]]
const T2_HOUSES := [[-295.6, -286.0, "house", 1, "xs_plaster"], [-285.0, -277.0, "shack", 1, "corrugated_grey"],
	[-276.0, -266.0, "house", 1, "xs_tile_cream"], [-265.0, -257.0, "open", 1, "xs_tile_red"], [-256.0, -248.0, "shack", 1, "corrugated_blue"],
	[-247.0, -237.0, "house", 1, "xs_mosaic"], [-236.0, -226.0, "garden", 0, ""], [-225.0, -215.0, "house", 1, "xs_tile_red"],
	[-214.0, -204.0, "shack", 1, "corrugated_red"], [-192.0, -182.0, "house", 1, "xs_plaster"], [-181.0, -171.0, "shack", 1, "corrugated_grey"],
	[-170.0, -164.4, "garden", 0, ""]]
const FUDE := Rect2(-282.0, -212.0, 16.0, 10.0)        # the Fude Temple on T3, open to the north
const STATUE := Vector3(-236.0, 12.0, -206.0)          # the giant Earth God, facing north
const LOOKOUT := Rect2(-192.0, -200.0, 8.0, 6.0)
const SIGNAGE := "res://game/world/regions/new_taipei/south/south_signage.json"
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const DETAIL_RANGE := 400.0

## Infected zones: [id, rect, level (y), count, respawn, variant].
const SPAWN_ZONES := [
	[&"zs_zhulin", Rect2(-157.0, -146.0, 10.0, 70.0), 0.0, 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"zs_er", Rect2(-126.0, -129.0, 28.0, 5.0), 0.0, 4, InfectedSpawnZone.Respawn.NEVER, "patient"],
	[&"zs_forecourt", Rect2(-128.0, -108.0, 40.0, 20.0), 0.0, 2, InfectedSpawnZone.Respawn.AFTER_TIME, "patient"],
	[&"zs_shelter", Rect2(-198.0, -134.0, 22.0, 12.0), 0.0, 4, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"zs_field", Rect2(-262.0, -122.0, 40.0, 36.0), 0.0, 2, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"zs_tunnel", Rect2(-157.0, -196.0, 10.0, 34.0), 0.0, 4, InfectedSpawnZone.Respawn.NEVER, "crawler"],
	[&"zs_terrace_1", Rect2(-290.0, -165.0, 120.0, 6.0), 4.0, 2, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"zs_terrace_2", Rect2(-290.0, -183.0, 120.0, 6.0), 8.0, 2, InfectedSpawnZone.Respawn.NEVER, "runner"],
]

## Points of interest: [id, label, player position, look at].
const POIS := [
	["zs_school_gate", "Zhonghe – Zhu-an Elementary School, the gate", Vector3(-160.0, 1.0, -100.0), Vector3(-190.0, 1.0, -100.0)],
	["zs_classroom", "Zhu-an Elementary – the classrooms' corridor", Vector3(-267.0, 1.0, -132.8), Vector3(-266.0, 1.0, -140.0)],
	["zs_shelter", "Zhu-an Elementary – the evacuation shelter (the gym)", Vector3(-194.5, 1.0, -110.0), Vector3(-194.5, 1.0, -125.0)],
	["zs_hospital", "Zhonghe – An-he Hospital, the emergency entrance", Vector3(-120.0, 1.0, -96.0), Vector3(-106.0, 3.0, -118.0)],
	["zs_er", "An-he Hospital – the emergency hall", Vector3(-110.0, 1.0, -120.5), Vector3(-104.0, 1.0, -128.0)],
	["zs_tunnel", "Zhonghe – the Honglu tunnel", Vector3(-152.0, 1.0, -150.0), Vector3(-152.0, 2.0, -180.0)],
	["zs_nanshan_rd", "Zhonghe – Nanshan Rd, the foot of Honglu Mountain", Vector3(-200.0, 1.0, -151.0), Vector3(-260.0, 4.0, -156.0)],
	["zs_settlement", "Honglu Mountain – the hillside settlement", Vector3(-240.0, 5.0, -160.0), Vector3(-200.0, 5.0, -165.0)],
	["zs_earth_god", "Honglu Mountain – the Earth God and the Fude Temple", Vector3(-236.0, 13.0, -194.0), Vector3(-236.0, 18.0, -206.0)],
	["zs_lookout", "Honglu Mountain – the lookout", Vector3(-188.0, 13.0, -196.0), Vector3(-200.0, 6.0, -120.0)],
]

## Loot: [id, prefab, position, facing, table, label].
const CONTAINERS := [
	["zhonghe_s/teacher_desk", "drawer_unit", Vector3(-269.4, G, -137.2), Vector3(1, 0, 0), "office_desk", "Teacher's desk"],
	["zhonghe_s/nurse_cabinet", "cabinet", Vector3(-257.4, G, -144.6), Vector3(1, 0, 0), "medicine_cabinet", "School nurse's cabinet"],
	["zhonghe_s/shelter_crate_0", "cabinet", Vector3(-201.5, G, -136.0), Vector3(1, 0, 0), "clinic_storage", "Red Cross crate"],
	["zhonghe_s/shelter_crate_1", "cabinet", Vector3(-172.5, G, -136.0), Vector3(-1, 0, 0), "clinic_storage", "Red Cross crate"],
	["zhonghe_s/shelter_food", "bag", Vector3(-201.6, G, -127.0), Vector3(1, 0, 0), "snacks", "Relief food box"],
	["zhonghe_s/shelter_kitchen", "cabinet", Vector3(-201.6, G, -119.0), Vector3(1, 0, 0), "kitchen", "Shelter kitchen"],
	["zhonghe_s/shelter_desk", "drawer_unit", Vector3(-189.0, G, -117.4), Vector3(0, 0, 1), "store_counter", "Registration table"],
	["zhonghe_s/pharmacy_0", "shelf", Vector3(-95.3, G, -129.5), Vector3(1, 0, 0), "pharmacy_shelf", "Pharmacy shelf"],
	["zhonghe_s/pharmacy_1", "shelf", Vector3(-90.7, G, -129.5), Vector3(-1, 0, 0), "pharmacy_shelf", "Pharmacy shelf"],
	["zhonghe_s/pharmacy_cabinet", "cabinet", Vector3(-93.0, G, -131.3), Vector3(0, 0, 1), "medicine_cabinet", "Dispensary cabinet", [&"syringe_sense", &"formula_hive_sense", &"serum_sample"]],   # WP-108: Hive Sense
	["zhonghe_s/er_closet", "cabinet", Vector3(-127.3, G, -130.8), Vector3(1, 0, 0), "clinic_storage", "Supply closet"],
	["zhonghe_s/reception", "drawer_unit", Vector3(-121.6, G, -122.0), Vector3(0, 0, -1), "store_counter", "Reception drawer"],
	["zhonghe_s/house_0", "cabinet", Vector3(-271.8, 4.0, -173.3), Vector3(0, 0, 1), "apartment_bedroom", "Wardrobe"],
	["zhonghe_s/house_1", "cabinet", Vector3(-226.8, 4.0, -173.3), Vector3(0, 0, 1), "kitchen", "Kitchen cupboard"],
	["zhonghe_s/house_2", "cabinet", Vector3(-257.8, 8.0, -191.3), Vector3(0, 0, 1), "gang_stash", "Someone's stash"],
	["zhonghe_s/fude_drawer", "drawer_unit", Vector3(-270.0, 12.0, -210.6), Vector3(0, 0, 1), "store_counter", "Offering table drawer"],
	["zhonghe_s/tunnel_cabinet", "cabinet", Vector3(-158.4, G, -176.0), Vector3(1, 0, 0), "mrt_maintenance", "Tunnel maintenance cabinet"],
]

var nav_root : Node3D
var geo : Node3D
var detail : Node3D
var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var street : StreetKit             # windows, doors, trees, furniture, temples, signs (WP-208)
var containers : Array[LootContainer] = []
var zones : Array[InfectedSpawnZone] = []
var labels : Array[Label3D] = []
var lights : Array[OmniLight3D] = []
var houses := 0
var cots := 0
var desks := 0
var trees := 0
var boards := 0
var _loot : Array = []   # the cars' boots: [id, prefab, position, facing, table, label]


func _ready() -> void:
	name = "ZhongheSouth"
	add_to_group(&"zhonghe_south")
	var mats := ["concrete", "concrete_dark", "terrazzo", "white_paint", "steel_brushed", "black_metal", "glass_clear", "wood_light",
		"wood_dark", "xs_tile_red", "xs_tile_cream", "xs_mosaic", "xs_plaster", "corrugated_red", "corrugated_blue", "corrugated_grey",
		"paving", "paving_dark", "parking_floor", "car_paint_red", "car_paint_white", "car_paint_blue", "car_paint_silver",
		"yellow_paint", "rubber", "cloth_mid", "fabric_red", "fabric_dark", "stone_grey", "granite_dark", "ornament_gold",
		"ornament_bronze", "bark", "emissive_amber"]
	T101Materials.apply(shell, mats)
	T101Materials.apply(furn, mats)
	deco.collide = false
	T101Materials.apply(deco, mats + ["asphalt", "road_marking", "road_marking_yellow", "neighbour_glass_silver", "car_glass", "foliage", "foliage_dark"])
	for t in [["temple_red", Color(0.6, 0.09, 0.06)], ["tile_orange", Color(0.86, 0.46, 0.14)], ["tile_green", Color(0.18, 0.42, 0.28)],
			["track_red", Color(0.62, 0.22, 0.16)], ["field_green", Color(0.28, 0.5, 0.25)], ["court_blue", Color(0.2, 0.38, 0.55)],
			["blackboard", Color(0.12, 0.25, 0.18)], ["school_cream", Color(0.86, 0.8, 0.66)], ["school_trim", Color(0.55, 0.22, 0.15)],
			["hospital_white", Color(0.88, 0.89, 0.9)], ["hospital_green", Color(0.2, 0.55, 0.45)], ["curtain", Color(0.55, 0.72, 0.75)],
			["tent_white", Color(0.92, 0.92, 0.88)], ["retaining", Color(0.58, 0.57, 0.53)], ["moss", Color(0.3, 0.38, 0.2)],
			["robe_red", Color(0.7, 0.12, 0.08)], ["robe_gold", Color(0.85, 0.65, 0.2)], ["beard", Color(0.92, 0.92, 0.9)],
			["hat_black", Color(0.08, 0.08, 0.1)], ["soil", Color(0.35, 0.26, 0.18)], ["cabbage", Color(0.45, 0.7, 0.3)],
			["sign_green", Color(0.1, 0.6, 0.3)], ["scorched", Color(0.12, 0.1, 0.09)], ["tunnel_tile", Color(0.8, 0.8, 0.76)],
			["pot", Color(0.55, 0.3, 0.2)], ["flag_blue", Color(0.1, 0.15, 0.55)], ["joss_gold", Color(0.85, 0.68, 0.25)]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.roughness = 0.8
		for k in [shell, furn, deco]:
			k.set_material(t[0], m)
	# The school's grounds (WP-221: they were three flat colours): old rubber, a lawn, painted concrete.
	deco.set_material("track_red", SurfaceTextures.standard("Concrete034", 2.3, Color(0.86, 0.30, 0.20)))
	deco.set_material("court_blue", SurfaceTextures.standard("Concrete034", 2.9, Color(0.26, 0.46, 0.66)))
	deco.set_material("field_green", StreetKit.ground_material("grass", 0.38))
	var lantern := StandardMaterial3D.new()
	lantern.albedo_color = Color(0.85, 0.12, 0.08)
	lantern.emission_enabled = true
	lantern.emission = Color(0.9, 0.2, 0.08)
	lantern.emission_energy_multiplier = 0.6
	deco.set_material("lantern", lantern)
	var exit_sign := StandardMaterial3D.new()
	exit_sign.albedo_color = Color(0.1, 0.7, 0.3)
	exit_sign.emission_enabled = true
	exit_sign.emission = Color(0.1, 0.8, 0.3)
	exit_sign.emission_energy_multiplier = 1.2
	deco.set_material("exit_green", exit_sign)
	StreetKit.clothe([shell, furn, deco], STOREY, STOREY, G, {"school_cream": "school", "school_trim": "school_red", "hospital_white": "clinic", "hospital_green": "green_mosaic", "retaining": "stone"})
	street = StreetKit.new(furn, 79)
	street.plates = "zh"
	street.ground = G
	street.gf = GF
	street.st = 3.0
	street.use_storeys()
	street.lit_share = 0.3
	street.homes_lit = 0.05
	street.lanterns_lit = 0.7
	geo = Node3D.new()
	geo.name = "SouthGeometry"
	(nav_root if nav_root else self).add_child(geo)
	detail = Node3D.new()
	detail.name = "Detail"
	add_child(detail)
	_ground()
	_school()
	_track()
	_shelter()
	_hospital()
	_hill()
	_settlement()
	_summit()
	_tunnel()
	_edges()
	_signs()
	shell.build_into(geo, "Shell", true, 1)
	furn.build_into(geo, "Furniture", true, 1)
	deco.build_into(detail, "Detail", false)
	street.build_into(self, "Street")
	VisibilityLimiter.attach(detail, DETAIL_RANGE)
	for c in CONTAINERS + _loot:
		var g : Array[StringName] = []
		if c.size() > 6:
			g.assign(c[6])
		containers.append(InteriorKit.container(geo, c[1], c[2], c[3], c[0], load("res://game/items/loot_tables/%s.tres" % c[4]), c[5], g))


func add_zones_to(pop: Node) -> void:
	for z in SPAWN_ZONES:
		var zone := InfectedSpawnZone.new()
		zone.name = String(z[0])
		zone.zone_id = z[0]
		var r : Rect2 = z[1]
		var y : float = z[2]
		zone.size = Vector3(r.size.x, 3.0, r.size.y)
		zone.max_count = z[3]
		zone.respawn = z[4]
		if z[5] != "":
			zone.settings = load("res://game/characters/infected/variants/%s.tres" % z[5])
		pop.add_child(zone)
		zone.global_position = Vector3(r.get_center().x, y + 1.5, r.get_center().y)
		zones.append(zone)


static func pois() -> Array[Dictionary]:
	var list : Array[Dictionary] = []
	for p in POIS:
		list.append({"id": p[0], "label": p[1], "pos": p[2], "look": p[3], "keys": []})
	return list


## The terrace level (y) at a point: 0 off the hill, 4, 8 or 12 on the terraces.
static func level_at(p: Vector3) -> float:
	var q := Vector2(p.x, p.z)
	if T3.has_point(q):
		return 12.0
	if T2.has_point(q):
		return 8.0
	if T1.has_point(q):
		return 4.0
	return 0.0


static func _rand(p: Vector3, salt: int) -> float:
	var h := hash(Vector3i(roundi(p.x * 10.0), roundi(p.y * 10.0), roundi(p.z * 10.0)) + Vector3i(salt * 7919, salt, 0))
	return float(absi(h) % 10007) / 10007.0


func _box(kit: MeshKit, mat: String, r: Rect2, y0: float, y1: float) -> void:
	kit.box(mat, Vector3(r.get_center().x, (y0 + y1) * 0.5, r.get_center().y), Vector3(r.size.x, y1 - y0, r.size.y))


#region Ground and roads
func _ground() -> void:
	_box(shell, "paving", AREA, G - 0.3, G)
	for r in [ZHULIN, NANSHAN]:
		deco.box("asphalt", Vector3(r.get_center().x, G + 0.006, r.get_center().y), Vector3(r.size.x, 0.012, r.size.y))
	street.road(ZHULIN, G + 0.018, true)
	street.road(NANSHAN, G + 0.018)
	street.mark("慢", Vector3(-155.0, G + 0.018, -92.0), PI, Color(0.80, 0.79, 0.74))
	street.mark("慢", Vector3(-149.4, G + 0.018, -118.0), 0.0, Color(0.80, 0.79, 0.74))
	var west := []
	var east := []
	for k in 4:   # power poles down Zhulin Road, the lamps on them
		west.append(Vector3(-159.0, G, -78.0 - k * 20.0))
		east.append(Vector3(-144.9, G, -84.0 - k * 20.0))
		street._light(Vector3(-157.4, 5.6, -78.0 - k * 20.0), Color(1.0, 0.86, 0.62), 13.0, 1.6)
		street._light(Vector3(-146.5, 5.6, -84.0 - k * 20.0), Color(1.0, 0.86, 0.62), 13.0, 1.6)
	street.side_line(west, Vector3(1, 0, 0))
	street.side_line(east, Vector3(-1, 0, 0))
	# (along the school's two wings they stand outside its wall, not in the classrooms: WP-224)
	street.side_line([Vector3(-286.0, G, -146.3), Vector3(-262.0, G, -146.3), Vector3(-238.5, G, -146.3), Vector3(-212.0, G, -145.4), Vector3(-188.0, G, -145.4), Vector3(-168.5, G, -145.4)], Vector3(0, 0, -1))
	_car(Vector3(-151.0, G, -110.0), 1.5, "car_paint_white", "")
	_car(Vector3(-155.0, G, -138.0), 1.75, "car_paint_red", "")
	furn.box("steel_brushed", Vector3(-162.6, 1.6, -144.6), Vector3(0.1, 3.2, 0.1))   # the street-name pole
#endregion


#region The school
func _school() -> void:
	# The fence on Zhulin Road (a low wall and railings), the gate, its arch (the sign).
	for seg in [[SCHOOL.position.y + 0.2, SCHOOL_GATE.x], [SCHOOL_GATE.y, SCHOOL.end.y]]:
		var zc : float = (seg[0] + seg[1]) * 0.5
		var len : float = seg[1] - seg[0]
		shell.box("school_cream", Vector3(FENCE_X, 0.4, zc), Vector3(0.4, 0.8, len))
		furn.box("black_metal", Vector3(FENCE_X, 1.5, zc), Vector3(0.05, 1.4, len))
		for k in int(len / 0.25):
			deco.box("black_metal", Vector3(FENCE_X + 0.05, 1.5, seg[0] + k * 0.25), Vector3(0.03, 1.4, 0.03))
	for z in [SCHOOL_GATE.x - 0.3, SCHOOL_GATE.y + 0.3]:
		furn.box("school_trim", Vector3(FENCE_X, 2.2, z), Vector3(0.6, 4.4, 0.6))
	deco.box("school_trim", Vector3(FENCE_X, 3.9, (SCHOOL_GATE.x + SCHOOL_GATE.y) * 0.5), Vector3(0.4, 0.9, SCHOOL_GATE.y - SCHOOL_GATE.x + 1.2))
	shell.box("school_cream", Vector3((WING_2.end.x + FENCE_X) * 0.5, 1.1, SCHOOL.position.y + 0.2), Vector3(FENCE_X - WING_2.end.x, 2.2, 0.4))   # the south wall
	# Wing 1 (west), the corner core, wing 2 (south): three storeys of classrooms, a parapet.
	_box(shell, "school_cream", WING_1, G, SCHOOL_H)
	_box(shell, "school_cream", Rect2(WING_1.end.x, WING_2.position.y, 2.0, WING_2.size.y), G, SCHOOL_H)
	_box(shell, "school_cream", Rect2(WING_2.position.x, WING_2.position.y, WING_2.size.x, WING_2.size.y), STOREY, SCHOOL_H)
	for seg in [[WING_2.position.x, ROOM_A.position.x], [ROOM_A.end.x, ROOM_B.position.x], [ROOM_B.end.x, WING_2.end.x]]:
		_box(shell, "school_cream", Rect2(seg[0], WING_2.position.y, seg[1] - seg[0], WING_2.size.y), G, STOREY)
	for r in [WING_1.grow_individual(0, 0, 2.0, 0), WING_2.grow_individual(2.0, 0, 0, 2.0)]:
		_box(deco, "school_trim", Rect2(r.position.x - 0.1, r.position.y - 0.1, r.size.x + 0.2, r.size.y + 0.2), SCHOOL_H, SCHOOL_H + 0.9)
	# The open corridors: slabs above each storey, columns, railings; doors and windows along the inner walls.
	for st in 3:
		var y := STOREY * (st + 1)
		deco.box("concrete", Vector3(WING_1.end.x + 1.0, y - 0.12, (WING_1.position.y + 12.0 + WING_1.end.y) * 0.5), Vector3(2.0, 0.25, WING_1.size.y - 12.0))
		deco.box("concrete", Vector3(WING_2.get_center().x, y - 0.12, WING_2.end.y + 1.0), Vector3(WING_2.size.x, 0.25, 2.0))
		if st < 2:
			deco.box("school_trim", Vector3(WING_1.end.x + 1.94, y + 0.5, (WING_1.position.y + 14.0 + WING_1.end.y) * 0.5), Vector3(0.1, 1.0, WING_1.size.y - 14.0))
			deco.box("school_trim", Vector3(WING_2.get_center().x + 1.0, y + 0.5, WING_2.end.y + 1.94), Vector3(WING_2.size.x - 2.0, 1.0, 0.1))
		for k in int((WING_1.size.y - 12.0) / 6.0):
			var z := WING_1.end.y - 3.0 - k * 6.0
			_class_front(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(WING_1.end.x + 0.02, STOREY * st, z)), -2.55)
		for k in int(WING_2.size.x / 6.0):
			var x := WING_2.position.x + 3.0 + k * 6.0
			if st == 0 and ((x > ROOM_A.position.x and x < ROOM_A.end.x) or (x > ROOM_B.position.x and x < ROOM_B.end.x)):
				continue
			_class_front(Transform3D(Basis.IDENTITY, Vector3(x, STOREY * st, WING_2.end.y + 0.02)), 2.55)
	var z := WING_1.end.y - 0.3
	while z > WING_2.end.y + 1.0:
		furn.box("school_cream", Vector3(WING_1.end.x + 1.8, SCHOOL_H * 0.5, z), Vector3(0.35, SCHOOL_H, 0.35))
		z -= 4.0
	var x := WING_2.position.x + 4.0
	while x < WING_2.end.x:
		furn.box("school_cream", Vector3(x, SCHOOL_H * 0.5, WING_2.end.y + 1.8), Vector3(0.35, SCHOOL_H, 0.35))
		x += 4.0
	deco.box("terrazzo", Vector3(WING_1.end.x + 1.0, G + 0.006, (WING_2.end.y + WING_1.end.y) * 0.5), Vector3(2.0, 0.012, WING_1.end.y - WING_2.end.y))
	deco.box("terrazzo", Vector3(WING_2.get_center().x + 1.0, G + 0.006, WING_2.end.y + 1.0), Vector3(WING_2.size.x - 2.0, 0.012, 2.0))
	street.gable(StreetKit.along_x(WING_2.position.x - 14.0, WING_2.end.x, WING_2.position.y, -1.0), WING_2.size.x + 14.0, SCHOOL_H, "", "school")   # its back, on Nanshan Road
	_classroom()
	_nurse_room()
	# The platform (司令台) facing the field, its roof; the flagpole and the flag.
	_box(shell, "concrete", PODIUM, G, 1.2)
	for z2 in [PODIUM.position.y + 0.3, PODIUM.end.y - 0.3]:
		furn.box("school_trim", Vector3(PODIUM.position.x + 0.3, 2.6, z2), Vector3(0.3, 2.8, 0.3))
		furn.box("school_trim", Vector3(PODIUM.end.x - 0.3, 2.6, z2), Vector3(0.3, 2.8, 0.3))
	deco.box("school_trim", Vector3(PODIUM.get_center().x, 4.1, PODIUM.get_center().y), Vector3(PODIUM.size.x + 1.0, 0.25, PODIUM.size.y + 1.0))
	furn.cylinder("steel_brushed", Vector3(-273.0, G, -104.0), 0.08, 0.06, 12.0, 8)
	deco.box("fabric_red", Vector3(-273.0, 11.2, -105.0), Vector3(0.02, 1.2, 1.8))
	deco.box("flag_blue", Vector3(-273.02, 11.5, -105.45), Vector3(0.02, 0.6, 0.9))
	deco.sphere("white_paint", Vector3(-273.04, 11.5, -105.45), 0.15, 4, 8)
	# The basketball court and its hoops.
	deco.box("court_blue", Vector3(COURT.get_center().x, G + 0.006, COURT.get_center().y), Vector3(COURT.size.x, 0.012, COURT.size.y))
	deco.box("white_paint", Vector3(COURT.get_center().x, G + 0.016, COURT.get_center().y), Vector3(0.08, 0.006, COURT.size.y))
	for s in [-1.0, 1.0]:
		var hx : float = COURT.get_center().x + s * (COURT.size.x * 0.5 + 0.2)
		furn.solid_box("steel_brushed", Vector3(hx, 1.6, COURT.get_center().y), Vector3(0.3, 3.2, 0.3))
		street.part("hoop", Transform3D(Basis(Vector3.UP, -PI * 0.5 * s), Vector3(hx, G, COURT.get_center().y)), Color.WHITE, 0.5)
	for k in 7:   # trees along the fence and the field, benches in their shade
		var tp := Vector3(-168.6, G, -82.0 - k * 2.0 if k < 3 else -106.0 - (k - 3) * 9.0)
		if k in [0, 3]:   # (the fifth stood against the gym, its crown inside)
			_tree(tp, 0.95 + 0.05 * k)
	for tp : Vector3 in [Vector3(-208.0, G, -80.0), Vector3(-222.0, G, -76.5), Vector3(-262.0, G, -76.5), Vector3(-276.5, G, -84.0), Vector3(-209.0, G, -112.0)]:
		_tree(tp, 1.05)
		street.part("park_bench", Transform3D(Basis(Vector3.UP, atan2(TRACK.x - tp.x, TRACK.z - tp.z)), tp + (Vector3(TRACK.x, G, TRACK.z) - tp).normalized() * 1.6), Color.WHITE, 0.4)
	_light(Vector3(-240.0, 7.0, -118.0), Color(1.0, 0.9, 0.75), 0.8, 18.0)


## Classroom A: the door off the corridor, the blackboard, the teacher's desk, thirty desks and chairs.
func _class_front(at: Transform3D, door: float) -> void:   # a classroom's windows and door on its corridor; door: along the wall
	street._pane("win_strip" if absi(int(at.origin.x + at.origin.z)) % 3 else "win_strip_b", at * Transform3D(Basis.from_scale(Vector3(1.36, 0.88, 1.0)), Vector3(0, 0.98, 0.06)), 0.4)
	street.part("class_door", at * Transform3D(Basis.IDENTITY, Vector3(door, 0.02, 0.0)), Color(0.55, 0.52, 0.45), 0.4)


func _classroom() -> void:
	_room_walls(ROOM_A, DOOR_A)
	var r := ROOM_A
	deco.box("blackboard", Vector3(r.position.x + 0.0135, 1.7, r.get_center().y), Vector3(0.013, 1.2, 5.0))
	deco.box("wood_dark", Vector3(r.position.x + 0.02, 1.05, r.get_center().y), Vector3(0.06, 0.05, 5.0))
	furn.solid_box("wood_dark", Vector3(-268.2, 0.38, -140.0), Vector3(0.7, 0.76, 1.4))   # the teacher's desk
	street.part("desk", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.9, 1, 0.9)), Vector3(-268.2, G + 0.01, -140.0)), Color.WHITE, -0.3)
	for cx in [-265.8, -264.2, -262.6, -261.0]:
		for rz in [-143.6, -142.2, -140.8, -139.4, -138.0, -136.6]:
			if _rand(Vector3(cx, 0, rz), 7) < 0.12:
				continue   # a desk shoved away
			furn.solid_box("wood_light", Vector3(cx, 0.36, rz), Vector3(0.45, 0.72, 0.6))
			street.part("school_desk", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.12 * (_rand(Vector3(cx, 1, rz), 8) - 0.5)), Vector3(cx + 0.10, G + 0.01, rz)), Color.WHITE, -0.3)
			desks += 1
	for z in [-1.4, 1.4]:   # notice boards along the back
		street.part("noticeboard", Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis.from_scale(Vector3(1.4, 1.0, 1.0)), Vector3(r.end.x - 0.03, 1.75, r.get_center().y + z)), Color.WHITE, -0.4)
	_light(Vector3(r.get_center().x, 3.0, r.get_center().y), Color(0.85, 0.9, 1.0), 0.5, 9.0)   # daylight from the windows, filled in


## The nurse's room: a cot, a desk, the medicine cabinet (loot).
func _nurse_room() -> void:
	_room_walls(ROOM_B, DOOR_B)
	furn.solid_box("white_paint", Vector3(-250.5, 0.3, -142.0), Vector3(0.9, 0.6, 1.9))
	street.part("bed_ward", Transform3D(Basis.IDENTITY, Vector3(-250.5, G + 0.01, -142.0)), Color.WHITE, 0.2)
	street.part("shelf_clinic", Transform3D(Basis.IDENTITY, Vector3(-254.4, G, -145.55)), Color.WHITE, -0.2)
	street.part("curtain_ward", Transform3D(Basis.IDENTITY, Vector3(-250.0, G, -140.6)), Color.WHITE, -0.3)
	street.part("med_cart", Transform3D(Basis(Vector3.UP, 0.3), Vector3(-252.6, G + 0.01, -143.6)), Color.WHITE, -0.3)
	furn.solid_box("steel_brushed", Vector3(-252.6, 0.5, -143.6), Vector3(0.9, 1.0, 0.5), Basis(Vector3.UP, 0.3))
	street.part("calendar", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-257.97, 1.7, -142.4)), Color.WHITE, -0.2)
	furn.solid_box("wood_light", Vector3(-252.0, 0.38, -138.0), Vector3(1.2, 0.76, 0.7))
	street.part("desk", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(0.78, 1, 0.9)), Vector3(-252.0, G + 0.01, -138.0)), Color.WHITE, -0.3)
	deco.box("fabric_red", Vector3(-257.98, 1.8, -140.0), Vector3(0.02, 0.6, 0.6))   # the red cross box on the wall
	deco.box("white_paint", Vector3(-257.97, 1.8, -140.0), Vector3(0.02, 0.16, 0.45))
	deco.box("white_paint", Vector3(-257.97, 1.8, -140.0), Vector3(0.02, 0.45, 0.16))


## A ground-floor room of wing 2: its back wall (the wing's outer wall), the front on the corridor with its
## door and windows; the side walls are the wing's solid parts. Terrazzo floor; the next storey is its ceiling.
func _room_walls(r: Rect2, door: Vector2) -> void:
	_box(shell, "school_cream", Rect2(r.position.x, r.position.y, r.size.x, 0.2), G, STOREY)
	for seg in [[r.position.x, door.x], [door.y, r.end.x]]:
		_box(shell, "school_cream", Rect2(seg[0], r.end.y - 0.2, seg[1] - seg[0], 0.2), G, STOREY)
	_box(shell, "school_cream", Rect2(door.x, r.end.y - 0.2, door.y - door.x, 0.2), 2.4, STOREY)
	var ww := maxf(r.end.x - door.y - 1.6, 1.0)
	for turned : float in [0.0, PI]:   # seen from both sides
		street.part("win_strip", Transform3D(Basis(Vector3.UP, turned) * Basis.from_scale(Vector3(ww / 2.6, 0.80, 1.0)), Vector3((door.y + r.end.x) * 0.5 + 0.5, 1.30, r.end.y + (0.10 if turned == 0.0 else -0.30))), Color.WHITE, 0.4)
	deco.box("terrazzo", Vector3(r.get_center().x, G + 0.006, r.get_center().y), Vector3(r.size.x - 0.2, 0.012, r.size.y - 0.4))
	deco.set_material("school_wall", StreetKit.wall_material("indoor_school", G, STOREY, G))
	StreetKit.line_room(deco, "school_wall", Rect2(r.position.x, r.position.y + 0.2, r.size.x, r.size.y - 0.4), G, STOREY, [["s", door.x, door.y, G, 2.4]])
	for sx in [-2.4, 2.4]:   # tube lights, a fan on the wall
		for z in [3.0, 6.0, 9.0]:
			street.part("troffer", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(1.0, 1.0, 0.5)), Vector3(r.get_center().x + sx, STOREY - 0.02, r.position.y + z)), Color.WHITE, -0.4)
	street.part("fan_wall", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(r.end.x - 0.01, 2.6, r.position.y + 5.0)), Color.WHITE, -0.4)


## The running track (red, round ends), the infield, the lane lines.
func _track() -> void:
	var c := TRACK
	deco.box("track_red", c + Vector3(0, 0.006, 0), Vector3(18.0, 0.012, 44.0))
	deco.box("field_green", c + Vector3(0, 0.016, 0), Vector3(18.0, 0.012, 32.0))
	street.lawn(Rect2(c.x - 9.0, c.z - 16.0, 18.0, 32.0), c.y + 0.02, [], 0.36)
	for s in [-1.0, 1.0]:
		var e := c + Vector3(s * 9.0, 0, 0)
		deco.cylinder("track_red", e + Vector3(0, 0.0, 0), 22.0, 22.0, 0.011, 40)
		deco.cylinder("field_green", e + Vector3(0, 0.01, 0), 16.0, 16.0, 0.011, 40)
	for k in 5:                    # the lanes' lines, straight and round both ends, worn where the runners cut in (WP-221)
		var q := 16.25 + k * 1.37
		for s in [-1.0, 1.0]:
			for i in 3:
				street.mark("", c + Vector3(-6.0 + i * 6.0, 0.030, s * q), PI * 0.5, Color(0.88, 0.87, 0.82), Vector2(0.06, 6.02), 0.78)
			var n := 26
			for i in n:
				var t := PI * (i + 0.5) / n - PI * 0.5
				street.mark("", c + Vector3(s * (9.0 + cos(t) * q), 0.030, sin(t) * q), -s * t, Color(0.88, 0.87, 0.82), Vector2(0.06, PI * q / n + 0.03), 0.78)
	for k in 4:                    # the start of the hundred metres: numbers would be there; a line and the boxes
		street.mark("", c + Vector3(-7.0, 0.031, 16.9 + k * 1.37), 0.0, Color(0.88, 0.87, 0.82), Vector2(0.08, 1.3), 0.8)
	for s in [-1.0, 1.0]:          # goals of steel pipe on the infield
		for z in [-1.8, 1.8]:
			furn.box("steel_brushed", c + Vector3(s * 21.5, 1.05, z), Vector3(0.09, 2.1, 0.09))
		deco.box("steel_brushed", c + Vector3(s * 21.5, 2.12, 0.0), Vector3(0.09, 0.09, 3.7))


## The gym, the district's evacuation shelter: walls, a curved roof in three slopes, two doors (one barricaded
## with tables), the stage, rows of cots, Red Cross crates, the kitchen, the registration table.
func _shelter() -> void:
	var g := GYM
	var h := GYM_H
	for seg in [[g.position.x, GYM_DOOR.x], [GYM_DOOR.y, GYM_DOOR_SHUT.x], [GYM_DOOR_SHUT.y, g.end.x]]:
		_box(shell, "school_cream", Rect2(seg[0], g.end.y - 0.25, seg[1] - seg[0], 0.25), G, h)
	for dv in [GYM_DOOR, GYM_DOOR_SHUT]:
		var d : Vector2 = dv
		_box(shell, "school_cream", Rect2(d.x, g.end.y - 0.25, d.y - d.x, 0.25), 3.0, h)
	_box(shell, "school_cream", Rect2(g.position.x, g.position.y, g.size.x, 0.25), G, h)
	_box(shell, "school_cream", Rect2(g.position.x, g.position.y, 0.25, g.size.y), G, h)
	_box(shell, "school_cream", Rect2(g.end.x - 0.25, g.position.y, 0.25, g.size.y), G, h)
	# The roof: a flat middle and two slopes falling to the eaves just above the walls; the gables closed.
	var third := g.size.y / 3.0 + 0.6
	var fall := (third * 0.5) * sin(0.28)
	var ridge := h + 0.02 + 2.0 * fall   # the eaves sit on the walls
	for k in 3:
		var a := (k - 1) * 0.28
		var cy := ridge if k == 1 else h + 0.02 + fall
		deco.box("corrugated_blue", Vector3(g.get_center().x, cy, g.position.y + g.size.y * (k + 0.5) / 3.0), Vector3(g.size.x + 0.8, 0.15, third), Basis(Vector3.RIGHT, a))
	var run := third * cos(0.28)
	for x in [g.position.x, g.end.x]:
		var nx := -1.0 if x == g.position.x else 1.0
		var gable := [Vector3(x, h, g.position.y), Vector3(x, h, g.end.y), Vector3(x, ridge, g.end.y - run + 0.2), Vector3(x, ridge, g.position.y + run - 0.2)]
		shell.face("school_cream", gable, Vector3(nx, 0, 0))
		deco.face("gym_wall", gable, Vector3(-nx, 0, 0))   # a face is one-sided: the inside too
	deco.set_material("gym_wall", StreetKit.wall_material("indoor_school", G + 16.0, 16.0, G))   # one storey, however high
	StreetKit.line_room(deco, "gym_wall", Rect2(g.position.x + 0.25, g.position.y + 0.25, g.size.x - 0.5, g.size.y - 0.5), G, h,
		[["s", GYM_DOOR.x, GYM_DOOR.y, G, 3.0], ["s", GYM_DOOR_SHUT.x, GYM_DOOR_SHUT.y, G, 3.0]])
	deco.set_material("gym_floor", StreetKit.boards(Color(0.80, 0.60, 0.38), 1.5))
	deco.box("gym_floor", Vector3(g.get_center().x, G + 0.006, g.get_center().y), Vector3(g.size.x - 0.6, 0.012, g.size.y - 0.6))
	_court(Vector3(g.get_center().x, G + 0.014, g.get_center().y + 1.6), Vector2(25.0, 13.0))
	for x in [-10.0, 0.0, 10.0]:   # lamps on their rods under the roof
		for z in [-7.0, 1.6, 10.0]:
			var lp := Vector3(g.get_center().x + x, h - 0.7, g.get_center().y + z)
			deco.cylinder("steel_brushed", lp, 0.24, 0.07, 0.30, 14)
			deco.cylinder("black_metal", lp + Vector3(0, 0.30, 0), 0.012, 0.012, 1.4, 5)
	for s in [-1.0, 1.0]:
		deco.box("white_paint", Vector3(g.get_center().x + s * (g.size.x * 0.5 - 0.27), 4.0, g.get_center().y), Vector3(0.02, 1.05, 1.8))
	# The barricade: tables on their sides, stacked chairs, a cot, in the shut door.
	var bx := (GYM_DOOR_SHUT.x + GYM_DOOR_SHUT.y) * 0.5
	furn.solid_box("wood_light", Vector3(bx, 1.0, g.end.y - 0.7), Vector3(3.2, 2.0, 0.5))
	furn.solid_box("steel_brushed", Vector3(bx, 2.4, g.end.y - 0.7), Vector3(2.4, 0.8, 0.5), Basis(Vector3.BACK, 0.2))
	street.part("gym_barricade", Transform3D(Basis.IDENTITY, Vector3(bx, G + 0.01, g.end.y - 0.72)), Color.WHITE, -0.4)
	_box(shell, "stone_grey", Rect2(g.position.x + 2.0, g.position.y + 0.25, g.size.x - 4.0, 3.0), G, 1.0)   # the stage
	var folds := int((g.size.x - 6.0) / 0.28)   # the stage's curtain in its folds, a valance over it
	for k in folds:
		deco.box("fabric_red", Vector3(g.position.x + 3.0 + (k + 0.5) * 0.28, 2.55, g.position.y + (0.36 if k % 2 else 0.31)), Vector3(0.28, 3.1, 0.10))
	deco.box("fabric_red", Vector3(g.get_center().x, 4.25, g.position.y + 0.40), Vector3(g.size.x - 5.6, 0.5, 0.16))
	deco.box("joss_gold", Vector3(g.get_center().x, 4.02, g.position.y + 0.40), Vector3(g.size.x - 5.6, 0.05, 0.17))
	for cx in [-198.5, -194.5, -190.5, -186.5, -182.5, -178.5]:
		for cz in [-130.0, -123.0]:
			furn.solid_box("cloth_mid", Vector3(cx, 0.22, cz), Vector3(0.75, 0.44, 1.9))
			street.part("cot", Transform3D(Basis(Vector3.UP, 0.16 * (_rand(Vector3(cx, 0, cz), 9) - 0.5)), Vector3(cx, G + 0.01, cz)), Color.WHITE, -0.4)
			cots += 1
	for k in 4:   # Red Cross supply crates by the stage
		for s in [-1.0, 1.0]:
			var p := Vector3(g.get_center().x + s * (g.size.x * 0.5 - 3.6) - s * k * 0.9, G, g.position.y + 4.4)
			furn.solid_box("white_paint", p + Vector3(0, 0.35, 0), Vector3(0.8, 0.7, 0.8))
			for up in 1 + (k % 2):
				street.part("aid_box", Transform3D(Basis(Vector3.UP, 0.14 * (k - 1.5)), p + Vector3(0, up * 0.63, 0)), Color.WHITE, 0.3)
	furn.solid_box("wood_light", Vector3(g.position.x + 1.0, 0.4, -121.5), Vector3(1.0, 0.8, 3.0))   # the kitchen table, a pot, a gas ring
	street.part("camp_kitchen", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(g.position.x + 1.0, G + 0.01, -121.5)), Color.WHITE, -0.3)
	for k in 3:
		furn.solid_box("car_paint_blue", Vector3(g.position.x + 0.8 + k * 0.7, G + 0.45, -116.2), Vector3(0.58, 0.9, 0.58))
		street.part("water_barrel", Transform3D(Basis(Vector3.UP, k * 1.7), Vector3(g.position.x + 0.8 + k * 0.7, G + 0.01, -116.2)), Color.WHITE, -0.4)
	furn.solid_box("wood_light", Vector3(-191.5, 0.4, -116.5), Vector3(2.0, 0.8, 0.8))   # registration
	for s in [-0.5, 0.5]:
		street.part("table_set", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-191.5 + s, G + 0.01, -116.5)), Color.WHITE, -0.3)
	for k in 3:
		street.part("seats", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(g.end.x - 0.9, G, -134.0 + k * 3.2)), Color.WHITE, -0.4)
	deco.box("white_paint", Vector3(-191.5, 0.81, -116.5), Vector3(0.6, 0.02, 0.4))
	deco.box("white_paint", Vector3(g.position.x + 0.27, 2.0, -130.0), Vector3(0.02, 1.2, 2.4))   # a whiteboard of names
	# WP-229: the families who slept on the floor between the cots and along the walls, and what they left.
	street.scatter(Rect2(g.position.x + 2.6, g.position.y + 4.6, g.size.x - 4.4, g.size.y - 7.4), G + 0.014, "camp", 26, [Vector3((GYM_DOOR.x + GYM_DOOR.y) * 0.5, g.end.y, 4.4), Vector3((GYM_DOOR.x + GYM_DOOR.y) * 0.5, -122.0, 1.0),
			Vector3(-189.0, -117.4, 1.6), Vector3(-201.5, -136.0, 1.8), Vector3(-172.5, -136.0, 1.8), Vector3(-201.6, -127.0, 1.6), Vector3(-201.6, -119.0, 2.0)], 0.5, -0.35)
	_light(Vector3(g.get_center().x, 6.0, g.get_center().y), Color(0.85, 0.9, 1.0), 0.6, 20.0)
#endregion


## A court's lines on the gym's floor, [param size] long and wide, their middle at [param c].
func _court(c: Vector3, size: Vector2) -> void:
	var line := func(at: Vector3, sz: Vector3, turn := 0.0) -> void:
		deco.box("white_paint", c + at, sz, Basis(Vector3.UP, turn))
	for s in [-1.0, 1.0]:
		line.call(Vector3(0, 0, s * size.y * 0.5), Vector3(size.x, 0.003, 0.05))
		line.call(Vector3(s * size.x * 0.5, 0, 0), Vector3(0.05, 0.003, size.y))
		line.call(Vector3(s * (size.x * 0.5 - 2.9), 0, 2.45), Vector3(5.8, 0.003, 0.05))
		line.call(Vector3(s * (size.x * 0.5 - 2.9), 0, -2.45), Vector3(5.8, 0.003, 0.05))
		line.call(Vector3(s * (size.x * 0.5 - 5.8), 0, 0), Vector3(0.05, 0.003, 4.9))
	line.call(Vector3.ZERO, Vector3(0.05, 0.003, size.y))
	for k in 28:   # the circles: in the middle, at the free throws
		var a := TAU * k / 28.0
		line.call(Vector3(cos(a), 0, sin(a)) * 1.8, Vector3(0.05, 0.003, 0.42), -a)
		for s in [-1.0, 1.0]:
			if cos(a) * s < 0.01:
				line.call(Vector3(s * (size.x * 0.5 - 5.8), 0, 0) + Vector3(cos(a), 0, sin(a)) * 1.8, Vector3(0.05, 0.003, 0.42), -a)


#region The hospital
func _hospital() -> void:
	var l := HOSP_LOT
	# The lot's wall on Zhulin Road (a low wall and a hedge), the driveway; the east wall.
	for seg in [[l.position.y, DRIVEWAY.x], [DRIVEWAY.y, l.end.y]]:
		_box(shell, "hospital_white", Rect2(l.position.x, seg[0], 0.4, seg[1] - seg[0]), G, 1.0)
		var hz : float = seg[0] + 1.1
		while hz < seg[1] - 0.6:
			street.part("hedge", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(1.0, 0.9, 1.1)), Vector3(l.position.x + 0.2, 0.75, hz)), Color.WHITE, 0.3)
			hz += 1.95
	_box(shell, "concrete", Rect2(l.end.x - 0.4, l.position.y, 0.4, l.size.y + 1.6), G, 3.0)   # on to the landing's hoarding (z -70.4)
	deco.box("parking_floor", Vector3((l.position.x + l.end.x) * 0.5, G + 0.006, (HOSP.end.y + l.end.y) * 0.5), Vector3(l.size.x - 0.8, 0.012, l.end.y - HOSP.end.y))
	# The building: the floors above, the solid parts of the ground floor, the hall's walls.
	var b := HOSP
	_box(shell, "hospital_white", b, HALL_H, HOSP_H)
	_box(deco, "hospital_green", Rect2(b.position.x - 0.2, b.position.y - 0.2, b.size.x + 0.4, b.size.y + 0.4), HOSP_H, HOSP_H + 1.0)
	_box(shell, "hospital_white", Rect2(b.position.x, b.position.y, b.size.x, HALL.position.y - b.position.y), G, HALL_H)
	_box(shell, "hospital_white", Rect2(b.position.x, HALL.position.y, HALL.position.x - b.position.x, HALL.size.y), G, HALL_H)
	_box(shell, "hospital_white", Rect2(HALL.end.x, HALL.position.y, b.end.x - HALL.end.x, HALL.size.y), G, HALL_H)
	var front := [[HALL.position.x, LOBBY_DOOR.x], [LOBBY_DOOR.y, ER_DOOR.x], [ER_DOOR.y, HALL.end.x]]
	for seg in front:
		_box(shell, "glass_clear" if seg[1] - seg[0] > 6.0 else "hospital_white", Rect2(seg[0], HALL.end.y - 0.2, seg[1] - seg[0], 0.2), G, HALL_H)
	for dv in [LOBBY_DOOR, ER_DOOR]:
		var d : Vector2 = dv
		_box(shell, "hospital_white", Rect2(d.x, HALL.end.y - 0.2, d.y - d.x, 0.2), 3.0, HALL_H)
		deco.box("glass_clear", Vector3(d.x + 0.3, 1.5, HALL.end.y - 0.5), Vector3(0.6, 3.0, 0.02))   # a slid-open door leaf
	deco.box("terrazzo", Vector3(HALL.get_center().x, G + 0.006, HALL.get_center().y), Vector3(HALL.size.x - 0.4, 0.012, HALL.size.y - 0.4))
	# The pharmacy's walls and door.
	var ph := PHARMACY
	_box(shell, "hospital_white", Rect2(ph.position.x - 0.2, ph.position.y, 0.2, ph.size.y), G, HALL_H)
	for seg in [[ph.position.x - 0.2, PHARMACY_DOOR.x], [PHARMACY_DOOR.y, ph.end.x]]:
		_box(shell, "hospital_white", Rect2(seg[0], ph.end.y, seg[1] - seg[0], 0.2), G, HALL_H)
	_box(shell, "hospital_white", Rect2(PHARMACY_DOOR.x, ph.end.y, PHARMACY_DOOR.y - PHARMACY_DOOR.x, 0.2), 2.4, HALL_H)
	# Inside: painted walls, a hung ceiling; reception, waiting benches, four beds behind curtains.
	deco.set_material("ward_wall", StreetKit.wall_material("indoor_floors", G, HALL_H, G))
	deco.set_material("ward_ceiling", StreetKit.room_tiles(Color(0.72, 0.72, 0.70), 0.6, Color(0.46, 0.46, 0.45), 0.35, 0.0))
	StreetKit.line_room(deco, "ward_wall", Rect2(HALL.position.x, HALL.position.y, ph.position.x - 0.2 - HALL.position.x, HALL.size.y - 0.2), G, HALL_H, [["s", HALL.position.x, HALL.end.x, G, HALL_H]])
	StreetKit.line_room(deco, "ward_wall", ph, G, HALL_H, [["s", PHARMACY_DOOR.x, PHARMACY_DOOR.y, G, 2.4]])
	deco.box("ward_ceiling", Vector3(HALL.get_center().x, HALL_H - 0.006, HALL.get_center().y - 0.1), Vector3(HALL.size.x, 0.012, HALL.size.y - 0.2))
	for x in range(7):
		for z in [-129.0, -125.0, -121.0]:
			street.part("troffer", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-125.4 + x * 4.8, HALL_H - 0.02, z)), Color.WHITE, -0.4)
	street.part("wheelchair", Transform3D(Basis(Vector3.UP, 2.4), Vector3(-111.0, G + 0.01, -121.6)), Color.WHITE, -0.2)
	furn.solid_box("steel_brushed", Vector3(-111.0, 0.45, -121.6), Vector3(0.7, 0.9, 0.7))
	street.part("gurney", Transform3D(Basis(Vector3.UP, 1.3), Vector3(-106.5, G + 0.01, -125.5)), Color.WHITE, -0.2)
	furn.solid_box("steel_brushed", Vector3(-106.5, 0.45, -125.5), Vector3(0.8, 0.9, 1.9), Basis(Vector3.UP, 1.3))
	street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(HALL.position.x + 0.03, 1.6, -124.0)), Color.WHITE, -0.3)
	street.part("office_plant", Transform3D(Basis.IDENTITY, Vector3(-127.2, G, -119.4)), Color.WHITE, -0.4)
	furn.solid_box("hospital_white", Vector3(-117.0, 0.55, -121.0), Vector3(6.0, 1.1, 0.7))
	for k in 2:
		street.part("nurse_counter", Transform3D(Basis(Vector3.UP, 0.0) * Basis.from_scale(Vector3(1.2, 0.98, 0.9)), Vector3(-118.5 + k * 3.0, G + 0.01, -121.0)), Color.WHITE, -0.2)
	for bx in [-125.0, -121.0]:
		for bz in [-125.0, -127.5]:
			furn.solid_box("steel_brushed", Vector3(bx, 0.23, bz), Vector3(3.0, 0.45, 0.5))
			street.part("seats", Transform3D(Basis.IDENTITY, Vector3(bx, G + 0.01, bz)), Color.WHITE, -0.3)
	for k in 4:
		var x := -110.0 + k * 4.0
		furn.solid_box("white_paint", Vector3(x, 0.35, -130.6), Vector3(0.9, 0.7, 2.0))
		street.part("bed_ward", Transform3D(Basis.IDENTITY, Vector3(x, G + 0.01, -130.6)), Color.WHITE, 0.2)
		street.part("curtain_ward", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x + 1.6, G, -130.4)), Color.WHITE, -0.3)
		street.part("iv_stand" if k % 2 else "vitals", Transform3D(Basis.IDENTITY, Vector3(x - 0.75, G + 0.01 if k % 2 else 1.1, -131.4 if k % 2 else -131.97)), Color.WHITE, -0.2)
	_light(Vector3(-118.0, 3.2, -126.0), Color(1.0, 0.35, 0.3), 0.7, 12.0)   # the emergency lighting
	_light(Vector3(-100.0, 3.2, -126.0), Color(1.0, 0.35, 0.3), 0.7, 12.0)
	# The facade: window bands, a red cross; the canopy over the emergency entrance.
	var hat := StreetKit.along_x(b.position.x, b.end.x, b.end.y, 1.0)
	for st in range(1, 5):
		deco.box("hospital_green", Vector3(b.get_center().x, st * 4.0 + 0.85, b.end.y + 0.03), Vector3(b.size.x, 0.22, 0.10))
		for k in 16:
			var wx := 3.2 + k * 3.3
			if st in [2, 3] and wx > b.size.x - 6.5:
				continue   # the red cross
			street._pane("win_strip" if (k + st) % 4 else "win_strip_b", StreetKit.at_wall(hat, wx, st * 4.0 + 1.15, 0.07) * Transform3D(Basis.from_scale(Vector3(1.18, 1.0, 1.0)), Vector3.ZERO), 0.35)
			if (k * 7 + st * 3) % 5 < 2:
				street.part("ac_split", StreetKit.at_wall(hat, wx + 0.4, st * 4.0 + 0.40, 0.08), Color.WHITE, 0.5)
		street.part("pipe", StreetKit.at_wall(hat, 0.5, st * 4.0 - 0.6, 0.04), Color(0.7, 0.7, 0.68), 0.5)
	street.gable(StreetKit.along_z(b.position.y, b.end.y, b.position.x, -1.0), b.size.y, HOSP_H, "", "clinic")
	street.gable(StreetKit.along_z(b.position.y, b.end.y, b.end.x, 1.0), b.size.y, HOSP_H, "", "clinic")
	street.gable(StreetKit.along_x(b.position.x, b.end.x, b.position.y, -1.0), b.size.x, HOSP_H, "", "clinic")
	for k in 3:
		street.part("tank", Transform3D(Basis.IDENTITY, Vector3(b.position.x + 10.0 + k * 2.2, HOSP_H, b.position.y + 8.0)), Color.WHITE, 0.4)
	for k in 5:   # trees in the car park's island
		_tree(Vector3(-122.0 + k * 11.0, G, -75.5), 0.95)
	deco.box("fabric_red", Vector3(b.end.x - 4.0, 15.0, b.end.y + 0.02), Vector3(0.8, 2.6, 0.02))
	deco.box("fabric_red", Vector3(b.end.x - 4.0, 15.0, b.end.y + 0.02), Vector3(2.6, 0.8, 0.02))
	var c := CANOPY
	for x in [c.position.x + 0.4, c.end.x - 0.4]:
		furn.box("hospital_white", Vector3(x, 2.25, c.end.y - 0.4), Vector3(0.4, 4.5, 0.4))
	deco.box("hospital_white", Vector3(c.get_center().x, 4.6, c.get_center().y), Vector3(c.size.x + 0.6, 0.3, c.size.y + 0.6))
	deco.box("fabric_red", Vector3(c.get_center().x, 4.6, c.end.y + 0.31), Vector3(c.size.x + 0.6, 0.6, 0.02))
	# Ambulances, the triage tent, the car park.
	_van(Vector3(-110.0, G, -105.0), PI * 0.5)
	_van(Vector3(-101.0, G, -103.0), 1.35)
	var t := Rect2(-90.0, -108.0, 8.0, 8.0)
	_box(furn, "tent_white", Rect2(t.position.x, t.position.y, t.size.x, 0.05), G, 2.6)
	_box(furn, "tent_white", Rect2(t.position.x, t.position.y, 0.05, t.size.y), G, 2.6)
	_box(furn, "tent_white", Rect2(t.end.x - 0.05, t.position.y, 0.05, t.size.y), G, 2.6)
	deco.box("tent_white", Vector3(t.get_center().x, 2.9, t.get_center().y), Vector3(t.size.x + 0.4, 0.05, t.size.y + 0.4), Basis(Vector3.RIGHT, 0.06))
	deco.box("fabric_red", Vector3(t.get_center().x, 2.2, t.end.y + 0.05), Vector3(0.8, 0.25, 0.02))
	for k in 2:
		var cp := Vector3(t.position.x + 2.0 + k * 4.0, G, t.get_center().y - 1.0)
		furn.solid_box("cloth_mid", cp + Vector3(0, 0.3, 0), Vector3(0.8, 0.6, 1.9))
		street.part("cot", Transform3D(Basis(Vector3.UP, 0.1 * k), cp), Color.WHITE, -0.4)
	var cols := ["car_paint_white", "car_paint_silver", "car_paint_blue", "car_paint_red", "black_metal"]
	for k in 6:
		_car(Vector3(-132.0 + k * 3.2, G, -82.0), PI * 0.5, cols[k % 5], "zhonghe_s/lot_car" if k == 3 else "")
	for k in 4:
		_car(Vector3(-80.0 + k * 3.2, G, -82.0), PI * 0.5, cols[(k + 2) % 5], "")


func _van(p: Vector3, rot: float) -> void:
	var r := Basis(Vector3.UP, rot)
	VehicleModels.leave(self, furn, Transform3D(r * Basis(Vector3.UP, PI * 0.5), p + r * Vector3(0.25, 0, 0)), "ambulance", "", Color(0.86, 0.87, 0.87))
#endregion


#region The hill, the settlement, the summit
func _hill() -> void:
	for t in [[T1, 4.0], [T2, 8.0], [T3, 12.0]]:
		var r : Rect2 = t[0]
		var y : float = t[1]
		_box(shell, "retaining", r, G, y)
		var vx := r.position.x + 3.0
		while vx < r.end.x - 1.0:   # what grows down over the edge
			# (not behind the houses of the terrace below: it grew through an open one's back wall)
			var behind : bool = y > 4.0 and (T1_HOUSES if y < 10.0 else T2_HOUSES).any(func(hv: Array) -> bool: return hv[2] != "garden" and vx > float(hv[0]) - 0.9 and vx < float(hv[1]) + 0.9)
			if _rand(Vector3(vx, y, 0), 11) < 0.7 and !behind:
				street.part("vine", Transform3D(Basis.from_scale(Vector3(1.3, 0.8 + _rand(Vector3(vx, y, 1), 12), 1.0)), Vector3(vx, y - 0.02, r.end.y + 0.02)), Color.WHITE, 0.5)
			vx += 3.1
		for k in int(r.size.x / 6.0):   # weep holes
			deco.box("black_metal", Vector3(r.position.x + 3.0 + k * 6.0, y * 0.35, r.end.y + 0.01), Vector3(0.12, 0.12, 0.02))
	# The hill's mass east of the terraces, the tunnel cut through it.
	var top := HILL_TOP
	var tl := TUNNEL
	_box(shell, "retaining", Rect2(HILL_X, T3.position.y, tl.position.x - HILL_X, T1.end.y - T3.position.y), G, top)
	_box(shell, "retaining", Rect2(tl.end.x, T3.position.y, AREA.end.x - tl.end.x, T1.end.y - T3.position.y), G, top)
	_box(shell, "retaining", Rect2(tl.position.x, T3.position.y, tl.size.x, T1.end.y - T3.position.y), TUNNEL_H, top)
	_box(shell, "retaining", Rect2(tl.position.x, T3.position.y, tl.size.x, tl.position.y - T3.position.y), G, TUNNEL_H)
	var hx := HILL_X + 2.0
	while hx < AREA.end.x - 1.0:
		street.part("vine", Transform3D(Basis.from_scale(Vector3(1.6, 1.2 + _rand(Vector3(hx, top, 1), 12) * 1.6, 1.0)), Vector3(hx, top, T1.end.y + 0.02)), Color.WHITE, 0.5)
		hx += 2.9
	deco.box("foliage_dark", Vector3((HILL_X + AREA.end.x) * 0.5, top + 0.1, (T3.position.y + T1.end.y) * 0.5), Vector3(AREA.end.x - HILL_X, 0.2, T1.end.y - T3.position.y))
	for k in 22:   # trees on the hill
		var p := Vector3(HILL_X + 6.0 + (k % 11) * 9.5, top, T1.end.y - 8.0 - (k / 11) * 24.0 - _rand(Vector3(k, 0, 0), 3) * 8.0)
		_tree(p, 1.0 + _rand(p, 4) * 0.6)
	for p in [Vector3(-292.0, 12.0, -212.0), Vector3(-212.0, 12.0, -213.0), Vector3(-170.0, 12.0, -210.0), Vector3(-252.2, 4.0, -171.5), Vector3(-203.0, 8.0, -190.5)]:
		_tree(p, 0.9)
	# Stairs, railings along the terraces' edges (gaps at the stairs' heads).
	for s in STAIRS:
		_stairs(s[0], s[1], s[2], s[3], s[4])
	for x in [-232.4, -227.6]:   # the arch at the foot of the main stairs (the sign)
		furn.solid_box("temple_red", Vector3(x, 2.4, -149.4), Vector3(0.5, 4.8, 0.5))
		street.part("temple_pillar", Transform3D(Basis.from_scale(Vector3(0.95, 4.25 / 3.6, 0.95)), Vector3(x, G, -149.4)), Color.WHITE, 0.3)
	deco.box("temple_red", Vector3(-230.0, 4.75, -149.4), Vector3(5.5, 1.05, 0.34))
	for turned : float in [0.0, PI]:
		street.part("temple_beam", Transform3D(Basis(Vector3.UP, turned) * Basis.from_scale(Vector3(0.55, 0.75, 0.6)), Vector3(-230.0, 4.10, -149.4 + (0.20 if turned == 0.0 else -0.20))), Color.WHITE, 0.3)
	street.part("temple_roof", Transform3D(Basis.from_scale(Vector3(0.66, 0.62, 0.40)), Vector3(-230.0, 5.28, -149.4)), Color.WHITE, 0.3)
	for x in [-232.0, -228.0]:
		street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 1.3), Vector3(x, 4.05, -149.0)), 1.0)
	for t in [[T1, 4.0], [T2, 8.0], [T3, 12.0]]:
		var r : Rect2 = t[0]
		var y : float = t[1]
		var gaps := []
		for s in STAIRS:
			if absf(float(s[4]) - y) < 0.1:
				gaps.append(Vector2(s[0], s[1]))
		gaps.sort_custom(func(a, b): return a.x < b.x)
		var a := r.position.x + 0.2
		for g in gaps:
			_rail(Vector3(a, y, r.end.y - 0.15), Vector3((g as Vector2).x, y, r.end.y - 0.15))
			a = (g as Vector2).y
		_rail(Vector3(a, y, r.end.y - 0.15), Vector3(r.end.x - 0.2, y, r.end.y - 0.15))


## A flight of 0.2 m steps, 0.3 m treads, from [param z0] on the lower level towards -z, one slice per step.
func _stairs(x0: float, x1: float, z0: float, y0: float, y1: float) -> void:
	var n := roundi((y1 - y0) / 0.2)
	for k in n:
		var za := z0 - k * 0.3
		_box(shell, "concrete", Rect2(x0, za - 0.3, x1 - x0, 0.3), y0, y0 + (k + 1) * 0.2)
	for x in [x0 - 0.05, x1 + 0.05]:   # handrails
		deco.tube("steel_brushed", Vector3(x, y0 + 1.0, z0), Vector3(x, y1 + 1.0, z0 - n * 0.3), 0.03, 6)


func _rail(a: Vector3, b: Vector3) -> void:
	street.railing(a, b)


func _tree(p: Vector3, s: float) -> void:
	furn.solid_box("bark", p + Vector3(0, 1.6 * s, 0), Vector3(0.45, 3.2, 0.45) * s)
	street.part("banyan" if trees % 7 == 6 else "tree_camphor", Transform3D(Basis(Vector3.UP, _rand(p, 5) * TAU) * Basis.from_scale(Vector3.ONE * s), p), Color.WHITE, 0.3)
	trees += 1


## The houses on T1 and T2: brick and tile houses of two storeys, tin shacks, gardens, three open houses;
## water tanks, laundry, potted plants, a lantern string along T1's lane.
func _settlement() -> void:
	for row in [[T1_HOUSES, T1, 4.0], [T2_HOUSES, T2, 8.0]]:
		var list : Array = row[0]
		var r : Rect2 = row[1]
		var y : float = row[2]
		for hv in list:
			_house(hv[0], hv[1], r.position.y, y, hv[2], hv[3], hv[4])
	for seg in 6:   # a lantern string along T1's lane, from pole to pole
		var a := Vector3(-292.0 + seg * 20.6, 6.8, -163.0)
		var b := Vector3(-292.0 + (seg + 1) * 20.6, 6.8, -163.0)
		street.cable(a, b, 0.55, 0.010)
		furn.cylinder("steel_brushed", Vector3(b.x, 4.0, b.z), 0.05, 0.04, 2.85, 8)
		for k in range(1, 8):
			var t := k / 8.0
			street.lantern(Transform3D(Basis.IDENTITY, a.lerp(b, t) - Vector3(0, 0.55 * 4.0 * t * (1.0 - t), 0)))
	_light(Vector3(-230.0, 7.0, -162.0), Color(1.0, 0.7, 0.45), 0.8, 16.0)


func _house(x0: float, x1: float, zb: float, y: float, kind: String, storeys: int, mat: String) -> void:
	var w := x1 - x0
	var d := 7.0
	var zf := zb + d
	var xc := (x0 + x1) * 0.5
	match kind:
		"garden":
			for k in 3:
				var bx := x0 + 1.4 + k * (w - 2.8) / 2.0
				furn.solid_box("wood_dark", Vector3(bx, y + 0.15, zb + 3.0), Vector3(1.6, 0.3, 4.0))
				street.part("veg_bed", Transform3D(Basis(Vector3.UP, PI * (k % 2)), Vector3(bx, y + 0.02, zb + 3.0)), Color.WHITE, 0.3)
			deco.cylinder("car_paint_blue", Vector3(x1 - 0.8, y, zb + 0.8), 0.35, 0.35, 0.9, 10)
			return
		"open":
			_box(shell, mat, Rect2(x0, zb, w, 0.2), y, y + 3.0)
			_box(shell, mat, Rect2(x0, zb, 0.2, d), y, y + 3.0)
			_box(shell, mat, Rect2(x1 - 0.2, zb, 0.2, d), y, y + 3.0)
			_box(shell, mat, Rect2(x0, zf - 0.2, 1.0, 0.2), y, y + 3.0)
			_box(shell, mat, Rect2(x0 + 2.8, zf - 0.2, w - 2.8, 0.2), y, y + 3.0)
			_box(shell, mat, Rect2(x0 + 1.0, zf - 0.2, 1.8, 0.2), y + 2.3, y + 3.0)
			_box(shell, "corrugated_grey", Rect2(x0 - 0.2, zb, w + 0.4, d + 0.4), y + 3.0, y + 3.15)
			# One room to live in; the cupboard with the find stands at the back on the left (WP-204).
			var pick := absi(int(x0)) % 5
			HomeKit.one_room(street, furn, deco, Transform3D(Basis(Vector3.UP, PI), Vector3(x1, y, zf)), w, d, 3.0, Vector3(w - 2.8, w - 1.0, 2.3), pick, [
				["bed_home", w - 1.25, 5.9, Vector2(-1, 0), HomeKit.QUILTS[pick]], ["clothes_heap", w - 3.3, 5.3, Vector2(0.4, 1), null],
				["kitchen_run", 0.21, 3.9, Vector2(1, 0), HomeKit.CUPBOARDS[pick]], ["table_home", 3.3, 3.5, Vector2(0.3, 1), null],
				["sofa_home", 2.5, 0.64, Vector2(0, 1), HomeKit.CUSHIONS[pick]], ["water_jugs", 2.0, 6.45, Vector2(0, -1), null],
				["shrine_home", 3.3, 6.79, Vector2(0, -1), null], ["pictures", 4.5, 6.785, Vector2(0, -1), null, 1.7], ["calendar", w - 0.215, 3.2, Vector2(-1, 0), null, 1.7],
				["fan_wall", w - 0.22, 4.2, Vector2(-1, 0), null, 2.2], ["switch_wall", w - 3.15, 0.21, Vector2(0, 1), null]])
			_house_face(x0, x1, y, zf, [x0 + 5.0], -1.0)
		"shack":
			_box(shell, mat, Rect2(x0, zb, w, d - 1.0), y, y + 2.8)
			deco.box(mat, Vector3(xc, y + 3.0, zb + d * 0.5 - 0.3), Vector3(w + 0.4, 0.1, d + 0.2), Basis(Vector3.RIGHT, -0.12))
			_house_face(x0, x1, y, zf - 1.0, [x0 + 3.8] if w > 7.5 else [], x0 + 1.5)
		_:
			var top := y + 3.0 * storeys
			_box(shell, mat, Rect2(x0, zb, w, d), y, top)
			_box(deco, "concrete", Rect2(x0 - 0.1, zb - 0.1, w + 0.2, d + 0.2), top, top + 0.5)
			var at_x := []
			for k in maxi(1, int((w - 2.5) / 2.6)):
				at_x.append(x0 + 3.2 + k * 2.6)
			_house_face(x0, x1, y, zf, at_x, x0 + 1.2)
			street.part("tank", Transform3D(Basis.from_scale(Vector3.ONE * 0.8), Vector3(xc, top + 0.5, zb + 2.0)), Color.WHITE, 0.5)
	street.part(["pots_row", "pots_corner", "clutter", "pots_row", "bicycle"][houses % 5], Transform3D(Basis.IDENTITY, Vector3(x1 - 1.3, y, zf + 0.35)), Color.WHITE, 0.5)
	houses += 1


## The face of a small house on a terrace: caged windows at [param windows] (x), an iron door at [param door] (-1: none), a sheet canopy, pipes, meters,
## a wire of washing.
func _house_face(x0: float, x1: float, y: float, z: float, windows: Array, door: float) -> void:
	street.cottage_face(Transform3D(Basis.IDENTITY, Vector3(x0, y, z + 0.02)), x1 - x0, windows.map(func(wx: float) -> float: return wx - x0), door - x0 if door > 0.0 else -1.0, houses)


## The top terrace: the Fude Temple, the giant Earth God on his pedestal with an incense burner before him,
## the lookout.
func _summit() -> void:
	var y := 12.0
	var f := FUDE
	_box(shell, "temple_red", Rect2(f.position.x, f.position.y, f.size.x, 0.4), y, y + 4.0)
	_box(shell, "temple_red", Rect2(f.position.x, f.position.y, 0.4, f.size.y), y, y + 4.0)
	_box(shell, "temple_red", Rect2(f.end.x - 0.4, f.position.y, 0.4, f.size.y), y, y + 4.0)
	deco.box("wood_dark", Vector3(f.get_center().x, y + 4.0 - 0.1, f.get_center().y), Vector3(f.size.x - 0.8, 0.1, f.size.y - 0.4))
	var sy := street.ground
	street.temple(Rect2(f.position.x + 0.6, f.position.y, f.size.x - 1.2, f.size.y), 1.0, y, y + 4.1, [], false)
	street.ground = sy
	for sx in [-1.0, 1.0]:   # the donors' names on both side walls (WP-204)
		for k in 2:
			street.part("donor_wall", Transform3D(Basis(Vector3.UP, -PI * 0.5 * sx) * Basis.from_scale(Vector3(1.1, 1.1, 1.0)), Vector3(f.get_center().x + sx * (f.size.x * 0.5 - 0.4), y + 1.0, f.position.y + 2.6 + k * 4.0)), Color.WHITE, -0.15)
	furn.solid_box("temple_red", Vector3(f.get_center().x - 4.0, y + 0.6, f.position.y + 1.2), Vector3(3.0, 1.2, 1.0))
	street.part("altar", Transform3D(Basis.from_scale(Vector3(1.35, 1.25, 1.3)), Vector3(f.get_center().x - 4.0, y, f.position.y + 1.05)), Color.WHITE, -0.15)
	furn.solid_box("wood_dark", Vector3(f.get_center().x - 4.0, y + 0.45, f.position.y + 2.6), Vector3(2.0, 0.9, 0.8))
	street.part("offering_table", Transform3D(Basis.IDENTITY, Vector3(f.get_center().x - 4.0, y, f.position.y + 2.6)), Color.WHITE, 0.15)
	# The god's own altar in the middle, its offerings, cushions, lanterns; incense for sale by the drawer.
	var mx := f.get_center().x
	furn.solid_box("temple_red", Vector3(mx, y + 0.6, f.position.y + 1.2), Vector3(3.3, 1.2, 1.0))
	street.part("altar", Transform3D(Basis.from_scale(Vector3(1.5, 1.45, 1.3)), Vector3(mx, y, f.position.y + 1.05)), Color.WHITE, -0.15)
	furn.solid_box("wood_dark", Vector3(mx, y + 0.45, f.position.y + 3.0), Vector3(2.4, 0.9, 0.8))
	street.part("offering_table", Transform3D(Basis.from_scale(Vector3(1.2, 1.0, 1.0)), Vector3(mx, y, f.position.y + 3.0)), Color.WHITE, -0.15)
	for k in 3:
		street.walls.box(street._m("paint_temple"), Vector3(mx - 1.0 + k, y + 0.09, f.position.y + 4.3), Vector3(0.60, 0.17, 0.44))
	for q : Vector2 in [Vector2(-4.0, 3.4), Vector2(4.0, 3.4), Vector2(-4.0, 7.0), Vector2(4.0, 7.0)]:
		street.part("lantern", Transform3D(Basis.from_scale(Vector3.ONE * 1.5), Vector3(mx + q.x, y + 3.3, f.position.y + q.y)), Color.WHITE, 2.2)   # glows; no light of its own, and no die thrown
	street.part("shelf_incense", Transform3D(Basis.IDENTITY, Vector3(mx + 5.9, y, f.position.y + 0.62)), Color.WHITE, -0.2)
	furn.solid_box("wood_dark", Vector3(mx + 5.9, y + 0.9, f.position.y + 0.62), Vector3(1.22, 1.8, 0.4))
	_light(Vector3(f.get_center().x, y + 3.2, f.get_center().y), Color(1.0, 0.6, 0.4), 0.9, 10.0)
	# The giant Earth God: seated, in a red robe, gold face, white beard, a black official's hat with its
	# wings, a gold ingot held at his chest.
	var s := STATUE
	_box(shell, "stone_grey", Rect2(s.x - 5.0, s.z - 4.0, 10.0, 8.0), y, y + 3.0)
	shell.solid_box("stone_grey", s + Vector3(0, 6.0, -0.2), Vector3(5.6, 6.0, 5.6))
	street.part("earth_god", Transform3D(Basis.IDENTITY, s + Vector3(0, 3.0, 0)), Color.WHITE, 0.2)
	furn.solid_box("ornament_bronze", s + Vector3(0, 0.8, 7.0), Vector3(1.7, 1.6, 1.7))
	street.part("censer", Transform3D(Basis.from_scale(Vector3.ONE * 1.5), s + Vector3(0, 0, 7.0)), Color.WHITE, 0.2)
	for dx in [-3.6, 3.6]:
		street.part("lion", Transform3D(Basis.from_scale(Vector3.ONE * 1.5), s + Vector3(dx, 0, 5.2)), Color.WHITE, 0.3)
		furn.solid_box("stone_grey", s + Vector3(dx, 1.1, 5.2), Vector3(0.9, 2.2, 1.2))
		street.part("tree_pot", Transform3D(Basis.IDENTITY, s + Vector3(dx * 1.5, 0, 4.8)), Color.WHITE, 0.3)
	_light(s + Vector3(0, 6.0, 9.0), Color(1.0, 0.8, 0.6), 1.0, 16.0)
	# The lookout: a pavilion on four posts, benches facing the basin.
	var l := LOOKOUT
	for x in [l.position.x + 0.3, l.end.x - 0.3]:
		for z in [l.position.y + 0.3, l.end.y - 0.3]:
			furn.box("temple_red", Vector3(x, y + 1.5, z), Vector3(0.25, 3.0, 0.25))
	street.part("temple_roof", Transform3D(Basis.from_scale(Vector3((l.size.x + 1.4) / 10.0, 0.85, (l.size.y + 1.4) / 6.0)), Vector3(l.get_center().x, y + 3.02, l.get_center().y)), Color.WHITE, 0.25)
	for turned : float in [0.0, PI]:
		street.part("temple_beam", Transform3D(Basis(Vector3.UP, turned) * Basis.from_scale(Vector3((l.size.x - 0.4) / 10.0, 0.7, 0.7)), Vector3(l.get_center().x, y + 2.72, l.get_center().y + (l.size.y * 0.5 - 0.3) * (1.0 if turned == 0.0 else -1.0))), Color.WHITE, 0.25)
	for x in [l.position.x + 0.9, l.end.x - 0.9]:
		street.lantern(Transform3D(Basis.from_scale(Vector3.ONE * 1.3), Vector3(x, y + 2.7, l.end.y - 0.1)), 1.0)
	for k in 2:
		furn.solid_box("wood_light", Vector3(l.position.x + 2.0 + k * 4.0, y + 0.22, l.end.y - 1.0), Vector3(1.8, 0.44, 0.5))
		street.part("park_bench", Transform3D(Basis.IDENTITY, Vector3(l.position.x + 2.0 + k * 4.0, y, l.end.y - 1.0)), Color.WHITE, 0.4)
#endregion


#region The tunnel and the edges
func _tunnel() -> void:
	var t := TUNNEL
	deco.box("asphalt", Vector3(t.get_center().x, G + 0.006, t.get_center().y), Vector3(t.size.x - 0.2, 0.012, t.size.y))
	for k in 8:
		deco.box("road_marking", Vector3(t.get_center().x, G + 0.014, t.end.y - 3.0 - k * 6.0), Vector3(0.15, 0.006, 3.0))
	for x in [t.position.x + 0.01, t.end.x - 0.01]:
		deco.box("tunnel_tile", Vector3(x, 1.6, t.get_center().y), Vector3(0.02, 3.2, t.size.y))
		for k in 4:
			deco.box("exit_green", Vector3(x + (0.02 if x < t.get_center().x else -0.02), 2.4, t.end.y - 8.0 - k * 12.0), Vector3(0.02, 0.3, 0.6))
	for k in 10:   # the ceiling lights, dead but two
		deco.box("emissive_amber" if k == 2 or k == 6 else "black_metal", Vector3(t.get_center().x, TUNNEL_H - 0.05, t.end.y - 2.5 - k * 4.6), Vector3(0.4, 0.08, 1.6))
	# The portal: a frame round the opening.
	deco.box("concrete", Vector3(t.get_center().x, TUNNEL_H + 0.6, t.end.y + 0.15), Vector3(t.size.x + 2.0, 1.2, 0.3))
	for x in [t.position.x - 0.5, t.end.x + 0.5]:
		deco.box("concrete", Vector3(x, TUNNEL_H * 0.5, t.end.y + 0.15), Vector3(1.0, TUNNEL_H, 0.3))
	# Cars, the burned bus across both lanes, the collapse at the end.
	_car(Vector3(-155.0, G, -170.0), 1.5, "car_paint_silver", "zhonghe_s/tunnel_car_0")
	_car(Vector3(-149.0, G, -182.0), 1.7, "car_paint_blue", "zhonghe_s/tunnel_car_1")
	_car(Vector3(-153.5, G, -192.0), 1.2, "scorched", "")
	VehicleModels.leave(self, furn, VehicleModels.along_x(Vector3(t.get_center().x, G, -198.0), 0.25), "bus", "burnt")
	for k in 6:
		furn.box("concrete_dark", Vector3(t.position.x + 1.5 + k * 2.2, 0.9 + (k % 2) * 0.8, -203.5 + (k % 3) * 0.4), Vector3(2.6, 1.8 + (k % 3) * 0.9, 2.2), Basis(Vector3(0.3, 1, 0.2).normalized(), k * 0.5))
	for k in 3:
		furn.box("concrete_dark", Vector3(t.get_center().x - 4.0 + k * 4.0, 4.5, -204.4), Vector3(4.2, 4.0, 1.4), Basis(Vector3.BACK, (k - 1) * 0.3))
	furn.solid_box("steel_brushed", Vector3(t.position.x + 0.3, 0.9, -176.0 - 1.2), Vector3(0.4, 1.8, 0.8))   # the emergency phone
	street.part("sos_post", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(t.position.x + 0.3, G + 0.01, -177.2)), Color.WHITE, -0.6)
	_light(Vector3(t.get_center().x, 5.5, -170.0), Color(1.0, 0.3, 0.25), 0.6, 12.0)
	_light(Vector3(t.get_center().x, 5.5, -190.0), Color(1.0, 0.3, 0.25), 0.5, 12.0)


## The walls round the south: the west (school to summit), the south behind the summit, the east of the
## hospital's lot.
func _edges() -> void:
	_box(shell, "concrete", Rect2(AREA.position.x - 0.4, AREA.position.y, 0.4, AREA.size.y), G, HILL_TOP)
	_box(shell, "retaining", Rect2(AREA.position.x, AREA.position.y - 0.4, AREA.size.x, 0.4), G, HILL_TOP)


func _car(p: Vector3, rot: float, col: String, loot: String) -> void:
	var r := Basis(Vector3.UP, rot)
	var at := Transform3D(r * Basis(Vector3.UP, -PI * 0.5), p)
	if col == "scorched":
		VehicleModels.leave(self, furn, at, "hatchback", "burnt")
		return
	VehicleModels.leave(self, furn, at, col, "boot" if loot != "" else "")
	if loot != "":
		_loot.append([loot] + VehicleModels.boot_of(at) + ["car_boot", "Car boot"])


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
		push_error("ZhongheSouth: cannot read %s" % SIGNAGE)
		return
	for s in data["signs"]:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var n := XinyiSouthDressing._normal(s.faces)
		var w : float = s.width
		if String(s.kind) == "shop":   # painted boards (WP-208)
			street.hang("south:" + String(s.id), pos, n, w)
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
