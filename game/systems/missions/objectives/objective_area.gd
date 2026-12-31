extends Area3D
class_name ObjectiveArea
## A box that mission objectives refer to by [member area_id] (WP-039): reports "area_entered" to the
## MissionManager when the player enters, filters kill objectives by position and serves as a marker.

const GROUP := &"objective_marker"

@export var area_id : StringName
@export var size := Vector3(4, 3, 4)


static func find(tree: SceneTree, id: StringName) -> ObjectiveArea:
	for n in tree.get_nodes_in_group(GROUP):
		if n is ObjectiveArea and n.area_id == id:
			return n
	return null


func marker_key() -> StringName:
	return area_id


func marker_position() -> Vector3:
	return global_position


func _ready() -> void:
	add_to_group(GROUP)
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	add_child(cs)
	body_entered.connect(_on_body_entered)


func contains(point: Vector3) -> bool:
	var l := to_local(point)
	return absf(l.x) <= size.x * 0.5 and absf(l.y) <= size.y * 0.5 and absf(l.z) <= size.z * 0.5


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group(&"Player") and SafeZone.is_truly_in(self, size, body):   # not where a load found him
		var mm := get_node_or_null(^"/root/MissionManager")
		if mm:
			mm.report(&"area_entered", area_id)
