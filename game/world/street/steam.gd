class_name Steam
extends RefCounted
## Steam from a pot, a steamer, a kitchen's window (WP-215): soft puffs that rise and thin out.

static var _puff : GradientTexture2D
static var _mat : StandardMaterial3D


## A soft round spot, bright in the middle.
static func puff() -> GradientTexture2D:
	if _puff == null:
		_puff = GradientTexture2D.new()
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		_puff.gradient = g
		_puff.fill = GradientTexture2D.FILL_RADIAL
		_puff.fill_from = Vector2(0.5, 0.5)
		_puff.fill_to = Vector2(0.98, 0.5)
		_puff.width = 64
		_puff.height = 64
	return _puff


## [param box]: half the size of what it rises from.
static func make(box: Vector3, amount := 16, size := 0.5) -> CPUParticles3D:
	var s := CPUParticles3D.new()
	s.name = "Steam"
	s.amount = amount
	s.lifetime = 2.8
	s.preprocess = s.lifetime      # (all have risen: one that has not is a black ball, WP-240)
	s.direction = Vector3.UP
	s.spread = 12.0
	s.gravity = Vector3(0.05, 0.14, 0.05)
	s.initial_velocity_min = 0.22
	s.initial_velocity_max = 0.46
	s.scale_amount_min = 0.5
	s.scale_amount_max = 1.25
	s.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	s.emission_box_extents = box
	s.extra_cull_margin = 3.0
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.18, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(0.95, 0.96, 0.97, 0.20), Color(0.9, 0.92, 0.94, 0.0)])
	s.color_ramp = fade
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.35))
	grow.add_point(Vector2(1, 1.0))
	s.scale_amount_curve = grow
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	q.material = _material()
	s.mesh = q
	return s


## One for all (StreetKit.plain says why).
static func _material() -> StandardMaterial3D:
	if _mat:
		return _mat
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = puff()
	_mat = m
	return m
