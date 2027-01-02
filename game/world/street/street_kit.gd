class_name StreetKit
extends RefCounted
## Taiwanese streets out of parts (WP-208): fronts of tiled walk-ups (windows set into the wall, balconies closed in or caged, iron
## window cages, awnings, air conditioners, pipes, sheds and tanks on the roofs), arcades, shop signs over the lane, power poles
## and their cables, plants, what stands about on the pavement, and the paint on the road. A region describes its plots and
## lanes; this lays the parts out (the same way every time) and draws them: walls as one mesh, each part as copies in cells.

const DIR := "res://assets/street/"
const LETTERS := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const CELL := 26.0
## Parts seen from afar; the others are drawn only close by.
const BIG := ["mall_portal", "mall_banner_0", "mall_banner_1", "mall_banner_2", "mall_info", "food_front_0", "food_front_1", "food_front_2", "food_front_3", "food_front_4", "food_front_5", "mall_sign_0", "mall_sign_1", "mall_sign_2", "mall_sign_3", "mall_sign_4", "mall_sign_5", "mall_sign_6", "mall_sign_7", "mall_sign_8", "mall_sign_9", "mall_sign_10", "mall_sign_11", "mall_sign_12", "mall_sign_13", "mall_sign_14", "mall_sign_15", "mall_sign_16", "mall_sign_17",
	"win_a", "win_b", "win_c", "win_d", "win_strip", "win_strip_b", "cage_bars", "cage_arch", "cage_diamond", "cage_flat", "cage_deep", "cage_balcony_bars",
	"cage_balcony_arch", "cage_balcony_diamond", "awn_green", "awn_canvas", "tin_canopy", "shed_tin", "roof_frame", "tank", "shutter", "pole", "ac_split", "ac_stack", "ac_window", "tree_roof", "vine", "vine_bloom", "cage_deep_green", "lamp", "bush", "bush_bloom", "bush_taro", "scrub", "gable_window", "banyan", "win_old", "gable_old", "baluster_old", "bartizan", "flag", "squid_boat", "boat_fishing", "boat_small", "ferry", "tetrapod", "kiosk", "bus_shelter", "parasol", "lamp_river"]
## Parts with sprays of leaves cut out of leaves.png (tools/assets/street/foliage.py).
const LEAFY := ["weeds", "banyan", "bush", "bush_bloom", "bush_taro", "tree_roof", "tree_camphor", "tree_camphor_dot", "tree_slim", "tree_pot", "hedge", "palm", "vine", "vine_bloom", "pots_row", "pots_corner", "pots_sill", "grass_tuft", "grass_mat", "fern_tuft", "taro_tuft", "scrub", "cage_deep_green", "veg_bed_green", "wood_crown", "office_plant", "mall_bench_green", "mall_planter_green"]
## What grows in a part that takes its copy's own colour is a part of its own, put with it.
const WITH := {"cage_deep": "cage_deep_green", "veg_bed": "veg_bed_green", "mall_bench": "mall_bench_green", "mall_planter": "mall_planter_green"}
## One in so many of these is another plant.
const OTHERS := {"vine": ["vine", "vine", "vine_bloom", "vine", "vine"], "bush": ["bush", "bush_bloom", "bush", "bush_taro"]}
const FAR := 160.0
const NEAR := 58.0
const MARKET := ["container_40", "container_20", "container_open", "rack_bay", "forklift", "scrap_heap", "guard_booth", "earth_god", "veg_bed", "hoop", "fuel_pump", "pallet", "offering_table", "altar", "veg_bed_green", "plane_light", "bowser", "airstairs", "bag_carts", "checkin", "fids", "trolleys", "windsock", "tent_army", "glazing", "glazing_door", "noise_wall", "guard_rail", "lamp_road", "lantern_miao", "cannon", "net_heap", "seats", "produce_stand", "sandbags", "hive", "censer", "furnace", "lion", "tree_camphor", "tree_slim", "tree_pot", "palm", "hedge", "pole_side", "shopfront", "shopfront_b", "vending", "temple_roof", "temple_beam", "temple_pillar", "temple_wall", "temple_doors", "cart_fry", "cart_grill", "cart_steam", "cart_fruit", "cart_drink", "cart_darts", "cart_clothes", "tarp"]
## Seen from the whole district: never faded out, the simpler drawing only from far off.
const LANDMARK := ["ship_cutter", "ship_freighter", "crane_quay", "guanyin", "mast_light", "squid_boat", "earth_god", "airliner", "tower_cab", "palace_hotel", "fuel_tank"]
const FULL := 32.0                   # beyond this (to a cell's middle) the simpler drawing of a part
const HEAVY := 3000                  # a part of more triangles than this is drawn simply from FULL_HEAVY on
const FULL_HEAVY := 23.0
## Parts whose shadows are seen.
const SHADED := ["cage_bars", "cage_arch", "cage_diamond", "cage_deep", "cage_balcony_bars", "cage_balcony_arch", "cage_balcony_diamond", "awn_green", "awn_canvas", "tin_canopy", "shed_tin",
	"roof_frame", "tank", "pole", "ac_split", "ac_stack", "ac_window", "tree_roof", "vine", "vine_bloom", "bush", "bush_bloom", "bush_taro", "scrub", "banyan", "laundry", "barricade", "gable_old", "bartizan", "flag", "squid_boat", "boat_fishing", "boat_small", "ferry", "tetrapod", "kiosk", "bus_shelter", "parasol", "cannon", "park_bench"]
## Paint of cages and rails, sheet roofs, shutters, washing.
const IRON := [Color(0.80, 0.80, 0.75), Color(0.66, 0.67, 0.66), Color(0.30, 0.48, 0.40), Color(0.34, 0.47, 0.60), Color(0.44, 0.32, 0.25), Color(0.73, 0.68, 0.56)]
const TIN := [Color(0.36, 0.54, 0.44), Color(0.74, 0.74, 0.70), Color(0.58, 0.30, 0.23), Color(0.42, 0.52, 0.64), Color(0.62, 0.62, 0.58)]
const SHUTTER := [Color(0.66, 0.66, 0.63), Color(0.50, 0.60, 0.55), Color(0.72, 0.66, 0.54), Color(0.52, 0.58, 0.65), Color(0.58, 0.55, 0.50), Color(0.75, 0.74, 0.69)]
const CLOTH := [Color(0.62, 0.20, 0.18), Color(0.20, 0.32, 0.55), Color(0.75, 0.62, 0.30), Color(0.35, 0.48, 0.38), Color(0.70, 0.44, 0.52)]
const PVC := [Color(0.62, 0.61, 0.57), Color(0.50, 0.50, 0.48), Color(0.56, 0.36, 0.22), Color(0.72, 0.71, 0.66)]
## Walls: pattern, metres it covers, the tile's colour, some tiles' colour, the joint, how black the rain has made it. "raw" is bare concrete.
const WALLS := {
	"grey_square": ["square", Vector2(1.0, 1.0), Color(0.66, 0.66, 0.62), Color(0.73, 0.73, 0.69), Color(0.44, 0.44, 0.42), 0.62],
	"white_mosaic": ["mosaic", Vector2(1.02, 1.02), Color(0.80, 0.79, 0.74), Color(0.86, 0.85, 0.80), Color(0.52, 0.51, 0.48), 0.66],
	"cream_long": ["long", Vector2(0.94, 0.95), Color(0.80, 0.72, 0.56), Color(0.86, 0.79, 0.64), Color(0.58, 0.54, 0.46), 0.50],
	"brown_brick": ["brick", Vector2(0.93, 0.95), Color(0.53, 0.40, 0.31), Color(0.64, 0.52, 0.41), Color(0.66, 0.63, 0.58), 0.50],
	"oxblood": ["brick", Vector2(0.93, 0.95), Color(0.56, 0.32, 0.25), Color(0.64, 0.42, 0.33), Color(0.62, 0.58, 0.53), 0.55],
	"pink_square": ["square", Vector2(1.0, 1.0), Color(0.74, 0.60, 0.55), Color(0.80, 0.68, 0.62), Color(0.58, 0.53, 0.50), 0.55],
	"sand_upright": ["upright", Vector2(0.95, 0.94), Color(0.72, 0.64, 0.51), Color(0.79, 0.72, 0.60), Color(0.50, 0.47, 0.40), 0.50],
	"green_mosaic": ["mosaic", Vector2(1.02, 1.02), Color(0.40, 0.52, 0.47), Color(0.60, 0.68, 0.62), Color(0.50, 0.52, 0.48), 0.72],
	"white_long": ["long", Vector2(0.94, 0.95), Color(0.82, 0.81, 0.76), Color(0.76, 0.75, 0.70), Color(0.56, 0.55, 0.52), 0.56],
	"raw": ["", Vector2.ONE, Color.WHITE, Color.WHITE, Color.WHITE, 0.95],
	"plaster": ["", Vector2.ONE, Color.WHITE, Color.WHITE, Color.WHITE, 0.60],
	"paint_cream": ["", Vector2.ONE, Color(0.78, 0.72, 0.58), Color.WHITE, Color.WHITE, 0.80],     # concrete under an old coat of paint
	"paint_green": ["", Vector2.ONE, Color(0.56, 0.65, 0.57), Color.WHITE, Color.WHITE, 0.80],
	"paint_white": ["", Vector2.ONE, Color(0.76, 0.76, 0.73), Color.WHITE, Color.WHITE, 0.85],
	"paint_pink": ["", Vector2.ONE, Color(0.74, 0.60, 0.54), Color.WHITE, Color.WHITE, 0.80],
	"paint_temple": ["", Vector2.ONE, Color(0.62, 0.11, 0.075), Color.WHITE, Color.WHITE, 0.42],   # a temple's vermilion
	"tin_green": ["tin", Vector2(1.9, 4.8), Color(0.20, 0.42, 0.33), Color(0.25, 0.47, 0.38), Color(0.38, 0.20, 0.11), 0.42],   # corrugated sheet over a wet gable
	"tin_blue": ["tin", Vector2(1.9, 4.8), Color(0.25, 0.40, 0.55), Color(0.32, 0.47, 0.60), Color(0.38, 0.20, 0.11), 0.42],
	"tin_cream": ["tin", Vector2(1.9, 4.8), Color(0.74, 0.69, 0.56), Color(0.78, 0.74, 0.62), Color(0.42, 0.24, 0.13), 0.50],
	"tin_red": ["tin", Vector2(1.9, 4.8), Color(0.50, 0.17, 0.13), Color(0.55, 0.22, 0.17), Color(0.34, 0.19, 0.12), 0.42],
	"tunnel": ["square", Vector2(3.0, 3.0), Color(0.72, 0.71, 0.62), Color(0.66, 0.65, 0.57), Color(0.36, 0.35, 0.31), 1.0],   # a road tunnel's tiles, black with exhaust
	"tin_white": ["tin", Vector2(1.9, 4.8), Color(0.78, 0.79, 0.76), Color(0.82, 0.83, 0.80), Color(0.42, 0.24, 0.13), 0.42],
	"stone": ["brick", Vector2(3.6, 3.7), Color(0.42, 0.41, 0.37), Color(0.50, 0.49, 0.45), Color(0.23, 0.25, 0.19), 0.95],      # a hill's retaining wall, moss in the joints
	"old_brick": ["brick", Vector2(1.95, 1.0), Color(0.50, 0.215, 0.145), Color(0.40, 0.165, 0.115), Color(0.52, 0.47, 0.40), 0.50],   # bricks of 1910, 24 x 7 cm
	"paint_stone": ["", Vector2.ONE, Color(0.60, 0.56, 0.47), Color.WHITE, Color.WHITE, 0.72],      # washed stone (洗石子)
	"paint_fort": ["", Vector2.ONE, Color(0.56, 0.155, 0.095), Color.WHITE, Color.WHITE, 0.50],     # Fort San Domingo's red
	"roof_tile": ["rooftile", Vector2(1.9, 1.7), Color(0.50, 0.215, 0.13), Color(0.42, 0.16, 0.10), Color(0.10, 0.06, 0.045), 0.45],
	"plank": ["plank", Vector2(3.6, 1.5), Color(0.40, 0.33, 0.25), Color(0.47, 0.41, 0.33), Color(0.05, 0.045, 0.04), 0.35],
	"school": ["mosaic", Vector2(1.2, 1.2), Color(0.86, 0.80, 0.67), Color(0.90, 0.85, 0.74), Color(0.66, 0.62, 0.54), 0.40],
	"school_red": ["square", Vector2(1.6, 1.6), Color(0.58, 0.25, 0.18), Color(0.64, 0.31, 0.23), Color(0.50, 0.46, 0.42), 0.42],
	"clinic": ["long", Vector2(1.5, 1.5), Color(0.86, 0.87, 0.86), Color(0.82, 0.84, 0.83), Color(0.62, 0.63, 0.62), 0.40],
	"tin_grey": ["tin", Vector2(1.9, 4.8), Color(0.60, 0.62, 0.62), Color(0.66, 0.67, 0.67), Color(0.42, 0.24, 0.13), 0.55],
	"indoor": ["", Vector2.ONE, Color(0.80, 0.79, 0.73), Color(0.80, 0.79, 0.73), Color.WHITE, 0.28],        # painted, green below
	"indoor_floors": ["", Vector2.ONE, Color(0.80, 0.79, 0.73), Color(0.80, 0.79, 0.73), Color.WHITE, 0.28],   # the same on every storey (a hospital)
	"indoor_tile": ["square", Vector2(2.2, 2.2), Color(0.86, 0.86, 0.82), Color(0.80, 0.81, 0.78), Color(0.52, 0.51, 0.48), 0.26],   # a kitchen's white tiles
	"indoor_school": ["", Vector2.ONE, Color(0.80, 0.77, 0.67), Color(0.80, 0.77, 0.67), Color.WHITE, 0.22],   # a school's: cream over a green lower half
	"indoor_office": ["", Vector2.ONE, Color(0.76, 0.755, 0.72), Color(0.76, 0.755, 0.72), Color.WHITE, 0.09],   # an office's: a grey rubber skirting
	"indoor_tile_home": ["square", Vector2(2.2, 2.2), Color(0.84, 0.83, 0.77), Color(0.80, 0.80, 0.75), Color(0.68, 0.67, 0.62), 0.14],   # a flat's kitchen and bathroom
	"indoor_metro": ["", Vector2(1.2, 0.62), Color(0.74, 0.73, 0.69), Color(0.74, 0.73, 0.69), Color.WHITE, 0.22],   # a metro station's enamelled panels (the size: one panel's)
	"indoor_metro_dark": ["", Vector2(1.2, 0.62), Color(0.54, 0.535, 0.51), Color(0.54, 0.535, 0.51), Color.WHITE, 0.45],   # over its tracks, grey with brake dust
	"indoor_metro_stone": ["", Vector2(1.8, 0.9), Color(0.50, 0.45, 0.375), Color(0.50, 0.45, 0.375), Color.WHITE, 0.10],   # Taipei 101's stone, in sheets
	"indoor_tower_dark": ["", Vector2(1.5, 0.9), Color(0.27, 0.27, 0.275), Color(0.27, 0.27, 0.275), Color.WHITE, 0.08],   # its observatory's walls, in dark sheets (WP-232)
	"indoor_store": ["", Vector2.ONE, Color(0.87, 0.87, 0.85), Color(0.87, 0.87, 0.85), Color.WHITE, 0.08],   # a convenience store's, a grey skirting (WP-238: they were one flat white)
	"indoor_lab": ["", Vector2.ONE, Color(0.80, 0.82, 0.81), Color(0.80, 0.82, 0.81), Color.WHITE, 0.10],   # white, a teal skirting
	"indoor_home": ["", Vector2.ONE, Color(0.80, 0.77, 0.69), Color(0.80, 0.77, 0.69), Color.WHITE, 0.07],   # a flat's painted walls with a wooden skirting
	"indoor_home_green": ["", Vector2.ONE, Color(0.66, 0.72, 0.64), Color(0.66, 0.72, 0.64), Color.WHITE, 0.07],
	"indoor_home_pink": ["", Vector2.ONE, Color(0.80, 0.70, 0.64), Color(0.80, 0.70, 0.64), Color.WHITE, 0.07],
	"indoor_home_blue": ["", Vector2.ONE, Color(0.66, 0.72, 0.75), Color(0.66, 0.72, 0.75), Color.WHITE, 0.07],
	"indoor_home_white": ["", Vector2.ONE, Color(0.83, 0.83, 0.80), Color(0.83, 0.83, 0.80), Color.WHITE, 0.07],
	"panel_white": ["", Vector2(2.0, 0.9), Color(0.74, 0.755, 0.76), Color.WHITE, Color.WHITE, 0.20],      # sheets of cladding (the size: one sheet's, metres)
	"panel_grey": ["", Vector2(2.0, 0.9), Color(0.30, 0.32, 0.335), Color.WHITE, Color.WHITE, 0.30],
	"panel_teal": ["", Vector2(2.0, 0.9), Color(0.05, 0.31, 0.33), Color.WHITE, Color.WHITE, 0.30],
}
## Which walls go together: the main wall, the balconies' parapets, the ground floor's pillars.
const STYLES := [["grey_square", "white_mosaic", "grey_square"], ["oxblood", "white_mosaic", "raw"], ["cream_long", "cream_long", "brown_brick"], ["white_mosaic", "oxblood", "raw"],
	["brown_brick", "white_long", "brown_brick"], ["raw", "white_mosaic", "raw"], ["sand_upright", "white_mosaic", "sand_upright"], ["pink_square", "white_long", "grey_square"], ["white_long", "green_mosaic", "white_long"], ["cream_long", "white_mosaic", "grey_square"], ["white_long", "oxblood", "white_long"], ["grey_square", "cream_long", "raw"]]
## An old street's house of 1910, of brick with bands of washed stone (style OLD: old_front).
const OLD := 1000000
const OLD_STYLE := ["old_brick", "paint_stone", "old_brick"]
## Bays across a front: B a balcony, W a window, S a small one with the pipes.
const BAYS := {"B": 3.1, "W": 2.6, "S": 1.7}
const PATTERNS := ["BWSW", "WBSB", "WSWB", "BSB", "WWSB", "BWWS", "SBWB"]

static var _meshes := {}
static var _wall_mats := {}
static var _dyes := {}
static var _raw := {}
static var _lock := Mutex.new()   # Taipei 101's floors are built on a worker thread (WP-204)
static var _plain := {}
static var _kept : Array[Material] = []      # see plain()
static var _wet := 0.0
static var _part_mat : ShaderMaterial
static var _leaf_mat : ShaderMaterial
static var _leaf_still : ShaderMaterial   # indoors, where no wind blows
static var _sign_mats : Array[ShaderMaterial] = []
static var _paint_mat : ShaderMaterial
static var _far_mats : Array[ShaderMaterial] = []
static var _lit := 0.0
static var _sign_meshes : Array[ArrayMesh] = []
static var _quad_mesh : PlaneMesh
static var _sheet := {}

var walls := MeshKit.new()
var solids : MeshKit                 # the region's kit with collision: pillars, poles, planters
var parts := {}                      # part -> [[Transform3D, Color own (a: age)]]
var signs : Array = []               # [Transform3D, Color place, Color glow]
var marks : Array = []               # [Transform3D, Color paint, Color place]
var lights : Array = []              # [place, colour, reach, energy]: lit from dusk (StreetLights)
var tubes : Array = []               # fluorescent tubes under the arcades: Transform3D
var plates := "an"                   # the door plates' street (signs.py PLATES)
var lanterns_lit := 0.3               # and of the paper lanterns
var homes_lit := 0.10                # windows with a light behind them after dark
var glass_share := 0.15              # closed shops with glass doors instead of a shutter
var lit_share := 0.5                 # how many of the light boxes still burn
var cages := 0
var tanks := 0
var _named := {}
var used := {}                       # signs already hung
var rng := RandomNumberGenerator.new()
var ground := 0.15
var board := Vector2(1.0, 0.0)      # where on the next front a shop's board will hang (local x): no air conditioner there
var _plan_clear := false
var _plan : Array = []               # the next front's board: [sign, local x, scale] (choose_board)
var upright : Array = []             # upright signs to hang on the next front, instead of any
var gf := 3.3
var st := 3.0


var cell := CELL                # how wide a square is drawn as one, and from how far off simply
var full := FULL
var near := NEAR                # how far the small parts are drawn at all (SceneGroups: further, a group is seen across a yard)


## Wires to the houses, still to be hung ([method _drop]); how many were, how many had no wall to go to.
var _drops : Array = []
var at_once := false
var hung := 0
var loose := 0
## The same of every street since the game began ([method _hang]), for the tests: [hung, not].
static var hung_all := [0, 0]
var _cable : ShaderMaterial


## [param only_parts]: no walls are ever asked of it (a floor of Taipei 101).
func _init(solids_kit: MeshKit = null, seed_ := 1, only_parts := false) -> void:
	solids = solids_kit
	walls.collide = false
	walls.hides = true
	rng.seed = seed_
	if only_parts:
		return
	if _sheet.is_empty():
		_sheet = JSON.parse_string(FileAccess.get_file_as_string(DIR + "signs.json"))
	for k : String in WALLS:
		walls.set_material(k, wall_material(k, gf, st, ground))
	_cable = ShaderMaterial.new()
	_cable.shader = load(DIR + "cable.gdshader")
	walls.set_material("cable", _cable)
	walls.set_material("curtain", curtain_material())


#region Materials and meshes
## Takes the lock. The main thread must not just wait for it: a worker that holds it (Taipei 101's floors) may itself be waiting for the
## main thread to run the drawing server's orders, a new model's among them, and the game stood still for good (found by the picture tour).
static func _hold() -> void:
	if OS.get_thread_caller_id() != OS.get_main_thread_id():
		_lock.lock()
		return
	while !_lock.try_lock():
		RenderingServer.force_sync()
		OS.delay_usec(200)


