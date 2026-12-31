class_name HomeKit
extends RoomKit
## Fits out Taiwanese flats (WP-204): the parts of tools/assets/street/modules_home.py on the plan the flats of Xinyi South share (WP-034,
## WP-035). Places are given in a flat's own metres: u from the stair core outwards, v from the front of the house backwards.

## What the player bumps into: [size (along the wall, up, out of it), how far its middle is from the origin, out of the wall].
const SOLID := {"kitchen_run": [Vector3(2.42, 0.90, 0.60), 0.30], "table_home": [Vector3(0.92, 0.75, 0.92), 0.0], "toilet": [Vector3(0.42, 0.80, 0.64), 0.32], "basin": [Vector3(0.48, 0.86, 0.46), 0.23],
	"shoe_cabinet": [Vector3(1.04, 0.99, 0.38), 0.0], "sofa_home": [Vector3(2.10, 0.45, 0.72), 0.02], "tea_table": [Vector3(1.10, 0.41, 0.60), 0.0], "tv_home": [Vector3(1.64, 0.49, 0.42), 0.0],
	"bed_home": [Vector3(1.54, 0.52, 2.0), 0.0], "bed_floor": [Vector3(1.40, 0.22, 1.9), 0.0], "boxes_home": [Vector3(2.2, 0.62, 0.48), 0.0], "water_jugs": [Vector3(1.16, 0.46, 0.46), -0.05],
	"chair_garden": [Vector3(0.52, 0.44, 0.50), 0.0], "workbench_home": [Vector3(1.42, 0.91, 0.60), 0.0], "washer_home": [Vector3(0.60, 0.94, 0.58), 0.0], "fan_floor": [Vector3(0.36, 1.1, 0.36), 0.0],
	"bookcase": [Vector3(1.5, 2.2, 0.4), 0.0], "pots_row": [Vector3(2.1, 0.45, 0.36), 0.0], "crates": [Vector3(1.2, 0.85, 0.45), 0.0], "chair_wood": [Vector3(0.42, 0.46, 0.42), 0.0]}
const PAINTS := ["indoor_home", "indoor_home_green", "indoor_home_white", "indoor_home_pink", "indoor_home_blue"]
const CUPBOARDS := [Color(0.60, 0.66, 0.56), Color(0.74, 0.70, 0.60), Color(0.42, 0.52, 0.56), Color(0.66, 0.52, 0.38), Color(0.70, 0.70, 0.68)]
const CUSHIONS := [Color(0.47, 0.28, 0.20), Color(0.30, 0.38, 0.34), Color(0.52, 0.42, 0.26), Color(0.32, 0.34, 0.44), Color(0.50, 0.24, 0.24)]
const QUILTS := [Color(0.40, 0.48, 0.58), Color(0.66, 0.44, 0.44), Color(0.52, 0.56, 0.40), Color(0.62, 0.56, 0.44), Color(0.46, 0.40, 0.54)]
const CURTAINS := [Color(0.60, 0.52, 0.38), Color(0.44, 0.52, 0.50), Color(0.62, 0.46, 0.40), Color(0.48, 0.50, 0.56), Color(0.66, 0.60, 0.48)]
## Where one can sit down in a hurry (a large iced milk tea: WP-215).
static var toilets : Array[Vector3] = []
const DOORS := [Color(0.42, 0.30, 0.24), Color(0.34, 0.40, 0.42), Color(0.46, 0.38, 0.28), Color(0.36, 0.22, 0.18), Color(0.44, 0.46, 0.44)]

## The flat being fitted out.
var origin := Vector3.ZERO      # u 0, v 0 on its floor
var sx := 1.0                   # which way u runs along x
var wide := 12.0
var deep := 11.75
var high := 2.75
var paint := "indoor_home"
var pick_ := 0                  # which of the colours above


