class_name MrtStation
extends Node3D
## Songshou station (松壽站, an invented MRT station; WP-072) under Xinyi Road, south-west of Taipei 101:
## the street entrance on the south pavement, a passage, the concourse (fare gates, ticket machines, the
## service centre, a kiosk, lockers), stairs and a stopped escalator down to an island platform, two
## tracks with a stalled train (walkable: its platform doors stuck open), the short east tunnel
## (collapsed) and, from stage 2, the west tunnel towards Xinyi Anhe and Daan: two single-track tubes
## with low walkways, four cross-passages (the first reached by a staff door at the platform's west end),
## a maintenance room with the crew's log, a ventilation shaft, an abandoned work cart, and the flood
## gates at the far end, shut and dead: the way on for Act 2 (marker MrtWestGate). WP-076 stage 1: a hand winch
## lifts them (its handle in the maintenance cabinet); beyond, the tubes run on to a roof fall, and an
## emergency door leads by a corridor and the escape stair up into Xinyi Anhe's exit 2 in the Anhe lanes.
##
## Dark: the power is off. Emergency lights and the signs glow; a reflection probe gives the station its
## own dim ambient light instead of the sky's. Built under its own navigation region; its infected spawn
## zones join Xinyi South's population (one budget for the district).
##
## Coordinates are Taipei's (origin = the tower's centre, +X east, -Z north); the road surface is y 0, the
## pavement 0.15.

const NAME := "Songshou"
const NAME_ZH := "松壽"
const PAVE := T101SiteLayout.SIDEWALK_HEIGHT
## Street entrance: a glass canopy on the south pavement of Xinyi Road; the stair runs down northwards.
const ENTRANCE := Rect2(-187.2, 96.5, 4.4, 9.0)        # the stair's opening in the pavement (x, z)
const STAIR_X0 := -187.0
const STAIR_X1 := -183.0
## Concourse (upper level) and platform level.
const CON := Rect2(-235.0, 62.0, 90.0, 26.0)            # x -235..-145, z 62..88
const CON_FLOOR := -5.0
const CON_CEIL := -1.2
const BOX := Rect2(-250.0, 62.0, 120.0, 26.0)           # platform level, x -250..-130
const PLAT := Rect2(-250.0, 70.0, 120.0, 10.0)          # island platform, z 70..80
const PLAT_FLOOR := -12.0
const TRACK_BED := -13.1
const SLAB_BOTTOM := -6.2                               # platform ceiling / concourse slab
const TUNNEL_H := 5.6
const TRACKS := [Vector2(63.0, 69.5), Vector2(80.5, 87.0)]   # z ranges of the north and south track
const WEST_END := -520.0                                # the flood gates at the west tunnel's far end
const RAIL_Z := [67.9, 82.1]                            # track centrelines (a train is 3 m wide)
const WALKWAY_H := 0.3                                  # low walkway on each tube's outer side
const TUBE_DOOR_H := 3.0                                # openings from the tubes into the cross-passages
const ROOM_CEIL := TRACK_BED + 3.7                      # cross-passages, the staff corridor, the service room
## Cross-passages between the tubes (x ranges; z between the tubes' inner walls, 69.8..80.2).
const PASSAGES := [Vector2(-258.0, -255.5), Vector2(-341.25, -338.75), Vector2(-431.25, -428.75), Vector2(-508.25, -505.75)]
const END_DOOR := Vector2(74.0, 76.0)                   # staff door at the platform's west end (z), down to passage 0
const SERVICE := Rect2(-348.9, 71.0, 7.35, 8.0)         # maintenance room (interior), off passage 1
const SERVICE_DOOR := Vector2(74.2, 75.8)
const SHAFT := Rect2(-386.5, 64.75, 3.0, 3.0)           # ventilation shaft over the north tube
const CART := Rect2(-455.0, 66.6, 6.0, 2.6)             # abandoned work cart on the north track
## The stalled train on the south track: four cars, a driver's cab at each end.
const TRAIN_X0 := -238.0
const CAR_LEN := 19.0
const CAR_GAP := 0.6
const CAR_W := 3.0
const CAR_ROOF := PLAT_FLOOR + 2.4                      # inside ceiling
## Door tops (doors, gangways, the cab door): the navigation mesh needs 2 m clear after rounding to its
## 0.25 m voxels, so a 2.0 m opening comes out at 1.75 m and blocks it.
const DOOR_TOP := PLAT_FLOOR + 2.25
const CAB_LEN := 1.8
const DOOR_W := 1.7                                     # wide enough for the navigation mesh (0.5 m clearance a side)
const GANGWAY_W := 1.6
const EAST_END := -100.0
## Stair and escalator between the levels (down westwards).
const STAIR := Rect2(-201.0, 72.5, 12.0, 4.0)
const ESCALATOR := Rect2(-201.0, 77.0, 12.0, 2.0)
const WALL_T := 0.3
## The fare gates (WP-204): a line of cabinets between the hall one comes into and the stair down, a fence from it to both end walls.
const GATE_LINE := 80.4                                 # z
const GATES_X := Vector2(-188.4, -175.6)
const GATE_STEP := 1.6
const BOOTH := Rect2(-175.0, 79.0, 5.0, 4.0)            # the information desk's room, at the line's east end
## The hung ceilings' undersides.
const CON_HUNG := CON_CEIL - 0.12
const PLAT_HUNG := PLAT_FLOOR + 4.3
## Loot: [id, prefab, position, facing, table, label].
const CONTAINERS := [
	["mrt/service_desk", "drawer_unit", Vector3(-172.5, CON_FLOOR, 80.8), Vector3(0, 0, 1), "office_desk", "Service centre desk"],
	["mrt/kiosk_shelf_0", "shelf", Vector3(-158.0, CON_FLOOR, 86.9), Vector3(0, 0, -1), "convenience_shelf", "Station kiosk shelf"],
	["mrt/kiosk_shelf_1", "shelf", Vector3(-155.5, CON_FLOOR, 86.9), Vector3(0, 0, -1), "snacks", "Station kiosk shelf"],
	["mrt/locker_0", "locker", Vector3(-221.9, CON_FLOOR, 87.55), Vector3(0, 0, -1), "apartment_bedroom", "Coin locker"],
	["mrt/locker_1", "locker", Vector3(-220.8, CON_FLOOR, 87.55), Vector3(0, 0, -1), "office_desk", "Coin locker"],
	["mrt/platform_bag", "bag", Vector3(-224.0, PLAT_FLOOR, 74.2), Vector3(0, 0, 1), "car_boot", "Dropped bag"],
	["mrt/train_bag", "bag", Vector3(-150.0, PLAT_FLOOR, 78.6), Vector3(0, 0, -1), "store_back_room", "Abandoned suitcase"],
	# Stage 2: the train, the tunnel, the maintenance room.
	["mrt/train_seat_bag_0", "bag", Vector3(-205.0, PLAT_FLOOR, 83.0), Vector3(0, 0, -1), "apartment_bedroom", "Bag left on a seat"],
	["mrt/train_seat_bag_1", "bag", Vector3(-186.0, PLAT_FLOOR, 81.2), Vector3(0, 0, 1), "snacks", "Shopping bag"],
	["mrt/train_cab_bag", "bag", Vector3(-236.9, PLAT_FLOOR, 83.0), Vector3(1, 0, 0), "car_boot", "Driver's bag"],
	["mrt/tunnel_bag_0", "bag", Vector3(-302.0, TRACK_BED + WALKWAY_H, 63.6), Vector3(0, 0, 1), "apartment_bedroom", "Dropped backpack"],
	["mrt/tunnel_bag_1", "bag", Vector3(-418.0, TRACK_BED + WALKWAY_H, 86.4), Vector3(0, 0, -1), "snacks", "Dropped bag"],
	["mrt/service_cabinet", "cabinet", Vector3(-343.2, TRACK_BED, 78.7), Vector3(0, 0, -1), "mrt_maintenance", "Maintenance cabinet", [WINCH_HANDLE]],
	["mrt/service_locker", "locker", Vector3(-345.6, TRACK_BED, 78.75), Vector3(0, 0, -1), "office_desk", "Staff locker"],
]
## Infected: [id, rect, y, max, respawn, variant]. One budget with Xinyi South.
const SPAWN_ZONES := [
	[&"mrt_concourse", Rect2(-230.0, 64.0, 55.0, 22.0), CON_FLOOR, 2, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"mrt_platform", Rect2(-245.0, 71.0, 110.0, 8.0), PLAT_FLOOR, 3, InfectedSpawnZone.Respawn.AFTER_TIME, ""],
	[&"mrt_tunnel_west", Rect2(-284.0, 64.5, 30.0, 4.5), TRACK_BED, 2, InfectedSpawnZone.Respawn.NEVER, "crawler"],
	[&"mrt_train", Rect2(-234.0, 81.3, 70.0, 1.6), PLAT_FLOOR, 2, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"mrt_service", Rect2(-348.0, 72.0, 5.0, 5.0), TRACK_BED, 1, InfectedSpawnZone.Respawn.NEVER, ""],
	[&"mrt_tunnel_deep", Rect2(-500.0, 81.0, 110.0, 4.5), TRACK_BED, 3, InfectedSpawnZone.Respawn.NEVER, ""],
]
const LOG_TEXT := "The maintenance crew's log, day 2: \"04:10 traction power lost Songshou to Xinyi Anhe. Train 117 stopped at Songshou, doors held open. 04:40 passengers walked out west along the north tube. 05:15 flood gates dropped on the alarm, no power to lift them. Wong went to look at the noise in the south tube. Not back.\""
const GATE_TEXT := "The flood gate is down. Its control box is dead: no power to lift it. Beyond it the line runs on to Xinyi Anhe and Daan. There is a hand winch on the south wall."
## WP-076 stage 1: the way on. Beyond the gates the tubes run on to a roof fall at FALL_X; an emergency door
## in the south tube (ESCAPE_DOOR, x) opens on a corridor south to the escape stair (ESC_SHAFT) that climbs
## ESC_LEVELS storeys to the pavement inside Xinyi Anhe's exit 2 (AnheLanes). The gates' hand winch wants
## its crank handle (in the maintenance cabinet).
const FAR_END := -562.0
const FALL_X := -557.0
const ESCAPE_DOOR := Vector2(-553.4, -550.6)
const ESC_FLOOR := TRACK_BED + WALKWAY_H
const ESC_SHAFT := Rect2(-554.2, 106.2, 4.4, 10.8)
const ESC_LEVELS := 4
const WINCH := Vector3(WEST_END + 3.0, TRACK_BED + WALKWAY_H + 1.0, 86.8)
const WINCH_HANDLE := &"mrt_winch_handle"
const CRANK_TIME := 14.0
const GATE_RISE := 4.6
## Shut in beyond the gates: they come under them as they rise.
const GATE_BEYOND := [Vector3(-534.0, TRACK_BED, 84.2), Vector3(-538.0, TRACK_BED, 66.0), Vector3(-543.0, TRACK_BED, 83.4)]
const WINCH_TEXT := "A hand winch for the flood gates. Its crank handle is missing: the crew will have kept it somewhere close."


var navigation : NavigationAutoBaker
var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var street : StreetKit        # the station's parts (WP-204, tools/assets/street/modules_mrt.py)
var above : StreetKit         # and those on the pavement
var room : RoomKit
var lights : Array[Light3D] = []
var containers : Array[LootContainer] = []
var zones : Array[InfectedSpawnZone] = []
var probe : ReflectionProbe
var props : Array[StaticBody3D] = []
var geo : Node3D
## WP-076: the flood gates (0 shut, 1 up), the winch being turned.
var gates : Array[Node3D] = []
var gate_amount := 0.0
var cranking := false
var _flag_poll := 0.0

signal gate_opened


static func ground_holes() -> Array[Rect2]:
	return [ENTRANCE]


