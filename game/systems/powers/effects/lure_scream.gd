extends PowerEffect
## LURE SCREAM (誘嚎, WP-108 power 1, D-201): Zhen lets out the call the virus in him knows, and throws it: a
## pheromone cloud settles where he looks (up to RANGE m, on the first surface, else on the ground at RANGE)
## and calls the infected to it.
## 1. The call (at once): every infected within PULL_RADIUS of the cloud and further than CLOSE from Zhen turns
##    to the cloud. Calm, investigating and searching ones go to look at it; ones chasing him lose him (their
##    awareness is wiped) and stand dazed for DAZE s, then go to the cloud. Those within CLOSE ignore it: it is a
##    way past a crowd, not out of a fight.
## 2. The cloud (LURE_TIME s): a sickly green haze that pulses a call every PULSE s (noise of PULSE_RADIUS), so
##    more infected come, and those that lost interest come back.
## 3. End: the haze thins and is gone.
## The scream itself carries only CASTER_NOISE m (Zhen's throat, not his position, is the lure).

const GREEN := Color(0.48, 0.54, 0.27, 0.32)
const DARK := Color(0.16, 0.19, 0.10, 0.44)       # the heart of it
const RANGE := 18.0
const PULL_RADIUS := 26.0
const CLOSE := 4.0
const DAZE := 0.8
const LURE_TIME := 9.0
const PULSE := 1.5
const PULSE_RADIUS := 26.0
const CASTER_NOISE := 5.0

## Where the cloud settled, and the walkable point nearest it (where the called infected go).
var lure := Vector3.ZERO
var lure_walk := Vector3.ZERO
## Infected turned by the call: [infected, how] (&"turned" or &"broke_off").
var pulled : Array = []
var pulses := 0
var _t := 0.0
var _next_pulse := 0.0
var _breathe := 0.0
var _light : OmniLight3D
var _since := 0.0             # s since its last call
var _there := 0.0             # s till the scream has got there


func begin() -> void:
	lure = _target()
	var map := get_world_3d().navigation_map
	var near := NavigationServer3D.map_get_closest_point(map, lure)
	lure_walk = near if near != Vector3.ZERO and near.distance_to(lure) < 6.0 else lure
	NoiseSystem.emit_noise(caster.global_position, CASTER_NOISE, 0.3, NoiseEvent.Type.VOICE, self)
	_build_cloud()
	_call()
	_next_pulse = PULSE


## The point looked at: the first surface along the view within RANGE, else the ground under the point RANGE ahead.
func _target() -> Vector3:
	var cam := caster.get_node_or_null("Neck/Head/Eyes/Camera") as Node3D if caster else null
	var from := cam.global_position if cam else global_position + Vector3(0, 1.6, 0)
	var dir := -(cam if cam else self).global_transform.basis.z
	var space := get_world_3d().direct_space_state
	var hit_info := space.intersect_ray(_world_ray(from, from + dir * RANGE))
	var p : Vector3
	if hit_info.is_empty():
		p = from + Vector3(dir.x, 0, dir.z).normalized() * RANGE if Vector2(dir.x, dir.z).length() > 0.01 else from + forward * RANGE
	else:
		p = (hit_info.position as Vector3) - dir * 0.3
	var down := space.intersect_ray(_world_ray(p + Vector3(0, 0.5, 0), p + Vector3(0, -30.0, 0)))
	return (down.position as Vector3) if !down.is_empty() else Vector3(p.x, global_position.y - 0.9, p.z)


func _call() -> void:
	for inf in infected_in(lure, PULL_RADIUS):
		if inf.global_position.distance_to(caster.global_position) < CLOSE:
			continue
		var state := inf.current_state()
		if state == &"Chase" or state == &"Attack":
			inf.perception.reset()
			inf.stun(DAZE, lure_walk)
			pulled.append([inf, &"broke_off"])
		elif state != &"Stunned" and state != &"Dead":
			inf.perception.notice_hit(lure_walk)
			inf._go(&"Investigate", {"point": lure_walk})
			pulled.append([inf, &"turned"])


