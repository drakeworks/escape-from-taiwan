class_name VisibilityLimiter
extends Node
## Gives every GeometryInstance3D under [member root] (now and added later) a visibility range end, so
## things that cannot be seen from far away cost no draw calls there, in either the colour or the shadow
## pass (WP-037, D-066). Used for the Taipei 101 lifts: 787 draw calls from Xinyi South, inside a closed
## core 150 m away. Game-side, so the verified Taipei 101 code is unchanged.

var root : Node
var range_end := 120.0
var limited := 0


static func attach(p_root: Node, p_range_end: float) -> VisibilityLimiter:
	var v := VisibilityLimiter.new()
	v.name = "VisibilityLimiter_" + p_root.name
	v.root = p_root
	v.range_end = p_range_end
	p_root.add_child(v)
	return v


func _ready() -> void:
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		_limit(n)
	get_tree().node_added.connect(_on_node_added)


func _exit_tree() -> void:
	if get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)


func _on_node_added(n: Node) -> void:
	if n is GeometryInstance3D and root.is_ancestor_of(n):
		_limit(n)


func _limit(n: Node) -> void:
	var g := n as GeometryInstance3D
	if g.visibility_range_end <= 0.0 or g.visibility_range_end > range_end:
		g.visibility_range_end = range_end
		limited += 1
