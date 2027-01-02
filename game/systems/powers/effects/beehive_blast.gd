extends PowerEffect
## BEEHIVE BLAST (蜂炮, WP-106, D-083; rebuilt WP-218, D-291): the Yanshui beehive fireworks rack. Phases:
## 1. Activation (ANTICIPATION s): an oversized rack slams down 3 m ahead: battens and netting, a rocket in every mesh, red cloth, couplets, lanterns.
##    Zhen holds the end of its fuse and lights it with three sticks of incense (PowerHands); the fire runs along the cord, up both posts and across
##    the rows, spitting sparks, smoke gathers; his hands go to his ears. No damage yet, but whoever is on him already is thrown out before it
##    (WP-252: they stood between him and the rack, and not one rocket met them).
## 2. Eruption: ROCKETS rockets streak out over ERUPTION s into a cone in front (RANGE m, HALF_ANGLE°), each aimed at an infected in the cone
##    (or open ground); each impact is a gold-orange burst that damages and flings infected within BURST_RADIUS. With them goes the rest of the rack:
##    hundreds that only look and sound (WILD to each). Every rocket seen leaving is gone from its mesh. The rack lights the street; the noise
##    carries far; drums somewhere behind the houses.
## 3. End: the empty rack smoulders, falls on its face and is gone in its own smoke; paper comes down like snow (LINGER s).

const ANTICIPATION := 0.95
const LIT := 0.30                # s into it: the incense touches the fuse
const ERUPTION := 1.4
const LINGER := 1.9
const ROCKETS := 48
const RANGE := 14.0
const HALF_ANGLE := 60.0
const BURST_RADIUS := 1.6
const ROCKET_DAMAGE := 14.0
const ROCKET_SPEED := 32.0
const NOISE_RADIUS := 60.0
const RACK_OFFSET := 3.0
## The rack stands ahead and to the right, so it never hides the target area (readability).
const RACK_SIDE := 1.8
const RACK_SCALE := 0.86
## The rack's landing throws those within CLEAR m before him to about THROWN m: into its fire.
const CLEAR := 5.5
const CLEAR_ANGLE := 100.0
const THROWN := 7.0
## Rockets for the eye and the ear to each one that hits (48 x 5.5 empties the rack).
const WILD := (BeehiveRack.ROWS * BeehiveRack.COLS - ROCKETS) / float(ROCKETS)
const FIRES := [Color(1.0, 0.50, 0.12), Color(1.0, 0.82, 0.25), Color(1.0, 0.26, 0.10), Color(1.0, 0.66, 0.18)]
const SMOKE := Color(0.62, 0.60, 0.58, 0.50)
const CORD := 30                 # pieces the fuse is drawn in

## Set pieces (the Temple Watch's hives, WP-078 stage 3, D-134): the effect stands at a rack already built
## in the world, so none is built; its own position is the rack's, [member forward] the way it fires.
var at_rack := false
## Where the rack is to come down, when nobody casts it (Tamsui's pier); else it comes down before the caster.
var stand_at := Vector3.INF
## It stands behind a railing, or is itself a solid thing: what flies from it is let over that first (m).
var over := 0.0
## The height of the water before it, if there is any: the empty rack goes over the edge.
var water := -INF
var phase := &"activation"
var rack : Node3D
var light : OmniLight3D
var rockets_fired := 0
## Those that only look and sound.
var wild_fired := 0
var bursts := 0
## How far from the rack the farthest one burst (m).
var farthest := 0.0
var hits := 0
var thrown := 0
var _rng := RandomNumberGenerator.new()
var _flying : Array = []   # [from, to, t, duration]
var _look : BeehiveRack     # the power's own, as it is seen: drops, shakes, falls
var _from : BeehiveRack     # the one the rockets leave: its own, or the one that stands here
var _cord : MultiMesh
var _cord_from := Vector3.ZERO
var _t := 0.0
var _erupted := 0.0
var _pop_left := 0.0
var _smoke := 0.0
var _whistle_left := 0.0
var _targets : Array[Infected] = []
static var _drums_ms := 0


