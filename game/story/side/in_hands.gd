class_name InHands
extends Node
## WP-215: something Zhen carries in both hands: a cat in a shopping basket, a bowl that must not be spilt. A child of whatever story it belongs to.
## Where it is is one flag ([member key]), so a save keeps it: true: in his hands; [x, y, z]: set down there; false or unset: nowhere.
## His weapon goes away while he carries it; taking a weapon out sets it down at his feet, and it can be picked up again. Not driven about: in a vehicle it
## stands beside him, out of sight.

signal picked_up
signal put_down

const ARMS := Vector3(0.0, -0.40, -0.62)          # before the camera

var region : Node3D
var key := ""
var part := ""                                    # the street part it looks like
var words := "Pick it up"
var full := "Both hands are full."
var box := Vector3(0.5, 0.35, 0.35)
var hold := ARMS
var hold_yaw := 0.0
## Zhen cannot run with it.
var slow := false
## false: only as long as this scene lasts, and no flag of the story's (WP-258).
var kept := true
## Called with what is shown, in his hands or lying there: to put something in it (WP-258).
var dress : Callable
var _place : Variant = false
var held : Node3D
var lying : StaticBody3D
var _t := 0.0
var _said := false
var _sprint := true


func _ready() -> void:
	var m := mm()
	if m:
		m.flag_changed.connect(func(f, _v): if f == key: sync.call_deferred())
	sync.call_deferred()


func _exit_tree() -> void:
	_free_legs()


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func where() -> Variant:
	if !kept:
		return _place
	return mm().get_flag(key, false) if mm() else false


func _put(w: Variant) -> void:
	if kept:
		mm().set_flag(key, w)
	else:
		_place = w
		sync.call_deferred()


func carried() -> bool:
	var w : Variant = where()
	return w is bool and w


func take() -> void:
	_put(true)
	picked_up.emit()


func gone() -> void:
	_put(false)


## Down at Zhen's feet, on whatever is there.
func down() -> void:
	var p := StoryKit.player(get_tree())
	if p == null or !carried():
		return
	var at := p.global_position - p.global_basis.z * 0.7
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 0.3, 0), at + Vector3(0, -2.5, 0), 1)
	var hit := p.get_world_3d().direct_space_state.intersect_ray(q)
	var y : float = (hit.position as Vector3).y if !hit.is_empty() else p.global_position.y - 1.0
	put_at(Vector3(at.x, y, at.z))


func set_down() -> void:
	down()


func put_at(at: Vector3) -> void:
	_put([snappedf(at.x, 0.01), snappedf(at.y, 0.01), snappedf(at.z, 0.01)])
	put_down.emit()


func sync() -> void:
	if !is_inside_tree() or region == null:
		return
	if held and is_instance_valid(held):
		held.queue_free()
	held = null
	if lying and is_instance_valid(lying):
		lying.queue_free()
	lying = null
	_free_legs()
	if carried():
		add_to_group(&"hands_full")      # no fists meanwhile; a shove sets it down (BareHands)
	elif is_in_group(&"hands_full"):
		remove_from_group(&"hands_full")
	var w : Variant = where()
	if w is Array and (w as Array).size() == 3:
		var at := Vector3(w[0], w[1], w[2])
		lying = StoryKit.prop(region, "Carried_" + key, at + Vector3(0, box.y * 0.5, 0), words, StringName(key), func(_pic): take(), part, box)
		lying.collision_layer = 3
		if dress.is_valid():
			for c in lying.get_children():
				if c is MultiMeshInstance3D:
					dress.call(c)
	elif carried():
		var cam := _camera()
		if cam:
			held = StreetKit.single(part, Color.WHITE, -0.3)
			held.name = "InHands"
			cam.add_child(held)
			held.position = hold
			held.rotation.y = hold_yaw
			if dress.is_valid():
				dress.call(held)
			for c in held.find_children("*", "GeometryInstance3D", true, false) + [held]:
				if c is GeometryInstance3D:
					(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_empty_hands()
		if slow:
			var p := StoryKit.player(get_tree())
			if p and "CAN_SPRINT" in p:
				_sprint = p.CAN_SPRINT
				p.CAN_SPRINT = false


func _free_legs() -> void:
	var p := StoryKit.player(get_tree()) if is_inside_tree() else null
	if slow and p and "CAN_SPRINT" in p and p.CAN_SPRINT == false and _sprint:
		p.CAN_SPRINT = true


func _camera() -> Camera3D:
	var p := StoryKit.player(get_tree())
	return p.get_node_or_null(^"Neck/Head/Eyes/Camera") as Camera3D if p else null


func _pic() -> Node:
	var p := StoryKit.player(get_tree())
	return p.get("player_interaction_component") if p else null


func _empty_hands() -> void:
	var pic := _pic()
	if pic and pic.get("equipped_wieldable_item") != null and pic.get("is_changing_wieldables") != true:
		pic.call("change_wieldable_to", null)


func _process(delta: float) -> void:
	if !carried():
		return
	_t += delta
	var p := StoryKit.player(get_tree())
	if p == null:
		return
	if held == null or !is_instance_valid(held):
		if _camera():
			sync()
		return
	held.visible = !p.has_meta(&"in_vehicle") and !p.get("is_dead")
	var v : Vector3 = p.get("velocity") if p.get("velocity") is Vector3 else Vector3.ZERO
	var pace := clampf(Vector2(v.x, v.z).length() / 4.0, 0.0, 1.6)
	held.position = hold + Vector3(sin(_t * 4.6) * 0.012, absf(sin(_t * 4.6)) * -0.022, 0) * pace
	held.rotation = Vector3(0, hold_yaw, sin(_t * 4.6) * 0.02 * pace)
	if Engine.get_process_frames() % 12 == 0:
		var pic := _pic()
		if pic and pic.get("equipped_wieldable_item") != null and pic.get("is_changing_wieldables") != true and _t > 1.5:
			down()   # he wants his hands
		elif !_said and _t > 1.0 and full != "":
			_said = true
			StoryKit.hint(get_tree(), "%s Taking out a weapon sets it down." % full)
