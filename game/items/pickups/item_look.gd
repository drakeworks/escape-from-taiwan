class_name ItemLook
extends Node
## Shows a pickup as the item it holds (WP-200): the item's model instead of a plain box, lying with its underside
## where the box's was, and a collision box of its size. Something long turns to where there is room for it.

const FLOOR_Y := -0.07
## The box one aims at and that falls: never thinner than this (keys and cards), never longer than that.
const LEAST := Vector3(0.12, 0.05, 0.12)
const LONGEST := 0.62
## Flat things lie this much higher, or the paving, a hair above what one stands on, hides them.
const FLAT_LIFT := 0.02

var shown : StringName = &""

static var _shapes := {}


func _ready() -> void:
	dress.call_deferred()


## Takes the look of what the pickup holds now.
func dress() -> void:
	var body := get_parent() as Node3D
	if body == null or !body.is_inside_tree():
		return
	var slot := body.get("pickup_slot") as InventorySlotPD
	var data := EFTItemData.of(slot.inventory_item) if slot and slot.inventory_item else null
	if data == null or data.id == shown or !ItemModels.has(data.id):
		return
	shown = data.id
	var mi := body.get_node("Mesh") as MeshInstance3D
	mi.mesh = ItemModels.mesh(shown)
	mi.transform = ItemModels.lying(shown, FLOOR_Y)
	mi.set_instance_shader_parameter(&"glint", 1.0)
	var box := mi.transform * mi.mesh.get_aabb()
	if box.size.y < 0.03:
		mi.position.y += FLAT_LIFT
	if !_shapes.has(shown):
		var s := BoxShape3D.new()
		s.size = box.size.clamp(LEAST, Vector3.ONE * LONGEST)
		_shapes[shown] = s
	var col := body.get_node("CollisionShape3D") as CollisionShape3D
	col.shape = _shapes[shown]
	col.position = Vector3(0, FLOOR_Y + (_shapes[shown] as BoxShape3D).size.y * 0.5, 0)
	if box.size.x > 0.5:
		await get_tree().physics_frame
		if is_inside_tree():
			_make_room(body, box.size.x * 0.5)


## Turns the body so that both ends of a long thing have room, or as much as there is.
func _make_room(body: Node3D, half: float) -> void:
	var space := body.get_world_3d().direct_space_state
	var best := 0.0
	var best_room := -1.0
	for k in 8:
		var yaw : float = PI * 0.125 * float([0, 1, -1, 2, -2, 3, -3, 4][k])
		var room := INF
		for side : float in [-1.0, 1.0]:
			var to := body.global_position + Basis(Vector3.UP, yaw) * body.global_basis.x.normalized() * side * (half + 0.03)
			var q := PhysicsRayQueryParameters3D.create(body.global_position, to, 1)
			q.exclude = [(body as CollisionObject3D).get_rid()] if body is CollisionObject3D else []
			var hit := space.intersect_ray(q)
			room = minf(room, body.global_position.distance_to(hit.position) if hit else half + 0.03)
		if room > best_room + 0.02:
			best_room = room
			best = yaw
		if room >= half:
			break
	if best != 0.0:
		body.global_basis = Basis(Vector3.UP, best) * body.global_basis
