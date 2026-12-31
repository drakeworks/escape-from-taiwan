class_name YongheHigh
extends Node3D
## WP-215 (side_class): Yonghe High School (永和高中), across Zhulin Road from the temple lane. A three-storey block of classrooms with open corridors along its
## front, a court with two hoops, a platform for the morning assembly, a gate chained from the inside and a bicycle shed one can get in over.
## - One can go up its stair to the second floor's corridor, into class 3-2, and as far as the door of the broadcast room.
## - The rest is walls and curtains. Loudspeakers on the block and on two poles ([member horns]).
## Built like the town: a child of the landing, its collision under the landing's navigation region ([member nav_root]). Who is in it is SideClass's.

const G := 0.0
const ST := 3.6
const SITE := Rect2(-141.0, 36.3, 66.0, 33.2)          # x -141..-75, z 36.3..69.5
const GATE := Vector2(45.6, 50.6)                      # in the wall on Zhulin Road (z)
const SHED := Rect2(-140.7, 55.2, 2.7, 11.0)
const SHED_H := 2.05
const WALL_H := 2.2
const BOX := Vector3(-141.62, G, 60.2)                 # the transformer outside, by the wall: one gets up on it
const FRONT_X := -95.0                                 # the corridors' outer edge
const ROOM_X := Vector2(-92.6, -84.0)                  # the rooms' front and back walls
const BLOCK_Z := Vector2(37.0, 67.4)
const STAIR_Z := Vector2(37.2, 42.0)
const CLASS_Z := Vector2(51.0, 60.0)                   # 3-2, on the second floor
const F2 := ST                                         # its floor
const TOP := ST * 3.0
const DOOR_FRONT := Vector2(51.9, 52.9)                # by the blackboard
const DOOR_H := 2.55                                   # (the walkers of the region's navigation need two metres and a half)
const DOOR_BACK := Vector2(58.2, 59.2)
const CLASS_WINDOWS := Vector2(53.6, 57.6)
const BROADCAST_DOOR := 61.6                           # z, of its left edge
const RACK := Vector3(-92.83, F2, 63.4)                # the tape rack, against the corridor's wall beside that door
const STAIR_IN := Vector2(37.45, 39.25)                  # the way in at the foot (z)
const STAIR_OUT := Vector2(39.95, 41.85)                 # out onto the corridor
const COURT := Rect2(-131.0, 42.0, 30.0, 24.0)
const STAGE := Rect2(-121.0, 36.6, 10.0, 3.6)
const POLES := [Vector3(-134.0, G, 67.6), Vector3(-104.0, G, 38.6)]
const DETAIL_RANGE := 170.0

var nav_root : Node3D
var geo : Node3D
var detail : Node3D
var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var street : StreetKit
var rooms : HomeKit                # what is in the classroom and the corridor (drawn when somebody is near)
var horns : Array[Vector3] = []    # where the loudspeakers' mouths are
var gate : Node3D                  # both leaves; shut, with a body
var gate_open := false
var chain : Node3D
var links : Array[NavigationLink3D] = []
var number : Label3D               # on the blackboard
var lamps : Array[OmniLight3D] = []
var desks : Array[Transform3D] = []   # the thirty-one places: the chair's, looking to the blackboard


