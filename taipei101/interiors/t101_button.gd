class_name T101Button
extends StaticBody3D
## Minimal interactable for generated content (lift buttons, call buttons, locked doors).
## Works with the framework's PlayerInteractionComponent: it is in the "interactable" group and exposes
## [code]interaction_nodes[/code]. Pressing calls [member on_press]; a hint is shown when set.

signal pressed

var on_press : Callable
var hint := ""
var interaction_nodes : Array[Node] = []
var _component : InteractionComponent
var _lamp : MeshInstance3D
var _lit_material : Material
var _off_material : Material


## Creates a button of [param size] at [param xform]; [param text] is the prompt shown by the HUD.
static func create(parent: Node3D, xform: Transform3D, size: Vector3, text: String, callback: Callable,
		mesh_material: Material = null, lit_material: Material = null, look := "") -> T101Button:
	var b := T101Button.new()
	b.name = "Button_" + text.validate_node_name().left(24)
	b.transform = xform
	b.collision_layer = PhysicsLayers.bit(PhysicsLayers.INTERACTABLES)
	b.collision_mask = 0
	b.on_press = callback
	T101Shapes.box(b, size + Vector3(0.04, 0.04, 0.04))
	if look != "":   # a modelled plate or handle (WP-204); a call plate's lamp is the ring round its upper button
		var plate := StreetKit.single(look, Color.WHITE, -0.1)
		plate.position = Vector3(0, 0, -size.z * (0.25 if look == "door_lever" else 0.5))   # (whole: reading a part first is refused on the floors' thread)
		plate.visibility_range_end = 40.0
		b.add_child(plate)
	if mesh_material:
		var mi := MeshInstance3D.new()
		if look != "":
			var ring := TorusMesh.new()
			ring.inner_radius = 0.0265
			ring.outer_radius = 0.0325
			ring.rings = 20
			ring.ring_segments = 6
			mi.mesh = ring
			mi.rotation = Vector3(PI * 0.5, 0, 0)
			mi.position = Vector3(0, 0.062, -size.z * 0.5 + 0.012)
			mi.visibility_range_end = 40.0
		else:
			var bm := BoxMesh.new()
			bm.size = size
			mi.mesh = bm
		mi.material_override = mesh_material
		b._lamp = mi
		b._off_material = mesh_material
		b._lit_material = lit_material
		b.add_child(mi)
	var comp : InteractionComponent = load("res://taipei101/interiors/t101_button_interaction.gd").new()
	comp.name = "Interaction"
	comp.input_map_action = "interact"
	comp.interaction_text = text
	b._component = comp
	b.add_child(comp)
	b.interaction_nodes = [comp]
	parent.add_child(b)
	b.add_to_group("interactable")
	return b


func set_prompt(text: String) -> void:
	_component.interaction_text = text


func set_lit(on: bool) -> void:
	if _lamp and _lit_material:
		_lamp.material_override = _lit_material if on else _off_material


func press(pic: Node = null) -> void:
	if hint != "" and pic and pic.has_method("send_hint"):
		pic.send_hint(null, hint)
	pressed.emit()
	if on_press.is_valid():
		on_press.call()
