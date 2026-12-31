class_name OldHouses
extends Node3D
## WP-215 (side_song): two old houses wall to wall behind Ta-Fa Auto Repair, in the lane by the industrial park, and what is behind them.
## - The lane, three metres wide, between the garage's back wall and the houses: that is where the forty stand.
## - Uncle Bao's, two storeys, with a room of tin on its roof. Mrs. Tseng's, three storeys, her window over the lane, her stair, her door on it.
## - The roofs join: up a steel stair by the garage's side, over two planks across the lane, past Uncle Bao's tin room and over the workshops to the edge of
##   the factory yard; a steel stair down into it.
## - The yard: high walls, scrap along the back of it, a generator, a sliding steel gate in its east wall.
## A child of the landing, like the town; its collision under the landing's navigation region ([member nav_root]). The people in it are SideSong's.

const G := 0.0
const ROOF := 5.7                                      # the garage's, Uncle Bao's and the workshops' roofs
const LANE := Rect2(-336.0, 34.35, 32.0, 3.05)
const BAO := Rect2(-330.0, 37.4, 11.0, 9.6)
const TSENG := Rect2(-319.0, 37.4, 11.0, 9.6)
const WORKS := Rect2(-336.0, 47.0, 32.0, 15.0)         # the workshops behind (ZhongheIndustrial.WORKSHOPS)
const YARD := Rect2(-336.0, 62.0, 34.0, 24.0)          # the factory yard (ZhongheIndustrial.SCRAP)
const WALL_H := 3.1
const GATE := Vector2(66.5, 71.5)                      # in the yard's east wall (z)
const F3 := 6.1                                        # Mrs. Tseng's floor
const TOP := 9.3
const STAIR := Rect2(-318.7, 37.6, 4.2, 9.2)
const HER_DOOR := Vector2(-318.45, -317.0)             # on the lane (x)
const FLAT := Rect2(-314.2, 37.65, 6.0, 7.6)           # her one room
const FLAT_DOOR := Vector2(38.4, 39.4)                 # off the landing (z)
const WINDOW := Vector2(-312.7, -310.8)                # hers, over the lane
const HUT := Rect2(-328.8, 39.6, 7.4, 6.6)             # his tin room
const HUT_H := 2.65
const HUT_DOOR := Vector2(-323.3, -322.2)
const PLANKS := Vector2(-327.2, -326.1)                # across the lane (x)
const KARAOKE := Vector2(3.4, 6.2)                     # in the hut (u, v), its back to the back wall
const GENSET := Vector3(-321.5, G, 64.6)
const SPEAKER := Vector3(-317.0, 1.95, 62.34)          # on the workshops' wall, facing into the yard
const SONG_SPOT := Vector3(-318.0, ROOF, 61.1)         # where one sings from
const STAIR_A := [Vector3(-334.75, G, 17.4), Vector3(-334.75, ROOF, 25.8)]
const STAIR_B := [Vector3(-326.0, G, 62.95), Vector3(-334.0, ROOF, 62.95)]
const HEAPS := [Vector3(-332.6, G, 82.6), Vector3(-325.6, G, 83.2), Vector3(-317.4, G, 83.0), Vector3(-309.8, G, 82.8), Vector3(-333.0, G, 75.2)]
const DETAIL_RANGE := 160.0

var nav_root : Node3D
var geo : Node3D
var detail : Node3D
var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var street : StreetKit
var flat : SideFlat
var hut : SideFlat
var gate : Node3D
var gate_at := 1.0                 # 1: shut, 0: open
var door : Node3D                  # hers, on the lane
var flat_door : Node3D
var link : NavigationLink3D


