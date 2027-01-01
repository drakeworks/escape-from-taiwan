class_name FireArea
extends Node3D
## A burning patch (WP-111): ENVIRONMENTAL damage to everything with a Damageable inside [member radius]
## every TICK seconds, light and flames, a crackle infected can hear; sets off butane canisters in it;
## burns out after [member seconds]. Fire does not spread (WP-111 excluded).
## How it looks (WP-239; before, a see-through cone): sheets of climbing tongues (flame.gdshader), sparks, a little dark smoke, a scorched and glowing
## patch on the ground, and a light that wavers a few times a second instead of jumping at every tick.

const TICK := 0.5

var radius := 2.5
var seconds := 8.0
var dps := 8.0
var source : Node
var ticks := 0
## A flare (WP-122): red light that draws infected (a lure stimulus every LURE_EVERY s; wider at night).
var flare := false
const LURE_EVERY := 2.0
const LURE_DAY := 10.0
const LURE_NIGHT := 25.0
var lures := 0
var _lure_t := 0.0
var _t := 0.0
var _light : OmniLight3D
var _flames : MultiMeshInstance3D
var _sparks : CPUParticles3D
var _smoke : CPUParticles3D
## Burnt ground, and what glows in it.
const SCORCH := [Color(0.02, 0.016, 0.012, 1.0), Color(0.03, 0.025, 0.02, 0.92), Color(0.04, 0.035, 0.03, 0.0)]
const EMBERS := [Color(1.0, 0.34, 0.06, 1.0), Color(0.55, 0.12, 0.01, 1.0), Color(0.0, 0.0, 0.0, 0.0)]
static var _patches := {}
var _burnt : Decal
var _mat : ShaderMaterial
var _age := 0.0
const MARK_STAYS := 40.0
const CATCH := 0.35     # seconds until it burns in full
const DIE := 1.2        # and the last ones, going out


func _ready() -> void:
	add_to_group(&"fire_area")
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.55, 0.2)
	_light.light_energy = 3.0
	_light.omni_range = radius * 3.0
	_light.position.y = 0.6
	add_child(_light)
	_build(clampi(roundi(radius * radius * 4.0), 6, 30), radius, 1.0)
	NoiseSystem.emit_noise(global_position, 10.0, 0.5, NoiseEvent.Type.OTHER, source)


## Turns this fire into a road flare: bright red light, small flame, and a lure.
func make_flare() -> void:
	flare = true
	_light.light_color = Color(1.0, 0.15, 0.1)
	_light.omni_range = 14.0
	for n : Node in [_flames, _sparks, _smoke, _burnt]:
		n.free()
	_build(3, 0.1, 0.42)
	_mat.set_shader_parameter("core", Color(1.0, 0.8, 0.74))
	_mat.set_shader_parameter("body", Color(1.0, 0.13, 0.08))
	_mat.set_shader_parameter("edge", Color(0.6, 0.02, 0.02))
	_lure_t = 0.0


## [param sheets] of flame over a round patch of [param wide] m, [param tall] times a man's waist high.
func _build(sheets: int, wide: float, tall: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(global_position.snapped(Vector3.ONE * 0.1))
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://game/systems/combat/flame.gdshader")
	_mat.set_shader_parameter("strength", 0.0)
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.center_offset = Vector3(0, 0.5, 0)
	q.material = _mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = sheets
	for k in sheets:
		# evenly over the patch (a sunflower's seeds), lower towards the rim
		var out := sqrt((k + 0.5) / sheets)
		var a := k * 2.39996 + rng.randf_range(-0.3, 0.3)
		var h := lerpf(1.5, 0.85, out) * rng.randf_range(0.75, 1.2) * tall
		var w := h * rng.randf_range(0.95, 1.4)
		mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3(w, h, w)), Vector3(cos(a) * out * wide * 0.85, -0.1 * h, sin(a) * out * wide * 0.85)))
		mm.set_instance_custom_data(k, Color(rng.randf(), 0, 0))
	_flames = MultiMeshInstance3D.new()
	_flames.name = "Flames"
	_flames.multimesh = mm
	_flames.custom_aabb = AABB(Vector3(-wide - 0.5, -0.1, -wide - 0.5), Vector3(wide * 2.0 + 1.0, 2.2, wide * 2.0 + 1.0))
	_flames.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_flames)
	_sparks = _drift(6 + sheets, 1.1, wide * 0.7, 0.022, 1.6)
	var hot := Gradient.new()
	hot.colors = PackedColorArray([Color(3.0, 1.7, 0.6, 1.0), Color(2.2, 0.5, 0.08, 0.0)])
	_sparks.color_ramp = hot
	_smoke = _drift(mini(4 + sheets / 2, 12), 2.6, wide * 0.5, 1.0 * tall, 0.9)
	_smoke.position.y = 0.9 * tall
	var thin := Gradient.new()
	thin.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	thin.colors = PackedColorArray([Color(0.07, 0.06, 0.055, 0.0), Color(0.09, 0.085, 0.08, 0.26), Color(0.16, 0.16, 0.16, 0.0)])
	_smoke.color_ramp = thin
	_burnt = Decal.new()
	_burnt.name = "Burnt"
	_burnt.size = Vector3(maxf(wide, 0.25) * 2.5, 1.0, maxf(wide, 0.25) * 2.5)
	_burnt.texture_albedo = round_patch(SCORCH)
	_burnt.texture_emission = round_patch(EMBERS)
	_burnt.modulate.a = 0.0
	_burnt.cull_mask = 1
	add_child(_burnt)
	for n : GeometryInstance3D in [_flames, _sparks, _smoke]:
		n.layers = 1 << 11      # the scorched patch is projected on everything of layer 1 in its box: it blackened the flames too


