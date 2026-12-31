class_name LinHouse
extends Node3D
## WP-215 (side_rice): the lane behind the airport's fence, and in it the one house with its kitchen lit: Grandma Lin's, on the ground floor. A panel of the
## fence has been folded back for years; everybody in the lane goes through there.
## - The hall with everybody's shoes, a stand full of umbrellas; the front room with one round table; the kitchen, whose window looks at the lane.
## - Three houses of four storeys, only their fronts but for hers; bicycles, plants, gas bottles.

const G := 0.0
const LANE := Rect2(128.0, 28.2, 92.0, 5.8)            # between the fence and the houses
const GAP := Vector2(150.0, 153.4)                     # in the fence (x)
const HOUSE := Rect2(160.0, 34.0, 20.0, 12.0)
const GF := 3.4
const TOP := 13.2
const T := 0.2
const HALL := Rect2(160.4, 34.2, 4.2, 4.4)
const ROOM := Rect2(164.8, 34.2, 9.2, 8.6)
const KITCHEN := Rect2(174.2, 34.2, 5.4, 5.6)
const DOOR := Vector2(161.4, 163.0)                    # on the lane (x)
const IN := Vector2(35.3, 37.0)                        # hall to room (z)
const ARCH := Vector2(35.6, 37.2)                      # room to kitchen (z)
const WINDOW_K := Vector2(175.6, 178.0)                # the kitchen's, on the lane
const WINDOW_R := Vector2(167.4, 170.6)
const TABLE := Vector3(169.4, 0.03, 38.7)
const STAND := Vector3(160.75, 0.02, 37.9)             # umbrellas
const STOVE := Vector3(176.6, 0.02, 38.6)
const DETAIL_RANGE := 110.0

var nav_root : Node3D
var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var street : StreetKit
var hall : SideFlat
var room : SideFlat
var kitchen : SideFlat
var door : Node3D
var detail : Node3D
var steam : CPUParticles3D


func _ready() -> void:
	name = "LinHouse"
	add_to_group(&"lin_house")
	deco.collide = false
	for k : MeshKit in [shell, furn, deco]:
		T101Materials.apply(k, ["concrete", "concrete_dark", "terrazzo", "white_paint", "steel_brushed", "black_metal", "wood_dark", "wood_light", "paving_dark"])
		k.set_material("lin_wall", StreetKit.wall_material("cream_long", GF, 3.3, G))
		k.set_material("lin_side", StreetKit.wall_material("raw", GF, 3.3, G))
	street = StreetKit.new(furn, 77)
	street.ground = G
	street.gf = GF
	street.st = 3.3
	detail = Node3D.new()
	detail.name = "Detail"
	add_child(detail)
	var solid := Node3D.new()
	solid.name = "LinSolid"
	(nav_root if nav_root else self).add_child(solid)
	_lane()
	_house()
	_rooms(solid)
	shell.build_into(solid, "LinShell", true, 1)
	furn.build_into(solid, "LinFurniture", true, 1)
	deco.build_into(detail, "LinDetail", false)
	VisibilityLimiter.attach(detail, DETAIL_RANGE)
	street.build_into(self, "LinStreet")
	door = InteriorKit.door(Vector3(DOOR.x, G, HOUSE.position.y + 0.1), DOOR.y - DOOR.x, 2.5, 90.0, 0.0, StandardMaterial3D.new())
	door.name = "LinDoor"
	HomeKit.hang_door(door, DOOR.y - DOOR.x, 2.5, Color(0.16, 0.30, 0.24))
	door.breakable = false
	InteriorKit.iron(door, true)
	add_child(door)
	steam = Steam.make(Vector3(0.6, 0.05, 0.05), 18, 0.55)
	steam.position = Vector3((WINDOW_K.x + WINDOW_K.y) * 0.5, 2.25, HOUSE.position.y - 0.12)
	detail.add_child(steam)