func begin() -> void:
	_rng.randomize()
	_build_rack()
	phase = &"activation"
	if at_rack:
		sound(&"hive_fuse", rack.global_position, 0.0, 1.0, 12.0)
	else:
		_drop_in()
	if PlayClock.msec() - _drums_ms > 6000 or _drums_ms == 0:      # one temple is enough, however many racks go off
		_drums_ms = PlayClock.msec()
		sound(&"hive_drums", rack.global_position + forward * 26.0 + Vector3(0, 6, 0), -4.0, 1.0, 26.0)
	await get_tree().create_timer(ANTICIPATION).timeout
	if !is_inside_tree():
		return
	phase = &"eruption"
	light.light_energy = 6.0
	light.omni_range = 26.0
	NoiseSystem.emit_noise(rack.global_position, NOISE_RADIUS, 1.0, NoiseEvent.Type.GUNSHOT, caster)
	sound(&"hive_roll", rack.global_position + Vector3(0, 1.4, 0), 2.0, 1.0, 16.0)
	shake(0.035, ERUPTION + 0.5)
	_targets = cone_targets()
	_erupted = 0.0
	await get_tree().create_timer(ERUPTION).timeout
	if !is_inside_tree():
		return
	while rockets_fired < ROCKETS:         # a slow frame must not keep any back
		_launch(_targets, rockets_fired)
	await get_tree().create_timer(0.6).timeout
	if !is_inside_tree():
		return
	phase = &"end"
	var tw := create_tween()
	tw.tween_property(light, "light_energy", 0.0, LINGER * 0.7)
	_fall()
	await get_tree().create_timer(LINGER).timeout
	end()


## Infected in the cone in front of the rack.
func cone_targets() -> Array[Infected]:
	var out : Array[Infected] = []
	var origin := rack.global_position
	for inf in infected_in(origin, RANGE):
		var to := inf.global_position - origin
		to.y = 0.0
		if (to.length() < 0.5 or rad_to_deg(forward.angle_to(to.normalized())) <= HALF_ANGLE) and clear_to(inf, origin + forward * over + Vector3(0, 1.5, 0)):
			out.append(inf)
	return out


func in_area(p: Vector3) -> bool:
	var to := p - rack.global_position
	to.y = 0.0
	return to.length() <= RANGE and (to.length() < 0.5 or rad_to_deg(forward.angle_to(to.normalized())) <= HALF_ANGLE)


#region Rockets
## The next rocket's place in the rack (and it is gone from there).
func _slot() -> Vector3:
	var p : Variant = _from.take() if _from and is_instance_valid(_from) else null
	return p if p != null else rack.global_position + Vector3(_rng.randf_range(-0.8, 0.8), _rng.randf_range(0.6, 2.2), 0)


func _launch(targets: Array[Infected], i: int) -> void:
	var to : Vector3
	var live := targets.filter(func(t): return is_instance_valid(t) and !t.is_dead)
	if !live.is_empty() and i % 4 != 3:
		var t : Infected = live[i % live.size()]
		to = t.global_position + Vector3(_rng.randf_range(-0.4, 0.4), 1.0, _rng.randf_range(-0.4, 0.4))
	else:
		var ang := deg_to_rad(_rng.randf_range(-HALF_ANGLE, HALF_ANGLE))
		var d := _rng.randf_range(3.0, RANGE)
		to = rack.global_position + forward.rotated(Vector3.UP, ang) * d + Vector3(0, 0.3, 0)
	var from := _slot()
	to = _way(from, to)   # a rocket bursts on the first wall in its way, never beyond it
	var sec := maxf(from.distance_to(to) / ROCKET_SPEED, 0.12)
	_flying.append([from, to, 0.0, sec])
	_streak(from, to, sec, 1.2, FIRES[i % FIRES.size()], 8, 0.22)
	rockets_fired += 1
	while wild_fired < int(rockets_fired * WILD + 0.5):
		_wild()