static func wall_material(key: String, floor_y := 3.3, storey := 3.0, ground_y := 0.15) -> ShaderMaterial:
	_hold()
	var m := _wall_material(key, floor_y, storey, ground_y)
	_lock.unlock()
	return m


static func _wall_material(key: String, floor_y := 3.3, storey := 3.0, ground_y := 0.15) -> ShaderMaterial:
	var id := "%s %.2f %.2f %.2f" % [key, floor_y, storey, ground_y]
	if _wall_mats.has(id):
		return _wall_mats[id]
	var w : Array = WALLS[key]
	var m := ShaderMaterial.new()
	m.resource_name = key
	m.shader = load(DIR + "walls/wall.gdshader")
	var pat : String = w[0] if w[0] != "" else "square"
	m.set_shader_parameter("pattern", load(DIR + "walls/%s_tile.png" % pat))
	m.set_shader_parameter("relief", load(DIR + "walls/%s_relief.png" % pat))
	m.set_shader_parameter("grime", load(DIR + "walls/grime.png"))
	m.set_shader_parameter("concrete", SurfaceTextures.tex("Concrete034", "Color"))
	m.set_shader_parameter("size", w[1])
	m.set_shader_parameter("tint", w[2])
	m.set_shader_parameter("tint_b", w[3])
	m.set_shader_parameter("joint", w[4])
	m.set_shader_parameter("bare", 1.0 if w[0] == "" else 0.0)
	m.set_shader_parameter("wear", w[5])
	m.set_shader_parameter("coat", (1.53 if key in ["paint_temple", "paint_stone", "paint_fort"] else 1.0) if key.begins_with("paint") else 0.0)
	m.set_shader_parameter("pitched", 1.0 if key == "roof_tile" else 0.0)
	m.set_shader_parameter("indoors", 1.0 if key.begins_with("indoor") else 0.0)
	m.set_shader_parameter("dado", Color(0.10, 0.36, 0.37, 0.022) if key == "indoor_lab" else (Color(0.30, 0.195, 0.125, 0.009) if key.begins_with("indoor_home") else Color(0.10, 0.10, 0.105, 0.009) if key in ["indoor_office", "indoor_store"] else Color(0.27, 0.43, 0.36, 0.120) if key == "indoor_school" else Color(0.42, 0.55, 0.49, 0.115)))
	m.set_shader_parameter("panels", w[1] if key.begins_with("panel") or key.begins_with("indoor_metro") or key == "indoor_tower_dark" else Vector2.ZERO)
	m.set_shader_parameter("upstairs", 1.0 if key in ["indoor_floors", "indoor_lab", "indoor_office", "indoor_school"] or key.begins_with("indoor_home") else 0.0)
	m.set_shader_parameter("floor_y", floor_y)
	m.set_shader_parameter("storey", storey)
	m.set_shader_parameter("ground_y", ground_y)
	_wall_mats[id] = m
	return m


## The pavement: small grey tiles, stained, with patches of bare concrete; each shop laid its own, or all [param one] colour in tiles
## of [param pattern], [param metres] a repeat.
static func pavement(one := Color(0, 0, 0, 0), pattern := "square", metres := 2.4) -> ShaderMaterial:
	_hold()
	var m := _pavement(one, pattern, metres)
	_lock.unlock()
	return m


static func _pavement(one := Color(0, 0, 0, 0), pattern := "square", metres := 2.4) -> ShaderMaterial:
	var key := "pavement %s %s %.1f" % [one.to_html(), pattern, metres]
	if !_wall_mats.has(key):
		var m := ShaderMaterial.new()
		m.resource_name = "pavement"
		m.shader = load(DIR + "walls/pavement.gdshader")
		m.set_shader_parameter("pattern", load(DIR + "walls/%s_tile.png" % pattern))
		m.set_shader_parameter("relief", load(DIR + "walls/%s_relief.png" % pattern))
		m.set_shader_parameter("grime", load(DIR + "walls/grime.png"))
		m.set_shader_parameter("concrete", SurfaceTextures.tex("Concrete034", "Color"))
		m.set_shader_parameter("all_one", one)
		m.set_shader_parameter("tile", metres)
		m.set_shader_parameter("bump", clampf(2.4 / metres, 0.12, 1.0) if pattern == "square" else 0.6)
		if one.a > 0.0:
			m.set_shader_parameter("joint", Color(0.27, 0.262, 0.25))
		if pattern == "plank":
			m.set_shader_parameter("patched", 0.0)
			m.set_shader_parameter("joint", Color(0.10, 0.09, 0.08))
		_wall_mats[key] = m
	return _wall_mats[key]


## A yard's or an apron's concrete (WP-221), [param slab] metres each pour; [param worn] 0..1: how much has driven over it; [param along_x]: which way.
static func slabs(tone := Color(0.405, 0.405, 0.39), slab := Vector2(5.0, 5.0), worn := 0.7, along_x := false) -> ShaderMaterial:
	_hold()
	var key := "slabs %s %s %.2f %s" % [tone.to_html(), slab, worn, along_x]
	if !_wall_mats.has(key):
		var m := ShaderMaterial.new()
		m.resource_name = "slabs"
		m.shader = load(DIR + "walls/slabs.gdshader")
		m.set_shader_parameter("concrete", SurfaceTextures.tex("Concrete034", "Color"))
		m.set_shader_parameter("relief", SurfaceTextures.tex("Concrete034", "NormalGL"))
		m.set_shader_parameter("grime", load(DIR + "walls/grime.png"))
		m.set_shader_parameter("tone", tone)
		m.set_shader_parameter("slab", slab)
		m.set_shader_parameter("worn", worn)
		m.set_shader_parameter("lanes", 1.0 if along_x else 0.0)
		m.set_shader_parameter("wet", _wet)
		_wall_mats[key] = m
	var out : ShaderMaterial = _wall_mats[key]
	_lock.unlock()
	return out


## Tiles of a room's floor or ceiling, [param metres] square, all one colour; [param polish] 0..1; the joints [param seam] metres wide (left
## out: 4 mm, or a hung ceiling's rails where the tiles are 60 cm and not polished).
static func room_tiles(colour: Color, metres := 0.3, joint := Color(0.30, 0.29, 0.27), dirt := 0.6, polish := 0.8, seam := -1.0) -> ShaderMaterial:
	_hold()
	var m := _room_tiles(colour, metres, joint, dirt, polish, seam)
	_lock.unlock()
	return m


## A room's floorboards.
static func boards(colour: Color, metres := 2.4) -> ShaderMaterial:
	_hold()
	var key := "boards %s %.2f" % [colour.to_html(), metres]
	if !_wall_mats.has(key):
		var m := _pavement(colour, "plank", metres).duplicate() as ShaderMaterial
		m.set_shader_parameter("indoors", 1.0)
		_wall_mats[key] = m
	var out : ShaderMaterial = _wall_mats[key]
	_lock.unlock()
	return out


static func _room_tiles(colour: Color, metres := 0.3, joint := Color(0.30, 0.29, 0.27), dirt := 0.6, polish := 0.8, seam := -1.0) -> ShaderMaterial:
	if seam < 0.0:
		seam = 0.02 if polish == 0.0 and metres == 0.6 else 0.004
	var key := "room %s %.2f %s %.2f %.2f %.4f" % [colour.to_html(), metres, joint.to_html(), dirt, polish, seam]
	if !_wall_mats.has(key):
		var m := pavement(Color(colour, 1.0), "square", metres * 24.0).duplicate() as ShaderMaterial
		m.set_shader_parameter("patched", 0.0)
		m.set_shader_parameter("indoors", 1.0)
		m.set_shader_parameter("joint", joint)
		m.set_shader_parameter("dirt", dirt)
		m.set_shader_parameter("polish", polish)
		m.set_shader_parameter("plain", 0.85)
		m.set_shader_parameter("seam", seam)
		m.set_shader_parameter("bump", 0.05)
		_wall_mats[key] = m
	return _wall_mats[key]


## Lines the walls of a room from within with [param mat] of [param kit]: [param r] the clear floor between them, from [param y0] to
## [param y1]. [param gaps]: what stays open, each ["n" "s" "w" or "e", from, to (along x or z), its foot, its head].
static func line_room(kit: MeshKit, mat: String, r: Rect2, y0: float, y1: float, gaps := []) -> void:
	for side : String in ["n", "s", "w", "e"]:
		var along := side in ["n", "s"]
		var a := r.position.x if along else r.position.y
		var b := r.end.x if along else r.end.y
		var off : float = {"n": r.position.y + 0.005, "s": r.end.y - 0.005, "w": r.position.x + 0.005, "e": r.end.x - 0.005}[side]
		var own := gaps.filter(func(g: Array) -> bool: return g[0] == side)
		own.sort_custom(func(p: Array, q: Array) -> bool: return p[1] < q[1])
		var put := func(u0: float, u1: float, v0: float, v1: float) -> void:
			if u1 - u0 > 0.01 and v1 - v0 > 0.01:
				var c := Vector3((u0 + u1) * 0.5, (v0 + v1) * 0.5, off) if along else Vector3(off, (v0 + v1) * 0.5, (u0 + u1) * 0.5)
				kit.box(mat, c, Vector3(u1 - u0, v1 - v0, 0.01) if along else Vector3(0.01, v1 - v0, u1 - u0))
		var at := a
		for g : Array in own:
			put.call(at, maxf(g[1], a), y0, y1)
			put.call(g[1], g[2], y0, g[3])
			put.call(g[1], g[2], g[4], y1)
			at = g[2]
		put.call(at, b, y0, y1)


## The names that stand in letters of their own, as modelled (tools/assets/street/modules_lab.py: TextMesh cannot cut a character such as
## 醫 into triangles, and left its face out).
const LETTERING := {"信義綜合醫院": "lt_xinyi_zh", "XINYI GENERAL HOSPITAL": "lt_xinyi_en", "蓬萊生技": "lt_penglai_zh", "PENGLAI BIOTECH": "lt_penglai_en"}


## A building's name in letters of sheet metal standing by themselves, [param high] metres: their middle at [param xf], their face to +z.
static func letters(text: String, xf: Transform3D, high: float, deep := 0.22, colour := Color(0.72, 0.10, 0.08)) -> Node3D:
	var out := single(LETTERING[text], colour, 0.3)
	out.name = "Letters_" + String(LETTERING[text])
	out.transform = xf * Transform3D(Basis.from_scale(Vector3(high, high, deep)), Vector3.ZERO)
	return out


## A tower's glass: panes [param pane] metres wide and a storey high, [param glass] its colour, storeys from [param foot] up.
static func curtain_material(glass := Color(0.36, 0.44, 0.47), pane := Vector2(1.5, 3.8), foot := 0.15, frame := Color(0.60, 0.62, 0.62), band := 0.28) -> ShaderMaterial:
	var key := "curtain %s %s %.2f %s %.2f" % [glass.to_html(), pane, foot, frame.to_html(), band]
	if !_wall_mats.has(key):
		var m := ShaderMaterial.new()
		m.resource_name = "curtain"
		m.shader = load(DIR + "walls/curtain.gdshader")
		m.set_shader_parameter("glass", glass)
		m.set_shader_parameter("pane", pane)
		m.set_shader_parameter("foot", foot)
		m.set_shader_parameter("frame", frame)
		m.set_shader_parameter("band", band)
		m.set_shader_parameter("grime", load(DIR + "walls/grime.png"))
		_wall_mats[key] = m
	return _wall_mats[key]


## Ground that is not paved: "grass" (a lawn, [param worn] 0..1 to the earth) or "sand" (dark below [param shore], the water's height).
static func ground_material(what: String, worn := 0.35, shore := -100.0) -> ShaderMaterial:
	var key := "ground %s %.2f %.2f" % [what, worn, shore]
	if !_wall_mats.has(key):
		var m := ShaderMaterial.new()
		m.resource_name = what
		m.shader = load(DIR + "walls/ground.gdshader")
		m.set_shader_parameter("picture", load(DIR + "walls/%s.png" % what))
		m.set_shader_parameter("relief", load(DIR + "walls/%s_relief.png" % what))
		m.set_shader_parameter("grime", load(DIR + "walls/grime.png"))
		m.set_shader_parameter("metres", 1.8 if what == "grass" else 3.0)
		m.set_shader_parameter("greens", 1.0 if what == "grass" else 0.0)
		m.set_shader_parameter("worn", worn)
		m.set_shader_parameter("shore", shore)
		_wall_mats[key] = m
	return _wall_mats[key]


## Water: a river's brown green, or a harbour's; [param swell] 0..1.
static func water_material(deep := Color(0.055, 0.095, 0.095), shallow := Color(0.20, 0.23, 0.18), swell := 0.4) -> ShaderMaterial:
	var key := "water %s %.2f" % [deep.to_html(), swell]
	if !_wall_mats.has(key):
		var m := ShaderMaterial.new()
		m.resource_name = "water"
		m.shader = load(DIR + "walls/water.gdshader")
		m.set_shader_parameter("relief", load(DIR + "walls/water_relief.png"))
		m.set_shader_parameter("grime", load(DIR + "walls/grime.png"))
		m.set_shader_parameter("deep", deep)
		m.set_shader_parameter("shallow", shallow)
		m.set_shader_parameter("swell", swell)
		_wall_mats[key] = m
	return _wall_mats[key]


## Chain-link, for a thin box in a fence.
static func fence_material() -> ShaderMaterial:
	if !_wall_mats.has("fence"):
		var m := ShaderMaterial.new()
		m.resource_name = "fence"
		m.shader = load(DIR + "walls/fence.gdshader")
		_wall_mats["fence"] = m
	return _wall_mats["fence"]


## A plain box as a block of the city seen from far off.
static func block_material(tint: Color) -> ShaderMaterial:
	var key := "far_block %s" % tint.to_html()
	if !_wall_mats.has(key):
		var m := ShaderMaterial.new()
		m.resource_name = "far_block"
		m.shader = load(DIR + "walls/far_block.gdshader")
		m.set_shader_parameter("grime", load(DIR + "walls/grime.png"))
		m.set_shader_parameter("tint", tint)
		_wall_mats[key] = m
		follow(m)      # lights in a few of its windows after dark (WP-221)
	return _wall_mats[key]


## Taipei 101 as it stands over everything from kilometres off, its foot at [param t] ("tower_glass" of [param kit]).
static func far_tower(kit: MeshKit, t: Vector3) -> void:
	var sq := func(r: float) -> PackedVector2Array: return PackedVector2Array([Vector2(t.x - r, t.z - r), Vector2(t.x + r, t.z - r), Vector2(t.x + r, t.z + r), Vector2(t.x - r, t.z + r)])
	kit.loft("tower_glass", sq.call(31.0), 0.0, sq.call(23.0), 112.0, false, true)
	for k in 8:
		kit.loft("tower_glass", sq.call(22.5), 116.0 + k * 33.6, sq.call(27.0), 116.0 + (k + 1) * 33.6 - 1.5, true, true)
	kit.loft("tower_glass", sq.call(16.0), 385.0, sq.call(11.0), 438.0, false, true)
	kit.loft("tower_glass", sq.call(4.0), 438.0, sq.call(0.8), 508.0, false, true)


## A line of hills far off, seen across a river or a plain: [param peaks] [[x, height, breadth]...], [param rough] metres of unevenness.
static func ridge(kit: MeshKit, key: String, z: float, x0: float, x1: float, peaks: Array, rough: float, seed_: float) -> void:
	const N := 90
	var toward := -signf(z)
	var at := func(i: int) -> Vector3:
		var x := lerpf(x0, x1, float(i) / N)
		var h := 0.0
		for pk : Array in peaks:
			h = maxf(h, pk[1] * exp(-pow((x - pk[0]) / pk[2], 2.0)))
		h += rough * (sin(x * 0.011 + seed_) + 0.6 * sin(x * 0.027 + seed_ * 2.3) + 0.35 * sin(x * 0.071 + seed_ * 4.1))
		return Vector3(x, maxf(h * sin(PI * clampf(float(i) / N, 0.02, 0.98)) ** 0.3, 1.0), z)
	for i in N:
		var p : Vector3 = at.call(i)
		var q : Vector3 = at.call(i + 1)
		kit.quad(key, Vector3(p.x, -3.0, z + toward * 60.0), Vector3(q.x, -3.0, z + toward * 60.0), q, p, Vector3((p.y - q.y) / (q.x - p.x), 0.7, toward).normalized())


static func part_material() -> ShaderMaterial:
	if _part_mat == null:
		_part_mat = ShaderMaterial.new()
		_part_mat.shader = load(DIR + "part.gdshader")
		_part_mat.set_shader_parameter("labels", load(DIR + "labels.png"))
		_part_mat.set_shader_parameter("grime", load(DIR + "walls/grime.png"))
		_part_mat.set_shader_parameter("grain", load(DIR + "grain.png"))
		_part_mat.set_shader_parameter("mirror_street", load(DIR + "mirror_street.webp"))
		_part_mat.set_shader_parameter("mirror_room", load(DIR + "mirror_room.webp"))
	return _part_mat


## Rain on the streets, 0 dry .. 1 wet through (Weather): every street material darkens and shines, water stands on the pavements.
static func set_wet(w: float) -> void:
	_wet = w
	_hold()   # a floor of Taipei 101 may be adding its materials: copying the list while it grows ended the game (KI-097)
	var all := _wall_mats.values() + [_part_mat, _leaf_mat, _paint_mat] + _far_mats
	_lock.unlock()
	for m : ShaderMaterial in all:
		if m:
			m.set_shader_parameter("wet", w)


## The city's lamps, 0 by day, 1 at night (StreetLights): lit rooms and what else burns.
static func set_lit(f: float) -> void:
	_lit = f
	for m : ShaderMaterial in [part_material()] + _far_mats:
		m.set_shader_parameter("lit", f)


## A material of the far city (CityFabric), with a "wet" and a "lit" of its own: rain and night reach it too. Kept for good: make it once.
static func follow(m: ShaderMaterial) -> ShaderMaterial:
	_far_mats.append(m)
	m.set_shader_parameter("wet", _wet)
	m.set_shader_parameter("lit", _lit)
	return m


static func leaf_material(indoors := false) -> ShaderMaterial:
	if _leaf_mat == null:
		_leaf_mat = ShaderMaterial.new()
		_leaf_mat.shader = load(DIR + "leaf.gdshader")
		_leaf_mat.set_shader_parameter("sheet", load(DIR + "leaves.png"))
		_leaf_mat.set_shader_parameter("grime", load(DIR + "walls/grime.png"))
		_leaf_mat.set_shader_parameter("grain", load(DIR + "grain.png"))
		_leaf_still = _leaf_mat.duplicate()
		_leaf_still.set_shader_parameter("wind", 0.0)
	return _leaf_still if indoors else _leaf_mat


static func part_mesh(name: String) -> Mesh:
	_hold()
	var m := _part_mesh(name)
	_lock.unlock()
	return m


## A plain material, made once for all and never let go (WP-240). Godot 4.2 keeps the standard materials that wait for their shader in one list; one that is
## thrown away while it still waits takes itself out without the list's lock. On the thread that builds Taipei 101's floors that could meet the main
## thread's turn with the list: an endless loop, the game stood still. So nothing built there makes a standard material only to drop it.
static func plain(key: String, colour: Color, rough: float, metal := 0.0) -> StandardMaterial3D:
	_hold()
	if !_plain.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = colour
		m.roughness = rough
		m.metallic = metal
		_plain[key] = m
	var out : StandardMaterial3D = _plain[key]
	_lock.unlock()
	return out


## The materials a model file brings, when others take their place: kept, for the same reason.
static func keep(mesh: Mesh) -> void:
	_hold()
	for i in mesh.get_surface_count():
		var m := mesh.surface_get_material(i)
		if m is BaseMaterial3D and !_kept.has(m):
			_kept.append(m)
	_lock.unlock()


static func _part_mesh(name: String) -> Mesh:
	if !_meshes.has(name):
		if !ResourceLoader.exists(DIR + name + ".gltf"):
			push_error("StreetKit: there is no part \"%s\"" % name)
			_meshes[name] = ArrayMesh.new()
			return _meshes[name]
		var n := (load(DIR + name + ".gltf") as PackedScene).instantiate()
		for mi : MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			keep(mi.mesh)
			mi.mesh.surface_set_material(0, leaf_material() if name.trim_suffix("_far") in LEAFY else part_material())
			_meshes[name] = mi.mesh
		n.free()
	return _meshes[name]


## A box of 1 x 1 x 1 whose front and back carry a sign of [param sheet] (0: any shop's, 1: those the story names).
static func sign_mesh(sheet := 0) -> ArrayMesh:
	if _sign_meshes.is_empty():
		for f : String in ["signs.png", "signs_story.png"]:
			var m := ShaderMaterial.new()
			m.shader = load(DIR + "sign.gdshader")
			m.set_shader_parameter("sheet", load(DIR + f))
			_sign_mats.append(m)
			var box := _sign_box()
			box.surface_set_material(0, m)
			_sign_meshes.append(box)
	return _sign_meshes[sheet]


static func _sign_box() -> ArrayMesh:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var face := func(a: Vector3, right: Vector3, up: Vector3, nn: Vector3, shows: bool) -> void:
		for c : Vector2 in [Vector2(0, 0), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)]:
			v.append(a + right * c.x + up * c.y)
			n.append(nn)
			uv.append(Vector2(c.x, 1.0 - c.y))
			uv2.append(Vector2(1.0 if shows else 0.0, 0.0))
	face.call(Vector3(-0.5, -0.5, 0.5), Vector3.RIGHT, Vector3.UP, Vector3.BACK, true)
	face.call(Vector3(0.5, -0.5, -0.5), Vector3.LEFT, Vector3.UP, Vector3.FORWARD, true)
	face.call(Vector3(0.5, -0.5, 0.5), Vector3.FORWARD, Vector3.UP, Vector3.RIGHT, false)
	face.call(Vector3(-0.5, -0.5, -0.5), Vector3.BACK, Vector3.UP, Vector3.LEFT, false)
	face.call(Vector3(-0.5, 0.5, 0.5), Vector3.RIGHT, Vector3.FORWARD, Vector3.UP, false)
	face.call(Vector3(-0.5, -0.5, -0.5), Vector3.RIGHT, Vector3.BACK, Vector3.DOWN, false)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