## The surfaces of homes: painted walls ([param kits]' "plaster"), a stairwell's ("plaster_dirty": green below), tiles, planks.
static func clothe(kits: Array, floor_y: float, storey: float, ground_y: float) -> void:
	for k : MeshKit in kits:
		k.set_material("plaster", StreetKit.wall_material("indoor_home", floor_y, storey, ground_y))
		k.set_material("plaster_dirty", StreetKit.wall_material("indoor_floors", floor_y, storey, ground_y))
		for p : String in PAINTS:
			k.set_material(p, StreetKit.wall_material(p, floor_y, storey, ground_y))
		k.set_material("wall_tile", StreetKit.wall_material("indoor_tile_home", floor_y, storey, ground_y))
		k.set_material("wood_floor", StreetKit.boards(Color(0.66, 0.50, 0.34), 1.7))
		k.set_material("tile", StreetKit.room_tiles(Color(0.60, 0.59, 0.54), 0.2, Color(0.40, 0.39, 0.355), 0.35, 0.7))
		k.set_material("tile_dark", StreetKit.room_tiles(Color(0.44, 0.22, 0.15), 0.2, Color(0.30, 0.25, 0.215), 0.6, 0.3, 0.008))
		k.set_material("tile_living", StreetKit.room_tiles(Color(0.64, 0.59, 0.50), 0.6, Color(0.42, 0.385, 0.32), 0.30, 0.9))


func _init(furn_: MeshKit, deco_: MeshKit, seed_ := 1) -> void:
	super(StreetKit.new(furn_, seed_), furn_, deco_)
	frame_key = "rail_wood"


## Starts on a flat [param w] wide whose floor begins at [param at]; [param which] picks its colours.
func begin(at: Vector3, side: float, w: float, d: float, h: float, which: int) -> void:
	origin = at
	sx = side
	wide = w
	deep = d
	high = h
	pick_ = which
	paint = PAINTS[which % PAINTS.size()]


## Frames, linings and skirtings belong in the walls: the layout test (box_log) is about furniture.
func _trim(key: String, center: Vector3, size: Vector3, b := Basis.IDENTITY) -> void:
	var was := deco.log_boxes
	deco.log_boxes = false
	deco.box(key, center, size, b)
	deco.log_boxes = was


func frame(along: bool, fixed: float, a: float, b: float, y0: float, high_: float, t: float) -> void:
	var was := deco.log_boxes
	deco.log_boxes = false
	super.frame(along, fixed, a, b, y0, high_, t)
	deco.log_boxes = was


func at_(u: float, v: float, y := 0.0) -> Vector3:
	return origin + Vector3(sx * u, y, v)


## The part [param what] at (u, v), its front towards [param face] (du, dv).
func thing(what: String, u: float, v: float, face: Vector2, y := 0.0, own := Color.WHITE, solid := true, size := 1.0) -> void:
	var b := Basis(Vector3.UP, atan2(face.x * sx, face.y))
	var at := at_(u, v, y if y != 0.0 else 0.012)   # on the floor's finish
	if what == "toilet" and !toilets.has(at):
		toilets.append(at)
	street.part(what, Transform3D(b.scaled(Vector3.ONE * size), at), own, -0.2)
	if solid and SOLID.has(what):
		var s : Vector3 = SOLID[what][0]
		furn.solid_box("wood", at + b * Vector3(0, s.y * 0.5, float(SOLID[what][1])), s, b)
	elif solid and TAKES.has(what):   # an office's or a hospital's things (RoomKit)
		var t : Vector3 = TAKES[what]
		furn.solid_box("wood", at + b * Vector3(0, t.y * 0.5, 0), t, b)


## The flat's inner walls ([u0, v0, u1, v1, doorways]) in its paint, each doorway with a wooden frame.
func partitions(shell: MeshKit, walls: Array, y1: float) -> void:
	for w : Array in walls:
		var a := at_(w[0], w[1])
		var b := at_(w[2], w[3])
		wall(shell, paint, Vector2(a.x, a.z), Vector2(b.x, b.z), origin.y, y1, 0.12, w[4])


## An inner door standing open against the wall: hinged at (u, v), lying along [param way].
func leaf(u: float, v: float, way: Vector2, wide_ := 0.86) -> void:
	var x := Vector3(way.x * sx, 0, way.y).normalized()
	street.part("door_wood", Transform3D(Basis(x * (wide_ / 0.9), Vector3.UP * 0.985, x.cross(Vector3.UP)), at_(u, v, 0.012)), Color.WHITE, -0.25)


## A thin facing of [param key] on a wall from (u0, v0) to (u1, v1), [param off] metres out of its plane towards [param n].
func facing(key: String, u0: float, v0: float, u1: float, v1: float, y0: float, y1: float, n: Vector2, off := 0.006) -> void:
	var a := at_(u0, v0, y0) + Vector3(n.x * sx, 0, n.y) * off
	var b := at_(u1, v1, y1) + Vector3(n.x * sx, 0, n.y) * off
	var size := (b - a).abs()
	_trim(key, (a + b) * 0.5, Vector3(maxf(size.x, 0.008), size.y, maxf(size.z, 0.008)))


