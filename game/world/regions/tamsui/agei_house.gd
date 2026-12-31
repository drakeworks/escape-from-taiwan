class_name AgeiHouse
extends Node3D
## WP-215 (side_agei): Mrs. Yeh's on Tamsui's old street, the one shop with a light on: an old house of brick, two floors, in the row between the others.
## - Below: the shop, open to the arcade: a steamer, a counter, three tables, her kitchen at the back, a stair along the east wall.
## - Above: a passage, a door that is locked from outside, and behind it a tidy room with two windows on the river.
## Stands in the street's row instead of the lot at [constant X] (TamsuiRegion._row); its solids go under the region's navigation ([member nav_root]).
## The two who live there are SideAgei's.

const G := 0.0
const X := Vector2(-20.0, -12.0)
const FRONT := -6.0                    # the upper floor's face, over the arcade (z)
const SHOP := -8.5                     # the shop's mouth
const BACK := -20.0
const GF := 3.6
const TOP := 6.75
const T := 0.2
const STAIR := Vector2(-13.72, -12.2)  # x
const FOOT := -12.9                    # z of the stair's foot, and its head
const HEAD := -18.2
const ROOM := Rect2(-19.8, -14.2, 7.6, 8.05)
const DOOR := Vector2(-17.6, -16.6)    # into the room, in its north wall (x)
const WINDOWS := [Vector2(-18.3, -16.5), Vector2(-15.5, -13.7)]
const TABLE := Vector3(-16.6, G, -12.0)          # hers
const STOVE := Vector3(-18.1, G, -9.55)
const DETAIL_RANGE := 90.0

var nav_root : Node3D
var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var street : StreetKit
var up : SideFlat
var door : Node3D
var steam : CPUParticles3D
var glow : OmniLight3D
var detail : Node3D


func _ready() -> void:
	name = "AgeiHouse"
	add_to_group(&"agei_house")
	deco.collide = false
	for k : MeshKit in [shell, furn, deco]:
		T101Materials.apply(k, ["concrete", "concrete_dark", "terrazzo", "white_paint", "steel_brushed", "black_metal", "wood_light", "wood_dark"])
		k.set_material("agei_brick", StreetKit.wall_material("old_brick", GF, 3.0, G))
		k.set_material("agei_band", StreetKit.wall_material("paint_stone", GF, 3.0, G))
		k.set_material("agei_tile", StreetKit.wall_material("indoor_tile", GF, 3.0, G))
		k.set_material("agei_paint", StreetKit.wall_material("indoor", GF, 3.0, G))
		k.set_material("agei_hall", StreetKit.wall_material("indoor_home_green", GF, 3.0, GF))
	street = StreetKit.new(furn, 215)
	street.ground = G
	street.gf = GF
	street.st = 3.0
	detail = Node3D.new()
	detail.name = "Detail"
	add_child(detail)
	var solid := Node3D.new()
	solid.name = "AgeiSolid"
	(nav_root if nav_root else self).add_child(solid)
	_house()
	_shop()
	_stair(solid)
	_room(solid)
	shell.build_into(solid, "AgeiShell", true, 1)
	furn.build_into(solid, "AgeiFurniture", true, 1)
	deco.build_into(detail, "AgeiDetail", false)
	VisibilityLimiter.attach(detail, DETAIL_RANGE)
	street.build_into(self, "AgeiStreet")
	_door()
	_steam()


func _b(kit: MeshKit, key: String, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
	if x1 - x0 > 0.005 and y1 - y0 > 0.005 and z1 - z0 > 0.005:
		kit.box(key, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, y1 - y0, z1 - z0))