func _way(from: Vector3, to: Vector3) -> Vector3:
	return clip_to_world(from + (to - from).normalized() * over, to)


## One of the hundreds that nobody aimed: up, across, anywhere in front of the rack; most crack at the end of their way.
func _wild() -> void:
	wild_fired += 1
	var from := _slot()
	var dir := forward.rotated(Vector3.UP, deg_to_rad(_rng.randf_range(-HALF_ANGLE - 18.0, HALF_ANGLE + 18.0)))
	dir = (dir + Vector3.UP * pow(_rng.randf(), 1.6) * 1.15 + Vector3.UP * -0.05).normalized()
	var to := _way(from, from + dir * _rng.randf_range(7.0, 21.0))
	var sec := maxf(from.distance_to(to) / _rng.randf_range(24.0, 40.0), 0.10)
	var c : Color = FIRES[_rng.randi() % FIRES.size()]
	_streak(from, to, sec, _rng.randf_range(-0.6, 0.9), c, 4, 0.16)
	if _rng.randf() < 0.62:
		var fx := particles()
		fx.glow(PowerParticles.Glow.STAR, to, Vector3.ZERO, Vector2(0.8, 2.8), 0.20, Color(c, 1.1), 0.0, 0.0, 0.0, sec)
		fx.glow(PowerParticles.Glow.SOFT, to, Vector3.ZERO, Vector2(2.4, 1.6), 0.16, Color(c, 0.7), 0.0, 0.0, 0.0, sec)
		fx.sparks(to, Vector3.UP, 9, 8.0, Color(c, 1.2), 1.0, 0.65, 0.065, 6.0, sec)


## A rocket's way: fire at its mouth, a burning head drawn out behind, sparks and smoke that stay along it. [param high]: how far it bows up (m).
func _streak(from: Vector3, to: Vector3, sec: float, high: float, c: Color, crumbs: int, size: float) -> void:
	var fx := particles()
	var g := 8.0 * high / (sec * sec)                       # a bow of [high] m in [sec]
	var v := (to - from) / sec + Vector3(0, 0.5 * g * sec, 0)
	fx.glow(PowerParticles.Glow.STREAK, from, v, Vector2(size, size), sec * 1.02, Color(c, 2.0), g, 0.0, 0.11)
	fx.glow(PowerParticles.Glow.SOFT, from, v, Vector2(size * 4.0, size * 3.0), sec * 1.02, Color(c, 0.55), g)
	fx.glow(PowerParticles.Glow.FIRE_A + _rng.randi() % 3, from, forward * 1.5, Vector2(0.18, 0.55), 0.12, Color(c, 0.9))
	for k in crumbs:
		var t := sec * (k + _rng.randf()) / crumbs
		var p := from + v * t - Vector3(0, 0.5 * g * t * t, 0)
		fx.glow(PowerParticles.Glow.EMBER, p, PowerParticles._any() * 0.7, Vector2(0.10, 0.02), _rng.randf_range(0.25, 0.7), Color(1.0, 0.62, 0.22, 0.9), 2.5, 1.0, 0.0, t)
		if k % 2 == 0:
			fx.puff(_rng.randi() % 8, p, PowerParticles._any() * 0.35 + Vector3(0, 0.25, 0), Vector2(0.30, _rng.randf_range(1.1, 2.0)), _rng.randf_range(1.0, 2.0), Color(SMOKE, 0.13), 0.0, 1.0, 0.25, t, 0.05)


