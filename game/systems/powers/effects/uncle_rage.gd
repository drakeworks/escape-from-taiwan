extends PowerEffect
## UNCLE RAGE (阿伯發飆, WP-128, D-083; rebuilt WP-218, D-291): the neighbourhood uncle has had enough. Uncle Kao's voice, Uncle Kao's stool, Zhen's arms. Phases:
## 1. Activation (WINDUP s): the shout; Zhen snatches up the red stool, shakes it at them (高伯 on its seat in marker pen) and winds back to the right.
## 2. Spin (SPIN_TIME s): it sweeps once all the way round the player at arm's length, hands and blows the same swing (PowerHands.swing); each
##    infected within RADIUS is hit when the stool passes it (high damage, big knockback away from the player), 碰!; a red streak follows it round
##    and a wave of dust and bent air runs out over the ground. The camera does not turn (first-person comfort).
## 3. End: the stool, still perfectly intact, is set down.

const WINDUP := 0.9
const SPIN_TIME := 0.62
const END_TIME := 0.5
const RADIUS := 4.0
const DAMAGE := 60.0
const KNOCK_SPEED := 12.0
const KNOCK_UP := 5.0
const DUST := Color(0.72, 0.67, 0.58, 0.46)

var phase := &"activation"
var stool : Node3D
var swept := 0.0              # radians swept so far
var hit_order : Array[Infected] = []
var hit_times : Array[float] = []
var _start_yaw := 0.0
var _swoosh : MeshInstance3D
var _t := 0.0
var _eye_y := 0.0             # world height of the player's eyes (the body's origin is its capsule centre)
var _words := 0
var _waved := false


func begin() -> void:
	var cam := _camera()
	_eye_y = cam.global_position.y if cam else global_position.y + 0.75
	_take_stool()
	phase = &"activation"
	NoiseSystem.emit_noise(caster.global_position, 20.0, 0.8, NoiseEvent.Type.VOICE, caster)   # the shout
	var ear := Vector3(global_position.x, _eye_y, global_position.z) + forward * 0.4
	sound(&"uncle_shout", ear, 2.0, randf_range(0.97, 1.04), 12.0)
	sound(&"stool_grab", ear, -5.0)
	await get_tree().create_timer(WINDUP * 0.42).timeout
	if !is_inside_tree():
		return
	sound(&"stool_wind", ear, -3.0)
	_draw_in()
	await get_tree().create_timer(WINDUP * 0.58).timeout
	if !is_inside_tree():
		return
	_t = 0.0
	_start_yaw = _yaw() + deg_to_rad(PowerHands.WOUND)
	_build_swoosh()
	var h := hands()
	if h:
		h.swing = 0.0
	phase = &"spin"
	sound(&"stool_swing", ear, 1.0)


func _camera() -> Node3D:
	return caster.get_node_or_null("Neck/Head/Eyes/Camera") as Node3D if caster else null


## Which way he looks now (rad): the swing goes with him if he turns.
func _yaw() -> float:
	var cam := _camera()
	var f := -cam.global_basis.z if cam else forward
	return atan2(-f.x, -f.z) if Vector2(f.x, f.z).length() > 0.01 else atan2(-forward.x, -forward.z)


func _physics_process(delta: float) -> void:
	if caster:
		global_position = caster.global_position
	if phase != &"spin":
		return
	_t += delta
	var k := clampf(_t / SPIN_TIME, 0.0, 1.0)
	var prev := swept
	swept = TAU * lerpf(k, k * k * (3.0 - 2.0 * k), 0.45) if k < 1.0 else TAU      # heavy: it has to be got going, and it does not want to stop
	_start_yaw = _yaw() + deg_to_rad(PowerHands.WOUND)
	var h := hands()
	if h:
		h.swing = rad_to_deg(swept)
	if _swoosh:
		_swoosh.global_rotation = Vector3(0, _start_yaw, 0)
		_swoosh.position.y = _eye_y - global_position.y + (0.17 if h and h.outside else 0.0)      # (his own view draws the stool lower than it is)
		(_swoosh.material_override as ShaderMaterial).set_shader_parameter(&"head", swept / TAU)
	_hit_swept(prev, swept, false)
	_raise_dust(prev, swept)
	if !_waved and swept > 0.9:
		_shock()
	if swept >= TAU:
		_hit_swept(0.0, TAU, true)      # whoever the swing went past while he was turning
		phase = &"end"
		_finish()


## Infected whose bearing from the player lies in the arc swept this frame (prev..now).
func _hit_swept(prev: float, now: float, all: bool) -> void:
	for inf in infected_in(global_position, RADIUS):
		if inf in hit_order or !clear_to(inf, global_position + Vector3(0, 1.0, 0)):
			continue
		var to := inf.global_position - global_position
		to.y = 0.0
		var bearing := wrapf(atan2(-to.x, -to.z) - _start_yaw, 0.0, TAU)
		if all or to.length() < 0.6 or (bearing >= prev - 0.001 and bearing <= now + 0.001):
			hit_order.append(inf)
			hit_times.append(_t)
			hit(inf, DAMAGE * potency(), global_position, KNOCK_SPEED, KNOCK_UP, DamageInfo.Type.BLUNT)
			NoiseSystem.emit_noise(inf.global_position, 14.0, 0.7, NoiseEvent.Type.IMPACT, caster)   # plastic WHACK
			_whack(inf, to.normalized())