func _ready() -> void:
	name = "YongheHigh"
	add_to_group(&"yonghe_high")
	deco.collide = false
	var mats := ["concrete", "concrete_dark", "terrazzo", "white_paint", "steel_brushed", "black_metal", "glass_clear", "wood_light", "wood_dark", "paving", "yellow_paint"]
	for k : MeshKit in [shell, furn, deco]:
		T101Materials.apply(k, mats)
	for t : Array in [["court_green", Color(0.16, 0.33, 0.24)], ["court_red", Color(0.46, 0.17, 0.13)], ["court_line", Color(0.80, 0.80, 0.76)], ["school_cream", Color(0.86, 0.8, 0.66)], ["school_trim", Color(0.55, 0.22, 0.15)],
			["bed_soil", Color(0.24, 0.18, 0.12)], ["rail_wood", Color(0.34, 0.22, 0.14)], ["plank", Color(0.5, 0.4, 0.28)], ["wood", Color(0.46, 0.32, 0.2)]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = t[1]
		m.roughness = 0.85
		for k : MeshKit in [shell, furn, deco]:
			k.set_material(t[0], m)
	var kits := [shell, furn, deco]
	StreetKit.clothe(kits, ST, ST, G, {"school_cream": "school", "school_trim": "school_red"})
	for k : MeshKit in kits:
		k.set_material("class_wall", StreetKit.wall_material("indoor_school", F2 + ST, ST, F2))
		k.set_material("stair_wall", StreetKit.wall_material("indoor_school", ST, ST, G))
	street = StreetKit.new(furn, 32)
	street.ground = G
	street.gf = ST
	street.st = ST
	street.use_storeys()
	rooms = HomeKit.new(furn, deco, 302)
	rooms.begin(Vector3(FRONT_X, F2, CLASS_Z.x), 1.0, ROOM_X.y - FRONT_X, 16.0, ST - 0.3, 2)
	geo = Node3D.new()
	geo.name = "HighGeometry"
	(nav_root if nav_root else self).add_child(geo)
	detail = Node3D.new()
	detail.name = "Detail"
	add_child(detail)
	_walls()
	_yard()
	_shed()
	_block()
	_stair()
	_classroom()
	_corridor()
	_horns()
	rooms.finish(self, "ClassRooms")
	shell.build_into(geo, "HighShell", true, 1)
	furn.build_into(geo, "HighFurniture", true, 1)
	deco.build_into(detail, "Detail", false)
	VisibilityLimiter.attach(detail, DETAIL_RANGE)
	street.build_into(self, "Street")
	_gate()


#region Outside
func _walls() -> void:
	var s := SITE
	for seg : Vector2 in [Vector2(s.position.y, GATE.x), Vector2(GATE.y, s.end.y)]:
		var c := (seg.x + seg.y) * 0.5
		shell.box("school_cream", Vector3(s.position.x, WALL_H * 0.5, c), Vector3(0.28, WALL_H, seg.y - seg.x))
		deco.box("school_trim", Vector3(s.position.x, WALL_H + 0.05, c), Vector3(0.36, 0.10, seg.y - seg.x))
	for z : float in [GATE.x - 0.25, GATE.y + 0.25]:
		furn.solid_box("school_trim", Vector3(s.position.x, 1.5, z), Vector3(0.62, 3.0, 0.62))
		deco.box("school_trim", Vector3(s.position.x, 1.5, z), Vector3(0.62, 3.0, 0.62))
		deco.box("concrete", Vector3(s.position.x, 3.04, z), Vector3(0.72, 0.10, 0.72))
	for w : Array in [[Vector3(s.get_center().x, 0, s.position.y), Vector3(s.size.x, 0, 0.24)], [Vector3(s.get_center().x, 0, s.end.y), Vector3(s.size.x, 0, 0.24)], [Vector3(s.end.x, 0, s.get_center().y), Vector3(0.24, 0, s.size.y)]]:
		shell.box("school_cream", (w[0] as Vector3) + Vector3(0, 1.4, 0), (w[1] as Vector3) + Vector3(0, 2.8, 0))
		deco.box("school_trim", (w[0] as Vector3) + Vector3(0, 2.85, 0), (w[1] as Vector3) + Vector3(0.08, 0.10, 0.08))
	# Its name, on the wall by the gate.
	deco.box("concrete_dark", Vector3(s.position.x - 0.16, 1.25, GATE.y + 2.75), Vector3(0.06, 1.15, 3.9))
	for t : Array in [["市立永和高級中學", 1.52, 88, Color(0.88, 0.72, 0.34)], ["YONGHE HIGH SCHOOL", 1.02, 46, Color(0.86, 0.84, 0.78)]]:
		var l := Label3D.new()
		l.text = t[0]
		l.font = preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
		l.font_size = t[2]
		l.pixel_size = 0.005
		l.modulate = t[3]
		l.outline_size = 0
		l.shaded = true
		l.double_sided = false
		l.position = Vector3(s.position.x - 0.195, t[1], GATE.y + 2.75)
		l.rotation.y = -PI * 0.5
		l.visibility_range_end = 70.0
		add_child(l)
	# What one gets up on, outside; a tree over the wall.
	furn.solid_box("steel_brushed", BOX + Vector3(0, 0.52, 0), Vector3(0.9, 1.04, 1.5))
	var green := StandardMaterial3D.new()
	green.albedo_color = Color(0.20, 0.34, 0.26)
	green.roughness = 0.55
	deco.set_material("transformer", green)
	deco.box("concrete", BOX + Vector3(0, 0.06, 0), Vector3(1.0, 0.12, 1.6))
	deco.box("transformer", BOX + Vector3(0, 0.57, 0), Vector3(0.84, 0.90, 1.42))
	deco.box("transformer", BOX + Vector3(0, 1.035, 0), Vector3(0.92, 0.05, 1.5))
	for k in 5:
		deco.box("black_metal", BOX + Vector3(-0.425, 0.42 + k * 0.05, -0.32), Vector3(0.01, 0.018, 0.40))
	deco.box("yellow_paint", BOX + Vector3(-0.426, 0.74, 0.30), Vector3(0.008, 0.22, 0.22))


func _yard() -> void:
	var c := COURT
	deco.box("court_red", Vector3(c.get_center().x, 0.008, c.get_center().y), Vector3(c.size.x, 0.016, c.size.y))
	deco.box("court_green", Vector3(c.get_center().x, 0.016, c.get_center().y), Vector3(c.size.x - 3.0, 0.016, c.size.y - 6.0))
	var r := c.grow_individual(-1.6, -3.1, -1.6, -3.1)
	for l : Array in [[Vector2(r.get_center().x, r.position.y), Vector2(r.size.x, 0.06)], [Vector2(r.get_center().x, r.end.y), Vector2(r.size.x, 0.06)], [Vector2(r.position.x, r.get_center().y), Vector2(0.06, r.size.y)],
			[Vector2(r.end.x, r.get_center().y), Vector2(0.06, r.size.y)], [r.get_center(), Vector2(0.06, r.size.y)], [Vector2(r.position.x + 5.0, r.get_center().y), Vector2(0.06, 4.6)], [Vector2(r.end.x - 5.0, r.get_center().y), Vector2(0.06, 4.6)],
			[Vector2(r.position.x + 2.5, r.get_center().y - 2.3), Vector2(5.0, 0.06)], [Vector2(r.position.x + 2.5, r.get_center().y + 2.3), Vector2(5.0, 0.06)], [Vector2(r.end.x - 2.5, r.get_center().y - 2.3), Vector2(5.0, 0.06)], [Vector2(r.end.x - 2.5, r.get_center().y + 2.3), Vector2(5.0, 0.06)]]:
		deco.box("court_line", Vector3((l[0] as Vector2).x, 0.028, (l[0] as Vector2).y), Vector3((l[1] as Vector2).x, 0.004, (l[1] as Vector2).y))
	for k in 24:   # the middle's circle
		var a := k * TAU / 24.0
		deco.box("court_line", Vector3(r.get_center().x + cos(a) * 1.8, 0.028, r.get_center().y + sin(a) * 1.8), Vector3(0.06, 0.004, 0.48), Basis(Vector3.UP, -a))
	for sx : float in [-1.0, 1.0]:
		var at := Vector3(r.get_center().x + sx * (r.size.x * 0.5 + 0.75), G, r.get_center().y)
		street.part("hoop", Transform3D(Basis(Vector3.UP, -sx * PI * 0.5), at), Color.WHITE, 0.35)
		furn.solid_box("steel_brushed", at + Vector3(0, 1.2, 0), Vector3(0.4, 2.4, 0.4))
	# The platform for the morning assembly: three steps, a roof on four posts, the flag behind.
	var s := STAGE
	shell.box("terrazzo", Vector3(s.get_center().x, 0.45, s.get_center().y), Vector3(s.size.x, 0.9, s.size.y))
	for k in 3:
		shell.box("terrazzo", Vector3(s.end.x + 0.18 + k * 0.32, (0.9 - 0.3 * (k + 1)) * 0.5 + 0.075, s.get_center().y), Vector3(0.36, 0.9 - 0.3 * (k + 1) + 0.15, 1.8))
	for x : float in [s.position.x + 0.3, s.end.x - 0.3]:
		for z : float in [s.position.y + 0.3, s.end.y - 0.3]:
			furn.solid_box("white_paint", Vector3(x, 2.35, z), Vector3(0.22, 2.9, 0.22))
			deco.box("white_paint", Vector3(x, 2.35, z), Vector3(0.22, 2.9, 0.22))
	deco.box("school_trim", Vector3(s.get_center().x, 3.90, s.get_center().y), Vector3(s.size.x + 0.8, 0.22, s.size.y + 0.7))
	street.part("flag", Transform3D(Basis(Vector3.UP, 0.4), Vector3(s.position.x - 1.6, G, s.get_center().y)), Color.WHITE, 0.4)
	furn.solid_box("steel_brushed", Vector3(s.position.x - 1.6, 1.5, s.get_center().y), Vector3(0.2, 3.0, 0.2))
	# Camphor trees along the back wall and by the block, in their beds.
	for p : Vector3 in [Vector3(-126.0, G, 68.0), Vector3(-115.0, G, 68.0), Vector3(-99.0, G, 67.8), Vector3(-80.0, G, 46.0), Vector3(-80.0, G, 60.0), Vector3(-137.0, G, 39.5)]:
		furn.solid_box("wood", p + Vector3(0, 1.5, 0), Vector3(0.45, 3.0, 0.45))
		street.part("tree_camphor", Transform3D(Basis(Vector3.UP, p.x * 1.3) * Basis.from_scale(Vector3.ONE * (0.80 + fposmod(p.x * 0.37, 0.25))), p), Color.WHITE, 0.3)
		deco.box("bed_soil", p + Vector3(0, 0.05, 0), Vector3(1.5, 0.10, 1.5))
	for k in 3:
		street.part("park_bench", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-97.3, G, 45.0 + k * 7.0)), Color.WHITE, 0.4)
	for p : Vector3 in [Vector3(-124.0, 0.02, 47.0), Vector3(-108.0, 0.02, 61.0), Vector3(-135.0, 0.02, 45.0), Vector3(-98.0, 0.02, 52.0)]:
		street.part("litter_paper", Transform3D(Basis(Vector3.UP, p.x), p), Color.WHITE, 0.4)