static func paint_mesh() -> PlaneMesh:
	if _quad_mesh == null:
		_quad_mesh = PlaneMesh.new()
		_quad_mesh.size = Vector2.ONE
		_paint_mat = ShaderMaterial.new()
		_paint_mat.shader = load(DIR + "paint.gdshader")
		_paint_mat.set_shader_parameter("sheet", load(DIR + "paint.png"))
		_paint_mat.set_shader_parameter("grime", load(DIR + "walls/grime.png"))
		_quad_mesh.material = _paint_mat
	return _quad_mesh
#endregion


#region Laying out
## Gives a district's own mesh kits this street's walls under the names they have used since WP-132: concrete, tiles, plaster, sheets, paving.
static func clothe(kits: Array, floor_y: float, storey: float, ground_y: float, more := {}) -> void:
	var names := {"concrete": "raw", "xs_tile_cream": "cream_long", "xs_tile_red": "oxblood", "xs_mosaic": "white_mosaic", "xs_plaster": "paint_cream", "temple_red": "paint_temple",
		"corrugated_red": "tin_red", "corrugated_blue": "tin_blue", "corrugated_grey": "tin_grey"}
	names.merge(more, true)
	for kit : MeshKit in kits:
		kit.hides = true
		for n : String in names:
			kit.set_material(n, wall_material(names[n], floor_y, storey, ground_y))
		kit.set_material("paving", pavement())


## Puts the walls' streaks and slabs where this street's storeys are (set gf, st and ground first).
func use_storeys() -> void:
	for k : String in WALLS:
		walls.set_material(k, wall_material(k, gf, st, ground))


## The plain block behind a front: [param r] (x, z) from [param y0] to [param y1], its flat roof and parapets when it is the top.
func block_behind(r: Rect2, y0: float, y1: float) -> void:
	walls.box("raw", Vector3(r.get_center().x, (y0 + y1) * 0.5, r.get_center().y), Vector3(r.size.x, y1 - y0, r.size.y))
	if y0 >= gf - 0.01:
		for x : float in [r.position.x + 0.09, r.end.x - 0.09]:
			walls.box("raw", Vector3(x, y1 + 0.45, r.get_center().y), Vector3(0.18, 0.9, r.size.y))
		for z : float in [r.position.y + 0.09, r.end.y - 0.09]:
			walls.box("raw", Vector3(r.get_center().x, y1 + 0.45, z), Vector3(r.size.x - 0.36, 0.9, 0.18))


## One part by itself, to be moved about (a shutter that goes up).
static func single(name: String, own := Color.WHITE, old := 0.4) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = part_mesh(name)
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	var c := own.srgb_to_linear()
	mm.set_instance_custom_data(0, Color(c.r, c.g, c.b, old))
	var out := MultiMeshInstance3D.new()
	out.multimesh = mm
	return out


func part(name: String, xf: Transform3D, own := Color.WHITE, old := 0.45) -> void:
	if OTHERS.has(name):
		var a : Array = OTHERS[name]
		name = a[posmod(int(xf.origin.x * 3.7) + int(xf.origin.y * 2.1) + int(xf.origin.z * 5.3), a.size())]
	if WITH.has(name):
		part(WITH[name], xf, own, old)
	if !parts.has(name):
		parts[name] = []
	var c := own.srgb_to_linear()   # a copy's data reaches the shader as it is
	parts[name].append([xf, Color(c.r, c.g, c.b, old)])


func pick(list: Array) -> Variant:
	return list[rng.randi() % list.size()]


## Hangs the sign [param id] with its middle at [param xf], its face to +z. Returns its size (m).
func sign_at(id: String, xf: Transform3D, thick := 0.16, scale := 1.0) -> Vector2:
	for s : Dictionary in _sheet.signs:
		if s.id == id:
			var size := Vector2(s.w, s.h) * scale
			var r : Array = s.rect
			var on : bool = s.lit and rng.randf() < lit_share
			signs.append([xf * Transform3D(Basis.from_scale(Vector3(size.x, size.y, thick)), Vector3.ZERO), Color(r[0], r[1], r[2], r[3]), Color(0.55 if on else 0.0, 0, 0), int(s.sheet)])
			used[id] = int(used.get(id, 0)) + 1
			if on and s.kind in ["v", "h", "box", "menu", "n"]:
				_light(xf * Vector3(0, -size.y * 0.3, 0.7), Color(s.light[0], s.light[1], s.light[2]), 9.0, 1.5)
			return size
	push_error("StreetKit: no sign " + id)
	return Vector2.ZERO


## A paper lantern on its string; some still burn at night.
func lantern(xf: Transform3D, chance := -1.0) -> void:
	var on := rng.randf() < (lanterns_lit if chance < 0.0 else chance)
	part("lantern", xf, Color.WHITE, 2.2 if on else 0.2)
	if on:
		_light(xf.origin + Vector3(0, -0.3, 0), Color(1.0, 0.32, 0.16), 6.5, 1.1, 6.0)


## A lamp for the night at [param at], if none is near yet.
func _light(at: Vector3, colour: Color, reach: float, energy: float, apart := 9.0) -> bool:
	for l : Array in lights:
		if (l[0] as Vector3).distance_to(at) < apart:
			return false
	lights.append([at, colour, reach, energy])
	return true


static func has_sign(id: String) -> bool:
	return _sheet.signs.any(func(s: Dictionary) -> bool: return s.id == id)


## A shop's or a building's name on its front: [param at] the middle of the board, [param n] the way it looks, up to [param width] metres wide.
func hang(id: String, at: Vector3, n: Vector3, width: float, proud := 0.10) -> void:
	var size := sign_size(id)
	var k := clampf(width / size.x, 0.6, 1.8)
	sign_at(id, Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)), at + n * proud), 0.18, k)


static func sign_size(id: String) -> Vector2:
	for s : Dictionary in _sheet.signs:
		if s.id == id:
			return Vector2(s.w, s.h)
	return Vector2.ZERO


## A door's number plate of this district.
func plate() -> String:
	return "n_%s_%s" % [plates, pick(["3", "7", "9", "12", "15", "18"])]


## A sign of [param kind] not used yet (or used least).
func next_sign(kind: String) -> String:
	var best := ""
	var least := 1e9
	for s : Dictionary in _sheet.signs:
		if s.kind == kind:
			var n := float(used.get(s.id, 0)) + rng.randf() * 0.9
			if n < least:
				least = n
				best = s.id
	return best


## Where a road was dug up and mended: a shade darker than the rest, and whole (WP-238: black and worn through it looked like soot in squares).
const MENDED := Color(0.215, 0.215, 0.215)
const MENDED_OLD := Color(0.31, 0.305, 0.29)


## Paint on the road: [param what] a mark of the sheet or "" for a stripe w x h, at [param at], its foot towards [param yaw].
func mark(what: String, at: Vector3, yaw := 0.0, colour := Color(0.86, 0.85, 0.80), size := Vector2.ZERO, keeps := 0.6) -> void:
	var place := Color(0, 0, 0, 0)
	if what != "":
		var m : Dictionary = _sheet.paint[what]
		place = Color(m.rect[0], m.rect[1], m.rect[2], m.rect[3])
		if size == Vector2.ZERO:
			size = Vector2(m.w, m.h)
	colour = colour.srgb_to_linear()
	marks.append([Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(size.x, 1.0, size.y)), at), Color(colour.r, colour.g, colour.b, keeps), place])


## The wall [param key] with its streaks at the storeys set now: streets of different storeys can share a kit.
func _m(key: String) -> String:
	if !WALLS.has(key):
		return key
	var k := "%s|%.2f|%.2f|%.2f" % [key, gf, st, ground]
	if !_named.has(k):
		_named[k] = true
		walls.set_material(k, wall_material(key, gf, st, ground))
	return k


func _q(at: Transform3D, key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	walls.quad(_m(key), at * a, at * b, at * c, at * d, at.basis * n)


## An upright rectangle facing out, x0..x1 by y0..y1 at depth z.
func _face(at: Transform3D, key: String, x0: float, x1: float, y0: float, y1: float, z: float) -> void:
	if x1 - x0 > 0.005 and y1 - y0 > 0.005:
		_q(at, key, Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), Vector3.BACK)


func _box(at: Transform3D, key: String, lo: Vector3, hi: Vector3) -> void:
	walls.box(_m(key), at * ((lo + hi) * 0.5), hi - lo, at.basis)


## A wall with an opening ox0..ox1 by oy0..oy1 in it, the opening's sides [param deep] deep.
func _pierced(at: Transform3D, key: String, x0: float, x1: float, y0: float, y1: float, z: float, ox0: float, ox1: float, oy0: float, oy1: float, deep := 0.16) -> void:
	_face(at, key, x0, ox0, y0, y1, z)
	_face(at, key, ox1, x1, y0, y1, z)
	_face(at, key, ox0, ox1, y0, oy0, z)
	_face(at, key, ox0, ox1, oy1, y1, z)
	_q(at, key, Vector3(ox0, oy0, z), Vector3(ox0, oy1, z), Vector3(ox0, oy1, z - deep), Vector3(ox0, oy0, z - deep), Vector3.RIGHT)
	_q(at, key, Vector3(ox1, oy0, z), Vector3(ox1, oy1, z), Vector3(ox1, oy1, z - deep), Vector3(ox1, oy0, z - deep), Vector3.LEFT)
	_q(at, key, Vector3(ox0, oy1, z), Vector3(ox1, oy1, z), Vector3(ox1, oy1, z - deep), Vector3(ox0, oy1, z - deep), Vector3.DOWN)
	_q(at, "raw", Vector3(ox0, oy0, z), Vector3(ox1, oy0, z), Vector3(ox1, oy0, z - deep), Vector3(ox0, oy0, z - deep), Vector3.UP)
	_face(at, "raw", ox0, ox1, oy0, oy1, z - deep)


static func at_wall(at: Transform3D, x: float, y: float, z: float, yaw := 0.0) -> Transform3D:
	return at * Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z))


## Where a front stands: [param face] on the z axis, looking to +z (out 1) or -z (out -1); its local x runs to the right as one
## looks at it, z out into the street.
static func along_x(x0: float, x1: float, face: float, out: float) -> Transform3D:
	return Transform3D(Basis.IDENTITY, Vector3(x0, 0, face)) if out > 0.0 else Transform3D(Basis(Vector3.UP, PI), Vector3(x1, 0, face))


## The same on the x axis: looking to +x (out 1) or -x.
static func along_z(z0: float, z1: float, face: float, out: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(face, 0, z1)) if out > 0.0 else Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(face, 0, z0))


static func _style(style: int) -> Array:
	return OLD_STYLE if style >= OLD else STYLES[style % STYLES.size()]


## The upper storeys of a walk-up [param w] wide: [param n] storeys in all, over the street by [param over] metres (an arcade when it stands on
## pillars), on a ground floor [member gf] high. [param blank]: x ranges to leave plain (Vector2, local). Returns the roof's height.
func front(at: Transform3D, w: float, n: int, style: int, over := 0.0, arcade := false, opt := {}) -> float:
	if style >= OLD:
		return old_front(at, w, n, over, arcade, opt)
	var s := _style(style)
	var main : String = s[0]
	var para : String = s[1]
	var iron : Color = pick(IRON)
	var iron2 : Color = pick(IRON)
	var old := rng.randf_range(0.25, 0.8)
	var top := gf + st * (n - 1)
	var z := over
	var deep : float = opt.get("deep", 1.05)   # how far its sides and roof go back behind the wall
	# The bays
	var pat : String = pick(PATTERNS)
	var sum := 0.0
	var bays := []
	for ch in pat:
		sum += BAYS[ch]
		bays.append(ch)
	while sum + 1.6 < w * 0.98:
		var add : String = "W" if w - sum > 2.4 else "S"
		bays.append(add)
		sum += BAYS[add]
	while sum > w * 1.14 and bays.size() > 1:
		sum -= BAYS[bays.pop_back()]
	var fit := w / sum
	for f in range(1, n):
		var y0 := gf + st * (f - 1)
		var y1 := y0 + st
		var x := 0.0
		for b : String in bays:
			var bw : float = BAYS[b] * fit
			var mid := x + bw * 0.5
			match b:
				"W": _window_bay(at, x, x + bw, y0, y1, z, main, iron if rng.randf() < 0.7 else iron2, old, f == n - 1)
				"S": _small_bay(at, x, x + bw, y0, y1, z, main, old)
				"B": _balcony_bay(at, x, x + bw, y0, y1, z, main, para, iron if rng.randf() < 0.7 else iron2, old, mid)
			x += bw
		_box(at, "raw", Vector3(0, y0 - 0.10, z - 0.02), Vector3(w, y0 + 0.02, z + 0.035))   # the slab's edge
	# The sides that stand proud, the soffit
	for side : Array in [[0.0, Vector3.LEFT], [w, Vector3.RIGHT]]:
		_q(at, "raw", Vector3(side[0], gf, z), Vector3(side[0], top + 0.9, z), Vector3(side[0], top + 0.9, -deep), Vector3(side[0], gf, -deep), side[1])
	if over > 0.0:
		_q(at, "plaster", Vector3(0, gf - 0.10, 0), Vector3(w, gf - 0.10, 0), Vector3(w, gf - 0.10, z - 0.02), Vector3(0, gf - 0.10, z - 0.02), Vector3.DOWN)
	# The roof's parapet, what is on it
	_face(at, para, 0, w, top + 0.02, top + 0.9, z)
	_q(at, "raw", Vector3(0, top + 0.9, z), Vector3(w, top + 0.9, z), Vector3(w, top + 0.9, z - 0.18), Vector3(0, top + 0.9, z - 0.18), Vector3.UP)
	_q(at, "raw", Vector3(0, top, z - 0.18), Vector3(w, top, z - 0.18), Vector3(w, top + 0.9, z - 0.18), Vector3(0, top + 0.9, z - 0.18), Vector3.FORWARD)
	_q(at, "raw", Vector3(0, top, z - 0.18), Vector3(w, top, z - 0.18), Vector3(w, top, -deep), Vector3(0, top, -deep), Vector3.UP)
	_box(at, "raw", Vector3(0, top - 0.08, z - 0.02), Vector3(w, top + 0.04, z + 0.05))
	if !opt.get("bare_roof", false):
		roof(at, w, top, z, old)
	# Party walls: a strip of bare concrete with the rain pipe down it
	_box(at, "raw", Vector3(-0.06, gf, z - 0.02), Vector3(0.12, top + 0.9, z + 0.045))
	var pvc : Color = pick(PVC)
	var foot := gf - 0.1 if over > 0.0 else ground
	var y := top
	while y - 3.0 > foot - 1.6:
		y -= 3.0
		part("pipe" if rng.randf() < 0.6 else "pipe_branch", at_wall(at, 0.26, maxf(y, foot), z), pvc, old)
	if arcade:
		_arcade(at, w, over, s[2], opt.get("gaps", []))
	return top


## The front of an old street's house (WP-208, Tamsui): brick, tall timber windows under flat arches, bands and pilasters of washed stone, a parapet of
## green balusters with a pediment that carries the family's name; brick arches before the arcade.
func old_front(at: Transform3D, w: float, n: int, over := 0.0, arcade := false, opt := {}) -> float:
	var z := over
	var top := gf + st * (n - 1)
	var deep : float = opt.get("deep", 1.05)
	var old := rng.randf_range(0.25, 0.6)
	var k := maxi(2, int((w - 0.7) / 1.72))
	var step := (w - 0.7) / k
	for f in range(1, n):
		var y0 := gf + st * (f - 1)
		for i in k:
			var x := 0.35 + step * i
			var c := x + step * 0.5
			_pierced(at, "old_brick", x, x + step, y0, y0 + st, z, c - 0.5, c + 0.5, y0 + 0.52, y0 + 2.42, 0.16)
			_pane("win_old", at_wall(at, c, y0 + 0.52, z), old)
			var r := rng.randf()
			if r < 0.12:
				part("ac_split", at_wall(at, c + 0.1, y0 - 0.02, z + 0.02), Color.WHITE, 0.6)
			elif r < 0.24:
				part("pots_sill", at_wall(at, c, y0 + 0.53, z + 0.05) * Transform3D(Basis.from_scale(Vector3(0.7, 0.8, 0.7)), Vector3.ZERO), Color.WHITE, 0.4)
		_box(at, "paint_stone", Vector3(0.0, y0 - 0.12, z - 0.03), Vector3(w, y0 + 0.08, z + 0.11))
	for x : float in [0.0, w - 0.35]:   # pilasters, their capitals
		_face(at, "old_brick", x, x + 0.35, gf, top, z)
		_box(at, "paint_stone", Vector3(x + 0.05, gf + 0.08, z - 0.03), Vector3(x + 0.28, top - 0.32, z + 0.055))
		_box(at, "paint_stone", Vector3(x + 0.02, top - 0.32, z - 0.03), Vector3(x + 0.28, top - 0.10, z + 0.10))
	_box(at, "paint_stone", Vector3(0.0, top - 0.10, z - 0.20), Vector3(w, top + 0.08, z + 0.20))   # the cornice
	for side : Array in [[0.0, Vector3.LEFT], [w, Vector3.RIGHT]]:
		_q(at, "old_brick", Vector3(side[0], gf, z), Vector3(side[0], top, z), Vector3(side[0], top, -deep), Vector3(side[0], gf, -deep), side[1])
	if over > 0.0:
		_q(at, "plaster", Vector3(0, gf - 0.10, 0), Vector3(w, gf - 0.10, 0), Vector3(w, gf - 0.10, z - 0.03), Vector3(0, gf - 0.10, z - 0.03), Vector3.DOWN)
	_q(at, "raw", Vector3(0, top, z - 0.18), Vector3(w, top, z - 0.18), Vector3(w, top, -deep), Vector3(0, top, -deep), Vector3.UP)
	# The parapet: balusters either side of the pediment
	var pw := minf(4.2, w - 0.5)
	part("gable_old", at_wall(at, w * 0.5, top + 0.08, z - 0.06) * Transform3D(Basis.from_scale(Vector3(pw / 4.2, 1.0, 1.0)), Vector3.ZERO), Color.WHITE, old)
	var left := (w - pw) * 0.5 - 0.08
	if left > 0.4:
		var m := maxi(1, roundi(left))
		for i in m:
			for x : float in [left * (i + 0.5) / m, w - left * (i + 0.5) / m]:
				part("baluster_old", at_wall(at, x, top + 0.08, z - 0.06) * Transform3D(Basis.from_scale(Vector3(left / m, 1.0, 1.0)), Vector3.ZERO), Color.WHITE, old)
	if !opt.get("bare_roof", false):
		part("tank", at_wall(at, rng.randf_range(1.2, w - 1.2), top, z - 5.6), Color.WHITE, old)
		tanks += 1
	part("pipe", at_wall(at, w - 0.16, gf, z + 0.05) * Transform3D(Basis.from_scale(Vector3(0.8, (top - gf - 0.1) / 3.0, 0.8)), Vector3.ZERO), Color(0.36, 0.20, 0.13), old)
	if arcade:
		var gaps : Array = opt.get("gaps", [])
		var mids := [w * 0.5] if w > 6.2 and gaps.is_empty() else []
		var xs := [0.0] + mids.map(func(x: float) -> float: return x - 0.25) + [w - 0.5]
		for x : float in xs:
			_box(at, "old_brick", Vector3(x, ground, over - 0.5), Vector3(x + 0.5, gf - 0.12, over - 0.01))
			_box(at, "paint_stone", Vector3(maxf(x - 0.04, 0.035), ground, over - 0.54), Vector3(minf(x + 0.54, w - 0.035), ground + 0.42, over + 0.036))
			_box(at, "paint_stone", Vector3(maxf(x - 0.05, 0.012), gf - 1.30, over - 0.55), Vector3(minf(x + 0.55, w - 0.012), gf - 1.14, over + 0.045))
			if solids:
				solids.solid_box("concrete", at * Vector3(x + 0.25, (ground + gf) * 0.5, over - 0.25), Vector3(0.5, gf - ground, 0.5), at.basis)
		for i in xs.size() - 1:
			arch(at, xs[i] + 0.5, xs[i + 1], gf - 1.14, gf - 0.12, over - 0.40, over - 0.05, "old_brick")
	return top


## A wall over a round arch from [param x0] to [param x1]: it springs at [param y0], the wall ends at [param y1]; from depth [param back] to
## [param face]; a ring of stone round it.
func arch(at: Transform3D, x0: float, x1: float, y0: float, y1: float, back: float, face: float, key: String, ring := "paint_stone") -> void:
	var c := (x0 + x1) * 0.5
	var a := (x1 - x0) * 0.5
	var rise := minf(a, y1 - y0 - 0.22)
	const N := 14
	var pt := func(i: int, more: float) -> Vector2:
		var t := PI * i / N
		return Vector2(c - (a + more) * cos(t), y0 + (rise + more) * sin(t))
	for i in N:
		var p : Vector2 = pt.call(i, 0.0)
		var q : Vector2 = pt.call(i + 1, 0.0)
		_q(at, key, Vector3(p.x, p.y, face), Vector3(q.x, q.y, face), Vector3(q.x, y1, face), Vector3(p.x, y1, face), Vector3.BACK)
		_q(at, key, Vector3(p.x, p.y, back), Vector3(q.x, q.y, back), Vector3(q.x, y1, back), Vector3(p.x, y1, back), Vector3.FORWARD)
		var m := (p + q) * 0.5 - Vector2(c, y0)
		_q(at, ring, Vector3(p.x, p.y, back), Vector3(q.x, q.y, back), Vector3(q.x, q.y, face + 0.03), Vector3(p.x, p.y, face + 0.03), -Vector3(m.x / a, m.y / rise, 0.0).normalized())
		if ring != "":
			var u : Vector2 = pt.call(i, minf(0.17, y1 - y0 - rise - 0.02))
			var v : Vector2 = pt.call(i + 1, minf(0.17, y1 - y0 - rise - 0.02))
			u.x = clampf(u.x, x0, x1)
			v.x = clampf(v.x, x0, x1)
			_q(at, ring, Vector3(p.x, p.y, face + 0.03), Vector3(q.x, q.y, face + 0.03), Vector3(v.x, v.y, face + 0.03), Vector3(u.x, u.y, face + 0.03), Vector3.BACK)


