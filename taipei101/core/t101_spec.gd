class_name T101Spec
## Single source of truth for Taipei 101 dimensions, levels and zoning.
##
## Coordinate system (whole level): metres, origin = centre of the tower at the 1F finished floor level.
## +X = east, -Z = north (Godot forward), +Y = up.
##
## Each value is tagged V (verified, public source - see taipei101/docs/REFERENCE.md) or
## E (estimated reconstruction). Everything else in the level derives its geometry from here, so
## exterior shell, floor plates, lifts and streaming always agree.

# --------------------------------------------------------------------------- heights (V unless noted)
const HEIGHT_TIP := 509.2            ## V tip of spire
const HEIGHT_ARCHITECTURAL := 508.0  ## V architectural top
const HEIGHT_ROOF := 449.2           ## V roof
const HEIGHT_TOP_FLOOR := 438.0      ## V 101F level
const HEIGHT_OBSERVATORY := 382.0    ## V 89F indoor observatory level (sources: 382 m)
const HEIGHT_91F := 391.8            ## V outdoor observatory level
const SKYLINE_460_DECK := 451.0      ## E roof terrace "460 m above sea level" ~ roof + 1.8 m

const TYPICAL_STOREY := 4.2          ## V typical storey height
const RETAIL_STOREY := 6.3           ## V retail / podium storey height
const PARKING_STOREY := 3.6          ## E basement parking storey

# --------------------------------------------------------------------------- plan (E derived from V angles)
const CORE_HALF := 11.25             ## V 22.5 m square core
const MEGACOLUMN_SPACING := 22.5     ## V two megacolumns per face, 22.5 m apart
const MODULE_HALF_BOTTOM := 22.95    ## V footprint 45.9 x 45.9 m at module base
const MODULE_FLARE_DEG := 7.0        ## V module facades lean outward 7 degrees
const BASE_SLOPE_DEG := 5.0          ## V lower 25 storeys slope inward nearly 5 degrees
const TOP_SECTION_HALF := 12.6       ## E floors 91-101 ("much smaller in plan")
const SPIRE_BASE_RADIUS := 3.2       ## E

const MODULE_COUNT := 8              ## V eight modules of eight storeys
const FIRST_MODULE_FLOOR := 27       ## V-derived (25-26 storey base, modules rise to level 90)
const FLOORS_PER_MODULE := 8         ## V

const LOWEST_FLOOR := -5             ## B5
const HIGHEST_FLOOR := 101
const SKYLINE_FLOOR := 102           ## "101RF" Skyline 460 roof terrace

# --------------------------------------------------------------------------- floor uses (V from published floor guide)
const ZONE_PARKING := "parking"
const ZONE_MALL := "mall"
const ZONE_LOBBY := "lobby"
const ZONE_OFFICE_LOW := "office_low"
const ZONE_OFFICE_MID := "office_mid"
const ZONE_OFFICE_HIGH := "office_high"
const ZONE_SKY_LOBBY := "sky_lobby"
const ZONE_CONFERENCE := "conference"
const ZONE_MECHANICAL := "mechanical"
const ZONE_RESTAURANT := "restaurant"
const ZONE_OBSERVATORY := "observatory"
const ZONE_COMMUNICATIONS := "communications"

static var _elevation_cache : Dictionary = {}

## WP-138: the storeys the game's Taipei 101 keeps playable (B3-B1 parking, the B1-5F mall and the
## tower's podium storeys, the lobby, the 33F offices and 35F Sky Lobby, the 88-89F observatory, the 91F
## deck, 101F and the Skyline 460 roof; 34F is a plant floor with no way in). Everything else is sealed:
## never built, no lift stops there, the fire-stair doors to it are welded shut. Set by [TaipeiRegion];
## the standalone showcase keeps all floors.
const PLAYABLE_FLOORS := [-3, -2, -1, 1, 2, 3, 4, 5, 33, 35, 88, 89, 91, 101, 102]
static var playable_only := false