func _ready() -> void:
	name = "MrtStation"
	add_to_group(&"mrt_station")
	shell.hides = true
	for k in [shell, furn]:
		T101Materials.apply(k, ["concrete", "concrete_dark", "terrazzo", "white_paint", "steel_brushed", "black_metal",
			"glass_clear", "granite_dark", "yellow_paint", "rubber", "wall_plaster", "ceiling", "car_glass", "frame_metal",
			"car_paint_blue"])
	deco.collide = false
	T101Materials.apply(deco, ["steel_brushed", "black_metal", "yellow_paint", "emissive_sign_red", "emissive_sign_green",
		"emissive_sign_blue", "emissive_amber", "emissive_white", "screen", "concrete_dark", "rubber", "car_paint_blue", "glass_clear",
		"concrete", "white_paint", "car_glass", "water"])
	StreetKit.clothe([shell, furn, deco], TRACK_BED, 7.0, TRACK_BED, {"concrete": "raw", "wall_plaster": "indoor_metro", "track_wall": "indoor_metro_dark", "white_paint": "indoor_office", "soffit": "indoor_home_white"})
	shell.set_material("wall_plaster", StreetKit.wall_material("indoor_metro", CON_FLOOR, 7.0, CON_FLOOR))
	shell.set_material("room_wall", StreetKit.wall_material("indoor_office", TRACK_BED, 7.0, TRACK_BED))
	shell.set_material("terrazzo", StreetKit.room_tiles(Color(0.46, 0.455, 0.44), 0.6, Color(0.20, 0.195, 0.19), 0.42, 0.55, 0.004))
	shell.set_material("concrete_dark", StreetKit.wall_material("raw", TRACK_BED, 7.0, TRACK_BED))
	for m : Array in [["step", Color(0.20, 0.20, 0.205), 0.75, 0.0], ["esc_step", Color(0.30, 0.305, 0.31), 0.45, 0.6], ["nosing", Color(0.34, 0.28, 0.13), 0.7, 0.0], ["line_red", Color(0.68, 0.05, 0.07), 0.45, 0.0],
			["pillar", Color(0.60, 0.605, 0.60), 0.42, 0.25], ["car_white", Color(0.70, 0.71, 0.70), 0.38, 0.0], ["car_floor", Color(0.16, 0.17, 0.18), 0.75, 0.0], ["car_lamp", Color(0.62, 0.63, 0.60), 0.5, 0.0]]:
		var sm := StandardMaterial3D.new()
		sm.resource_name = m[0]
		sm.albedo_color = m[1]
		sm.roughness = m[2]
		sm.metallic = m[3]
		for k in [furn, deco]:
			k.set_material(m[0], sm)
	shell.set_material("soffit", StreetKit.wall_material("indoor_home_white", TRACK_BED, 7.0, TRACK_BED))
	street = StreetKit.new(null, 72)
	above = StreetKit.new(null, 73)
	room = RoomKit.new(street, furn, deco)
	navigation = NavigationAutoBaker.new()
	navigation.name = "Navigation"
	navigation.bake_bounds = AABB(Vector3(FAR_END - 2.0, TRACK_BED - 1.0, 60.0), Vector3(EAST_END - FAR_END + 4.0, PAVE - TRACK_BED + 2.5, ESC_SHAFT.end.y + 2.0 - 60.0))
	navigation.partition_type = NavigationMesh.SAMPLE_PARTITION_LAYERS   # WP-076: the escape stair's storeys (D-114)
	add_child(navigation)
	geo = Node3D.new()
	geo.name = "Geometry"
	navigation.add_child(geo)
	_entrance()
	_passage()
	_concourse()
	_platform_level()
	_tunnels()
	_west_tunnel()
	_train()
	_levels_link()
	street.build_into(geo, "Station")
	for n in geo.get_children():   # its cells end under the road: what is above does not count as in them
		if n is MultiMeshInstance3D and n.custom_aabb.size.y > 0.0:
			n.custom_aabb.size.y = minf(n.custom_aabb.size.y, -0.9 - n.custom_aabb.position.y)
	above.build_into(geo, "Entrance")
	shell.build_into(geo, "Shell", true, 1)
	furn.build_into(geo, "Furniture", true, 1)
	deco.build_into(geo, "Detail", false)
	for c in CONTAINERS:
		var guaranteed : Array[StringName] = []
		if c.size() > 6:
			guaranteed.assign(c[6])
		var lc := InteriorKit.container(geo, c[1], c[2], c[3], c[0], load("res://game/items/loot_tables/%s.tres" % c[4]), c[5], guaranteed)
		containers.append(lc)
	_lights()
	_markers()
	_props()


func _exit_tree() -> void:
	if T101Lighting.underground != 0.0:
		T101Lighting.underground = 0.0


## The sky's light and haze fade out on the way down the entrance stair (T101Lighting.underground).
## Also puts the flood gates up once a load says they were opened.
func _process(delta: float) -> void:
	_flag_poll -= delta
	if _flag_poll <= 0.0:
		_flag_poll = 1.0
		if gate_amount < 1.0 and !cranking and _flag_set("mrt_gate_open"):
			gate_amount = 1.0
			_place_gates()
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	var u := 0.0
	if p:
		var q := p.global_position
		var esc := Rect2(ESCAPE_DOOR.x - 1.5, 86.0, ESCAPE_DOOR.y - ESCAPE_DOOR.x + 3.0, ESC_SHAFT.end.y - 86.0 + 0.5)
		if (q.x > FAR_END - 2.0 and q.x < EAST_END + 2.0 and q.z > BOX.position.y - 2.0 and q.z < ENTRANCE.end.y + 0.5) or esc.has_point(Vector2(q.x, q.z)):
			u = clampf((PAVE - (q.y - 1.0)) / 3.5, 0.0, 1.0)   # feet 1 m below the body's centre
	if absf(u - T101Lighting.underground) > 0.03 or (u == 0.0 and T101Lighting.underground != 0.0) or (u == 1.0 and T101Lighting.underground != 1.0):
		T101Lighting.underground = u
		var lighting := get_tree().get_first_node_in_group(&"environment_controller")
		if lighting and lighting.has_method("refresh_atmosphere"):
			lighting.refresh_atmosphere()


## Puts a part of the station at [param at] turned by [param yaw] (its front to +z), stretched by [param size]; [param old] how worn.
func _p(what: String, at: Vector3, yaw := 0.0, size := Vector3.ONE, old := 0.25, own := Color.WHITE) -> void:
	street.part(what, Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(size), at), own, -old)


## A part and what stops the player in it.
func _solid(what: String, at: Vector3, yaw: float, takes: Vector3, old := 0.25) -> void:
	_p(what, at, yaw, Vector3.ONE, old)
	furn.solid_box("steel_brushed", at + Vector3(0, takes.y * 0.5, 0), takes, Basis(Vector3.UP, yaw))


## Adds the station's spawn zones to a population manager (Xinyi South's: one budget for the district).
func add_zones_to(pop: PopulationManager) -> void:
	for z in SPAWN_ZONES:
		var zone := InfectedSpawnZone.new()
		zone.name = String(z[0])
		zone.zone_id = z[0]
		var r : Rect2 = z[1]
		zone.size = Vector3(r.size.x, 3.0, r.size.y)
		zone.max_count = z[3]
		zone.respawn = z[4]
		if z[5] != "":
			zone.settings = load("res://game/characters/infected/variants/%s.tres" % z[5])
		pop.add_child(zone)
		zone.global_position = Vector3(r.get_center().x, float(z[2]) + 1.5, r.get_center().y)
		zones.append(zone)


#region Street entrance and passage
func _entrance() -> void:
	var e := ENTRANCE
	var top := PAVE
	# The stair: a 30-degree ramp (what the player and navigation walk on) dressed with steps.
	var run := e.size.y
	var drop := top - CON_FLOOR
	var ang := atan2(drop, run)
	var len_ := sqrt(run * run + drop * drop)
	var mid := Vector3((STAIR_X0 + STAIR_X1) * 0.5, (top + CON_FLOOR) * 0.5 - 0.1, e.position.y + run * 0.5)
	shell.box("granite_dark", mid, Vector3(STAIR_X1 - STAIR_X0, 0.2, len_), Basis(Vector3.RIGHT, -ang))
	# Steps on the ramp (seen, not walked: the ramp under them is the collision).
	var steps := int(round(drop / 0.17))
	var rise := drop / steps
	var tread := run / steps
	for i in steps:
		var z := e.position.y + tread * (float(i) + 0.5)
		var ytop := CON_FLOOR + rise * (i + 1)
		deco.box("step", Vector3(mid.x, ytop - rise * 0.5, z), Vector3(STAIR_X1 - STAIR_X0 - 0.02, rise, tread))
		deco.box("nosing", Vector3(mid.x, ytop + 0.003, z - tread * 0.42), Vector3(STAIR_X1 - STAIR_X0 - 0.04, 0.006, 0.05))
	# Side walls down to the passage, flush with the pavement.
	for x in [e.position.x + 0.1, e.end.x - 0.1]:
		shell.box("wall_plaster", Vector3(x, (CON_FLOOR + top) * 0.5 - 0.05, e.get_center().y), Vector3(0.2, top - CON_FLOOR - 0.1, run))
	# Lintel over the passage end (below the pavement surface).
	shell.box("wall_plaster", Vector3(e.get_center().x, (CON_CEIL + 0.05) * 0.5, e.position.y - 0.095), Vector3(e.size.x, 0.05 - CON_CEIL, 0.21))   # 1 cm before the passage ceiling's end
	# The shelter over it: a granite kerb, steel posts, a sloping roof with the station's name (mrt_entrance); its glass; the sign beside it.
	var cz := e.get_center().y
	above.part("mrt_entrance", Transform3D(Basis.IDENTITY, Vector3(e.get_center().x, top, cz)), Color.WHITE, 0.35)
	for x in [e.get_center().x - 2.30, e.get_center().x + 2.30]:
		furn.solid_box("granite_dark", Vector3(x, top + 1.45, cz), Vector3(0.24, 2.9, 9.24))
		deco.box("glass_clear", Vector3(x, top + 1.72, cz), Vector3(0.02, 2.24, run - 0.1))
	furn.solid_box("granite_dark", Vector3(e.get_center().x, top + 1.6, e.position.y - 0.08), Vector3(e.size.x + 0.44, 3.2, 0.24))
	deco.box("glass_clear", Vector3(e.get_center().x, top + 1.55, e.position.y - 0.02), Vector3(e.size.x + 0.2, 1.85, 0.02))
	above.part("mrt_pylon", Transform3D(Basis.IDENTITY, Vector3(e.position.x - 1.0, top, e.end.y + 0.5)), Color.WHITE, 2.3)
	furn.solid_box("granite_dark", Vector3(e.position.x - 1.0, top + 1.7, e.end.y + 0.5), Vector3(0.6, 3.4, 0.28))
	above.part("mrt_closed", Transform3D(Basis(Vector3.UP, 0.35), Vector3(STAIR_X1 - 0.55, top, e.end.y + 0.55)), Color.WHITE, 0.5)
	# Handrails, on brackets.
	for x in [STAIR_X0 + 0.10, STAIR_X1 - 0.10]:
		for h in [0.65, 0.95]:
			deco.tube("steel_brushed", Vector3(x, CON_FLOOR + h, e.position.y), Vector3(x, top + h, e.end.y), 0.022, 8)
		for k in 6:
			var t := (k + 0.5) / 6.0
			deco.box("steel_brushed", Vector3(x + signf(x - e.get_center().x) * 0.03, lerpf(CON_FLOOR, top, t) + 0.80, lerpf(e.position.y, e.end.y, t)), Vector3(0.06, 0.34, 0.03))


func _passage() -> void:
	var z0 := CON.end.y
	var z1 := ENTRANCE.position.y
	var cx := (STAIR_X0 + STAIR_X1) * 0.5
	var w := STAIR_X1 - STAIR_X0
	shell.box("terrazzo", Vector3(cx, CON_FLOOR - 0.6, (z0 + z1) * 0.5), Vector3(w, 1.2, z1 - z0))
	shell.box("concrete", Vector3(cx, CON_CEIL + 0.5, (z0 + z1) * 0.5), Vector3(w + 0.4, 1.0, z1 - z0))
	for x in [STAIR_X0 - 0.1, STAIR_X1 + 0.1]:
		shell.box("wall_plaster", Vector3(x, (CON_FLOOR + CON_CEIL) * 0.5, (z0 + z1) * 0.5), Vector3(0.2, CON_CEIL - CON_FLOOR, z1 - z0))
	for k in 3:   # WP-204: the hung ceiling, advertisements, the blind's strip
		_p("mrt_ceil", Vector3(cx, CON_HUNG, z0 + 1.42 + k * 2.83), PI * 0.5, Vector3(0.943, 1, 1.333), 0.3)
	_p("mrt_ad_tea", Vector3(STAIR_X0 + 0.002, CON_FLOOR + 1.75, z0 + 2.4), PI * 0.5)
	_p("mrt_ad_clinic", Vector3(STAIR_X0 + 0.002, CON_FLOOR + 1.75, z0 + 6.0), PI * 0.5)
	_p("mrt_map", Vector3(STAIR_X1 - 0.002, CON_FLOOR + 1.62, z0 + 4.2), -PI * 0.5)
	_p("mrt_exit_lamp", Vector3(cx, CON_HUNG - 0.33, z1 - 1.0))
	for k in 3:
		_p("mrt_yellow_way", Vector3(cx, CON_FLOOR, z0 - 1.5 + 3.0 * k + 1.4), PI * 0.5)


#endregion