## A round picture: the middle, two thirds of the way out, the rim. Made once for the same colours (MarkPictures keeps them ready).
static func round_patch(colours: Array) -> GradientTexture2D:
	if _patches.has(colours):
		return _patches[colours]
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	g.colors = PackedColorArray(colours)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	_patches[colours] = t
	return t


## The scorched patch stays behind and fades later.
func _leave_mark() -> void:
	if get_parent() == null:
		return
	_burnt.reparent(get_parent())
	_burnt.name = "Scorched"
	_burnt.emission_energy = 0.0
	var tw := _burnt.create_tween()
	tw.tween_interval(MARK_STAYS)
	tw.tween_property(_burnt, "modulate:a", 0.0, 6.0)
	tw.tween_callback(_burnt.queue_free)


## Little things that rise: sparks and smoke.
func _drift(amount: int, life: float, wide: float, size: float, speed: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.preprocess = life      # before it enters the tree: puffs that have not risen yet lie on one spot, a black ball. It thickens with the fire (_process).
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = maxf(wide, 0.05)
	p.direction = Vector3.UP
	p.spread = 22.0
	p.gravity = Vector3(0.15, 0.5, 0.1)
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var q := QuadMesh.new()
	q.size = Vector2.ONE * size
	q.material = puff_material()
	p.mesh = q
	add_child(p)
	return p


static func puff_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = Steam.puff()
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA      # not a sheet of smoke across one's eyes
	m.distance_fade_min_distance = 0.4
	m.distance_fade_max_distance = 1.6
	return m


## For the shader warm-up: the first fire of a game made the picture stand still (WP-240).
static func materials() -> Array[Material]:
	var f := ShaderMaterial.new()
	f.shader = preload("res://game/systems/combat/flame.gdshader")
	return [f, puff_material()]


## The look, frame by frame: it catches, wavers and goes out.
func _process(delta: float) -> void:
	_age += delta
	var on := clampf(_age / CATCH, 0.0, 1.0) * clampf(seconds / DIE, 0.0, 1.0)
	var waver := 0.86 + 0.09 * sin(_age * 7.3) + 0.05 * sin(_age * 12.9 + 1.7)
	_light.light_energy = (5.2 if flare else 2.9) * waver * on
	_mat.set_shader_parameter("strength", on)
	_burnt.modulate.a = 0.9 * clampf(_age / 1.5, 0.0, 1.0)
	_burnt.emission_energy = 0.5 * waver * on
	((_smoke.mesh as QuadMesh).material as StandardMaterial3D).albedo_color.a = clampf(_age / 2.0, 0.0, 1.0)
	if seconds <= DIE and _sparks.emitting:
		_sparks.emitting = false
		_smoke.emitting = false


func _physics_process(delta: float) -> void:
	seconds -= delta
	if flare:
		_lure_t -= delta
		if _lure_t <= 0.0:
			_lure_t = LURE_EVERY
			lures += 1
			NoiseSystem.emit_noise(global_position, LURE_NIGHT if GameTime.is_night(get_tree()) else LURE_DAY, 0.6, NoiseEvent.Type.ALARM, source)
	if seconds <= 0.0:
		_leave_mark()
		queue_free()
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = TICK
	ticks += 1
	for d in get_tree().get_nodes_in_group(&"damageable"):
		var o := (d as Node).get_parent() as Node3D
		if o and Vector2(o.global_position.x - global_position.x, o.global_position.z - global_position.z).length() < radius \
				and absf(o.global_position.y - global_position.y) < 2.0:
			(d as Damageable).apply_damage(DamageInfo.new(dps * TICK, DamageInfo.Type.ENVIRONMENTAL, source))
	for c in get_tree().get_nodes_in_group(&"butane_prop"):
		if (c as Node3D).global_position.distance_to(global_position) < radius:
			(c as ButaneProp).explode()
