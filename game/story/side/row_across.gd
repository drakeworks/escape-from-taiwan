class_name RowAcross
extends Node
## WP-215 (side_tickets): Zhen in Captain Chen's small boat, at night, on the river, without a lamp. She leaks on the left. It is quiet, and slow: she goes
## by herself towards the light (or home, to a lamp), a little to one side and a little to the other; held, "interact" bails, and then nobody rows.
## Full to the thwarts she is taken back.

const LEAK := 0.030                    # of the way to full, a second
const BAIL := 0.17
const PACE := 2.3                      # metres a second, on average
const OUT := [Vector3(43.0, 0, 103.0), Vector3(35.0, 0, 192.0)]
const BACK := [Vector3(37.0, 0, 196.0), Vector3(41.5, 0, 102.0)]
const FLOOR := 0.04

var region : Node3D
var far_light := Vector3.ZERO
var home := Vector3.ZERO
var boat : Node3D
var full := 0.0
var with_him := false
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _way := 0.0                        # metres
var _t := 0.0
var _seat : Seated
var _wet : MeshInstance3D
var _oars : Array[Node3D] = []
var _pass : Survivor
var _sound : AudioStreamPlayer3D
var _bail : AudioStreamPlayer3D
var _said := 0.0


func _make() -> void:
	boat = StreetKit.single("boat_small", Color.WHITE, 0.2)
	boat.name = "SmallBoat"
	region.add_child(boat)
	for s : float in [-1.0, 1.0]:
		var oar := Node3D.new()
		boat.add_child(oar)
		oar.position = Vector3(0.35, 0.47, s * 0.86)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.36, 0.24, 0.13)
		mat.roughness = 0.7
		for q : Array in [[Vector3(0.045, 0.045, 2.3), 0.55], [Vector3(0.16, 0.025, 0.55), 1.72]]:
			var mi := MeshInstance3D.new()
			var b := BoxMesh.new()
			b.size = q[0]
			b.material = mat
			mi.mesh = b
			mi.position.z = s * float(q[1])
			oar.add_child(mi)
		oar.set_meta(&"side", s)
		_oars.append(oar)
	_wet = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(3.7, 1.24)
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.05, 0.08, 0.08, 0.86)
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wm.roughness = 0.08
	pm.material = wm
	_wet.mesh = pm
	boat.add_child(_wet)
	_sound = AudioStreamPlayer3D.new()
	_sound.stream = load("res://assets/Audio/Story/oars.ogg")
	_sound.bus = &"World"
	_sound.unit_size = 5.0
	boat.add_child(_sound)
	_sound.finished.connect(_sound.play)
	_bail = AudioStreamPlayer3D.new()
	_bail.stream = load("res://assets/Audio/Story/bail.ogg")
	_bail.bus = &"World"
	_bail.unit_size = 4.0
	boat.add_child(_bail)


## In she goes, by the light on the far side.
func out() -> void:
	_make()
	full = 0.12
	_begin(OUT)


## And home, by her lamp, with one man more.
func back() -> void:
	with_him = true
	full = 0.18
	_pass = StoryKit.npc(region, "PoHanInTheBoat", "Po-han", &"groom", BACK[0], &"character.groom")
	_pass.set_physics_process(false)
	_pass.collision_layer = 0
	StoryKit.pose.call_deferred(_pass, &"sit")
	_begin(BACK)


func _begin(way: Array) -> void:
	_from = way[0] + Vector3(0, TamsuiRegion.SEA_Y + 0.08, 0)
	_to = way[1] + Vector3(0, TamsuiRegion.SEA_Y + 0.08, 0)
	_way = 0.0
	_t = 0.0
	_place()
	var p := StoryKit.player(get_tree())
	if _seat and is_instance_valid(_seat):
		_seat.up()
	_seat = Seated.down(p, _sits(), _to if with_him else far_light, 0.55)
	_sound.play()


func _sits() -> Vector3:
	return boat.to_global(Vector3(-0.30, FLOOR + 0.98, 0.0))


func _place() -> void:
	var dir := (_to - _from).normalized()
	var at := _from + dir * _way + Vector3(1.6 * sin(_t * 0.23), 0.035 * sin(_t * 1.25) - 0.10 * full, 0)
	boat.global_position = at
	boat.rotation = Vector3(0.022 * sin(_t * 1.05) - 0.05 * full, atan2(-dir.z, dir.x) + 0.10 * sin(_t * 0.29), 0.028 * sin(_t * 0.83))   # (her bow is +x; she leaks on the left)
	_wet.position = Vector3(0.1, FLOOR + 0.03 + 0.25 * full, 0)
	_wet.visible = full > 0.02
	if _pass and is_instance_valid(_pass):
		_pass.global_position = boat.to_global(Vector3(1.05, FLOOR - 0.02, 0.0))
		_pass.global_rotation.y = boat.global_rotation.y + PI * 0.5
	if _seat and is_instance_valid(_seat):
		_seat.at = _sits()


## Rows till she is there: true; or till she is full: false.
func rowed(_home := false) -> bool:
	var long := _from.distance_to(_to)
	StoryKit.hint(get_tree(), "She leaks on the left. Hold %s to bail." % _key())
	while is_inside_tree() and _way < long:
		await get_tree().physics_frame
		if !is_inside_tree() or boat == null or !is_instance_valid(boat):
			return false
		var dt := get_physics_process_delta_time() * (30.0 if StorySequence.fast else 1.0)
		var bails : bool = Input.is_action_pressed(&"interact") or StorySequence.fast and full > 0.5
		_t += dt
		full = clampf(full + (-BAIL if bails else LEAK) * dt, 0.0, 1.0)
		var stroke := maxf(sin(_t * TAU / 2.6), 0.0)
		_way += PACE * (0.55 + 1.35 * stroke) * (0.25 if bails else 1.0) * lerpf(1.0, 0.55, full) * dt
		for o in _oars:
			var s : float = o.get_meta(&"side")
			var a := _t * TAU / 2.6
			o.rotation = Vector3(s * (0.16 if stroke > 0.05 and !bails else -0.10), s * (0.42 * cos(a) if !bails else 0.2), 0.0)
		if bails and !_bail.playing and full > 0.02:
			_bail.play()
		_sound.volume_db = move_toward(_sound.volume_db, -40.0 if bails else 0.0, dt * 40.0)
		_said -= dt
		if full > 0.72 and _said <= 0.0:
			_said = 7.0
			StoryKit.hint(get_tree(), "The water is over the boards. Hold %s to bail." % _key())
		_place()
		if full >= 1.0:
			return false
	return true


func _key() -> String:
	return InputLabels.label(&"interact")


## Out of the boat, at [param at].
func leave(at: Vector3) -> void:
	if _seat and is_instance_valid(_seat):
		_seat.up()
	_seat = null
	var p := StoryKit.player(get_tree())
	if p:
		p.global_position = at
		if p is CharacterBody3D:
			(p as CharacterBody3D).velocity = Vector3.ZERO
	if _pass and is_instance_valid(_pass):
		_pass.queue_free()
	if boat and is_instance_valid(boat):
		boat.queue_free()


func _exit_tree() -> void:
	if boat and is_instance_valid(boat):
		boat.queue_free()
	if _pass and is_instance_valid(_pass):
		_pass.queue_free()