## A tiled roof of two pitches over [param r] (x, z), its ridge along x ([param along_x_]) or z: eaves at [param y] and [param eave] out, the ridge
## [param rise] higher; the gable ends of the wall [param key].
func pitched_roof(r: Rect2, y: float, rise: float, eave := 0.7, along_x_ := true, key := "old_brick") -> void:
	var c := r.get_center()
	var half := (r.size.y if along_x_ else r.size.x) * 0.5
	var long := (r.size.x if along_x_ else r.size.y) * 0.5
	var put := func(l: float, a: float, h: float) -> Vector3:   # along the ridge, across it, height
		return Vector3(c.x + l, h, c.y + a) if along_x_ else Vector3(c.x + a, h, c.y + l)
	var drop := rise * eave / half
	for s : float in [-1.0, 1.0]:
		var e := s * (half + eave)
		var nrm : Vector3 = put.call(0.0, s * rise, half) - put.call(0.0, 0.0, 0.0)
		nrm = nrm.normalized()
		var l := long + 0.45
		walls.quad(_m("roof_tile"), put.call(-l, e, y - drop + 0.16), put.call(l, e, y - drop + 0.16), put.call(l, 0.0, y + rise + 0.16), put.call(-l, 0.0, y + rise + 0.16), nrm)
		walls.quad(_m("paint_stone"), put.call(-l, e, y - drop), put.call(l, e, y - drop), put.call(l, 0.0, y + rise), put.call(-l, 0.0, y + rise), -nrm)
		walls.quad(_m("paint_stone"), put.call(-l, e, y - drop), put.call(l, e, y - drop), put.call(l, e, y - drop + 0.17), put.call(-l, e, y - drop + 0.17), put.call(0.0, s, 0.0) - put.call(0.0, 0.0, 0.0))
		for g : float in [-1.0, 1.0]:   # the barge boards, the gable
			var out : Vector3 = put.call(g, 0.0, 0.0) - put.call(0.0, 0.0, 0.0)
			walls.quad(_m("paint_stone"), put.call(g * l, e, y - drop - 0.05), put.call(g * l, 0.0, y + rise - 0.05), put.call(g * l, 0.0, y + rise + 0.18), put.call(g * l, e, y - drop + 0.18), out)
			walls.quad(_m(key), put.call(g * long, s * half, y), put.call(g * long, s * half * 0.5, y + rise * 0.5), put.call(g * long, 0.0, y + rise), put.call(g * long, 0.0, y), out)
	if !_named.has("ridge"):
		_named["ridge"] = true
		walls.set_material("ridge", plain("ridge", Color(0.40, 0.17, 0.11), 0.8))
	walls.tube("ridge", put.call(-long - 0.5, 0.0, y + rise + 0.22), put.call(long + 0.5, 0.0, y + rise + 0.22), 0.17, 8)
	if solids:
		var ang := atan2(rise, half)
		for s : float in [-1.0, 1.0]:
			var mid : Vector3 = put.call(0.0, s * (half + eave) * 0.5, y + (rise - drop) * 0.5)
			var size := Vector3(long * 2.0 + 0.9, 0.25, Vector2(half + eave, rise + drop).length())
			solids.solid_box("neighbour_tile_red", mid, size if along_x_ else size, Basis(Vector3.RIGHT, s * ang) if along_x_ else Basis(Vector3.BACK, -s * ang) * Basis(Vector3.UP, PI * 0.5))


## Panes of a home: behind some a lamp or a television burns.
const PANE_UP := Transform3D(Basis.IDENTITY, Vector3(0, 0.004, 0))   # a window's sill just over the wall's ledge under it


func _pane(name: String, xf: Transform3D, old: float) -> void:
	var on := rng.randf() < homes_lit
	part(name, xf * PANE_UP, pick([Color(1.0, 0.66, 0.34), Color(1.0, 0.74, 0.46), Color(0.78, 0.90, 1.0)]) if on else Color.WHITE, old + (4.0 if on else 0.0))


func _window_bay(at: Transform3D, x0: float, x1: float, y0: float, y1: float, z: float, main: String, iron: Color, old: float, top_floor: bool) -> void:
	var c := (x0 + x1) * 0.5
	var ys := y0 + 0.95
	_pierced(at, main, x0, x1, y0, y1, z, c - 0.8, c + 0.8, ys, ys + 1.3)
	_pane(pick(["win_a", "win_b", "win_c", "win_d", "win_a"]), at_wall(at, c, ys, z), old)
	var r := rng.randf()
	if r < 0.74:
		var kind : String = ["cage_bars", "cage_arch", "cage_diamond", "cage_deep", "cage_flat"][_chance([0.30, 0.24, 0.18, 0.16, 0.12])]
		part(kind, at_wall(at, c, ys, z), iron, old)
		cages += 1
		if kind != "cage_deep" and kind != "cage_flat" and rng.randf() < 0.42:
			part("pots_sill", at_wall(at, c, ys - 0.04, z + 0.22), Color.WHITE, old)
	elif r < 0.93 or top_floor:
		part("awn_green" if rng.randf() < 0.75 else "awn_canvas", at_wall(at, c, ys + 1.42, z), pick(CLOTH), old)
		if rng.randf() < 0.4:
			part("laundry", at_wall(at, c, ys + 1.12, z), pick(CLOTH), 0.1)
	if rng.randf() < 0.52 and !_boarded(c, y0):
		part("ac_split" if rng.randf() < 0.8 else "ac_window", at_wall(at, c + rng.randf_range(-0.35, 0.2), y0 + 0.28, z), Color.WHITE, old)


func _small_bay(at: Transform3D, x0: float, x1: float, y0: float, y1: float, z: float, main: String, old: float) -> void:
	var c := (x0 + x1) * 0.5
	var ys := y0 + 1.55
	_pierced(at, main, x0, x1, y0, y1, z, c - 0.35, c + 0.35, ys, ys + 0.6)
	_pane("win_small", at_wall(at, c, ys, z), old)
	part("pipes_thin", at_wall(at, x1 - 0.22, y0, z), Color.WHITE, old)
	if rng.randf() < 0.5:
		part("pipe", at_wall(at, x0 + 0.2, y0, z), pick(PVC), old)
	if rng.randf() < 0.45:
		part(pick(["ac_window", "ac_split", "ac_split"]), at_wall(at, c, y0 + 0.65, z), Color.WHITE, old)


func _balcony_bay(at: Transform3D, x0: float, x1: float, y0: float, y1: float, z: float, main: String, para: String, iron: Color, old: float, mid: float) -> void:
	var a := x0 + 0.14
	var b := x1 - 0.14
	var w := b - a
	var py := y0 + 0.95
	var lint := y1 - 0.30
	var r := rng.randf()
	var low := r > 0.84             # an open one, on a low parapet with a rail
	if low:
		py = y0 + 0.70
	_face(at, main, x0, a, y0, y1, z)
	_face(at, main, b, x1, y0, y1, z)
	_face(at, main, a, b, lint, y1, z)
	_box(at, para, Vector3(a - 0.05, y0 + 0.02, z - 0.12), Vector3(b + 0.05, py, z + 0.07))
	# Inside: sides, back, ceiling, floor
	var d := 1.0
	_q(at, "plaster", Vector3(a, y0, z), Vector3(a, lint, z), Vector3(a, lint, z - d), Vector3(a, y0, z - d), Vector3.RIGHT)
	_q(at, "plaster", Vector3(b, y0, z), Vector3(b, lint, z), Vector3(b, lint, z - d), Vector3(b, y0, z - d), Vector3.LEFT)
	_face(at, "plaster", a, b, y0, lint, z - d)
	_q(at, "plaster", Vector3(a, lint, z), Vector3(b, lint, z), Vector3(b, lint, z - d), Vector3(a, lint, z - d), Vector3.DOWN)
	_q(at, "raw", Vector3(a, y0 + 0.03, z), Vector3(b, y0 + 0.03, z), Vector3(b, y0 + 0.03, z - d), Vector3(a, y0 + 0.03, z - d), Vector3.UP)
	var fit := Basis.from_scale(Vector3(w / 2.6, (lint - py) / 1.75, 1.0))
	if r < 0.36:                    # closed in with windows
		var fw := Basis.from_scale(Vector3(w / 2.6, (lint - py) / 1.56, 1.0))
		_pane("win_strip" if rng.randf() < 0.6 else "win_strip_b", at_wall(at, mid, py, z) * Transform3D(fw, Vector3.ZERO), old)
		if rng.randf() < 0.6 and !_boarded(mid, y0):
			part("ac_split", at_wall(at, mid + rng.randf_range(-0.8, 0.6), y0 + 0.24, z + 0.07), Color.WHITE, old)
		if rng.randf() < 0.35:
			var aw := Basis.from_scale(Vector3(w / 2.0, 1.0, 0.9))
			part("awn_green", at_wall(at, mid, lint + 0.02, z) * Transform3D(aw, Vector3.ZERO), Color.WHITE, old)
	elif !low:                      # caged
		part(["cage_balcony_bars", "cage_balcony_arch", "cage_balcony_diamond"][_chance([0.42, 0.32, 0.26])], at_wall(at, mid, py, z) * Transform3D(fit, Vector3.ZERO), iron, old)
		cages += 1
		_pane("door_balcony", at_wall(at, mid - 0.2, y0 + 0.03, z - d + 0.03), old)
		if rng.randf() < 0.45:
			part("laundry", at_wall(at, mid, lint - 0.12, z - 0.62), pick(CLOTH), 0.1)
		if rng.randf() < 0.5:
			part("pots_sill", at_wall(at, mid + rng.randf_range(-0.4, 0.4), py, z - 0.04), Color.WHITE, old)
	else:
		part("rail_balcony", at_wall(at, mid, py, z - 0.02) * Transform3D(Basis.from_scale(Vector3(w / 2.6, 1, 1)), Vector3.ZERO), iron, old)
		_pane("door_balcony", at_wall(at, mid - 0.2, y0 + 0.03, z - d + 0.03), old)
		part("laundry", at_wall(at, mid + 0.3, lint - 0.10, z - 0.42), pick(CLOTH), 0.1)
		part("pots_sill" if rng.randf() < 0.6 else "vine", at_wall(at, mid, py + 0.02, z - 0.02), Color.WHITE, old)
		if rng.randf() < 0.3:
			part("vine", at_wall(at, mid + 0.3, py + 0.04, z + 0.06), Color.WHITE, old)


func _boarded(x: float, y0: float) -> bool:
	return y0 < gf + 0.1 and x > board.x - 0.9 and x < board.y + 0.9


## Where [param id] will hang on a front [param w] wide (see dress).
static func board_scale(id: String, w: float) -> float:
	var size := sign_size(id)
	return clampf((w - 0.8) / size.x, 0.8, 1.22 / size.y)


## Decides, before a front is built, which board will hang on it and where, so nothing else is put there: [param shop]'s, or for a closed house
## mostly some shop's.
func choose_board(w: float, kind: String, shop := "") -> void:
	var id := shop if shop != "" else (next_sign("h") if kind == "closed" and rng.randf() < 0.75 else "")
	if id == "":
		_plan = ["", 0.0, 1.0]
		board = Vector2(1.0, 0.0)
		return
	var k := board_scale(id, w) if shop != "" else rng.randf_range(1.0, 1.25)
	var half := sign_size(id).x * k * 0.5
	var x := w * 0.5 if shop != "" else rng.randf_range(half + 0.2, maxf(w - half - 0.2, half + 0.3))
	_plan = [id, x, k]
	board = Vector2(x - half, x + half)


## A railing of painted pipe from [param a] to [param b] (their height is the ground's), solid.
func railing(a: Vector3, b: Vector3, high := 1.1, colour := "rail") -> void:
	var d := b - a
	var long := Vector2(d.x, d.z).length()
	if long < 0.3:
		return
	if !_named.has("rail"):
		for c : Array in [["rail", Color(0.62, 0.64, 0.60)], ["rail_green", Color(0.16, 0.34, 0.26)], ["rail_red", Color(0.52, 0.12, 0.08)]]:
			walls.set_material(c[0], plain(c[0], c[1], 0.55, 0.25))
			_named[c[0]] = true
	var basis := Basis(Vector3.UP, atan2(-d.z, d.x))
	var c := (a + b) * 0.5
	var slope := Basis(basis.z, atan2(d.y, long)) * basis
	var full := d.length()
	walls.box(colour, c + Vector3(0, high, 0), Vector3(full, 0.05, 0.05), slope)
	for y : float in [0.22, 0.50, 0.78]:
		walls.box(colour, c + Vector3(0, high * y, 0), Vector3(full, 0.028, 0.028), slope)
	var n := maxi(1, roundi(long / 1.8))
	for i in n + 1:
		walls.box(colour, a.lerp(b, float(i) / n) + Vector3(0, high * 0.5, 0), Vector3(0.055, high, 0.055), basis)
	if solids:
		solids.solid_box("steel_brushed", c + Vector3(0, high * 0.5, 0), Vector3(full, high, 0.05), slope)


## The post in the notch where the closed ground floors of two streets meet: [param lo], [param hi] in the world.
func corner_post(lo: Vector2, hi: Vector2, style: int) -> void:
	var c := (lo + hi) * 0.5
	_box(Transform3D.IDENTITY, _style(style)[2], Vector3(lo.x, ground, lo.y), Vector3(hi.x, gf - 0.10, hi.y))
	if solids:
		solids.solid_box("concrete", Vector3(c.x, (ground + gf) * 0.5, c.y), Vector3(hi.x - lo.x, gf - ground, hi.y - lo.y))


func _chance(p: Array) -> int:
	var r := rng.randf()
	for i in p.size():
		r -= p[i]
		if r < 0.0:
			return i
	return p.size() - 1


func roof(at: Transform3D, w: float, top: float, z: float, old: float) -> void:
	var tin : Color = pick(TIN)
	var r := rng.randf()
	var tank_x := rng.randf_range(minf(1.2, w * 0.4), maxf(w - 1.2, w * 0.6))
	if r < 0.46 and w > 4.6:        # built over (頂樓加蓋), set back from the parapet
		var sx := clampf((w - 0.9) / 4.5, 0.85, 2.6)
		part("shed_tin", at_wall(at, w * 0.5, top, z - 0.9) * Transform3D(Basis.from_scale(Vector3(sx, 1, 1)), Vector3.ZERO), tin, old)
	elif r < 0.78 and w > 4.6:
		part("roof_frame", at_wall(at, w * 0.5, top + 0.0, z - 0.35) * Transform3D(Basis.from_scale(Vector3(clampf((w - 0.6) / 4.4, 0.85, 2.6), 1.12, 1)), Vector3.ZERO), tin, old)
		part("pots_row", at_wall(at, w * 0.35, top + 0.9, z - 0.10), Color.WHITE, old)
	else:
		part("tree_roof", at_wall(at, w * 0.7, top + 0.1, z - 0.5), Color.WHITE, old)
	if rng.randf() < 0.45:
		part("vine", at_wall(at, rng.randf_range(minf(1.2, w * 0.4), maxf(w - 1.2, w * 0.6)), top + 0.92, z + 0.02), Color.WHITE, old)
	part("tank", at_wall(at, tank_x, top, z - 5.6), Color.WHITE, old)
	tanks += 1
	if rng.randf() < 0.7:
		part("antenna", at_wall(at, rng.randf_range(0.8, w - 0.8), top + 0.9, z - 4.6, rng.randf() * TAU), Color.WHITE, old)


## Pillars under the upper storeys, at the plot's ends and between, clear of [param gaps].
func _arcade(at: Transform3D, w: float, over: float, key: String, gaps: Array) -> void:
	var xs := [0.22, w - 0.22]
	if w > 8.0:
		xs.append(w * 0.5)
	for x : float in xs:
		var skip := false
		for g : Vector2 in gaps:
			skip = skip or (x > g.x and x < g.y)
		if skip:
			continue
		var lo := Vector3(x - 0.22, ground, over - 0.44)
		var hi := Vector3(x + 0.22, gf - 0.10, over)
		_box(at, key, lo, hi)
		_box(at, "raw", Vector3(lo.x - 0.03, ground, lo.z - 0.03), Vector3(hi.x + 0.03, ground + 0.28, hi.z + 0.03))
		if solids:
			solids.solid_box("concrete", at * ((lo + hi) * 0.5), hi - lo, at.basis)
	_box(at, "raw", Vector3(0.012, gf - 0.42, over - 0.36), Vector3(w - 0.012, gf - 0.10, over - 0.04))   # the beam


## A closed ground floor: tiled piers, a shutter in each opening, or a street door ("gate") with its letter boxes and meters.
func ground_floor(at: Transform3D, w: float, style: int, kind: String, old := 0.5) -> void:
	var key : String = _style(style)[2]
	var h := gf - 0.10
	var x := 0.0
	var openings := []             # [x0, x1, what]
	if kind == "gate":
		openings.append([1.05, 2.95, "gate"])
		x = 3.55
	else:
		x = 0.35
	var left := w - x - 0.35
	var k := maxi(int(left / 3.3), 1)
	for i in k:
		var a := x + left * i / k + 0.12
		var b := x + left * (i + 1) / k - 0.12
		openings.append([a, b, "shutter"])
	var last := 0.0
	for o : Array in openings:
		_face(at, key, last, o[0], ground, h, 0.02)
		var oh := 2.55 if o[2] == "gate" else minf(2.72, h - ground - 0.30)
		_face(at, key, o[0], o[1], ground + oh, h, 0.02)
		_q(at, key, Vector3(o[0], ground, 0.02), Vector3(o[0], ground + oh, 0.02), Vector3(o[0], ground + oh, -0.2), Vector3(o[0], ground, -0.2), Vector3.RIGHT)
		_q(at, key, Vector3(o[1], ground, 0.02), Vector3(o[1], ground + oh, 0.02), Vector3(o[1], ground + oh, -0.2), Vector3(o[1], ground, -0.2), Vector3.LEFT)
		var mid : float = (o[0] + o[1]) * 0.5
		if o[2] == "gate":
			part("gate_steel" if rng.randf() < 0.6 else "gate_red", at_wall(at, mid, ground, 0.0) * Transform3D(Basis.from_scale(Vector3((o[1] - o[0]) / 1.8, 1, 1)), Vector3.ZERO), pick([Color(0.42, 0.08, 0.06), Color(0.10, 0.26, 0.20), Color(0.16, 0.22, 0.34)]), old)
			part("mailboxes", at_wall(at, o[1] + 0.52, ground + 1.05, 0.03) * Transform3D(Basis.from_scale(Vector3(0.62, 0.62, 0.8)), Vector3.ZERO), Color.WHITE, old)
			part("meters", at_wall(at, 0.55, ground + 1.75, 0.03) * Transform3D(Basis.from_scale(Vector3(0.8, 0.8, 0.8)), Vector3.ZERO), Color.WHITE, old)
			part("step", at_wall(at, mid, ground - 0.06, 0.0), Color.WHITE, old)
			sign_at(plate(), at_wall(at, o[1] + 0.32, ground + 2.05, 0.05), 0.02)
			if rng.randf() < 0.7:
				sign_at("p_couplet", at_wall(at, o[0] - 0.16, ground + 1.55, 0.046), 0.01)
				sign_at("p_couplet", at_wall(at, o[1] + 0.16, ground + 1.25, 0.046), 0.01)
		else:
			var glass := rng.randf() < glass_share
			part(("shopfront" if rng.randf() < 0.55 else "shopfront_b") if glass else "shutter", at_wall(at, mid, ground, -0.10 if glass else -0.14) * Transform3D(Basis.from_scale(Vector3((o[1] - o[0]) / 3.0, oh / 2.72, 1)), Vector3.ZERO), pick(SHUTTER), old)
			if !glass and rng.randf() < 0.45:
				sign_at(next_sign("poster"), at_wall(at, mid + rng.randf_range(-0.8, 0.8), ground + 1.5, -0.10, 0.0), 0.006)
		last = o[1]
	_face(at, key, last, w, ground, h, 0.02)
	_q(at, "raw", Vector3(0, h, 0.02), Vector3(w, h, 0.02), Vector3(w, h, -0.3), Vector3(0, h, -0.3), Vector3.UP)