## A floor or ceiling from (u0, v0) to (u1, v1).
func plate(key: String, u0: float, v0: float, u1: float, v1: float, y := 0.0) -> void:
	_trim(key, at_((u0 + u1) * 0.5, (v0 + v1) * 0.5, y + 0.006), Vector3(absf(u1 - u0), 0.012, absf(v1 - v0)))


func lamp(u: float, v: float) -> void:
	street.part("lamp_room", Transform3D(Basis.IDENTITY, at_(u, v, high - 0.012)), Color.WHITE, -0.25)


## The hall (u 0..3.2, v 0..3) and the kitchen behind it (to v 6.6).
func hall_and_kitchen() -> void:
	plate("tile", 0.0, 0.0, 3.2, deep)
	plate(paint, 0.0, 0.0, 3.2, deep, high - 0.012)
	thing("shoe_cabinet", 0.2, 2.15, Vector2(1, 0), 0.0, CUPBOARDS[(pick_ + 3) % CUPBOARDS.size()])
	thing("switch_wall", 0.01, 1.42, Vector2(1, 0))
	thing("calendar", 2.62, 2.93, Vector2(0, -1), 1.62)
	lamp(1.6, 1.5)
	lamp(1.75, 4.8)
	facing("wall_tile", 0.0, 3.06, 0.0, 6.54, 0.0, high, Vector2(1, 0))
	thing("kitchen_run", 0.012, 4.45, Vector2(1, 0), 0.0, CUPBOARDS[pick_ % CUPBOARDS.size()])
	thing("table_home", 1.72, 4.8, Vector2(1, 0) if pick_ % 2 == 0 else Vector2(0, 1))
	thing("switch_wall", 3.13, 3.55, Vector2(-1, 0))


## The bathroom (v 6.6..9): white tiles to the ceiling's height of a hand; [param mirror]: false where a cabinet hangs over the basin.
func bathroom(mirror := true) -> void:
	for w : Array in [[0.0, 6.66, 0.0, 8.94, Vector2(1, 0)], [0.0, 8.94, 3.14, 8.94, Vector2(0, -1)], [3.14, 6.66, 3.14, 8.94, Vector2(-1, 0)], [0.0, 6.66, 1.06, 6.66, Vector2(0, 1)], [1.94, 6.66, 3.14, 6.66, Vector2(0, 1)]]:
		facing("wall_tile", w[0], w[1], w[2], w[3], 0.0, 2.2, w[4])
	thing("toilet", 0.012, 8.35, Vector2(1, 0))
	thing("basin", 0.012, 7.15, Vector2(1, 0))
	if mirror:
		thing("mirror_bath", 0.012, 7.15, Vector2(1, 0))
	thing("towel_rail", 0.012, 7.76, Vector2(1, 0), 0.0, QUILTS[(pick_ + 1) % QUILTS.size()])
	thing("shower", 2.42, 8.928, Vector2(0, -1))
	for e : Array in [[1.85, 7.9, 1.85, 8.94], [1.85, 7.9, 3.14, 7.9]]:   # the wet corner's kerb
		var a := at_(e[0], e[1], 0.03)
		var b := at_(e[2], e[3], 0.03)
		_trim("wall_tile", (a + b) * 0.5, Vector3(absf(b.x - a.x) + 0.05, 0.06, absf(b.z - a.z) + 0.05))
	lamp(1.6, 7.8)
	leaf(1.94, 6.70, Vector2(1, 0), 0.78)


## The storage room (v 9 to the back).
func storage() -> void:
	thing("boxes_home", 1.62, deep - 0.38, Vector2(0, -1))
	thing("water_jugs", 0.78, 9.42, Vector2(0, 1))


## The living room (v 1.4..6) with its sofa at [param lc] before the wall of the bedrooms.
func living(lc: float, mid: float) -> void:
	plate("tile_living", 3.2, 1.4, wide, 6.0)
	plate(paint, 3.2, 1.4, wide, deep, high - 0.012)
	thing("sofa_home", lc, 5.46, Vector2(0, -1), 0.0, CUSHIONS[pick_ % CUSHIONS.size()])
	thing("tea_table", lc, 4.05, Vector2(0, -1))
	thing("switch_wall", 3.28, 5.52, Vector2(1, 0))
	thing("ac_room", wide - 0.02, 3.3, Vector2(-1, 0), 2.32)
	lamp(lc, 3.6)
	var alcove := (mid + 1.8 + wide) * 0.5   # between the second bedroom's door and the outer wall
	thing("shrine_home", alcove, 5.93, Vector2(0, -1))


