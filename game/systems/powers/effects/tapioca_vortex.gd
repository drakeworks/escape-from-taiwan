extends PowerEffect
## TAPIOCA VORTEX (珍珠黑洞, WP-127, D-083; rebuilt WP-218, D-291): a brown-sugar bubble milk tea black hole. Phases:
## 1. Activation (GROW s): a cup of it turns between Zhen's palms (PowerHands), pearls round it; he pushes it from him, and DISTANCE m ahead it
##    opens to its full size: a whirlpool in the street, froth at its rim, brown sugar drawn out along the turn, a black hole in the middle, a
##    striped straw as tall as a door stirring it.
## 2. Pull (PULL_TIME s): infected within RADIUS are dragged to the centre: they turn and run from it and slide backwards all the same, are lifted off
##    their feet close in, circling the centre; they cluster. No damage yet. Dust, froth and litter go the same way. A last long slurp.
## 3. Burst: milk tea energy throws everything near the centre outward (damage + knockback arcs), tea and pearls with it; the vortex
##    collapses and is gone, the pearls bounce away down the street.
## It lies on the ground, so it never hides the view.

const DISTANCE := 7.0
const RADIUS := 9.0
const GROW := 1.0
const PUSHED := 0.56            # s into the activation: it leaves his hands
const PULL_TIME := 3.0
const PULL_SPEED := 6.5
const LIFT_RADIUS := 2.5
const SWIRL := 2.2
const BURST_RADIUS := 4.0
const BURST_DAMAGE := 20.0
const PEARLS := 44
const SURFACE := 5.0            # m: the pool itself
const TEA := Color(0.80, 0.60, 0.42)
const SUGAR := Color(0.36, 0.17, 0.07)
const FOAM := Color(0.97, 0.91, 0.80)

var phase := &"activation"
var center := Vector3.ZERO
var pulled := {}          # infected -> true (ever pulled)
var walled := {}          # infected -> true: a wall stands between it and the centre (never pulled)
var burst_hits := 0
var _root : Node3D
var _disc : MeshInstance3D
var _tea : ShaderMaterial
var _pearls : MultiMeshInstance3D
var _straw : MeshInstance3D
var _light : OmniLight3D
var _cup : Node3D          # the small one in his hands
var _t := 0.0
var _size := 0.0
var _way : Array = []      # per pearl: [where on its way (0 rim, 1 centre), turn, speed, height, size]
var _thrown : Array = []   # per pearl after the burst: [place, velocity]
var _thrown_t := 0.0
var _suck : AudioStreamPlayer3D
var _emit := 0.0