func _physics_process(delta: float) -> void:
	_t += delta
	_pop_left -= delta
	_whistle_left -= delta
	if phase == &"eruption" and rockets_fired < ROCKETS:
		_erupted += delta
		var due := mini(int(_erupted / ERUPTION * ROCKETS) + 1, ROCKETS)
		while rockets_fired < due:
			_launch(_targets, rockets_fired)
		if _whistle_left <= 0.0:
			_whistle_left = 0.11
			sound(&"hive_whistle", rack.global_position + forward * 3.0 + Vector3(_rng.randf_range(-2, 2), 2.0, 0), -5.0, _rng.randf_range(0.85, 1.25), 11.0)
	var i := _flying.size() - 1
	while i >= 0:
		var f : Array = _flying[i]
		f[2] += delta
		if f[2] >= f[3]:
			_burst(f[1])
			_flying.remove_at(i)
		i -= 1
	if light and phase == &"eruption":
		light.light_energy = _rng.randf_range(4.2, 6.2)
	elif light and phase == &"activation":
		light.light_energy = _rng.randf_range(0.8, 1.6) * (1.0 if at_rack or _t > LIT else 0.35)
	if phase == &"eruption":
		_smoke += delta * 80.0            # so many a second, however fast the machine: every puff is drawn over the ones behind it
		while _smoke >= 1.0:
			_smoke -= 1.0
			_smoulder(1)
		if _look:
			_look.position = Vector3(_rng.randf_range(-0.012, 0.012), 0, _rng.randf_range(0.0, 0.03))      # it kicks
	elif phase == &"activation":
		_burn_fuse()
	elif _t < 6.0 and _rng.randf() < 0.35:
		_smoulder(1)


func _burst(at: Vector3) -> void:
	bursts += 1
	farthest = maxf(farthest, at.distance_to(rack.global_position))
	for inf in infected_in(at, BURST_RADIUS):
		if in_area(inf.global_position) and clear_to(inf, at + Vector3(0, 0.6, 0)):
			hit(inf, ROCKET_DAMAGE * potency(), at - forward * 0.5, 5.5, 3.5)
			hits += 1
	var c : Color = FIRES[bursts % FIRES.size()]
	var fx := particles()
	fx.glow(PowerParticles.Glow.CORE, at, Vector3.ZERO, Vector2(1.1, 2.4), 0.13, Color(1.0, 0.86, 0.60, 0.9))
	fx.glow(PowerParticles.Glow.STAR, at, Vector3.ZERO, Vector2(1.2, 3.4), 0.24, Color(c, 1.4))
	fx.glow(PowerParticles.Glow.FIRE_A + bursts % 3, at, Vector3(0, 0.8, 0), Vector2(0.7, 1.9), 0.30, Color(c, 1.0), 0.0, 0.0, 0.0, 0.0, 0.3)
	fx.sparks(at, Vector3.UP, 15, 10.0, Color(c, 1.3), 1.0, 0.75, 0.06)
	for k in 5:                            # gold that hangs and falls
		fx.glow(PowerParticles.Glow.EMBER, at, PowerParticles._any() * _rng.randf_range(2.0, 4.5) + Vector3(0, 1.5, 0), Vector2(0.09, 0.03), _rng.randf_range(0.7, 1.3), Color(1.0, 0.78, 0.30, 1.2), 4.5, 1.4)
	fx.cloud(at, 3, 1.6, 2.0, 1.9, Color(SMOKE, SMOKE.a * 0.55), 0.5, 0.5)
	if bursts % 2 == 0:
		fx.puff(PowerParticles.Puff.PAPER_A + bursts % 4 / 2, at, PowerParticles._any() * 3.0 + Vector3(0, 3.0, 0), Vector2(0.10, 0.09), 2.4, BeehiveRack.PAPERS[bursts % BeehiveRack.PAPERS.size()], 2.6, 1.8, 0.8, 0.0, _rng.randf_range(-2.0, 2.0))
	PowerFx.flash(get_tree(), at + Vector3(0, 0.3, 0), c, 5.0, 8.0, 0.22)
	if _pop_left <= 0.0:
		_pop_left = 0.05
		sound(&"hive_pop", at, 1.0, _rng.randf_range(0.88, 1.18), 11.0)
#endregion


