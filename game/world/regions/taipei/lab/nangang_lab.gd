class_name NangangLab
extends Node3D
## WP-076 stage 5a: Penglai Biotech's Nangang R&D centre (蓬萊生技 南港研發中心), bible Act 2 beat 4: where
## PB-7 was made, where PB-7C is being made now, evidence 3. Placed east of Songren Road between Songshou and
## Xinyi Roads: the region's east edge stands in for Nangang (the map is compressed; D-124).
## - A walled compound (2.8 m, razor wire): the main gate on Songren Road with a gatehouse, the dock gate on
##   Xinyi Road, and a breach in the north wall where a truck went through it.
## - The lab building, two storeys of 4.5 m:
##   - Ground floor: the lobby (security desk, the stair), a corridor east; labs A and B, the containment room
##     (three trial subjects behind glass), the cold room, the packing room with roll-up doors to the loading
##     apron.
##   - Upper floor: records (the trial schedule: evidence 3), the server room, Victor Tsai's office (his
##     recorded message on a laptop; a window onto the hall), the meeting room, the open office.
##   - The bioreactor hall, double height, east: three tanks making PB-7C, its control panel.
## - The yard: trucks being loaded under the canopy, shipping containers, parked cars, floodlights (Penglai
##   has power).
## - Penglai Security (WP-144): eight guards on posts and patrols, each with a save id (a kill is
##   remembered). They never fight in free roam.
## - Props: the trial schedule (flag a2_evidence_3), the laptop (a2_victor_seen), the bioreactor panel
##   (a2_pb7c_seen). The story (stage 5b) hangs its lines on these.
## - WP-082 stage 3 (checkpoint 0135, D-148), Act 4's "Staying for the Cure" (a4_stay, begun by Routes): the
##   bioreactor's own diesel generator outside the hall's south wall ([constant GENERATOR]; Penglai let it run dry
##   when batch 14 went to Keelung), a status lamp on the panel (green running, red without power), and a server
##   terminal in the server room ([constant TERMINAL]). Once Act 3 is over (story mode): the terminal copies Dr.
##   Lin's missing research (lin_research, flag a4_research_copied; not if she was given up); a fuel can in the
##   generator (a4_generator_fuelled); then the panel restarts the bioreactor (a4_bioreactor_power).
## Navigation with monotone partitioning (two storeys, the stair; D-114): with the rooms filled (WP-229) Layers cut the corners of its outlines so that the stair's flights lost their landings.

const G := T101SiteLayout.SIDEWALK_HEIGHT
const AREA := Rect2(345.0, -95.0, 130.0, 135.0)   # x 345..475, z -95..40
## The block it stands in, kept free of generic buildings (taipei_region.tscn reserved_rects), and the
## forecourt its navigation covers: the pavements and open ground round the walls, up to the roads' edges.
const BLOCK := Rect2(329.0, -111.0, 150.0, 166.0)
const FORECOURT := Rect2(331.0, -109.0, 148.0, 162.0)
const WALL_H := 2.8
const GATE := Vector2(-30.0, -20.0)        # the main gate (z) in the west wall
const DOCK_GATE := Vector2(425.0, 435.0)   # the dock gate (x) in the south wall
const BREACH := Vector2(455.0, 459.0)      # the breach (x) in the north wall
const GATEHOUSE := Rect2(347.0, -36.5, 4.0, 4.0)
## The building and its levels.
const B := Rect2(380.0, -82.0, 72.0, 38.0)   # x 380..452, z -82..-44
const L0 := G
const L1 := G + 4.5
const ROOF := G + 9.0
const WT := 0.3                               # exterior walls
const CORR := Vector2(-65.0, -61.0)          # the corridor (z)
const LOBBY_X := 396.0
const HALL_X := 438.0                        # the bioreactor hall: x 438..452, both storeys
const CORE := Rect2(380.3, -70.0, 4.4, 10.8) # the stair (front landing north, z -70..-67.7)
const ENTRANCE := Vector2(386.0, 390.0)      # the lobby's doors (x) in the south wall
const ROLLUP := [Vector2(420.0, 424.0), Vector2(430.0, 434.0)]
const APRON := Rect2(416.0, -44.0, 22.0, 10.0)   # the loading apron under the canopy
## Rooms: [name, x0, x1, side ("n"/"s"), level, door centre x]
const ROOMS := [
	["LabA", 396.0, 416.0, "n", 0, 406.0], ["Containment", 416.0, 428.0, "n", 0, -1.0], ["ColdRoom", 428.0, 438.0, "n", 0, 433.0],
	["LabB", 396.0, 416.0, "s", 0, 406.0], ["Packing", 416.0, 438.0, "s", 0, 427.0],
	["Records", 396.0, 410.0, "n", 1, 403.0], ["Server", 410.0, 424.0, "n", 1, 417.0], ["Office", 424.0, 438.0, "n", 1, 431.0],
	["Meeting", 396.0, 416.0, "s", 1, 406.0], ["OpenOffice", 416.0, 438.0, "s", 1, 427.0],
]
const DOOR_W := 1.8
const DOOR_TOP := 2.4
const TANKS := [Vector2(443.5, -76.0), Vector2(447.0, -63.0), Vector2(443.5, -51.0)]
const PANEL := Vector3(439.0, G, -57.0)
const SCHEDULE := Vector3(403.0, L1, -74.0)
## WP-109: the serum bench's rig on Lab A's first bench (top G + 0.94; the bench's centre z is -73.35).
const SERUM_BENCH := Vector3(401.0, G + 0.94, -73.7)
const LAPTOP := Vector3(431.0, L1, -76.0)
const TRUCKS := [422.0, 432.0]
## WP-082 stage 3: the bioreactor's generator (outside the hall's south wall) and the server terminal (between
## the second and third racks, at the aisle's end).
const GENERATOR := Vector3(446.0, G, -40.6)
const TERMINAL := Vector3(417.0, L1, -70.7)
const TRUCK_Z := -37.0                       # the trucks' boxes: z -40..-34, cabs south
## Penglai Security: [save id, position, facing, patrol points]
const GUARDS := [
	["lab/gate_a", Vector3(350.0, G, -27.5), Vector3(-1, 0, 0), []],
	["lab/gate_b", Vector3(351.0, G, -21.0), Vector3(-1, 0, 0), [Vector3(351.0, G, -21.0), Vector3(351.0, G, -6.0)]],
	["lab/yard_a", Vector3(362.0, G, -70.0), Vector3(0, 0, 1), [Vector3(362.0, G, -70.0), Vector3(362.0, G, 20.0)]],
	["lab/yard_b", Vector3(455.0, G, -10.0), Vector3(-1, 0, 0), [Vector3(455.0, G, -10.0), Vector3(395.0, G, -10.0)]],
	["lab/dock_a", Vector3(427.0, G, -38.5), Vector3(0, 0, 1), []],
	["lab/dock_b", Vector3(440.0, G, -24.0), Vector3(-1, 0, 0), []],
	["lab/lobby", Vector3(388.0, G, -49.0), Vector3(0, 0, 1), []],
	["lab/upper", Vector3(400.0, L1, -63.0), Vector3(1, 0, 0), [Vector3(400.0, L1, -63.0), Vector3(434.0, L1, -63.0)]],
]
## [id, prefab, position, facing, loot table, label]
const CONTAINERS := [
	["lab/gatehouse", "drawer_unit", Vector3(348.0, G, -33.5), Vector3(1, 0, 0), "police_locker", "Security drawer"],
	["lab/reception", "drawer_unit", Vector3(392.7, G, -56.2), Vector3(0, 0, -1), "office_desk", "Reception desk"],
	["lab/guard_locker", "cabinet", Vector3(395.4, G, -46.0), Vector3(-1, 0, 0), "police_locker", "Guard locker"],
	["lab/lab_a_cabinet", "cabinet", Vector3(396.6, G, -76.0), Vector3(1, 0, 0), "clinic_storage", "Lab supplies"],
	["lab/lab_a_fridge", "fridge", Vector3(415.3, G, -78.0), Vector3(-1, 0, 0), "medicine_cabinet", "Sample fridge", [&"serum_sample", &"serum_sample"]],   # WP-109
	["lab/cold_1", "fridge", Vector3(437.3, G, -79.0), Vector3(-1, 0, 0), "medicine_cabinet", "Cold store", [&"syringe_lure", &"serum_sample"]],   # WP-108: Lure Scream
	["lab/cold_2", "fridge", Vector3(437.3, G, -73.0), Vector3(-1, 0, 0), "clinic_storage", "Cold store"],
	["lab/lab_b_cabinet", "cabinet", Vector3(396.6, G, -50.0), Vector3(1, 0, 0), "clinic_storage", "Lab supplies"],
	["lab/packing_shelf", "shelf", Vector3(437.3, G, -55.0), Vector3(-1, 0, 0), "store_back_room", "Packing shelf"],
	["lab/truck_1", "vehicle_boot", Vector3(422.0, G, -39.95), Vector3(0, 0, -1), "clinic_storage", "Truck: Penglai cases"],
	["lab/records", "cabinet", Vector3(396.6, L1, -79.0), Vector3(1, 0, 0), "office_desk", "Filing cabinet", [&"formula_beehive_blast", &"formula_divine_slipper"]],   # WP-109
	["lab/tsai_desk", "drawer_unit", Vector3(434.5, L1, -79.6), Vector3(0, 0, 1), "office_desk", "Victor Tsai's desk", [&"formula_tapioca_vortex", &"formula_uncle_rage", &"formula_lure_scream"]],   # WP-109
	["lab/open_1", "drawer_unit", Vector3(420.0, L1, -45.2), Vector3(0, 0, -1), "office_desk", "Desk"],
	["lab/open_2", "drawer_unit", Vector3(430.0, L1, -45.2), Vector3(0, 0, -1), "office_desk", "Desk"],
	["lab/meeting", "cabinet", Vector3(396.6, L1, -48.0), Vector3(1, 0, 0), "office_desk", "Cupboard"],
]
## [zone id, rect, count, respawn, variant, floor]
const SPAWN_ZONES := [
	[&"lab_containment", Rect2(417.5, -80.0, 9.0, 12.0), 3, InfectedSpawnZone.Respawn.NEVER, "patient", G],
	[&"lab_street", Rect2(331.0, -60.0, 11.0, 60.0), 2, InfectedSpawnZone.Respawn.AFTER_TIME, "", G],
]
## Pavement kept clear of street trees and lamps: in front of the two gates.
const CLEAR := [Rect2(329.0, -36.0, 16.0, 22.0), Rect2(418.0, 40.0, 24.0, 15.0)]
const SIGNAGE := "res://game/world/regions/taipei/lab/lab_signage.json"
const FONT := StreetKit.LETTERS
const SKIN := "panel_white"                  # the cladding outside, the walls inside (StreetKit.WALLS)
const INSIDE := "lab_wall"
const DETAIL_RANGE := 160.0

