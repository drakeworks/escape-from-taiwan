class_name SafeZone
extends Area3D
## Safe zone (WP-035): a box where infected must not spawn and where the player counts as safe.
## - Spawners (WP-025) must reject points for which [method SafeZone.is_safe] is true.
## - The player gets the meta [constant META] while inside (read with [method player_is_safe]; WP-042
##   respawn uses it).

signal player_entered(player: Node3D)
signal player_exited(player: Node3D)

const GROUP := &"eft_safe_zone"
const META := &"eft_in_safe_zone"

@export var zone_name := "Safehouse"
@export var size := Vector3(4, 3, 4)


## Configures the zone to cover [param box] (world space; the zone's parent must have an identity transform).
func setup(box: AABB) -> void:
	size = box.size
	position = box.get_center()


func _ready() -> void:
	add_to_group(GROUP)
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = false
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	add_child(cs)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func contains(point: Vector3) -> bool:
	var l := to_local(point)
	return absf(l.x) <= size.x * 0.5 and absf(l.y) <= size.y * 0.5 and absf(l.z) <= size.z * 0.5


## True if [param point] is inside any safe zone in [param tree].
static func is_safe(tree: SceneTree, point: Vector3) -> bool:
	for z in tree.get_nodes_in_group(GROUP):
		if z.contains(point):
			return true
	return false


## Whether [param body] is by its position in a box of [param box] around [param area] (WP-197). A region is built with
## the player at its starting place, in the flat; a load then moves him, but the physics engine still reports that he
## entered the areas there: every load outdoors "returned him to the safehouse" and finished that objective.
static func is_truly_in(area: Node3D, box: Vector3, body: Node3D) -> bool:
	var l := area.to_local(body.global_position).abs()
	var half := box * 0.5 + Vector3.ONE   # his own half height and width, and a step
	return l.x <= half.x and l.y <= half.y and l.z <= half.z


static func player_is_safe(player: Node) -> bool:
	return player != null and bool(player.get_meta(META, false))


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player") and is_truly_in(self, size, body):
		body.set_meta(META, true)
		player_entered.emit(body)
		var mm := get_node_or_null(^"/root/MissionManager")
		if mm:
			mm.report(&"safe_zone_entered", StringName(zone_name))   # WP-039 return-to-safehouse objectives


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("Player"):
		body.set_meta(META, is_safe(get_tree(), body.global_position) and !contains(body.global_position))
		player_exited.emit(body)