#region The rack
func _build_rack() -> void:
	rack = Node3D.new()
	rack.name = "BeehiveRack"
	add_child(rack)
	var right := forward.cross(Vector3.UP).normalized()
	rack.global_position = global_position if at_rack else (stand_at if stand_at != Vector3.INF else ground(global_position + forward * RACK_OFFSET + right * RACK_SIDE))
	rack.look_at(rack.global_position + forward, Vector3.UP)
	if at_rack:
		_from = BeehiveRack.at_place(get_tree(), global_position)
		over = maxf(over, 1.1)                      # (out of the block it is made of; until WP-218 every rocket burst inside it)
	else:
		_rack_model()
	light = OmniLight3D.new()
	light.light_color = Color(1.0, 0.58, 0.20)
	light.light_energy = 0.5
	light.omni_range = 7.0
	light.position = Vector3(0, 1.7, -1.15)
	rack.add_child(light)


## The oversized rack itself (the power's own, not a set piece's), full.
func _rack_model() -> void:
	_look = BeehiveRack.new(RACK_SCALE)
	rack.add_child(_look)
	_from = _look
	_cord = MultiMesh.new()
	_cord.transform_format = MultiMesh.TRANSFORM_3D
	var cm := CylinderMesh.new()
	cm.top_radius = 0.009
	cm.bottom_radius = 0.009
	cm.height = 1.0
	cm.radial_segments = 5
	cm.rings = 1
	_cord.mesh = cm
	_cord.instance_count = CORD
	var cmi := MultiMeshInstance3D.new()
	cmi.name = "Fuse"
	cmi.multimesh = _cord
	cmi.material_override = PowerThings.material(&"fuse")
	cmi.top_level = true
	add_child(cmi)
	cmi.global_transform = Transform3D.IDENTITY


## It comes down out of nowhere, all of it at once, and the street jumps.
func _drop_in() -> void:
	_look.position.y = 2.6
	_look.rotation.z = 0.07
	var tw := create_tween()
	tw.tween_property(_look, "position:y", 0.0, 0.15).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(_look, "rotation:z", 0.0, 0.15)
	tw.tween_callback(_landed)
	tw.tween_property(_look, "scale", Vector3(1.05, 0.93, 1.05) * RACK_SCALE, 0.05)
	tw.tween_property(_look, "scale", Vector3.ONE * RACK_SCALE, 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _landed() -> void:
	sound(&"hive_drop", rack.global_position + Vector3(0, 0.5, 0), 1.0, 1.0, 11.0)
	shake(0.04, 0.3)
	_make_room()
	var fx := particles()
	for k in 22:
		var d := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 22.0)
		fx.puff(_rng.randi() % 8, rack.global_position + d * Vector3(1.0, 0, 0.6) + Vector3(0, 0.1, 0), d * _rng.randf_range(1.8, 3.8) + Vector3(0, 0.4, 0), Vector2(0.3, 1.1), _rng.randf_range(0.6, 1.1), Color(0.70, 0.66, 0.58, 0.42), 0.0, 2.4, 0.1)


func _make_room() -> void:
	if caster == null or stand_at != Vector3.INF:
		return
	var him := caster.global_position
	for inf in infected_in(him, CLEAR):
		var to := inf.global_position - him
		to.y = 0.0
		var d := to.length()
		if inf.flying or (d > 0.4 and rad_to_deg(forward.angle_to(to / d)) > CLEAR_ANGLE) or !clear_to(inf, him + Vector3(0, 0.6, 0)):
			continue
		var way := (to.normalized() * 0.6 + forward).normalized()
		inf.fling(way * clampf((THROWN - d) / 0.7, 3.0, 9.0) + Vector3.UP * 3.4)
		thrown += 1