var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var street : StreetKit               # WP-208: the street's walls and parts
var rooms : RoomKit
var navigation : NavigationAutoBaker
var geo : Node3D
var detail : Node3D
var containers : Array[LootContainer] = []
var zones : Array[InfectedSpawnZone] = []
var boards := 0                      # signs hung
var guards : Array[PenglaiGuard] = []
var serum_bench : SerumBench
var props : Array[StaticBody3D] = []
var lights : Array[OmniLight3D] = []
## WP-082 stage 3: the generator, the terminal, the panel's status lamp (and its light).
var generator : StaticBody3D
var terminal : StaticBody3D
var status_lamp : MeshInstance3D
var status_light : OmniLight3D


func _ready() -> void:
	name = "NangangLab"
	add_to_group(&"nangang_lab")
	var mats := ["concrete", "concrete_dark", "white_paint", "steel_brushed", "black_metal", "glass_clear", "terrazzo",
		"wood_dark", "wood_light", "yellow_paint", "corrugated_grey", "corrugated_blue", "rubber", "car_paint_white",
		"car_paint_silver", "car_paint_blue", "car_paint_red", "fabric_dark", "cloth_mid", "screen", "emissive_sign_green",
		"emissive_amber", "emissive_sign_red", "paving", "asphalt"]
	T101Materials.apply(shell, mats)
	T101Materials.apply(furn, mats)
	deco.collide = false
	T101Materials.apply(deco, mats + ["road_marking", "frame_metal", "car_glass", "neighbour_glass_silver"])
	for t in [["penglai_teal", Color(0.05, 0.42, 0.45)], ["lab_floor", Color(0.82, 0.84, 0.84)], ["tank_steel", Color(0.74, 0.76, 0.78)],
			["hazard_yellow", Color(0.92, 0.75, 0.1)], ["container_red", Color(0.55, 0.16, 0.12)], ["container_blue", Color(0.12, 0.28, 0.5)],
			["lab_carpet", Color(0.16, 0.20, 0.23)]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.roughness = 0.35 if t[0] == "tank_steel" else 0.7
		m.metallic = 0.7 if t[0] == "tank_steel" else 0.0
		for k in [shell, furn, deco]:
			k.set_material(t[0], m)
	street = StreetKit.new(furn, 763)
	street.gf = L1
	street.st = 4.5
	street.ground = G
	street.homes_lit = 0.0
	street.use_storeys()
	StreetKit.clothe([shell, furn, deco], L1, 4.5, G, {"concrete": "raw", "white_paint": SKIN, INSIDE: "indoor_lab", "band": "panel_teal", "dark_panel": "panel_grey"})
	for k : MeshKit in [shell, furn, deco]:
		k.set_material("lawn", StreetKit.ground_material("grass", 0.3))
		k.set_material("lab_floor", StreetKit.room_tiles(Color(0.56, 0.60, 0.585), 0.6, Color(0.525, 0.565, 0.55), 0.30, 1.0))
		k.set_material("ceiling_tile", StreetKit.room_tiles(Color(0.76, 0.765, 0.75), 0.6, Color(0.50, 0.50, 0.49), 0.18, 0.0))
		k.set_material("terrazzo", StreetKit.room_tiles(Color(0.50, 0.53, 0.52), 0.6, Color(0.38, 0.40, 0.40), 0.35, 0.8))
	rooms = RoomKit.new(street, furn, deco)
	navigation = NavigationAutoBaker.new()
	navigation.name = "Navigation"
	navigation.bake_bounds = AABB(Vector3(FORECOURT.position.x, G - 1.0, FORECOURT.position.y), Vector3(FORECOURT.size.x, ROOF + 2.0, FORECOURT.size.y))
	navigation.partition_type = NavigationMesh.SAMPLE_PARTITION_MONOTONE
	add_child(navigation)
	geo = Node3D.new()
	geo.name = "Geometry"
	navigation.add_child(geo)
	detail = Node3D.new()
	detail.name = "Detail"
	add_child(detail)
	_ground()
	_perimeter()
	_gatehouse()
	_building()
	_stair()
	_rooms()
	_bioreactor()
	_apron()
	_yard()
	_signs()
	shell.build_into(geo, "Shell", true, 1)
	furn.build_into(geo, "Furniture", true, 1)
	deco.build_into(detail, "Detail", false)
	VisibilityLimiter.attach(detail, DETAIL_RANGE)
	street.build_into(self)
	for c in CONTAINERS:
		var g : Array[StringName] = []
		if c.size() > 6:
			g.assign(c[6])
		containers.append(InteriorKit.container(geo, c[1], c[2], c[3], c[0], load("res://game/items/loot_tables/%s.tres" % c[4]), c[5], g))
	_props()
	_act4_props()   # WP-082 stage 3
	_markers()
	_place_guards.call_deferred()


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
		zone.global_position = Vector3(r.get_center().x, float(z[5]) + 1.5, r.get_center().y)
		zones.append(zone)


## [param r] less [param hole] (inside it): up to four rectangles.
static func around(r: Rect2, hole: Rect2) -> Array[Rect2]:
	var out : Array[Rect2] = []
	if !r.intersects(hole):
		out.append(r)
		return out
	out.append(Rect2(r.position.x, r.position.y, r.size.x, hole.position.y - r.position.y))
	out.append(Rect2(r.position.x, hole.end.y, r.size.x, r.end.y - hole.end.y))
	out.append(Rect2(r.position.x, hole.position.y, hole.position.x - r.position.x, hole.size.y))
	out.append(Rect2(hole.end.x, hole.position.y, r.end.x - hole.end.x, hole.size.y))
	return out.filter(func(q: Rect2) -> bool: return q.size.x > 0.01 and q.size.y > 0.01)


#region Walls
## A wall along x at [param z] from [param x0] to [param x1], [param y0] to [param y1], thickness [param t],
## with [param holes] ([a, b, bottom, top] along x; sorted, apart). A hole above the floor is a window:
## glazed.
func _wall_x(z: float, x0: float, x1: float, y0: float, y1: float, holes: Array, mat: String, t := 0.2) -> void:
	var x := x0
	for h in holes:
		if h[0] > x + 0.01:
			shell.box(mat, Vector3((x + h[0]) * 0.5, (y0 + y1) * 0.5, z), Vector3(h[0] - x, y1 - y0, t))
		if h[2] > y0 + 0.01:
			shell.box(mat, Vector3((h[0] + h[1]) * 0.5, (y0 + h[2]) * 0.5, z), Vector3(h[1] - h[0], h[2] - y0, t))
			shell.box("glass_clear", Vector3((h[0] + h[1]) * 0.5, (h[2] + h[3]) * 0.5, z), Vector3(h[1] - h[0], h[3] - h[2], 0.02))
			_mullions(true, z, h, t)
		if y1 > h[3] + 0.01:
			shell.box(mat, Vector3((h[0] + h[1]) * 0.5, (h[3] + y1) * 0.5, z), Vector3(h[1] - h[0], y1 - h[3], t))
		x = h[1]
	if x1 > x + 0.01:
		shell.box(mat, Vector3((x + x1) * 0.5, (y0 + y1) * 0.5, z), Vector3(x1 - x, y1 - y0, t))


## The steel round an inside window [param h] ([a, b, bottom, top]) and between its panes.
func _mullions(along: bool, fixed: float, h: Array, t: float) -> void:
	var w : float = h[1] - h[0]
	var n := maxi(roundi(w / 2.0), 1)
	for i in n + 1:
		var s : float = h[0] + w * i / n
		deco.box("frame_steel", Vector3(s, (h[2] + h[3]) * 0.5, fixed) if along else Vector3(fixed, (h[2] + h[3]) * 0.5, s), Vector3(0.06, h[3] - h[2], t + 0.04) if along else Vector3(t + 0.04, h[3] - h[2], 0.06))
	for y : float in [h[2], h[3]]:
		deco.box("frame_steel", Vector3((h[0] + h[1]) * 0.5, y, fixed) if along else Vector3(fixed, y, (h[0] + h[1]) * 0.5), Vector3(w + 0.06, 0.06, t + 0.05) if along else Vector3(t + 0.05, 0.06, w + 0.06))


## A wall along z at [param x]; as [method _wall_x] with holes along z.
func _wall_z(x: float, z0: float, z1: float, y0: float, y1: float, holes: Array, mat: String, t := 0.2) -> void:
	var z := z0
	for h in holes:
		if h[0] > z + 0.01:
			shell.box(mat, Vector3(x, (y0 + y1) * 0.5, (z + h[0]) * 0.5), Vector3(t, y1 - y0, h[0] - z))
		if h[2] > y0 + 0.01:
			shell.box(mat, Vector3(x, (y0 + h[2]) * 0.5, (h[0] + h[1]) * 0.5), Vector3(t, h[2] - y0, h[1] - h[0]))
			shell.box("glass_clear", Vector3(x, (h[2] + h[3]) * 0.5, (h[0] + h[1]) * 0.5), Vector3(0.02, h[3] - h[2], h[1] - h[0]))
			_mullions(false, x, h, t)
		if y1 > h[3] + 0.01:
			shell.box(mat, Vector3(x, (h[3] + y1) * 0.5, (h[0] + h[1]) * 0.5), Vector3(t, y1 - h[3], h[1] - h[0]))
		z = h[1]
	if z1 > z + 0.01:
		shell.box(mat, Vector3(x, (y0 + y1) * 0.5, (z + z1) * 0.5), Vector3(t, y1 - y0, z1 - z))


## Windows along [param a]..[param b] every [param step] m, [param w] wide, avoiding [param skip] ranges.
static func _windows(a: float, b: float, y: float, step: float, w: float, skip: Array) -> Array:
	var out := []
	var c := a + step * 0.5
	while c < b - w * 0.5:
		var ok := true
		for s in skip:
			if c + w * 0.5 > s.x - 0.3 and c - w * 0.5 < s.y + 0.3:
				ok = false
		if ok:
			out.append([c - w * 0.5, c + w * 0.5, y + 1.0, y + 2.4])
		c += step
	return out


static func _merge(holes: Array) -> Array:
	var h := holes.duplicate()
	h.sort_custom(func(p, q): return p[0] < q[0])
	return h
#endregion


#region The grounds
func _ground() -> void:
	var a := AREA
	# 5 cm in from the compound's edge: the asphalt's sides lie inside the walls, not in their faces (audit).
	shell.box("asphalt", Vector3(a.get_center().x, G - 0.15, a.get_center().y), Vector3(a.size.x - 0.1, 0.3, a.size.y - 0.1))
	# The forecourt: the site's own pavement and surface are seen there; this only gives the navigation
	# something to bake on (collision, no mesh), so the street's infected and the player's path reach the gates.
	var fc := StaticBody3D.new()
	fc.name = "Forecourt"
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(FORECOURT.size.x, 0.3, FORECOURT.size.y)
	cs.shape = bs
	cs.position = Vector3(FORECOURT.get_center().x, G - 0.16, FORECOURT.get_center().y)
	fc.add_child(cs)
	geo.add_child(fc)
	# Parking bays along the north wall, a lane line to the dock.
	for k in 8:
		deco.box("road_marking", Vector3(368.0 + k * 3.0, G + 0.006, -90.5), Vector3(0.1, 0.012, 5.0))
	deco.box("road_marking", Vector3(400.0, G + 0.006, -20.0), Vector3(90.0, 0.012, 0.15))
	for w : Array in [["arrow", Vector3(358.0, G + 0.014, -22.6), -PI * 0.5], ["慢", Vector3(364.0, G + 0.014, -22.6), -PI * 0.5], ["停", Vector3(427.5, G + 0.014, 34.0), PI], ["arrow", Vector3(432.6, G + 0.014, 30.0), PI]]:
		street.mark(w[0], w[1], w[2])
	for k in 5:   # keep clear before the doors
		street.mark("hatch", Vector3(384.4 + k * 1.8, G + 0.014, -41.0), 0.0, Color(0.75, 0.60, 0.10), Vector2(1.8, 2.4), 0.5)
	deco.box("hazard_yellow", Vector3(APRON.get_center().x, G + 0.006, APRON.end.y - 0.15), Vector3(APRON.size.x, 0.012, 0.3))


## The compound's wall with its gates and the breach; razor wire along the top.
func _perimeter() -> void:
	var a := AREA
	var h := WALL_H
	var yb := G - 0.05
	_wall_x(a.position.y + 0.15, a.position.x, a.end.x, yb, G + h, [[BREACH.x, BREACH.y, yb, G + h]], "concrete", 0.3)
	_wall_x(a.end.y - 0.15, a.position.x, a.end.x, yb, G + h, [[DOCK_GATE.x, DOCK_GATE.y, yb, G + h]], "concrete", 0.3)
	_wall_z(a.position.x + 0.15, a.position.y + 0.3, a.end.y - 0.3, yb, G + h, [[GATE.x, GATE.y, yb, G + h]], "concrete", 0.3)
	_wall_z(a.end.x - 0.15, a.position.y + 0.3, a.end.y - 0.3, yb, G + h, [], "concrete", 0.3)
	# Piers and a coping along the walls, razor wire on it, cameras; gapped at the openings.
	for w : Array in [[true, a.position.y + 0.15, a.position.x, BREACH.x, -1.0], [true, a.position.y + 0.15, BREACH.y, a.end.x, -1.0], [true, a.end.y - 0.15, a.position.x, DOCK_GATE.x, 1.0], [true, a.end.y - 0.15, DOCK_GATE.y, a.end.x, 1.0],
			[false, a.position.x + 0.15, a.position.y, GATE.x, -1.0], [false, a.position.x + 0.15, GATE.y, a.end.y, -1.0], [false, a.end.x - 0.15, a.position.y, a.end.y, 1.0]]:
		var from : float = w[2]
		var long : float = w[3] - from
		var P := func(d: float, y: float) -> Vector3: return Vector3(from + d, y, w[1]) if w[0] else Vector3(w[1], y, from + d)
		deco.box("concrete", P.call(long * 0.5, G + h + 0.04), Vector3(long, 0.12, 0.44) if w[0] else Vector3(0.44, 0.12, long))
		var n := maxi(roundi(long / 5.0), 1)
		for i in n + 1:
			deco.box("concrete", P.call(clampf(i * long / n, 0.2, long - 0.2), G + h * 0.5 - 0.02), Vector3(0.4, h, 0.5) if w[0] else Vector3(0.5, h, 0.4))
			if i % 4 == 2:
				var turned : float = (0.0 if w[4] > 0.0 else PI) if w[0] else w[4] * PI * 0.5
				street.part("cctv", Transform3D(Basis(Vector3.UP, turned), P.call(i * long / n, G + h - 0.35)) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.26)), Color.WHITE, 0.3)
		var m := maxi(roundi(long / 3.0), 1)
		for i in m:
			street.part("razor_wire", Transform3D((Basis.IDENTITY if w[0] else Basis(Vector3.UP, PI * 0.5)) * Basis.from_scale(Vector3(long / m / 3.0, 1.0, 1.0)), P.call((i + 0.5) * long / m, G + h + 0.12)), Color.WHITE, 0.5)
	# The breach: a broken wall end, rubble, tyre marks.
	for x in [BREACH.x - 1.4, BREACH.x - 0.6, BREACH.y + 0.6, BREACH.y + 1.4]:   # the wall's broken ends, clear between
		furn.box("concrete", Vector3(x, G + 0.25, a.position.y + 1.0 + absf(x - BREACH.x) * 0.3), Vector3(0.8, 0.5, 0.7), Basis(Vector3.UP, x * 0.7))
	# Broken blocks and what the truck left.
	for q : Array in [["litter_box", 453.8, -92.4, 0.4], ["cone", 459.8, -92.2, 0.0], ["barricade", 453.2, -90.4, 0.9]]:
		if StreetKit.part_mesh(q[0]):
			street.part(q[0], Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[1], G, q[2])), Color.WHITE, 0.5)
	# Barrier arms (up) at the gates, their steel gates slid open behind the wall; the monument sign beside the main gate, outside.
	street.part("barrier_arm", Transform3D(Basis.IDENTITY, Vector3(a.position.x + 1.2, G, GATE.x - 0.4)), Color.WHITE, 0.3)
	furn.solid_box("hazard_yellow", Vector3(a.position.x + 1.2, G + 0.55, GATE.x - 0.4), Vector3(0.34, 1.1, 0.34))
	street.part("barrier_arm", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(DOCK_GATE.x - 0.4, G, a.end.y - 1.2)), Color.WHITE, 0.3)
	furn.solid_box("hazard_yellow", Vector3(DOCK_GATE.x - 0.4, G + 0.55, a.end.y - 1.2), Vector3(0.34, 1.1, 0.34))
	for g : Array in [[Vector3(a.position.x + 0.62, G, GATE.y + 2.7), PI * 0.5], [Vector3(a.position.x + 0.62, G, GATE.y + 7.8), PI * 0.5], [Vector3(DOCK_GATE.y + 2.7, G, a.end.y - 0.62), PI], [Vector3(DOCK_GATE.y + 7.8, G, a.end.y - 0.62), PI]]:
		street.part("gate_slide", Transform3D(Basis(Vector3.UP, g[1]), g[0]), Color.WHITE, 0.4)
		furn.solid_box("black_metal", g[0] + Vector3(0, 1.1, 0), Vector3(5.0, 2.2, 0.1), Basis(Vector3.UP, g[1]))
	furn.box("dark_panel", Vector3(a.position.x - 3.0, G + 0.15, GATE.x - 4.0), Vector3(1.1, 0.3, 5.6))
	furn.box("concrete", Vector3(a.position.x - 3.0, G + 1.3, GATE.x - 4.0), Vector3(0.6, 2.0, 5.0))
	for k in 3:
		street.part("hedge", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.8, 0.5, 0.6)), Vector3(a.position.x - 2.15, G, GATE.x - 6.0 + k * 2.0)), Color.WHITE, 0.3)