#region The house
func _house() -> void:
	var a := X.x
	var b := X.y
	# Party walls and the back, both floors; the floor between them, open over the stair; the roof.
	_b(shell, "agei_brick", a, a + T, G, TOP - 0.2, BACK, SHOP)
	_b(shell, "agei_brick", b - T, b, G, TOP - 0.2, BACK, SHOP)
	_b(shell, "agei_brick", a, a + T, GF - 0.2, TOP - 0.2, SHOP, FRONT)
	_b(shell, "agei_brick", b - T, b, GF - 0.2, TOP - 0.2, SHOP, FRONT)
	_b(shell, "agei_brick", a + T, b - T, G, TOP - 0.2, BACK, BACK + T)
	_b(shell, "concrete", a + T, b - T, GF - 0.2, GF, -14.45, FRONT)
	_b(shell, "concrete", a + T, STAIR.x, GF - 0.2, GF, HEAD, -14.45)
	_b(shell, "concrete", a + T, b - T, GF - 0.2, GF, BACK + T, HEAD)
	_b(shell, "concrete", a, b, TOP - 0.2, TOP, BACK, FRONT + 0.25)
	# The upper front: brick, bands of washed stone, two windows with stone about them.
	var x0 := a
	for w : Vector2 in WINDOWS + [Vector2(b, b)]:
		_b(shell, "agei_brick", x0, w.x, GF, TOP - 0.2, FRONT - 0.15, FRONT)
		if w.y > w.x:
			_b(shell, "agei_brick", w.x, w.y, GF, GF + 0.85, FRONT - 0.15, FRONT)
			_b(shell, "agei_brick", w.x, w.y, GF + 2.25, TOP - 0.2, FRONT - 0.15, FRONT)
			_b(deco, "agei_band", w.x - 0.14, w.y + 0.14, GF + 0.72, GF + 0.85, FRONT, FRONT + 0.09)
			_b(deco, "agei_band", w.x - 0.14, w.y + 0.14, GF + 2.25, GF + 2.45, FRONT, FRONT + 0.07)
			_b(deco, "agei_band", (w.x + w.y) * 0.5 - 0.12, (w.x + w.y) * 0.5 + 0.12, GF + 2.25, GF + 2.56, FRONT + 0.005, FRONT + 0.10)
			for sx : float in [w.x - 0.14, w.y]:
				_b(deco, "agei_band", sx, sx + 0.14, GF + 0.85, GF + 2.25, FRONT, FRONT + 0.05)
		x0 = w.y
	for y : Array in [[GF - 0.42, GF - 0.02, 0.10], [TOP - 0.42, TOP - 0.16, 0.16]]:
		_b(deco, "agei_band", a + 0.01, b - 0.01, y[0], y[1], FRONT, FRONT + float(y[2]))
	_b(shell, "agei_band", a, b, TOP, TOP + 0.75, FRONT - 0.1, FRONT + 0.12)
	_b(deco, "agei_band", a + 2.6, b - 2.6, TOP + 0.75, TOP + 1.15, FRONT - 0.1, FRONT + 0.12)
	for k in 9:   # the parapet's green bars
		_b(deco, "white_paint", a + 0.5 + k * 0.86, a + 0.58 + k * 0.86, TOP + 0.12, TOP + 0.62, FRONT + 0.12, FRONT + 0.14)
	# The arcade: two brick pillars, the beam on them, its ceiling.
	for px : float in [a + 0.02, b - 0.50]:
		_b(shell, "agei_brick", px, px + 0.48, G, GF - 0.42, FRONT - 0.48, FRONT)
		_b(deco, "agei_band", px - 0.03, px + 0.51, G, G + 0.32, FRONT - 0.51, FRONT + 0.03)
		_b(deco, "agei_band", px - 0.03, px + 0.51, GF - 0.62, GF - 0.42, FRONT - 0.51, FRONT + 0.03)
	_b(shell, "agei_band", a, b, GF - 0.42, GF - 0.2, FRONT - 0.44, FRONT)
	deco.box("agei_paint", Vector3((a + b) * 0.5, GF - 0.206, (SHOP + FRONT - 0.44) * 0.5), Vector3(b - a - 0.02, 0.01, FRONT - 0.44 - SHOP))
	# Her sign, lanterns, a gas bottle, a scooter's helmet on a nail; wires.
	if StreetKit.has_sign("tamsui:ts_agei"):
		street.hang("tamsui:ts_agei", Vector3((a + b) * 0.5, GF + 0.36, FRONT + 0.10), Vector3(0, 0, 1), 3.2, 0.10)
	for px : float in [a + 1.1, b - 1.1]:
		street.lantern(Transform3D(Basis.IDENTITY, Vector3(px, GF - 0.62, FRONT - 0.9)), 1.0)
	street.part("antenna", Transform3D(Basis.IDENTITY, Vector3(a + 2.0, TOP, -12.0)), Color.WHITE, 0.6)
	street.part("ac_split", StreetKit.at_wall(StreetKit.along_x(a, b, FRONT, 1.0), 4.0, GF + 1.1, 0.04), Color.WHITE, 0.6)


