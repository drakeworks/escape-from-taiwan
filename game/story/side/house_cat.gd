class_name HouseCat
extends Node3D
## WP-215: a cat that walks: the General of the third floor (parts cat_sit, cat_body, cat_leg, cat_tail, cat_loaf). [method show_as] sets how he sits or lies,
## [method go] walks him along points, jumping where the next one is higher or lower than a step.

const PACE := 0.62
const HIPS := [Vector3(-0.070, 0.185, 0.115), Vector3(0.070, 0.185, 0.115), Vector3(-0.085, 0.185, -0.165), Vector3(0.085, 0.185, -0.165)]
const SONGS := ["res://assets/Audio/Story/cat_sing_0.ogg", "res://assets/Audio/Story/cat_sing_1.ogg", "res://assets/Audio/Story/cat_sing_2.ogg"]
const PURR := "res://assets/Audio/Story/cat_purr.ogg"

var pose := &""
var walking := false
var _shapes := {}
var _legs : Array[Node3D] = []
var _tail : Node3D
var _t := 0.0
var _sings := 0


static func make(parent: Node, at: Vector3, yaw := 0.0, as_ := &"sit") -> HouseCat:
	var c := HouseCat.new()
	c.name = "TheGeneral"
	parent.add_child(c)
	c.global_position = at
	c.rotation.y = yaw
	c.show_as(as_)
	return c


func _part(what: String, under: Node3D, at := Vector3.ZERO) -> Node3D:
	var n := StreetKit.single(what, Color.WHITE, -0.4)
	under.add_child(n)
	n.position = at
	return n


func _shape(p: StringName) -> Node3D:
	if _shapes.has(p):
		return _shapes[p]
	var n := Node3D.new()
	add_child(n)
	match p:
		&"walk":
			_part("cat_body", n)
			for h : Vector3 in HIPS:
				var hip := Node3D.new()
				hip.position = h
				n.add_child(hip)
				_part("cat_leg", hip)
				_legs.append(hip)
			_tail = Node3D.new()
			_tail.position = Vector3(0, 0.29, -0.235)
			n.add_child(_tail)
			_part("cat_tail", _tail)
		&"loaf":
			_part("cat_loaf", n)
		_:
			_part("cat_sit", n)
	_shapes[p] = n
	return n


## &"sit", &"loaf" or &"walk".
func show_as(p: StringName) -> void:
	pose = p
	_shape(p)
	for k in _shapes:
		(_shapes[k] as Node3D).visible = k == p


func _process(delta: float) -> void:
	_t += delta
	if pose == &"walk":
		for i in _legs.size():
			_legs[i].rotation.x = sin(_t * 9.0 + (0.0 if i in [0, 3] else PI)) * (0.55 if walking else 0.0)
		if _tail:
			_tail.rotation.z = sin(_t * 2.1) * 0.16
		(_shapes[&"walk"] as Node3D).position.y = absf(sin(_t * 9.0)) * 0.010 if walking else 0.0
	else:   # he breathes
		var s := 1.0 + sin(_t * (1.4 if pose == &"loaf" else 2.0)) * 0.012
		(_shapes[pose] as Node3D).scale = Vector3(s, 1.0, 1.0)


## Along [param points] (global) one after another, at his own pace, and then as [param after].
func go(points: Array, after := &"sit", pace := PACE) -> void:
	show_as(&"walk")
	walking = true
	for to : Vector3 in points:
		var from := global_position
		var flat := Vector3(to.x - from.x, 0, to.z - from.z)
		if flat.length() > 0.02:
			var yaw := atan2(flat.x, flat.z)
			var turn := create_tween()
			turn.tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, yaw - _parent_yaw()), 0.35)
		if absf(to.y - from.y) > 0.12:   # a jump: he looks at it first
			walking = false
			await _wait(0.7)
			walking = true
			var tw := create_tween()
			var time := 0.42 + absf(to.y - from.y) * 0.12
			var top := maxf(from.y, to.y) + 0.12
			tw.tween_method(func(k: float):
				var y := lerpf(from.y, to.y, k) + sin(k * PI) * (top - maxf(from.y, to.y) + absf(to.y - from.y) * 0.25)
				global_position = Vector3(lerpf(from.x, to.x, k), y, lerpf(from.z, to.z, k)), 0.0, 1.0, time)
			await tw.finished
			if to.y < from.y:   # eight kilos
				SideStory.sound(get_parent(), "res://assets/Audio/Footsteps/wood_land.ogg", global_position, 3.0, -6.0)
		else:
			var tw := create_tween()
			tw.tween_property(self, "global_position", to, maxf(from.distance_to(to) / pace, 0.05))
			await tw.finished
		if !is_inside_tree():
			return
	walking = false
	show_as(after)


func _parent_yaw() -> float:
	return (get_parent() as Node3D).global_rotation.y if get_parent() is Node3D else 0.0


func _wait(s: float) -> void:
	await get_tree().create_timer(StorySequence.FAST_LINE if StorySequence.fast else s).timeout


## What he has to say: it carries as far as a shout ([param noise]: metres; 0: only for people).
func sing(noise := 0.0, at := Vector3.INF, db := 0.0) -> void:
	var from := global_position if at == Vector3.INF else at
	SideStory.sound(get_parent(), SONGS[_sings % SONGS.size()], from, 6.0, db)
	_sings += 1
	if noise > 0.0:
		NoiseSystem.emit_noise(from, noise, 0.7, NoiseEvent.Type.VOICE, null)