func _physics_process(delta: float) -> void:
	_t += delta
	var life := LURE_TIME * potency()
	if _t >= _next_pulse and _t < life:
		_next_pulse += PULSE
		pulses += 1
		_pulse()
		sound(&"lure_call", lure + Vector3(0, 0.8, 0), -6.0, 0.94, 13.0)
		NoiseSystem.emit_noise(lure_walk + Vector3(0, 0.5, 0), PULSE_RADIUS, 0.9, NoiseEvent.Type.VOICE, self)
	var k := clampf(_t / life, 0.0, 1.0)
	var fade := 1.0 - clampf((_t - (life - 1.5)) / 1.5, 0.0, 1.0)
	_since += delta
	if _t > _there:
		_breathe += delta * 26.0 * fade
	while _breathe >= 1.0:
		_breathe -= 1.0
		_coil()
	if _light:
		_light.light_energy = (0.80 + 0.20 * sin(_t * 3.1) + 1.7 * exp(-_since * 3.5)) * fade * clampf(1.0 + _since * 12.0, 0.0, 1.0)
	if k >= 1.0:
		end()


## One more breath of the cloud: it turns about itself, dark and thick low down, paler where it thins out; motes go up in it.
func _coil() -> void:
	var fx := particles()
	var a := randf() * TAU
	var r := sqrt(randf()) * 1.35
	var y := pow(randf(), 1.4) * 1.5
	var out := Vector3(cos(a), 0, sin(a))
	var round_ := Vector3(-out.z, 0, out.x) * (1.1 - 0.35 * y)
	var low := y < 0.55
	fx.puff(randi() % 8, lure + out * r * (1.0 - 0.35 * y) + Vector3(0, 0.15 + y, 0), round_ + out * (0.35 if low else -0.10) + Vector3(0, 0.05 if low else 0.45, 0), Vector2(0.9, randf_range(1.7, 2.8)), randf_range(1.8, 3.0), DARK.lerp(GREEN, clampf(y * 1.1 + randf() * 0.35, 0.0, 1.0)), 0.0, 0.25, 0.35, 0.0, randf_range(0.02, 0.09))
	if randf() < 0.35:              # it creeps out over the ground
		fx.puff(randi() % 8, lure + out * 1.2 + Vector3(0, 0.10, 0), out * randf_range(0.5, 1.1) + round_ * 0.4, Vector2(0.5, 1.5), 2.4, Color(DARK.lerp(GREEN, 0.5), 0.26), 0.0, 0.5, 0.2, 0.0, 0.05)
	if randf() < 0.55:
		fx.glow(PowerParticles.Glow.EMBER, lure + out * r + Vector3(0, 0.2, 0), round_ * 0.9 + Vector3(0, randf_range(0.5, 1.2), 0), Vector2(0.022, 0.045), randf_range(1.2, 2.2), Color(0.62, 1.0, 0.28, 0.9), 0.0, 0.3)


## It calls: the light in it leaps, the air goes out from it in a ring, and what they smell of it runs along the ground to each it has turned.
func _pulse() -> void:
	_since = 0.0
	var fx := particles()
	var mid := lure + Vector3(0, 0.8, 0)
	fx.glow(PowerParticles.Glow.SOFT, mid, Vector3.ZERO, Vector2(1.2, 4.2), 0.55, Color(0.50, 0.85, 0.22, 0.16))
	fx.glow(PowerParticles.Glow.SPECKS, mid, Vector3(0, 0.6, 0), Vector2(0.8, 3.2), 0.8, Color(0.62, 1.0, 0.28, 0.8))
	PowerFx.wave(get_tree(), lure, 4.2, 1.1, Color(0.42, 0.60, 0.22, 0.42), 0.7, 0.35)
	var n := 0
	for e in pulled:
		var inf := e[0] as Infected
		if n >= 6 or !is_instance_valid(inf) or inf.is_dead or inf.global_position.distance_to(lure) < 2.5:
			continue
		n += 1
		_scent(mid, inf.global_position + Vector3(0, 1.5, 0), 0.9)


