extends PowerEffect
## BRUTE SHOVE (蠻力推, WP-108 power 3, D-203): for one heartbeat Zhen has a brute's strength. Both hands shove
## forward and everything in front goes flying.
## 1. The shove (at once, after the short wind-up): every infected within RANGE m in a CONE° wedge ahead, with no
##    wall between, is thrown back hard (KNOCK_SPEED m/s, a low arc) and lies stunned while it gets up; it takes
##    little damage (DAMAGE): this clears a way, it does not kill. Loose objects (rigid bodies) in the wedge are
##    pushed too. Nothing behind Zhen or beyond RANGE is touched.
## 2. Air, dust and litter go out ahead with it (SHOW_TIME s). A grunt and the thump carry NOISE_RADIUS m.

const RANGE := 5.0
const CONE := 110.0
const DAMAGE := 15.0
const KNOCK_SPEED := 11.0
const KNOCK_UP := 3.5
const PROP_IMPULSE := 9.0
const NOISE_RADIUS := 12.0
const SHOW_TIME := 0.45

## Infected thrown, and the rigid bodies pushed.
var shoved : Array[Infected] = []
var pushed : Array[RigidBody3D] = []
var _t := 0.0


func begin() -> void:
	var origin := global_position
	var half := deg_to_rad(CONE * 0.5)
	var reach := RANGE * potency()
	for inf in infected_in(origin, reach + 0.5):
		var to := inf.global_position - origin
		to.y = 0.0
		if to.length() > reach or (to.length() > 0.3 and forward.angle_to(to.normalized()) > half):
			continue
		if !clear_to(inf, origin + Vector3(0, 0.6, 0)):
			continue
		hit(inf, DAMAGE, origin, KNOCK_SPEED, KNOCK_UP, DamageInfo.Type.BLUNT)
		shoved.append(inf)
	_push_props(origin, half)
	NoiseSystem.emit_noise(origin, NOISE_RADIUS, 0.6, NoiseEvent.Type.IMPACT, self)
	_show()


func _push_props(origin: Vector3, half: float) -> void:
	var q := PhysicsShapeQueryParameters3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = RANGE * potency()
	q.shape = sphere
	q.transform = Transform3D(Basis(), origin)
	q.collision_mask = 0xFFFFFFFF
	if caster is CollisionObject3D:
		q.exclude = [(caster as CollisionObject3D).get_rid()]
	for r in get_world_3d().direct_space_state.intersect_shape(q, 32):
		var b := r.get("collider") as RigidBody3D
		if b == null or b.freeze or pushed.has(b):
			continue
		var to := b.global_position - origin
		to.y = 0.0
		if to.length() < 0.05 or forward.angle_to(to.normalized()) > half:
			continue
		b.apply_central_impulse((to.normalized() + Vector3.UP * 0.3) * PROP_IMPULSE * maxf(b.mass, 1.0))
		pushed.append(b)


func _physics_process(delta: float) -> void:
	_t += delta
	if _t >= SHOW_TIME:
		end()