func _gatehouse() -> void:
	var r := GATEHOUSE
	var yb := G - 0.05
	var top := G + 2.6
	var x0 := r.position.x
	var z0 := r.position.y
	rooms.outer_wall(shell, false, x0 + 0.1, z0, r.end.y, yb, top, -1.0, [[z0 + 1.0, r.end.y - 1.0, G + 1.0, G + 2.1]], "white_paint", INSIDE, 0.2)
	rooms.outer_wall(shell, false, r.end.x - 0.1, z0, r.end.y, yb, top, 1.0, [[z0 + 0.6, r.end.y - 0.6, G + 1.0, G + 2.2]], "white_paint", INSIDE, 0.2)
	rooms.outer_wall(shell, true, z0 + 0.1, x0 + 0.2, r.end.x - 0.2, yb, top, -1.0, [[x0 + 0.6, r.end.x - 0.6, G + 1.0, G + 2.2]], "white_paint", INSIDE, 0.2)
	rooms.outer_wall(shell, true, r.end.y - 0.1, x0 + 0.2, r.end.x - 0.2, yb, top, 1.0, [[x0 + 1.2, x0 + 2.2, yb, G + 2.2]], "white_paint", INSIDE, 0.2)
	rooms.frame(true, r.end.y - 0.1, x0 + 1.2, x0 + 2.2, G, 2.2, 0.2)
	shell.box("band", Vector3(r.get_center().x, top + 0.14, r.get_center().y), Vector3(r.size.x + 0.9, 0.28, r.size.y + 0.9))
	deco.box("lab_floor", Vector3(r.get_center().x, G + 0.006, r.get_center().y), Vector3(r.size.x - 0.4, 0.012, r.size.y - 0.4))
	street.part("troffer", Transform3D(Basis.IDENTITY, Vector3(r.get_center().x, top, r.get_center().y)), Color.WHITE, -0.1)
	rooms.put("desk", Vector3(r.end.x - 0.7, G, r.get_center().y), PI * 0.5)
	street.part("ac_split", Transform3D(Basis(Vector3.UP, PI), Vector3(x0 + 3.3, G + 0.3, z0 - 0.0)), Color.WHITE, 0.3)
	street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.40, 0.6, 1.0)), Vector3(x0 + 0.21, G + 1.55, z0 + 0.58)), Color.WHITE, -0.2)
#endregion