func begin() -> void:
	center = _ground_point(global_position + forward * DISTANCE)
	_build()
	phase = &"activation"
	_cup_in_hands()
	NoiseSystem.emit_noise(center, 20.0, 0.6, NoiseEvent.Type.OTHER, caster)   # the slurp
	sound(&"tea_shake", caster.global_position + Vector3(0, 0.5, 0) + forward * 0.5, -3.0)
	await get_tree().create_timer(PUSHED).timeout
	if !is_inside_tree():
		return
	_push()
	await get_tree().create_timer(GROW - PUSHED).timeout
	if !is_inside_tree():
		return
	phase = &"pull"
	_suck = sound(&"vortex_pull", center + Vector3(0, 0.6, 0), 1.0, 1.0, 13.0)
	await get_tree().create_timer(PULL_TIME - 0.85).timeout
	if !is_inside_tree():
		return
	sound(&"vortex_slurp", center + Vector3(0, 1.0, 0), 2.0, 1.0, 13.0)      # the last of the cup
	await get_tree().create_timer(0.85).timeout
	if !is_inside_tree():
		return
	_burst()
	var tw := create_tween()
	tw.tween_property(self, "_size", 0.0, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	await tw.finished
	if !is_inside_tree():
		return
	_disc.visible = false
	await get_tree().create_timer(0.75).timeout      # the pearls roll away
	end()


func _burst() -> void:
	phase = &"burst"
	for inf in infected_in(center, BURST_RADIUS):
		hit(inf, BURST_DAMAGE * potency(), center, 9.0, 5.0, DamageInfo.Type.BLUNT)
		burst_hits += 1
	NoiseSystem.emit_noise(center, 30.0, 0.9, NoiseEvent.Type.IMPACT, caster)
	sound(&"vortex_burst", center + Vector3(0, 0.8, 0), 3.0, 1.0, 15.0)
	if is_instance_valid(_suck):
		_suck.stop()
		_suck.queue_free()
	shake(0.06, 0.55)
	PowerFx.wave(get_tree(), center + Vector3(0, 0.02, 0), 6.0, 0.6, Color(0.66, 0.46, 0.30, 0.8), 1.4)
	PowerFx.flash(get_tree(), center + Vector3(0, 1.4, 0), Color(1.0, 0.80, 0.55), 6.0, 14.0, 0.5)
	var fx := particles()
	fx.glow(PowerParticles.Glow.CORE, center + Vector3(0, 0.8, 0), Vector3.ZERO, Vector2(1.5, 5.5), 0.22, Color(1.0, 0.82, 0.58, 0.8))
	for k in 130:                          # a crown of tea
		var a := randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var up := randf()
		fx.puff(PowerParticles.Puff.DROP, center + d * randf_range(0.2, 1.6) + Vector3(0, 0.2, 0), d * lerpf(8.0, 2.5, up) + Vector3(0, lerpf(3.0, 10.5, up), 0), Vector2(randf_range(0.07, 0.20), 0.04), randf_range(0.8, 1.6), TEA.lerp(SUGAR, randf() * 0.6), 11.0, 0.25, 0.0, 0.0, 0.0, 0.035)
	for k in 26:
		var a := TAU * k / 26.0
		var d := Vector3(cos(a), 0, sin(a))
		fx.puff(PowerParticles.Puff.SPLASH, center + d * 0.8 + Vector3(0, 0.3, 0), d * randf_range(3.5, 7.5) + Vector3(0, randf_range(2.0, 6.0), 0), Vector2(0.5, randf_range(1.2, 2.2)), randf_range(0.5, 0.9), TEA.lerp(FOAM, randf() * 0.5), 9.0, 0.7, 0.0, 0.0, randf_range(-0.3, 0.3))
		fx.puff(PowerParticles.Puff.FROTH, center + d * 0.6 + Vector3(0, 0.4, 0), d * randf_range(2.0, 5.0) + Vector3(0, randf_range(1.5, 4.5), 0), Vector2(0.14, 0.34), randf_range(0.6, 1.1), Color(FOAM, 0.85), 7.0, 0.9)
	fx.cloud(center + Vector3(0, 0.6, 0), 14, 4.5, 2.2, 1.3, Color(0.88, 0.74, 0.58, 0.42), 0.8, 0.6)
	_throw_pearls()
	var h := hands()
	var pic = caster.get("player_interaction_component") if caster else null
	if h and !h.is_up() and (pic == null or !bool(pic.get("is_wielding"))):
		h.play(&"vortex_burst")


func _ground_point(p: Vector3) -> Vector3:
	var map := get_world_3d().navigation_map
	var c := NavigationServer3D.map_get_closest_point(map, p)
	return Vector3(c.x, global_position.y, c.z) if c != Vector3.ZERO else p


func _physics_process(delta: float) -> void:
	if _disc == null:
		return
	_t += delta
	if phase == &"activation":
		var k := clampf((_t - PUSHED - 0.08) / (GROW - PUSHED - 0.08), 0.0, 1.0)
		_size = lerpf(0.02, 1.0, 1.0 + 2.4 * pow(k - 1.0, 3.0) + 1.4 * pow(k - 1.0, 2.0)) if k > 0.0 else 0.0      # opens too far, and settles
	if phase != &"pull":
		return
	_draw_in(delta)
	for inf in infected_in(center, RADIUS + 1.0):
		var to := center - inf.global_position
		to.y = 0.0
		var d := to.length()
		if d > RADIUS or _behind_wall(inf):
			continue
		pulled[inf] = true
		var dir := to.normalized() if d > 0.05 else Vector3.ZERO
		var tangent := Vector3(-dir.z, 0, dir.x)
		var strength := lerpf(1.0, 0.45, d / RADIUS)   # stronger closer in
		var v := dir * PULL_SPEED * strength * minf(d / 1.0, 1.0) + tangent * SWIRL
		var lifted := d < LIFT_RADIUS
		if lifted:
			# Dragged through the air, circling just above the centre.
			v.y = (center.y + 1.2 - inf.global_position.y) * 4.0
		else:
			v.y = -4.0   # sliding and stumbling along the ground
			v *= 0.82 + 0.34 * absf(sin(_t * 7.0 + float(inf.get_instance_id() % 13)))      # it gets a foot down, and loses it
		inf.push_external(v, -dir, lifted)


## The vortex does not pull through walls: checked once per infected (world layer, centre to chest).
func _behind_wall(inf: Infected) -> bool:
	if pulled.has(inf):
		return false
	if !walled.has(inf):
		walled[inf] = !clear_to(inf, center + Vector3(0, 1.0, 0))
	return walled[inf]


## What the suction takes along: dust and litter over the ground, drops and froth off the rim.
func _draw_in(delta: float) -> void:
	_emit += delta * 42.0
	var fx := particles()
	while _emit >= 1.0:
		_emit -= 1.0
		var a := randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var round_ := Vector3(-d.z, 0, d.x) * -1.0
		var r := randf_range(5.5, RADIUS)
		match randi() % 5:
			0, 1:
				fx.puff(randi() % 8, center + d * r + Vector3(0, 0.15, 0), -d * r * 0.95 + round_ * -4.0, Vector2(0.5, 1.0), 0.8, Color(0.72, 0.66, 0.57, 0.22), 0.0, 0.5, 0.1, 0.0, 0.2)
			2:
				fx.puff(PowerParticles.Puff.PAPER_A + randi() % 2, center + d * r + Vector3(0, 0.2, 0), -d * r * 0.95 + round_ * -4.5 + Vector3(0, 0.8, 0), Vector2(0.11, 0.08), 0.9, Color(0.74, 0.70, 0.60), 0.0, 0.4, 0.4, 0.0, randf_range(-3.0, 3.0))
			3:
				fx.puff(PowerParticles.Puff.DROP, center + d * SURFACE * 0.95 + Vector3(0, 0.1, 0), d * 0.8 + round_ * -5.0 + Vector3(0, randf_range(1.5, 3.2), 0), Vector2(randf_range(0.06, 0.15), 0.04), 0.7, TEA.lerp(SUGAR, randf() * 0.5), 9.0, 0.3, 0.0, 0.0, 0.0, 0.03)
			4:
				fx.puff(PowerParticles.Puff.FROTH, center + d * SURFACE * randf_range(0.5, 0.95) + Vector3(0, 0.12, 0), round_ * -3.5 - d * 1.5, Vector2(0.10, 0.24), 0.6, Color(FOAM, 0.8), 1.5, 0.5)


func _process(delta: float) -> void:
	if _disc == null:
		return
	var time := _t
	_tea.set_shader_parameter(&"time", time * 1.35)
	_tea.set_shader_parameter(&"grown", maxf(_size, 0.001))
	_disc.visible = _size > 0.02 and phase != &"done"
	_light.light_energy = 1.7 * clampf(_size, 0.0, 1.0)
	if _straw:
		_straw.visible = _size > 0.25 and phase != &"burst"
		var a := -time * 2.1
		var up := clampf((_size - 0.25) / 0.6, 0.0, 1.0)
		_straw.position = Vector3(cos(a) * 0.95, -0.9 * (1.0 - up) - 0.35, sin(a) * 0.95) * Vector3(up, 1, up)
		_straw.basis = Basis(Vector3(-sin(a), 0, cos(a)), -0.30) * Basis(Vector3.UP, time * 1.2) * Basis.from_scale(Vector3(1, up, 1))
	_update_pearls(delta)
	_turn_cup(time)


func _update_pearls(delta: float) -> void:
	if _pearls == null:
		return
	var mm := _pearls.multimesh
	if !_thrown.is_empty():
		_thrown_t += delta
		for i in PEARLS:
			var p : Array = _thrown[i]
			p[1] += Vector3(0, -13.0 * delta, 0)
			p[0] += p[1] * delta
			var s : float = _way[i][4]
			if p[0].y < s * 0.5 and p[1].y < 0.0:       # they bounce: it is tapioca
				p[0].y = s * 0.5
				p[1] = Vector3(p[1].x * 0.72, -p[1].y * 0.55, p[1].z * 0.72)
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s * clampf((1.25 - _thrown_t) * 4.0, 0.0, 1.0)), p[0]))
		return
	var fast := 1.0 if phase == &"pull" else 0.5
	for i in PEARLS:
		var w : Array = _way[i]
		w[0] += delta * w[2] * 0.33 * fast
		if w[0] > 1.0:
			w[0] -= 1.0
		var r := lerpf(SURFACE * 1.02, 0.35, pow(w[0], 0.8))
		w[1] -= delta * fast * (1.5 + 4.6 * (1.0 - r / SURFACE))
		var y : float = 0.10 + w[3] * sin(PI * clampf(w[0] * 1.15, 0.0, 1.0)) + 0.05 * sin(_t * 5.0 + i)
		var s : float = w[4] * clampf(w[0] * 9.0, 0.0, 1.0) * clampf((1.0 - w[0]) * 7.0, 0.0, 1.0) * clampf(_size * 1.4 - 0.3, 0.0, 1.0)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(s, 0.001)), Vector3(cos(w[1]) * r, y, sin(w[1]) * r) * Vector3(_size, 1, _size)))