#region Concourse
func _concourse() -> void:
	var c := CON
	var h := CON_CEIL - CON_FLOOR
	# Floor: the slab over the platform level, with the stairwell open.
	for q in T101Rects.subtract(BOX, [STAIR.grow_individual(0, 0, 0, 0), ESCALATOR]):
		shell.box("terrazzo", Vector3(q.get_center().x, (SLAB_BOTTOM + CON_FLOOR) * 0.5, q.get_center().y), Vector3(q.size.x, CON_FLOOR - SLAB_BOTTOM, q.size.y))
	# Ceiling (below the road).
	shell.box("concrete", Vector3(c.get_center().x, CON_CEIL + 0.5, c.get_center().y), Vector3(c.size.x, 1.0, c.size.y))
	# Walls; the passage opening on the south wall.
	var y := (CON_FLOOR + CON_CEIL) * 0.5
	shell.box("wall_plaster", Vector3(c.position.x - WALL_T * 0.5, y, c.get_center().y), Vector3(WALL_T, h, c.size.y))
	shell.box("wall_plaster", Vector3(c.end.x + WALL_T * 0.5, y, c.get_center().y), Vector3(WALL_T, h, c.size.y))
	shell.box("wall_plaster", Vector3(c.get_center().x, y, c.position.y - WALL_T * 0.5), Vector3(c.size.x + 2 * WALL_T, h, WALL_T))
	var gap0 := STAIR_X0 - 0.2
	var gap1 := STAIR_X1 + 0.2
	shell.box("wall_plaster", Vector3((c.position.x + gap0) * 0.5, y, c.end.y + WALL_T * 0.5), Vector3(gap0 - c.position.x + WALL_T, h, WALL_T))
	shell.box("wall_plaster", Vector3((gap1 + c.end.x) * 0.5, y, c.end.y + WALL_T * 0.5), Vector3(c.end.x - gap1 + WALL_T, h, WALL_T))
	# Pillars, steel at the foot, the station's name round them.
	for x in range(-225, -150, 12):
		for z in [67.0, 83.0]:
			furn.box("pillar", Vector3(x, y, z), Vector3(0.8, h, 0.8))
			_p("mrt_pillar", Vector3(x, CON_FLOOR, z))
	_hung(Rect2(c.position.x, c.position.y, c.size.x, c.size.y), CON_HUNG, Vector2i(30, 9), Rect2())
	_fare_line()
	_hall()
	TorchHook.put(self, "mrt", Vector3(-189.0, CON_FLOOR + 1.5, 83.42), 0.0).near = 6.0      # on the pillar one sees from the stair, for who has come without (WP-246)


## The hung ceiling over [param r], its underside at [param y], in n.x by n.y panels, but for those over [param open]; here and there a panel has
## come down.
func _hung(r: Rect2, y: float, n: Vector2i, open: Rect2) -> void:
	var step := Vector2(r.size.x / n.x, r.size.y / n.y)
	for i in n.x:
		for k in n.y:
			var q := Rect2(r.position + Vector2(i, k) * step, step)
			if open.has_area() and q.intersects(open):
				continue
			var at := Vector3(q.get_center().x, y, q.get_center().y)
			if street.rng.randf() < 0.035:
				_p("mrt_ceil_end", at, 0.0 if street.rng.randf() < 0.5 else PI, Vector3(step.x / 3.0, 1, 1), 0.5)
				continue
			_p("mrt_ceil", at, 0.0, Vector3(step.x / 3.0, 1, step.y / 3.0), 0.3)
			if (i + k * 3) % 11 == 4:
				_p("mrt_dome", at + Vector3(0.4, 0.0, step.y * 0.36))


## The fare gates: cabinets with 1.3 m lanes, one walked past along z; a glass fence from the line to both ends of the hall; the information desk.
func _fare_line() -> void:
	var x := GATES_X.x
	while x < GATES_X.y + 0.01:
		_p("mrt_gate", Vector3(x, CON_FLOOR, GATE_LINE), -PI * 0.5)
		furn.solid_box("steel_brushed", Vector3(x, CON_FLOOR + 0.5, GATE_LINE), Vector3(0.28, 1.0, 1.42))
		x += GATE_STEP
	for f in [Vector2(CON.position.x, GATES_X.x - 0.14), Vector2(BOOTH.end.x, CON.end.x)]:
		_fence(Vector3(f.x, CON_FLOOR, GATE_LINE), Vector3(f.y, CON_FLOOR, GATE_LINE))
	var b := BOOTH
	var h := CON_HUNG - CON_FLOOR
	var y := CON_FLOOR + h * 0.5
	_p("mrt_booth", Vector3(b.get_center().x, CON_FLOOR, b.end.y - 0.10))
	furn.solid_box("white_paint", Vector3(b.get_center().x, CON_FLOOR + 0.55, b.end.y - 0.2), Vector3(b.size.x, 1.1, 0.5))
	furn.box("glass_clear", Vector3(b.get_center().x, CON_FLOOR + 1.85, b.end.y - 0.10), Vector3(b.size.x - 0.2, 1.4, 0.03))
	furn.box("white_paint", Vector3(b.position.x + 0.1, y, b.get_center().y), Vector3(0.2, h, b.size.y))
	furn.box("white_paint", Vector3(b.end.x - 0.1, y, b.end.y - 0.6), Vector3(0.2, h, 1.2))
	furn.box("white_paint", Vector3(b.get_center().x, CON_HUNG - 0.5, b.end.y - 0.10), Vector3(b.size.x - 0.4, 1.0, 0.16))
	_p("mrt_hang_help", Vector3(b.get_center().x, CON_HUNG - 0.79, b.end.y + 0.9))
	_p("mrt_aed", Vector3(b.position.x - 0.002, CON_FLOOR + 1.0, b.end.y - 1.0), -PI * 0.5)
	room.put("file_cabinets", Vector3(b.position.x + 0.55, CON_FLOOR, b.position.y + 1.1), PI * 0.5)
	_p("chair_garden", Vector3(b.get_center().x + 0.7, CON_FLOOR, b.end.y - 1.1), PI)


## A fence of glass between steel posts, 1.1 m high.
func _fence(a: Vector3, b: Vector3) -> void:
	var d := b - a
	var along := absf(d.x) > absf(d.z)
	furn.solid_box("steel_brushed", (a + b) * 0.5 + Vector3(0, 0.55, 0), Vector3(absf(d.x) if along else 0.08, 1.1, 0.08 if along else absf(d.z)))
	deco.box("glass_clear", (a + b) * 0.5 + Vector3(0, 0.56, 0), Vector3(absf(d.x) if along else 0.014, 0.86, 0.014 if along else absf(d.z)))
	for h in [0.08, 1.06]:
		deco.box("steel_brushed", (a + b) * 0.5 + Vector3(0, h, 0), Vector3(absf(d.x) if along else 0.05, 0.05, 0.05 if along else absf(d.z)))
	var n := maxi(roundi(d.length() / 1.5), 1)
	for k in n + 1:
		deco.box("steel_brushed", a + d * (float(k) / n) + Vector3(0, 0.54, 0), Vector3(0.045, 1.08, 0.045))


## What stands in the concourse: ticket machines, the newsstand, lockers, benches, bins, maps, advertisements, the signs that hang there.
func _hall() -> void:
	var c := CON
	var south := c.end.y
	var north := c.position.y
	for i in 4:
		_solid("mrt_ticket", Vector3(-180.4 + i * 1.4, CON_FLOOR, south - 0.31), PI, Vector3(1.04, 1.86, 0.56))
	_p("mrt_map", Vector3(-191.2, CON_FLOOR + 1.62, south - 0.002), PI)
	_solid("mrt_kiosk", Vector3(-156.8, CON_FLOOR, 85.6), PI, Vector3(5.0, 1.02, 0.6))
	for k : Array in [[-218.45, 0.0], [-224.6, 0.0]]:
		_solid("mrt_lockers", Vector3(k[0], CON_FLOOR, south - 0.30), PI, Vector3(2.7, 1.9, 0.58))
	for x in [-212.5, -204.5]:
		_solid("mrt_bench", Vector3(x, CON_FLOOR, south - 0.62), PI, Vector3(2.4, 0.46, 0.5))
	_solid("mrt_bins", Vector3(-199.0, CON_FLOOR, south - 0.24), PI, Vector3(1.35, 1.0, 0.42))
	_solid("mrt_bins", Vector3(-167.0, CON_FLOOR, south - 0.24), PI, Vector3(1.35, 1.0, 0.42))
	_p("mrt_hydrant", Vector3(-208.5, CON_FLOOR + 0.12, south - 0.002), PI)
	_p("mrt_hydrant", Vector3(-206.0, CON_FLOOR + 0.12, north + 0.002))
	_p("mrt_hydrant", Vector3(-160.0, CON_FLOOR + 0.12, north + 0.002))
	_p("mrt_wc", Vector3(c.position.x + 0.002, CON_FLOOR, 70.5), PI * 0.5)
	var ads := ["mrt_ad_flat", "mrt_ad_tea", "mrt_ad_clinic"]
	var i := 0
	for x in [-228.5, -218.0, -212.5, -195.0, -183.0, -172.0, -152.0]:   # the north wall
		_p(ads[i % 3], Vector3(x, CON_FLOOR + 1.75, north + 0.002))
		i += 1
	for z in [66.5, 74.5]:
		_p(ads[i % 3], Vector3(c.end.x - 0.002, CON_FLOOR + 1.75, z), -PI * 0.5)
		i += 1
	# Boxed in by the last day here: the belts pulled across, a stand in the way, what people dropped.
	_p("mrt_belt", Vector3(-187.6, CON_FLOOR, 83.4), 0.12)
	_p("mrt_closed", Vector3(-181.2, CON_FLOOR, 84.4), PI - 0.3)
	for t : Array in [["litter_paper", -190.0, 84.9, 0.4], ["litter_paper", -178.0, 78.2, 2.0], ["litter_bag", -200.6, 86.6, 0.2], ["litter_box", -164.6, 87.2, 1.1], ["litter_case", -197.8, 70.6, 0.8], ["litter_paper", -214.0, 74.0, 1.7], ["litter_bag", -230.0, 66.0, 2.4], ["litter_paper", -160.0, 82.0, 0.9]]:
		_p(t[0], Vector3(t[1], CON_FLOOR, t[2]), t[3], Vector3.ONE, 0.5)
	# Signs over the way: down to the trains, out to the street.
	for x in [-186.0, -178.0]:
		_p("mrt_hang_way", Vector3(x, CON_HUNG - 0.79, GATE_LINE + 0.9))
	_p("mrt_hang_way", Vector3(STAIR.end.x + 1.6, CON_HUNG - 0.79, 75.6), PI * 0.5)
	_p("mrt_hang_exit", Vector3(-205.5, CON_HUNG - 0.79, 76.0), PI * 0.5)
	_p("mrt_hang_help", Vector3(-164.0, CON_HUNG - 0.79, 84.6))
	_p("mrt_exit_lamp", Vector3((STAIR_X0 + STAIR_X1) * 0.5, CON_HUNG - 0.33, south - 0.6))
	# The blind's strip: from the passage through a gate to the stair's head.
	var gx := GATES_X.x + GATE_STEP * 2.5
	for k in 4:
		_p("mrt_yellow_way", Vector3(gx, CON_FLOOR, south - 1.5 - k * 3.0), PI * 0.5)
	_p("mrt_yellow_way", Vector3(gx, CON_FLOOR, south - 12.62), PI * 0.5, Vector3(0.414, 1, 1))
	_p("mrt_yellow_way", Vector3(gx - 1.62, CON_FLOOR, south - 13.4))
	_p("mrt_yellow", Vector3(STAIR.end.x + 0.45, CON_FLOOR, STAIR.get_center().y), PI * 0.5, Vector3(4.0 / 3.0, 1, 1))


#endregion


