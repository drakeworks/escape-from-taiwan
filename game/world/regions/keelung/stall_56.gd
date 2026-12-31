class_name Stall56
extends Node3D
## WP-215 (side_ferry): a stall in the lane west of the night market, shut since the day of the ferry: tin walls, a number, a shutter with a small lock. Behind
## it everything as she left it: the pan scrubbed, the apron folded, her licence with her photograph, a calendar with a little boat drawn on one Saturday.

const AT := Vector3(22.0, 0.02, 40.72)
const W := 2.5
const D := 1.3
const H := 2.55

var shutter : Node3D
var lock : StaticBody3D                # what the shutter keeps out
var lamp : OmniLight3D
var up := 0.0


func _ready() -> void:
	name = "Stall56"
	add_to_group(&"stall_56")
	position = AT
	var shell := MeshKit.new()
	var deco := MeshKit.new()
	deco.collide = false
	for k : MeshKit in [shell, deco]:
		T101Materials.apply(k, ["concrete", "steel_brushed", "black_metal", "wood_dark"])
		k.set_material("stall_tin", StreetKit.wall_material("tin_grey", 3.6, 3.3, 0.0))
		k.set_material("stall_in", StreetKit.wall_material("indoor_tile", 3.6, 3.3, 0.0))
	var hw := W * 0.5
	var hd := D * 0.5
	shell.box("stall_tin", Vector3(0, H * 0.5, -hd + 0.03), Vector3(W, H, 0.06))
	for s : float in [-1.0, 1.0]:
		shell.box("stall_tin", Vector3(s * (hw - 0.03), H * 0.5, 0), Vector3(0.06, H, D))
	shell.box("stall_tin", Vector3(0, H + 0.03, 0.12), Vector3(W + 0.16, 0.06, D + 0.5))
	shell.box("concrete", Vector3(0, 0.03, 0), Vector3(W, 0.06, D))
	deco.box("stall_in", Vector3(0, H * 0.5, -hd + 0.066), Vector3(W - 0.12, H, 0.01))
	for s : float in [-1.0, 1.0]:
		deco.box("stall_in", Vector3(s * (hw - 0.066), H * 0.5, 0), Vector3(0.01, H, D - 0.02))
	deco.box("steel_brushed", Vector3(0, H - 0.17, hd - 0.02), Vector3(W - 0.02, 0.32, 0.26))   # the shutter's box
	var solid := StaticBody3D.new()
	solid.name = "Counter"
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.94, 0.98, 0.78)
	cs.shape = bs
	cs.position = Vector3(0, 0.55, 0.02)
	solid.add_child(cs)
	add_child(solid)
	shell.build_into(self, "Stall56Shell", true, 1)
	deco.build_into(self, "Stall56Detail", false)
	var put := func(part: String, at: Vector3, yaw := 0.0) -> Node3D:
		var n := StreetKit.single(part, Color.WHITE, 0.0)
		add_child(n)
		n.position = at
		n.rotation.y = yaw
		return n
	put.call("stall_clean", Vector3(0, 0.06, 0.0))
	put.call("licence_56", Vector3(0.62, 1.78, -hd + 0.075))
	put.call("calendar_boat", Vector3(-0.72, 1.86, -hd + 0.075))
	put.call("gas", Vector3(1.05, 0.06, -0.38))
	var plate := Label3D.new()
	plate.text = "56號 炸花枝"
	plate.font = preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
	plate.font_size = 64
	plate.pixel_size = 0.0032
	plate.modulate = Color(0.62, 0.07, 0.05)
	plate.outline_size = 0
	plate.position = Vector3(0, H + 0.30, hd + 0.34)
	add_child(plate)
	var board := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.7, 0.40, 0.03)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.86, 0.82, 0.70)
	m.roughness = 0.8
	bm.material = m
	board.mesh = bm
	board.position = plate.position - Vector3(0, 0, 0.02)
	add_child(board)
	shutter = put.call("shutter", Vector3(0, 0.06, hd - 0.02))
	shutter.scale = Vector3(W / 3.0, 1.0, 1.0)
	lock = StaticBody3D.new()
	lock.name = "Shutter"
	var ls := CollisionShape3D.new()
	var lb := BoxShape3D.new()
	lb.size = Vector3(W - 0.1, H, 0.08)
	ls.shape = lb
	ls.position = Vector3(0, H * 0.5, hd - 0.02)
	lock.add_child(ls)
	add_child(lock)
	lamp = OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.86, 0.64)
	lamp.omni_range = 4.0
	lamp.light_energy = 0.0
	lamp.position = Vector3(0, 2.1, 0.35)
	add_child(lamp)


## [param t] 0: shut; 1: rolled up.
func set_up(t: float) -> void:
	up = t
	var size : float = (shutter as GeometryInstance3D).get_aabb().size.y
	shutter.scale.y = maxf((H - 0.3) / maxf(size, 0.1) * (1.0 - t), 0.02)
	shutter.position.y = 0.06 + (H - 0.3) * t
	shutter.visible = t < 0.97
	(lock.get_child(0) as CollisionShape3D).set_deferred(&"disabled", t > 0.5)


func roll_up() -> void:
	SideStory.sound(self, "res://assets/Audio/Taiwan/shutter_up.ogg", to_global(Vector3(0, 1.4, 0.7)), 5.0, -4.0)
	var tw := create_tween()
	tw.tween_method(set_up, 0.0, 1.0, 1.9).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(lamp, "light_energy", 0.9, 2.4)
	await tw.finished