## A row of closed ground floors before a wall that stands already, [param proud] of it, with gaps at [param doors] ([local x from, to, "gate" of a
## walk-up or "" for a shop that is built elsewhere]).
func ground_row(at: Transform3D, w: float, style: int, doors: Array, old := 0.5, proud := 0.2) -> void:
	var key : String = _style(style)[2]
	var cuts := doors.duplicate()
	cuts.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	cuts.append([w, w, ""])
	var x := 0.0
	for d : Array in cuts:
		var span : float = d[0] - x
		if span > 0.05:
			if span >= 2.4:
				ground_floor(at_wall(at, x, 0.0, proud), span, style, "closed", old)
			else:
				_face(at, key, x, d[0], ground, gf - 0.10, proud + 0.02)
			for side : Array in [[x, Vector3.LEFT], [d[0], Vector3.RIGHT]]:
				_q(at, key, Vector3(side[0], ground, 0.0), Vector3(side[0], gf - 0.10, 0.0), Vector3(side[0], gf - 0.10, proud + 0.02), Vector3(side[0], ground, proud + 0.02), side[1])
			if solids:
				solids.solid_box("concrete", at * Vector3(x + span * 0.5, (ground + gf) * 0.5, proud * 0.5), Vector3(span, gf - ground, proud), at.basis)
		if d[2] == "gate":
			var mid : float = (d[0] + d[1]) * 0.5
			_box(at, key, Vector3(d[0], 2.55, 0.0), Vector3(d[1], gf - 0.10, proud + 0.02))
			part("tin_canopy", at_wall(at, mid, 2.45, proud) * Transform3D(Basis.from_scale(Vector3((d[1] - d[0] + 0.5) / 3.0, 0.8, 0.6)), Vector3.ZERO), pick(TIN), old)
			part("mailboxes", at_wall(at, d[1] + 0.75, ground + 1.05, proud + 0.02) * Transform3D(Basis.from_scale(Vector3(0.8, 0.8, 0.8)), Vector3.ZERO), Color.WHITE, old)
			sign_at(plate(), at_wall(at, d[1] + 0.34, ground + 2.05, proud + 0.04), 0.02)
			for sx : float in [d[0] - 0.14, d[1] + 0.14]:
				sign_at("p_couplet", at_wall(at, sx, ground + 1.45, proud + 0.046), 0.01)
		x = d[1]


## A walk-up's face before a wall that stands already (rooms behind it): balconies and cages out over the street by [param over]. [param opt]: shop
## (sign to hang), doors (see ground_row), row (false: the ground floor is built elsewhere), bare_roof, clutter (0..1), kind.
func over_wall(at: Transform3D, w: float, n: int, style: int, over := 1.02, opt := {}) -> void:
	var shop : String = opt.get("shop", "")
	choose_board(w, opt.get("kind", "closed"), shop)
	var clear : Vector2 = opt.get("clear", Vector2(1.0, 0.0))   # a stretch of the first upper storey where something hangs already
	if clear.y > clear.x:   # ... so no board of a shop's
		_plan = ["", 0.0, 1.0]
		board = clear
	front(at, w, n, style, over, false, {"deep": 0.0 if over > 0.5 else 1.05, "bare_roof": opt.get("bare_roof", false)})
	var old := rng.randf_range(0.35, 0.7)
	dress(at, w, n, over, false, opt.get("kind", "closed"), shop, old)
	var doors : Array = opt.get("doors", [])
	if opt.get("row", true):
		ground_row(at, w, style, doors, old)
		clutter(at_wall(at, 0.0, 0.0, 0.2), w, doors.map(func(d: Array) -> Vector2: return Vector2(d[0], d[1])), opt.get("clutter", 0.6))


## A whole house in a row (WP-208), for districts of shells: its block, solid; its front, or two narrow ones; its closed ground floor or an open shop.
## [param axis] 0: the row runs along x and faces along z; 1: along z, facing along x. a0..a1 along the row, from [param face] back to [param back],
## [param out] the way it looks. [param opt]:
##   kind "closed", "gate" (a walk-up's street door), "plain", "blank" (built against: no front), or an open shop of FITTINGS
##   shop its named sign, boards [[where along the row, sign]...] for a block of several fronts, style, over, arcade, fronts (1 or 2 narrow ones), depth (an open shop's, 8), keep (world points left free in it)
##   side0, side1, rear: that wall is seen (its skin, or "" for any); upright: named upright signs; clutter 0..1; bare_roof
func house(axis: int, a0: float, a1: float, face: float, back: float, out: float, n: int, opt := {}) -> void:
	var kind : String = opt.get("kind", "closed")
	var open := FITTINGS.has(kind)
	var w := a1 - a0
	var top := gf + st * (n - 1)
	var over : float = opt.get("over", 0.0)
	var arcade : bool = opt.get("arcade", false)
	var style : int = opt.get("style", rng.randi() % 60)
	var old : float = opt.get("old", rng.randf_range(0.3, 0.75))
	var put := func(p0: float, p1: float, d0: float, d1: float) -> Rect2:   # along p0..p1, d0..d1 m in from the face
		var c0 := face - out * d0
		var c1 := face - out * d1
		return Rect2(p0, minf(c0, c1), p1 - p0, absf(c1 - c0)) if axis == 0 else Rect2(minf(c0, c1), p0, absf(c1 - c0), p1 - p0)
	var solid := func(r: Rect2, y0: float, y1: float) -> void:
		if solids:
			solids.solid_box("concrete", Vector3(r.get_center().x, (y0 + y1) * 0.5, r.get_center().y), Vector3(r.size.x, y1 - y0, r.size.y))
	var deep := absf(face - back)
	solid.call(put.call(a0, a1, 0.0, deep), gf, top + 0.9)
	var blank := kind == "blank"
	block_behind(put.call(a0, a1, 0.0 if blank else 1.05, deep), gf, top)
	# The ground floor
	if open:
		var d : float = opt.get("depth", 8.0)
		solid.call(put.call(a0, a1, d, deep), ground, gf)
		solid.call(put.call(a0, a0 + 0.2, 0.0, d), ground, gf)
		solid.call(put.call(a1 - 0.2, a1, 0.0, d), ground, gf)
		block_behind(put.call(a0, a1, d + 0.02, deep), ground, gf - 0.01)
		for side : Array in [[a0, a0 + 0.2], [a1 - 0.2, a1]]:
			block_behind(put.call(side[0], side[1], 0.0, d + 0.02), ground, gf - 0.01)
	else:
		solid.call(put.call(a0, a1, 0.0, deep), ground, gf)
		block_behind(put.call(a0, a1, 0.0 if blank else 0.3, deep), ground, gf - 0.01)
	var at := along_x(a0, a1, face, out) if axis == 0 else along_z(a0, a1, face, out)
	if !blank:
		var parts_n : int = 1 if open or opt.get("shop", "") != "" else opt.get("fronts", 2 if w >= 9.0 else 1)
		for k in parts_n:
			var pw := w / parts_n
			var pat := at_wall(at, pw * k, 0.0, 0.0)
			var what := kind if k == 0 or kind != "gate" else "closed"
			var look := style + k * 5
			var shop : String = opt.get("shop", "")
			for b : Array in opt.get("boards", []):
				var lx : float = at.affine_inverse().origin.x + (at.basis.inverse() * (Vector3(b[0], 0, 0) if axis == 0 else Vector3(0, 0, b[0]))).x
				if lx > pw * k and lx <= pw * (k + 1):
					shop = b[1]
			choose_board(pw, "closed" if what == "plain" else what, shop)
			front(pat, pw, n, look, over, arcade, {"gaps": [Vector2(1.0, pw - 1.0)] if open else [], "bare_roof": opt.get("bare_roof", false)})
			if open:
				_open_shop(pat, pw, kind, look, opt)
			else:
				ground_floor(pat, pw, look, "gate" if what == "gate" else "closed", old)
			if k == 0 and opt.has("upright"):
				upright = (opt.upright as Array).duplicate()
			dress(pat, pw, n, over, arcade, "closed" if what == "plain" else what, shop, old)
			clutter(pat, pw, [Vector2(0.6, 3.2)] if what == "gate" else ([Vector2(0.0, pw)] if open else []), opt.get("clutter", 0.7))
	# The sides and the back that are seen
	for e : Array in [["side0", a0, -1.0], ["side1", a1, 1.0]]:
		if opt.has(e[0]):
			var c0 := minf(face - (out * 1.05 if !blank else 0.0), back)
			var c1 := maxf(face - (out * 1.05 if !blank else 0.0), back)
			gable(along_z(c0, c1, e[1], e[2]) if axis == 0 else along_x(c0, c1, e[1], e[2]), c1 - c0, top, next_sign("banner") if c1 - c0 > 9.0 and rng.randf() < 0.4 else "", opt[e[0]])
	if opt.has("rear"):
		gable(along_x(a0, a1, back, -out) if axis == 0 else along_z(a0, a1, back, -out), w, top, "", opt.rear)


## An open shop's mouth: the lintel, the shutter rolled up in its box; and the shop (fit_shop).
func _open_shop(at: Transform3D, w: float, kind: String, style: int, opt: Dictionary) -> void:
	var key : String = _style(style)[2]
	var d : float = opt.get("depth", 8.0)
	_box(at, key, Vector3(0.2, gf - 0.5, -0.2), Vector3(w - 0.2, gf - 0.01, 0.0))
	for x : float in [0.0, w - 0.2]:
		var in_ := 0.006 if x < 0.1 else -0.006
		_box(at, key, Vector3(x + in_, ground, -0.02), Vector3(x + 0.2 + in_, gf - 0.015, 0.02))
	_box(at, "tin_grey", Vector3(0.3, gf - 0.60, 0.02), Vector3(w - 0.3, gf - 0.18, 0.32))
	if solids:
		solids.solid_box("concrete", at * Vector3(w * 0.5, gf - 0.25, -0.1), Vector3(w - 0.4, 0.5, 0.2), at.basis)
	if !_named.has("terrazzo"):
		_named["terrazzo"] = true
		walls.set_material("terrazzo", T101Materials.get_material("terrazzo"))
	walls.quad("terrazzo", at * Vector3(0.2, ground + 0.012, 0.0), at * Vector3(w - 0.2, ground + 0.012, 0.0), at * Vector3(w - 0.2, ground + 0.012, -d), at * Vector3(0.2, ground + 0.012, -d), Vector3.UP)
	var inv := at.affine_inverse()
	fit_shop(at, w, d, kind, (opt.get("keep", []) as Array).map(func(p: Vector3) -> Vector3: return inv * p).filter(func(q: Vector3) -> bool: return q.x > 0.0 and q.x < w and q.z < 0.5 and q.z > -d - 0.5))


## What hangs and stands before a front: the shop's board, upright signs out over the lane, a tin canopy, cables, plants.
func dress(at: Transform3D, w: float, n: int, over: float, arcade: bool, kind: String, shop := "", old := 0.5) -> void:
	var z := over + 0.05
	if _plan.is_empty():
		choose_board(w, kind, shop)
	var has_board : bool = _plan[0] != ""
	if has_board:
		sign_at(_plan[0], at_wall(at, _plan[1], gf + 0.02 + sign_size(_plan[0]).y * _plan[2] * 0.5, z + 0.12), 0.18, _plan[2])
	_plan = []
	_plan_clear = board.y > board.x and !has_board
	# Upright signs on iron arms by the party wall, one over another
	var up := rng.randi_range(1, 2) if kind != "gate" else 1
	if !upright.is_empty():   # named ones (the next front's): one by each party wall
		up = 0
		for i in upright.size():
			var size := sign_size(upright[i])
			var x := 0.55 if i == 0 else w - 0.55
			var y := gf + 0.55 + rng.randf_range(0.0, 0.5)
			sign_at(upright[i], at_wall(at, x, y + size.y * 0.5, z + 0.22 + size.x * 0.5, PI * 0.5), 0.17)
			for ay : float in [y + size.y * 0.12, y + size.y * 0.82]:
				part("sign_arm", at_wall(at, x, ay - 0.4, z - 0.02) * Transform3D(Basis.from_scale(Vector3(1, 0.6, 0.5)), Vector3.ZERO), Color.WHITE, 0.9)
		upright = []
	for i in up:
		var y := gf + 0.55 + rng.randf_range(0.0, 0.7)
		var x := 0.55 if i == 0 else w - 0.55
		for j in rng.randi_range(1, 3):
			var id := next_sign("v" if rng.randf() < 0.72 else "box")
			var size := sign_size(id)
			if y + size.y > gf + st * (n - 1) + 1.6:
				break
			var out := z + 0.22 + size.x * 0.5
			sign_at(id, at_wall(at, x, y + size.y * 0.5, out, PI * 0.5), 0.17)
			for ay : float in [y + size.y * 0.12, y + size.y * 0.82]:
				part("sign_arm", at_wall(at, x, ay - 0.4, z - 0.02) * Transform3D(Basis.from_scale(Vector3(1, 0.6, 0.5)), Vector3.ZERO), Color.WHITE, 0.9)
			y += size.y + 0.12
	# Cables along the front
	var cx := 1.5
	while cx < w + 0.2:
		if !(_plan_clear and cx > board.x - 1.5 and cx < board.y + 1.5):
			part("cable_run", at_wall(at, minf(cx, w - 1.4), gf - 0.02 + rng.randf_range(-0.04, 0.05), z - 0.04) * Transform3D(Basis.from_scale(Vector3(1, rng.randf_range(0.8, 1.7), 1)), Vector3.ZERO), Color.WHITE, old)
		cx += 3.0
	if over < 0.5 and rng.randf() < (0.35 if arcade else 0.75):
		part("tin_canopy", at_wall(at, w * 0.5, gf - 0.62, 0.02) * Transform3D(Basis.from_scale(Vector3(clampf((w - 0.6) / 3.0, 1.0, 3.6), 1, rng.randf_range(0.8, 1.05))), Vector3.ZERO), pick(TIN), old)
	if arcade and rng.randf() < 0.6:   # a tube still burning under the arcade
		var tx := w * rng.randf_range(0.3, 0.7)
		if _light(at * Vector3(tx, gf - 0.55, over * 0.45), Color(0.80, 0.93, 1.0), 8.5, 2.2, 12.0):
			tubes.append(at_wall(at, tx, gf - 0.17, over * 0.45))
	if arcade and rng.randf() < 0.35:
		for lx : float in [w * 0.28, w * 0.5, w * 0.72]:
			lantern(at_wall(at, lx, gf - 0.44, over - 0.2))


## The side of a corner house on a street of its own: fronts of about 11 m along [param w] metres from [param at], with closed ground floors. The block
## behind them must end 1.05 m short of that line upstairs and 0.3 m short on the ground. [param open]: where an arcade comes out (local x), left open.
## [param first]: the house's main front is round the left end, else round the right: what stands on its roof has that corner.
func corner(at: Transform3D, w: float, n: int, style: int, old := 0.5, open := Vector2.ZERO, first := true) -> void:
	var k := maxi(roundi(w / 11.0), 1)
	for i in k:
		var p := at_wall(at, w * i / k, 0.0, 0.0)
		var look := style + i * 7
		choose_board(w / k, "closed")
		front(p, w / k, n, look, 0.0, false, {"bare_roof": i == (0 if first else k - 1)})
		var x0 := open.y if open.y > w * i / k and open.x < w * i / k + 0.1 else w * i / k
		var x1 := open.x if open.y > w * (i + 1) / k - 0.1 and open.x < w * (i + 1) / k else w * (i + 1) / k
		ground_floor(at_wall(at, x0, 0.0, 0.0), x1 - x0, look, "gate" if i % 3 == 1 else "closed", old)
		dress(p, w / k, n, 0.0, false, "closed", "", old)
		clutter(at_wall(at, x0, 0.0, 0.0), x1 - x0, [Vector2(0.6, 3.2)] if i % 3 == 1 else [], 0.5)


## A blank side wall [param w] wide from the ground to [param top], in an alley: small windows, pipes, air conditioners, cables, a banner.
func gable(at: Transform3D, w: float, top: float, banner := "", skin := "", doors := []) -> void:
	var by_door := func(q: float) -> bool: return doors.any(func(d: Vector2) -> bool: return q > d.x - 0.9 and q < d.y + 0.9)
	if skin == "":
		skin = pick(["raw", "paint_cream", "paint_green", "paint_white", "paint_pink", "tin_green", "tin_blue", "tin_cream", "tin_red", "tin_grey", "tin_green", "raw"])
	var z := 0.0
	if skin.begins_with("tin"):   # sheets on battens over the upper storeys, the lower wall bare; some leave a storey out
		var y0 := gf + (0.25 if rng.randf() < 0.6 or top - gf < st * 1.5 else st)
		z = 0.07
		_skin(at, "raw", w, y0, doors)
		_box(at, skin, Vector3(0.006, y0, 0.0), Vector3(w - 0.006, top + 0.02, z))
	elif skin != "raw":
		_skin(at, skin, w, top, doors)
	var by := top - 3.6
	if banner != "":
		var k := clampf((w - 2.0) / sign_size(banner).x, 0.8, 1.7)
		var size := sign_at(banner, at_wall(at, w * 0.5, by, z + 0.05), 0.04, k)
		by -= size.y * 0.5 + 0.4
	var x := rng.randf_range(1.2, 2.4)
	while x < w - 1.0:
		var r := rng.randf()
		if by_door.call(x) or by_door.call(x + 1.0):
			x += 1.0
			continue
		if r < 0.34:
			var y := ground
			while y < top - 1.0:
				part("pipe" if rng.randf() < 0.5 else "pipe_branch", at_wall(at, x, minf(y, top - 3.0), z), PVC[int(x) % PVC.size()], 0.7)
				y += 3.0
		elif r < 0.80:
			for f in range(0, int((top - gf) / st) + 1):
				var y := gf + st * (f - 1) + 1.2
				if y > 1.4 and (banner == "" or y + 1.2 < by) and rng.randf() < 0.75:
					part("gable_window", at_wall(at, x, y, z), pick(IRON), 0.7)
					if rng.randf() < 0.45:
						part("ac_split", at_wall(at, x + 0.1, y - 0.85, z), Color.WHITE, 0.7)
		else:
			sign_at(next_sign("poster"), at_wall(at, x, ground + 1.55, 0.02), 0.01)
			part("meters", at_wall(at, x + 1.3, ground + 1.8, 0.004), Color.WHITE, 0.6)
		x += rng.randf_range(1.9, 3.4)
	var cx := 1.6
	while cx < w - 1.4:
		part("cable_run", at_wall(at, cx, gf + 0.1, 0.0) * Transform3D(Basis.from_scale(Vector3(1, rng.randf_range(1.0, 2.0), 1)), Vector3.ZERO), Color.WHITE, 0.5)
		cx += 3.0
	for k in int(w / 5.0):
		var at_x := rng.randf_range(1.0, w - 1.0)
		if !by_door.call(at_x):
			part(pick(["pots_row", "pots_corner", "bags", "gas", "clutter", "bicycle"]), at_wall(at, at_x, ground, 0.30), Color.WHITE, 0.5)


## A side wall's coat, up to [param top], left out over [param doors].
func _skin(at: Transform3D, key: String, w: float, top: float, doors: Array) -> void:
	var x := 0.0
	for d : Vector2 in doors:
		_face(at, key, x, d.x, ground, top, 0.012)
		_face(at, key, d.x, d.y, ground + 2.5, top, 0.012)
		x = d.y
	_face(at, key, x, w, ground, top, 0.012)


## The same dressing on a front that a region builds itself, its windows given: [param windows] as Vector3(local x, sill, width).
func cover(at: Transform3D, windows: Array, old := 0.5) -> void:
	for v : Vector3 in windows:
		var k := Transform3D(Basis.from_scale(Vector3(v.z / 1.6, 1.0, 1.0)), Vector3.ZERO)
		part(pick(["cage_bars", "cage_arch", "cage_diamond"]), at_wall(at, v.x, v.y, 0.0) * k, pick(IRON), old)
		cages += 1
		if rng.randf() < 0.6:
			part("ac_split", at_wall(at, v.x + 0.1, v.y - 0.72, 0.0), Color.WHITE, old)


## What stands on the pavement before a front, off the way through (z from 0.1 to 0.5) and clear of [param doors] (Vector2, local x).
func clutter(at: Transform3D, w: float, doors: Array, much := 1.0) -> void:
	var x := 0.5
	while x < w - 0.5:
		var free := true
		for d : Vector2 in doors:
			free = free and (x < d.x - 0.7 or x > d.y + 0.7)
		if free and rng.randf() < 0.55 * much:
			var what : String = ["pots_row", "pots_corner", "clutter", "gas", "ac_ground", "barricade", "cone", "pots_row", "bags"][rng.randi() % 9]
			var zz : float = {"pots_row": 0.34, "pots_corner": 0.42, "clutter": 0.40, "gas": 0.30, "ac_ground": 0.36, "barricade": 1.25, "cone": 1.4, "bags": 0.40}[what]
			part(what, at_wall(at, x, ground, zz, rng.randf_range(-0.12, 0.12) + (PI * 0.5 if what == "pots_corner" else 0.0)), Color.WHITE, 0.4)
			x += 2.3 if what == "pots_row" else 1.4
		else:
			if free and rng.randf() < 0.5:   # weeds at the foot of the wall
				part("weeds", at_wall(at, x + 0.2, ground, 0.03, rng.randf_range(-0.1, 0.1)) * Transform3D(Basis.from_scale(Vector3.ONE * rng.randf_range(0.6, 1.1)), Vector3.ZERO), Color.WHITE, 0.4)
			x += 0.9


## The walls of a shop's room, by what it sells.
static func room_wall(kind: String) -> String:
	return "indoor_tile" if kind in ["noodle", "breakfast", "kitchen", "tea", "laundromat"] else "indoor"