#region The building
func _building() -> void:
	var b := B
	var yb := G - 0.05
	deco.box("lab_floor", Vector3(b.get_center().x, G + 0.006, b.get_center().y), Vector3(b.size.x - 2.0 * WT, 0.012, b.size.y - 2.0 * WT))
	for lvl in 2:
		var y0 := L0 if lvl == 0 else L1
		var y1 := L1 if lvl == 0 else ROOF
		var ya := yb if lvl == 0 else y0
		# South: the lobby's doors, the roll-up doors (ground); windows.
		var skip := [ENTRANCE, ROLLUP[0], ROLLUP[1], Vector2(HALL_X - 0.5, b.end.x)] if lvl == 0 else [Vector2(HALL_X - 0.5, b.end.x)]
		var south := _windows(b.position.x, b.end.x, y0, 4.0, 2.0, skip)
		if lvl == 0:
			south.append([ENTRANCE.x, ENTRANCE.y, ya, y0 + 2.6])
			for r in ROLLUP:
				south.append([r.x, r.y, ya, y0 + 3.2])
		var none := Vector2(HALL_X - 0.5, b.end.x)
		rooms.outer_wall(shell, true, b.end.y - WT * 0.5, b.position.x, b.end.x, ya, y1, 1.0, _merge(south), "white_paint", INSIDE, WT)
		rooms.outer_wall(shell, true, b.position.y + WT * 0.5, b.position.x, b.end.x, ya, y1, -1.0, _windows(b.position.x, b.end.x, y0, 4.0, 2.0, [none]), "white_paint", INSIDE, WT)
		rooms.outer_wall(shell, false, b.position.x + WT * 0.5, b.position.y + WT, b.end.y - WT, ya, y1, -1.0, _windows(b.position.y + WT, b.end.y - WT, y0, 4.5, 2.0, [Vector2(CORE.position.y - 0.3, CORE.end.y + 0.3)]), "white_paint", INSIDE, WT)
		rooms.outer_wall(shell, false, b.end.x - WT * 0.5, b.position.y + WT, b.end.y - WT, ya, y1, 1.0, [], "white_paint", INSIDE, WT)
	_cladding()
	# The upper floor (not over the hall: double height), round the stair; the roof and its parapet.
	for r in around(Rect2(b.position.x + WT, b.position.y + WT, HALL_X - b.position.x - WT, b.size.y - 2.0 * WT), CORE):
		shell.box("concrete", Vector3(r.get_center().x, L1 - 0.15, r.get_center().y), Vector3(r.size.x, 0.3, r.size.y))
	deco.box("lab_floor", Vector3((b.position.x + WT + HALL_X) * 0.5 + 2.2, L1 + 0.006, b.get_center().y), Vector3(HALL_X - b.position.x - WT - 4.4, 0.012, b.size.y - 2.0 * WT))
	shell.box("concrete", Vector3(b.get_center().x, ROOF + 0.15, b.get_center().y), Vector3(b.size.x, 0.3, b.size.y))
	for side in [[Vector3(b.get_center().x, ROOF + 0.8, b.position.y + 0.15), Vector3(b.size.x, 1.0, 0.3)], [Vector3(b.get_center().x, ROOF + 0.8, b.end.y - 0.15), Vector3(b.size.x, 1.0, 0.3)],
			[Vector3(b.position.x + 0.15, ROOF + 0.8, b.get_center().y), Vector3(0.3, 1.0, b.size.y - 0.6)], [Vector3(b.end.x - 0.15, ROOF + 0.8, b.get_center().y), Vector3(0.3, 1.0, b.size.y - 0.6)]]:
		shell.box("concrete", side[0], side[1])
	for k in 3:   # plant on the roof, the fume hoods' stacks
		rooms.put("roof_plant", Vector3(395.0 + k * 14.0, ROOF + 0.3, -63.0), PI * 0.5 * (k % 2), Color.WHITE, 0.3)
		for z : float in [-79.0, -47.0]:
			deco.tube("frame_steel", Vector3(400.0 + k * 5.0, ROOF + 0.3, z), Vector3(400.0 + k * 5.0, ROOF + 3.4, z), 0.24, 12, true)
	# The canopy over the loading apron, its posts.
	shell.box("corrugated_grey", Vector3(APRON.get_center().x, G + 4.2, APRON.get_center().y), Vector3(APRON.size.x, 0.15, APRON.size.y))
	deco.box("band", Vector3(APRON.get_center().x, G + 4.22, APRON.end.y + 0.03), Vector3(APRON.size.x + 0.12, 0.5, 0.06))
	for sx : float in [APRON.position.x - 0.03, APRON.end.x + 0.03]:
		deco.box("band", Vector3(sx, G + 4.22, APRON.get_center().y), Vector3(0.06, 0.5, APRON.size.y))
	for px in [APRON.position.x + 0.3, APRON.end.x - 0.3]:
		furn.box("black_metal", Vector3(px, G + 2.1, APRON.end.y - 0.3), Vector3(0.25, 4.2, 0.25))
		deco.box("hazard_yellow", Vector3(px, G + 0.6, APRON.end.y - 0.3), Vector3(0.27, 1.1, 0.27))
	for k in 5:
		deco.box("black_metal", Vector3(APRON.get_center().x, G + 4.05, APRON.position.y + 1.0 + k * 2.0), Vector3(APRON.size.x, 0.16, 0.10))
	for r in ROLLUP:
		street.part("shutter_roll", Transform3D(Basis.IDENTITY, Vector3((r.x + r.y) * 0.5, G, b.end.y)), Color.WHITE, 0.3)


## What the building wears: a teal band at the floor, thin fins between the windows, the doors' glass and canopy, its name on the parapet.
func _cladding() -> void:
	var b := B
	for y : float in [L1 - 0.16, ROOF + 0.12]:
		for s in [-1.0, 1.0]:
			deco.box("band", Vector3(b.get_center().x, y, (b.position.y - 0.05) if s < 0.0 else (b.end.y + 0.05)), Vector3(b.size.x + 0.2, 0.42, 0.10))
			deco.box("band", Vector3((b.position.x - 0.05) if s < 0.0 else (b.end.x + 0.05), y, b.get_center().y), Vector3(0.10, 0.42, b.size.y))
	for k in 15:
		var x := b.position.x + k * 4.0
		if x > HALL_X:
			break
		deco.box("dark_panel", Vector3(maxf(x, b.position.x + 0.1), L1 + 2.2, b.position.y - 0.09), Vector3(0.12, 4.1, 0.18))
		deco.box("dark_panel", Vector3(maxf(x, b.position.x + 0.1), L1 + 2.2, b.end.y + 0.09), Vector3(0.12, 4.1, 0.18))
	for z in range(int(b.position.y) + 4, int(b.end.y), 4):   # the hall's blank wall: tall louvres
		deco.box("dark_panel", Vector3(b.end.x + 0.04, G + 4.4, float(z)), Vector3(0.08, 5.6, 1.6))
		for k in 14:
			deco.box("frame_steel", Vector3(b.end.x + 0.10, G + 1.9 + k * 0.38, float(z)), Vector3(0.08, 0.03, 1.5), Basis(Vector3.BACK, 0.5))
	deco.box("dark_panel", Vector3(b.get_center().x, G + 0.2, b.position.y - 0.03), Vector3(b.size.x, 0.5, 0.06))
	deco.box("dark_panel", Vector3(b.position.x - 0.03, G + 0.2, b.get_center().y), Vector3(0.06, 0.5, b.size.y))
	# The entrance: glass at both sides of the doors, stopped open; a canopy on two posts; planters.
	var z := b.end.y - WT * 0.5
	for s in [-1.0, 1.0]:
		var x := (ENTRANCE.x + 0.5) if s < 0.0 else (ENTRANCE.y - 0.5)
		furn.box("glass_clear", Vector3(x, G + 1.2, z), Vector3(0.96, 2.36, 0.02))
		for q : Array in [[x - 0.48, 1.2, 0.05, 2.4], [x + 0.48, 1.2, 0.05, 2.4], [x, 0.05, 0.96, 0.1], [x, 2.38, 0.96, 0.06]]:
			deco.box("frame_steel", Vector3(q[0], G + q[1], z), Vector3(q[2], q[3], 0.06))
		furn.box("black_metal", Vector3((ENTRANCE.x + ENTRANCE.y) * 0.5 + s * 3.1, G + 1.5, b.end.y + 2.6), Vector3(0.14, 3.0, 0.14))
		rooms.put("tree_pot", Vector3((ENTRANCE.x + ENTRANCE.y) * 0.5 + s * 2.9, G, b.end.y + 0.8), s, Color.WHITE, 0.3)
	deco.box("frame_steel", Vector3((ENTRANCE.x + ENTRANCE.y) * 0.5, G + 2.5, z), Vector3(ENTRANCE.y - ENTRANCE.x, 0.2, 0.16))
	shell.box("band", Vector3((ENTRANCE.x + ENTRANCE.y) * 0.5, G + 3.08, b.end.y + 1.45), Vector3(7.0, 0.16, 2.8))
	# Its name: on the parapet to the yard and to Songren Road.
	for q : Array in [[Vector3(388.5, ROOF + 1.05, b.end.y + 0.16), 0.0], [Vector3(b.position.x - 0.16, ROOF + 1.05, -56.0), -PI * 0.5]]:
		detail.add_child(StreetKit.letters("蓬萊生技", Transform3D(Basis(Vector3.UP, q[1]), q[0]), 1.7, 0.18, Color(0.05, 0.34, 0.36)))
	for q : Array in [[Vector3(384.0, L1 - 0.6, b.end.y), 0.0], [Vector3(414.0, L1 - 0.6, b.end.y), 0.0], [Vector3(b.position.x, L1 - 0.6, -78.0), -PI * 0.5], [Vector3(b.position.x, L1 - 0.6, -46.0), -PI * 0.5]]:
		street.part("cctv", Transform3D(Basis(Vector3.UP, q[1]), q[0]), Color.WHITE, 0.2)


## The stair: one storey of 4.5 m in two flights either side of a wall (the hospital's core, D-114), the
## space under the second flight filled; at the top, a rail where the first flight's well is open.
func _stair() -> void:
	var s := CORE
	var fl := s.position.y + 2.3
	var bl := fl + 6.0
	var ax := s.position.x + 1.0
	var bx := s.end.x - 1.0
	var mid := (L0 + L1) * 0.5
	InteriorKit.flight(geo, deco, "terrazzo", Vector3(ax, L0, fl), Vector3(ax, mid, bl), 2.0, 13)
	InteriorKit.flight(geo, deco, "terrazzo", Vector3(bx, mid, bl), Vector3(bx, L1, fl), 2.0, 13)
	shell.box("concrete", Vector3(s.get_center().x, (L0 - 0.05 + mid) * 0.5, (bl + s.end.y) * 0.5), Vector3(s.size.x, mid - L0 + 0.05, s.end.y - bl))
	shell.box("concrete", Vector3(bx, (L0 - 0.05 + mid) * 0.5, (fl + bl) * 0.5), Vector3(2.0, mid - L0 + 0.05, bl - fl))
	shell.box("concrete", Vector3(s.get_center().x, L1 - 0.1, (s.position.y + fl) * 0.5), Vector3(s.size.x, 0.2, fl - s.position.y))
	shell.box(INSIDE, Vector3((ax + bx) * 0.5, (L0 + L1 + 1.0) * 0.5, (fl + bl) * 0.5), Vector3(0.4, L1 + 1.0 - L0, bl - fl))
	# The core's east and south walls, both storeys up to the rail's height: below the upper floor and above
	# it, not through it (their faces would lie in the plane of the floor's edge: audit).
	for y in [[L0 - 0.05, L1 - 0.3], [L1, L1 + 1.1]]:
		shell.box(INSIDE, Vector3(s.end.x + 0.1, (y[0] + y[1]) * 0.5, (fl + s.end.y + 0.2) * 0.5), Vector3(0.2, y[1] - y[0], s.end.y + 0.2 - fl))
		shell.box(INSIDE, Vector3(s.get_center().x, (y[0] + y[1]) * 0.5, s.end.y + 0.1), Vector3(s.size.x, y[1] - y[0], 0.2))
	shell.box("steel_brushed", Vector3((s.position.x + ax + 1.0) * 0.5, L1 + 0.55, fl - 0.1), Vector3(ax + 1.0 - s.position.x, 1.1, 0.06))