func _ready() -> void:
	name = "OldHouses"
	add_to_group(&"old_houses")
	deco.collide = false
	var mats := ["concrete", "concrete_dark", "terrazzo", "white_paint", "steel_brushed", "black_metal", "glass_clear", "wood_light", "wood_dark", "yellow_paint", "xs_plaster"]
	for k : MeshKit in [shell, furn, deco]:
		T101Materials.apply(k, mats + (["asphalt"] if k == deco else []))
		for m : Array in [["old_bao", "washed"], ["old_tseng", "cream_long"], ["old_raw", "raw"], ["tin_hut", "tin_green"], ["old_side", "raw"]]:
			k.set_material(m[0], StreetKit.wall_material(m[1] if m[1] != "washed" else "grey_square", 3.1, 3.0, G))
		k.set_material("stair_wall", StreetKit.wall_material("indoor_school", 3.1, 3.0, G))
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.20, 0.27, 0.25)
	steel.metallic = 0.5
	steel.roughness = 0.55
	for k : MeshKit in [shell, furn, deco]:
		k.set_material("stair_steel", steel)
	street = StreetKit.new(furn, 41)
	street.ground = G
	street.gf = 3.1
	street.st = 3.0
	geo = Node3D.new()
	geo.name = "OldHousesGeometry"
	(nav_root if nav_root else self).add_child(geo)
	detail = Node3D.new()
	detail.name = "Detail"
	add_child(detail)
	_blocks()
	_tseng()
	_hut()
	_roofs()
	_yard()
	_lane()
	shell.build_into(geo, "OldShell", true, 1)
	furn.build_into(geo, "OldFurniture", true, 1)
	deco.build_into(detail, "Detail", false)
	VisibilityLimiter.attach(detail, DETAIL_RANGE)
	street.build_into(self, "Street")
	_doors()
	_gate()


func _b(kit: MeshKit, key: String, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
	if x1 - x0 > 0.005 and y1 - y0 > 0.005 and z1 - z0 > 0.005:
		kit.box(key, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, y1 - y0, z1 - z0))


#region The houses
func _blocks() -> void:
	var b := BAO
	_b(shell, "old_bao", b.position.x, b.end.x, G, ROOF, b.position.y, b.end.y)
	_b(shell, "old_raw", WORKS.position.x, b.position.x, G, ROOF, b.position.y, b.end.y)              # sheds at both ends
	_b(shell, "old_raw", TSENG.end.x, WORKS.end.x, G, ROOF, b.position.y, b.end.y)
	_b(shell, "xs_plaster", WORKS.position.x, WORKS.end.x, G, ROOF, WORKS.position.y, WORKS.end.y)
	# What one sees of them from the lane (the fronts look to -z).
	var at := StreetKit.along_x(b.position.x, b.end.x, b.position.y, -1.0)
	street.part("gate_steel", StreetKit.at_wall(at, 1.9, G, 0.04), Color(0.42, 0.22, 0.16), 0.6)
	street.part("shutter", StreetKit.at_wall(at, 5.6, G, 0.03) * Transform3D(Basis.from_scale(Vector3(1.1, 0.9, 1.0)), Vector3.ZERO), StreetKit.SHUTTER[1], 0.7)
	street.part("mailboxes", StreetKit.at_wall(at, 3.4, G + 1.05, 0.03), Color.WHITE, 0.4)
	for k in 3:
		street.part(["win_old", "win_c", "win_old"][k], StreetKit.at_wall(at, 2.0 + k * 3.5, 3.95, 0.12), Color.WHITE, 0.6)
		street.cover(at, [Vector3(2.0 + k * 3.5, 3.95, 1.6)], 0.8)
	street.part("ac_window", StreetKit.at_wall(at, 9.4, 3.2, 0.05), Color.WHITE, 0.6)
	for x : float in [0.25, 10.7]:
		street.part("pipe", StreetKit.at_wall(at, x, G, 0.0), Color(0.5, 0.5, 0.47), 0.6)
		street.part("pipe", StreetKit.at_wall(at, x, 2.7, 0.0), Color(0.5, 0.5, 0.47), 0.6)
	for e : Array in [[WORKS.position.x, 6.0], [TSENG.end.x, 4.0]]:
		var ea := StreetKit.along_x(e[0], float(e[0]) + float(e[1]), b.position.y, -1.0)
		street.part("shutter", StreetKit.at_wall(ea, float(e[1]) * 0.5, G, 0.03) * Transform3D(Basis.from_scale(Vector3(0.95, 0.9, 1.0)), Vector3.ZERO), StreetKit.SHUTTER[3], 0.8)
		street.part("win_strip", StreetKit.at_wall(ea, float(e[1]) * 0.5, 3.9, 0.08), Color.WHITE, 0.7)
	# The workshops, from the east alley.
	var side := StreetKit.along_z(b.position.y, WORKS.end.y, WORKS.end.x, 1.0)
	for k in 5:
		street.part("shutter" if k % 2 == 0 else "win_strip_b", StreetKit.at_wall(side, 3.0 + k * 4.6, G if k % 2 == 0 else 2.4, 0.04), StreetKit.SHUTTER[(k * 2) % StreetKit.SHUTTER.size()], 0.7)
		street.part("ac_split", StreetKit.at_wall(side, 5.2 + k * 4.6, 3.6, 0.02), Color.WHITE, 0.6)