func _whack(inf: Infected, out: Vector3) -> void:
	var at := inf.global_position + Vector3(0, 0.95, 0) - out * 0.25
	sound(&"stool_whack", at, 2.0, randf_range(0.94, 1.08), 12.0)
	var side := Vector3(-out.z, 0, out.x) * -1.0            # the way the stool was going
	particles().blow(at, out * 0.75 + side * 0.65 + Vector3(0, 0.15, 0), 1.0, Color(1.0, 0.62, 0.36), DUST)
	if _words < 3:
		PowerFx.word(get_tree(), PowerFx.Word.WHACK, at + Vector3(0, 0.75 + 0.12 * (_words % 2), 0), 0.85)
		_words += 1
	shake(0.045, 0.28)


## The ground feels it coming: dust creeps in towards his feet while he winds up.
func _draw_in() -> void:
	var fx := particles()
	var g := ground(global_position)
	for k in 26:
		var a := randf() * TAU
		var r := randf_range(1.6, 3.4)
		var p := Vector3(cos(a), 0, sin(a))
		fx.puff(randi() % 8, g + p * r + Vector3(0, 0.08, 0), (-p + Vector3(-p.z, 0, p.x) * 0.9) * r * 1.5, Vector2(0.25, 0.55), 0.55, Color(DUST, 0.26), 0.0, 1.4, 0.05, randf() * 0.25)


func _raise_dust(prev: float, now: float) -> void:
	var fx := particles()
	var g := ground(global_position)
	for k in 3:
		var yaw := _start_yaw + lerpf(prev, now, randf())
		var d := Vector3(-sin(yaw), 0, -cos(yaw))
		fx.puff(randi() % 8, g + d * randf_range(0.9, 1.6) + Vector3(0, 0.1, 0), d * randf_range(2.0, 5.0) + Vector3(-d.z, 0.35, d.x) * 1.2, Vector2(0.3, randf_range(0.8, 1.5)), randf_range(0.7, 1.2), DUST, 0.0, 2.2, 0.15)


func _shock() -> void:
	_waved = true
	var g := ground(global_position)
	PowerFx.wave(get_tree(), g, RADIUS * 1.35, 0.55, Color(0.78, 0.72, 0.62, 0.75), 1.2)
	sound(&"stool_shock", g + Vector3(0, 0.5, 0), 0.0, 1.0, 14.0)
	shake(0.055, 0.5)
	var fx := particles()
	for k in 26:                       # the street's own litter goes with it
		var a := TAU * k / 26.0 + randf() * 0.2
		var d := Vector3(cos(a), 0, sin(a))
		fx.puff(PowerParticles.Puff.PAPER_A + randi() % 2, g + d * randf_range(0.8, 2.2) + Vector3(0, 0.1, 0), d * randf_range(4.0, 8.0) + Vector3(0, randf_range(1.5, 4.0), 0), Vector2(0.10, 0.09), randf_range(0.9, 1.7), Color(0.72, 0.68, 0.58, 0.95).lerp(Color(0.40, 0.36, 0.30), randf()), 6.0, 1.3, 0.5, 0.0, randf_range(-2.5, 2.5))
		fx.puff(PowerParticles.Puff.GRIT, g + d * 1.2 + Vector3(0, 0.15, 0), d * randf_range(5.0, 9.0) + Vector3(0, 1.8, 0), Vector2(0.3, 0.8), 0.6, Color(0.42, 0.38, 0.32, 0.8), 5.0, 1.0)


func _finish() -> void:
	var h := hands()
	if h:
		h.swing = NAN
		h.play(&"stool_down")
	elif stool and is_instance_valid(stool):
		stool.queue_free()
	if _swoosh:
		var m := _swoosh.material_override as ShaderMaterial
		create_tween().tween_property(m, "shader_parameter/strength", 0.0, 0.22)
	await get_tree().create_timer(END_TIME * 0.76).timeout
	if !is_inside_tree():
		return
	sound(&"stool_set", ground(global_position + forward * 0.6), -4.0)       # as if nothing had happened
	await get_tree().create_timer(END_TIME * 0.24).timeout
	end()


## The stool: in Zhen's two hands; one of its own beside whoever else might swing it.
func _take_stool() -> void:
	var h := hands()
	if h:
		if h.carried == null:
			h.play(&"stool_wind")
			h.carry(PowerThings.model("stool", true))
		stool = h.carried
	else:
		stool = PowerThings.model("stool")
		add_child(stool)
		stool.position = forward * 0.8


## What the streak is drawn on: round him, where the seat goes, bowed outwards like half a tyre, so that it has a breadth from every side (WP-223).
func _build_swoosh() -> void:
	var im := ImmediateMesh.new()
	for s in 10:
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 97:
			var a := TAU * i / 96.0
			var d := Vector3(-sin(a), 0, -cos(a))
			for e in 2:
				var v := (s + e) / 10.0
				var b := lerpf(-1.75, 1.45, v)
				im.surface_set_uv(Vector2(i / 96.0, v))
				im.surface_add_vertex(d * (0.98 + cos(b) * 0.36) + Vector3(0, -0.40 + sin(b) * 0.24, 0))
		im.surface_end()
	_swoosh = MeshInstance3D.new()
	_swoosh.mesh = im
	var m := ShaderMaterial.new()
	m.shader = load("res://game/systems/powers/fx/swoosh.gdshader")
	m.set_shader_parameter(&"strength", 0.8)
	_swoosh.material_override = m
	_swoosh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_swoosh)
	_swoosh.global_position = Vector3(global_position.x, _eye_y, global_position.z)
	_swoosh.global_rotation = Vector3(0, _start_yaw, 0)