func bedrooms(mid: float) -> void:
	plate("wood_floor", 3.2, 6.0, wide, deep)
	leaf(4.92, 6.09, Vector2(1, 0))
	leaf(mid + 1.72, 6.09, Vector2(1, 0))
	leaf(3.29, 10.42, Vector2(0, 1), 0.78)
	lamp(3.2 + (mid - 3.2) * 0.5, 8.6)
	lamp(mid + (wide - mid) * 0.5, 8.6)
	thing("switch_wall", mid - 0.07, 6.5, Vector2(-1, 0))


## The outer walls and the stair's wall from inside, in the flat's paint: [param door] is where the front door is (v from, to);
## [param north] false: the front wall is seen to elsewhere (a balcony's opening is in it).
func linings(north := true, door := Vector2(0.25, 1.25)) -> void:
	facing(paint, 0.0, 0.0, 0.0, door.x, 0.0, high, Vector2(1, 0), 0.004)
	facing(paint, 0.0, door.y, 0.0, 3.0, 0.0, high, Vector2(1, 0), 0.004)
	facing(paint, 0.0, door.x, 0.0, door.y, 2.1, high, Vector2(1, 0), 0.004)
	facing(paint, 0.0, 9.0, 0.0, deep, 0.0, high, Vector2(1, 0), 0.004)
	facing(paint, 0.0, deep, wide, deep, 0.0, high, Vector2(0, -1), 0.004)
	facing(paint, wide, 0.0, wide, deep, 0.0, high, Vector2(-1, 0), 0.004)
	if north:
		facing(paint, 0.0, 0.0, wide, 0.0, 0.0, high, Vector2(0, 1), 0.004)
	var c := at_(-0.1, (door.x + door.y) * 0.5)
	frame(false, c.x, c.z - (door.y - door.x) * 0.5, c.z + (door.y - door.x) * 0.5, origin.y, 2.1, 0.2)


## A window in an outer wall, seen from inside: the pale pane [param center] ([param w] x [param h]; [param thin_x]: in a wall along z), looking in
## to [param n], in its aluminium frame, curtains before it when [param curtained].
func window(shell: MeshKit, center: Vector3, thin_x: bool, n: Vector3, curtained := true, w := 1.4, h := 1.3) -> void:
	var run := InteriorKit.pane(deco, shell, "window", center, Vector3(0.01, h, w) if thin_x else Vector3(w, h, 0.01))
	if run == Vector2.ZERO:
		return
	var c := center
	if thin_x:
		c.z = (run.x + run.y) * 0.5
	else:
		c.x = (run.x + run.y) * 0.5
	var b := Basis(Vector3.UP, atan2(n.x, n.z))
	var foot := c - Vector3(0, h * 0.5, 0)
	street.part("win_frame", Transform3D(b * Basis.from_scale(Vector3((run.y - run.x) / 2.0, h / 1.6, 0.35)), foot + n * 0.02), Color.WHITE, -0.2)
	if curtained and run.y - run.x > 1.2:
		street.part("curtains_home", Transform3D(b, foot + n * 0.0), CURTAINS[pick_ % CURTAINS.size()], -0.2)


## The flat is done: draws its things under [param parent]. [param lights]: shown with the full drawing only.
func finish(parent: Node3D, base: String, lights: Array[Node3D] = []) -> RoomSet:
	var set_ := RoomSet.new()
	set_.name = base
	var a := at_(0.0, 0.0)
	var b := at_(wide, deep, high)
	set_.rect = Rect2(minf(a.x, b.x), a.z, absf(b.x - a.x), deep)
	set_.from_y = a.y
	set_.to_y = b.y
	parent.add_child(set_)
	var drawn := street.build_rooms(set_, "Things")
	set_.full.append(drawn[0])
	set_.full.append_array(lights)
	set_.simple.append(drawn[1])
	return set_


## Things of a stairwell or lobby (their transforms are their own): drawn as one set in [param r], [param y0] to [param y1].
func finish_hall(parent: Node3D, base: String, r: Rect2, y0: float, y1: float) -> RoomSet:
	origin = Vector3(r.position.x, y0, r.position.y)
	sx = 1.0
	wide = r.size.x
	deep = r.size.y
	high = y1 - y0
	return finish(parent, base)