func _tseng() -> void:
	var t := TSENG
	var s := STAIR
	# The lived-in part is hollow, the rest is not.
	_b(shell, "old_tseng", s.end.x, t.end.x, G, F3 - 0.02, t.position.y, s.end.y)
	_b(shell, "old_side", t.position.x, s.position.x, G, TOP - 0.3, t.position.y, t.end.y)   # (the roof lies on the walls)
	_b(shell, "old_side", s.position.x, t.end.x, G, TOP - 0.3, s.end.y, t.end.y)
	_b(shell, "old_side", FLAT.end.x, t.end.x, F3, TOP - 0.3, t.position.y, s.end.y)
	_b(shell, "old_side", s.end.x, FLAT.end.x, F3, TOP - 0.3, FLAT.end.y, s.end.y)
	_b(shell, "concrete", t.position.x, t.end.x, TOP - 0.3, TOP, t.position.y, t.end.y)
	# The front: her door, a window at each landing, hers.
	var z0 := t.position.y
	var z1 := s.position.y
	_b(shell, "old_tseng", s.position.x, HER_DOOR.x, G, 3.1, z0, z1)
	_b(shell, "old_tseng", HER_DOOR.y, s.end.x, G, 3.1, z0, z1)
	_b(shell, "old_tseng", HER_DOOR.x, HER_DOOR.y, 2.55, 3.1, z0, z1)
	for y : float in [3.1, F3]:
		var up := y + (3.0 if y < 5.0 else TOP - 0.3 - F3)
		_b(shell, "old_tseng", s.position.x, -317.4, y, up, z0, z1)
		_b(shell, "old_tseng", -316.1, s.end.x, y, up, z0, z1)
		_b(shell, "old_tseng", -317.4, -316.1, y, y + 1.0, z0, z1)
		_b(shell, "old_tseng", -317.4, -316.1, y + 2.1, up, z0, z1)
		for b in 6:
			_b(deco, "black_metal", -317.36 + b * 0.246, -317.335 + b * 0.246, y + 1.0, y + 2.1, z0 - 0.06, z0 - 0.035)
	var fz := FLAT.position.y
	_b(shell, "old_tseng", s.end.x, WINDOW.x, F3 - 0.02, TOP - 0.3, z0, fz)
	_b(shell, "old_tseng", WINDOW.y, FLAT.end.x, F3 - 0.02, TOP - 0.3, z0, fz)
	_b(shell, "old_tseng", WINDOW.x, WINDOW.y, F3 - 0.02, F3 + 0.95, z0, fz)
	_b(shell, "old_tseng", WINDOW.x, WINDOW.y, F3 + 2.2, TOP - 0.3, z0, fz)
	_b(deco, "concrete", WINDOW.x - 0.08, WINDOW.y + 0.08, F3 + 0.90, F3 + 0.96, z0 - 0.10, fz)
	# The painted fronts of the storeys nobody opens.
	var at := StreetKit.along_x(t.position.x, t.end.x, t.position.y, -1.0)
	for f in 2:
		street.part("win_c" if f else "win_a", StreetKit.at_wall(at, 2.4, [0.95, 4.05][f], 0.12), Color.WHITE, 0.5)
		street.cover(at, [Vector3(2.4, [0.95, 4.05][f], 1.6)], 0.5)
	street.part("mailboxes", StreetKit.at_wall(at, 8.3, G + 1.05, 0.03), Color.WHITE, 0.2)
	street.part("pots_sill", Transform3D(Basis(Vector3.UP, PI), Vector3(WINDOW.y + 0.12, F3 + 0.96, z0 - 0.02)).scaled_local(Vector3(0.72, 0.8, 0.72)), Color.WHITE, 0.0)
	for x : float in [0.3, 10.75]:
		for y : float in [G, 2.7, 5.4]:
			street.part("pipe", StreetKit.at_wall(at, x, y, 0.0), Color(0.5, 0.5, 0.47), 0.6)
	# The stair: two flights a storey either side of a wall.
	var fl := s.position.y + 2.4
	var bl := s.end.y - 1.6
	var ax := s.position.x + 0.98
	var bx := s.end.x - 0.98
	for k in 2:
		var y0 : float = [G, 3.1][k]
		var y1 : float = [3.1, F3][k]
		var mid := (y0 + y1) * 0.5
		InteriorKit.flight(geo, deco, "terrazzo", Vector3(ax, y0, fl), Vector3(ax, mid, bl), 1.95, 10)
		InteriorKit.flight(geo, deco, "terrazzo", Vector3(bx, mid, bl), Vector3(bx, y1, fl), 1.95, 10)
		_b(shell, "terrazzo", s.position.x, s.end.x, mid - 0.2, mid, bl, s.end.y)
		_b(shell, "terrazzo", s.position.x, s.end.x, y1 - 0.2, y1, s.position.y, fl)
		if k == 0:
			_b(shell, "concrete", bx - 0.97, bx + 0.97, G, mid - 0.25, fl + 0.8, bl)
	_b(shell, "stair_wall", (ax + bx) * 0.5 - 0.13, (ax + bx) * 0.5 + 0.13, G, F3 - 0.2, fl, bl)
	furn.solid_box("black_metal", Vector3(ax, F3 + 0.5, fl + 0.03), Vector3(1.95, 1.0, 0.04))
	for b in 9:
		_b(deco, "black_metal", ax - 0.94 + b * 0.23, ax - 0.92 + b * 0.23, F3, F3 + 1.0, fl + 0.02, fl + 0.04)
	_b(deco, "wood_dark", ax - 0.98, ax + 0.98, F3 + 1.0, F3 + 1.05, fl, fl + 0.06)
	_b(shell, "stair_wall", (ax + bx) * 0.5 - 0.13, (ax + bx) * 0.5 + 0.13, F3 - 0.2, F3 + 1.0, fl, bl)
	# Its walls inside; the wall to her room, with its door.
	_b(shell, "old_side", s.end.x, FLAT.position.x, F3, TOP - 0.3, maxf(s.position.y, fz), FLAT_DOOR.x)
	_b(shell, "old_side", s.end.x, FLAT.position.x, F3, TOP - 0.3, FLAT_DOOR.y, s.end.y)
	_b(shell, "old_side", s.end.x, FLAT.position.x, F3 + 2.1, TOP - 0.3, FLAT_DOOR.x, FLAT_DOOR.y)
	StreetKit.line_room(deco, "stair_wall", s, G, TOP - 0.3, [["n", HER_DOOR.x, -316.1, G, TOP - 0.3], ["e", FLAT_DOOR.x, FLAT_DOOR.y, F3, F3 + 2.1]])
	for w : Array in [[HER_DOOR.x, HER_DOOR.y, 2.55, 4.1], [HER_DOOR.y, -316.1, G, 4.1], [HER_DOOR.x, -317.4, 4.1, TOP - 0.3], [-317.4, -316.1, 5.2, 7.1], [-317.4, -316.1, 8.2, TOP - 0.3]]:
		_b(deco, "stair_wall", w[0], w[1], w[2], w[3], s.position.y, s.position.y + 0.012)
	street.part("lamp_room", Transform3D(Basis.IDENTITY, Vector3(s.get_center().x, TOP - 0.31, s.position.y + 1.2)), Color.WHITE, -0.4)
	street.part("shoe_cabinet", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s.position.x + 0.22, F3 + 0.01, s.position.y + 1.2)), HomeKit.CUPBOARDS[2], -0.4)
	furn.solid_box("wood_light", Vector3(s.position.x + 0.22, F3 + 0.5, s.position.y + 1.2), Vector3(0.38, 1.0, 1.04))
	# Her room: everything in its place, a table by the window with writing paper on it.
	flat = SideFlat.new(FLAT, F3, TOP - 0.3 - F3, 3, 61)
	flat.line([["w", FLAT_DOOR.x, FLAT_DOOR.y, F3, F3 + 2.1], ["n", WINDOW.x, WINDOW.y, F3 + 0.95, F3 + 2.2]], "wood_floor")
	flat.window("n", WINDOW.x, WINDOW.y, 0.95, 2.2)
	var h := flat.home
	h.frame(false, (s.end.x + FLAT.position.x) * 0.5, FLAT_DOOR.x, FLAT_DOOR.y, F3, 2.1, FLAT.position.x - s.end.x + 0.02)
	var wx := FLAT.position.x + 4.55   # a plain table to write at: thirty-one letters
	var wz := FLAT.position.y + 0.42
	_b(deco, "wood_dark", wx - 0.65, wx + 0.65, F3 + 0.73, F3 + 0.762, wz - 0.31, wz + 0.31)
	_b(deco, "wood_dark", wx - 0.60, wx + 0.60, F3 + 0.64, F3 + 0.73, wz - 0.26, wz + 0.27)
	for sx : float in [-0.58, 0.58]:
		for sz : float in [-0.25, 0.25]:
			_b(deco, "wood_dark", wx + sx - 0.025, wx + sx + 0.025, F3, F3 + 0.70, wz + sz - 0.025, wz + sz + 0.025)
	furn.solid_box("wood_light", Vector3(wx, F3 + 0.38, wz), Vector3(1.3, 0.76, 0.62))
	h.thing("chair_wood", 4.55, 1.05, Vector2(0, -1), 0.0, HomeKit.CUSHIONS[1])
	h.thing("note_sheet", 4.50, 0.48, Vector2(0.1, 1), 0.764)
	h.thing("bed_home", 4.9, 6.2, Vector2(0, -1), 0.0, HomeKit.QUILTS[2])
	h.thing("bookcase", 0.23, 3.6, Vector2(1, 0))
	h.thing("table_home", 2.7, 3.2, Vector2(0, 1))
	h.thing("chair_wood", 2.7, 2.42, Vector2(0, 1), 0.0, HomeKit.CUSHIONS[1])
	h.thing("tv_home", 2.2, FLAT.size.y - 0.24, Vector2(0, -1))
	h.thing("calendar", FLAT.size.x - 0.012, 2.6, Vector2(-1, 0), 1.55)
	h.thing("pictures", FLAT.size.x - 0.012, 4.2, Vector2(-1, 0), 1.6)
	h.thing("rug_home", 2.7, 3.3, Vector2(0, 1), 0.0, HomeKit.CUSHIONS[3])
	h.thing("boxes_home", 1.3, 5.6, Vector2(1, 0.2))
	flat.lamp(2.7, 3.2, 0.7, 6.0)
	flat.finish(geo, self, "Tseng")