func _b(kit: MeshKit, key: String, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
	if x1 - x0 > 0.005 and y1 - y0 > 0.005 and z1 - z0 > 0.005:
		kit.box(key, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, y1 - y0, z1 - z0))


func _lane() -> void:
	var l := LANE
	_b(deco, "paving_dark", l.position.x, l.end.x, G, G + 0.014, l.position.y, l.end.y)
	# The neighbours: closed fronts, one each side of hers.
	for r : Rect2 in [Rect2(130.0, 34.0, 30.0, 12.0), Rect2(180.0, 34.0, 38.0, 12.0)]:
		var n := roundi(r.size.x / 10.0)
		var w := r.size.x / n
		for i in n:
			var opt := {"kind": "gate" if i % 2 else "closed", "style": 40 + i * 37 + int(r.position.x), "clutter": 0.8, "fronts": 1, "rear": "", "over": 0.9 if i % 2 else 0.0}
			if r.position.x < 150.0 and i == 0:
				opt["side0"] = ""
			if r.position.x > 150.0 and i == n - 1:
				opt["side1"] = ""
			street.house(0, r.position.x + i * w, r.position.x + (i + 1) * w, r.position.y, r.end.y, -1.0, 3 + (i * 5 + int(r.position.x)) % 3, opt)
	for q : Array in [["bicycle", Vector3(157.4, G, 33.5), 0.1], ["pots_corner", Vector3(159.0, G, 33.4), PI], ["pots_row", Vector3(173.0, G, 33.72), PI], ["gas", Vector3(179.0, G, 33.5), 0.0], ["bicycle", Vector3(186.0, G, 33.4), 0.05], ["chair_garden", Vector3(165.6, G, 32.9), PI],
			["laundry", Vector3(171.0, 2.6, 33.0), 0.0], ["drain", Vector3(158.0, G + 0.012, 31.0), 0.0], ["drain", Vector3(184.0, G + 0.012, 31.0), 0.0], ["litter_paper", Vector3(148.0, 0.02, 31.4), 0.6], ["crate_wood", Vector3(148.7, G, 28.9), 0.3], ["tyres", Vector3(155.4, G, 28.8), 0.0]]:
		street.part(q[0], Transform3D(Basis(Vector3.UP, q[2]), q[1]), Color.WHITE, 0.5)
	street.side_line([Vector3(146.0, G, 33.2), Vector3(182.0, G, 33.2), Vector3(214.0, G, 33.2)], Vector3(0, 0, -1), true, 5.4)