## The things of a shop: [wall pieces, middle pieces (x and z as parts of the room, turned), menu]. A room is open to -z of its front.
const FITTINGS := {
	"pharmacy": [["shelf_drug"], [["counter_drug", 0.42, 0.72, 0.0], ["counter_drug", 0.58, 0.72, 0.0], ["shelf_drug", 0.30, 0.30, -0.5], ["shelf_daily", 0.335, 0.30, 0.5], ["shelf_drug", 0.30, 0.47, -0.5], ["shelf_drug", 0.335, 0.47, 0.5],
		["shelf_drug", 0.66, 0.30, -0.5], ["shelf_drug", 0.695, 0.30, 0.5], ["shelf_daily", 0.66, 0.47, -0.5], ["shelf_drug", 0.695, 0.47, 0.5]], ""],
	"herbal": [["shelf_herb", "shelf_herb", "shelf_tea"], [["counter_tea", 0.40, 0.70, 0.0], ["table_set", 0.72, 0.32, 0.0], ["crates", 0.24, 0.30, 0.3]], ""],
	"grocery": [["shelf_grocery", "shelf_daily", "shelf_grocery"], [["shelf_grocery", 0.42, 0.45, -0.5], ["shelf_daily", 0.42, 0.61, -0.5], ["shelf_grocery", 0.47, 0.45, 0.5], ["shelf_grocery", 0.47, 0.61, 0.5], ["counter_glass", 0.78, 0.22, 0.0]], ""],
	"hardware": [["shelf_tools", "shelf_tools", "shelf_store"], [["counter_hard", 0.5, 0.25, 0.0], ["crates", 0.72, 0.55, 0.0], ["shelf_tools", 0.36, 0.60, 0.5]], ""],
	"noodle": [[], [["counter_kitchen", 0.28, 0.13, 0.0], ["table_set", 0.72, 0.30, 0.0], ["table_set", 0.34, 0.50, 0.0], ["table_set", 0.72, 0.62, 0.0], ["crates", 0.12, 0.88, 0.0]], "m_soup"],
	"breakfast": [[], [["counter_kitchen", 0.26, 0.13, 0.0], ["table_set", 0.70, 0.30, 0.0], ["table_set", 0.30, 0.52, 0.0], ["table_set", 0.70, 0.62, 0.0]], "m_soy"],
	"kitchen": [["shelf_bowls"], [["counter_kitchen", 0.5, 0.72, 0.0], ["table_set", 0.30, 0.30, 0.0], ["table_set", 0.70, 0.30, 0.0], ["crates", 0.12, 0.60, 0.5]], "m_rice"],
	"tea": [["shelf_tea", "shelf_tea", "shelf_drink"], [["counter_tea", 0.35, 0.28, 0.0], ["counter_tea", 0.62, 0.28, 0.0], ["table_set", 0.30, 0.62, 0.0], ["table_set", 0.72, 0.62, 0.0]], "m_drink"],
	"clothes": [["shelf_clothes"], [["rail_clothes", 0.32, 0.30, 0.0], ["rail_clothes", 0.32, 0.60, 0.0], ["rail_clothes", 0.72, 0.45, 0.5], ["counter_clothes", 0.70, 0.82, 0.0]], ""],
	"laundromat": [["washer"], [["seats", 0.42, 0.30, 0.0], ["seats", 0.42, 0.372, 1.0], ["counter_clothes", 0.62, 0.56, 0.0], ["counter_clothes", 0.62, 0.62, 1.0]], ""],
	"clinic": [["shelf_clinic"], [["cot", 0.20, 0.62, 0.0], ["cot", 0.40, 0.62, 0.0], ["cot", 0.60, 0.62, 0.0], ["cot", 0.80, 0.62, 0.0], ["counter_drug", 0.72, 0.22, 0.0]], ""],
	"store": [["shelf_grocery", "crates", "shelf_daily"], [["crates", 0.35, 0.50, 0.2], ["crates", 0.62, 0.55, -0.2]], ""],
	"produce": [["crates"], [["produce_stand", 0.32, 0.20, 0.0], ["produce_stand", 0.40, 0.55, 0.0], ["crates", 0.75, 0.62, 0.3]], ""],
	"incense": [["shelf_incense"], [["altar", 0.5, 0.86, 0.0], ["counter_shrine", 0.72, 0.25, 0.0], ["crates", 0.25, 0.45, 0.3]], ""],
	"fireworks": [["crates", "shelf_fire"], [["counter_fire", 0.5, 0.28, 0.0], ["crates", 0.30, 0.60, 0.4], ["crates", 0.70, 0.60, -0.3]], ""],
	"empty": [[], [["crates", 0.25, 0.80, 0.4], ["clutter", 0.80, 0.70, 0.0]], ""],
}
## Room each takes on the floor (x, height, z).
const TAKES := {"produce_stand": Vector3(2.4, 0.9, 1.0), "shelf_drug": Vector3(1.22, 1.8, 0.38), "shelf_clinic": Vector3(1.22, 1.8, 0.38), "shelf_herb": Vector3(1.22, 1.8, 0.38), "shelf_tea": Vector3(1.22, 1.8, 0.38), "shelf_drink": Vector3(1.22, 1.8, 0.38), "shelf_incense": Vector3(1.22, 1.8, 0.38), "shelf_grocery": Vector3(1.22, 1.8, 0.38), "shelf_daily": Vector3(1.22, 1.8, 0.38), "shelf_fire": Vector3(1.22, 1.8, 0.38), "shelf_clothes": Vector3(1.22, 1.8, 0.38), "shelf_bowls": Vector3(1.22, 1.8, 0.38), "shelf_store": Vector3(1.22, 1.8, 0.38), "counter_drug": Vector3(1.8, 1.0, 0.56), "counter_tea": Vector3(1.8, 1.0, 0.56), "counter_shrine": Vector3(1.8, 1.0, 0.56), "counter_fire": Vector3(1.8, 1.0, 0.56), "counter_hard": Vector3(1.8, 1.0, 0.56), "counter_clothes": Vector3(1.8, 1.0, 0.56), "shelf_tools": Vector3(1.24, 1.9, 0.42), "counter_glass": Vector3(1.8, 1.0, 0.56), "counter_kitchen": Vector3(2.6, 0.9, 0.78),
	"table_set": Vector3(1.0, 0.74, 0.62), "seats": Vector3(2.5, 0.46, 0.5), "crates": Vector3(1.2, 0.85, 0.45), "rail_clothes": Vector3(1.8, 1.6, 0.36), "washer": Vector3(0.76, 1.85, 0.76), "cot": Vector3(0.8, 0.45, 1.9), "altar": Vector3(2.2, 1.0, 0.72), "clutter": Vector3(0.9, 0.5, 0.35)}


## Fits a shop [param w] wide and [param d] deep behind its front at [param at] (z 0 the front, -d the back wall): shelves along the walls, what
## stands in the middle, a menu, a fan, tubes on the ceiling. [param keep] (local points): left free, a search container stands there. [param old] is below 0: indoors.
func fit_shop(at: Transform3D, w: float, d: float, kind: String, keep := [], old := -0.12) -> void:
	var f : Array = FITTINGS.get(kind, FITTINGS["empty"])
	var free := func(p: Vector3, r: float) -> bool:
		for k : Vector3 in keep:
			if Vector2(k.x - p.x, k.z - p.z).length() < r:
				return false
		return true
	var put := func(what: String, p: Vector3, yaw: float) -> void:
		var xf := at_wall(at, p.x, ground, p.z, yaw)
		part(what, xf, Color.WHITE, old)
		if solids and TAKES.has(what):
			var t : Vector3 = TAKES[what]
			solids.solid_box("wood_light", xf * Vector3(0, t.y * 0.5, 0), t, xf.basis)
	# A lining of paint or tiles over the room's walls
	var paint := room_wall(kind)
	_face(at, paint, 0.2, w - 0.2, ground, gf, -d + 0.012)
	for sx : float in [0.212, w - 0.212]:
		_q(at, paint, Vector3(sx, ground, 0.0), Vector3(sx, gf, 0.0), Vector3(sx, gf, -d), Vector3(sx, ground, -d), Vector3.RIGHT if sx < 1.0 else Vector3.LEFT)
	_q(at, "indoor", Vector3(0.2, gf - 0.012, 0.0), Vector3(w - 0.2, gf - 0.012, 0.0), Vector3(w - 0.2, gf - 0.012, -d), Vector3(0.2, gf - 0.012, -d), Vector3.DOWN)
	var wall : Array = f[0]
	var i := 0
	if !wall.is_empty():
		var step : float = (TAKES[wall[0]] as Vector3).x + 0.04
		var deep : float = (TAKES[wall[0]] as Vector3).z * 0.5 + 0.03
		var z := -1.5
		while z > -d + 0.9:   # along both sides
			for sx in 2:
				var p := Vector3(0.22 + deep if sx == 0 else w - 0.22 - deep, 0, z)
				if free.call(p, 1.15):
					put.call(wall[i % wall.size()], p, PI * 0.5 if sx == 0 else -PI * 0.5)
				i += 1
			z -= step
		var x := 1.25
		while x < w - 1.1:    # and across the back
			var p := Vector3(x, 0, -d + 0.03 + deep)
			if free.call(p, 1.15) and !(f[1] as Array).any(func(m: Array) -> bool: return m[2] > 0.8 and absf(m[1] * w - x) < 1.8):
				put.call(wall[i % wall.size()], p, 0.0)
			i += 1
			x += step
	for m : Array in f[1]:
		var p := Vector3(m[1] * w, 0, -m[2] * d)
		if free.call(p, 1.3):
			put.call(m[0], p, m[3] * PI)
	if f[2] != "":
		sign_at(f[2], at_wall(at, w * 0.5, ground + 2.35, -d + 0.05), 0.05, minf(1.0, (w - 1.0) / sign_size(f[2]).x))
	if kind == "pharmacy":      # its doctor's notice over the counter, advertisements, what waits beside it (WP-221: a hall with one counter)
		for v : Array in [["mrt_ad_clinic", 0.5, 2.35, -d + 0.05, 0.0], ["mrt_ad_tea", 0.22, 2.40, -d + 0.05, 0.0], ["poster_three", 0.78, 2.30, -d + 0.05, 0.0]]:
			part(v[0], at_wall(at, float(v[1]) * w, ground + float(v[2]) - 0.35, v[3], v[4]), Color.WHITE, old)
		for v : Array in [["st_magazines", 0.10, -0.55, PI * 0.5], ["office_cooler", 0.90, -d * 0.55, -PI * 0.5], ["st_baskets", 0.44, -0.9, 0.3], ["office_plant", 0.60, -0.8, 0.0]]:
			var p := Vector3(float(v[1]) * w, 0.0, v[2])
			if free.call(p, 1.2):
				part(v[0], at_wall(at, p.x, ground, p.z, v[3]), Color.WHITE, old)
		for k in 5:
			part("litter_paper", at_wall(at, w * (0.2 + 0.15 * k), ground + 0.012, -d * (0.25 + 0.12 * (k % 3)), k * 1.7), Color.WHITE, 0.3)
	if kind == "laundromat":    # what the last customers left: baskets, a heap on the floor, magazines to wait with
		for v : Array in [["st_magazines", 0.42, 0.45, 0.0], ["st_baskets", 0.52, 0.55, 0.3], ["st_baskets", 0.72, 0.64, 1.2], ["clothes_heap", 0.32, 0.60, 0.8], ["clothes_heap", 0.66, 0.34, 2.4], ["litter_paper", 0.55, 0.20, 1.0], ["litter_paper", 0.30, 0.48, 2.0]]:
			var p := Vector3(float(v[1]) * w, 0.0, -float(v[2]) * d)
			if free.call(p, 1.0):
				part(v[0], at_wall(at, p.x, ground + 0.012, p.z, v[3]), Color.WHITE, old)
	if kind in ["noodle", "breakfast", "kitchen", "tea", "clinic"]:
		part("fan_wall", at_wall(at, 0.22, ground + 2.35, -d * 0.45, PI * 0.5), Color.WHITE, old)
	for z : float in [-d * 0.28, -d * 0.70]:
		tubes.append(at_wall(at, w * 0.5, gf - 0.10, z, PI * 0.5))


## A row of roofs over a hall or a stage, the middle ones higher, as temples here have them (三川脊). [param at]: the middle of the eaves' line of the
## front, looking out along +z; [param wide], [param deep] in metres with the eaves; [param n] roofs; [param step] how much higher the middle one is.
func temple_roofs(at: Transform3D, wide: float, deep: float, n := 3, step := 0.9, high := 1.15) -> void:
	var mid := (n - 1) * 0.5
	var each := wide / (n + 0.15 * (n - 1))
	for k in n:
		var off := absf(k - mid)
		var kx := each * (1.12 if off < 0.1 and n > 1 else 1.0)
		var x := (k - mid) * each * 1.06
		part("temple_roof", at * Transform3D(Basis.from_scale(Vector3(kx / 10.0, high, deep / 6.0)), Vector3(x, step * (mid - off), -deep * 0.5)), Color.WHITE, 0.2)
		if step * (mid - off) > 0.05:
			walls.box(_m("paint_temple"), at * Vector3(x, step * (mid - off) * 0.5, -deep * 0.5), Vector3(kx * 0.92, step * (mid - off) + 0.1, deep * 0.80), at.basis)


## A temple's front and roof over a hall [param r] (x, z) that looks to +z ([param out] 1) or -z: its floor at [param y0], the eaves at [param y1]. The hall is
## left open in the middle between two dragon pillars; carved walls close the wings beside it ([param wings]: x ranges).
func temple(r: Rect2, out: float, y0: float, y1: float, wings := [], solid_roof := true) -> void:
	var at := along_x(r.position.x, r.end.x, r.end.y if out > 0.0 else r.position.y, out)
	var w := r.size.x
	var k := (w + 1.6) / 10.0
	var deep := (r.size.y + 2.4) / 6.0
	var roof_at := at_wall(at, w * 0.5, y1, -r.size.y * 0.5 + 0.6)
	part("temple_roof", roof_at * Transform3D(Basis.from_scale(Vector3(k, clampf(k, 0.9, 1.35), deep)), Vector3.ZERO), Color.WHITE, 0.15)
	if solid_roof and solids:
		solids.solid_box("neighbour_tile_red", roof_at * Vector3(0, 0.45, 0), Vector3(10.0 * k, 0.7, 6.0 * deep), at.basis)
		solids.solid_box("neighbour_tile_red", roof_at * Vector3(0, 1.5 * k, 0), Vector3(10.0 * k, 1.6 * k, 1.6 * deep), at.basis)
	part("temple_beam", at_wall(at, w * 0.5, y1 - 0.42, 0.05) * Transform3D(Basis.from_scale(Vector3(w / 10.0, 1.0, 1.0)), Vector3.ZERO), Color.WHITE, 0.15)
	var h := (y1 - 0.60 - y0) / 3.6
	for px : float in [w * 0.24, w * 0.76]:
		part("temple_pillar", at_wall(at, px, y0, -0.35) * Transform3D(Basis.from_scale(Vector3(1.1, h, 1.1)), Vector3.ZERO), Color.WHITE, 0.2)
		if solids:
			solids.solid_box("granite_dark", at * Vector3(px, (y0 + y1) * 0.5, -0.35), Vector3(0.55, y1 - y0, 0.55), at.basis)
		lantern(at_wall(at, px, y1 - 0.62, 0.55) * Transform3D(Basis.from_scale(Vector3.ONE * 1.6), Vector3.ZERO), 1.0)
		part("lion", at_wall(at, px + (0.9 if px > w * 0.5 else -0.9), y0, 1.1), Color.WHITE, 0.3)
		if solids:
			solids.solid_box("granite_dark", at * Vector3(px + (0.9 if px > w * 0.5 else -0.9), y0 + 0.8, 1.1), Vector3(0.7, 1.6, 0.9), at.basis)
	for g : Vector2 in wings:
		var a := at.affine_inverse() * Vector3(g.x, 0, r.end.y if out > 0.0 else r.position.y)
		var b := at.affine_inverse() * Vector3(g.y, 0, r.end.y if out > 0.0 else r.position.y)
		var ww := absf(b.x - a.x)
		part("temple_wall", at_wall(at, (a.x + b.x) * 0.5, y0, 0.06) * Transform3D(Basis.from_scale(Vector3(ww / 2.4, (y1 - 0.1 - y0) / 3.0, 1.0)), Vector3.ZERO), Color.WHITE, 0.25)


## Paint, patches, gratings and manholes on a road [param r] (x, z) at height [param y]: a broken white or double yellow middle, worn edges.
func road(r: Rect2, y: float, yellow := false, wear := 0.78) -> void:
	var along_x_ := r.size.x > r.size.y
	var a0 := r.position.x if along_x_ else r.position.y
	var a1 := r.end.x if along_x_ else r.end.y
	var mid := r.get_center().y if along_x_ else r.get_center().x
	var half := (r.size.y if along_x_ else r.size.x) * 0.5
	var put := func(a: float, c: float, la: float, lc: float, colour: Color, keeps: float, dy := 0.0) -> void:
		mark("", Vector3(a, y + dy, c) if along_x_ else Vector3(c, y + dy, a), 0.0, colour, Vector2(la, lc) if along_x_ else Vector2(lc, la), keeps)
	var white := Color(0.80, 0.79, 0.74)
	var amber := Color(0.86, 0.64, 0.14)
	var a := a0 + 3.0
	while a < a1 - 2.0:
		if yellow:
			for dx : float in [-0.12, 0.12]:
				put.call(a, mid + dx, 5.0, 0.11, amber, wear)
		elif int(a / 5.2) % 2 == 0:
			put.call(a, mid, 4.0, 0.14, white, wear)
		for s : float in [-1.0, 1.0]:
			put.call(a, mid + s * (half - 0.28), 5.0, 0.12, Color(0.70, 0.16, 0.12) if rng.randf() < 0.3 else white, wear)
		a += 5.2
	for k in int((a1 - a0) / 7.0):
		put.call(rng.randf_range(a0 + 3.0, a1 - 3.0), mid + rng.randf_range(-0.8, 0.8) * (half - 1.2), rng.randf_range(1.0, 7.0), rng.randf_range(0.7, 1.9), MENDED if k % 3 else MENDED_OLD, 0.1, -0.004)
	var turn := Basis.IDENTITY if along_x_ else Basis(Vector3.UP, PI * 0.5)
	a = a0 + 6.0
	while a < a1 - 3.0:
		for s : float in [-1.0, 1.0]:
			var c := mid + s * (half - 0.65)
			part("drain", Transform3D(turn, Vector3(a, y - 0.006, c) if along_x_ else Vector3(c, y - 0.006, a)), Color.WHITE, 0.6)
		if int(a) % 3 == 0:
			var c := mid + rng.randf_range(-0.6, 0.6) * half
			part("manhole", Transform3D(turn, Vector3(a + 3.0, y - 0.006, c) if along_x_ else Vector3(c, y - 0.006, a + 3.0)), Color.WHITE, 0.6)
		a += 13.0


## A power line down a lane: poles at [param feet], cables between them and across to the houses ([param reach]: how far, to local +z and -z).
func power_line(feet: Array, along: Vector3, reach := Vector2(3.0, 3.0)) -> void:
	var side := along.cross(Vector3.UP).normalized()
	for i in feet.size():
		var p : Vector3 = feet[i]
		part("pole", Transform3D(Basis(Vector3.UP, atan2(side.x, side.z) + PI * 0.5) * Basis(Vector3.UP, PI * 0.5), p), Color.WHITE, 0.5)
		if solids:
			solids.solid_box("concrete", p + Vector3(0, 2.0, 0), Vector3(0.32, 4.0, 0.32))
		part("lamp", Transform3D(Basis(Vector3.UP, atan2(-side.x * signf(reach.x - reach.y + 0.01), -side.z * signf(reach.x - reach.y + 0.01))), p + Vector3(0, 5.4, 0) - side * signf(reach.x - reach.y + 0.01) * 0.12), Color.WHITE, 0.3)
		for k in 5:   # drops to the houses
			var to_side := side * (reach.x if k % 2 == 0 else -reach.y)
			_drop(p + Vector3(0, 7.0, 0), p + to_side, along * rng.randf_range(-7.0, 7.0), rng.randf_range(gf, gf + 4.0), rng.randf_range(0.2, 0.6))
		if i + 1 < feet.size():
			var q : Vector3 = feet[i + 1]
			for row : Array in [[9.36, 0.95, 4, 0.010, 0.55], [8.66, 0.95, 4, 0.010, 0.60], [7.2, 0.55, 3, 0.017, 0.8], [6.5, 0.16, 3, 0.026, 0.95], [6.1, 0.10, 2, 0.034, 1.05]]:
				for k : int in row[2]:
					var o : Vector3 = side * lerpf(-row[1], row[1], float(k) / float(row[2] - 1))
					cable(p + o + Vector3(0, row[0], 0), q + o + Vector3(0, row[0], 0), row[4] * rng.randf_range(0.8, 1.25), row[3])


## The same in a lane too narrow for crossarms: poles against the houses ([param feet]), all their irons and wires out over the lane
## ([param lane], a unit vector). [param linked]: wires from pole to pole.
func side_line(feet: Array, lane: Vector3, linked := true, lamp_y := 5.5) -> void:
	for i in feet.size():
		var p : Vector3 = feet[i]
		var turn := Basis(Vector3.UP, atan2(lane.x, lane.z))
		part("pole_side", Transform3D(turn, p), Color.WHITE, 0.5)
		if solids:
			solids.solid_box("concrete", p + Vector3(0, 2.0, 0), Vector3(0.30, 4.0, 0.30))
		if lamp_y > 0.0:
			part("lamp", Transform3D(turn, p + Vector3(0, lamp_y, 0) + lane * 0.12), Color.WHITE, 0.3)
		for k in 3:   # drops to the houses behind
			var along := lane.cross(Vector3.UP) * rng.randf_range(-6.0, 6.0)
			_drop(p + Vector3(0, 6.9, 0), p - lane * 0.55, along, rng.randf_range(gf, gf + 3.2), rng.randf_range(0.2, 0.5))
		if linked and i + 1 < feet.size():
			var q : Vector3 = feet[i + 1]
			for row : Array in [[9.36, 0.28, 1.52, 4, 0.010, 0.55], [8.66, 0.28, 1.52, 4, 0.010, 0.60], [7.26, 0.28, 0.92, 3, 0.017, 0.8], [6.4, 0.16, 0.22, 2, 0.028, 0.95]]:
				for k : int in row[3]:
					var o : Vector3 = lane * lerpf(row[1], row[2], float(k) / float(row[3] - 1))
					cable(p + o + Vector3(0, row[0], 0), q + o + Vector3(0, row[0], 0), row[5] * rng.randf_range(0.8, 1.25), row[4])