## Where the fuse is, [param u] 0 (its end, in his left hand) to 1 (the foot of the rack).
func _cord_at(u: float) -> Vector3:
	var foot := rack.global_position + Vector3(0, 0.05, 0)
	var g := foot.y - 0.03
	var down := Vector3(_cord_from.x, g, _cord_from.z) + forward * 0.45
	if u < 0.30:
		var k := u / 0.30
		return _cord_from.lerp(down, k * k * (3.0 - 2.0 * k)) * Vector3(1, 0, 1) + Vector3(0, lerpf(_cord_from.y, g, pow(k, 0.7)), 0)
	var k2 := (u - 0.30) / 0.70
	var side := forward.cross(Vector3.UP)
	return down.lerp(foot, k2) + side * sin(k2 * 9.0) * 0.16 * sin(k2 * PI)


## The cord, and the fire along it: to the rack, up both posts, across the rows.
func _burn_fuse() -> void:
	if at_rack:
		_smoulder(1)
		particles().sparks(rack.global_position + Vector3(_rng.randf_range(-1, 1), _rng.randf_range(0.5, 2.2), 0) + forward * 0.2, forward + Vector3.UP * 0.6, 3, 3.5, Color(1.0, 0.75, 0.3, 1.1), 0.6, 0.4, 0.04)
		return
	if _cord == null:
		return
	var h := hands()
	if _t < LIT + 0.10 or _cord_from == Vector3.ZERO:
		if h and h.is_up():
			_cord_from = h.in_world(h.hand(-1) * Transform3D(Basis.IDENTITY, PowerHands.PINCH_L)).origin
		else:
			_cord_from = rack.global_position - forward * 1.6 + Vector3(0, 0.05, 0)
	else:
		_cord_from.y = maxf(_cord_from.y - 0.055, rack.global_position.y + 0.05)      # let go
	var u := clampf((_t - LIT) / 0.30, 0.0, 1.0)
	for i in CORD:
		var a := _cord_at(i / float(CORD))
		var b := _cord_at((i + 1) / float(CORD))
		var gone := i / float(CORD) < u or _t < 0.06
		var d := b - a
		var y := d.normalized() if d.length() > 0.0001 else Vector3.UP
		var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
		_cord.set_instance_transform(i, Transform3D(Basis(x, y * d.length() * 1.04, x.cross(y)) if !gone else Basis.from_scale(Vector3.ONE * 0.0001), (a + b) * 0.5))
	if _t < LIT:
		return
	if !has_meta(&"lit"):
		set_meta(&"lit", true)
		sound(&"hive_fuse", _cord_from, 1.0, 1.0, 9.0)
	var fx := particles()
	if u < 1.0:
		_spit(fx, _cord_at(u), 5)
		return
	var k := clampf((_t - LIT - 0.30) / (ANTICIPATION - LIT - 0.30), 0.0, 1.0)
	var top := BeehiveRack.SLOT0.y + (BeehiveRack.ROWS - 1) * BeehiveRack.SLOT.y
	for sx in [-1.0, 1.0]:                          # up the posts, and in along every row it has reached
		var y := lerpf(0.5, top, minf(k * 1.6, 1.0))
		_spit(fx, _look.to_global(Vector3(sx * 1.26, y, -0.27)), 3)
		for n in 3:
			var row := _rng.randi() % BeehiveRack.ROWS
			var ry := BeehiveRack.SLOT0.y + row * BeehiveRack.SLOT.y
			if ry < y:
				_spit(fx, _look.to_global(Vector3(sx * _rng.randf_range(1.24 - 1.24 * k, 1.24), ry + 0.04, -0.27)), 1)
	if h and h.held and _t > LIT + 0.42:             # the incense has done its work: away with it
		h.drop()
	_smoulder(1)


func _spit(fx: PowerParticles, at: Vector3, n: int) -> void:
	fx.sparks(at, Vector3.UP, n, 3.4, Color(1.0, 0.74, 0.28, 1.2), 0.8, 0.45, 0.035, 8.0)
	fx.glow(PowerParticles.Glow.SOFT, at, Vector3.ZERO, Vector2(0.35, 0.2), 0.07, Color(1.0, 0.62, 0.22, 0.9))