func _throw_pearls() -> void:
	for i in PEARLS:
		var p := _pearls.multimesh.get_instance_transform(i).origin
		var d := Vector3(p.x, 0, p.z).normalized() if Vector2(p.x, p.z).length() > 0.1 else Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		_thrown.append([Vector3(p.x * 0.4, 0.4, p.z * 0.4), d * randf_range(3.5, 9.5) + Vector3(0, randf_range(2.5, 8.0), 0)])


#region The cup in his hands
## The small one: over his palms from the start of the wind-up (PowerCaster has raised his hands by then).
func _cup_in_hands() -> void:
	var h := hands()
	if h == null or !h.is_up():
		return
	_cup = Node3D.new()
	_cup.name = "Cup"
	h.add_child(_cup)
	tree_exiting.connect(func(): if is_instance_valid(_cup): _cup.queue_free())
	var s := _pool(true, 0.115)
	_cup.add_child(s)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = PowerThings.pearl()
	mm.instance_count = 11
	var mi := MultiMeshInstance3D.new()
	mi.name = "Pearls"
	mi.multimesh = mm
	mi.material_override = PowerThings.material(&"pearl", true)
	mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cup.add_child(mi)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.78, 0.52)
	l.light_energy = 0.10
	l.omni_range = 0.9
	l.position = Vector3(0, 0.06, 0.04)
	_cup.add_child(l)
	PowerHands._on_layer(_cup)
	_turn_cup(0.0)


