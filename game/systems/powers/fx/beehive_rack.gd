class_name BeehiveRack
extends Node3D
## WP-218 (D-291): a Yanshui beehive (炮城): battens and netting, a rocket in every mesh, red cloth, couplets, lanterns (assets/powers/rack.glb, rocket.glb,
## by tools/assets/powers/build_rack.py). It fires towards its -Z. Beehive Blast calls one up; the Temple Watch has two in its plaza. A rocket that
## leaves ([method take]) is gone from its mesh; an empty rack stays empty.

const ROWS := 12
const COLS := 22
const SLOT0 := Vector2(-1.218, 0.585)
const SLOT := Vector2(0.116, 0.172)
const SLOT_Z := -0.13
const PAPERS := [Color(0.72, 0.05, 0.04), Color(0.90, 0.62, 0.10), Color(0.72, 0.05, 0.04), Color(0.10, 0.42, 0.22), Color(0.86, 0.22, 0.42), Color(0.10, 0.26, 0.60)]

## In the world for good (the plaza's): its rockets are not drawn from far off, nor it from very far.
var stands := false
## A flag of the story that says it has been fired: from then on it stands there empty, on a load as well.
var spent_flag : StringName = &""
var _slots : MultiMesh
var _order : Array = []


func _init(size := 0.86, stands_ := false) -> void:
	stands = stands_
	add_to_group(&"beehive_racks")
	var look := PowerThings.model("rack")
	add_child(look)
	scale = Vector3.ONE * size
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	_slots = MultiMesh.new()
	_slots.transform_format = MultiMesh.TRANSFORM_3D
	_slots.use_custom_data = true
	_slots.mesh = PowerThings.mesh_of("rocket")
	_slots.instance_count = ROWS * COLS
	for i in ROWS * COLS:
		var b := Basis.from_euler(Vector3(rng.randf_range(-0.05, 0.03), rng.randf_range(-0.05, 0.05), rng.randf() * TAU))
		_slots.set_instance_transform(i, Transform3D(b, Vector3(SLOT0.x + (i % COLS) * SLOT.x, SLOT0.y + (i / COLS) * SLOT.y, SLOT_Z + rng.randf_range(-0.012, 0.02))))
		var c : Color = PAPERS[(i / COLS) % 3] if rng.randf() < 0.8 else PAPERS[rng.randi() % PAPERS.size()]
		_slots.set_instance_custom_data(i, c.srgb_to_linear().lightened(rng.randf() * 0.08))
		_order.append(i)
	_order.shuffle()
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Rockets"
	mmi.multimesh = _slots
	add_child(mmi)
	if stands:
		mmi.visibility_range_end = 60.0
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for g : GeometryInstance3D in look.find_children("*", "GeometryInstance3D", true, false):
			g.visibility_range_end = 170.0


func _ready() -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	if spent_flag == &"" or mm == null:
		return
	_look_if_spent(mm)
	mm.missions_changed.connect(_look_if_spent.bind(mm))
	mm.flag_changed.connect(func(f: String, _v): if f == String(spent_flag): _look_if_spent(mm))


func _look_if_spent(mm: Node) -> void:
	if left() > 0 and mm.get_flag(String(spent_flag), false):
		empty()


## The standing rack at [param at] (within [param reach] m), or null.
static func at_place(tree: SceneTree, at: Vector3, reach := 2.0) -> BeehiveRack:
	for r in tree.get_nodes_in_group(&"beehive_racks"):
		if r is BeehiveRack and r.stands and !r.is_queued_for_deletion() and r.global_position.distance_to(at) < reach:
			return r
	return null


## How many are left in it.
func left() -> int:
	return _order.size()


## The next one goes: where its mouth was (world), or null when the rack is empty.
func take() -> Variant:
	if _order.is_empty():
		return null
	var i : int = _order.pop_back()
	var p := _slots.get_instance_transform(i).origin
	_slots.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), p))
	return to_global(p + Vector3(0, 0, -0.16))


## Burnt out: nothing in it.
func empty() -> void:
	while take() != null:
		pass