#region Platform level
func _platform_level() -> void:
	var b := BOX
	# Track bed and the island platform.
	shell.box("concrete_dark", Vector3(b.get_center().x, TRACK_BED - 0.25, b.get_center().y), Vector3(b.size.x, 0.5, b.size.y))
	shell.box("terrazzo", Vector3(PLAT.get_center().x, (TRACK_BED + PLAT_FLOOR) * 0.5, PLAT.get_center().y), Vector3(PLAT.size.x, PLAT_FLOOR - TRACK_BED, PLAT.size.y), Basis.IDENTITY, true)
	# Side walls.
	var y := (TRACK_BED + SLAB_BOTTOM) * 0.5
	var h := SLAB_BOTTOM - TRACK_BED
	for z in [b.position.y - WALL_T * 0.5, b.end.y + WALL_T * 0.5]:
		shell.box("track_wall", Vector3(b.get_center().x, y, z), Vector3(b.size.x + 2 * WALL_T, h, WALL_T))
	# End walls with the two tunnel mouths.
	for x in [b.position.x - WALL_T * 0.5, b.end.x + WALL_T * 0.5]:
		var t0 : Vector2 = TRACKS[0]
		var t1 : Vector2 = TRACKS[1]
		var top := TRACK_BED + TUNNEL_H
		if x < b.get_center().x:   # west: the staff door down to the first cross-passage
			var dt := PLAT_FLOOR + 2.3
			shell.box("concrete", Vector3(x, y, (t0.y + END_DOOR.x) * 0.5), Vector3(WALL_T, h, END_DOOR.x - t0.y))
			shell.box("concrete", Vector3(x, y, (END_DOOR.y + t1.x) * 0.5), Vector3(WALL_T, h, t1.x - END_DOOR.y))
			shell.box("concrete", Vector3(x, (TRACK_BED + PLAT_FLOOR) * 0.5, 75.0), Vector3(WALL_T, PLAT_FLOOR - TRACK_BED, END_DOOR.y - END_DOOR.x))
			shell.box("concrete", Vector3(x, (dt + SLAB_BOTTOM) * 0.5, 75.0), Vector3(WALL_T, SLAB_BOTTOM - dt, END_DOOR.y - END_DOOR.x))
			_p("mrt_exit_lamp", Vector3(x + WALL_T * 0.5 + 0.05, dt + 0.32, 75.0), PI * 0.5)
		else:
			shell.box("concrete", Vector3(x, y, (t0.y + t1.x) * 0.5), Vector3(WALL_T, h, t1.x - t0.y))          # between the tunnels
		shell.box("concrete", Vector3(x, y, (b.position.y + t0.x) * 0.5), Vector3(WALL_T, h, t0.x - b.position.y))
		shell.box("concrete", Vector3(x, y, (t1.y + b.end.y) * 0.5), Vector3(WALL_T, h, b.end.y - t1.y))
		for t in TRACKS:
			shell.box("concrete", Vector3(x, (top + SLAB_BOTTOM) * 0.5, (t.x + t.y) * 0.5), Vector3(WALL_T, SLAB_BOTTOM - top, t.y - t.x))
	# Pillars down the middle of the platform, clear of the stairwell.
	for x in range(-244, -132, 10):
		if x > STAIR.position.x - 6.0 and x < STAIR.end.x + 2.0:   # clear of the stair and its foot
			continue
		furn.box("pillar", Vector3(x, (PLAT_FLOOR + SLAB_BOTTOM) * 0.5, PLAT.get_center().y), Vector3(0.8, SLAB_BOTTOM - PLAT_FLOOR, 0.8))
		_p("mrt_pillar", Vector3(x, PLAT_FLOOR, PLAT.get_center().y))
	# Platform screen doors: glazed frames with door gaps; a few are gone.
	for edge in [PLAT.position.y + 0.08, PLAT.end.y - 0.08]:
		var into := 1.0 if edge < PLAT.get_center().y else -1.0
		var x := PLAT.position.x + 2.0
		var i := 0
		while x < PLAT.end.x - 3.0:
			if !(i % 7 == 3):
				furn.box("glass_clear", Vector3(x + 1.0, PLAT_FLOOR + 1.0, edge), Vector3(2.0, 2.0, 0.03))
				_p("mrt_psd", Vector3(x + 1.0, PLAT_FLOOR, edge))
			if i % 2 == 0:
				_p("mrt_queue", Vector3(x + 2.9, PLAT_FLOOR, edge + into * 1.35), 0.0 if into > 0.0 else PI)
			x += 3.8
			i += 1
	for z in [PLAT.position.y + 0.42, PLAT.end.y - 0.42]:   # the warning strips along the edges
		for k in 39:
			_p("mrt_yellow", Vector3(PLAT.position.x + 3.0 + k * 3.0, PLAT_FLOOR, z))
	# The hung ceiling, open over the stair, with a white soffit round the opening.
	var well := Rect2(STAIR.position, Vector2(STAIR.size.x, ESCALATOR.end.y - STAIR.position.y))
	_hung(PLAT, PLAT_HUNG, Vector2i(40, 3), well.grow(-0.05))
	var hole := Rect2(-202.0, PLAT.position.y, 15.0, PLAT.size.y)   # the panels left out
	for w : Array in [[Vector3(hole.position.x, 0, hole.get_center().y), Vector3(0.12, 0, hole.size.y)], [Vector3(hole.end.x, 0, hole.get_center().y), Vector3(0.12, 0, hole.size.y)],
			[Vector3(hole.get_center().x, 0, hole.position.y), Vector3(hole.size.x, 0, 0.12)], [Vector3(hole.get_center().x, 0, hole.end.y), Vector3(hole.size.x, 0, 0.12)]]:
		deco.box("soffit", (w[0] as Vector3) + Vector3(0, (PLAT_HUNG + SLAB_BOTTOM) * 0.5, 0), (w[1] as Vector3) + Vector3(0, SLAB_BOTTOM - PLAT_HUNG, 0))
	for z in [PLAT.position.y, PLAT.end.y]:   # and along the tracks
		deco.box("soffit", Vector3(PLAT.get_center().x, (PLAT_HUNG + SLAB_BOTTOM) * 0.5, z), Vector3(PLAT.size.x, SLAB_BOTTOM - PLAT_HUNG, 0.10))
	# The track, the whole length (no collision).
	for rz : float in RAIL_Z:
		var tx := WEST_END + 3.5
		while tx < EAST_END - 2.0:
			_p("mrt_track", Vector3(tx, TRACK_BED, rz), 0.0, Vector3.ONE, 0.5)
			tx += 6.0
	# Benches, bins, boards, signs.
	for x in [-236.0, -226.0, -164.0, -154.0]:
		_solid("mrt_bench", Vector3(x, PLAT_FLOOR, PLAT.get_center().y + 1.6), 0.0, Vector3(2.4, 0.46, 0.5))
	for x in [-211.0, -169.0]:
		_solid("mrt_bins", Vector3(x, PLAT_FLOOR, PLAT.get_center().y), 0.0, Vector3(1.35, 1.0, 0.42))
	for x in [-229.0, -181.5, -159.0]:
		_p("mrt_next", Vector3(x, PLAT_HUNG - 0.86, 72.6), PI * 0.5)
		_p("mrt_next", Vector3(x, PLAT_HUNG - 0.86, 77.4), -PI * 0.5)
	_p("mrt_hang_exit", Vector3(-207.0, PLAT_HUNG - 0.79, 75.0), PI * 0.5)
	_p("mrt_hang_exit", Vector3(-176.0, PLAT_HUNG - 0.79, 75.0), -PI * 0.5)
	_p("mrt_hydrant", Vector3(b.position.x + 0.002, PLAT_FLOOR + 0.12, 72.0), PI * 0.5)
	_p("mrt_hydrant", Vector3(b.end.x - 0.002, PLAT_FLOOR + 0.12, 75.0), -PI * 0.5)
	_p("mrt_map", Vector3(b.end.x - 0.002, PLAT_FLOOR + 1.62, 72.4), -PI * 0.5)
	for t : Array in [["litter_paper", -219.0, 73.0, 0.4], ["litter_bag", -240.0, 77.6, 2.0], ["litter_case", -178.6, 73.2, 0.6], ["litter_paper", -157.0, 73.4, 1.2], ["litter_box", -143.0, 76.5, 0.2], ["litter_paper", -205.0, 71.8, 2.6]]:
		_p(t[0], Vector3(t[1], PLAT_FLOOR, t[2]), t[3], Vector3.ONE, 0.5)
	# On the walls over the tracks: the station's name, advertisements, the red line.
	for z in [b.position.y + 0.004, b.end.y - 0.004]:
		var yaw := 0.0 if z < b.get_center().y else PI
		deco.box("line_red", Vector3(b.get_center().x, PLAT_FLOOR + 2.72, z), Vector3(b.size.x - 1.0, 0.10, 0.03))
		var ads := ["mrt_ad_tea", "mrt_ad_flat", "mrt_ad_clinic"]
		var i := 0
		for x in range(-244, -132, 8):
			if i % 3 == 1:
				_p("mrt_name", Vector3(x, PLAT_FLOOR + 1.75, z), yaw)
			else:
				_p(ads[(i / 3 + i) % 3], Vector3(x, PLAT_FLOOR + 1.75, z), yaw)
			i += 1


func _levels_link() -> void:
	# Stair and the stopped escalator from the concourse (east, top) down to the platform (west, bottom).
	for rv in [STAIR, ESCALATOR]:
		var r : Rect2 = rv
		var run : float = r.size.x
		var drop := CON_FLOOR - PLAT_FLOOR
		var ang := atan2(drop, run)
		var len_ := sqrt(run * run + drop * drop)
		var key := "granite_dark" if r == STAIR else "steel_brushed"
		shell.box(key, Vector3(r.get_center().x, (CON_FLOOR + PLAT_FLOOR) * 0.5 - 0.1, r.get_center().y), Vector3(len_, 0.2, r.size.y), Basis(Vector3.FORWARD, -ang))
		var steps := int(round(drop / (0.17 if r == STAIR else 0.2)))
		var rise := drop / steps
		var tread := run / steps
		for i in steps:   # from the platform up to the concourse
			var x := r.position.x + tread * (float(i) + 0.5)
			var ytop := PLAT_FLOOR + rise * (i + 1)
			deco.box("step" if r == STAIR else "esc_step", Vector3(x, ytop - rise * 0.5, r.get_center().y), Vector3(tread, rise, r.size.y - (0.02 if r == STAIR else 0.36)))
			deco.box("nosing" if r == STAIR else "yellow_paint", Vector3(x - tread * 0.42, ytop + 0.003, r.get_center().y), Vector3(0.05, 0.006, r.size.y - (0.04 if r == STAIR else 0.40)))
		# The underside, seen from the platform.
		deco.box("soffit", Vector3(r.get_center().x, (CON_FLOOR + PLAT_FLOOR) * 0.5 - 0.30, r.get_center().y), Vector3(len_ - 0.9, 0.16, r.size.y + 0.10), Basis(Vector3.FORWARD, -ang))
	var run2 := STAIR.size.x
	var fall := CON_FLOOR - PLAT_FLOOR
	var slope := Basis(Vector3.FORWARD, -atan2(fall, run2))
	var long := sqrt(run2 * run2 + fall * fall)
	var mid := Vector3(STAIR.get_center().x, (CON_FLOOR + PLAT_FLOOR) * 0.5, 0)
	# The escalator's sides; the string between it and the stair, and the stair's own.
	_p("mrt_esc_side", Vector3(mid.x, CON_FLOOR, ESCALATOR.position.y + 0.12))
	_p("mrt_esc_side_b", Vector3(mid.x, CON_FLOOR, ESCALATOR.end.y - 0.12))
	for z in [ESCALATOR.position.y + 0.06, ESCALATOR.end.y - 0.06]:
		furn.solid_box("steel_brushed", mid + Vector3(0, 0.45, z), Vector3(long, 0.9, 0.12), slope)
		deco.box("glass_clear", mid + Vector3(0, 0.56, z), Vector3(long - 0.5, 0.66, 0.015), slope)
	for e in [[Vector3(STAIR.end.x + 0.52, CON_FLOOR, ESCALATOR.get_center().y), 0.0], [Vector3(STAIR.position.x - 0.52, PLAT_FLOOR, ESCALATOR.get_center().y), PI]]:
		_p("mrt_esc_comb", e[0], e[1])
	shell.box("soffit", mid + Vector3(0, 0.02, (STAIR.end.y + ESCALATOR.position.y) * 0.5), Vector3(long, 0.44, ESCALATOR.position.y - STAIR.end.y - 0.02), slope)
	for z in [STAIR.position.y + 0.06, STAIR.end.y - 0.06]:
		for h in [0.70, 1.00]:
			deco.tube("steel_brushed", Vector3(STAIR.position.x, PLAT_FLOOR + h, z), Vector3(STAIR.end.x, CON_FLOOR + h, z), 0.022, 8)
		for k in 9:
			var t := (k + 0.5) / 9.0
			deco.box("steel_brushed", Vector3(lerpf(STAIR.position.x, STAIR.end.x, t), lerpf(PLAT_FLOOR, CON_FLOOR, t) + 0.5, z), Vector3(0.035, 1.02, 0.035))
	furn.solid_box("steel_brushed", mid + Vector3(0, 0.55, STAIR.position.y + 0.04), Vector3(long, 1.1, 0.06), slope)
	deco.box("glass_clear", mid + Vector3(0, 0.55, STAIR.position.y + 0.03), Vector3(long - 0.4, 0.8, 0.012), slope)
	# Railings round the stairwell on the concourse, open on the east (the top of the stair).
	var well := Rect2(STAIR.position, Vector2(STAIR.size.x, ESCALATOR.end.y - STAIR.position.y))
	_fence(Vector3(well.position.x, CON_FLOOR, well.position.y - 0.05), Vector3(well.end.x, CON_FLOOR, well.position.y - 0.05))
	_fence(Vector3(well.position.x, CON_FLOOR, well.end.y + 0.05), Vector3(well.end.x, CON_FLOOR, well.end.y + 0.05))
	_fence(Vector3(well.position.x - 0.05, CON_FLOOR, well.position.y), Vector3(well.position.x - 0.05, CON_FLOOR, well.end.y))


#endregion


#region Tunnels and the train
func _tunnels() -> void:
	# The short east tunnel, collapsed 30 m out. (The west tunnel: _west_tunnel.)
	var x0 := BOX.end.x
	var x1 := EAST_END
	var cx := (x0 + x1) * 0.5
	var lx := x1 - x0
	shell.box("concrete_dark", Vector3(cx, TRACK_BED - 0.25, BOX.get_center().y), Vector3(lx, 0.5, BOX.size.y))
	for i in TRACKS.size():
		var t : Vector2 = TRACKS[i]
		_tube(i, x0, x1, [], false)
		var cz : float = (t.x + t.y) * 0.5
		var w : float = t.y - t.x
		var xe := x1 - 1.0
		shell.box("concrete", Vector3(xe, TRACK_BED + TUNNEL_H * 0.5, cz), Vector3(2.0, TUNNEL_H, w))
		_rubble(Vector3(xe - 1.5, TRACK_BED, cz), 1.0, w)