func _turn_cup(time: float) -> void:
	if !is_instance_valid(_cup):
		return
	var h := hands()
	var a : Vector3 = h.hand(1).origin
	var b : Vector3 = h.hand(-1).origin
	var k := clampf(time / 0.28, 0.02, 1.0)
	_cup.position = Vector3((a.x - b.x) * 0.5, (a.y + b.y) * 0.5 + 0.055, minf(a.z, b.z) - 0.115)
	_cup.rotation = Vector3(0.62 + 0.10 * sin(time * 6.0), 0, 0.12 * sin(time * 7.3))
	var m := ((_cup.get_child(0) as MeshInstance3D).material_override as ShaderMaterial)
	m.set_shader_parameter(&"time", time * 3.0)
	m.set_shader_parameter(&"grown", k)
	var mm := (_cup.get_node("Pearls") as MultiMeshInstance3D).multimesh
	for i in mm.instance_count:
		var t := -time * (7.0 + i % 3) - i * TAU / mm.instance_count
		var r := (0.055 + 0.030 * (i % 3)) * k
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.021 * k), Vector3(cos(t) * r, 0.012 + 0.014 * (i % 2), sin(t) * r)))


## Out of his hands and over to where it opens.
func _push() -> void:
	var from := caster.global_position + Vector3(0, 0.55, 0) + forward * 0.8
	if is_instance_valid(_cup):
		from = _cup.global_position
		_cup.queue_free()
	var to := center + Vector3(0, 0.15, 0)
	var fx := particles()
	for k in 34:
		var t := randf_range(0.10, 0.16)
		var g := 6.0
		var v := (to - from) / t + Vector3(0, 0.5 * g * t, 0) + PowerParticles._any() * 1.6
		fx.puff(PowerParticles.Puff.DROP if k % 3 else PowerParticles.Puff.SPLASH, from, v, Vector2(0.05, 0.16) if k % 3 else Vector2(0.10, 0.5), t * 1.15, TEA.lerp(SUGAR, randf() * 0.6), g, 0.0, 0.0, randf() * 0.05, 0.0, 0.02 if k % 3 else 0.0)
	for k in 18:                         # where it strikes the ground
		var d := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		fx.puff(PowerParticles.Puff.DROP, center + d * 0.2, d * randf_range(2.0, 5.5) + Vector3(0, randf_range(2.0, 5.0), 0), Vector2(0.12, 0.05), 0.7, TEA.lerp(SUGAR, randf() * 0.5), 10.0, 0.2, 0.0, 0.12, 0.0, 0.03)
	sound(&"vortex_open", center + Vector3(0, 0.5, 0), 1.0, 1.0, 12.0)