## A wire from a pole to a house: hung once the houses are solid, where there is one ([method _hang]); at once where nothing will be ([member at_once]).
func _drop(from: Vector3, wall: Vector3, along: Vector3, high: float, sag: float) -> void:
	if at_once:
		cable(from, wall + along + Vector3(0, high, 0), sag, 0.009)
	else:
		_drops.append([from, wall, along, high, sag])


## WP-219: each goes to the wall it meets, up to HOUSE_REACH beyond the pole's own; where no house is (a gap in the row, a building site) to the next
## bit of wall, or it is not hung. (Along Yonghe Road all of them ended in the air, three metres before the houses.)
const HOUSE_REACH := 6.0
func _hang(parent: Node3D, base: String) -> void:
	for k in 40:      # (a region's walls come one district after another)
		await parent.get_tree().physics_frame
		if !is_instance_valid(parent) or !parent.is_inside_tree():
			return
	var space := parent.get_world_3d().direct_space_state
	var kit := StreetKit.new(null, 1, true)
	kit.walls.set_material("cable", _cable)
	for d : Array in _drops:
		var foot := Vector3((d[0] as Vector3).x, 0, (d[0] as Vector3).z)
		var way := Vector3((d[1] as Vector3).x, 0, (d[1] as Vector3).z) - foot
		for k : float in [1.0, 0.6, 0.3, 0.05, -0.35, -0.8]:
			var at : Vector3 = foot + d[2] * k + Vector3(0, (d[1] as Vector3).y + d[3], 0)
			var q := PhysicsRayQueryParameters3D.create(parent.global_transform * (at + way.normalized() * 0.35), parent.global_transform * (at + way + way.normalized() * HOUSE_REACH), 1)
			q.hit_back_faces = true
			var hit := space.intersect_ray(q)
			if !hit.is_empty():
				kit.cable(d[0], parent.global_transform.affine_inverse() * (hit.position as Vector3), d[4], 0.009)
				hung += 1
				break
	loose = _drops.size() - hung
	hung_all[0] += hung
	hung_all[1] += loose
	if hung > 0:
		kit.walls.build_into(parent, base + "Drops", false)


## A cable hanging from [param a] to [param b], [param sag] metres low in the middle.
func cable(a: Vector3, b: Vector3, sag: float, radius := 0.012) -> void:
	var steps := clampi(int(a.distance_to(b) / 2.6), 4, 12)
	var last := a
	var last_way := (b - a - Vector3(0, sag * 4.0, 0)).normalized()
	for i in range(1, steps + 1):
		var t := float(i) / steps
		var p := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		var way := (b - a - Vector3(0, sag * 4.0 * (1.0 - 2.0 * t), 0)).normalized()
		walls.wire("cable", last, p, radius, last_way, way)
		last = p
		last_way = way
#endregion


## The face of a small house (a hillside's, a village's): caged windows at [param windows] (local x), an iron door at [param door] (-1: none), a sheet
## canopy, meters, pipes, washing; [param k] counts the houses, so neighbours differ. [param at]: the foot of the wall at its left end.
func cottage_face(at: Transform3D, w: float, windows: Array, door: float, k: int) -> void:
	for wx : float in windows:
		if wx < w - 0.9:
			_pane(["win_a", "win_b", "win_d"][k % 3], at_wall(at, wx, 1.0, 0.12), 0.6)
			part(["cage_bars", "cage_arch", "cage_flat", "cage_diamond"][(k + int(wx)) % 4], at_wall(at, wx, 1.02, 0.06) * Transform3D(Basis.from_scale(Vector3(1.0, 0.92, 0.7)), Vector3.ZERO), IRON[k % IRON.size()], 0.7)
			cages += 1
	if door > 0.0:
		part("gate_red" if k % 3 else "gate_steel", at_wall(at, door, 0.01, 0.0) * Transform3D(Basis.from_scale(Vector3(0.66, 0.88, 1.0)), Vector3.ZERO), [Color(0.42, 0.08, 0.06), Color(0.10, 0.26, 0.20), Color(0.16, 0.22, 0.34)][k % 3], 0.7)
		sign_at("n_%s_%s" % [plates, ["3", "7", "12", "15"][k % 4]], at_wall(at, door + 0.85, 1.95, 0.02), 0.02)
		sign_at("p_couplet", at_wall(at, door - 0.75, 1.35, 0.01), 0.01)
	part("tin_canopy", at_wall(at, w * 0.5, 2.42, 0.0) * Transform3D(Basis.from_scale(Vector3((w - 0.4) / 3.0, 0.7, 0.75)), Vector3.ZERO), TIN[k % TIN.size()], 0.75)
	part("meters", at_wall(at, 0.35, 1.7, 0.01) * Transform3D(Basis.from_scale(Vector3.ONE * 0.6), Vector3.ZERO), Color.WHITE, 0.6)
	part("pipes_thin", at_wall(at, w - 0.25, 0.0, 0.0) * Transform3D(Basis.from_scale(Vector3(1.0, 0.95, 1.0)), Vector3.ZERO), Color.WHITE, 0.6)
	if k % 2 == 0 and w > 7.0:
		part("laundry", at_wall(at, w - 2.2, 2.15, 0.75), CLOTH[k % CLOTH.size()], 0.1)
	if k % 3 == 1:
		part("gas", at_wall(at, w - 0.8, 0.0, 0.3), Color.WHITE, 0.5)


#region Groups: what stands together on open ground (WP-229)
## Each: [how far round it reaches, [[part, x, z, turn, its own colour or null] ...]].
const GROUPS := {
	"quay": [
		[1.9, [["pallet", 0.0, 0.0, 0.05], ["pallet", 1.35, 0.12, -0.12], ["pallet", 0.15, 1.2, 0.2], ["crate_wood", 1.45, 1.15, 0.5], ["litter_box", -0.9, 1.1, 0.8]]],
		[1.7, [["cable_drum", 0.0, 0.0, 0.3], ["cable_drum", 0.9, 0.5, 1.2], ["rope_coil", -0.6, 0.9, 0.8], ["drum", -0.9, -0.3, 0.0], ["drum", -0.95, 0.35, 1.0]]],
		[2.6, [["forklift", 0.0, 0.0, 0.2], ["pallet", 2.2, 0.4, 0.1], ["cone", -1.6, 1.4, 0.0], ["cone", 1.2, 1.7, 0.0]]],
		[1.7, [["cargo_tarp", 0.0, 0.0, 0.1], ["rope_coil", 1.5, 0.7, 0.4], ["tyres", -1.5, 0.6, 0.0]]],
		[1.4, [["tyres", 0.0, 0.0, 0.0], ["tyres", 0.8, 0.2, 0.7], ["drum", -0.5, 0.7, 0.2], ["jerrycans", 0.4, 0.95, 0.2]]],
		[1.6, [["trolley_field", 0.0, 0.0, 0.6], ["suitcase_red", 0.9, 0.6, 1.2], ["litter_case", -0.7, 0.8, 0.4], ["clothes_heap", 0.3, 1.2, 0.0], ["bag_old", 1.1, -0.2, 0.3]]],
		[1.5, [["barricade", 0.0, 0.0, 0.1], ["barricade", 1.1, 0.2, 0.3], ["cone", -0.9, 0.3, 0.0], ["litter_paper", 0.4, 0.9, 1.0]]]],
	"plaza": [
		[2.6, [["mall_planter", 0.0, 0.0, 0.0], ["park_bench", 0.0, 1.25, 0.0], ["park_bench", 0.0, -1.25, PI], ["litter_bag", 1.5, 1.0, 0.0], ["litter_paper", -1.3, 1.6, 0.6]]],
		[3.0, [["bush", -0.7, 0.0, 0.0], ["bush", 0.7, 0.0, 0.0], ["park_bench", 0.0, 0.95, 0.0], ["bush", 2.1, 0.0, 0.0]]],
		[3.2, [["bike_share", 0.0, 0.0, PI * 0.5], ["bike_share", 0.8, 0.0, PI * 0.5], ["bike_share", 1.6, 0.0, PI * 0.5], ["bike_share", -0.8, 0.0, PI * 0.5], ["cone", 2.6, 0.4, 0.0]]],
		[2.4, [["parasol", 0.0, 0.0, 0.4], ["parasol", 2.4, 0.6, 1.1], ["litter_bag", -1.3, 0.8, 0.0]]],
		[2.0, [["barricade", 0.0, 0.0, 0.2], ["litter_case", 0.9, 0.7, 1.0], ["litter_bag", -0.8, 0.5, 0.0], ["cone", 1.3, -0.4, 0.0], ["litter_paper", 0.1, 1.2, 0.3]]]],
	"camp": [
		[1.7, [["bed_floor", 0.0, 0.0, 0.0], ["blanket_fold", 1.25, 0.6, 0.3], ["suitcase_red", 1.25, -0.4, 1.4], ["shoes_rows", 0.0, 1.45, 0.1], ["water_jugs", -1.45, -0.5, PI * 0.5]]],
		[1.8, [["tent_dome", 0.0, 0.0, 0.2], ["clothes_heap", 1.45, 0.5, 0.4], ["lantern_camp", 0.6, 1.25, 0.0], ["bag_old", -0.8, 1.3, 0.7]]],
		[1.7, [["mattress", 0.0, -0.5, 0.05], ["mattress", 0.0, 0.5, -0.06], ["pillow_nap", -0.7, 0.5, 0.0], ["blanket_lie", 0.2, -0.5, 0.0], ["boxes_home", 0.0, 1.45, PI], ["radio_small", 1.2, 0.3, 0.5]]],
		[1.6, [["table_set", 0.0, 0.0, 0.1], ["camp_stove", -1.15, 0.2, 0.3], ["crates", 1.35, 0.1, -0.2], ["litter_bag", 0.9, 0.95, 0.0]]],
		[1.5, [["litter_case", 0.0, 0.0, 0.5], ["blanket_fold", 0.9, 0.3, 0.2], ["bag_old", -0.7, 0.6, 1.1], ["clothes_heap", 0.2, 0.95, 0.9], ["litter_paper", -0.4, -0.8, 0.0]]]],
	"hall": [
		[1.7, [["trolleys", 0.0, 0.0, 0.2], ["suitcase_red", 0.4, 0.95, 0.4], ["litter_case", -1.2, 0.95, 1.2]]],
		[1.7, [["mattress", 0.0, 0.0, 0.05], ["blanket_lie", 0.1, 0.0, 0.0], ["suitcase_red", 1.35, 0.2, 1.3], ["bag_old", -0.5, 0.75, 0.6], ["shoes_rows", 0.7, 0.95, 0.0]]],
		[1.6, [["boxes_home", 0.0, 0.0, 0.15], ["litter_bag", 1.3, 0.5, 0.0], ["clothes_heap", -0.2, 0.9, 0.5], ["litter_paper", 0.8, 1.1, 1.0]]],
		[1.7, [["tent_dome", 0.0, 0.0, 0.5], ["blanket_fold", 1.4, 0.4, 0.2], ["water_jugs", -0.3, 1.3, 0.1]]],
		[1.3, [["trolley_field", 0.0, 0.0, 0.9], ["suitcase_red", 0.8, 0.4, 0.2], ["litter_box", -0.7, 0.6, 0.7]]]],
}


## The ground (x, z) taken by the parts that stand on the floor [param y] in and near [param r].
func taken(r: Rect2, y: float) -> Array[Rect2]:
	var there : Array[Rect2] = []
	for name : String in parts:
		var box := AABB()
		for p : Array in parts[name]:
			var xf : Transform3D = p[0]
			if absf(xf.origin.y - y) < 0.6 and r.grow(2.0).has_point(Vector2(xf.origin.x, xf.origin.z)):
				if !box.has_volume():
					box = part_mesh(name).get_aabb()
				var q := xf * box
				if q.end.y > y + 0.12:
					there.append(Rect2(q.position.x, q.position.z, q.size.x, q.size.z))
	return there


## Puts about [param n] groups of a [param kind] over the open ground [param r] at height [param y]: apart from each other and from all that stands there; [param keep] (Vector3: x, z,
## how far round) stays free. What is higher than a step stops one. Returns how many found a place.
func scatter(r: Rect2, y: float, kind: String, n: int, keep := [], apart := 2.2, old := 0.4) -> int:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(Vector3(r.position.x, r.position.y, n))
	var there := taken(r, y)
	var put_ : Array[Vector3] = []
	var bag : Array = GROUPS[kind]
	var next := dice.randi() % bag.size()
	for tries in n * 14:
		if put_.size() >= n:
			break
		var g : Array = bag[next % bag.size()]
		var reach : float = g[0]
		var c := Vector2(dice.randf_range(r.position.x + reach, r.end.x - reach), dice.randf_range(r.position.y + reach, r.end.y - reach))
		if put_.any(func(q: Vector3) -> bool: return Vector2(q.x, q.y).distance_to(c) < q.z + reach + apart) or keep.any(func(q: Vector3) -> bool: return Vector2(q.x, q.y).distance_to(c) < q.z + reach):
			continue
		if there.any(func(q: Rect2) -> bool: return q.grow(reach + 0.5).has_point(c)):
			continue
		var at := Transform3D(Basis(Vector3.UP, dice.randf() * TAU), Vector3(c.x, y, c.y))
		for v : Array in g[1]:
			var xf := at * Transform3D(Basis(Vector3.UP, float(v[3])), Vector3(v[1], 0, v[2]))
			part(v[0], xf, [Color(0.20, 0.27, 0.16), Color(0.16, 0.28, 0.40), Color(0.42, 0.26, 0.12)][next % 3] if v[0] in ["drum", "cargo_tarp", "forklift", "litter_case", "tent_dome"] else Color.WHITE, old)
			var b := part_mesh(v[0]).get_aabb()
			if solids and b.end.y > 0.42:
				solids.solid_box("wood_dark", xf * Vector3(b.get_center().x, b.end.y * 0.5, b.get_center().z), Vector3(b.size.x * 0.9, b.end.y, b.size.z * 0.9), xf.basis)
		put_.append(Vector3(c.x, c.y, reach))
		next += 1 + dice.randi() % 2
	return put_.size()
#endregion


#region Hills
static var _noise : FastNoiseLite


## How high a wooded hill stands at [param p] (x, z): over [param r], climbing from walls along its open sides ([param open]: side "n", "s", "e", "w" ->
## the wall's top) to about [param high]; [param keep]: [Rect2, height] where it must stand at least so high (over a tunnel's mouth).
static func hill_height(p: Vector2, r: Rect2, high: float, open: Dictionary, keep := []) -> float:
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = 208
		_noise.frequency = 0.022
		_noise.fractal_octaves = 3
	var h := high
	var near := 1e9
	for s : String in open:
		var d : float = {"n": p.y - r.position.y, "s": r.end.y - p.y, "w": p.x - r.position.x, "e": r.end.x - p.x}[s]
		d = maxf(d, 0.0)
		near = minf(near, d)
		h = minf(h, float(open[s]) + (high - float(open[s])) * (1.0 - exp(-d / (high * 0.72))))
	h += _noise.get_noise_2d(p.x, p.y) * minf(near / 14.0, 1.0) * high * 0.17
	for k : Array in keep:
		if (k[0] as Rect2).has_point(p):
			h = maxf(h, k[1])
	return h


## The hill's surface: only to be seen; its ground is steep woods nobody climbs, so bodies are stopped at its foot by the region's boxes.
static func hillside(r: Rect2, high: float, open: Dictionary, keep := [], step := 6.0) -> MeshInstance3D:
	var nx := maxi(2, ceili(r.size.x / step))
	var nz := maxi(2, ceili(r.size.y / step))
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	var shade := PackedColorArray()        # hollows darker and bluer, bamboo and young growth lighter
	for j in nz + 1:
		for i in nx + 1:
			# Closer together near the edges, where the slope bends and people stand
			var p := Vector2(lerpf(r.position.x, r.end.x, float(i) / nx), lerpf(r.position.y, r.end.y, float(j) / nz))
			v.append(Vector3(p.x, hill_height(p, r, high, open, keep), p.y))
			var e := 2.0
			n.append(Vector3(hill_height(p - Vector2(e, 0), r, high, open) - hill_height(p + Vector2(e, 0), r, high, open), 2.0 * e, hill_height(p - Vector2(0, e), r, high, open) - hill_height(p + Vector2(0, e), r, high, open)).normalized())
			var tone := 1.0 + _noise.get_noise_2d(p.x * 1.9 + 400.0, p.y * 1.9) * 0.55
			var young := smoothstep(0.12, 0.42, _noise.get_noise_2d(p.x * 0.8 - 900.0, p.y * 0.8))
			shade.append(Color(tone * lerpf(0.98, 1.22, young), tone * lerpf(1.0, 1.16, young), tone * lerpf(1.04, 0.86, young)))
			if i < nx and j < nz:
				var a := j * (nx + 1) + i
				idx.append_array([a, a + 1, a + nx + 2, a, a + nx + 2, a + nx + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_COLOR] = shade
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, HillsideMaterial.make())
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## The houses that climb a hill in this country (WP-221; they were painted flat on its woods): [param clusters] knots of small concrete houses on terraces, stepped up the slope,
## each looking down it, with a tin floor or a water tank on top and a wall under its yard. One mesh, only for the eye. [param keep] as for [method hill_height]; [param shy]:
## places (Vector2, with a radius as the third number) to leave alone.
static func hill_houses(r: Rect2, high: float, open: Dictionary, keep := [], clusters := 8, seed_ := 1, shy := []) -> MeshInstance3D:
	const WALL := [Color(0.84, 0.80, 0.70), Color(0.92, 0.91, 0.86), Color(0.74, 0.72, 0.68), Color(0.82, 0.68, 0.58), Color(0.72, 0.80, 0.77)]
	const ROOF := [Color(0.42, 0.17, 0.12), Color(0.22, 0.38, 0.32), Color(0.46, 0.47, 0.46), Color(0.24, 0.34, 0.46)]
	var dice := RandomNumberGenerator.new()
	dice.seed = 7000 + seed_
	var k := MeshKit.new()
	k.collide = false
	for i in WALL.size():
		k.set_material("w%d" % i, block_material(WALL[i]))
	for i in ROOF.size():
		var m := StandardMaterial3D.new()
		m.albedo_color = ROOF[i]
		m.roughness = 0.8
		k.set_material("r%d" % i, m)
	var foot := StandardMaterial3D.new()
	foot.albedo_color = Color(0.86, 0.84, 0.78)
	foot.albedo_texture = SurfaceTextures.tex("Concrete034", "Color")
	foot.uv1_triplanar = true
	foot.uv1_world_triplanar = true
	foot.uv1_scale = Vector3.ONE / 5.0
	k.set_material("stone", foot)
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.62, 0.64, 0.65)
	steel.metallic = 0.6
	steel.roughness = 0.45
	k.set_material("tank", steel)
	var sides := open.keys()
	var built : Array[Vector2] = []
	for c in clusters:
		var side : String = sides[c % sides.size()] if sides.size() < 3 else sides[dice.randi() % sides.size()]
		var along := side in ["n", "s"]
		var a0 := r.position.x if along else r.position.y
		var a1 := r.end.x if along else r.end.y
		var a := lerpf(a0, a1, (c + dice.randf_range(0.15, 0.85)) / clusters)
		var d0 := dice.randf_range(4.0, 24.0)
		for row in dice.randi_range(1, 3):
			var x := -dice.randf_range(6.0, 16.0)
			while x < 16.0:
				var w := dice.randf_range(5.0, 9.5)
				var d := d0 + row * dice.randf_range(8.0, 10.5) + absf(x) * 0.10
				var p := {"n": Vector2(a + x, r.position.y + d), "s": Vector2(a + x, r.end.y - d), "w": Vector2(r.position.x + d, a + x), "e": Vector2(r.end.x - d, a + x)}[side] as Vector2
				x += w + dice.randf_range(0.6, 4.5)
				if dice.randf() < 0.16 or !r.grow(-6.5).has_point(p) or built.any(func(q: Vector2) -> bool: return q.distance_to(p) < 7.6) or shy.any(func(q: Vector3) -> bool: return Vector2(q.x, q.y).distance_to(p) < q.z):
					continue
				if keep.any(func(q: Array) -> bool: return (q[0] as Rect2).grow(8.0).has_point(p)):
					continue
				built.append(p)
				var down := Vector2(hill_height(p - Vector2(3, 0), r, high, open) - hill_height(p + Vector2(3, 0), r, high, open), hill_height(p - Vector2(0, 3), r, high, open) - hill_height(p + Vector2(0, 3), r, high, open))
				if down.length() < 0.1:
					continue
				var yaw := atan2(down.x, down.y) + dice.randf_range(-0.16, 0.16)
				var b := Basis(Vector3.UP, yaw)
				var deep := dice.randf_range(6.0, 8.5)
				var y := hill_height(p, r, high, open, keep) + 0.3                     # its floor: level with the slope at its middle
				var o := Vector3(p.x, y, p.y)
				var storeys := [1, 2, 2, 2, 3, 3, 4][dice.randi() % 7] as int
				var h := storeys * 3.2
				var wall := "w%d" % (dice.randi() % WALL.size())
				var fall := maxf(2.5, down.length() / 6.0 * (deep * 0.5 + 2.6) + 2.4)    # how far the slope has dropped at its yard's edge
				k.box("stone", o + b * Vector3(0, -fall * 0.5, 1.2), Vector3(w + 1.6, fall, deep + 2.4), b)
				k.box(wall, o + Vector3(0, h * 0.5, 0), Vector3(w, h, deep), b)
				k.box(wall, o + b * Vector3(0, h * 0.55, deep * 0.5 + 0.45), Vector3(w * dice.randf_range(0.5, 1.0), 0.95, 0.9), b)      # a balcony
				k.box(wall, o + Vector3(0, h + 0.35, 0), Vector3(w + 0.25, 0.7, deep + 0.25), b)                                        # the parapet
				match dice.randi() % 4:
					0, 1:   # a tin floor added on the roof
						var rh := dice.randf_range(2.2, 2.8)
						k.box("r%d" % (dice.randi() % ROOF.size()), o + b * Vector3(-w * 0.12, h + 0.7 + rh * 0.5, -0.4), Vector3(w * 0.72, rh, deep * 0.72), b)
					2:
						k.cylinder("tank", o + b * Vector3(w * 0.25, h + 0.7, -deep * 0.2), 0.65, 0.65, 1.7, 8)
						k.box(wall, o + b * Vector3(-w * 0.2, h + 1.9, -deep * 0.2), Vector3(2.6, 2.4, 2.6), b)
					3:
						k.box("r%d" % (dice.randi() % ROOF.size()), o + b * Vector3(0, h + 0.95, 0.2), Vector3(w + 0.7, 0.14, deep + 1.0), b * Basis(Vector3.RIGHT, 0.09))
	var mi := MeshInstance3D.new()
	mi.mesh = k.commit()
	mi.name = "HillHouses"
	mi.set_meta(&"houses", built.size())
	mi.set_meta(&"places", built)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## The woods themselves (WP-225; they were only painted on the slope): crowns over the first [param deep] metres up from the open sides, closer together and smaller at