## What is seen of it (WP-223): a bowl of thick air leaves his palms and opens as it goes, the street bent in it; a breath behind it a second; dust is torn off
## the ground in a wedge, grit and litter with it; and each body is struck when the air gets to it.
func _show() -> void:
	var fx := particles()
	var g := ground(global_position)
	var half := deg_to_rad(CONE * 0.5)
	var reach := RANGE * potency()
	var palms := _palms()
	var aim := (forward * reach + Vector3(0, 0.05, 0))
	PowerFx.push(get_tree(), palms, palms + aim * 1.15, 0.16, reach * 0.52, 0.42, Color(0.90, 0.94, 1.0, 0.36), 0.15)
	PowerFx.push(get_tree(), palms, palms + aim * 0.95, 0.10, reach * 0.34, 0.42, Color(0.90, 0.94, 1.0, 0.22), 0.10, 0.06)
	for k in 5:                                             # the air itself, drawn out along its way
		var d := forward.rotated(Vector3.UP, randf_range(-0.5, 0.5)) + Vector3(0, randf_range(-0.22, 0.22), 0)
		fx.glow(PowerParticles.Glow.BLOW, palms + d * 0.15, d * 24.0, Vector2(0.9, 1.4), 0.20, Color(0.75, 0.84, 1.0, 0.025), 0.0, 5.0, 0.14, 0.012 * k)
	for k in 40:
		var y := pow(randf(), 1.7) * 1.7
		var d := forward.rotated(Vector3.UP, randf_range(-half, half))
		var from := g + d * randf_range(0.7, 1.6) + Vector3(0, 0.08 + y, 0)
		fx.puff(PowerParticles.Puff.WISP_A + k % 2, from, d * randf_range(9.0, 17.0) + Vector3(0, randf_range(-0.3, 0.7), 0), Vector2(0.16, randf_range(0.40, 0.80)), randf_range(0.32, 0.60), Color(0.72, 0.69, 0.62, 0.36), 0.0, 2.6, 0.0, randf() * 0.05, 0.0, 0.10)
	for k in 46:
		var d := forward.rotated(Vector3.UP, randf_range(-half, half))
		fx.puff(randi() % 8, g + d * randf_range(0.6, 1.5) + Vector3(0, randf_range(0.05, 0.5), 0), d * randf_range(5.0, 12.0) + Vector3(0, randf_range(0.1, 1.5), 0), Vector2(0.45, randf_range(1.2, 2.6)), randf_range(0.7, 1.6), Color(0.70, 0.66, 0.58, 0.36), -0.1, 2.3, 0.2, randf() * 0.06, randf_range(-0.15, 0.15))
		if k % 3 == 0:
			fx.puff(PowerParticles.Puff.GRIT, g + d * randf_range(0.8, 1.6) + Vector3(0, 0.08, 0), d * randf_range(6.0, 11.0) + Vector3(0, randf_range(1.0, 3.2), 0), Vector2(0.20, 0.85), randf_range(0.5, 0.8), Color(0.34, 0.32, 0.29, 0.95), 9.0, 0.8, 0.0, 0.0, randf_range(-1.0, 1.0))
		if k % 3 == 1:
			fx.puff(PowerParticles.Puff.PAPER_A + k % 2, g + d * randf_range(0.9, 2.4) + Vector3(0, 0.1, 0), d * randf_range(5.0, 10.0) + Vector3(0, randf_range(1.0, 3.8), 0), Vector2(0.14, 0.14), randf_range(1.1, 1.9), Color(0.70, 0.66, 0.56), 5.0, 1.3, 0.5, 0.0, randf_range(-2.0, 2.0))
	PowerFx.wave(get_tree(), g + forward * 0.4, reach * 1.1, 0.7, Color(0.70, 0.66, 0.58, 0.60), 0.9, 0.0, half, forward)
	for inf in shoved:                                      # the blow gets there when the air does
		var out := inf.global_position - global_position
		out.y = 0.0
		var at := inf.global_position + Vector3(0, 1.0, 0) - out.normalized() * 0.22
		get_tree().create_timer(maxf(out.length() - 0.8, 0.0) / 32.0).timeout.connect(func(): PowerParticles.of(get_tree()).blow(at, out.normalized() + Vector3(0, 0.12, 0), 1.15, Color(0.86, 0.90, 1.0), Color(0.66, 0.62, 0.55, 0.40), 0.0))
	sound(&"shove", global_position + Vector3(0, 0.6, 0) + forward * 0.8, 1.0, 1.0, 11.0)
	shake(0.06, 0.4)


## Between his two palms, or in front of his chest.
func _palms() -> Vector3:
	var cam := caster.get_node_or_null(^"Neck/Head/Eyes/Camera") as Node3D if caster and is_instance_valid(caster) else null
	return cam.global_position + forward * 0.72 - Vector3(0, 0.12, 0) if cam else global_position + forward * 0.72 + Vector3(0, 0.55, 0)