#endregion


## The surface: a plane of 2 x 2 measures (and a margin), [param r] m to each; its hole is the shader's.
func _pool(in_hand: bool, r: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2.24, 2.24)      # a little more than the surface: its rim moves
	mi.mesh = pm
	mi.scale = Vector3.ONE * r
	var m := ShaderMaterial.new()
	m.shader = load("res://game/systems/powers/fx/vortex.gdshader")
	m.set_shader_parameter(&"tea", load("res://assets/powers/fx/tea.png"))
	m.set_shader_parameter(&"in_hand", 1.0 if in_hand else 0.0)
	m.set_shader_parameter(&"deep", 0.95 if in_hand else 0.62)
	m.set_shader_parameter(&"grown", 0.001)
	m.set_shader_parameter(&"warmth", 0.02 if in_hand else 0.13)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if in_hand:
		mi.custom_aabb = AABB(Vector3(-30, -30, -30), Vector3(60, 60, 60))
	return mi


func _build() -> void:
	_root = Node3D.new()
	_root.name = "Vortex"
	add_child(_root)
	center = Vector3(center.x, center.y, center.z)
	var g := ground(center)
	_root.global_transform = Transform3D(Basis.IDENTITY, Vector3(center.x, g.y + 0.035, center.z))
	_disc = _pool(false, SURFACE)
	_tea = _disc.material_override
	_disc.sorting_offset = -2.0
	_root.add_child(_disc)
	# Glossy boba pearls orbiting.
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = PowerThings.pearl()
	mm.instance_count = PEARLS
	_pearls = MultiMeshInstance3D.new()
	_pearls.multimesh = mm
	_pearls.material_override = PowerThings.material(&"pearl")
	_pearls.custom_aabb = AABB(Vector3(-12, -1, -12), Vector3(24, 10, 24))
	_root.add_child(_pearls)
	for i in PEARLS:
		_way.append([randf(), randf() * TAU, randf_range(0.8, 1.3), [0.05, 0.12, 0.35, 1.25][i % 4] * randf_range(0.7, 1.2), randf_range(0.24, 0.34)])
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
	_straw = MeshInstance3D.new()
	_straw.mesh = PowerThings.straw(0.19, 4.3)
	_straw.material_override = PowerThings.material(&"straw")
	_straw.visible = false
	_root.add_child(_straw)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.78, 0.50)
	_light.light_energy = 0.0
	_light.omni_range = 9.0
	_light.position.y = 1.3
	_root.add_child(_light)