func _shop() -> void:
	var a := X.x + T
	var b := X.y - T
	_b(deco, "terrazzo", a, b, G, G + 0.016, BACK + T, SHOP)
	_b(shell, "agei_band", a, b, GF - 0.62, GF - 0.2, SHOP - 0.2, SHOP)                         # the lintel
	_b(deco, "steel_brushed", a + 0.1, b - 0.1, GF - 0.98, GF - 0.60, SHOP - 0.36, SHOP - 0.02)   # the shutter, rolled up in its box
	for sx : float in [a, b - 0.06]:
		_b(deco, "steel_brushed", sx, sx + 0.06, G, GF - 0.62, SHOP - 0.12, SHOP - 0.04)
	StreetKit.line_room(deco, "agei_tile", Rect2(a, BACK + T, b - a, SHOP - BACK - T), G, GF - 0.2, [["s", a, b, G, GF - 0.2], ["e", HEAD, FOOT, G, GF - 0.2]])
	deco.box("agei_paint", Vector3((a + STAIR.x) * 0.5, GF - 0.206, (BACK + T + SHOP) * 0.5), Vector3(STAIR.x - a, 0.01, SHOP - BACK - T))
	deco.box("agei_paint", Vector3((STAIR.x + b) * 0.5, GF - 0.206, (SHOP - 14.45) * 0.5), Vector3(b - STAIR.x, 0.01, SHOP + 14.45))
	var put := func(what: String, p: Vector3, yaw := 0.0, own := Color.WHITE, old := -0.12) -> void:
		street.part(what, Transform3D(Basis(Vector3.UP, yaw), p), own, old)
		if StreetKit.TAKES.has(what):
			var t : Vector3 = StreetKit.TAKES[what]
			furn.solid_box("wood_light", p + Vector3(0, t.y * 0.5, 0), t, Basis(Vector3.UP, yaw))
	put.call("cart_steam", STOVE, 0.0)
	furn.solid_box("steel_brushed", STOVE + Vector3(0, 0.55, 0), Vector3(1.7, 1.1, 0.8))
	put.call("counter_kitchen", Vector3(-17.2, G, -16.4))
	put.call("table_home", TABLE, 0.2)
	furn.solid_box("wood_light", TABLE + Vector3(0, 0.38, 0), Vector3(0.92, 0.76, 0.92))
	put.call("table_set", Vector3(-15.4, G, -9.9), 0.1)
	put.call("shelf_bowls", Vector3(a + 0.26, G, -13.4), PI * 0.5)
	put.call("crates", Vector3(-15.3, G, -19.3), 0.0)
	put.call("gas", Vector3(-19.3, G, -10.6), 0.4)
	put.call("fan_wall", Vector3(a + 0.02, G + 2.35, -11.6), PI * 0.5)
	put.call("calendar", Vector3(a + 0.014, 1.55, -11.0), PI * 0.5)
	put.call("shrine_home", Vector3(-15.0, 0.0, BACK + T + 0.02), 0.0)
	put.call("lamp_table", TABLE + Vector3(0, GF - 0.21, 0))
	if StreetKit.has_sign("m_rice"):
		street.sign_at("m_rice", Transform3D(Basis.IDENTITY, Vector3(-17.2, 2.35, BACK + T + 0.05)), 0.05, 0.9)
	glow = OmniLight3D.new()
	glow.name = "ShopLamp"
	glow.light_color = Color(1.0, 0.76, 0.46)
	glow.light_energy = 1.6
	glow.omni_range = 7.5
	glow.position = TABLE + Vector3(0, 2.1, 0)
	detail.add_child(glow)


## A straight flight along the east wall, closed in from the shop; a passage above, a rail round the hole.
func _stair(solid: Node3D) -> void:
	var b := X.y - T
	var cx := (STAIR.x + STAIR.y) * 0.5
	InteriorKit.flight(solid, deco, "terrazzo", Vector3(cx, G, FOOT), Vector3(cx, GF, HEAD), STAIR.y - STAIR.x - 0.02, 20)
	_b(shell, "agei_tile", STAIR.x - 0.12, STAIR.x, G, GF - 0.2, HEAD, FOOT)
	_b(shell, "agei_tile", STAIR.x - 0.12, b, G, GF - 0.2, HEAD - 0.02, HEAD + 0.02)   # behind it, under the landing
	StreetKit.line_room(deco, "agei_hall", Rect2(STAIR.x + 0.002, HEAD, b - STAIR.x, FOOT - HEAD), G, GF - 0.2, [["n", STAIR.x, b, G, GF], ["s", STAIR.x, b, G, GF]])
	# The passage: its walls, the wall to the room with the door.
	var n := BACK + T
	_b(deco, "agei_hall", X.x + T, X.x + T + 0.012, GF, TOP - 0.2, n, ROOM.position.y - 0.2)
	_b(deco, "agei_hall", b - 0.012, b, GF, TOP - 0.2, n, ROOM.position.y - 0.2)
	_b(deco, "agei_hall", X.x + T, b, GF, TOP - 0.2, n, n + 0.012)
	var z0 := ROOM.position.y - 0.2
	_b(shell, "agei_hall", X.x + T, DOOR.x, GF, TOP - 0.2, z0, ROOM.position.y)
	_b(shell, "agei_hall", DOOR.y, b, GF, TOP - 0.2, z0, ROOM.position.y)
	_b(shell, "agei_hall", DOOR.x, DOOR.y, GF + 2.1, TOP - 0.2, z0, ROOM.position.y)
	_b(shell, "concrete", STAIR.x, b, GF - 0.2, GF + 0.12, -14.45, z0)
	# The rail along the hole.
	furn.solid_box("black_metal", Vector3(STAIR.x - 0.02, GF + 0.5, (HEAD + z0) * 0.5), Vector3(0.05, 1.0, z0 - HEAD))
	var k := HEAD
	while k <= z0:
		_b(deco, "black_metal", STAIR.x - 0.035, STAIR.x - 0.015, GF, GF + 1.0, k, k + 0.02)
		k += 0.16
	_b(deco, "wood_dark", STAIR.x - 0.055, STAIR.x + 0.005, GF + 1.0, GF + 1.05, HEAD - 0.02, z0)
	street.part("lamp_room", Transform3D(Basis.IDENTITY, Vector3(-16.6, TOP - 0.21, -17.0)), Color.WHITE, 0.3)
	street.part("boxes_home", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(X.x + T + 0.4, GF, -18.9)), Color.WHITE, 0.2)
	street.part("shoe_cabinet", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(X.x + T + 0.22, GF, -15.6)), HomeKit.CUPBOARDS[1], 0.0)
	furn.solid_box("wood_light", Vector3(X.x + T + 0.22, GF + 0.5, -15.6), Vector3(0.38, 1.0, 1.04))