func _shed() -> void:
	var s := SHED
	for k in 4:
		var z := s.position.y + 0.3 + k * (s.size.y - 0.6) / 3.0
		furn.solid_box("steel_brushed", Vector3(s.end.x - 0.1, SHED_H * 0.5, z), Vector3(0.10, SHED_H, 0.10))
		deco.box("steel_brushed", Vector3(s.end.x - 0.1, SHED_H * 0.5, z), Vector3(0.08, SHED_H, 0.08))
		deco.box("steel_brushed", Vector3(s.get_center().x, SHED_H - 0.06, z), Vector3(s.size.x, 0.06, 0.06))
	var tin := StreetKit.wall_material("tin_green", SHED_H, 1.0, 0.0)
	shell.set_material("shed_tin", tin)
	shell.box("shed_tin", Vector3(s.get_center().x, SHED_H + 0.02, s.get_center().y), Vector3(s.size.x + 0.2, 0.06, s.size.y))
	for k in 13:
		if k in [4, 5, 10]:
			continue
		var tilt := 0.0 if k != 7 else 1.2
		street.part("bicycle", Transform3D(Basis(Vector3.UP, 0.10 * sin(k * 2.1)) * Basis(Vector3.RIGHT, 0.10 + tilt), Vector3(s.get_center().x + 0.15, G + (0.02 if tilt == 0.0 else 0.25), s.position.y + 0.55 + k * 0.80)), [Color(0.20, 0.30, 0.46), Color(0.50, 0.12, 0.10), Color(0.72, 0.72, 0.70), Color(0.12, 0.13, 0.14)][k % 4], 0.45)
	furn.solid_box("steel_brushed", Vector3(s.get_center().x, 0.45, s.position.y + 1.3), Vector3(1.8, 0.9, 2.4))
	furn.solid_box("steel_brushed", Vector3(s.get_center().x, 0.45, s.end.y - 2.6), Vector3(1.8, 0.9, 4.6))


