class_name PrologueShutter
extends Node3D
## The FamiWay's roll-down shutter in the prologue (WP-071): slats that come out of a box under the header, and a
## control by the door. close() rolls it down over CLOSE_SECONDS; when down it blocks the shop front.

signal closed

const HEIGHT := 2.75
const CLOSE_SECONDS := 3.0

var width := 9.4
var control : StaticBody3D
var curtain : MeshInstance3D
var foot : Node3D
var blocker : CollisionShape3D
var is_closed := false
var _closing := false
var _t := 0.0


func _ready() -> void:
	# The box it rolls into, its guides, the slats and the bar at their foot (WP-204: it was two plain boxes).
	var kit := MeshKit.new()
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.46, 0.47, 0.48)
	steel.metallic = 0.5
	steel.roughness = 0.5
	kit.set_material("steel", steel)
	kit.box("steel", Vector3(0, HEIGHT + 0.16, 0.07), Vector3(width, 0.32, 0.30))
	for k in 5:   # its rails and the posts between, along the front
		kit.box("steel", Vector3(-width * 0.5 + 0.03 + k * (width - 0.06) / 4.0, HEIGHT + 0.16, 0.225), Vector3(0.05, 0.32, 0.012))
	for x in [-width * 0.5 + 0.03, width * 0.5 - 0.03]:
		kit.box("steel", Vector3(x, HEIGHT * 0.5, 0.0), Vector3(0.06, HEIGHT, 0.09))
	var box := MeshInstance3D.new()
	box.name = "Roll"
	box.mesh = kit.commit()
	add_child(box)
	curtain = MeshInstance3D.new()
	curtain.name = "Curtain"
	var cm := BoxMesh.new()
	cm.size = Vector3(width - 0.1, 1.0, 0.03)
	curtain.mesh = cm
	var slats := ShaderMaterial.new()
	slats.shader = load("res://assets/street/roller.gdshader")
	curtain.material_override = slats
	add_child(curtain)
	foot = StreetKit.single("lockbar", Color.WHITE, 0.4)
	foot.name = "Foot"
	foot.scale.x = width - 0.1
	add_child(foot)
	var body := StaticBody3D.new()
	body.name = "Blocker"
	blocker = CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(width, HEIGHT, 0.12)
	blocker.shape = bs
	blocker.position = Vector3(0, HEIGHT * 0.5, 0)
	blocker.disabled = true
	body.add_child(blocker)
	add_child(body)
	_set_drop(0.02)
	# The control: a key switch on the inside of the east pier, beside the door.
	control = StaticBody3D.new()
	control.name = "ShutterControl"
	control.set_script(load("res://game/story/prologue/prologue_control.gd"))
	control.set("label", "Pull the shutter down")
	control.position = Vector3(1.55, 1.3, -0.35)
	var ccs := CollisionShape3D.new()
	var cbs := BoxShape3D.new()
	cbs.size = Vector3(0.25, 0.35, 0.12)
	ccs.shape = cbs
	control.add_child(ccs)
	var look := StreetKit.single("shutter_box", Color.WHITE, -0.3)   # its buttons: up, stop, down
	look.rotation.y = PI   # to who stands inside
	look.position.y = -0.175
	control.add_child(look)
	control.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	add_child(control)


func close() -> void:
	if is_closed or _closing:
		return
	_closing = true
	_t = 0.0


func _process(delta: float) -> void:
	if !_closing:
		return
	_t += delta / (0.05 if StorySequence.fast else CLOSE_SECONDS)
	_set_drop(clampf(_t, 0.02, 1.0))
	if _t >= 1.0:
		_closing = false
		is_closed = true
		blocker.disabled = false
		closed.emit()


## [param f] 0 rolled up .. 1 down to the ground.
func _set_drop(f: float) -> void:
	var h := HEIGHT * f
	curtain.scale = Vector3(1, maxf(h, 0.01), 1)
	curtain.position = Vector3(0, HEIGHT - h * 0.5, 0)
	(curtain.material_override as ShaderMaterial).set_shader_parameter("drop", h)
	foot.position.y = HEIGHT - h - 0.02
