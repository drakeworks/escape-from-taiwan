class_name T101LiftPlan
## The tower's lift system as data: every shaft, where it is in the core and which floors it serves.
##
## V (published): observatory lifts run 5F -> 89F at 1,010 m/min (16.83 m/s); visitors return from 88F;
##    office zoning is low (9-34), mid (35-58, sky lobby 35/36) and high (59-84, sky lobby 59/60) with
##    shuttles from the ground lobby to the sky lobbies; 61 lifts in total, some double-deck.
## E (estimated / simplified): one representative shaft set per bank (4 locals per zone, 1 shuttle per
##    sky lobby, single-deck instead of double-deck), the exact positions in the 22.5 m core, and the
##    restaurant and upper (89 -> 91 -> 101) lifts. Local banks are stacked in the same shafts, as in
##    real zoned towers: the low bank ends below 35F and the mid bank starts above it.
##
## Core plan: the core is 22.5 m square (V). Shafts sit in a 3 m deep band inside each core face, six
## slots per face; doors open outward onto the floor plate. The middle of the core holds stairs and
## services, and is open at 87F-92F where the tuned mass damper hangs.

const CORE_HALF := T101Spec.CORE_HALF        ## V 11.25
const SHAFT_DEPTH := 3.0                     ## E
const SLOT_WIDTH := 3.2                      ## E (centre spacing 3.4)
const SLOT_OFFSETS := [-8.5, -5.1, -1.7, 1.7, 5.1, 8.5]
const CAB_WIDTH := 2.5                       ## E internal cab width
const CAB_DEPTH := 2.3                       ## E
const CAB_HEIGHT := 2.7                      ## E
const DOOR_WIDTH := 1.2                      ## E clear opening
const DOOR_HEIGHT := 2.3                     ## E

const FACE_SOUTH := 0
const FACE_WEST := 1
const FACE_NORTH := 2
const FACE_EAST := 3

static var _shafts : Array = []
static var _by_id : Dictionary = {}
## The [member T101Spec.playable_only] the cache was built for (WP-138): rebuilt when it changes.
static var _defined_playable := false


## Outward unit normal of core face [param q] (0 south +Z, 1 west -X, 2 north -Z, 3 east +X).
static func face_normal(q: int) -> Vector3:
	return [Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(1, 0, 0)][q]


static func face_tangent(q: int) -> Vector3:
	var n := face_normal(q)
	return Vector3(-n.z, 0, n.x)


## Floors a low/mid/high local serves (skips mechanical floors).
static func _range_stops(a: int, b: int, extra := []) -> Array:
	var s := extra.duplicate()
	for f in range(a, b + 1):
		if !T101Spec.is_mechanical(f) and !s.has(f):
			s.append(f)
	s.sort()
	return s