## The gate: two sliding leaves of bars, a chain through the middle, on the inside.
func _gate() -> void:
	gate = Node3D.new()
	gate.name = "SchoolGate"
	(nav_root if nav_root else self).add_child(gate)
	gate.position = Vector3(SITE.position.x + 0.05, G, (GATE.x + GATE.y) * 0.5)
	for side : float in [-1.0, 1.0]:
		var leaf := StaticBody3D.new()
		leaf.name = "Leaf%d" % int(side)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(0.08, 2.2, 2.5)
		cs.shape = bs
		cs.position.y = 1.1
		leaf.add_child(cs)
		var mi := StreetKit.single("gate_slide", Color(0.30, 0.42, 0.36), 0.35)
		mi.rotation.y = PI * 0.5
		mi.scale = Vector3(0.5, 1.0, 1.0)
		leaf.add_child(mi)
		leaf.position = Vector3(0, 0, side * 1.25)
		gate.add_child(leaf)
	chain = StreetKit.single("shutter_chain", Color.WHITE, 0.3)
	chain.name = "Chain"
	chain.scale = Vector3(1.0, 0.36, 1.0)
	chain.position = Vector3(0.10, 1.05, 0)
	chain.rotation.y = PI * 0.5
	gate.add_child(chain)
	var l := NavigationLink3D.new()
	l.name = "GateLink"
	l.enabled = false
	(nav_root.get_parent() if nav_root else self).add_child(l)
	l.global_position = Vector3(SITE.position.x, G, (GATE.x + GATE.y) * 0.5)
	l.start_position = Vector3(-1.4, 0.1, 0)
	l.end_position = Vector3(1.4, 0.1, 0)
	links.append(l)


## The chain off, both leaves back.
func open_gate(now := false) -> void:
	if gate_open:
		return
	gate_open = true
	chain.visible = false
	links[0].enabled = true
	for side : float in [-1.0, 1.0]:
		var leaf := gate.get_node("Leaf%d" % int(side)) as Node3D
		var to := side * 3.45
		if now:
			leaf.position.z = to
		else:
			var tw := create_tween()
			tw.tween_property(leaf, "position:z", to, 2.2).set_trans(Tween.TRANS_SINE)
	if !now:
		SideStory.sound(self, "res://assets/Audio/Taiwan/shutter_up.ogg", gate.global_position + Vector3(0, 1, 0), 6.0, -6.0)


func _horns() -> void:
	for p : Vector3 in POLES:
		furn.solid_box("steel_brushed", p + Vector3(0, 2.3, 0), Vector3(0.16, 4.6, 0.16))
		deco.cylinder("steel_brushed", p, 0.055, 0.05, 4.7, 8)
	for h : Array in [[Vector3(FRONT_X - 0.10, ST * 2.0 + 0.55, 46.5), Vector3(-1, 0, 0)], [Vector3(FRONT_X - 0.10, ST * 2.0 + 0.55, 57.0), Vector3(-1, 0, 0)],
			[Vector3(POLES[0].x + 0.05, 4.4, POLES[0].z - 0.05), Vector3(0.6, 0, -0.8)], [Vector3(POLES[1].x - 0.05, 4.4, POLES[1].z + 0.05), Vector3(-0.8, 0, 0.6)], [Vector3(ROOM_X.x - 0.03, F2 + 2.65, 54.6), Vector3(-1, 0, 0)]]:
		var n : Vector3 = h[1]
		var small : float = 0.7 if (h[0] as Vector3).x > FRONT_X + 1.0 else 1.0
		street.part("horn_school", Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)).scaled(Vector3.ONE * small), h[0]), Color.WHITE, 0.4)
		horns.append((h[0] as Vector3) + n * 0.4 * small)
#endregion