## Uncle Bao's: a room of tin on the roof, foam and egg boxes inside, and in the middle of it the machine.
func _hut() -> void:
	var r := HUT
	var y0 := ROOF
	var y1 := ROOF + HUT_H
	var t := 0.1
	_b(shell, "tin_hut", r.position.x, HUT_DOOR.x, y0, y1, r.position.y, r.position.y + t)
	_b(shell, "tin_hut", HUT_DOOR.y, r.end.x, y0, y1, r.position.y, r.position.y + t)
	_b(shell, "tin_hut", HUT_DOOR.x, HUT_DOOR.y, y0 + 2.1, y1, r.position.y, r.position.y + t)
	_b(shell, "tin_hut", r.position.x, r.end.x, y0, y1, r.end.y - t, r.end.y)
	_b(shell, "tin_hut", r.position.x, r.position.x + t, y0, y1, r.position.y, r.end.y)
	_b(shell, "tin_hut", r.end.x - t, r.end.x, y0, y1, r.position.y, r.end.y)
	shell.box("tin_hut", Vector3(r.get_center().x, y1 + 0.10, r.get_center().y), Vector3(r.size.x + 0.7, 0.08, r.size.y + 0.8), Basis(Vector3.RIGHT, 0.035))
	hut = SideFlat.new(r.grow(-t), y0, HUT_H, 1, 66)
	hut.line([["n", HUT_DOOR.x, HUT_DOOR.y, y0, y0 + 2.1]], "wood_floor")
	var h := hut.home
	var w := hut.room.size.x
	var d := hut.room.size.y
	h.frame(true, r.position.y + t * 0.5, HUT_DOOR.x, HUT_DOOR.y, y0, 2.1, t + 0.04)
	h.thing("letters_wall", w - 0.012, 3.4, Vector2(-1, 0), 1.45)
	h.thing("sofa_home", 0.45, 3.2, Vector2(1, 0), 0.0, HomeKit.CUSHIONS[4])
	h.thing("tea_table", 1.65, 3.2, Vector2(1, 0))
	h.thing("bed_floor", 1.0, 5.4, Vector2(0, -1), 0.0, HomeKit.QUILTS[0])
	h.thing("fan_floor", 5.9, 5.6, Vector2(-0.7, -1))
	h.thing("chair_wood", 4.65, 5.1, Vector2(-0.55, -0.8), 0.0, HomeKit.CUSHIONS[4])
	for k in 5:
		h.thing("studio_foam", 0.9 + k * 1.15, d - 0.01, Vector2(0, -1), 1.75)
	for k in 2:
		h.thing("studio_foam", 0.01, 1.2 + k * 3.8, Vector2(1, 0), 1.75)
	h.thing("noticeboard", 1.7, 0.012, Vector2(0, 1), 1.5)
	hut.finish(geo, self, "Bao")
	# What is on the roof round it.
	street.part("tank", Transform3D(Basis.IDENTITY, Vector3(-320.6, ROOF, 45.4)), Color.WHITE, 0.4)
	furn.solid_box("steel_brushed", Vector3(-320.6, ROOF + 0.9, 45.4), Vector3(1.1, 1.8, 1.1))
	street.part("wash_line", Transform3D(Basis.IDENTITY, Vector3(-321.2, ROOF + 1.8, 38.6)), Color(0.72, 0.70, 0.66), 0.3)
	street.part("pots_row", Transform3D(Basis(Vector3.UP, PI), Vector3(-329.0, ROOF, 38.2)), Color.WHITE, 0.3)
	street.part("ac_ground", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-329.4, ROOF, 43.0)), Color.WHITE, 0.5)