## Full-height walls and columns stop this far below the next floor's top (WP-140): they end inside its
## slab instead of in the plane of its floor, where their tops flickered through the floor finish.
const STOREY_TOP_GAP := 0.03


## Floor numbering: B5..B1 = -5..-1, 1..101, 102 = 101RF (Skyline 460). There is no floor 0.
static func is_valid_floor(f: int) -> bool:
	return f != 0 and f >= LOWEST_FLOOR and f <= SKYLINE_FLOOR


## True when floor [param f] can be built and visited ([member playable_only] limits it to
## [constant PLAYABLE_FLOORS]).
static func is_playable(f: int) -> bool:
	return is_valid_floor(f) and (!playable_only or PLAYABLE_FLOORS.has(f))


static func floor_label(f: int) -> String:
	if f < 0:
		return "B%d" % -f
	if f == SKYLINE_FLOOR:
		return "101RF"
	return "%dF" % f


## Storey height of floor [param f] (floor to floor).
static func storey_height(f: int) -> float:
	if f == -1:
		return RETAIL_STOREY                 # B1 mall level (E)
	if f < -1:
		return PARKING_STOREY                # E
	if f <= 5:
		return RETAIL_STOREY                 # V retail floors 6.3 m
	if f <= 88:
		if is_mechanical(f):
			return TYPICAL_STOREY + 1.9 / 7.0  # E: absorbs the gap so 89F lands on 382 m
		return TYPICAL_STOREY
	if f <= 90:
		return (HEIGHT_91F - HEIGHT_OBSERVATORY) / 2.0   # 4.9 m, fits 89F 382 m and 91F 391.8 m (V anchors)
	if f <= 100:
		return (HEIGHT_TOP_FLOOR - HEIGHT_91F) / 10.0     # 4.62 m, fits 101F 438 m (V anchor)
	if f == 101:
		return HEIGHT_ROOF - HEIGHT_TOP_FLOOR             # 11.2 m to the roof (V)
	return 3.0


## Finished floor level (metres) of floor [param f].
static func elevation(f: int) -> float:
	if _elevation_cache.has(f):
		return _elevation_cache[f]
	var y := 0.0
	if f == SKYLINE_FLOOR:
		y = SKYLINE_460_DECK
	elif f > 0:
		for i in range(1, f):
			y += storey_height(i)
	else:
		for i in range(-1, f - 1, -1):
			y -= storey_height(i)
	_elevation_cache[f] = y
	return y


## Floor whose storey contains height [param y] (clamped).
static func floor_at_height(y: float) -> int:
	if y < 0.0:
		for f in range(-1, LOWEST_FLOOR - 1, -1):
			if y >= elevation(f):
				return f
		return LOWEST_FLOOR
	for f in range(1, HIGHEST_FLOOR + 1):
		if y < elevation(f) + storey_height(f):
			return f
	return HIGHEST_FLOOR


static func module_of_floor(f: int) -> int:
	## 0 = base (1-26), 1..8 = modules, 9 = top section (91+), -1 = basement
	if f < 1:
		return -1
	if f < FIRST_MODULE_FLOOR:
		return 0
	if f <= FIRST_MODULE_FLOOR + MODULE_COUNT * FLOORS_PER_MODULE - 1:
		return 1 + (f - FIRST_MODULE_FLOOR) / FLOORS_PER_MODULE
	return 9


static func module_bottom_floor(m: int) -> int:
	return FIRST_MODULE_FLOOR + (m - 1) * FLOORS_PER_MODULE


static func module_top_floor(m: int) -> int:
	return module_bottom_floor(m) + FLOORS_PER_MODULE - 1


## Mechanical floor at the top of each module (V: "every eight floors", "top of each module").
static func is_mechanical(f: int) -> bool:
	var m := module_of_floor(f)
	return m >= 1 and m <= 8 and f == module_top_floor(m) and f != 90


