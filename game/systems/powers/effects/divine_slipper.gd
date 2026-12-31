extends PowerEffect
## DIVINE SLIPPER (阿公的拖鞋, WP-107, D-083; grandpa's since D-105; rebuilt WP-218, D-291): grandpa's blue-and-white slipper. Phases:
## 1. Activation: Zhen takes it off, raises it beside his ear and points (PowerHands); a brief targeting moment picks the nearest infected
##    within TARGET_RADIUS in front (AIM_HALF_ANGLE): the print of the sole turns over its head.
## 2. Throw: it flies at impossible speed, heel over toe, a thin streak behind it; each hit slaps (damage + an exaggerated knockback arc): it lands
##    flat with its sole, sticks for a moment, 啪!; then it looks about, and is off to the nearest infected not hit yet within CHAIN_RADIUS of that
##    hit, up to MAX_HITS, each slap a little higher than the last. No target at all: it flies straight ahead.
## 3. Return: back into Zhen's open hand, and down onto his foot; or, when a weapon is in his hands by then, straight to the foot.

const AIM_TIME := 0.5
const TARGET_RADIUS := 16.0
const AIM_HALF_ANGLE := 70.0
const CHAIN_RADIUS := 9.0
const MAX_HITS := 6
const SPEED := 24.0
const RETURN_SPEED := 30.0
const DAMAGE := 25.0
const SPIN := 28.0
const MAX_FLIGHT := 6.0
## It sticks to a cheek this long, and hangs in the air looking for the next.
const STICK := 0.055
const LOOK := 0.085
## How far it swings out of the straight line on the way (m).
const CURVE := 0.45

var phase := &"activation"
var slipper : Node3D
var hit_order : Array[Infected] = []
var retargets := 0
var target : Infected
var _straight_to := Vector3.ZERO
var _t := 0.0
var _body : Node3D                 # what is seen of it: turns, curves, flattens
var _trail : PowerTrail
var _mark : MeshInstance3D
var _mark_on : Node3D
var _hold := 0.0                   # s it stands still (sticking, looking)
var _leg_from := Vector3.ZERO
var _leg := 1.0
var _side := 1.0
var _wind : AudioStreamPlayer3D
var _reached := false


func begin() -> void:
	_build_slipper()
	slipper.global_position = _hand()
	_body.visible = false             # in his hand until it flies
	phase = &"activation"
	sound(&"slipper_raise", _hand(), -4.0)
	var left := AIM_TIME
	while left > 0.0:                 # who will it be? the print goes to whom it would take now
		_mark_at(first_target(), 1.0 - left / AIM_TIME)
		var step := minf(left, 0.1)
		await get_tree().create_timer(step).timeout
		if !is_inside_tree():
			return
		left -= step
	target = first_target()
	_mark_at(target, 1.0)
	if target == null:
		_straight_to = slipper.global_position + forward * TARGET_RADIUS
	var h := hands()
	if h and h.is_up() and h.held:
		slipper.global_transform = h.held_in_world().orthonormalized()
		_body.transform = Transform3D.IDENTITY
		h.drop()
		h.play(&"slipper_follow")
	phase = &"throw"
	_set_out()
	_body.visible = true
	_trail.running = true
	sound(&"slipper_throw", slipper.global_position, 0.0)
	_wind = sound(&"slipper_wind", slipper.global_position, -6.0)


func _hand() -> Vector3:
	var cam := caster.get_node_or_null("Neck/Head/Eyes/Camera") as Node3D if caster else null
	var base := cam.global_position if cam else caster.global_position + Vector3(0, 1.5, 0)
	var right := forward.cross(Vector3.UP).normalized()
	return base + right * 0.55 + forward * 1.1 - Vector3(0, 0.35, 0)   # arm's length: readable, never filling the view


## Where it goes at the end: into his open hand, or (a weapon in his hands) under his foot.
func _home() -> Vector3:
	var h := hands()
	if h and _hand_free():
		return h.in_world(Transform3D(Basis.IDENTITY, Vector3(0.25, 0.0, -0.66))).origin
	return caster.global_position + Vector3(0, -0.75, 0) + forward * 0.3


func _hand_free() -> bool:
	var pic = caster.get("player_interaction_component")
	return pic == null or !bool(pic.get("is_wielding"))


## The nearest infected within TARGET_RADIUS in front of the player.
func first_target() -> Infected:
	var best : Infected = null
	var bd := INF
	for inf in infected_in(caster.global_position, TARGET_RADIUS):
		var to := inf.global_position - caster.global_position
		to.y = 0.0
		if to.length() > 0.5 and rad_to_deg(forward.angle_to(to.normalized())) > AIM_HALF_ANGLE:
			continue
		if !clear_to(inf, _hand()):
			continue
		if to.length() < bd:
			bd = to.length()
			best = inf
	return best