## A shut-up neighbour's door on a wall (its middle at the floor, [param n] out of the wall): the leaf, its frame, planks nailed across.
func boarded_door(at: Vector3, n: Vector3, own: Color) -> void:
	var b := Basis(Vector3.UP, atan2(n.x, n.z))
	street.part("door_steel", Transform3D(b, at + b * Vector3(-0.5, 0, 0.0)), own, -0.35)
	for s : Array in [[Vector3(-0.53, 1.07, 0.0), Vector3(0.07, 2.14, 0.09)], [Vector3(0.53, 1.07, 0.0), Vector3(0.07, 2.14, 0.09)], [Vector3(0, 2.14, 0.0), Vector3(1.13, 0.07, 0.09)]]:
		_trim("rail_wood", at + b * (s[0] as Vector3), s[1], b)
	for i in 3:
		_trim("plank", at + b * Vector3(0.03 * (i - 1), 0.62 + i * 0.6, 0.062), Vector3(1.32, 0.14, 0.024), b * Basis(Vector3.BACK, [0.05, -0.07, 0.03][i]))


## Hangs a modelled leaf (door_steel, door_wood) in a door of InteriorKit.door, [param w] x [param h].
static func hang_door(door: Node3D, w: float, h: float, own: Color, part_name := "door_steel") -> void:
	for c in door.get_children():
		if c is MeshInstance3D:
			door.remove_child(c)
			c.queue_free()
	var m := StreetKit.single(part_name, own, -0.3)
	m.name = "Leaf"
	m.transform = Transform3D(Basis(Vector3(0, 0, w - 0.03) / (0.9 if part_name == "door_wood" else 1.0), Vector3.UP * ((h - 0.02) / 2.1), Vector3(-1, 0, 0)), Vector3(0, 0.01, 0.015))
	door.add_child(m)


## A house of one room: its walls lined and painted, tiles on the floor, a lamp; and [param things] in it. [param at]: the corner of the house on
## the left of who comes in, its floor's height, z going in; [param w] wide, [param d] deep over walls 0.2 m thick, [param h] high; [param door]:
## from, to (u) and its head (m). [param things]: [part, u, v, the way it faces (du, dv), its colour or null, how high it hangs (left out: it stands)].
static func one_room(street_: StreetKit, furn_: MeshKit, deco_: MeshKit, at: Transform3D, w: float, d: float, h: float, door: Vector3, which: int, things: Array) -> void:
	var y := at.origin.y
	var a := at * Vector3(0.2, 0, 0.2)
	var b := at * Vector3(w - 0.2, 0, d - 0.2)
	var room := Rect2(minf(a.x, b.x), minf(a.z, b.z), absf(b.x - a.x), absf(b.z - a.z))
	var coat := "one_room_%d_%d" % [which, int(y)]
	deco_.set_material(coat, StreetKit.wall_material(PAINTS[which % PAINTS.size()], y + h, h, y))
	deco_.set_material("one_room_floor", StreetKit.room_tiles(Color(0.44, 0.27, 0.20), 0.3, Color(0.27, 0.22, 0.19), 0.7, 0.35))
	var x0 := (at * Vector3(door.x, 0, 0)).x
	var x1 := (at * Vector3(door.y, 0, 0)).x
	StreetKit.line_room(deco_, coat, room, y, y + h, [["n" if at.basis.z.z > 0.0 else "s", minf(x0, x1), maxf(x0, x1), y, y + door.z]])
	var c := room.get_center()
	deco_.box("one_room_floor", Vector3(c.x, y + 0.01, c.y), Vector3(room.size.x, 0.02, room.size.y))
	deco_.box(coat, Vector3(c.x, y + h - 0.006, c.y), Vector3(room.size.x, 0.012, room.size.y))
	street_.part("lamp_room", Transform3D(Basis.IDENTITY, Vector3(c.x, y + h - 0.015, c.y)), Color.WHITE, -0.35)
	for t : Array in things:
		var turn := at.basis * Basis(Vector3.UP, atan2((t[3] as Vector2).x, (t[3] as Vector2).y))
		var p := at * Vector3(t[1], float(t[5]) if t.size() > 5 else 0.02, t[2])
		street_.part(t[0], Transform3D(turn, p), t[4] if t[4] != null else Color.WHITE, -0.35)
		if t.size() <= 5 and SOLID.has(t[0]):
			var s : Vector3 = SOLID[t[0]][0]
			furn_.solid_box("concrete", p + turn * Vector3(0, s.y * 0.5, float(SOLID[t[0]][1])), s, turn)
