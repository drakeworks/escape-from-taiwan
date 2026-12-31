class_name RopeLine
extends Node3D
## Two rows of pupils along one long skipping rope (WP-215, side_class): eight are enough to see, the rest is footsteps. They go the way [member way] behind
## Zhen, without a sound; they stop when they lose sight of him, and crouch when somebody shoots or one of the dead comes near, until it is over.

signal arrived

const PACE := 1.22
const GAP := 1.25                     # between the pairs
const HALF := 0.46                    # from the rope to each of them
const SEES := 15.0                    # metres to Zhen
const FEAR := 8.5

var way : PackedVector3Array = []
var done := 0.0                       # metres the first pair has gone
var long := 0.0
var held := false                     # the scene says: wait
var why := ""                         # what they wait for ("", "sight", "noise", "dead")
var folk : Array[HumanoidVisual] = []
var _rope : Array[Node3D] = []
var _down := false
var _moving := false
var _quiet := 0.0
var _steps : AudioStreamPlayer3D


static func make(parent: Node3D, path: PackedVector3Array) -> RopeLine:
	var r := RopeLine.new()
	r.name = "RopeLine"
	r.way = path
	parent.add_child(r)
	return r


func _ready() -> void:
	for i in way.size() - 1:
		long += way[i].distance_to(way[i + 1])
	for k in 8:
		var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
		v.catalog_id = [&"character.pei_shan", &"character.pupil_boy", &"character.pupil_girl", &"character.pupil_boy2", &"character.pupil_boy", &"character.pupil_girl", &"character.pupil_boy2", &"character.pupil_girl"][k]
		add_child(v)
		v.play(&"idle", 0.0)
		if v.animation_player:
			v.animation_player.advance(0.37 * k)
		folk.append(v)
	for k in 4:
		var m := StreetKit.single("rope_bit", Color.WHITE, 0.0)
		add_child(m)
		_rope.append(m)
	_steps = AudioStreamPlayer3D.new()
	_steps.stream = load("res://assets/Audio/Story/steps_many.ogg")
	_steps.bus = &"World"
	_steps.unit_size = 3.0
	_steps.max_distance = 22.0
	_steps.volume_db = -14.0
	add_child(_steps)
	var ns := get_node_or_null(^"/root/NoiseSystem")
	if ns:
		ns.noise_emitted.connect(func(e: NoiseEvent):
			if e.radius >= 24.0 and e.position.distance_to(head()) < 60.0:
				_quiet = 3.5)
	_lay()


## Where the first pair is.
func head() -> Vector3:
	return at(done)


func at(m: float) -> Vector3:
	var left := clampf(m, 0.0, long)
	for i in way.size() - 1:
		var d := way[i].distance_to(way[i + 1])
		if left <= d or i == way.size() - 2:
			return way[i].lerp(way[i + 1], clampf(left / maxf(d, 0.01), 0.0, 1.0))
		left -= d
	return way[0]


func _process(delta: float) -> void:
	_quiet = maxf(_quiet - delta, 0.0)
	why = _why()
	var go := why == "" and !held and done < long
	var low := why in ["noise", "dead"]
	if go != _moving or low != _down:
		_moving = go
		_down = low
		for v in folk:
			v.play(&"walk" if go else &"crouch" if low else &"idle", 0.3, PACE / 1.24 if go else 1.0)
		if go and !_steps.playing:
			_steps.play()
		elif !go:
			_steps.stop()
	if go:
		done = minf(done + PACE * delta, long)
		_lay()
		if done >= long:
			_moving = false
			_steps.stop()
			for v in folk:
				v.play(&"idle", 0.3)
			arrived.emit()


func _why() -> String:
	if _quiet > 0.0:
		return "noise"
	var h := at(done - GAP * 1.5)
	for inf in EntityRegistry.get_entities(&"infected"):
		if is_instance_valid(inf) and !inf.is_dead and (inf as Node3D).global_position.distance_to(h) < FEAR and absf((inf as Node3D).global_position.y - h.y) < 2.0:
			return "dead"
	var p := StoryKit.player(get_tree())
	if p == null or p.global_position.distance_to(at(done)) > SEES:
		return "sight"
	return ""


func _lay() -> void:
	var hands : Array[Vector3] = []
	for row in 4:
		var m := done - row * GAP
		var c := at(m) if m >= 0.0 else way[0] - (way[1] - way[0]).normalized() * -m
		var ahead := at(m + 0.4) if m + 0.4 < long else way[-1] + (way[-1] - way[-2]).normalized()
		var d := ahead - c
		d.y = 0.0
		d = d.normalized() if d.length() > 0.01 else (way[1] - way[0]).normalized()
		var side := Vector3(-d.z, 0, d.x)
		for s in 2:
			var v := folk[row * 2 + s]
			v.global_position = c + side * HALF * (1.0 if s == 1 else -1.0)
			v.global_rotation.y = atan2(-d.x, -d.z)
		hands.append(c + Vector3(0, 0.86, 0))
	hands.append(hands[3] - (hands[2] - hands[3]).normalized() * -0.9)
	for k in 4:
		var a := hands[k]
		var b := hands[k + 1]
		var z := b - a
		_rope[k].global_transform = Transform3D(Basis(Vector3.UP.cross(z).normalized(), Vector3.UP, z), a)