static func _define() -> void:
	if !_shafts.is_empty() and _defined_playable == T101Spec.playable_only:
		return
	_shafts.clear()
	_by_id.clear()
	_defined_playable = T101Spec.playable_only
	var V := T101Spec
	# id, label, face, slot, stops, speed, accel, style, public
	var defs := [
		["L1", "Low zone 6-33F", FACE_EAST, 0, _range_stops(6, 33, [1]), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["L2", "Low zone 6-33F", FACE_EAST, 1, _range_stops(6, 33, [1]), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["L3", "Low zone 6-33F", FACE_EAST, 2, _range_stops(6, 33, [1]), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["L4", "Low zone 6-33F", FACE_EAST, 3, _range_stops(6, 33, [1]), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["M1", "Mid zone 35-57F", FACE_EAST, 0, _range_stops(35, 57), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["M2", "Mid zone 35-57F", FACE_EAST, 1, _range_stops(35, 57), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["M3", "Mid zone 35-57F", FACE_EAST, 2, _range_stops(35, 57), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["M4", "Mid zone 35-57F", FACE_EAST, 3, _range_stops(35, 57), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["H1", "High zone 59-84F", FACE_EAST, 0, _range_stops(59, 84), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["H2", "High zone 59-84F", FACE_EAST, 1, _range_stops(59, 84), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["H3", "High zone 59-84F", FACE_EAST, 2, _range_stops(59, 84), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["H4", "High zone 59-84F", FACE_EAST, 3, _range_stops(59, 84), V.LOCAL_LIFT_SPEED, 1.2, "office", true],
		["S1", "Shuttle to Sky Lobby 35F", FACE_EAST, 4, [1, 35], V.SHUTTLE_LIFT_SPEED, 1.0, "shuttle", true],
		["S2", "Shuttle to Sky Lobby 59F", FACE_EAST, 5, [1, 59], V.SHUTTLE_LIFT_SPEED, 1.0, "shuttle", true],
		["O1", "Observatory 89F", FACE_SOUTH, 2, [5, 89], V.OBS_LIFT_SPEED, V.OBS_LIFT_ACCEL, "observatory", true],
		["O2", "Observatory exit 88F to 5F", FACE_SOUTH, 3, [5, 88], V.OBS_LIFT_SPEED, V.OBS_LIFT_ACCEL, "observatory", true],
		["R1", "Restaurants 85-86F", FACE_SOUTH, 1, [1, 85, 86], V.SHUTTLE_LIFT_SPEED, 1.0, "restaurant", true],
		["U1", "Upper floors 91F, 101F", -1, -1, [89, 91, 101], 4.0, 1.0, "upper", true],
		["P1", "Mall and parking B5-5F", FACE_WEST, 2, _range_stops(-5, 5), 2.5, 1.0, "mall", true],
		["P2", "Mall and parking B5-5F", FACE_WEST, 3, _range_stops(-5, 5), 2.5, 1.0, "mall", true],
		["F1", "Service lift", FACE_NORTH, 2, _range_stops(-5, 100), 6.0, 1.0, "service", false],
	]
	for d in defs:
		var s := {
			"id": d[0], "label": d[1], "face": d[2], "slot": d[3], "stops": d[4],
			"speed": d[5], "accel": d[6], "style": d[7], "public": d[8],
		}
		if s.face >= 0:
			var n := face_normal(s.face)
			var t := face_tangent(s.face)
			var c : Vector3 = n * (CORE_HALF - SHAFT_DEPTH * 0.5) + t * SLOT_OFFSETS[s.slot]
			s["centre"] = Vector2(c.x, c.z)
			s["door_normal"] = n
			var half := t.abs() * (SLOT_WIDTH * 0.5 + 0.1) + n.abs() * (SHAFT_DEPTH * 0.5)
			s["rect"] = Rect2(c.x - half.x, c.z - half.z, half.x * 2.0, half.z * 2.0)
		else:
			# U1 serves the narrow top section (101F plate is 22 m wide) and must avoid the damper well
			# (+-7.5 m) on 89F-91F, so it sits off the core grid north-west of the well, door facing west (E).
			s["centre"] = Vector2(-5.1, -9.15)
			s["door_normal"] = Vector3(-1, 0, 0)
			s["rect"] = Rect2(-6.8, -10.5, 3.4, 2.7)
			s["cab_width"] = 2.1   # 2.3 m clear between its walls across the door (WP-195)
		s["bottom"] = (s.stops as Array).min()
		s["top"] = (s.stops as Array).max()
		# WP-138: only playable storeys keep a landing (the hoistway keeps its full height). A public lift
		# left with fewer than two stops is out of service: no cab, no landing doors anywhere.
		var kept := (s.stops as Array).filter(func(f): return T101Spec.is_playable(f))
		if kept.size() < 2:
			kept = []
			if s.public:
				s["sealed"] = true
			s.public = false
		s.stops = kept
		_shafts.append(s)
		_by_id[s.id] = s


static func shafts() -> Array:
	_define()
	return _shafts


static func shaft(id: String) -> Dictionary:
	_define()
	return _by_id.get(id, {})


## Shafts whose hoistway passes floor [param f] (including the pit/overrun storeys at the ends).
static func shafts_through(f: int) -> Array:
	var out := []
	for s in shafts():
		if f >= s.bottom and f <= s.top:
			out.append(s)
	return out


## Shafts with a landing door on floor [param f].
static func shafts_stopping_at(f: int) -> Array:
	var out := []
	for s in shafts():
		if (s.stops as Array).has(f):
			out.append(s)
	return out


## Rect (XZ) occupied by slot [param slot] of face [param face] (hoistway including walls).
static func slot_rect(face: int, slot: int) -> Rect2:
	var n := face_normal(face)
	var t := face_tangent(face)
	var c : Vector3 = n * (CORE_HALF - SHAFT_DEPTH * 0.5) + t * SLOT_OFFSETS[slot]
	var half := (t.abs() * (SLOT_WIDTH * 0.5 + 0.1) + n.abs() * (SHAFT_DEPTH * 0.5))
	return Rect2(c.x - half.x, c.z - half.z, half.x * 2.0, half.z * 2.0)


static func shaft_rect(s: Dictionary) -> Rect2:
	return s.rect


## World position of the landing door centre (at floor level) for shaft [param s] on floor [param f].
static func door_position(s: Dictionary, f: int) -> Vector3:
	var c : Vector2 = s.centre
	var n : Vector3 = s.door_normal
	var r : Rect2 = s.rect
	var half_extent := (r.size.x if absf(n.x) > 0.5 else r.size.y) * 0.5
	return Vector3(c.x, T101Spec.elevation(f), c.y) + n * (half_extent + 0.1)


## Cab floor height when stopped at floor [param f].
static func stop_height(f: int) -> float:
	return T101Spec.elevation(f)


## Hoistway rects (XZ) passing floor [param f] (slab holes).
static func occupied_rects(f: int) -> Array:
	var out := []
	for s in shafts_through(f):
		out.append(s.rect)
	return out


## Core grid slots occupied at floor [param f] (for core walls and service doors).
static func occupied_slots(f: int) -> Array:
	var out := []
	for s in shafts_through(f):
		if s.face < 0:
			continue
		var key := Vector2i(s.face, s.slot)
		if !out.has(key):
			out.append(key)
	return out