#endregion


#region Roofs and stairs
## A steel stair, open treads between two stringers, a rail on [param rail] side(s).
func _steel(a: Vector3, b: Vector3, width: float) -> void:
	InteriorKit.flight(geo, MeshKit.new(), "stair_steel", a, b, width, 4)
	var run := b - a
	var flat_ := Vector3(run.x, 0, run.z)
	var side := Vector3(-flat_.z, 0, flat_.x).normalized() * width * 0.5
	var n := int(run.y / 0.19)
	for k in n:
		var c := a + run * ((k + 0.7) / n)
		deco.box("stair_steel", Vector3(c.x, a.y + run.y * (k + 1.0) / n - 0.02, c.z), Vector3(width, 0.035, 0.26) if absf(run.z) > absf(run.x) else Vector3(0.26, 0.035, width))
	for s : float in [-1.0, 1.0]:
		deco.tube("stair_steel", a + side * s + Vector3(0, 0.02, 0), b + side * s + Vector3(0, 0.02, 0), 0.055, 6)
		deco.tube("stair_steel", a + side * s + Vector3(0, 0.95, 0), b + side * s + Vector3(0, 0.95, 0), 0.022, 6)
		for k in 6:
			var p := a.lerp(b, k / 5.0) + side * s
			deco.tube("stair_steel", p, p + Vector3(0, 0.95, 0), 0.018, 5)


