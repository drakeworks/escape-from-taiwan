class_name T101Landing
extends Node3D
## Landing fixtures of one shaft on one floor: two door leaves, call button, position indicator and hall
## lantern. Created by the floor builders (so they stream with their floor) and driven by the lift's state.

var shaft : Dictionary
var floor_number : int
var _lift : T101Elevator
var _leaves : Array[Node3D] = []
var _closed_x : Array[float] = []
var _indicator : Label3D
var _lantern : MeshInstance3D
var _button : T101Button


static func create(parent: Node3D, shaft_def: Dictionary, f: int) -> T101Landing:
	var l := T101Landing.new()
	l.name = "Landing_%s_%d" % [shaft_def.id, f]
	l.shaft = shaft_def
	l.floor_number = f
	var n : Vector3 = shaft_def.door_normal
	l.transform = Transform3D(Basis.looking_at(-n, Vector3.UP), T101LiftPlan.door_position(shaft_def, f))
	parent.add_child(l)
	l._build()
	return l


func _build() -> void:
	var dw := T101LiftPlan.DOOR_WIDTH
	var dh := T101LiftPlan.DOOR_HEIGHT
	var steel := T101Materials.get_material("steel_brushed" if shaft.style != "observatory" else "ornament_bronze")
	for i in 2:
		var leaf := StaticBody3D.new()
		leaf.name = "Leaf%d" % i
		var x := (-0.25 if i == 0 else 0.25) * dw
		leaf.position = Vector3(x, dh * 0.5, 0.0)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(dw * 0.5, dh, 0.05)
		mi.mesh = bm
		mi.material_override = steel
		leaf.add_child(mi)
		T101Shapes.box(leaf, bm.size)
		add_child(leaf)
		_leaves.append(leaf)
		_closed_x.append(x)
	var public : bool = shaft.public
	var text : String = ("Call lift: " + shaft.label) if public else "Service lift"
	_button = T101Button.create(self, Transform3D(Basis.IDENTITY, Vector3(dw * 0.5 + 0.35, 1.1, 0.08)), Vector3(0.09, 0.16, 0.03),
		text, _on_call, T101Materials.get_material("black_metal"), T101Materials.get_material("emissive_warm"), "lift_call")
	if !public:
		_button.hint = "Staff only. This service lift needs a staff key card."
	_indicator = T101Elevator._label(self, Vector3(0, dh + 0.28, 0.08), Basis.IDENTITY, 56, Color(1.0, 0.55, 0.2))
	var name_l := T101Elevator._label(self, Vector3(0, dh + 0.55, 0.08), Basis.IDENTITY, 28, Color(0.9, 0.92, 0.95))
	name_l.text = shaft.id + "  " + shaft.label
	_lantern = MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(0.5, 0.06, 0.03)
	_lantern.mesh = lm
	_lantern.position = Vector3(0, dh + 0.1, 0.06)
	_lantern.material_override = T101Materials.get_material("black_metal")
	add_child(_lantern)
	set_process(public)
	_indicator.visible = public   # a service lift does not update it: no empty label (WP-193)


func _ready() -> void:
	_lift = T101Elevators.get_lift(shaft.id)


func _on_call() -> void:
	if _lift and _lift.player_request(floor_number):
		_button.set_lit(true)
		T101Elevators.note_called(_lift)


func _process(_delta: float) -> void:
	if !_lift:
		_lift = T101Elevators.get_lift(shaft.id)
		if !_lift:
			return
	var t := _lift.landing_open(floor_number)
	var e := t * t * (3.0 - 2.0 * t)
	for i in _leaves.size():
		_leaves[i].position.x = _closed_x[i] + (-1.0 if i == 0 else 1.0) * e * T101LiftPlan.DOOR_WIDTH * 0.48
	_indicator.text = _lift.display_text()
	var here := t > 0.01
	# Pressing while the cab stands here with its doors open holds them; say so rather than do nothing (WP-195).
	_button.hint = "The lift is here." if here else ""
	_lantern.material_override = T101Materials.get_material("emissive_warm" if here else "black_metal")
	if here:
		_button.set_lit(false)