## the foot, in pieces of 90 m. [param keep] as for [method hill_height]; none stand on [param built] (Vector2) or in front of [param shy] (Vector3: x, z, radius).
static func hill_woods(r: Rect2, high: float, open: Dictionary, keep := [], built := [], shy := [], deep := 80.0) -> Node3D:
	var dice := RandomNumberGenerator.new()
	dice.seed = 9100 + int(r.position.x + r.size.y)
	var cells := {}
	var step := 5.4
	var stands := {}                       # squares of 16 m -> the houses there
	for b : Vector2 in built:
		for dx in 3:
			for dz in 3:
				var q := Vector2i(floori(b.x / 16.0) + dx - 1, floori(b.y / 16.0) + dz - 1)
				if !stands.has(q):
					stands[q] = []
				stands[q].append(b)
	var z := r.position.y + 2.0
	while z < r.end.y - 2.0:
		var x := r.position.x + 2.0
		while x < r.end.x - 2.0:
			var p := Vector2(x + dice.randf_range(-1.9, 1.9), z + dice.randf_range(-1.9, 1.9))
			x += step
			var d := 1e9
			for s : String in open:
				d = minf(d, {"n": p.y - r.position.y, "s": r.end.y - p.y, "w": p.x - r.position.x, "e": r.end.x - p.x}[s])
			if d < 5.0 or d > deep or dice.randf() > lerpf(0.92, 0.40, clampf(d / deep * 1.4 - 0.2, 0.0, 1.0)):
				continue
			if keep.any(func(q: Array) -> bool: return (q[0] as Rect2).grow(4.0).has_point(p)) or shy.any(func(q: Vector3) -> bool: return Vector2(q.x, q.y).distance_to(p) < q.z):
				continue
			var gap := 1e9
			for b : Vector2 in stands.get(Vector2i(floori(p.x / 16.0), floori(p.y / 16.0)), []):
				gap = minf(gap, b.distance_to(p))
			if gap < 7.0:
				continue
			var big := dice.randf_range(0.70, 1.15) * lerpf(0.90, 1.45, clampf(d / deep * 1.3, 0.0, 1.0)) * (0.72 if gap < 11.0 else 1.0)
			var k := Vector2i(floori(p.x / 90.0), floori(p.y / 90.0))
			if !cells.has(k):
				cells[k] = []
			cells[k].append(Transform3D(Basis(Vector3.UP, dice.randf() * TAU) * Basis.from_scale(Vector3(big, big * dice.randf_range(0.8, 1.25), big)), Vector3(p.x, hill_height(p, r, high, open, keep) - 0.8 * big, p.y)))
		z += step
	var out := Node3D.new()
	out.name = "HillWoods"
	for k : Vector2i in cells:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = part_mesh("wood_crown")
		mm.instance_count = (cells[k] as Array).size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, cells[k][i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Woods_%d_%d" % [k.x, k.y]
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		out.add_child(mmi)
	return out


## What grows on the ground of a lawn or a verge gone wild (WP-225): rough grass in patches, long tufts, a few weeds over [param r] (x, z) at height [param y], but not on
## [param off] (Rect2s: paths, beds). [param share] 0..1 how much of it is overgrown.
func lawn(r: Rect2, y: float, off := [], share := 0.6) -> void:
	hill_height(Vector2.ZERO, Rect2(0, 0, 1, 1), 1.0, {"n": 0.0})   # its noise
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(r)
	var z := r.position.y + 0.5
	while z < r.end.y - 0.3:
		var x := r.position.x + 0.5
		while x < r.end.x - 0.3:
			var p := Vector2(x, z) + Vector2(dice.randf_range(-0.55, 0.55), dice.randf_range(-0.55, 0.55))
			x += 1.35
			var grown := _noise.get_noise_2d(p.x * 7.0, p.y * 7.0) * 0.9 + 0.5                # 0 trodden .. 1 tall
			var luck := dice.randf()
			if grown < 1.0 - share or luck > 0.86 or !r.grow(-0.35).has_point(p) or off.any(func(q: Rect2) -> bool: return q.grow(0.5).has_point(p)):
				continue
			var tall := clampf((grown - 1.0 + share) / maxf(share, 0.1), 0.0, 1.0)
			var turn := Basis(Vector3.UP, dice.randf() * TAU)
			if luck < 0.07 and tall > 0.45:
				part("grass_tuft", Transform3D(turn * Basis.from_scale(Vector3.ONE * dice.randf_range(0.6, 1.15)), Vector3(p.x, y, p.y)), Color.WHITE, 0.4)
			else:
				var s := lerpf(0.55, 1.25, tall)
				part("grass_mat", Transform3D(turn * Basis.from_scale(Vector3(dice.randf_range(0.85, 1.2), s, dice.randf_range(0.85, 1.2))), Vector3(p.x, y, p.y)), Color.WHITE, 0.4)
		z += 1.35


## The walls that hold a hill's foot ([param base] the ground), with [param gaps] (side -> [[from, to]...] along it), and trees on its lower slopes.
func hill_foot(r: Rect2, base: float, high: float, open: Dictionary, gaps := {}, trees := 0, depth := 26.0, key := "stone", built := []) -> void:
	for s : String in open:
		var along := s in ["n", "s"]
		var a := r.position.x if along else r.position.y
		var b := r.end.x if along else r.end.y
		var c : float = {"n": r.position.y, "s": r.end.y, "w": r.position.x, "e": r.end.x}[s]
		var out := 1.0 if s in ["s", "e"] else -1.0
		var cuts := [a]
		for g : Array in gaps.get(s, []):
			cuts.append_array([g[0], g[1]])
		cuts.append(b)
		for i in range(0, cuts.size(), 2):
			var p0 : float = cuts[i]
			var p1 : float = cuts[i + 1]
			if p1 - p0 < 0.2:
				continue
			var at := along_x(p0, p1, c, out) if along else along_z(p0, p1, c, out)
			_face(at, key, 0.0, p1 - p0, base, float(open[s]) + 0.25, 0.012)
			_box(at, "raw", Vector3(0.0, float(open[s]) + 0.05, -0.5), Vector3(p1 - p0, float(open[s]) + 0.35, 0.05))
			var x := 2.0
			while x < p1 - p0 - 1.0:   # drains in the wall, creepers over it
				if rng.randf() < 0.5:
					part("vine", at_wall(at, x, float(open[s]) + 0.3, 0.03) * Transform3D(Basis.from_scale(Vector3(1.4, 1.5, 1.0)), Vector3.ZERO), Color.WHITE, 0.4)
				if rng.randf() < 0.3:
					part("weeds", at_wall(at, x + 1.0, base, 0.06), Color.WHITE, 0.4)
				x += rng.randf_range(2.6, 7.0)
	for i in trees:
		var side : String = pick(open.keys())
		var d := rng.randf_range(1.5, depth)
		var p := Vector2(rng.randf_range(r.position.x + 2.0, r.end.x - 2.0), rng.randf_range(r.position.y + 2.0, r.end.y - 2.0))
		match side:
			"n": p.y = r.position.y + d
			"s": p.y = r.end.y - d
			"w": p.x = r.position.x + d
			"e": p.x = r.end.x - d
		var clear := true
		for g : Array in gaps.get(side, []):
			var q := p.x if side in ["n", "s"] else p.y
			clear = clear and (q < float(g[0]) - 2.0 or q > float(g[1]) + 2.0 or d > 16.0)
		if clear and !built.any(func(q: Vector2) -> bool: return q.distance_to(p) < 9.0):
			part(["tree_camphor", "tree_slim", "tree_camphor", "banyan"][rng.randi() % 4], Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.8, 1.45)), Vector3(p.x, hill_height(p, r, high, open) - 0.25, p.y)), Color.WHITE, 0.3)
	_undergrowth(r, high, open, gaps, built)


## What fills a hill's foot under its trees (WP-225): ferns, grass and elephant's ears over the wall's edge, wild bushes behind them.
func _undergrowth(r: Rect2, high: float, open: Dictionary, gaps: Dictionary, built: Array) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(r)
	for side : String in open:
		var along := side in ["n", "s"]
		var a := (r.position.x if along else r.position.y) + 0.8
		var b := (r.end.x if along else r.end.y) - 0.8
		for row : Array in [[0.55, 1.5, ["fern_tuft", "grass_tuft", "fern_tuft", "taro_tuft", "grass_tuft"], 0.85], [1.9, 2.3, ["scrub", "fern_tuft", "taro_tuft", "scrub", "grass_tuft"], 0.85], [3.0, 1.6, ["grass_tuft", "fern_tuft", "grass_tuft", "fern_tuft", "taro_tuft"], 0.8], [4.2, 3.0, ["scrub", "scrub", "scrub", "fern_tuft"], 0.85], [5.8, 1.9, ["fern_tuft", "grass_tuft", "fern_tuft", "taro_tuft"], 0.75], [7.4, 3.8, ["scrub"], 0.8]]:
			var q := a + dice.randf_range(0.0, float(row[1]))
			while q < b:
				var u := q
				q += float(row[1]) * dice.randf_range(0.65, 1.35)
				if dice.randf() > float(row[3]) or (gaps.get(side, []) as Array).any(func(g: Array) -> bool: return u > float(g[0]) - 1.0 and u < float(g[1]) + 1.0):
					continue
				var d := maxf(float(row[0]) + dice.randf_range(-0.7, 0.9), 0.35)
				var p := {"n": Vector2(u, r.position.y + d), "s": Vector2(u, r.end.y - d), "w": Vector2(r.position.x + d, u), "e": Vector2(r.end.x - d, u)}[side] as Vector2
				if !r.has_point(p) or built.any(func(z: Vector2) -> bool: return z.distance_to(p) < 6.0):
					continue
				var name : String = row[2][dice.randi() % (row[2] as Array).size()]
				var s := dice.randf_range(0.75, 1.35) * (1.25 if name != "scrub" and d > 1.5 else 1.0)
				part(name, Transform3D(Basis(Vector3.UP, dice.randf() * TAU) * Basis.from_scale(Vector3.ONE * s), Vector3(p.x, hill_height(p, r, high, open) - 0.06 * s, p.y)), Color.WHITE, 0.3)
#endregion


#region Drawing
func build_into(parent: Node3D, base := "Street") -> void:
	var mi := walls.build_into(parent, base + "Walls", false)
	mi.visibility_range_end = 0.0
	build_parts(parent, base)
	if !_drops.is_empty():
		_hang(parent, base)
	for sheet in 2:
		_copies(parent, base + "_Signs%d" % sheet, sign_mesh(sheet), signs.filter(func(s: Array) -> bool: return s[3] == sheet).map(func(s: Array) -> Array: return [s[0], s[2], s[1]]), FAR * 1.6, true)
	build_marks(parent, base)
	set_wet(_wet)   # materials made since the rain began
	if !lights.is_empty():
		var sl := StreetLights.new()
		sl.name = base + "Lights"
		sl.signs = _sign_mats
		parent.add_child(sl)
		sl.build(lights, tubes)


## Only the paint on the ground.
func build_marks(parent: Node3D, base := "Street") -> void:
	_copies(parent, base + "_Paint", paint_mesh(), marks, 130.0, false)


## Only the parts. How finely they are divided and from where on they are drawn simply is this kit's own [member cell] and [member full] (a
## mall's shops, WP-204, are smaller than a street's houses).
func build_parts(parent: Node3D, base := "Street") -> void:
	var full_heavy := minf(FULL_HEAVY, full * 0.72)
	var span := _span(parts)
	var far_ones := {near: {}, FAR: {}}   # how far -> cell -> the simple parts there
	for name : String in parts:
		var list : Array = parts[name].map(func(p: Array) -> Array: return [p[0], Color.WHITE, p[1]])
		if name in LANDMARK:
			_copies(parent, base + "_" + name, part_mesh(name), list, 150.0, true, 0.0, Vector2.ZERO, false, cell)
			_copies(parent, base + "_" + name + "_far", part_mesh(name + "_far"), list, 0.0, false, 150.0, Vector2.ZERO, false, cell)
			continue
		var end := FAR if name in BIG or name in MARKET else near
		if ResourceLoader.exists(DIR + name + "_far.gltf"):
			var heavy : bool = (part_mesh(name) as ArrayMesh).surface_get_array_index_len(0) > HEAVY * 3
			_copies(parent, base + "_" + name, part_mesh(name), list, full_heavy if heavy else full, false, 0.0, span, false, cell)
			if heavy:
				_copies(parent, base + "_" + name + "_between", part_mesh(name + "_far"), list, full, false, full_heavy, span, false, cell)
			if name in SHADED or name in MARKET:   # the shadow of its simple drawing does
				_copies(parent, base + "_" + name + "_shade", part_mesh(name + "_far"), list, full, true, 0.0, span, true, cell)
			# From there on its simple drawing, joined with those of everything else in the cell; what burns at night stays by itself.
			var alight := []
			for e : Array in list:
				if (e[2] as Color).a > 1.5:
					alight.append(e)
					continue
				var o := (e[0] as Transform3D).origin
				var k := Vector3i(floori(o.x / cell), floori(o.z / cell), 1 if (e[2] as Color).a < -0.001 else 0)   # the third: indoors
				if !(far_ones[end] as Dictionary).has(k):
					far_ones[end][k] = []
				far_ones[end][k].append([name + "_far", e[2], e[0]])
			_copies(parent, base + "_" + name + "_far", part_mesh(name + "_far"), alight, end, false, full, span, false, cell)
		else:
			_copies(parent, base + "_" + name, part_mesh(name), list, end, name in SHADED or name in MARKET, 0.0, Vector2.ZERO, false, cell)
	for end : float in far_ones:
		for k : Vector3i in far_ones[end]:
			_joined(parent, "%s_Joined%d%s_%d_%d" % [base, end, "In" if k.z == 1 else "", k.x, k.y], far_ones[end][k], _cell_box(Vector2i(k.x, k.y), span, cell), end, -0.2 if k.z == 1 else 0.45, full)


## All parts asked for so far as one mesh in the full drawing and one in the simple one (a flat's or a shop's rooms: one draw instead of
## one a part), drawn as rooms are, [param old] grown old. What grows in pots is a surface of its own. Empties the kit's list of parts. [full, simple].
func build_rooms(parent: Node3D, base := "Rooms", old := 0.2) -> Array[MultiMeshInstance3D]:
	var out : Array[MultiMeshInstance3D] = []
	for far in 2:
		var mesh := ArrayMesh.new()
		for leafy : bool in [false, true]:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var any := false
			for name : String in parts:
				if (name in LEAFY) != leafy:
					continue
				var id := name + "_far" if far == 1 and ResourceLoader.exists(DIR + name + "_far.gltf") else name
				for p : Array in parts[name]:
					var b : Basis = p[0].basis
					st.append_from(_dyed(id, p[1], far == 0 and absf(b.x.z) > absf(b.x.x)), 0, p[0])
					any = true
			if any:
				st.commit(mesh)
				mesh.surface_set_material(mesh.get_surface_count() - 1, leaf_material(true) if leafy else part_material())
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = 1
		mm.set_instance_transform(0, Transform3D.IDENTITY)
		mm.set_instance_color(0, Color.WHITE)
		mm.set_instance_custom_data(0, Color(1.0, 1.0, 1.0, -old))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = base + ("Simple" if far == 1 else "Full")
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mmi)
		out.append(mmi)
	parts = {}
	return out


## The part [param id] with the copy's colour [param own] (linear) laid on for good. [param turned]: it will stand a quarter round, so the grain
## of what lies along x runs along z (the axis each vertex carries, tools/assets/street/kinds.py).
static func _dyed(id: String, own: Color, turned := false) -> HeldMesh:
	_hold()
	var m := _dye(id, own, turned)
	_lock.unlock()
	return m


static func _dye(id: String, own: Color, turned := false) -> HeldMesh:
	var key := "%s %s%s" % [id, own.to_html(false), " turned" if turned else ""]
	if !_dyes.has(key):
		if !_raw.has(id):
			_raw[id] = part_mesh(id).surface_get_arrays(0)
		var a : Array = (_raw[id] as Array).duplicate()
		var uv2 := (a[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).duplicate()   # copies: an array of numbers is shared, and the first shop's colour
		var col := (a[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()      # stayed on every later one of the kind
		var c := Color(sqrt(own.r), sqrt(own.g), sqrt(own.b))   # the vertices hold the square root of a colour
		var changed := false
		for i in uv2.size():
			if uv2[i].x > 0.5:
				uv2[i].x -= 0.5
				col[i] = Color(col[i].r * c.r, col[i].g * c.g, col[i].b * c.b, col[i].a)
				changed = true
			if turned:
				var code := roundi(col[i].a * 255.0)
				if code < 252 and code % 4 != 1:
					col[i].a = (code + (2 if code % 4 == 0 else -2)) / 255.0
		if changed or turned:
			a[Mesh.ARRAY_TEX_UV2] = uv2
			a[Mesh.ARRAY_COLOR] = col
		var m := HeldMesh.new()
		m.arrays = a
		_dyes[key] = m
	return _dyes[key]


## Lets go of the dyed copies (when a region is built).
static func forget_dyes() -> void:
	_hold()
	_dyes.clear()
	_raw.clear()
	_lock.unlock()


## From how low to how high the parts of [param all] reach.
static func _span(all: Dictionary) -> Vector2:
	var s := Vector2(INF, -INF)
	for name : String in all:
		for p : Array in all[name]:
			var y := (p[0] as Transform3D).origin.y
			s = Vector2(minf(s.x, y), maxf(s.y, y))
	return Vector2(s.x - 1.0, s.y + 3.0) if s.x < INF else Vector2.ZERO


## The room a cell's parts are counted to take: the same for all of them, so near and far drawings change places at one distance. (With
## 5 m to spare: the engine's guess at how near a box is can be some metres out, and the walls behind the parts must not hide them.)
static func _cell_box(k: Vector2i, span: Vector2, size := CELL) -> AABB:
	return AABB(Vector3(k.x * size, span.x, k.y * size), Vector3(size, span.y - span.x, size)).grow(5.0)


## A cell's simple parts ([param list] of [name, own colour, place]) as one mesh, all [param old] (below 0: indoors, where no rain runs
## down them): one draw where there were forty (0249, KI-078).
static func _joined(parent: Node3D, node_name: String, list: Array, box: AABB, end: float, old := 0.45, begin := FULL) -> void:
	var mesh := ArrayMesh.new()
	for leafy : bool in [false, true]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var any := false
		for e : Array in list:
			if (String(e[0]).trim_suffix("_far") in LEAFY) == leafy:
				st.append_from(_dyed(e[0], e[1]), 0, e[2])
				any = true
		if any:
			st.set_material(leaf_material() if leafy else part_material())
			st.commit(mesh)
	var mm := MultiMesh.new()   # the parts' shader reads a copy's own colour and age
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	mm.set_instance_color(0, Color.WHITE)
	mm.set_instance_custom_data(0, Color(1.0, 1.0, 1.0, old))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.custom_aabb = box
	mmi.visibility_range_begin = begin
	mmi.visibility_range_end = end
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RangeFade.mark(mmi)
	parent.add_child(mmi)


static func _copies(parent: Node3D, base: String, mesh: Mesh, list: Array, far: float, shadow: bool, from := 0.0, span := Vector2.ZERO, unseen := false, size := CELL) -> void:
	var cells := {}
	for e : Array in list:
		var o := (e[0] as Transform3D).origin
		var k := Vector2i(floori(o.x / size), floori(o.z / size))
		if !cells.has(k):
			cells[k] = []
		cells[k].append(e)
	for k : Vector2i in cells:
		var some : Array = cells[k]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = some.size()
		for i in some.size():
			mm.set_instance_transform(i, some[i][0])
			mm.set_instance_color(i, some[i][1])
			mm.set_instance_custom_data(i, some[i][2])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "%s_%d_%d" % [base, k.x, k.y]
		mmi.multimesh = mm
		if span != Vector2.ZERO:
			mmi.custom_aabb = _cell_box(k, span, size)
		mmi.visibility_range_begin = from
		mmi.visibility_range_end = far
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if unseen else (GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		RangeFade.mark(mmi)
		parent.add_child(mmi)
#endregion