## One single-track tube from x0 to x1 (x0 < x1): outer and inner walls (the inner one with openings to
## the cross-passages in [param gaps]), the roof, the low walkway on the outer side, a cable tray.
func _tube(i: int, x0: float, x1: float, gaps: Array, west: bool, outer_gaps: Array = []) -> void:
	var t : Vector2 = TRACKS[i]
	var cz : float = (t.x + t.y) * 0.5
	var w : float = t.y - t.x
	var lx := x1 - x0
	var cx := (x0 + x1) * 0.5
	var outer_z : float = t.x - 0.15 if i == 0 else t.y + 0.15
	var inner_z : float = t.y + 0.15 if i == 0 else t.x - 0.15
	var hy := TRACK_BED + TUNNEL_H * 0.5
	if outer_gaps.is_empty():
		shell.box("concrete", Vector3(cx, hy, outer_z), Vector3(lx, TUNNEL_H, 0.3))
	else:   # WP-076: doors in the outer wall, from the walkway
		var ox := x0
		var dt := ESC_FLOOR + 2.4
		for gv in outer_gaps:
			var g : Vector2 = gv
			shell.box("concrete", Vector3((ox + g.x) * 0.5, hy, outer_z), Vector3(g.x - ox, TUNNEL_H, 0.3))
			shell.box("concrete", Vector3((g.x + g.y) * 0.5, (dt + TRACK_BED + TUNNEL_H) * 0.5, outer_z), Vector3(g.y - g.x, TRACK_BED + TUNNEL_H - dt, 0.3))
			ox = g.y
		shell.box("concrete", Vector3((ox + x1) * 0.5, hy, outer_z), Vector3(x1 - ox, TUNNEL_H, 0.3))
	# Inner wall, cut by the cross-passage openings (taken west to east).
	var sorted := gaps.duplicate()
	sorted.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var x := x0
	for gv in sorted:
		var g : Vector2 = gv
		if g.x > x:
			shell.box("concrete", Vector3((x + g.x) * 0.5, hy, inner_z), Vector3(g.x - x, TUNNEL_H, 0.3))
		var lt := TRACK_BED + TUBE_DOOR_H
		shell.box("concrete", Vector3((g.x + g.y) * 0.5, (lt + TRACK_BED + TUNNEL_H) * 0.5, inner_z), Vector3(g.y - g.x, TRACK_BED + TUNNEL_H - lt, 0.3))
		var face : float = inner_z - 0.18 if i == 0 else inner_z + 0.18
		_p("mrt_exit_lamp", Vector3((g.x + g.y) * 0.5, lt + 0.35, face + (0.12 if i == 0 else -0.12)))
		x = g.y
	if x1 > x:
		shell.box("concrete", Vector3((x + x1) * 0.5, hy, inner_z), Vector3(x1 - x, TUNNEL_H, 0.3))
	# Roof (open over the ventilation shaft).
	var ry := TRACK_BED + TUNNEL_H + 0.25
	var rz0 := t.x - 0.3
	var rz1 := t.y + 0.3
	if west and i == 0:
		var s0 := SHAFT.position.x - 0.3
		var s1 := SHAFT.end.x + 0.3
		shell.box("concrete", Vector3((x0 + s0) * 0.5, ry, (rz0 + rz1) * 0.5), Vector3(s0 - x0, 0.5, rz1 - rz0))
		shell.box("concrete", Vector3((s1 + x1) * 0.5, ry, (rz0 + rz1) * 0.5), Vector3(x1 - s1, 0.5, rz1 - rz0))
		var sz0 := SHAFT.position.y - 0.3
		var sz1 := SHAFT.end.y + 0.3
		shell.box("concrete", Vector3((s0 + s1) * 0.5, ry, (rz0 + sz0) * 0.5), Vector3(s1 - s0, 0.5, sz0 - rz0))
		shell.box("concrete", Vector3((s0 + s1) * 0.5, ry, (sz1 + rz1) * 0.5), Vector3(s1 - s0, 0.5, rz1 - sz1))
	else:
		shell.box("concrete", Vector3(cx, ry, cz), Vector3(lx, 0.5, w + 0.6))
	# Low walkway on the outer side, and a cable tray and a pipe above it.
	var wz : float = t.x + 0.55 if i == 0 else t.y - 0.55
	var wx0 := x0 + (0.6 if west else 0.05)
	var wx1 := x1 - 0.05 if west else x1 - 2.2
	furn.box("concrete_dark", Vector3((wx0 + wx1) * 0.5, TRACK_BED + WALKWAY_H * 0.5, wz), Vector3(wx1 - wx0, WALKWAY_H, 1.1))
	# On the outer wall (WP-204): cable trays, the fire main, plates that say how far it is, telephones, lamps.
	var wall : float = t.x + 0.004 if i == 0 else t.y - 0.004
	var yaw := 0.0 if i == 0 else PI
	var n := maxi(roundi((lx - 0.4) / 6.0), 1)
	var each := (lx - 0.4) / n
	for k in n:
		var px := x0 + 0.2 + each * (k + 0.5)
		_p("mrt_tray", Vector3(px, TRACK_BED + 3.05, wall), yaw, Vector3(each / 6.0, 1, 1), 0.5)
		if outer_gaps.all(func(g: Vector2) -> bool: return px + each * 0.5 < g.x - 0.2 or px - each * 0.5 > g.y + 0.2):
			_p("mrt_pipe", Vector3(px, TRACK_BED + 0.95, wall), yaw, Vector3(each / 6.0, 1, 1), 0.5)
			if k % 6 == 2:
				_p("mrt_post", Vector3(px - 1.0, TRACK_BED + 2.15, wall), yaw, Vector3.ONE, 0.5)
			if k % 12 == 6:
				_p("mrt_phone", Vector3(px + 0.8, TRACK_BED + 1.45, wall), yaw, Vector3.ONE, 0.5)
		if k % 2 == 0:
			_p("mrt_bulkhead", Vector3(px + 1.6, TRACK_BED + 4.55, wall), yaw, Vector3.ONE, 0.5)


## A pile of fallen concrete at [param at] (floor height), spreading along x in [param dir].
func _rubble(at: Vector3, dir: float, w: float) -> void:
	for k in 6:   # what stops the player
		furn.solid_box("concrete", at + Vector3(-k * 0.7 * dir, 0.35 + 0.15 * (k % 3), -w * 0.3 + (k % 4) * w * 0.18),
			Vector3(0.9 + 0.1 * (k % 3), 0.7, 1.0), Basis(Vector3.UP, 0.4 * k))
	_p("mrt_rubble", at + Vector3(-1.75 * dir, 0, -w * 0.10), street.rng.randf_range(-0.3, 0.3), Vector3(1.0, 1.0, w / 6.5 * 1.15), 0.6)


#endregion


#region Beyond the gates (WP-076 stage 1)
## The flood gates as moving bodies (outside the navigation region, so the mesh runs on under them, D-113),
## shut until the winch lifts them.
func _gate(i: int) -> void:
	var t : Vector2 = TRACKS[i]
	var w : float = t.y - t.x
	var node := Node3D.new()
	node.name = "FloodGate%d" % i
	node.position = Vector3(WEST_END + 0.45, 0.0, (t.x + t.y) * 0.5)
	add_child(node)
	var k := MeshKit.new()
	StreetKit.clothe([k], TRACK_BED, 7.0, TRACK_BED, {"gate_plate": "panel_grey"})
	k.box("gate_plate", Vector3(0, TRACK_BED + 2.4, 0), Vector3(0.3, 4.8, w))
	k.build_into(node, "Gate", true, 1)
	var face := StreetKit.single("mrt_floodgate", Color.WHITE, -0.5)
	face.position.y = TRACK_BED
	node.add_child(face)
	gates.append(node)


## Beyond the gates: the tubes run on 42 m towards Xinyi Anhe, to where the roof has come down across both.
## In the south tube's outer wall, an emergency door: a corridor south under the road to the escape stair,
## four storeys up into exit 2 of Xinyi Anhe station on the corner of the Anhe lanes (AnheLanes owns the
## exit's enclosure and its shutter).
func _beyond() -> void:
	var x0 := FAR_END
	var x1 := WEST_END
	shell.box("concrete_dark", Vector3((x0 - 0.3 + x1) * 0.5, TRACK_BED - 0.25, BOX.get_center().y), Vector3(x1 - x0 + 0.3, 0.5, BOX.size.y))
	for i in TRACKS.size():
		var t : Vector2 = TRACKS[i]
		var cz : float = (t.x + t.y) * 0.5
		var w : float = t.y - t.x
		_tube(i, x0, x1, [], true, [ESCAPE_DOOR] if i == 1 else [])
		shell.box("concrete", Vector3(x0 - 0.15, TRACK_BED + (TUNNEL_H + 0.5) * 0.5, cz), Vector3(0.3, TUNNEL_H + 0.5, w + 0.6))
		# The fall: roof slabs leaning across the tube, rubble heaped in front.
		for s in 3:
			furn.box("concrete", Vector3(FALL_X - 1.2 - s * 1.4, TRACK_BED + 2.6 - s * 0.2, cz), Vector3(0.6, TUNNEL_H + 0.4, w), Basis(Vector3.FORWARD, 0.35 - s * 0.12))
		furn.box("concrete", Vector3((FALL_X + x0) * 0.5 - 0.5, TRACK_BED + TUNNEL_H * 0.5, cz), Vector3(FALL_X - x0 - 1.0, TUNNEL_H, w))
		_rubble(Vector3(FALL_X + 0.4, TRACK_BED, cz), -1.0, w)
		var tx := x1 - 3.2   # the track, on to the fall
		while tx > FALL_X + 1.0:
			_p("mrt_track", Vector3(tx, TRACK_BED, cz - 0.1 if i == 0 else cz + 0.1), 0.0, Vector3.ONE, 0.6)
			tx -= 6.0
	deco.box("water", Vector3(-540.0, TRACK_BED + 0.012, 84.0), Vector3(6.0, 0.004, 2.4))
	_escape_corridor()
	_escape_stair()


## From the emergency door south under the road to the foot of the escape stair.
func _escape_corridor() -> void:
	var d := ESCAPE_DOOR
	var z0 : float = (TRACKS[1] as Vector2).y + 0.3
	var z1 := ESC_SHAFT.position.y - 0.3
	var cx := (d.x + d.y) * 0.5
	var top := ESC_FLOOR + 3.0
	shell.box("concrete_dark", Vector3(cx, ESC_FLOOR - 0.3, (z0 - 0.3 + z1) * 0.5), Vector3(d.y - d.x + 0.6, 0.6, z1 - z0 + 0.3))
	for x in [d.x - 0.15, d.y + 0.15]:
		shell.box("concrete", Vector3(x, (ESC_FLOOR + top) * 0.5, (z0 + z1) * 0.5), Vector3(0.3, top - ESC_FLOOR, z1 - z0))   # on the floor
	shell.box("concrete", Vector3(cx, top + 0.15, (z0 + z1) * 0.5), Vector3(d.y - d.x + 0.6, 0.3, z1 - z0))
	# The door itself, stuck open against the corridor's wall; an exit sign; pipes along the ceiling.
	_p("mrt_exit_lamp", Vector3(cx, ESC_FLOOR + 2.68, z0 - 0.36))
	deco.box("steel_brushed", Vector3(d.x + 0.05, ESC_FLOOR + 1.1, z0 + 0.55), Vector3(0.05, 2.2, 1.0))
	for k in 3:
		_p("mrt_post", Vector3(d.y - 0.002, ESC_FLOOR + 1.7, z0 + 4.0 + k * 5.0), -PI * 0.5)
	for k in 3:
		_p("mrt_pipe", Vector3(d.x + 0.002, top - 0.30, z0 + (z1 - z0) * (k + 0.5) / 3.0), PI * 0.5, Vector3((z1 - z0) / 18.0, 1, 1), 0.5)
	deco.tube("rubber", Vector3(d.y - 0.12, top - 0.12, z0), Vector3(d.y - 0.12, top - 0.12, z1), 0.03, 6)


## Floor levels of the escape stair, from the corridor up to the pavement.
static func escape_levels() -> Array:
	var lv := []
	for k in ESC_LEVELS + 1:
		lv.append(ESC_FLOOR + (PAVE - ESC_FLOOR) * k / ESC_LEVELS)
	return lv