## Mr. Yeh's: a clean bed, a table, a radio, their wedding on the wall, the river.
func _room(solid: Node3D) -> void:
	up = SideFlat.new(ROOM, GF, TOP - 0.2 - GF, 1, 88)
	up.line([["n", DOOR.x, DOOR.y, GF, GF + 2.1]] + WINDOWS.map(func(w: Vector2): return ["s", w.x, w.y, GF + 0.85, GF + 2.25]), "wood_floor")
	for w : Vector2 in WINDOWS:
		up.window("s", w.x, w.y, 0.85, 2.25)
	var h := up.home
	h.frame(true, ROOM.position.y - 0.1, DOOR.x, DOOR.y, GF, 2.1, 0.22)
	var deep := ROOM.size.y
	h.thing("bed_home", 0.95, 2.6, Vector2(1, 0), 0.0, HomeKit.QUILTS[1])
	h.thing("bookcase", 4.6, 0.23, Vector2(0, 1))
	h.thing("table_home", 5.4, 4.6, Vector2(0, 1))
	h.thing("chair_wood", 5.4, 5.45, Vector2(0, -1), 0.0, HomeKit.CUSHIONS[2])
	h.thing("chair_wood", 1.45, deep - 1.25, Vector2(0.35, 1), 0.0, HomeKit.CUSHIONS[2])   # by the window, for watching the ferry; beside where he stands
	h.thing("tv_home", ROOM.size.x - 0.26, 2.3, Vector2(-1, 0))
	h.thing("pictures", 0.012, 4.4, Vector2(1, 0), 1.6)
	h.thing("calendar", ROOM.size.x - 0.012, 5.6, Vector2(-1, 0), 1.55)
	h.thing("rug_home", 3.4, 4.4, Vector2(0, 1), 0.0, HomeKit.CUSHIONS[4])
	h.thing("shoe_cabinet", 0.24, 6.6, Vector2(1, 0), 0.0, HomeKit.CUPBOARDS[0])
	up.lamp(3.6, 4.4, 0.7, 6.0)
	up.finish(solid, self, "AgeiRoom")
#endregion


func _door() -> void:
	door = InteriorKit.door(Vector3(DOOR.x, GF, ROOM.position.y - 0.1), DOOR.y - DOOR.x, 2.1, 90.0, 180.0, StandardMaterial3D.new(), true)
	door.name = "YehDoor"
	HomeKit.hang_door(door, DOOR.y - DOOR.x, 2.1, HomeKit.DOORS[1])
	door.breakable = false
	door.forceable = false
	door.interaction_text_when_locked = "Locked, from this side"
	add_child(door)


func _steam() -> void:
	steam = Steam.make(Vector3(0.45, 0.02, 0.2), 16)
	steam.position = STOVE + Vector3(0, 1.35, 0)
	detail.add_child(steam)


## In the shop, or just before it.
static func inside(p: Vector3) -> bool:
	return p.x > X.x and p.x < X.y and p.z < SHOP + 0.6 and p.z > BACK and p.y < GF - 0.3


static func upstairs(p: Vector3) -> bool:
	return p.x > X.x and p.x < X.y and p.z < FRONT and p.z > BACK and p.y > GF - 0.4 and p.y < TOP