## The corridor's walls and the rooms' walls, their door openings; what is in each room.
func _rooms() -> void:
	var b := B
	var inner_n := b.position.y + WT
	var inner_s := b.end.y - WT
	for lvl in 2:
		var y0 := L0 if lvl == 0 else L1
		var y1 := (L1 - 0.3) if lvl == 0 else ROOF
		var doors_n := []
		var doors_s := []
		for r in ROOMS:
			if r[4] != lvl or r[5] < 0.0:
				continue
			var d := [r[5] - DOOR_W * 0.5, r[5] + DOOR_W * 0.5, y0, y0 + DOOR_TOP]
			(doors_n if r[3] == "n" else doors_s).append(d)
		if lvl == 0:   # the containment room: glass to the corridor
			doors_n.append([417.0, 427.0, y0 + 0.9, y0 + 2.6])
		_wall_x(CORR.x - 0.075, LOBBY_X, HALL_X, y0, y1, _merge(doors_n), INSIDE, 0.15)
		_wall_x(CORR.y + 0.075, LOBBY_X, HALL_X, y0, y1, _merge(doors_s), INSIDE, 0.15)
		for r in ROOMS:
			if r[4] != lvl or r[5] < 0.0:
				continue
			var north : bool = r[3] == "n"
			var wz : float = CORR.x - 0.075 if north else CORR.y + 0.075
			rooms.frame(true, wz, r[5] - DOOR_W * 0.5, r[5] + DOOR_W * 0.5, y0, DOOR_TOP, 0.15)
			rooms.leaves(true, wz, r[5] - DOOR_W * 0.5, r[5] + DOOR_W * 0.5, y0, 0.15, -1.0 if north else 1.0)
		var top := y1 - 0.45
		for r : Rect2 in [Rect2(LOBBY_X, CORR.x, HALL_X - LOBBY_X, CORR.y - CORR.x), Rect2(LOBBY_X + 0.15, inner_n, (416.0 if lvl == 0 else 410.0) - LOBBY_X - 0.23, CORR.x - 0.15 - inner_n),
				Rect2(416.08, inner_n, 11.84, CORR.x - 0.15 - inner_n) if lvl == 0 else Rect2(410.08, inner_n, 13.84, CORR.x - 0.15 - inner_n), Rect2((428.0 if lvl == 0 else 424.0) + 0.08, inner_n, HALL_X - (428.08 if lvl == 0 else 424.08), CORR.x - 0.15 - inner_n),
				Rect2(LOBBY_X + 0.15, CORR.y + 0.15, 416.0 - LOBBY_X - 0.23, inner_s - CORR.y - 0.15), Rect2(416.08, CORR.y + 0.15, HALL_X - 416.08, inner_s - CORR.y - 0.15)]:
			rooms.ceiling(r, top, "ceiling_tile", Vector2(3.2, 3.2), 0.02)
		for r in around(Rect2(b.position.x + WT, inner_n, LOBBY_X - b.position.x - WT, inner_s - inner_n), CORE.grow(0.2)):
			rooms.ceiling(r.intersection(Rect2(b.position.x + WT, inner_n, LOBBY_X - b.position.x - WT, inner_s - inner_n)), top, "ceiling_tile", Vector2(3.2, 3.2), 0.01)
		# The rooms' west walls on the lobby (no doors), the dividers, the hall's wall.
		_wall_z(LOBBY_X + 0.075, inner_n, CORR.x - 0.15, y0, y1, [], INSIDE, 0.15)
		_wall_z(LOBBY_X + 0.075, CORR.y + 0.15, inner_s, y0, y1, [], INSIDE, 0.15)
		var xs_n := [416.0, 428.0] if lvl == 0 else [410.0, 424.0]
		for x in xs_n:
			_wall_z(x, inner_n, CORR.x - 0.15, y0, y1, [], INSIDE, 0.15)
		_wall_z(416.0, CORR.y + 0.15, inner_s, y0, y1, [], INSIDE, 0.15)
	# The hall's wall, both storeys: the corridor's end opens into the hall below; above, a glazed end over
	# the hall and Victor Tsai's window.
	_wall_z(HALL_X + 0.1, inner_n, inner_s, L0 - 0.05, L1 - 0.3, [[CORR.x + 0.8, CORR.y - 0.8, L0 - 0.05, L0 + DOOR_TOP]], INSIDE, 0.2)
	_wall_z(HALL_X + 0.1, inner_n, inner_s, L1, ROOF, _merge([[-80.0, -70.0, L1 + 1.0, L1 + 2.6], [CORR.x + 0.4, CORR.y - 0.4, L1 + 1.1, L1 + 2.6]]), INSIDE, 0.2)
	shell.box(INSIDE, Vector3(HALL_X + 0.1, L1 - 0.15, b.get_center().y), Vector3(0.2, 0.3, b.size.y - 2.0 * WT))
	_furnish()