## Half-width of the tower's outer plan at height [param y] (excluding corner notches).
static func half_width_at(y: float) -> float:
	var base_top := elevation(FIRST_MODULE_FLOOR)
	if y <= base_top:
		var t := tan(deg_to_rad(BASE_SLOPE_DEG))
		return MODULE_HALF_BOTTOM + (base_top - y) * t
	var top_start := elevation(91)
	if y >= elevation(101):
		return TOP_SECTION_HALF - 1.6        # E: 101F crown storey is narrower (matches the exterior)
	if y >= elevation(96):
		return TOP_SECTION_HALF - 0.9        # E: setback at 96F
	if y < top_start:
		var f := floor_at_height(y)
		var m := module_of_floor(f)
		var y0 := elevation(module_bottom_floor(m))
		return MODULE_HALF_BOTTOM + (y - y0) * tan(deg_to_rad(MODULE_FLARE_DEG))
	return TOP_SECTION_HALF


## Half-width at ground level (E, from the 5 degree slope and module footprint).
static func base_half_width() -> float:
	return half_width_at(0.0)


## Outer half-width of a floor plate measured at its floor level.
static func floor_half_width(f: int) -> float:
	if f < 1:
		return base_half_width()
	return half_width_at(elevation(f) + 0.01)


## Zone (use) of each floor. V: published floor guide; E where stated.
static func zone_of(f: int) -> String:
	if f <= -2:
		return ZONE_PARKING
	if f == -1:
		return ZONE_MALL
	if f == 1:
		return ZONE_LOBBY
	if f <= 5:
		return ZONE_MALL           # tower floors 2-5 connect to the mall; 5F observatory entrance (V)
	if f <= 8:
		return ZONE_OFFICE_LOW     # E: brief places offices from 7F; 6F treated as office/support
	if is_mechanical(f):
		return ZONE_MECHANICAL
	if f <= 34:
		return ZONE_OFFICE_LOW
	if f == 35:
		return ZONE_SKY_LOBBY
	if f == 36:
		return ZONE_CONFERENCE
	if f <= 58:
		return ZONE_OFFICE_MID
	if f == 59 or f == 60:
		return ZONE_SKY_LOBBY
	if f <= 84:
		return ZONE_OFFICE_HIGH
	if f <= 86:
		return ZONE_RESTAURANT
	if f == 87:
		return ZONE_MECHANICAL     # E: damper level / restricted
	if f <= 89:
		return ZONE_OBSERVATORY
	if f == 90:
		return ZONE_MECHANICAL     # E
	if f == 91:
		return ZONE_OBSERVATORY
	if f <= 100:
		return ZONE_COMMUNICATIONS
	return ZONE_OBSERVATORY        # 101 and 101RF


## Floors the public (the player) may enter.
static func is_public(f: int) -> bool:
	var z := zone_of(f)
	return z != ZONE_MECHANICAL and z != ZONE_COMMUNICATIONS


# --------------------------------------------------------------------------- tuned mass damper (V)
const TMD_DIAMETER := 5.5            ## V
const TMD_MASS_TONNES := 660.0       ## V
const TMD_PLATES := 41               ## V 41 layers ~12.5 cm
const TMD_CABLES := 92               ## V (in 8 groups - E grouping)
const TMD_CABLE_LENGTH := 42.0       ## V
const TMD_TOP_FLOOR := 92            ## V suspended from 92F
const TMD_BOTTOM_FLOOR := 87         ## V hangs down to 87F
const TMD_MAX_SWING := 1.5           ## V maximum design excursion


static func tmd_centre_height() -> float:
	# E: sphere centre roughly at the 88F/89F viewing level (visitors look at it from 88-89)
	return elevation(88) + 2.4


# --------------------------------------------------------------------------- lifts (V speeds, E layout)
const OBS_LIFT_SPEED := 16.83        ## V 1,010 m/min
const OBS_LIFT_ACCEL := 1.1          ## E acceleration chosen so 5F->89F takes ~37 s (V) at 16.83 m/s
const SHUTTLE_LIFT_SPEED := 10.0     ## E double-deck shuttles
const LOCAL_LIFT_SPEED := 6.0        ## E local banks