## The nearest infected within CHAIN_RADIUS of [param from] not hit yet.
func next_target(from: Vector3) -> Infected:
	var best : Infected = null
	var bd := INF
	for inf in infected_in(from, CHAIN_RADIUS):
		if inf in hit_order or !clear_to(inf, from + Vector3(0, 0.3, 0)):
			continue
		var d := inf.global_position.distance_to(from)
		if d < bd:
			bd = d
			best = inf
	return best


func _physics_process(delta: float) -> void:
	if slipper == null or phase == &"activation":
		return
	_t += delta
	if is_instance_valid(_wind):
		_wind.global_position = slipper.global_position
	if _hold > 0.0:
		_hold -= delta
		if _hold <= LOOK and target:       # off the cheek: it looks about, quivering, at the next one
			_body.scale = Vector3.ONE
			_body.rotation = Vector3(sin(_t * 60.0) * 0.25, sin(_t * 41.0) * 0.9, 0.0)
		if _hold <= 0.0:
			_body.scale = Vector3.ONE
			_set_out()
		return
	_body.rotate_object_local(Vector3.RIGHT, SPIN * delta)
	match phase:
		&"throw":
			var goal : Vector3
			if target and is_instance_valid(target) and !(target.is_dead and !target.flying) and target.is_inside_tree():
				goal = target.global_position + Vector3(0, 1.25, 0)       # the cheek
			elif target != null:
				_retarget(slipper.global_position)
				return
			else:
				goal = _straight_to
			var to := goal - slipper.global_position
			var step := SPEED * delta
			if to.length() <= maxf(step, 0.6):
				if target:
					_slap(target)
				else:
					_turn_home()
				return
			slipper.global_position += to.normalized() * step
			_curve(goal, to.normalized())
			if _t > MAX_FLIGHT:
				_turn_home()
		&"return":
			var to := _home() - slipper.global_position
			var step := RETURN_SPEED * delta
			var h := hands()
			if !_reached and h and _hand_free() and to.length() < RETURN_SPEED * 0.16 + 0.6:
				_reached = true
				h.play(&"slipper_reach")
			if to.length() <= maxf(step, 0.4):
				_caught()
				return
			slipper.global_position += to.normalized() * step
			_curve(_home(), to.normalized())


## Out of the straight line and back into it: a thrown slipper has a will of its own.
func _curve(goal: Vector3, dir: Vector3) -> void:
	var k := clampf(1.0 - slipper.global_position.distance_to(goal) / _leg, 0.0, 1.0)
	var side := dir.cross(Vector3.UP)
	_body.position = slipper.global_basis.inverse() * (side * _side * sin(k * PI) * CURVE * minf(_leg / 6.0, 1.0))


func _set_out() -> void:
	_leg_from = slipper.global_position
	var goal := _home() if phase == &"return" else (target.global_position + Vector3(0, 1.25, 0) if target and is_instance_valid(target) else _straight_to)
	_leg = maxf(_leg_from.distance_to(goal), 0.5)
	_side = -_side


func _slap(inf: Infected) -> void:
	hit_order.append(inf)
	var way := (inf.global_position + Vector3(0, 1.25, 0) - slipper.global_position).normalized()
	var from := slipper.global_position - way
	var n := hit_order.size()
	# flat on, sole first, squeezed against the cheek
	slipper.global_position = inf.global_position + Vector3(0, 1.45, 0) - Vector3(way.x, 0, way.z).normalized() * 0.24
	_body.position = Vector3.ZERO
	_body.basis = (slipper.global_basis.inverse() * _sole_towards(way)).orthonormalized() * Basis.from_scale(Vector3(1.18, 0.55, 1.12))
	hit(inf, DAMAGE * potency(), Vector3(from.x, inf.global_position.y, from.z), 10.0, 4.5, DamageInfo.Type.BLUNT)
	NoiseSystem.emit_noise(inf.global_position, 12.0, 0.6, NoiseEvent.Type.IMPACT, caster)   # SLAP
	var at := slipper.global_position
	sound(&"slap", at, 2.0, 1.0 + 0.055 * (n - 1), 11.0)
	var fx := particles()
	fx.blow(at, way, 1.05, Color(0.62, 0.80, 1.0), Color(0.80, 0.78, 0.72, 0.24))
	for k in 9:                             # what was in its mouth
		fx.puff(PowerParticles.Puff.DROP, at, (way * 0.9 + PowerParticles._any() * 0.7) * randf_range(2.0, 6.0), Vector2(0.035, 0.02), 0.55, Color(0.62, 0.68, 0.60, 0.8), 9.0, 0.5, 0.0, 0.0, 0.0, 0.02)
	PowerFx.word(get_tree(), PowerFx.Word.SLAP, at + Vector3(0, 0.75, 0), 0.8)
	if caster and at.distance_to(caster.global_position) < 7.0:
		shake(0.02, 0.18)
	_hold = STICK
	_retarget(inf.global_position)