func _furnish() -> void:
	# The lobby: the security desk, the logo wall, sofas, plants.
	for k in 2:
		rooms.put("nurse_counter", Vector3(389.75 + k * 2.5, G, -55.2))
	shell.box("band", Vector3(LOBBY_X - 0.3, G + 2.0, -73.5), Vector3(0.1, 3.3, 9.0))
	detail.add_child(StreetKit.letters("蓬萊生技", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(LOBBY_X - 0.40, G + 2.35, -73.5)), 1.2, 0.08, Color(0.78, 0.79, 0.77)))
	detail.add_child(StreetKit.letters("PENGLAI BIOTECH", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(LOBBY_X - 0.38, G + 1.25, -73.5)), 0.42, 0.05, Color(0.78, 0.79, 0.77)))
	for z in [-50.0, -47.2]:
		rooms.put("sofa", Vector3(380.85, G, z), PI * 0.5)
	rooms.put("tree_pot", Vector3(394.6, G, -48.6), 0.5)
	rooms.put("tree_pot", Vector3(381.2, G, -45.0), 1.9)
	rooms.put("vending", Vector3(395.4, G, -51.6), -PI * 0.5)
	street.part("dispenser", Transform3D(Basis(Vector3.UP, PI), Vector3(386.2, G, -45.6)), Color.WHITE, -0.1)
	street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(380.32, G + 1.6, -53.6)), Color.WHITE, -0.1)
	# Lab A and B: benches with their instruments, wall benches, fume hoods along the outside wall.
	for room in [[396.0, 416.0, -82.0 + WT, CORR.x], [396.0, 416.0, CORR.y, -44.0 - WT]]:
		var north : bool = room[2] < -70.0
		var cz : float = (room[2] + room[3]) * 0.5
		for k in 2:
			rooms.put("lab_bench", Vector3(room[0] + 6.0 + k * 8.0, G, cz), 0.0, Color.WHITE, 0.1)
		var wall_z : float = room[2] + 0.5 if north else room[3] - 0.5
		for k in 3:
			rooms.put("fume_hood", Vector3(room[0] + 4.0 + k * 5.0, G, wall_z), 0.0 if north else PI, Color.WHITE, 0.1)
		rooms.put("lab_counter", Vector3(415.45, G, cz + (0.6 if north else -0.4)), -PI * 0.5, Color.WHITE, 0.1)
		rooms.put("gurney" if north else "med_cart", Vector3(398.4, G, cz - 3.0 if north else cz + 2.6), 1.2, Color.WHITE, 0.1)
		rooms.papers(Rect2(room[0] + 2.0, cz + 1.2, 14.0, 1.4), G + 0.012, 9)
	# Containment: tables with straps behind the glass, drips, what dried on the floor.
	for k in 3:
		var p := Vector3(418.5 + k * 3.5, G, -79.0)
		rooms.put("gurney", p, PI)
		street.part("iv_stand", Transform3D(Basis(Vector3.UP, k * 1.3), p + Vector3(0.8, 0, -0.9)), Color.WHITE, -0.2)
		for z : float in [-0.35, 0.25, 0.7]:
			deco.box("black_metal", p + Vector3(0, 0.905, z), Vector3(0.70, 0.012, 0.07), Basis(Vector3.UP, 0.1 * (k - 1)))
		deco.box("headwall", Vector3(p.x, G + 1.42, -81.60), Vector3(1.9, 1.24, 0.05))
		street.part("vitals", Transform3D(Basis.IDENTITY, Vector3(p.x, G, -81.57)), Color.WHITE, -0.2)
	for m : Array in [["splat", Vector3(421.0, G + 0.02, -74.0), 0.4, Vector2(2.6, 2.0)], ["splat", Vector3(425.4, G + 0.02, -76.8), 2.1, Vector2(1.4, 1.1)], ["drag", Vector3(418.8, G + 0.02, -70.0), 0.2, Vector2(0.9, 5.0)], ["drag", Vector3(423.8, G + 0.02, -68.6), -0.4, Vector2(0.8, 4.0)]]:
		street.mark(m[0], m[1], m[2], XinyiHospital.DRIED, m[3], 0.8)
	# The cold room: stores along the wall.
	for k in 3:
		rooms.put("shelf_clinic", Vector3(429.2 + k * 1.26, G, -81.4), 0.0, Color.WHITE, 0.1)
		rooms.put("shelf_clinic", Vector3(428.36, G, -78.6 + k * 1.26), PI * 0.5, Color.WHITE, 0.1)
	rooms.put("med_cart", Vector3(434.4, G, -75.0), 0.7)
	# The packing room: pallets of cases, tables, a pallet truck's worth of empties.
	for k in 4:
		rooms.put("cases_pb", Vector3(420.0 + (k % 2) * 6.0, G, -50.0 + (k / 2) * 4.0), 0.05 * (k - 1))
	rooms.put("desk", Vector3(418.4, G, -59.4), 0.0)
	rooms.put("crates", Vector3(434.6, G, -60.3), 0.0)
	for k in 2:
		rooms.put("shelf_store", Vector3(416.4, G, -56.6 + k * 1.3), PI * 0.5)
	street.part("pallet", Transform3D(Basis.IDENTITY, Vector3(435.0, G, -47.2)), Color.WHITE, -0.3)
	furn.solid_box("wood_light", Vector3(435.0, G + 0.5, -47.2), Vector3(1.2, 1.0, 1.0))
	# Records: rows of cabinets; the desk with the trial schedule.
	for k in 4:
		rooms.put("file_cabinets", Vector3(398.8 + k * 1.42, L1, -81.35))
	for k in 3:
		rooms.put("bookcase", Vector3(405.6 + k * 1.52, L1, -81.45))
	rooms.put("desk", Vector3(SCHEDULE.x + 0.55, L1, SCHEDULE.z + 0.12))
	rooms.put("file_cabinets", Vector3(409.6, L1, -70.0), -PI * 0.5)
	rooms.papers(Rect2(399.0, -78.0, 8.0, 9.0), L1 + 0.012, 26)
	# The server room: racks with lights, cable trays over them.
	for k in 4:
		var rx := 412.5 + k * 3.0
		for i in 7:
			street.part("server_rack", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(rx, L1, -76.55 + i * 0.85)), Color.WHITE, -0.1)
		furn.solid_box("black_metal", Vector3(rx, L1 + 1.0, -74.0), Vector3(1.0, 2.0, 6.0))
		deco.box("frame_steel", Vector3(rx, L1 + 2.75, -74.0), Vector3(0.5, 0.06, 7.4))
	deco.box("frame_steel", Vector3(417.0, L1 + 2.82, -70.2), Vector3(12.0, 0.06, 0.4))
	# Victor Tsai's office: the desk, bookcases, the company's name, a sofa, a plant.
	rooms.put("desk_boss", Vector3(LAPTOP.x, L1, LAPTOP.z))
	furn.solid_box("wood_dark", Vector3(LAPTOP.x, L1 + 0.38, LAPTOP.z), Vector3(2.0, 0.76, 0.9))
	for k in 2:
		rooms.put("bookcase", Vector3(424.35, L1, -80.2 + k * 1.55), PI * 0.5)
	rooms.put("sofa", Vector3(434.0, L1, -68.0), PI)
	rooms.put("tree_pot", Vector3(436.8, L1, -66.6), 0.7)
	deco.box("lab_carpet", Vector3(431.0, L1 + 0.016, -74.6), Vector3(5.4, 0.012, 6.6))
	detail.add_child(StreetKit.letters("蓬萊生技", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(424.12, L1 + 2.35, -73.6)), 0.62, 0.05, Color(0.05, 0.34, 0.36)))
	for k in 2:   # who comes to see him sits before the desk, or in the corner by the bookcases
		rooms.put("office_chair", Vector3(LAPTOP.x - 1.2 + k * 2.4, L1, LAPTOP.z + 2.7), PI + 0.35 * (1 - 2 * k), Color.WHITE, 0.1)
		rooms.put("lobby_sofa", Vector3(427.4, L1, -70.4 + k * 2.9), PI * k, Color.WHITE, 0.1)
		furn.solid_box("wood_dark", Vector3(427.4, L1 + 0.35, -70.4 + k * 2.9), Vector3(2.2, 0.7, 0.8))
	street.part("tea_table", Transform3D(Basis.IDENTITY, Vector3(427.4, L1 + 0.022, -68.95)), Color.WHITE, -0.1)
	furn.solid_box("wood_dark", Vector3(427.4, L1 + 0.25, -68.95), Vector3(1.1, 0.5, 0.6))
	deco.box("lab_carpet", Vector3(427.4, L1 + 0.016, -68.95), Vector3(3.4, 0.012, 3.0))
	# Meeting room and open office.
	rooms.put("meeting", Vector3(406.0, L1, -52.5))
	deco.box("frame_steel", Vector3(415.86, L1 + 1.65, -52.5), Vector3(0.05, 1.32, 2.3))
	deco.box("screen", Vector3(415.82, L1 + 1.65, -52.5), Vector3(0.05, 1.24, 2.2))
	street.part("noticeboard", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(396.16, L1 + 1.65, -53.0)), Color.WHITE, -0.1)
	for k in 6:
		var p := Vector3(419.0 + (k % 3) * 6.0, L1, -56.0 + (k / 3) * 5.0)
		rooms.put("desk", p)
		for side in [-1.0, 1.0]:   # low screens between them
			furn.box("lab_carpet", p + Vector3(side * 1.0, 0.62, 0.1), Vector3(0.05, 1.24, 1.5))
		furn.box("lab_carpet", p + Vector3(0, 0.62, 0.52), Vector3(1.95, 1.24, 0.05))
	rooms.put("file_cabinets", Vector3(437.6, L1, -52.0), -PI * 0.5)
	rooms.put("tree_pot", Vector3(417.0, L1, -45.2), 1.2)
	rooms.papers(Rect2(417.0, -58.0, 18.0, 9.0), L1 + 0.012, 24)
	# The upper hall over the lobby: a sofa and a plant.
	rooms.put("sofa", Vector3(393.0, L1, -81.2))
	rooms.put("tree_pot", Vector3(390.9, L1, -81.0), 0.3)
	_fill_rooms()
	for lvl in 2:   # rails along the corridor
		var y := L0 if lvl == 0 else L1
		var gn := []
		var gs := []
		for r in ROOMS:
			if r[4] == lvl:
				(gn if r[3] == "n" else gs).append(Vector2(r[5] - 1.0, r[5] + 1.0) if r[5] > 0.0 else Vector2(416.8, 427.2))
		rooms.handrail(true, LOBBY_X + 0.2, HALL_X - 0.2, CORR.x, 1.0, y, gn)
		rooms.handrail(true, LOBBY_X + 0.2, HALL_X - 0.2, CORR.y, -1.0, y, gs)
	# Lights: the lobby, the corridor, the labs (the building has power).
	for lp in [Vector3(389.0, L1 - 0.6, -52.0), Vector3(417.0, L1 - 0.6, -63.0), Vector3(406.0, L1 - 0.6, -73.0),
			Vector3(406.0, ROOF - 0.6, -63.0), Vector3(445.0, ROOF - 0.8, -63.0)]:
		_light(lp, Color(0.92, 0.96, 1.0), 1.0, 12.0)
#endregion


## The rooms were halls with one table in them (WP-229): each filled along its walls and in rows; doors, what is searched and worked at, and the guard's place stay free.
func _fill_rooms() -> void:
	const KIND := {"LabA": "lab", "ColdRoom": "cold", "LabB": "lab", "Packing": "packing", "Records": "records", "Meeting": "meeting", "OpenOffice": "office"}
	var keep := {L0: [], L1: []}
	for c : Array in CONTAINERS:
		var p : Vector3 = c[2]
		var q : Vector3 = p + (c[3] as Vector3) * 0.8
		(keep[L1 if p.y > L1 - 1.0 else L0] as Array).append_array([Vector3(p.x, p.z, 0.6), Vector3(q.x, q.z, 0.55)])
	for p : Vector3 in [SERUM_BENCH, PANEL, SCHEDULE, LAPTOP, TERMINAL]:
		(keep[L1 if p.y > L1 - 1.0 else L0] as Array).append(Vector3(p.x, p.z, 1.5))
	for g : Array in GUARDS:
		(keep[L1 if (g[1] as Vector3).y > L1 - 1.0 else L0] as Array).append(Vector3((g[1] as Vector3).x, (g[1] as Vector3).z, 1.2))
	for d : Vector2 in ROLLUP:
		(keep[L0] as Array).append(Vector3((d.x + d.y) * 0.5, B.end.y - WT, 3.0))
	for r : Array in ROOMS:
		if !KIND.has(r[0]):
			continue
		var north : bool = r[3] == "n"
		var y : float = L0 if r[4] == 0 else L1
		var z0 := B.position.y + WT if north else CORR.y + 0.15
		var z1 := CORR.x - 0.15 if north else B.end.y - WT
		var x0 : float = r[1] + (0.15 if r[1] <= LOBBY_X else 0.075)
		var x1 : float = r[2] - 0.075
		rooms.fill_room(Rect2(x0, z0, x1 - x0, z1 - z0), y, KIND[r[0]], keep[y] + [Vector3(r[5], CORR.x - 0.1 if north else CORR.y + 0.1, 2.0)], "n" if north else "s", "", 0.85)
	# Behind the glass; and Victor Tsai's own room: windows on the yard and on the hall, the company's name on the wall left free.
	rooms.fill_room(Rect2(416.075, B.position.y + WT, 11.85, CORR.x - 0.15 - B.position.y - WT), L0, "isolation", [], "", "s", 0.55)
	rooms.fill_room(Rect2(424.075, B.position.y + WT, HALL_X - 424.15, CORR.x - 0.15 - B.position.y - WT), L1, "boss", keep[L1] + [Vector3(431.0, CORR.x - 0.1, 2.0), Vector3(424.1, -73.6, 1.7)], "ne", "", 0.85)
	# The lobby, round the stair's core.
	rooms.fill_room(Rect2(B.position.x + WT, B.position.y + WT, LOBBY_X - B.position.x - WT, B.size.y - 2.0 * WT), L0, "lobby", keep[L0] + [Vector3((ENTRANCE.x + ENTRANCE.y) * 0.5, B.end.y - WT, 3.6), Vector3(LOBBY_X, CORR.x + 2.0, 3.2), Vector3(388.0, -58.0, 2.6),
			Vector3(382.6, -69.5, 2.7), Vector3(382.6, -66.5, 2.7), Vector3(382.6, -63.5, 2.7), Vector3(382.6, -60.5, 2.7)], "wns", "", 0.7)