## The escape stair: 2 m flights either side of a wall, landings front (north) and back (the hospital's
## core, D-114), the space under the bottom storey's second flight filled; up to the pavement inside
## exit 2's enclosure.
func _escape_stair() -> void:
	var s := ESC_SHAFT
	var lv := escape_levels()
	var top : float = lv[lv.size() - 1]
	var yb := ESC_FLOOR - 0.6
	var yt := top - 0.3   # under the pavement's slab
	# Walls round the shaft; the north one open at the foot onto the corridor.
	shell.box("concrete", Vector3(s.position.x - 0.15, (yb + yt) * 0.5, s.get_center().y), Vector3(0.3, yt - yb, s.size.y + 0.6))
	shell.box("concrete", Vector3(s.end.x + 0.15, (yb + yt) * 0.5, s.get_center().y), Vector3(0.3, yt - yb, s.size.y + 0.6))
	shell.box("concrete", Vector3(s.get_center().x, (yb + yt) * 0.5, s.end.y + 0.15), Vector3(s.size.x, yt - yb, 0.3))
	var nz := s.position.y - 0.15
	var d := ESCAPE_DOOR
	var dt := ESC_FLOOR + 2.4
	shell.box("concrete", Vector3((s.position.x + d.x) * 0.5, (yb + yt) * 0.5, nz), Vector3(d.x - s.position.x, yt - yb, 0.3))
	shell.box("concrete", Vector3((d.y + s.end.x) * 0.5, (yb + yt) * 0.5, nz), Vector3(s.end.x - d.y, yt - yb, 0.3))
	shell.box("concrete", Vector3((d.x + d.y) * 0.5, (dt + yt) * 0.5, nz), Vector3(d.y - d.x, yt - dt, 0.3))
	shell.box("concrete_dark", Vector3(s.get_center().x, ESC_FLOOR - 0.3, s.get_center().y), Vector3(s.size.x, 0.6, s.size.y))
	var fl := s.position.y + 2.3
	var bl := fl + 6.0
	var ax := s.position.x + 1.0
	var bx := s.end.x - 1.0
	for k in lv.size() - 1:
		var y0 : float = lv[k]
		var y1 : float = lv[k + 1]
		var mid := (y0 + y1) * 0.5
		InteriorKit.flight(geo, deco, "concrete_dark", Vector3(ax, y0, fl), Vector3(ax, mid, bl), 2.0, 11)
		InteriorKit.flight(geo, deco, "concrete_dark", Vector3(bx, mid, bl), Vector3(bx, y1, fl), 2.0, 11)
		if k == 0:
			shell.box("concrete", Vector3(s.get_center().x, (ESC_FLOOR - 0.05 + mid) * 0.5, (bl + s.end.y) * 0.5), Vector3(s.size.x, mid - ESC_FLOOR + 0.05, s.end.y - bl))
			shell.box("concrete", Vector3(bx, (ESC_FLOOR - 0.05 + mid) * 0.5, (fl + bl) * 0.5), Vector3(2.0, mid - ESC_FLOOR + 0.05, bl - fl))
		else:
			shell.box("concrete", Vector3(s.get_center().x, mid - 0.1, (bl + s.end.y) * 0.5), Vector3(s.size.x, 0.2, s.end.y - bl))
		shell.box("concrete", Vector3(s.get_center().x, y1 - 0.1, (s.position.y + fl) * 0.5), Vector3(s.size.x, 0.2, fl - s.position.y))
		var wt := (y1 - InteriorKit.TOP_GAP) if k < lv.size() - 2 else top + 1.0   # the top storey's wall: a parapet in the enclosure
		shell.box("concrete", Vector3((ax + bx) * 0.5, (y0 + wt) * 0.5, (fl + bl) * 0.5), Vector3(0.4, wt - y0, bl - fl))
		_p("mrt_exit_lamp", Vector3(s.position.x + 0.05, y0 + 2.2, s.position.y + 1.2), PI * 0.5)


## The winch: no handle, a hint; with the handle, turning it lifts both gates over CRANK_TIME while the
## player stays at it. It is loud: the tunnels hear it, and what was shut in beyond the gates comes under
## them as they rise.
func _use_winch(pic) -> void:
	if gate_amount >= 1.0:
		_hint(pic, "The flood gates are up.")
		return
	_flag("mrt_winch_seen")
	if StoryKit.count(get_tree(), WINCH_HANDLE) <= 0:
		_hint(pic, WINCH_TEXT)
		return
	if cranking:
		return
	_crank()


func _crank() -> void:
	cranking = true
	_flag("mrt_gate_cranking")
	_hint(null, "You fit the handle and lean on it. The gates groan upwards. Stay at the winch.")
	var noise_t := 0.0
	while is_inside_tree() and gate_amount < 1.0:
		await get_tree().create_timer(0.25).timeout
		var p := get_tree().get_first_node_in_group(&"Player") as Node3D
		if p == null or p.global_position.distance_to(WINCH) > 2.6:
			cranking = false
			_hint(null, "The winch stops. Go back and keep turning it.")
			return
		gate_amount = minf(1.0, gate_amount + 0.25 / CRANK_TIME)
		_place_gates()
		noise_t += 0.25
		if noise_t >= 1.5:
			noise_t = 0.0
			NoiseSystem.emit_noise(WINCH, 60.0, 0.85, NoiseEvent.Type.OTHER, self)
		if gate_amount > 0.3 and !_flag_set("mrt_gate_beyond"):
			_flag("mrt_gate_beyond")
			for pos in GATE_BEYOND:
				var inf := StoryKit.infected(self, pos)
				var perc = inf.get("perception") if inf else null
				if perc and perc.has_method("notice_hit"):
					perc.notice_hit(WINCH)
	cranking = false
	if gate_amount >= 1.0:
		_flag("mrt_gate_open")
		gate_opened.emit()


func _place_gates() -> void:
	for g in gates:
		g.position.y = GATE_RISE * gate_amount


func _hint(pic, text: String) -> void:
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)
	else:
		StoryKit.hint(get_tree(), text)


func _flag_set(f: String) -> bool:
	var mm := get_node_or_null(^"/root/MissionManager")
	return mm != null and bool(mm.get_flag(f, false))
#endregion


#region West tunnel (stage 2)
func _west_tunnel() -> void:
	var x0 := WEST_END
	var x1 := BOX.position.x
	shell.box("concrete_dark", Vector3((x0 - 0.3 + x1) * 0.5, TRACK_BED - 0.25, BOX.get_center().y), Vector3(x1 - x0 + 0.3, 0.5, BOX.size.y))
	for i in TRACKS.size():
		var t : Vector2 = TRACKS[i]
		_tube(i, x0, x1, PASSAGES, true)
		# The flood gate at the far end (WP-076: it lifts; the tunnel runs on beyond, _beyond), its lintel.
		var gx := x0 + 0.45
		_gate(i)
		furn.box("concrete", Vector3(gx, TRACK_BED + 4.8 + (TUNNEL_H - 4.8) * 0.5, (t.x + t.y) * 0.5), Vector3(0.3, TUNNEL_H - 4.8, t.y - t.x))
	# Cross-passages; the first is reached from the platform by the staff corridor, the second leads into
	# the maintenance room.
	for j in PASSAGES.size():
		var p : Vector2 = PASSAGES[j]
		var east_gap := END_DOOR if j == 0 else Vector2.ZERO
		var west_gap := SERVICE_DOOR if j == 1 else Vector2.ZERO
		_cross_passage(p, west_gap, east_gap)
	_staff_corridor()
	_service_room()
	_shaft()
	_cart()
	_rubble(Vector3(-296.0, TRACK_BED, 68.25), 1.0, 6.5)    # against the inner walls: the walkway side stays clear
	_rubble(Vector3(-472.0, TRACK_BED, 81.75), -1.0, 6.5)
	_beyond()
	# Puddles where the track bed dips.
	for pz in [Vector3(-365.0, 0, 66.0), Vector3(-402.0, 0, 84.0), Vector3(-488.0, 0, 67.0)]:
		deco.box("water", Vector3(pz.x, TRACK_BED + 0.012, pz.z), Vector3(5.0, 0.004, 2.6))


func _cross_passage(p: Vector2, west_gap: Vector2, east_gap: Vector2) -> void:
	var z0 : float = (TRACKS[0] as Vector2).y + 0.3
	var z1 : float = (TRACKS[1] as Vector2).x - 0.3
	var h := ROOM_CEIL - TRACK_BED
	var y := (TRACK_BED + ROOM_CEIL) * 0.5
	for side in [[p.x - 0.15, west_gap], [p.y + 0.15, east_gap]]:
		var wx : float = side[0]
		var gap : Vector2 = side[1]
		if gap == Vector2.ZERO:
			shell.box("concrete", Vector3(wx, y, (z0 + z1) * 0.5), Vector3(0.3, h, z1 - z0))
		else:
			var dt := TRACK_BED + 2.3
			shell.box("concrete", Vector3(wx, y, (z0 + gap.x) * 0.5), Vector3(0.3, h, gap.x - z0))
			shell.box("concrete", Vector3(wx, y, (gap.y + z1) * 0.5), Vector3(0.3, h, z1 - gap.y))
			if gap != END_DOOR:   # the staff corridor's ceiling is higher
				shell.box("concrete", Vector3(wx, (dt + ROOM_CEIL) * 0.5, (gap.x + gap.y) * 0.5), Vector3(0.3, ROOM_CEIL - dt, gap.y - gap.x))
	shell.box("concrete", Vector3((p.x + p.y) * 0.5, ROOM_CEIL + 0.15, (z0 + z1) * 0.5), Vector3(p.y - p.x + 0.6, 0.3, z1 - z0))
	deco.box("white_paint", Vector3((p.x + p.y) * 0.5, ROOM_CEIL - 0.01, (z0 + z1) * 0.5), Vector3(0.4, 0.01, z1 - z0 - 1.0))


## From the staff door at the platform's west end, a ramp down to the first cross-passage.
func _staff_corridor() -> void:
	var xa := BOX.position.x - WALL_T          # the platform end wall's west face
	var xb := (PASSAGES[0] as Vector2).y + 0.3  # the passage's east wall
	var top := PLAT_FLOOR + 2.3 + 0.6
	var y := (TRACK_BED + top) * 0.5
	for z in [END_DOOR.x - 0.15, END_DOOR.y + 0.15]:
		shell.box("concrete", Vector3((xa + xb) * 0.5, y, z), Vector3(xa - xb, top - TRACK_BED, 0.3))
	shell.box("concrete", Vector3((xa + xb) * 0.5, top + 0.15, 75.0), Vector3(xa - xb, 0.3, END_DOOR.y - END_DOOR.x + 0.6))
	# The ramp (from the platform's floor at the door to the track bed in the passage).
	var run := xa - (PASSAGES[0] as Vector2).y
	var drop := PLAT_FLOOR - TRACK_BED
	var ang := atan2(drop, run)
	var len_ := sqrt(run * run + drop * drop)
	shell.box("steel_brushed", Vector3(xa - run * 0.5, (PLAT_FLOOR + TRACK_BED) * 0.5 - 0.1, 75.0), Vector3(len_, 0.2, END_DOOR.y - END_DOOR.x), Basis(Vector3.FORWARD, -ang))
	# Over the passage's east wall: closes the gap between the passage's ceiling and the corridor's.
	var pe := (PASSAGES[0] as Vector2).y + 0.15
	shell.box("concrete", Vector3(pe, (PLAT_FLOOR + 2.3 + top) * 0.5 + 0.0, 75.0), Vector3(0.3, top - PLAT_FLOOR - 2.3, END_DOOR.y - END_DOOR.x))
	deco.tube("steel_brushed", Vector3(xa - 0.1, PLAT_FLOOR + 0.95, END_DOOR.x + 0.08), Vector3((PASSAGES[0] as Vector2).y + 0.1, TRACK_BED + 0.95, END_DOOR.x + 0.08), 0.03)