func _house() -> void:
	var h := HOUSE
	var z0 := h.position.y
	# Its front: her door, the room's window, the kitchen's; the storeys above are only a front.
	var x := h.position.x
	for o : Array in [[DOOR.x, DOOR.y, 0.0, 2.55], [WINDOW_R.x, WINDOW_R.y, 1.0, 2.35], [WINDOW_K.x, WINDOW_K.y, 1.05, 2.25], [h.end.x, h.end.x, 0.0, 0.0]]:
		_b(shell, "lin_wall", x, o[0], G, GF, z0, z0 + T)
		if o[1] > o[0]:
			_b(shell, "lin_wall", o[0], o[1], G, o[2], z0, z0 + T)
			_b(shell, "lin_wall", o[0], o[1], o[3], GF, z0, z0 + T)
			if o[2] > 0.0:
				_b(deco, "concrete", float(o[0]) - 0.06, float(o[1]) + 0.06, float(o[2]) - 0.06, o[2], z0 - 0.08, z0)
				for b in int((float(o[1]) - float(o[0])) / 0.14):   # its bars
					_b(deco, "steel_brushed", float(o[0]) + 0.05 + b * 0.14, float(o[0]) + 0.066 + b * 0.14, o[2], o[3], z0 - 0.05, z0 - 0.034)
		x = o[1]
	_b(shell, "lin_side", h.position.x, h.position.x + T, G, GF, z0 + T, h.end.y)
	_b(shell, "lin_side", h.end.x - T, h.end.x, G, GF, z0 + T, h.end.y)
	_b(shell, "lin_side", h.position.x, h.end.x, G, GF, ROOM.end.y + 0.02, h.end.y)
	_b(shell, "lin_side", HALL.position.x, HALL.end.x + 0.2, G, GF, HALL.end.y, ROOM.end.y + 0.02)
	_b(shell, "lin_side", KITCHEN.position.x - 0.2, h.end.x - T, G, GF, KITCHEN.end.y, ROOM.end.y + 0.02)
	_b(shell, "lin_wall", h.position.x, h.end.x, GF, TOP, z0, h.end.y)
	# The walls between the rooms.
	for w : Array in [[HALL.end.x, ROOM.position.x, IN], [ROOM.end.x, KITCHEN.position.x, ARCH]]:
		var o : Vector2 = w[2]
		_b(shell, "lin_side", w[0], w[1], G, GF, z0 + T, o.x)
		_b(shell, "lin_side", w[0], w[1], G, GF, o.y, ROOM.end.y + 0.02)
		_b(shell, "lin_side", w[0], w[1], 2.55, GF, o.x, o.y)
	var back := StreetKit.along_x(h.position.x, h.end.x, h.end.y, 1.0)
	for f in 4:
		for k in 5:
			street.part("win_small", StreetKit.at_wall(back, 2.1 + k * 3.95, 1.3 + f * 3.3, 0.08), Color.WHITE, 0.6)
	var at := StreetKit.along_x(h.position.x, h.end.x, z0, -1.0)
	for f in 3:
		for k in 5:
			street.part(["win_c", "win_a", "win_b"][(f + k) % 3], StreetKit.at_wall(at, 2.1 + k * 3.95, GF + 0.95 + f * 3.3, 0.12), Color.WHITE, 0.5)
			street.cover(at, [Vector3(2.1 + k * 3.95, GF + 0.95 + f * 3.3, 1.6)], 0.5)
		street.part("ac_split", StreetKit.at_wall(at, 4.1 + f * 3.95, GF + 0.7 + f * 3.3, 0.03), Color.WHITE, 0.5)
	street.part("tin_canopy", StreetKit.at_wall(at, h.end.x - (DOOR.x + DOOR.y) * 0.5, 2.62, 0.02), Color(0.16, 0.34, 0.28), 0.5)
	street.part("mailboxes", StreetKit.at_wall(at, h.end.x - DOOR.y - 0.62, 1.05, 0.03), Color.WHITE, 0.3)
	for px : float in [0.25, h.size.x - 0.25]:
		for y : float in [G, 2.7, 5.4, 8.1, 10.5]:
			street.part("pipe", StreetKit.at_wall(at, px, y, 0.0), Color(0.5, 0.5, 0.47), 0.6)