#region The bioreactor hall, the apron, the yard
func _bioreactor() -> void:
	for t in TANKS:
		var at := Vector3(t.x, G, t.y)
		street.part("bioreactor", Transform3D(Basis.IDENTITY, at), Color.WHITE, -0.1)
		furn.solid_box("concrete", at + Vector3(0, 0.25, 0), Vector3(3.6, 0.5, 3.6))
		furn.solid_box("tank_steel", at + Vector3(0, 4.0, 0), Vector3(2.9, 7.0, 2.9))
		furn.solid_box("tank_steel", at + Vector3(-1.75, 1.6, 0.2), Vector3(0.6, 3.0, 2.2))
		for q : Array in [[0.0, 1.95, 4.2, 0.10], [0.0, -1.95, 4.2, 0.10], [1.95, 0.0, 0.10, 3.8], [-1.95, 0.0, 0.10, 3.8]]:
			deco.box("hazard_yellow", at + Vector3(q[0], 0.016, q[1]), Vector3(q[2], 0.008, q[3]))
		deco.tube("frame_steel", at + Vector3(0, 8.3, 0.6), Vector3(HALL_X + 0.5, G + 8.3, t.y + 0.6), 0.10, 10)
		deco.tube("frame_steel", Vector3(HALL_X + 0.5, G + 8.3, t.y + 0.6), Vector3(HALL_X + 0.5, G + 4.6, t.y + 0.6), 0.10, 10)
	for k in 3:   # the pipes' rack along the wall
		deco.tube("frame_steel", Vector3(HALL_X + 0.45 + k * 0.22, G + 4.6 + 0.16 * (k % 2), -80.5), Vector3(HALL_X + 0.45 + k * 0.22, G + 4.6 + 0.16 * (k % 2), -45.5), 0.07 + 0.02 * (k % 2), 8)
	for z in range(-80, -44, 5):
		deco.box("frame_steel", Vector3(HALL_X + 0.65, G + 4.45, float(z)), Vector3(0.9, 0.06, 0.08))
	for z in range(-79, -44, 6):   # roof beams
		deco.box("dark_panel", Vector3((HALL_X + B.end.x) * 0.5, ROOF - 0.22, float(z)), Vector3(B.end.x - HALL_X - 0.6, 0.42, 0.24))
	rooms.put("control_desk", Vector3(PANEL.x + 0.24, G, PANEL.z), PI * 0.5, Color.WHITE, 0.1)
	for k in 3:   # cases of PB-7C waiting by the hall's door
		rooms.put("cases_pb", Vector3(440.0 + (k % 2) * 1.6, G, -47.2 - (k / 2) * 1.5), 0.04 * k)
	for k in 5:
		street.part("drum", Transform3D(Basis(Vector3.UP, k), Vector3(450.6 - (k % 2) * 0.64, G, -70.2 + k * 0.5)), Color(0.10, 0.25, 0.48) if k % 3 else Color(0.62, 0.62, 0.58), -0.2)
	furn.solid_box("container_blue", Vector3(450.3, G + 0.45, -69.2), Vector3(1.3, 0.9, 2.7))
	rooms.put("lab_counter", Vector3(451.2, G, -57.0), -PI * 0.5, Color.WHITE, 0.1)


func _apron() -> void:
	for tx in TRUCKS:   # box trucks backed up to the roll-up doors (the signs on their sides: lab_signage.json)
		var c := Vector3(tx, G, TRUCK_Z)
		VehicleModels.leave(self, furn, Transform3D(Basis.IDENTITY, c + Vector3(0, 0, 1.25)), "lorry_plain", "", Color(0.08, 0.36, 0.36))
	# A forklift, pallets, cases still to load.
	street.part("forklift", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(412.0, G, -38.0)), Color(0.85, 0.52, 0.06), 0.3)
	furn.solid_box("hazard_yellow", Vector3(412.0, G + 1.0, -38.0), Vector3(1.2, 2.0, 3.0))
	for k in 2:
		street.part("pallet", Transform3D(Basis(Vector3.UP, 0.1 * k), Vector3(409.0, G, -42.4 + k * 1.3)), Color.WHITE, 0.4)
	furn.solid_box("wood_light", Vector3(409.0, G + 0.5, -41.8), Vector3(1.2, 1.0, 2.4))
	rooms.put("cases_pb", Vector3(427.0, G, -42.4), 0.2, Color.WHITE, 0.2)
	rooms.put("cases_pb", Vector3(417.4, G, -36.4), -0.3, Color.WHITE, 0.2)


func _yard() -> void:
	var a := AREA
	# Shipping containers along the east wall, two high in places.
	var paints := [Color(0.55, 0.16, 0.12), Color(0.10, 0.27, 0.45), Color(0.62, 0.62, 0.58), Color(0.16, 0.34, 0.30)]
	for k in 4:
		var c := Vector3(a.end.x - 2.0, G, -70.0 + k * 13.0)
		for high in (2 if k % 2 == 0 else 1):
			street.part("container_20", Transform3D(Basis(Vector3.UP, PI * 0.5 * (1 if k % 3 else -1)), c + Vector3(0.06 * high, 2.6 * high, 0.1 * high)), paints[(k + high * 2) % 4], 0.5)
		furn.solid_box("container_blue", c + Vector3(0, 2.6 if k % 2 == 0 else 1.3, 0), Vector3(2.4, 5.2 if k % 2 == 0 else 2.6, 6.0))
	# Cars along the north wall.
	for k in 5:
		if k == 2:
			continue
		var c := Vector3(369.5 + k * 3.0, G, -90.0)
		var col : String = ["car_paint_white", "car_paint_silver", "", "car_paint_blue", "car_paint_red"][k]
		VehicleModels.leave(self, furn, Transform3D(Basis(Vector3.UP, PI), c), col)
	# Floodlights on poles, lit (Penglai has power).
	for p in [Vector3(350.0, G, -90.0), Vector3(470.0, G, -90.0), Vector3(350.0, G, 35.0), Vector3(470.0, G, 35.0), Vector3(410.0, G, 0.0)]:
		var to : Vector3 = Vector3(410.0, G, -22.0) - p
		street.part("lamp_flood", Transform3D(Basis(Vector3.UP, atan2(to.x, to.z)), p), Color.WHITE, 2.3)
		furn.solid_box("black_metal", p + Vector3(0, 4.0, 0), Vector3(0.25, 8.0, 0.25))
		_light(p + Vector3(0, 7.5, 0), Color(1.0, 0.92, 0.75), 5.0, 34.0)
	# The company's trees along the walls, on strips of grass; bins; what the guards put up.
	for q : Array in [[Rect2(347.0, -16.0, 5.0, 50.0), 6, "tree_slim"], [Rect2(356.0, 34.0, 60.0, 4.6), 7, "tree_camphor"], [Rect2(347.0, -88.0, 5.0, 46.0), 5, "tree_camphor"]]:
		var r : Rect2 = q[0]
		deco.box("lawn", Vector3(r.get_center().x, G + 0.03, r.get_center().y), Vector3(r.size.x, 0.06, r.size.y))
		street.lawn(r, G + 0.06, [], 0.60)
		for e : Array in [[Vector3(r.get_center().x, G + 0.05, r.position.y), Vector3(r.size.x + 0.2, 0.12, 0.14)], [Vector3(r.get_center().x, G + 0.05, r.end.y), Vector3(r.size.x + 0.2, 0.12, 0.14)],
				[Vector3(r.position.x, G + 0.05, r.get_center().y), Vector3(0.14, 0.12, r.size.y)], [Vector3(r.end.x, G + 0.05, r.get_center().y), Vector3(0.14, 0.12, r.size.y)]]:
			deco.box("concrete", e[0], e[1])
		var n : int = q[1]
		for i in n:
			var t := Vector2(r.get_center().x, r.position.y + r.size.y * (i + 0.5) / n) if r.size.y > r.size.x else Vector2(r.position.x + r.size.x * (i + 0.5) / n, r.get_center().y)
			if t.y < -88.0 or (absf(t.x - 350.0) < 2.0 and (absf(t.y - 35.0) < 2.5 or absf(t.y + 90.0) < 2.5)):
				continue
			street.part(q[2], Transform3D(Basis(Vector3.UP, i * 1.9) * Basis.from_scale(Vector3.ONE * (0.8 + 0.12 * (i % 3))), Vector3(t.x, G + 0.05, t.y)), Color.WHITE, 0.3)
			furn.solid_box("wood_dark", Vector3(t.x, G + 1.0, t.y), Vector3(0.36, 2.0, 0.36))
	_bays()
	SceneGroups.build(self, &"lab_yard", furn, func(_x: float, _z: float) -> float: return G)   # WP-253
	for k in 3:
		rooms.put("crates", Vector3(444.0 + k * 1.35, G, -42.9), PI, Color.WHITE, 0.4)
	for q : Array in [[353.6, -31.2, 0.3], [353.8, -19.0, -0.2], [420.6, 37.0, PI * 0.5]]:
		street.part("sandbags", Transform3D(Basis(Vector3.UP, PI * 0.5 + q[2]), Vector3(q[0], G, q[1])), Color.WHITE, 0.4)
		furn.solid_box("wood_light", Vector3(q[0], G + 0.45, q[1]), Vector3(1.8, 0.9, 0.6), Basis(Vector3.UP, PI * 0.5 + q[2]))
	for c : Vector3 in [Vector3(357.0, G, -27.8), Vector3(357.4, G, -22.0), Vector3(424.4, G, 28.0), Vector3(414.8, G, -33.6)]:
		street.part("cone", Transform3D(Basis.IDENTITY, c), Color.WHITE, 0.3)


## The staff's car park in the south of the yard, a few cars left in it, and what the trucks brought, set down in the open (WP-229): clear of the guards' rounds and
## of the way from gate to gate.
func _bays() -> void:
	const FROM := Vector2(370.0, 25.6)
	const BAY := Vector2(2.6, 5.4)
	var white := Color(0.84, 0.84, 0.80)
	for k in 16:
		street.mark("", Vector3(FROM.x + k * BAY.x, G + 0.012, FROM.y + BAY.y * 0.5), 0.0, white, Vector2(0.10, BAY.y), 0.55)
	street.mark("", Vector3(FROM.x + 7.5 * BAY.x, G + 0.012, FROM.y + BAY.y), PI * 0.5, white, Vector2(0.10, 15 * BAY.x), 0.55)
	for v : Array in [[1, "car_paint_silver", 0.03, 0.0], [2, "car_paint_white", -0.04, PI], [6, "black_metal", 0.02, 0.0], [10, "car_paint_red", 0.05, 0.0], [13, "car_paint_white", -0.02, PI]]:
		VehicleModels.leave(self, furn, Transform3D(Basis(Vector3.UP, float(v[3]) + float(v[2])), Vector3(FROM.x + (v[0] + 0.5) * BAY.x, G, FROM.y + BAY.y * 0.5)), v[1])
	for k in 3:   # where the trucks wait for a door
		var x := 444.0 + k * 5.0
		for side : float in [-1.9, 1.9]:
			street.mark("", Vector3(x + side, G + 0.012, 18.0), 0.0, white, Vector2(0.12, 11.0), 0.5)
		street.mark("", Vector3(x, G + 0.012, 23.5), PI * 0.5, white, Vector2(0.12, 3.8), 0.5)
	VehicleModels.leave(self, furn, Transform3D(Basis(Vector3.UP, 0.02), Vector3(449.0, G, 18.2)), "lorry_plain", "", Color(0.08, 0.36, 0.36))
	var keep := [Vector3(362.0, 20.0, 3.0), Vector3(410.0, 0.0, 2.0)]
	for k in 8:
		keep.append(Vector3(429.0, 32.0 - k * 5.0, 5.0))
	street.solids = furn
	street.scatter(Rect2(368.0, -4.0, 42.0, 26.0), G, "quay", 5, keep, 4.0)
	street.scatter(Rect2(436.0, -5.0, 32.0, 15.0), G, "quay", 4, keep, 3.0)