## The maintenance room off the second cross-passage: switch cabinets, a workbench with the crew's log,
## a tool cabinet and a staff locker.
func _service_room() -> void:
	var r := SERVICE
	var h := ROOM_CEIL - TRACK_BED
	var y := (TRACK_BED + ROOM_CEIL) * 0.5
	var xe := (PASSAGES[1] as Vector2).x - 0.3   # the passage's west wall (shared)
	shell.box("room_wall", Vector3(r.position.x - 0.15, y, r.get_center().y), Vector3(0.3, h, r.size.y + 0.6))
	for z in [r.position.y - 0.15, r.end.y + 0.15]:
		shell.box("room_wall", Vector3((r.position.x + xe) * 0.5, y, z), Vector3(xe - r.position.x, h, 0.3))
	shell.box("concrete", Vector3((r.position.x - 0.3 + xe) * 0.5, ROOM_CEIL + 0.15, r.get_center().y), Vector3(xe - r.position.x + 0.3, 0.3, r.size.y + 0.6))
	# Switch cabinets on the north wall (WP-204); two of them still have a lamp lit.
	for k in 4:
		var cxk := r.position.x + 1.0 + k * 0.85
		_solid("mrt_switchgear", Vector3(cxk, TRACK_BED, r.position.y + 0.26), 0.0, Vector3(0.8, 2.0, 0.5))
		if k % 3 == 0:
			deco.box("emissive_sign_red" if k == 0 else "emissive_amber", Vector3(cxk + 0.17, TRACK_BED + 1.76, r.position.y + 0.535), Vector3(0.03, 0.03, 0.006))
	# Workbench along the west wall (the log lies on it), a chair, a camp bed: someone stayed here.
	furn.solid_box("steel_brushed", Vector3(r.position.x + 0.45, TRACK_BED + 0.45, r.get_center().y), Vector3(0.9, 0.9, 3.0))
	deco.box("steel_brushed", Vector3(r.position.x + 0.45, TRACK_BED + 0.88, r.get_center().y), Vector3(0.9, 0.04, 3.0))
	deco.box("concrete_dark", Vector3(r.position.x + 0.35, TRACK_BED + 0.20, r.get_center().y), Vector3(0.66, 0.03, 2.8))
	for z in [-1.42, 0.0, 1.42]:
		for x in [0.05, 0.85]:
			deco.box("steel_brushed", Vector3(r.position.x + x, TRACK_BED + 0.43, r.get_center().y + z), Vector3(0.05, 0.86, 0.05))
	_p("terminal_kvm", Vector3(r.position.x + 0.35, TRACK_BED + 0.90, r.get_center().y - 0.95), PI * 0.5)
	_p("crates", Vector3(r.position.x + 0.40, TRACK_BED + 0.22, r.get_center().y + 0.9), PI * 0.5, Vector3.ONE * 0.6)
	_p("chair_garden", Vector3(r.position.x + 1.4, TRACK_BED, r.get_center().y - 0.6), -PI * 0.5)
	furn.solid_box("steel_brushed", Vector3(r.position.x + 1.4, TRACK_BED + 0.25, r.get_center().y - 0.6), Vector3(0.4, 0.5, 0.4))
	_solid("cot", Vector3(r.end.x - 1.0, TRACK_BED, r.position.y + 1.05), 0.0, Vector3(0.8, 0.45, 1.9))
	_p("lantern_camp", Vector3(r.end.x - 0.4, TRACK_BED, r.position.y + 2.2))
	_p("water_jugs", Vector3(r.position.x + 0.5, TRACK_BED, r.end.y - 0.4), 0.4)
	_p("mrt_map", Vector3(r.position.x + 0.002, TRACK_BED + 1.75, r.get_center().y + 0.5), PI * 0.5, Vector3(0.62, 0.62, 1))
	_p("mrt_hydrant", Vector3(xe - 0.002, TRACK_BED + 0.12, r.position.y + 0.75), -PI * 0.5, Vector3(0.8, 1, 1))


## The ventilation shaft over the north tube: daylight (or the night) through a grate far above.
func _shaft() -> void:
	var r := SHAFT
	var y0 := TRACK_BED + TUNNEL_H
	var y1 := -1.0
	var hy := (y0 + y1) * 0.5
	for x in [r.position.x - 0.15, r.end.x + 0.15]:
		shell.box("concrete", Vector3(x, hy, r.get_center().y), Vector3(0.3, y1 - y0, r.size.y + 0.6))
	for z in [r.position.y - 0.15, r.end.y + 0.15]:
		shell.box("concrete", Vector3(r.get_center().x, hy, z), Vector3(r.size.x, y1 - y0, 0.3))
	shell.box("concrete", Vector3(r.get_center().x, y1 + 0.15, r.get_center().y), Vector3(r.size.x + 0.6, 0.3, r.size.y + 0.6))
	for k in 7:   # the grate
		deco.box("black_metal", Vector3(r.position.x + 0.4 * (k + 1), y1 - 0.3, r.get_center().y), Vector3(0.05, 0.08, r.size.y))
	deco.box("emissive_white", Vector3(r.get_center().x, y1 - 0.02, r.get_center().y), Vector3(r.size.x - 0.1, 0.01, r.size.y - 0.1))


## An abandoned work cart on the north track, a cable drum and crates on it.
func _cart() -> void:
	var r := CART
	var at := Vector3(r.get_center().x, TRACK_BED, r.get_center().y)
	_p("mrt_cart", at, 0.0, Vector3.ONE, 0.5)
	furn.solid_box("yellow_paint", at + Vector3(0, 0.50, 0), Vector3(r.size.x, 0.80, r.size.y))
	furn.solid_box("yellow_paint", at + Vector3(1.6, 1.51, 0), Vector3(1.24, 1.24, 0.9))
	furn.solid_box("yellow_paint", at + Vector3(-1.5, 1.10, 0.2), Vector3(1.0, 0.46, 0.5))
	furn.solid_box("yellow_paint", at + Vector3(-0.4, 1.04, -0.6), Vector3(0.8, 0.30, 0.8))


## The stalled four-car train on the south track: lights dead, the doors on the platform side stuck open
## (lined up with gaps in the screen doors), the tunnel side shut. Walkable: seats, poles, gangways
## between the cars and a driver's cab at each end.
func _train() -> void:
	var cz : float = RAIL_Z[1]
	var zn := cz - CAR_W * 0.5   # platform side
	var zs := cz + CAR_W * 0.5
	# A gap filler along the platform edge, the train's length: steps the gap to the open doors (one long
	# plate, so the navigation mesh keeps it; short sills at each door are lost to the ledge clearance).
	var tx1 := TRAIN_X0 + 4.0 * CAR_LEN + 3.0 * CAR_GAP
	shell.box("steel_brushed", Vector3((TRAIN_X0 + tx1) * 0.5, PLAT_FLOOR - 0.1, (PLAT.end.y + zn) * 0.5), Vector3(tx1 - TRAIN_X0, 0.2, zn - PLAT.end.y))
	for c in 4:
		var x0 := TRAIN_X0 + c * (CAR_LEN + CAR_GAP)
		var x1 := x0 + CAR_LEN
		var cab_w := c == 0
		var cab_e := c == 3
		var in0 := x0 + (CAB_LEN + 0.3 if cab_w else 0.3)
		var in1 := x1 - (CAB_LEN + 0.3 if cab_e else 0.3)
		var doors := _car_doors(x0 + (CAB_LEN + 1.2 if cab_w else 1.2), x1 - (CAB_LEN + 1.2 if cab_e else 1.2))
		# Body: floor, roof, the two sides, the ends.
		furn.box("car_floor", Vector3((x0 + x1) * 0.5, PLAT_FLOOR - 0.35, cz), Vector3(CAR_LEN, 0.7, CAR_W))
		furn.box("car_white", Vector3((x0 + x1) * 0.5, CAR_ROOF + 0.15, cz), Vector3(CAR_LEN, 0.3, CAR_W))
		deco.box("car_lamp", Vector3((x0 + x1) * 0.5, CAR_ROOF - 0.01, cz - 0.42), Vector3(CAR_LEN - 1.0, 0.02, 0.16))   # the dead light strips
		deco.box("car_lamp", Vector3((x0 + x1) * 0.5, CAR_ROOF - 0.01, cz + 0.42), Vector3(CAR_LEN - 1.0, 0.02, 0.16))
		_car_side(zn, 1.0, x0, x1, doors, true)
		_car_side(zs, -1.0, x0, x1, doors, false)
		_car_end(x0, cz, cab_w, 1.0)
		_car_end(x1 - 0.08, cz, cab_e, -1.0)
		# Seats along the sides between the doors with a screen and a pole at each end; over them the panel, advertisements, the grab rails with
		# their straps; the line's map over the doors.
		var edges : Array[float] = [in0]
		for d in doors:
			edges.append(d - DOOR_W * 0.5 - 0.15)
			edges.append(d + DOOR_W * 0.5 + 0.15)
		edges.append(in1)
		for side in [[zn + 0.08, 1.0, 0.0], [zs - 0.08, -1.0, PI]]:
			var wz : float = side[0]
			var inw : float = side[1]
			var yaw : float = side[2]
			for k in range(0, edges.size(), 2):
				var a := edges[k]
				var b := edges[k + 1]
				if b - a < 1.0:
					continue
				var n := maxi(roundi(b - a), 1)
				var each := (b - a) / n
				furn.solid_box("rubber", Vector3((a + b) * 0.5, PLAT_FLOOR + 0.225, wz + inw * 0.225), Vector3(b - a, 0.45, 0.45))
				for j in n:
					_p("mrt_seats", Vector3(a + each * (j + 0.5), PLAT_FLOOR, wz), yaw, Vector3(each, 1, 1), 0.35)
				for e in [a - 0.02, b + 0.02]:
					_p("mrt_seat_end", Vector3(e, PLAT_FLOOR, wz), yaw)
				if b - a > 1.8:
					_p("mrt_car_ad", Vector3((a + b) * 0.5, DOOR_TOP - 0.02, wz + inw * 0.005), yaw)
			for d in doors:
				_p("mrt_car_line", Vector3(d, DOOR_TOP + 0.02, wz + inw * 0.005), yaw)
			_p("mrt_car_top", Vector3((in0 + in1) * 0.5, DOOR_TOP - 0.02, wz), yaw, Vector3(in1 - in0, 1, 1))
			var rails := roundi(in1 - in0)
			for j in rails:
				_p("mrt_straps", Vector3(in0 + (in1 - in0) * (j + 0.5) / rails, CAR_ROOF - 0.26, cz - inw * 0.72), yaw, Vector3((in1 - in0) / rails, 1, 1), 0.35)
		for d in doors:
			deco.tube("steel_brushed", Vector3(d, PLAT_FLOOR, cz), Vector3(d, CAR_ROOF, cz), 0.018, 10)
		# What someone left behind: a bag, papers.
		for j in 2:
			_p(["litter_paper", "litter_bag", "litter_box"][(c + j) % 3], Vector3(lerpf(in0, in1, 0.23 + 0.48 * j), PLAT_FLOOR, cz + 0.4 - 0.7 * j), float(c + j) * 1.3, Vector3.ONE, 0.4)
		# Bogies on the rails, the gear between them.
		for bx in [x0 + 3.0, x1 - 3.0]:
			_p("mrt_bogie", Vector3(bx, TRACK_BED + 0.19, cz), 0.0, Vector3.ONE, 0.5)
		_p("mrt_under", Vector3((x0 + x1) * 0.5, PLAT_FLOOR - 0.70, cz), 0.0, Vector3(1.4, 0.6, 1), 0.5)
		# Gangway to the next car.
		if c < 3:
			var g0 := x1
			var g1 := x1 + CAR_GAP
			var gm := (g0 + g1) * 0.5
			var hw := GANGWAY_W * 0.5
			shell.box("rubber", Vector3(gm, PLAT_FLOOR - 0.1, cz), Vector3(CAR_GAP, 0.2, GANGWAY_W))
			for z in [cz - hw - 0.04, cz + hw + 0.04]:
				furn.box("rubber", Vector3(gm, (PLAT_FLOOR + DOOR_TOP) * 0.5, z), Vector3(CAR_GAP, DOOR_TOP - PLAT_FLOOR, 0.08))
				for j in 5:   # the bellows' folds
					deco.box("rubber", Vector3(g0 + CAR_GAP * (j + 0.5) / 5.0, (PLAT_FLOOR + DOOR_TOP) * 0.5, z - signf(z - cz) * 0.05), Vector3(0.05, DOOR_TOP - PLAT_FLOOR, 0.04))
			furn.box("rubber", Vector3(gm, DOOR_TOP + 0.05, cz), Vector3(CAR_GAP, 0.1, GANGWAY_W + 0.16))


## Door centres for a car between [param a] and [param b]: the screen doors' gaps on the platform, at
## least 6 m apart.
func _car_doors(a: float, b: float) -> Array[float]:
	var out : Array[float] = []
	var i := 0
	while i < 40:
		var g := PLAT.position.x + 2.0 + 3.8 * i + 2.9
		if g > b:
			break
		if g >= a and (out.is_empty() or g - out[out.size() - 1] >= 6.0):
			out.append(g)
		i += 1
	return out


## One side wall of a car: its outer face at [param zf], [param inward] = +1 or -1 into the car. Windows
## between the doors; the doors open (a gap) or shut (a leaf).
func _car_side(zf: float, inward: float, x0: float, x1: float, doors: Array[float], open: bool) -> void:
	var t := 0.08
	var zc := zf + inward * t * 0.5
	var sill := PLAT_FLOOR + 0.9
	var top := DOOR_TOP
	furn.box("car_white", Vector3((x0 + x1) * 0.5, (top + CAR_ROOF) * 0.5, zc), Vector3(x1 - x0, CAR_ROOF - top, t))
	var spans : Array[Vector2] = []
	var a := x0
	for d in doors:
		spans.append(Vector2(a, d - DOOR_W * 0.5))
		a = d + DOOR_W * 0.5
		if !open:
			furn.solid_box("steel_brushed", Vector3(d, (PLAT_FLOOR + top) * 0.5, zc), Vector3(DOOR_W, top - PLAT_FLOOR, 0.04))
			_p("mrt_car_door", Vector3(d, PLAT_FLOOR, zc))
	spans.append(Vector2(a, x1))
	for sp in spans:
		var len_ := sp.y - sp.x
		furn.box("car_white", Vector3((sp.x + sp.y) * 0.5, (PLAT_FLOOR + sill) * 0.5, zc), Vector3(len_, sill - PLAT_FLOOR, t))
		_p("mrt_car_bay", Vector3((sp.x + sp.y) * 0.5, PLAT_FLOOR, zf), PI if inward > 0.0 else 0.0, Vector3(len_, 1, 1), 0.4)
		if len_ < 1.0:
			furn.box("car_white", Vector3((sp.x + sp.y) * 0.5, (sill + top) * 0.5, zc), Vector3(len_, top - sill, t))
			continue
		# Posts at both ends and mullions; glass between.
		var n := maxi(1, ceili((len_ - 0.6) / 3.5))
		var pane := (len_ - 0.6 - 0.2 * (n - 1)) / n
		var x := sp.x
		for k in n + 1:
			var pw := 0.3 if k == 0 or k == n else 0.2
			furn.box("car_white", Vector3(x + pw * 0.5, (sill + top) * 0.5, zc), Vector3(pw, top - sill, t))
			x += pw
			if k < n:
				furn.box("glass_clear", Vector3(x + pane * 0.5, (sill + top) * 0.5, zc), Vector3(pane, top - sill, 0.02))
				x += pane