## A thread of it from [param a] to [param b], there in [param sec].
func _scent(a: Vector3, b: Vector3, sec: float) -> void:
	var fx := particles()
	var v := (b - a) / sec
	var side := v.cross(Vector3.UP).normalized()
	for k in 7:
		var late := 0.07 * k
		var off := side * sin(k * 1.7) * 0.25 + Vector3(0, cos(k * 2.3) * 0.15, 0)
		fx.puff(PowerParticles.Puff.WISP_A + k % 2, a + off, v, Vector2(0.10, 0.34), sec, Color(GREEN, 0.34 * (1.0 - k * 0.09)), 0.0, 0.0, 0.25, late, 0.0, minf(0.14, 0.9 / maxf(v.length(), 1.0)))
		if k % 2 == 0:
			fx.glow(PowerParticles.Glow.EMBER, a + off, v, Vector2(0.04, 0.02), sec, Color(0.62, 1.0, 0.28, 0.9), 0.0, 0.0, 0.0, late)


func _build_cloud() -> void:
	var root := Node3D.new()
	root.name = "LureCloud"
	add_child(root)
	root.global_position = lure
	_light = OmniLight3D.new()
	_light.light_color = Color(0.66, 0.95, 0.36)
	_light.omni_range = 7.0
	_light.light_energy = 0.0
	_light.position = Vector3(0, 0.9, 0)
	root.add_child(_light)
	_throw()
	sound(&"lure_scream", caster.global_position + Vector3(0, 0.6, 0) + forward * 0.5, 0.0, 1.0, 10.0)
	sound(&"lure_call", lure + Vector3(0, 0.8, 0), 0.0, 1.0, 13.0)


## The scream is seen to go there (WP-223): rings of air out of his mouth, one after another, his breath drawn out along them; and where they strike, it settles.
func _throw() -> void:
	var fx := particles()
	var cam := caster.get_node_or_null(^"Neck/Head/Eyes/Camera") as Node3D if caster else null
	var eye := cam.global_position if cam else global_position + Vector3(0, 0.75, 0)
	var to := lure + Vector3(0, 0.9, 0)
	var dir := (to - eye).normalized()
	var mouth := eye + dir * 0.45 + Vector3(0, -0.10, 0)
	var far := mouth.distance_to(to)
	var sec := clampf(far / 26.0, 0.22, 0.60)
	for k in 4:
		PowerFx.push(get_tree(), mouth, to, 0.10 + 0.02 * k, 0.75 + far * 0.055, sec, Color(0.62, 0.90, 0.32, 0.50), 0.07, 0.10 * k)
	for k in 26:
		var d := (dir + PowerParticles._any() * 0.055).normalized()
		fx.puff(PowerParticles.Puff.WISP_A + k % 2, mouth + d * 0.15, d * far / sec * randf_range(0.75, 1.0), Vector2(0.05, randf_range(0.30, 0.65)), sec * randf_range(0.9, 1.15), Color(GREEN, 0.30), 0.0, 0.0, 0.1, 0.40 * k / 26.0, 0.0, 0.06)
	_there = sec
	_since = -sec                                    # its light comes up when they get there
	for k in 30:                                     # and it bursts open
		var a := TAU * k / 30.0 + randf() * 0.2
		var o := Vector3(cos(a), 0, sin(a))
		fx.puff(randi() % 8, lure + o * 0.2 + Vector3(0, randf_range(0.2, 1.0), 0), o * randf_range(1.5, 4.0) + Vector3(0, randf_range(0.0, 1.0), 0), Vector2(0.6, randf_range(1.8, 3.0)), randf_range(1.6, 2.8), DARK.lerp(GREEN, randf()), 0.0, 2.2, 0.3, sec * randf_range(0.85, 1.1), randf_range(-0.05, 0.08))
	get_tree().create_timer(sec).timeout.connect(func():
		if is_inside_tree():
			_pulse())