#region The block
func _slab(z0: float, z1: float, y0: float, y1: float) -> void:
	shell.box("school_cream", Vector3((ROOM_X.x + ROOM_X.y) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(ROOM_X.y - ROOM_X.x, y1 - y0, z1 - z0))


func _block() -> void:
	var b := BLOCK_Z
	_slab(STAIR_Z.y, CLASS_Z.x, G, TOP)                       # 3-1 and what is under and over it
	_slab(CLASS_Z.y, b.y, G, TOP)                             # the broadcast room
	_slab(CLASS_Z.x, CLASS_Z.y, G, F2 - 0.02)                 # under 3-2
	_slab(CLASS_Z.x, CLASS_Z.y, F2 + ST - 0.25, TOP)          # over it
	_slab(b.x, STAIR_Z.y, F2 + ST - 0.05, TOP)                # over the stair
	shell.box("school_cream", Vector3((ROOM_X.x + ROOM_X.y) * 0.5, F2, (b.x + STAIR_Z.x) * 0.5), Vector3(ROOM_X.y - ROOM_X.x, F2 * 2.0, STAIR_Z.x - b.x))
	shell.box("school_cream", Vector3(ROOM_X.y - 0.1, F2, (STAIR_Z.x + STAIR_Z.y) * 0.5), Vector3(0.2, F2 * 2.0, STAIR_Z.y - STAIR_Z.x))
	# 3-2's front and back walls, holes in them for its doors and windows.
	var wins : Array[Vector2] = [CLASS_WINDOWS]
	for w : Array in [[CLASS_Z.x, DOOR_FRONT.x, F2, F2 + ST], [DOOR_FRONT.y, CLASS_WINDOWS.x, F2, F2 + ST], [CLASS_WINDOWS.y, DOOR_BACK.x, F2, F2 + ST], [DOOR_BACK.y, CLASS_Z.y, F2, F2 + ST],
			[DOOR_FRONT.x, DOOR_FRONT.y, F2 + DOOR_H, F2 + ST], [DOOR_BACK.x, DOOR_BACK.y, F2 + DOOR_H, F2 + ST], [CLASS_WINDOWS.x, CLASS_WINDOWS.y, F2, F2 + 0.95], [CLASS_WINDOWS.x, CLASS_WINDOWS.y, F2 + 2.35, F2 + ST]]:
		shell.box("school_cream", Vector3(ROOM_X.x + 0.1, (float(w[2]) + float(w[3])) * 0.5 - 0.12, (float(w[0]) + float(w[1])) * 0.5), Vector3(0.2, float(w[3]) - float(w[2]) - 0.24, float(w[1]) - float(w[0])))
	for w : Array in [[CLASS_Z.x, 52.0, F2, F2 + ST], [59.0, CLASS_Z.y, F2, F2 + ST], [52.0, 59.0, F2, F2 + 0.95], [52.0, 59.0, F2 + 2.35, F2 + ST]]:
		shell.box("school_cream", Vector3(ROOM_X.y - 0.1, (float(w[2]) + float(w[3])) * 0.5 - 0.12, (float(w[0]) + float(w[1])) * 0.5), Vector3(0.2, float(w[3]) - float(w[2]) - 0.24, float(w[1]) - float(w[0])))
	shell.box("glass_clear", Vector3(ROOM_X.x + 0.1, F2 + 1.65, (CLASS_WINDOWS.x + CLASS_WINDOWS.y) * 0.5), Vector3(0.02, 1.4, CLASS_WINDOWS.y - CLASS_WINDOWS.x))
	shell.box("glass_clear", Vector3(ROOM_X.y - 0.1, F2 + 1.65, 55.5), Vector3(0.02, 1.4, 7.0))
	# The parapet round the roof; the stair's front with its two ways through.
	for r : Array in [[Vector3(FRONT_X + 0.05, TOP + 0.45, (b.x + b.y) * 0.5), Vector3(0.12, 0.9, b.y - b.x)], [Vector3(ROOM_X.y, TOP + 0.45, (b.x + b.y) * 0.5), Vector3(0.12, 0.9, b.y - b.x)],
			[Vector3((FRONT_X + ROOM_X.y) * 0.5, TOP + 0.45, b.x), Vector3(ROOM_X.y - FRONT_X, 0.9, 0.12)], [Vector3((FRONT_X + ROOM_X.y) * 0.5, TOP + 0.45, b.y), Vector3(ROOM_X.y - FRONT_X, 0.9, 0.12)]]:
		deco.box("school_trim", r[0], r[1])
	deco.box("concrete", Vector3((FRONT_X + ROOM_X.y) * 0.5, TOP + 0.02, (b.x + b.y) * 0.5), Vector3(ROOM_X.y - FRONT_X - 0.06, 0.05, b.y - b.x - 0.06))
	for w : Array in [[b.x, STAIR_IN.x, G, F2], [STAIR_IN.y, STAIR_Z.y, G, F2], [STAIR_IN.x, STAIR_IN.y, 2.6, F2], [b.x, STAIR_OUT.x, F2, F2 + ST], [STAIR_OUT.y, STAIR_Z.y, F2, F2 + ST], [STAIR_OUT.x, STAIR_OUT.y, F2 + 2.6, F2 + ST]]:
		shell.box("school_cream", Vector3(ROOM_X.x + 0.1, (float(w[2]) + float(w[3])) * 0.5, (float(w[0]) + float(w[1])) * 0.5), Vector3(0.2, float(w[3]) - float(w[2]), float(w[1]) - float(w[0])))
	# The corridors: slabs, columns, parapets with a red cap; what looks out onto them.
	for k in 3:
		var y := ST * (k + 1)
		shell.box("terrazzo" if k < 2 else "concrete", Vector3((FRONT_X + ROOM_X.x) * 0.5, y - 0.13, (b.x + b.y) * 0.5), Vector3(ROOM_X.x - FRONT_X, 0.26, b.y - b.x))
		deco.box("school_trim", Vector3(FRONT_X - 0.02, y - 0.13, (b.x + b.y) * 0.5), Vector3(0.06, 0.32, b.y - b.x + 0.04))
		if k < 2:
			for r : Array in [[Vector3(FRONT_X + 0.07, y + 0.5, (b.x + b.y) * 0.5), Vector3(0.14, 1.0, b.y - b.x)], [Vector3((FRONT_X + ROOM_X.x) * 0.5, y + 0.5, b.x + 0.07), Vector3(ROOM_X.x - FRONT_X, 1.0, 0.14)],
					[Vector3((FRONT_X + ROOM_X.x) * 0.5, y + 0.5, b.y - 0.07), Vector3(ROOM_X.x - FRONT_X, 1.0, 0.14)]]:
				shell.box("school_cream", r[0], r[1])
				deco.box("school_trim", (r[0] as Vector3) + Vector3(0, 0.53, 0), (r[1] as Vector3) * Vector3(1, 0, 1) + Vector3(0.06, 0.07, 0.06))
	for z : float in [37.2, 41.6, 46.2, 50.8, 55.4, 60.0, 63.6, 67.2]:
		shell.box("school_cream", Vector3(FRONT_X + 0.2, TOP * 0.5, z), Vector3(0.36, TOP, 0.36))
	for k in 3:
		for bay : Array in [[42.2, 8.6], [51.2, 8.6], [60.2, 7.0]]:
			if k == 1 and bay[0] == 51.2:
				continue   # 3-2: real ones
			_bay(float(bay[0]), float(bay[1]), ST * k, k == 1 and bay[0] == 60.2)
	# The back: windows on every floor.
	var at := StreetKit.along_z(b.x, b.y, ROOM_X.y, 1.0)
	for k in 3:
		for n in 7:
			var x := 2.2 + n * 4.3
			if k == 1 and b.y - x > CLASS_Z.x and b.y - x < CLASS_Z.y:
				continue
			street.part("win_strip" if (n + k) % 2 else "win_strip_b", StreetKit.at_wall(at, x, ST * k + 0.95, 0.10), Color.WHITE, 0.4)


## A classroom's front as one sees it from the corridor: a door, two windows, its number over the door.
func _bay(z0: float, long: float, y: float, broadcast: bool) -> void:
	var turn := Basis(Vector3.UP, -PI * 0.5)
	var x := ROOM_X.x - 0.01
	if broadcast:
		return   # (its own: _corridor)
	for z : float in [z0 + 0.9, z0 + long - 1.0]:
		street.part("class_door", Transform3D(turn, Vector3(x, y + 0.01, z)), Color(0.42, 0.50, 0.44), 0.4)
	street.part("win_strip" if int(z0 + y) % 2 else "win_strip_b", Transform3D(turn * Basis.from_scale(Vector3((long - 4.2) / 2.6, 0.88, 1.0)), Vector3(x - 0.06, y + 0.96, z0 + long * 0.5)), Color.WHITE, 0.4)


func _stair() -> void:
	var zs := Vector2(38.35, 40.90)
	var west := ROOM_X.x + 2.0
	var east := ROOM_X.y - 2.7
	var mid := F2 * 0.5
	InteriorKit.flight(geo, deco, "terrazzo", Vector3(west, G, zs.x), Vector3(east, mid, zs.x), 2.2, 11)
	InteriorKit.flight(geo, deco, "terrazzo", Vector3(east, mid, zs.y), Vector3(west, F2, zs.y), 2.2, 11)
	shell.box("terrazzo", Vector3((east + ROOM_X.y) * 0.5 - 0.1, mid - 0.1, 39.6), Vector3(ROOM_X.y - east - 0.2, 0.2, 4.8))
	shell.box("terrazzo", Vector3((ROOM_X.x + west) * 0.5, F2 - 0.1, 40.85), Vector3(west - ROOM_X.x, 0.2, 2.3))
	shell.box("stair_wall", Vector3((west + east) * 0.5, F2 * 0.5 + 0.5, 39.63), Vector3(east - west, F2 + 1.0, 0.16))
	shell.box("stair_wall", Vector3((ROOM_X.x + west) * 0.5 + 0.1, F2 + 0.5, 39.63), Vector3(west - ROOM_X.x - 0.2, 1.0, 0.16))   # over the foot of the stair: a wall at the landing's edge
	shell.box("concrete", Vector3((west + east) * 0.5 + 0.6, mid * 0.5 - 0.2, zs.y), Vector3(east - west - 1.6, mid - 0.4, 2.2))   # the space under the second flight
	StreetKit.line_room(deco, "stair_wall", Rect2(ROOM_X.x + 0.2, STAIR_Z.x, ROOM_X.y - ROOM_X.x - 0.4, STAIR_Z.y - STAIR_Z.x), G, F2 + ST - 0.05, [["w", STAIR_IN.x, STAIR_IN.y, G, 2.6], ["w", STAIR_OUT.x, STAIR_OUT.y, F2, F2 + 2.6]])
	deco.box("terrazzo", Vector3((ROOM_X.x + ROOM_X.y) * 0.5, 0.006, 39.6), Vector3(ROOM_X.y - ROOM_X.x - 0.36, 0.012, 4.76))
	street.part("noticeboard", Transform3D(Basis.IDENTITY, Vector3(-88.4, 1.75, STAIR_Z.x + 0.02)), Color.WHITE, -0.2)
	street.part("troffer", Transform3D(Basis.IDENTITY, Vector3(-88.4, F2 + ST - 0.07, 39.6)), Color.WHITE, -0.2)


func _classroom() -> void:
	var z0 := CLASS_Z.x
	var x0 := ROOM_X.x + 0.2
	var x1 := ROOM_X.y - 0.2
	var cx := (x0 + x1) * 0.5
	var top := F2 + ST - 0.26
	StreetKit.line_room(deco, "class_wall", Rect2(x0, z0, x1 - x0, CLASS_Z.y - z0), F2, top, [["w", DOOR_FRONT.x, DOOR_FRONT.y, F2, F2 + DOOR_H], ["w", CLASS_WINDOWS.x, CLASS_WINDOWS.y, F2 + 0.95, F2 + 2.35], ["w", DOOR_BACK.x, DOOR_BACK.y, F2, F2 + DOOR_H], ["e", 52.0, 59.0, F2 + 0.95, F2 + 2.35]])
	deco.box("terrazzo", Vector3(cx, F2 + 0.006, (z0 + CLASS_Z.y) * 0.5), Vector3(x1 - x0, 0.012, CLASS_Z.y - z0))
	deco.box("white_paint", Vector3(cx, top - 0.005, (z0 + CLASS_Z.y) * 0.5), Vector3(x1 - x0, 0.01, CLASS_Z.y - z0))
	var s := rooms.street
	s.part("board_exam", Transform3D(Basis.IDENTITY, Vector3(cx, F2 + 0.92, z0 + 0.01)), Color.WHITE, -0.4)
	number = Label3D.new()
	number.name = "ExamNumber"
	number.font = load("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
	number.font_size = 96
	number.pixel_size = 0.0052
	number.outline_size = 0
	number.shaded = true
	number.double_sided = false
	number.modulate = Color(0.90, 0.92, 0.88)
	number.text = "23"
	number.position = Vector3(cx + 0.94, F2 + 1.36, z0 + 0.045)
	number.visibility_range_end = 25.0
	add_child(number)
	# The teacher's desk on its step; thirty-one places: five rows of six, and one by the front door for the monitor.
	shell.box("wood_light", Vector3(cx, F2 + 0.08, z0 + 0.75), Vector3(5.4, 0.16, 1.4))
	s.part("desk", Transform3D(Basis(Vector3.UP, 0.0) * Basis.from_scale(Vector3(0.8, 1, 0.8)), Vector3(cx + 1.4, F2 + 0.17, z0 + 0.95)), Color.WHITE, -0.3)
	furn.solid_box("wood_dark", Vector3(cx + 1.4, F2 + 0.54, z0 + 0.95), Vector3(1.1, 0.76, 0.6))
	for row in 5:
		for col in 6:
			desks.append(_desk(Vector3(x0 + 1.55 + col * 1.12, F2 + 0.012, z0 + 3.0 + row * 1.24), float(row * 6 + col)))
	desks.append(_desk(Vector3(x0 + 1.0, F2 + 0.012, z0 + 1.75), 30.0, PI * 0.5 * 0.0))
	# Curtains drawn, on both sides; notices along the back; brooms, a bin; the fans.
	for k in 2:
		s.part("curtains_home", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(1.02, 1, 1)), Vector3(x0 + 0.03, F2 + 0.95, 54.6 + k * 2.0)), Color(0.36, 0.50, 0.44), -0.3)
		deco.box("curtain_cloth", Vector3(x0 + 0.05, F2 + 1.62, 54.6 + k * 2.0), Vector3(0.02, 1.36, 1.98))
	for k in 4:
		deco.box("curtain_cloth", Vector3(x1 - 0.05, F2 + 1.62, 52.9 + k * 1.75), Vector3(0.03, 1.46, 1.72), Basis(Vector3.UP, 0.02 * (k % 2)))
		s.part("curtains_home", Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis.from_scale(Vector3(0.88, 1, 1)), Vector3(x1 - 0.03, F2 + 0.95, 52.9 + k * 1.75)), Color(0.36, 0.50, 0.44), -0.3)
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.30, 0.42, 0.37)
	cloth.roughness = 0.95
	cloth.backlight_enabled = true
	cloth.backlight = Color(0.22, 0.30, 0.26)
	deco.set_material("curtain_cloth", cloth)
	for x : float in [-2.2, 0.0, 2.2]:
		s.part("noticeboard", Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3(1.15, 1.1, 1.0)), Vector3(cx + x, F2 + 1.72, CLASS_Z.y - 0.02)), Color.WHITE, -0.4)
	for z : float in [54.0, 57.4]:
		s.part("fan_wall", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x1 - 0.01, F2 + 2.72, z)), Color.WHITE, -0.4)
		s.part("troffer", Transform3D(Basis.IDENTITY, Vector3(cx - 1.6, top - 0.02, z)), Color.WHITE, -0.4)
		s.part("troffer", Transform3D(Basis.IDENTITY, Vector3(cx + 1.6, top - 0.02, z)), Color.WHITE, -0.4)
	s.part("water_jugs", Transform3D(Basis(Vector3.UP, PI), Vector3(x1 - 0.9, F2 + 0.012, CLASS_Z.y - 0.32)), Color.WHITE, -0.3)
	s.part("boxes_home", Transform3D(Basis(Vector3.UP, PI), Vector3(cx - 1.2, F2 + 0.012, CLASS_Z.y - 0.30)), Color.WHITE, -0.3)
	furn.solid_box("wood", Vector3(cx + 0.6, F2 + 0.3, CLASS_Z.y - 0.3), Vector3(6.4, 0.6, 0.5))
	for d : Array in [[DOOR_FRONT, 1.0], [DOOR_BACK, -1.0]]:   # its doors, pushed back along the wall outside
		var dv : Vector2 = d[0]
		var zc := (dv.y + 0.52) if float(d[1]) > 0.0 else (dv.x - 0.52)
		s.part("class_door", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(ROOM_X.x - 0.02, F2 + 0.012, zc)), Color(0.42, 0.50, 0.44), 0.2)
		rooms.frame(false, ROOM_X.x + 0.1, dv.x, dv.y, F2, DOOR_H, 0.22)
	for z : float in [53.4, 57.6]:
		var l := OmniLight3D.new()   # what comes through the curtains
		l.light_color = Color(0.72, 0.92, 0.84)
		l.light_energy = 0.55
		l.omni_range = 5.5
		l.shadow_enabled = false
		l.position = Vector3(x1 - 1.6, F2 + 2.0, z)
		add_child(l)
		lamps.append(l)