## A car's end wall at [param x] (its outer face; [param inward] into the car): a gangway opening, or
## the driver's cab (a solid front, a partition with a door, the controls).
func _car_end(x: float, cz: float, cab: bool, inward: float) -> void:
	var t := 0.08
	var xc := x + t * 0.5
	var z0 := cz - CAR_W * 0.5 + t
	var z1 := cz + CAR_W * 0.5 - t
	var h := CAR_ROOF - PLAT_FLOOR
	var y := (PLAT_FLOOR + CAR_ROOF) * 0.5
	if !cab:
		var o0 := cz - GANGWAY_W * 0.5
		var o1 := cz + GANGWAY_W * 0.5
		var ot := DOOR_TOP
		furn.box("car_white", Vector3(xc, y, (z0 + o0) * 0.5), Vector3(t, h, o0 - z0))
		furn.box("car_white", Vector3(xc, y, (o1 + z1) * 0.5), Vector3(t, h, z1 - o1))
		furn.box("car_white", Vector3(xc, (ot + CAR_ROOF) * 0.5, cz), Vector3(t, CAR_ROOF - ot, o1 - o0))
		return
	furn.box("car_white", Vector3(xc, y, cz), Vector3(t, h, z1 - z0))
	var out := x if inward > 0 else x + t
	_p("mrt_cab_face", Vector3(out, PLAT_FLOOR, cz), -PI * 0.5 * inward, Vector3.ONE, 0.45)
	deco.box("car_glass", Vector3(out + inward * (t + 0.006), PLAT_FLOOR + 1.52, cz), Vector3(0.01, 0.86, CAR_W - 0.6))
	# Partition with a door, and the controls under the front window.
	var px := x + inward * CAB_LEN if inward > 0 else x + t - CAB_LEN - t
	var pc := px + t * 0.5
	furn.box("car_white", Vector3(pc, y, (z0 + cz - 0.4) * 0.5), Vector3(t, h, cz - 0.4 - z0))
	furn.box("car_white", Vector3(pc, y, (cz + 0.4 + z1) * 0.5), Vector3(t, h, z1 - cz - 0.4))
	furn.box("car_white", Vector3(pc, (DOOR_TOP + CAR_ROOF) * 0.5, cz), Vector3(t, CAR_ROOF - DOOR_TOP, 0.8))
	var kx := x + t + 0.31 if inward > 0 else x - 0.31
	_p("mrt_cab_desk", Vector3(kx, PLAT_FLOOR, cz), PI * 0.5 * inward)
	furn.solid_box("black_metal", Vector3(kx, PLAT_FLOOR + 0.5, cz), Vector3(0.6, 1.0, 2.4))


func _lights() -> void:
	var spots : Array[Vector3] = []
	for x in range(-228, -145, 14):
		spots.append(Vector3(x, CON_HUNG - 0.3, 75.0))
	for x in range(-245, -130, 13):
		spots.append(Vector3(x, PLAT_HUNG - 0.4, 75.0))
	for tv in TRACKS:   # the east tunnel
		var t : Vector2 = tv
		spots.append(Vector3(EAST_END - 15.0, TRACK_BED + TUNNEL_H - 0.4, (t.x + t.y) * 0.5))
	# The west tunnel: every 24 m in each tube (staggered, a few dead), the cross-passages, the staff
	# corridor, the maintenance room; red lamps inside the train.
	for i in TRACKS.size():
		var t : Vector2 = TRACKS[i]
		var x := BOX.position.x - 12.0 - 12.0 * i
		var k := 0
		while x > WEST_END + 4.0:
			if k % 4 != 3:
				spots.append(Vector3(x, TRACK_BED + TUNNEL_H - 0.4, (t.x + t.y) * 0.5))
			x -= 24.0
			k += 1
	for pv in PASSAGES:
		var p : Vector2 = pv
		spots.append(Vector3((p.x + p.y) * 0.5, ROOM_CEIL - 0.3, 75.0))
	spots.append(Vector3(BOX.position.x - 2.5, PLAT_FLOOR + 2.4, 75.0))
	spots.append(Vector3(SERVICE.get_center().x, ROOM_CEIL - 0.3, SERVICE.get_center().y))
	for x in [-209.0, -170.0]:
		spots.append(Vector3(x, CAR_ROOF - 0.2, RAIL_Z[1]))
	for tv in TRACKS:   # red lamps over the flood gates
		var t : Vector2 = tv
		spots.append(Vector3(WEST_END + 3.0, TRACK_BED + TUNNEL_H - 0.4, (t.x + t.y) * 0.5))
	spots.append(Vector3((STAIR_X0 + STAIR_X1) * 0.5, CON_CEIL - 0.3, 92.0))
	# WP-076: beyond the gates, the corridor, the escape stair's landings.
	for tv in TRACKS:
		var t : Vector2 = tv
		spots.append(Vector3(-540.0, TRACK_BED + TUNNEL_H - 0.4, (t.x + t.y) * 0.5))
	spots.append(Vector3((ESCAPE_DOOR.x + ESCAPE_DOOR.y) * 0.5, ESC_FLOOR + 2.6, 97.0))
	spots.append(Vector3((ESCAPE_DOOR.x + ESCAPE_DOOR.y) * 0.5, TRACK_BED + TUNNEL_H - 0.4, 84.5))   # over the emergency door
	var elv := escape_levels()
	for k in ESC_LEVELS:
		spots.append(Vector3(ESC_SHAFT.get_center().x, float(elv[k]) + 2.5, ESC_SHAFT.position.y + 1.2))
	for i in spots.size():
		var l := OmniLight3D.new()
		l.name = "Emergency%d" % i
		var in_train := spots[i].y > PLAT_FLOOR and spots[i].y < CAR_ROOF and spots[i].z > PLAT.end.y + 0.5 and spots[i].x > TRAIN_X0
		var at_gate := spots[i].x < WEST_END + 5.0 and spots[i].x > WEST_END   # red over the gates only
		l.light_color = Color(1.0, 0.62, 0.32) if i % 5 != 2 and !in_train and !at_gate else Color(0.85, 0.2, 0.15)
		l.light_energy = 0.4 if in_train else 0.9
		l.omni_range = 11.0
		l.omni_attenuation = 1.6
		l.shadow_enabled = false
		l.light_volumetric_fog_energy = 0.25
		l.position = spots[i]
		add_child(l)
		lights.append(l)
	# The station's own dim ambient light: the sky does not reach down here.
	probe = ReflectionProbe.new()
	probe.name = "DarkAmbient"
	# From half a metre under the tracks to just under the road: over it, Xinyi Road lay in the station's dark (WP-208).
	probe.size = Vector3(EAST_END - FAR_END + 2.0, -0.05 - TRACK_BED + 0.5, 30.0)
	probe.position = Vector3((FAR_END + EAST_END) * 0.5, (TRACK_BED - 0.5 - 0.05) * 0.5, 75.0)
	probe.interior = true
	probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	probe.ambient_color = Color(0.05, 0.055, 0.065)
	probe.ambient_color_energy = 1.0
	probe.intensity = 0.25
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	add_child(probe)
	var ep := probe.duplicate() as ReflectionProbe   # the escape corridor and stair, below the pavement
	ep.name = "DarkAmbientEscape"
	ep.size = Vector3(ESCAPE_DOOR.y - ESCAPE_DOOR.x + 4.0, -1.0 - (ESC_FLOOR - 0.5), ESC_SHAFT.end.y - 87.0 + 1.0)
	ep.position = Vector3((ESCAPE_DOOR.x + ESCAPE_DOOR.y) * 0.5, (-1.0 + ESC_FLOOR - 0.5) * 0.5, (87.0 + ESC_SHAFT.end.y + 1.0) * 0.5)
	add_child(ep)
	# Daylight (or the night) down the ventilation shaft.
	var sl := SpotLight3D.new()
	sl.name = "ShaftLight"
	sl.light_color = Color(0.75, 0.83, 1.0)
	sl.light_energy = 3.0
	sl.spot_range = 9.0
	sl.spot_angle = 22.0
	sl.shadow_enabled = false
	sl.light_volumetric_fog_energy = 1.5
	sl.position = Vector3(SHAFT.get_center().x, -1.6, SHAFT.get_center().y)
	sl.rotation = Vector3(-PI * 0.5, 0, 0)
	add_child(sl)
	lights.append(sl)


func _markers() -> void:
	for m in [["MrtConcourse", Vector3((STAIR_X0 + STAIR_X1) * 0.5, CON_FLOOR + 0.1, CON.end.y - 2.0)],
			["MrtPlatform", Vector3(-215.0, PLAT_FLOOR + 0.1, PLAT.get_center().y)],
			["MrtTrain", Vector3(-209.0, PLAT_FLOOR + 0.1, RAIL_Z[1])],
			["MrtTunnelWest", Vector3(-300.0, TRACK_BED + WALKWAY_H + 0.1, 63.55)],
			["MrtWestGate", Vector3(WEST_END + 4.0, TRACK_BED + 0.1, 66.25)],
			["MrtGateWinch", Vector3(WINCH.x, TRACK_BED + WALKWAY_H + 0.1, 86.0)],
			["MrtEscapeDoor", Vector3((ESCAPE_DOOR.x + ESCAPE_DOOR.y) * 0.5, ESC_FLOOR + 0.1, 89.0)],
			["MrtEscapeTop", Vector3(ESC_SHAFT.get_center().x, PAVE + 0.1, ESC_SHAFT.position.y + 1.2)]]:
		var mk := Marker3D.new()
		mk.name = m[0]
		mk.position = m[1]
		add_child(mk)


## The interactable props: the crew's log in the maintenance room and the flood gates' control boxes.
func _props() -> void:
	props.append(StoryKit.prop(self, "MaintenanceLog", global_transform * Vector3(SERVICE.position.x + 0.45, TRACK_BED + 0.915, SERVICE.get_center().y + 0.4), "Read the log",
		&"mrt_log", _read_log, "binder_mrt", Vector3(0.32, 0.03, 0.42), PI * 0.5))
	for i in TRACKS.size():
		var t : Vector2 = TRACKS[i]
		var z : float = t.x + 0.15 if i == 0 else t.y - 0.15
		props.append(StoryKit.prop(self, "GateControl%d" % i, global_transform * Vector3(WEST_END + 1.6, TRACK_BED + WALKWAY_H + 1.2, z), "Use the flood gate controls",
			&"mrt_gate", _use_gate, "mrt_control", Vector3(0.5, 0.7, 0.3), 0.0 if i == 0 else PI, true))
	props.append(StoryKit.prop(self, "GateWinch", global_transform * WINCH, "Turn the winch", &"mrt_winch", _use_winch, "mrt_winch", Vector3(0.45, 0.5, 0.3), PI, true))


func _read_log(pic) -> void:
	_flag("mrt_log_read")
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, LOG_TEXT)


func _use_gate(pic) -> void:
	_flag("mrt_gate_seen")   # WP-076 opens the way on from here
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, GATE_TEXT)


func _flag(f: String) -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.set_flag(f, true)


## Floor height at an (x, z) inside the station (the walkable level), for tests and placement.
static func floor_at(x: float, z: float) -> float:
	if ENTRANCE.has_point(Vector2(x, z)):
		return lerpf(CON_FLOOR, PAVE, (z - ENTRANCE.position.y) / ENTRANCE.size.y)
	if CON.grow_individual(0, 0, 0, ENTRANCE.position.y - CON.end.y).has_point(Vector2(x, z)) and !Rect2(STAIR.position, Vector2(STAIR.size.x, ESCALATOR.end.y - STAIR.position.y)).has_point(Vector2(x, z)):
		return CON_FLOOR
	if x < BOX.position.x - WALL_T:   # the west tunnel: the track bed, or a walkway
		var t0 : Vector2 = TRACKS[0]
		var t1 : Vector2 = TRACKS[1]
		if (z >= t0.x and z < t0.x + 1.1) or (z > t1.y - 1.1 and z <= t1.y):
			return TRACK_BED + WALKWAY_H
		return TRACK_BED
	return PLAT_FLOOR
