class_name Seated
extends Node
## Zhen sits (WP-215: ten minutes on Auntie Fang's chair, a round table, midnight in the street): he stays where he is, his eyes lower, and may look round.
## [method up] and he stands again; so does he when he is hurt, or when the scene is gone.

var p : Node3D
var at := Vector3.ZERO
var low := 0.44
var _neck : Node3D
var _was := 0.0


static func down(who: Node3D, where: Vector3, looking_at: Vector3, lower := 0.44) -> Seated:
	var s := Seated.new()
	s.name = "Seated"
	s.p = who
	s.at = where
	s.low = lower
	who.add_child(s)
	who.global_position = where
	var d := looking_at - where
	who.global_rotation.y = atan2(-d.x, -d.z)
	s._neck = who.get_node_or_null(^"Neck")
	if s._neck:
		s._was = s._neck.position.y
		s._neck.position.y = s._was - lower
	return s


func _physics_process(_delta: float) -> void:
	if p == null or !is_instance_valid(p):
		return
	p.global_position = at
	if p is CharacterBody3D:
		(p as CharacterBody3D).velocity = Vector3.ZERO


func up() -> void:
	set_physics_process(false)
	if _neck and is_instance_valid(_neck):
		var tw := _neck.create_tween()
		tw.tween_property(_neck, "position:y", _was, 0.5).set_trans(Tween.TRANS_SINE)
	_neck = null
	queue_free()


func _exit_tree() -> void:
	if _neck and is_instance_valid(_neck):
		_neck.position.y = _was