## A desk and its chair, looking to the blackboard; returns where one sits.
func _desk(at: Vector3, n: float, turn := 0.0) -> Transform3D:
	var b := Basis(Vector3.UP, turn + 0.05 * sin(n * 3.7))
	rooms.street.part("school_desk", Transform3D(b, at), Color.WHITE, -0.3)
	furn.solid_box("wood_light", at + b * Vector3(0, 0.36, -0.10), Vector3(0.58, 0.72, 0.42), b)
	return Transform3D(b, at + b * Vector3(0, 0, 0.40))


func _corridor() -> void:
	var s := rooms.street
	# The broadcast room: a door with frosted glass that does not open, dark behind it; the rack beside it.
	var turn := Basis(Vector3.UP, -PI * 0.5)
	s.part("class_door", Transform3D(turn, Vector3(ROOM_X.x - 0.02, F2 + 0.012, BROADCAST_DOOR + 0.5)), Color(0.34, 0.30, 0.26), 0.2)
	deco.box("black_metal", Vector3(ROOM_X.x - 0.045, F2 + 1.63, BROADCAST_DOOR + 0.5), Vector3(0.012, 0.66, 0.58))
	s.part("tape_rack", Transform3D(turn, RACK), Color.WHITE, -0.2)
	furn.solid_box("black_metal", RACK + Vector3(0, 0.65, 0), Vector3(0.42, 1.3, 0.56))
	var l := Label3D.new()
	l.text = "廣播室\nBROADCAST ROOM"
	l.font = preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
	l.font_size = 40
	l.pixel_size = 0.0028
	l.modulate = Color(0.10, 0.12, 0.14)
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.position = Vector3(ROOM_X.x - 0.035, F2 + 2.42, BROADCAST_DOOR + 0.5)
	l.rotation.y = -PI * 0.5
	l.visibility_range_end = 20.0
	add_child(l)
	deco.box("white_paint", Vector3(ROOM_X.x - 0.02, F2 + 2.42, BROADCAST_DOOR + 0.5), Vector3(0.02, 0.26, 0.86))
	for z : float in [44.0, 49.0, 66.2]:
		s.part("noticeboard", Transform3D(turn, Vector3(ROOM_X.x - 0.02, F2 + 1.7, z)) if z > 60.0 else Transform3D(turn, Vector3(ROOM_X.x - 0.02, F2 + 2.85, z)), Color.WHITE, 0.0)
	s.part("water_jugs", Transform3D(turn, Vector3(ROOM_X.x - 0.35, F2 + 0.012, 50.2)), Color.WHITE, 0.0)
	# Shoes, sixty-two of them, in pairs along the wall outside 3-2.
	for k in 4:
		s.part("shoe_cabinet", Transform3D(turn * Basis.from_scale(Vector3(0.94, 0.45, 0.9)), Vector3(ROOM_X.x - 0.22, F2 + 0.012, 53.9 + k * 1.0)), Color(0.60, 0.62, 0.58), 0.0)
	furn.solid_box("wood", Vector3(ROOM_X.x - 0.22, F2 + 0.23, 55.4), Vector3(0.38, 0.46, 4.0))
#endregion


## A point in the corridor on the second floor.
static func corridor(z: float) -> Vector3:
	return Vector3((FRONT_X + ROOM_X.x) * 0.5, F2, z)