func _rooms(solid: Node3D) -> void:
	var hi := 3.0
	hall = SideFlat.new(HALL, G, hi, 0, 71)
	hall.line([["n", DOOR.x, DOOR.y, G, 2.55], ["e", IN.x, IN.y, G, 2.55]], "tile_living")
	hall.home.frame(false, HALL.end.x + 0.1, IN.x, IN.y, G, 2.55, 0.24)
	hall.home.thing("calendar", 0.012, 1.6, Vector2(1, 0), 1.55)
	hall.home.thing("shoe_cabinet", 2.1, HALL.size.y - 0.24, Vector2(0, -1), 0.0, HomeKit.CUPBOARDS[1])
	hall.lamp(2.1, 2.2, 0.8, 5.0)
	hall.finish(solid, self, "LinHall")
	room = SideFlat.new(ROOM, G, hi, 3, 72)
	room.line([["w", IN.x, IN.y, G, 2.55], ["e", ARCH.x, ARCH.y, G, 2.55], ["n", WINDOW_R.x, WINDOW_R.y, 1.0, 2.35]], "tile_living")
	room.window("n", WINDOW_R.x, WINDOW_R.y, 1.0, 2.35)
	var h := room.home
	h.frame(false, ROOM.end.x + 0.1, ARCH.x, ARCH.y, G, 2.55, 0.24)
	h.thing("sofa_home", 2.4, ROOM.size.y - 0.42, Vector2(0, -1), 0.0, HomeKit.CUSHIONS[0])
	h.thing("shrine_home", 5.4, ROOM.size.y - 0.01, Vector2(0, -1))
	h.thing("tv_home", 7.6, ROOM.size.y - 0.24, Vector2(0, -1))
	h.thing("pictures", 0.012, 6.0, Vector2(1, 0), 1.85)
	h.thing("fan_floor", 0.6, 7.2, Vector2(1, -0.4))
	h.thing("radio_home", 7.0, ROOM.size.y - 0.26, Vector2(0, -1), 0.50)
	h.thing("pictures", ROOM.size.x - 0.012, 6.0, Vector2(-1, 0), 1.65)
	# Eleven sleep here now: mattresses against the wall, what they came with in boxes, everybody's water.
	h.thing("bed_floor", 8.15, 4.25, Vector2(-1, 0), 0.0, Color(0.50, 0.56, 0.62))
	h.thing("bed_floor", 8.15, 5.80, Vector2(-1, 0), 0.0, Color(0.62, 0.50, 0.44))
	h.thing("bed_floor", 7.35, 1.02, Vector2(0, 1), 0.0, Color(0.48, 0.56, 0.46))
	h.thing("boxes_home", 0.42, 5.55, Vector2(1, 0))
	h.thing("bookcase", 0.24, 3.75, Vector2(1, 0))
	h.thing("clothes_heap", 6.55, 7.35, Vector2(0.4, -1), 0.0, Color(0.30, 0.38, 0.52))
	h.thing("tea_table", 2.4, 7.25, Vector2(0, -1))
	h.thing("water_jugs", 0.40, 0.55, Vector2(1, 0.4))
	h.thing("rug_home", 1.55, 0.95, Vector2(0, 1), 0.0, HomeKit.CUSHIONS[3])
	h.thing("ac_room", 7.6, 0.012, Vector2(0, 1), 2.45)
	h.thing("calendar", ROOM.size.x - 0.012, 3.35, Vector2(-1, 0), 1.6)
	room.lamp(4.6, 4.5, 1.25, 8.0)
	room.light(1.6, 6.8, 2.2, 0.5, 5.0)
	room.finish(solid, self, "LinRoom")
	kitchen = SideFlat.new(KITCHEN, G, hi, 0, 73)
	kitchen.line([["w", ARCH.x, ARCH.y, G, 2.55], ["n", WINDOW_K.x, WINDOW_K.y, 1.05, 2.25]], "tile_living")
	kitchen.window("n", WINDOW_K.x, WINDOW_K.y, 1.05, 2.25, false)
	var c := kitchen.home
	c.thing("kitchen_run", 2.7, KITCHEN.size.y - 0.012, Vector2(0, -1))
	c.thing("fan_wall", KITCHEN.size.x - 0.02, 2.0, Vector2(-1, 0), 2.2)
	c.thing("crates", KITCHEN.size.x - 0.5, 1.0, Vector2(-1, 0))
	c.thing("table_home", 4.35, 2.55, Vector2(1, 0))
	c.thing("water_jugs", KITCHEN.size.x - 0.45, 4.3, Vector2(-1, 0.2))
	c.thing("calendar", 0.012, 0.75, Vector2(1, 0), 1.6)
	kitchen.lamp(2.6, 2.6, 1.15, 6.0)
	kitchen.finish(solid, self, "LinKitchen")


func in_hall(p: Vector3) -> bool:
	return hall.has(p)


func in_room(p: Vector3) -> bool:
	return room.has(p)


func in_kitchen(p: Vector3) -> bool:
	return kitchen.has(p)