## The slipper lying in the way of [param dir], its sole foremost, the toes up.
static func _sole_towards(dir: Vector3) -> Basis:
	var y := -dir.normalized()
	var z := (Vector3.DOWN - y * Vector3.DOWN.dot(y)).normalized() if absf(y.y) < 0.95 else Vector3.BACK
	return Basis(y.cross(z), y, z)


func _retarget(from: Vector3) -> void:
	target = next_target(from) if hit_order.size() < MAX_HITS else null
	_mark_at(target, 1.0)
	if target:
		retargets += 1
		_hold = maxf(_hold, 0.0) + LOOK
		NoiseSystem.emit_noise(from, 4.0, 0.2, NoiseEvent.Type.OTHER, caster)
		sound(&"slipper_next", slipper.global_position, -3.0, 1.0 + 0.12 * (retargets - 1))       # "…you!", a tone higher each time
	else:
		_turn_home()


func _turn_home() -> void:
	phase = &"return"
	_mark_at(null, 1.0)
	_set_out()


func _caught() -> void:
	phase = &"done"
	_trail.running = false
	slipper.visible = false
	if is_instance_valid(_wind):
		_wind.stop()
		_wind.queue_free()
	var h := hands()
	if h and _hand_free():
		h.play(&"slipper_catch")
		h.hold(PowerThings.model("slipper", true), PowerHands.SLIPPER)
		sound(&"slipper_catch", slipper.global_position, -2.0)
	else:
		sound(&"slipper_on", _home(), -4.0)
		particles().cloud(ground(_home()) + Vector3(0, 0.05, 0), 4, 0.6, 0.25, 0.5, Color(0.7, 0.67, 0.6, 0.3), 0.05)
	end()


#region Building
func _build_slipper() -> void:
	slipper = Node3D.new()
	slipper.name = "Slipper"
	get_tree().current_scene.add_child(slipper)
	tree_exiting.connect(slipper.queue_free)
	_body = Node3D.new()
	slipper.add_child(_body)
	var m := PowerThings.model("slipper")
	m.scale = Vector3.ONE * 1.6                # in flight it is as big as its reputation: it must be seen
	for mi : MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		var mat := PowerThings.material(&"slipper").duplicate() as ShaderMaterial
		mat.set_shader_parameter(&"glow", Color(0.75, 0.82, 1.0))
		mat.set_shader_parameter(&"glow_by", 0.55)
		mi.set_surface_override_material(0, mat)
	_body.add_child(m)
	_trail = PowerTrail.new()
	_trail.of = _body
	_trail.width = 0.17
	add_child(_trail)


## The print of the sole over [param on]'s head; [param k] 0..1 how near the throw is.
func _mark_at(on: Node3D, k: float) -> void:
	if on == null or !is_instance_valid(on):
		if _mark:
			_mark.visible = false
		_mark_on = null
		return
	if _mark == null:
		_mark = MeshInstance3D.new()
		var q := QuadMesh.new()
		var m := ShaderMaterial.new()
		m.shader = load("res://game/systems/powers/fx/mark.gdshader")
		m.set_shader_parameter(&"sole", load("res://assets/powers/fx/sole.png"))
		q.material = m
		_mark.mesh = q
		_mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_mark)
		_mark.top_level = true
	if on != _mark_on:
		_mark_on = on
		_mark.visible = true
		_mark.set_meta(&"since", _mark_time)
	_mark.set_meta(&"k", k)


var _mark_time := 0.0


func _process(delta: float) -> void:
	_mark_time += delta
	if _mark == null or !_mark.visible or !is_instance_valid(_mark_on):
		return
	var age := _mark_time - float(_mark.get_meta(&"since", 0.0))
	var m := (_mark.mesh as QuadMesh).material as ShaderMaterial
	_mark.global_position = _mark_on.global_position + Vector3(0, 2.05 + 0.05 * sin(_mark_time * 9.0), 0)
	m.set_shader_parameter(&"size", lerpf(1.3, 0.40, 1.0 - pow(1.0 - clampf(age / 0.16, 0.0, 1.0), 3.0)))
	m.set_shader_parameter(&"turn", (1.0 - clampf(age / 0.2, 0.0, 1.0)) * 2.4 + 0.18 * sin(_mark_time * 5.0))
	m.set_shader_parameter(&"shown", clampf(age / 0.08, 0.0, 1.0))
#endregion