func _roofs() -> void:
	_steel(STAIR_A[0], STAIR_A[1], 1.1)
	_b(shell, "steel_brushed", -335.35, -334.2, ROOF - 0.08, ROOF, 25.8, 27.6)
	for q : Array in [[Vector3(-335.33, ROOF, 25.9), Vector3(-335.33, ROOF, 27.6)], [Vector3(-335.33, ROOF, 27.58), Vector3(-334.2, ROOF, 27.58)]]:
		deco.tube("stair_steel", (q[0] as Vector3) + Vector3(0, 0.95, 0), (q[1] as Vector3) + Vector3(0, 0.95, 0), 0.022, 6)
	furn.solid_box("black_metal", Vector3(-335.36, ROOF + 0.5, 26.7), Vector3(0.05, 1.0, 1.8))
	furn.solid_box("black_metal", Vector3(-334.8, ROOF + 0.5, 27.62), Vector3(1.1, 1.0, 0.05))
	for z : float in [26.0, 27.4]:
		deco.box("stair_steel", Vector3(-335.2, ROOF * 0.5 - 0.05, z), Vector3(0.09, ROOF - 0.1, 0.09))
	_steel(STAIR_B[0], STAIR_B[1], 1.15)
	_b(shell, "steel_brushed", -335.7, -334.0, ROOF - 0.08, ROOF, WORKS.end.y, 63.55)
	furn.solid_box("black_metal", Vector3(-334.85, ROOF + 0.5, 63.57), Vector3(1.7, 1.0, 0.05))
	deco.tube("stair_steel", Vector3(-335.7, ROOF + 0.95, 63.54), Vector3(-334.0, ROOF + 0.95, 63.54), 0.022, 6)
	deco.box("stair_steel", Vector3(-335.6, ROOF * 0.5 - 0.05, 63.45), Vector3(0.09, ROOF - 0.1, 0.09))
	# Two planks over the lane, and the forty under them.
	var pc := (PLANKS.x + PLANKS.y) * 0.5
	furn.solid_box("wood_light", Vector3(pc, ROOF + 0.02, 35.85), Vector3(PLANKS.y - PLANKS.x, 0.06, 3.9))
	for k in 2:
		deco.box("wood_light", Vector3(pc + (k - 0.5) * 0.56, ROOF + 0.028, 35.85), Vector3(0.50, 0.045, 3.9), Basis(Vector3.UP, 0.02 * (k * 2 - 1)))
	# Parapets: knee-high and a hand more, open where one comes over.
	var walls := [[BAO.position.x, PLANKS.x - 0.1, 37.4, 37.58], [PLANKS.y + 0.1, BAO.end.x, 37.4, 37.58], [WORKS.position.x, BAO.position.x, 37.4, 37.58], [TSENG.end.x, WORKS.end.x, 37.4, 37.58],
		[WORKS.position.x, WORKS.position.x + 0.18, 37.4, 62.0], [WORKS.end.x - 0.18, WORKS.end.x, 37.4, 62.0], [-333.9, WORKS.end.x, 61.82, 62.0]]
	for w : Array in walls:
		_b(shell, "old_raw", w[0], w[1], ROOF, ROOF + 0.82, w[2], w[3])
		_b(deco, "concrete", float(w[0]) - 0.03, float(w[1]) + 0.03, ROOF + 0.82, ROOF + 0.88, float(w[2]) - 0.03, float(w[3]) + 0.03)
	# On the workshops' roof.
	for q : Array in [["tank", Vector3(-307.5, ROOF, 52.0), 0.0], ["shed_tin", Vector3(-331.0, ROOF, 58.0), PI * 0.5], ["ac_ground", Vector3(-312.0, ROOF, 49.0), 0.4], ["ac_ground", Vector3(-313.6, ROOF, 49.2), 0.2], ["antenna", Vector3(-305.4, ROOF, 60.4), 0.0]]:
		street.part(q[0], Transform3D(Basis(Vector3.UP, q[2]), q[1]), Color.WHITE, 0.5)
	furn.solid_box("steel_brushed", Vector3(-307.5, ROOF + 0.9, 52.0), Vector3(1.1, 1.8, 1.1))
	furn.solid_box("steel_brushed", Vector3(-312.8, ROOF + 0.4, 49.1), Vector3(2.8, 0.8, 0.7))


