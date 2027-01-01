class_name Pushed
extends Node
## WP-215: a trolley Zhen pushes before him (There's Rice): it goes where he goes, a metre ahead, no faster than a walk; its wheels squeak, and the dead
## hear it. Where it stands is one flag ([member key]: [x, z, yaw]; true while he has it in his hands), so a save keeps it.

const AHEAD := 1.28
const NOISE := 24.0

signal let_go

var region : Node3D
var key := ""
var part := "trolley_field"
var stands_first := Vector3.ZERO
var yaw_first := 0.0
var node : Node3D
var handle : StaticBody3D
var pushing := false
var words := "Push the trolley"
var allowed := true                    # whether there is anything to push it for
var _squeak : AudioStreamPlayer3D
var _t := 0.0
var _sprint := true
var _was_down := true


func _ready() -> void:
	_place.call_deferred()


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func at() -> Vector3:
	return node.global_position if node and is_instance_valid(node) else stands_first


func _place() -> void:
	if !is_inside_tree() or region == null:
		return
	node = Node3D.new()
	node.name = "Trolley"
	region.add_child(node)
	var mi := StreetKit.single(part, Color.WHITE, -0.1)
	mi.rotation.y = -PI * 0.5   # (its push bar is at -x: behind, when it goes to -z)
	node.add_child(mi)
	var w : Variant = mm().get_flag(key, null) if mm() else null
	if w is Array and (w as Array).size() == 3:
		node.global_position = Vector3(w[0], stands_first.y, w[1])
		node.rotation.y = w[2]
	else:
		node.global_position = stands_first
		node.rotation.y = yaw_first
	_squeak = AudioStreamPlayer3D.new()
	_squeak.stream = load("res://assets/Audio/Story/trolley_squeak.ogg")
	_squeak.bus = &"World"
	_squeak.unit_size = 6.0
	node.add_child(_squeak)
	_squeak.finished.connect(func(): if pushing: _squeak.play())
	show_handle()


func show_handle() -> void:
	if node == null or !is_instance_valid(node):
		return
	var want := allowed and !pushing
	if want and handle == null:
		handle = StoryKit.prop(node, "TrolleyHandle", node.to_global(Vector3(0, 0.6, 0.45)), words, StringName(key), func(_pic): take(), "", Vector3(0.8, 0.9, 0.5))
		handle.collision_layer = 2
	elif !want and handle:
		handle.queue_free()
		handle = null


func take() -> void:
	if pushing:
		return
	pushing = true
	add_to_group(&"hands_full")      # no fists meanwhile; a shove lets go of it (BareHands)
	_was_down = true
	_t = 0.0
	show_handle()
	var p := StoryKit.player(get_tree())
	if p and "CAN_SPRINT" in p:
		_sprint = p.CAN_SPRINT
		p.CAN_SPRINT = false
	var pic = p.get("player_interaction_component") if p else null
	if pic and pic.get("equipped_wieldable_item") != null and pic.get("is_changing_wieldables") != true:
		pic.call("change_wieldable_to", null)
	StoryKit.hint(get_tree(), "%s, or a weapon in your hand, lets go of it. The dead can hear the wheels." % InputLabels.label(&"interact"))


func leave() -> void:
	if !pushing:
		return
	pushing = false
	remove_from_group(&"hands_full")
	var p := StoryKit.player(get_tree())
	if p and "CAN_SPRINT" in p and _sprint:
		p.CAN_SPRINT = true
	_squeak.stop()
	_keep()
	show_handle()
	let_go.emit()


func set_down() -> void:
	leave()


func _keep() -> void:
	if mm():
		mm().set_flag(key, [snappedf(node.global_position.x, 0.01), snappedf(node.global_position.z, 0.01), snappedf(node.rotation.y, 0.01)])


func _exit_tree() -> void:
	var p := StoryKit.player(get_tree()) if is_inside_tree() else null
	if pushing and p and "CAN_SPRINT" in p and _sprint:
		p.CAN_SPRINT = true


func _physics_process(delta: float) -> void:
	if !pushing or node == null:
		return
	_t += delta
	var p := StoryKit.player(get_tree())
	if p == null or p.get("is_dead") == true or p.has_meta(&"in_vehicle"):
		leave()
		return
	var fwd := -p.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var want := p.global_position + fwd * AHEAD
	# Not through a wall: the body stops where the trolley would.
	var q := PhysicsRayQueryParameters3D.create(p.global_position - Vector3(0, 0.5, 0), p.global_position - Vector3(0, 0.5, 0) + fwd * (AHEAD + 0.62), 1, [p.get_rid()] if p is CollisionObject3D else [])
	var hit := p.get_world_3d().direct_space_state.intersect_ray(q)
	if !hit.is_empty():
		want = (hit.position as Vector3) - fwd * 0.62
	var foot := p.global_position.y - 1.0
	node.global_position = node.global_position.lerp(Vector3(want.x, maxf(foot, stands_first.y - 0.4), want.z), clampf(delta * 14.0, 0.0, 1.0))
	node.rotation.y = lerp_angle(node.rotation.y, atan2(-fwd.x, -fwd.z), clampf(delta * 9.0, 0.0, 1.0))
	var v : Vector3 = p.get("velocity") if p.get("velocity") is Vector3 else Vector3.ZERO
	var moving := Vector2(v.x, v.z).length() > 0.4
	if moving and !_squeak.playing:
		_squeak.play()
	_squeak.volume_db = move_toward(_squeak.volume_db, 0.0 if moving else -40.0, delta * 60.0)
	if moving and int(_t / 1.3) != int((_t - delta) / 1.3):
		NoiseSystem.emit_noise(node.global_position, NOISE, 0.6, NoiseEvent.Type.OTHER, p)
	if _t > 0.6:
		var pic = p.get("player_interaction_component")
		var use : bool = Input.is_action_pressed(&"interact") and !_was_down
		if use or (pic and pic.get("equipped_wieldable_item") != null and pic.get("is_changing_wieldables") != true and _t > 1.6):
			leave()
	_was_down = Input.is_action_pressed(&"interact")