func _light(at: Vector3, col: Color, energy: float, range_m: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = energy
	l.omni_range = range_m
	l.shadow_enabled = false
	l.position = at
	add_child(l)
	lights.append(l)
#endregion


#region Props, guards, signs, markers
func _props() -> void:
	props.append(_prop("TrialSchedule", SCHEDULE + Vector3(0, 0.79, 0), "Read the binder", &"a2_evidence_3", _read_schedule, "binder", Vector3(0.32, 0.06, 0.42)))
	props.append(_prop("VictorLaptop", LAPTOP + Vector3(0, 0.8, 0), "Open the laptop", &"a2_victor", _open_laptop, "laptop", Vector3(0.4, 0.04, 0.3)))
	props.append(_prop("BioreactorPanel", PANEL + Vector3(0.1, 1.3, 0), "Read the panel", &"a2_pb7c", _read_panel, "", Vector3(0.16, 0.6, 1.1)))   # the control desk's screens
	# WP-109: the serum bench on Lab A's first bench, at its corridor-side edge.
	serum_bench = SerumBench.place(self, SERUM_BENCH)


func _prop(prop_name: String, at: Vector3, text: String, target: StringName, action: Callable, look: String, size: Vector3) -> StaticBody3D:
	return StoryKit.prop(self, prop_name, global_transform * at, text, target, action, look, size)


func _flag(f: String) -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.set_flag(f, true)


func _read_schedule(_pic = null) -> void:
	_flag("a2_evidence_3")
	StoryKit.hint(get_tree(), "PB-7 CLINICAL PROGRAMME: SCHEDULE. Phase 1, Xinyi General, ward 8. Phase 2, Linkou care home (unregistered). Signed: V. Tsai, Chief Executive; Lin Y. T., Lead Scientist. You take the binder.")


func _open_laptop(_pic = null) -> void:
	_flag("a2_victor_seen")
	StoryKit.hint(get_tree(), "One file on the desktop: a video message, recorded the night before the outbreak.")


func _read_panel(_pic = null) -> void:
	if _act4():   # WP-082 stage 3: after Act 3, the panel restarts the bioreactor
		restart_bioreactor()
		return
	_flag("a2_pb7c_seen")
	StoryKit.hint(get_tree(), "PB-7C. Batch 14. 340 doses. Released. Shipping: Keelung port, cold chain.")


#region WP-082 stage 3: staying for the cure
func _act4_props() -> void:
	generator = _prop("Generator", GENERATOR + Vector3(0, 0.8, 0), "The bioreactor's generator", &"a4_lab_generator", fuel_generator, "genset", Vector3(2.4, 1.6, 1.2))
	terminal = _prop("ServerTerminal", TERMINAL + Vector3(0, 0.72, 0), "A server terminal", &"a4_lab_server", copy_research, "terminal_kvm", Vector3(1.0, 1.44, 0.45))
	status_lamp = MeshInstance3D.new()
	status_lamp.name = "StatusLamp"
	var lm := BoxMesh.new()
	lm.size = Vector3(0.04, 0.12, 0.12)
	status_lamp.mesh = lm
	status_lamp.position = PANEL + Vector3(0.09, 1.7, 0.0)
	add_child(status_lamp)
	status_light = OmniLight3D.new()
	status_light.position = PANEL + Vector3(-0.2, 1.7, 0.0)
	status_light.omni_range = 2.5
	status_light.light_energy = 0.3
	add_child(status_light)
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm and !mm.flag_changed.is_connected(_on_flag):
		mm.flag_changed.connect(_on_flag)
	_refresh()


func _on_flag(f: String, _v) -> void:
	if f == "a3_done" or f.begins_with("a4_"):
		_refresh.call_deferred()


## After Act 3, in story mode.
func _act4() -> bool:
	var mm := get_node_or_null(^"/root/MissionManager")
	return mm != null and mm.has_flag("a3_done") and GameMode.is_story()


func _has(f: String) -> bool:
	var mm := get_node_or_null(^"/root/MissionManager")
	return mm != null and mm.has_flag(f)


## True while the bioreactor runs: before Act 4 (Penglai's), or once restarted.
func bioreactor_running() -> bool:
	return !_act4() or _has("a4_bioreactor_power")


func _refresh() -> void:
	if !is_instance_valid(status_lamp):
		return
	var on := bioreactor_running()
	var col := Color(0.2, 1.0, 0.35) if on else Color(1.0, 0.15, 0.1)
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 2.0
	status_lamp.material_override = m
	status_light.light_color = col
	var act4 := _act4()
	_relabel(generator, "Fuel the generator" if act4 and !_has("a4_generator_fuelled") else "The bioreactor's generator")
	_relabel(terminal, "Copy Dr. Lin's research" if act4 else "A server terminal")
	if props.size() > 2:
		_relabel(props[2], ("Restart the bioreactor" if !_has("a4_bioreactor_power") else "Read the panel") if act4 else "Read the panel")


func _relabel(prop: Node, text: String) -> void:
	if is_instance_valid(prop) and prop.get("interaction_text") != text:
		prop.set("text", text)
		prop.set("interaction_text", text)
		prop.emit_signal(&"object_state_updated", text)


## The server terminal: Dr. Lin's missing research, onto a drive (while Zhen carries none).
func copy_research(_pic = null) -> void:
	if !_act4():
		StoryKit.hint(get_tree(), "PENGLAI BIOTECH R&D. Access by staff card.")
		return
	if _has("a2_lin_given"):
		StoryKit.hint(get_tree(), "Dr. Lin's research is here. Without her, it is only numbers.")
		return
	if StoryKit.count(get_tree(), &"lin_research") > 0:
		StoryKit.hint(get_tree(), "You already carry Dr. Lin's research.")
		return
	StoryKit.give(get_tree(), &"lin_research", 1)
	_flag("a4_research_copied")
	StoryKit.hint(get_tree(), "The PB-7C culture logs and Dr. Lin's last six weeks of work, on a drive.")
	_think("a4_stay.01")


## The generator: a fuel can in its tank, and it runs.
func fuel_generator(_pic = null) -> void:
	if !_act4():
		StoryKit.hint(get_tree(), "The bioreactor's own generator, running.")
		return
	if _has("a4_generator_fuelled"):
		StoryKit.hint(get_tree(), "The generator runs. The bioreactor's panel next.")
		return
	if StoryKit.take(get_tree(), &"fuel_can", 1) < 1:
		StoryKit.hint(get_tree(), "The generator's tank is dry. It takes a fuel can.")
		return
	_flag("a4_generator_fuelled")
	StoryKit.hint(get_tree(), "The generator coughs, then runs. Now the bioreactor's panel.")
	_think("a4_stay.02")
	var ns := get_node_or_null(^"/root/NoiseSystem")
	if ns:
		ns.emit_noise(GENERATOR, 30.0, 0.8, NoiseEvent.Type.OTHER, self)


## The panel: with the generator running, the bioreactor restarts.
func restart_bioreactor() -> void:
	if _has("a4_bioreactor_power"):
		StoryKit.hint(get_tree(), "BIOREACTOR 2: RUNNING. Culture medium warming. Batch 15: awaiting source material.")
		return
	if !_has("a4_generator_fuelled"):
		StoryKit.hint(get_tree(), "BIOREACTOR 2: NO POWER. Generator fuel: empty.")
		return
	_flag("a4_bioreactor_power")
	StoryKit.hint(get_tree(), "BIOREACTOR 2: RUNNING. Batch 15: awaiting source material.")
	# WP-212 (D-285): what it is for, now: the people with the bands. Dr. Lin on the phone.
	StorySequence.play(self, [0.6, "a4_stay.03"] + ([] if _has("a2_lin_given") else [1.6, "a4_stay.lin_1", "a4_stay.zhen_4", "a4_stay.lin_2", "a4_stay.zhen_5", 0.8, "a4_stay.lin_3"]), {&"zhen": StoryKit.player(get_tree())})


## Zhen says what he makes of it (WP-211).
func _think(id: String) -> void:
	StorySequence.play(self, [0.6, id], {&"zhen": StoryKit.player(get_tree())})
#endregion


## The guards, but not one this game has killed (WP-144: flag penglai_dead_<id>).
func _place_guards() -> void:
	for g in GUARDS:
		if PenglaiGuard.is_dead_saved(get_tree(), g[0]):
			continue
		var n := (load("res://game/characters/penglai/penglai_guard.tscn") as PackedScene).instantiate() as PenglaiGuard
		n.name = "Guard_" + String(g[0]).get_file()
		n.save_id = g[0]
		n.territory = AREA.grow(1.0)   # the compound and its gateways: not the street
		n.post_facing = g[2]
		if !(g[3] as Array).is_empty():
			n.patrol = PackedVector3Array(g[3])
		add_child(n)
		n.global_position = g[1]
		guards.append(n)


func _signs() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SIGNAGE))
	if data == null:
		push_error("NangangLab: cannot read %s" % SIGNAGE)
		return
	for s in data["signs"]:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var n := XinyiSouthDressing._normal(s.faces)
		var w : float = s.width
		var id := "lab:" + String(s.id)
		if s.id == "lab_containment" or s.id == "lab_hall" or String(s.kind) != "shop":
			rooms.board(id, pos, n, w)
		else:
			street.hang(id, pos, n, w, 0.07)
		boards += 1


func _markers() -> void:
	for m in [["LabGate", Vector3(AREA.position.x - 4.0, G + 0.1, (GATE.x + GATE.y) * 0.5)],
			["LabDockGate", Vector3((DOCK_GATE.x + DOCK_GATE.y) * 0.5, G + 0.1, AREA.end.y + 4.0)],
			["LabBreach", Vector3((BREACH.x + BREACH.y) * 0.5, G + 0.1, AREA.position.y - 3.0)],
			["LabLobby", Vector3(388.0, G + 0.1, -51.0)],
			["LabRecords", Vector3(SCHEDULE.x, L1 + 0.1, SCHEDULE.z + 1.2)],
			["LabOffice", Vector3(LAPTOP.x, L1 + 0.1, LAPTOP.z + 1.2)],
			["LabBioreactor", Vector3(PANEL.x + 1.5, G + 0.1, PANEL.z)]]:
		var mk := Marker3D.new()
		mk.name = m[0]
		mk.position = m[1]
		add_child(mk)
#endregion