func _yard() -> void:
	var y := YARD
	for w : Array in [[y.position.x, y.position.x + 0.22, y.position.y, y.end.y], [y.position.x, y.end.x, y.end.y - 0.22, y.end.y], [y.end.x - 0.22, y.end.x, y.position.y, GATE.x], [y.end.x - 0.22, y.end.x, GATE.y, y.end.y], [WORKS.end.x, y.end.x, y.position.y - 0.2, y.position.y]]:
		_b(shell, "old_raw", w[0], w[1], G, WALL_H, w[2], w[3])
		_b(deco, "concrete", float(w[0]) - 0.04, float(w[1]) + 0.04, WALL_H, WALL_H + 0.08, float(w[2]) - 0.04, float(w[3]) + 0.04)
	for z : float in [GATE.x - 0.2, GATE.y + 0.2]:
		_b(shell, "concrete", y.end.x - 0.34, y.end.x + 0.12, G, WALL_H + 0.3, z - 0.2, z + 0.2)
	_b(deco, "asphalt", y.position.x + 0.3, y.end.x - 0.3, G + 0.004, G + 0.016, y.position.y + 0.1, y.end.y - 0.3)
	_b(deco, "steel_brushed", y.end.x - 0.02, y.end.x + 0.06, G, G + 0.025, GATE.x, GATE.y + 5.2)
	# The generator under a bit of tin; a shelf on the wall where a loudspeaker might stand.
	street.part("genset_petrol", Transform3D(Basis(Vector3.UP, 0.12), GENSET), Color.WHITE, 0.3)
	furn.solid_box("steel_brushed", GENSET + Vector3(0, 0.41, 0), Vector3(0.94, 0.82, 0.66))
	_b(deco, "steel_brushed", SPEAKER.x - 0.36, SPEAKER.x + 0.36, SPEAKER.y - 0.42, SPEAKER.y - 0.39, 62.0, 62.62)
	for s : float in [-0.3, 0.3]:
		deco.tube("steel_brushed", Vector3(SPEAKER.x + s, SPEAKER.y - 0.42, 62.6), Vector3(SPEAKER.x + s, SPEAKER.y - 0.85, 62.02), 0.018, 5)
	street.part("pallet", Transform3D(Basis(Vector3.UP, 0.2), Vector3(-306.0, G, 63.6)), Color.WHITE, 0.4)
	street.part("drum", Transform3D(Basis.IDENTITY, Vector3(-304.0, G, 63.4)), Color(0.12, 0.30, 0.46), 0.6)