## Thick smoke off the whole of it.
func _smoulder(n: int) -> void:
	var fx := particles()
	for k in n:
		var p := rack.global_position + rack.global_basis.x.normalized() * _rng.randf_range(-1.1, 1.1) + Vector3(0, _rng.randf_range(0.4, 2.3), 0) + forward * 0.25
		fx.puff(_rng.randi() % 8, p, forward * _rng.randf_range(0.2, 1.6) + Vector3(0, _rng.randf_range(0.5, 1.4), 0), Vector2(0.5, _rng.randf_range(1.6, 2.8)), _rng.randf_range(1.6, 3.2), SMOKE, -0.15, 0.7, 0.5, 0.0, _rng.randf_range(-0.05, 0.05))


## Empty: embers in the frame, then it goes over on its face and is not there when the smoke clears. The paper comes down.
func _fall() -> void:
	var fx := particles()
	for k in 70:
		var p := rack.global_position + forward * _rng.randf_range(-1.0, 9.0) + forward.cross(Vector3.UP) * _rng.randf_range(-5.0, 5.0) + Vector3(0, _rng.randf_range(2.5, 6.0), 0)
		fx.puff(PowerParticles.Puff.PAPER_A + k % 2, p, Vector3(_rng.randf_range(-0.6, 0.6), -0.4, _rng.randf_range(-0.6, 0.6)), Vector2(0.085, 0.075), _rng.randf_range(2.0, 3.6), BeehiveRack.PAPERS[k % 3], 1.6, 1.6, 1.2, _rng.randf() * 0.5, _rng.randf_range(-1.6, 1.6))
	if _look == null:
		return
	for k in 14:
		fx.glow(PowerParticles.Glow.EMBER, _look.to_global(Vector3(_rng.randf_range(-1.2, 1.2), _rng.randf_range(0.5, 2.6), -0.2)), Vector3(0, _rng.randf_range(0.2, 0.9), 0), Vector2(0.06, 0.02), _rng.randf_range(0.6, 1.4), Color(1.0, 0.45, 0.12, 1.0), -0.3, 0.5)
	var tw := create_tween()
	tw.tween_interval(0.25)
	if water > -INF:
		_overboard(tw)
		return
	tw.tween_property(_look, "rotation:x", -PI * 0.49, 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func():
		sound(&"hive_fall", rack.global_position + forward * 1.4, 0.0, 1.0, 10.0)
		shake(0.03, 0.25)
		particles().cloud(rack.global_position + forward * 1.4 + Vector3(0, 0.2, 0), 18, 3.2, 1.9, 1.7, Color(0.60, 0.58, 0.55, 0.55), 0.5, 0.4))
	tw.tween_interval(0.14)
	tw.tween_property(_look, "scale", Vector3.ONE * 0.01, 0.10)


## Over the railing, on its face, and into the river.
func _overboard(tw: Tween) -> void:
	var y := water - rack.global_position.y
	tw.tween_property(_look, "position", Vector3(0, 0.55, -0.55), 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(_look, "rotation:x", -PI * 0.28, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(_look, "position", Vector3(0, y, -2.3), 0.42).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_look, "rotation:x", -PI * 0.62, 0.42)
	tw.tween_callback(func():
		var at := Vector3(rack.global_position.x, water, rack.global_position.z) + forward * 3.2
		sound(&"hive_splash", at, 0.0, 1.0, 12.0)
		var fx := particles()
		for k in 40:
			var d := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 40.0)
			fx.puff(_rng.randi() % 8, at + d * Vector3(1.4, 0, 1.0), d * _rng.randf_range(0.8, 2.6) + Vector3(0, _rng.randf_range(2.5, 6.5), 0), Vector2(0.25, _rng.randf_range(0.7, 1.4)), _rng.randf_range(0.7, 1.2), Color(0.78, 0.84, 0.86, 0.5), 7.5, 0.6, 0.0))
	tw.tween_property(_look, "position:y", y - 3.6, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(_look.hide)
#endregion