func _lane() -> void:
	# Drains, bins and what has blown in; nothing that one of forty could fall over.
	for x : float in [-333.0, -324.0, -315.0, -306.5]:
		street.part("drain", Transform3D(Basis.IDENTITY, Vector3(x, G + 0.012, 34.75)), Color.WHITE, 0.6)
	for p : Vector3 in [Vector3(-330.5, 0.02, 36.6), Vector3(-321.0, 0.02, 35.2), Vector3(-311.2, 0.02, 36.8), Vector3(-300.6, 0.02, 45.0), Vector3(-299.0, 0.02, 57.0)]:
		street.part("litter_paper", Transform3D(Basis(Vector3.UP, p.x), p), Color.WHITE, 0.4)
	for q : Array in [["gas", Vector3(-335.2, G, 37.1), 0.0], ["pots_corner", Vector3(-308.6, G, 37.1), PI], ["bicycle", Vector3(-331.6, G, 37.05), 0.0]]:
		street.part(q[0], Transform3D(Basis(Vector3.UP, q[2]), q[1]), Color.WHITE, 0.6)
#endregion


#region Doors
func _doors() -> void:
	door = InteriorKit.door(Vector3(HER_DOOR.x, G, 37.5), HER_DOOR.y - HER_DOOR.x, 2.5, 90.0, 0.0, StandardMaterial3D.new(), true)
	door.name = "TsengDoor"
	HomeKit.hang_door(door, HER_DOOR.y - HER_DOOR.x, 2.5, Color(0.40, 0.12, 0.10))
	door.breakable = false
	door.forceable = false
	door.interaction_text_when_locked = "Locked from the inside, twice"
	InteriorKit.iron(door)
	add_child(door)
	flat_door = InteriorKit.door(Vector3((STAIR.end.x + FLAT.position.x) * 0.5, F3, FLAT_DOOR.x), 1.0, 2.1, 0.0, 90.0, StandardMaterial3D.new())
	flat_door.name = "TsengFlatDoor"
	HomeKit.hang_door(flat_door, 1.0, 2.1, HomeKit.DOORS[2])
	flat_door.breakable = false
	InteriorKit.iron(flat_door, true)
	add_child(flat_door)
	var way := NavigationLink3D.new()   # (the doorway is too narrow for the street's mesh)
	way.name = "TsengFlatWay"
	add_child(way)
	way.global_position = Vector3((STAIR.end.x + FLAT.position.x) * 0.5, F3, (FLAT_DOOR.x + FLAT_DOOR.y) * 0.5)
	way.start_position = Vector3(1.2, 0.1, 0)
	way.end_position = Vector3(-1.1, 0.1, 0)


func _gate() -> void:
	gate = StaticBody3D.new()
	gate.name = "YardGate"
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.10, 2.5, GATE.y - GATE.x + 0.1)
	cs.shape = bs
	cs.position.y = 1.25
	gate.add_child(cs)
	var mi := StreetKit.single("gate_slide", Color(0.30, 0.34, 0.36), 0.6)
	mi.rotation.y = PI * 0.5
	mi.scale = Vector3(1.0, 1.12, 1.0)
	gate.add_child(mi)
	add_child(gate)
	link = NavigationLink3D.new()
	link.name = "YardGateLink"
	add_child(link)
	link.global_position = Vector3(YARD.end.x, G, (GATE.x + GATE.y) * 0.5)
	link.start_position = Vector3(1.5, 0.1, 0)
	link.end_position = Vector3(-1.5, 0.1, 0)
	set_gate(1.0)


## [param shut] 1: across the way in; 0: rolled back along the wall outside.
func set_gate(shut: float) -> void:
	gate_at = shut
	gate.position = Vector3(YARD.end.x + 0.02 + (0.10 if shut < 0.999 else 0.0), G, (GATE.x + GATE.y) * 0.5 + (1.0 - shut) * 4.75)
	link.enabled = shut < 0.2
#endregion


## In the yard, on its ground.
static func in_yard(p: Vector3) -> bool:
	return YARD.grow(-0.2).has_point(Vector2(p.x, p.z)) and p.y < 3.0


static func in_lane(p: Vector3) -> bool:
	return LANE.grow(0.6).has_point(Vector2(p.x, p.z)) and p.y < 3.2
