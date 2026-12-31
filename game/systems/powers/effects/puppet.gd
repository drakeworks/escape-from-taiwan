extends PowerEffect
## PUPPET (傀儡, WP-108 power 5, D-205): Zhen reaches into the hive and takes one infected by the strings. The
## nearest one he looks at (within RANGE, in a CONE° wedge, no wall between) is his for PUPPET_TIME s:
## - it hunts the other infected: every TICK s it picks the nearest living one within HUNT_RADIUS and chases and
##   strikes it (its attacks hurt infected while it is a puppet); it never goes for Zhen;
## - the others turn on it: those within HUNT_RADIUS see it as prey (the "puppet" category in their targets)
##   and the hits it lands make them look its way;
## - violet threads run over it (fx/taken.gdshader), and it hangs on five strings of light (WP-223): from Zhen's fingers while his hand is up, then from a
##   cross nobody holds, over its head.
## When the time is up, or it dies, the strings go: it stands dazed for RELEASE_DAZE s and is an ordinary infected
## again (and Zhen is the nearest thing to bite). With nobody to take hold of, the cast is given back (serum,
## recharge).

const RANGE := 14.0
const CONE := 40.0
const PUPPET_TIME := 10.0
const TICK := 0.25
const HUNT_RADIUS := 20.0
const RELEASE_DAZE := 1.0
const CATEGORY := &"puppet"

var puppet : Infected
## Infected the puppet struck, and those that went for it (for the tests).
var struck : Array[Infected] = []
var turned : Array[Infected] = []
var refunded := false
var _t := 0.0
var _next := 0.0
var _mat : ShaderMaterial
var _before := {}
var _released := false


func begin() -> void:
	puppet = _pick()
	if puppet == null:
		_refund()
		end()
		return
	puppet.set_meta(&"puppet", true)
	puppet.perception.set_active(false)
	puppet.perception.reset()
	EntityRegistry.register(puppet, [CATEGORY])
	puppet.attack_landed.connect(_on_struck)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://game/systems/powers/fx/taken.gdshader")
	for m in puppet.humanoid.visual.find_children("*", "MeshInstance3D", true, false):
		_before[m] = (m as GeometryInstance3D).material_overlay
		(m as GeometryInstance3D).material_overlay = _mat
	sound(&"puppet_take", puppet.global_position + Vector3(0, 1.0, 0), 0.0, 1.0, 9.0)
	_string_up()
	_tick()


## The strings: a mesh drawn anew every frame, and the joints they are tied to (its two hands, its knees, its head).
const TIED : Array[StringName] = [&"Wrist.R", &"LowerLeg.R", &"Head", &"LowerLeg.L", &"Wrist.L"]
const LET_GO := 0.7           # s from his fingers to the cross over its head
var _lines : ImmediateMesh
var _skel : Skeleton3D
var _bones : Array[int] = []
var _fingers : Array[Vector3] = []
var _held := 1.0              # 1: his fingers hold them; 0: the cross does
var _jerk := 1.0
var _swing := Vector3.ZERO


func _string_up() -> void:
	_skel = puppet.humanoid.visual.find_children("*", "Skeleton3D", true, false).front() as Skeleton3D
	for b in TIED:
		_bones.append(_skel.find_bone(b) if _skel else -1)
	_lines = ImmediateMesh.new()
	var mi := MeshInstance3D.new()
	mi.name = "Strings"
	mi.mesh = _lines
	mi.top_level = true
	mi.custom_aabb = AABB(Vector3(-500, -100, -500), Vector3(1000, 400, 1000))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = load("res://game/systems/powers/fx/thread.gdshader")
	m.render_priority = 2
	mi.material_override = m
	add_child(mi)
	mi.global_transform = Transform3D.IDENTITY
	for i in 5:                   # they take hold: a spark at every joint
		var at := _joint(i)
		var fx := particles()
		fx.glow(PowerParticles.Glow.CORE, at, Vector3.ZERO, Vector2(0.10, 0.36), 0.16, Color(0.72, 0.45, 1.0, 1.0))
		fx.glow(PowerParticles.Glow.SPECKS, at, Vector3(0, 0.3, 0), Vector2(0.2, 0.9), 0.45, Color(0.72, 0.45, 1.0, 1.1))
		fx.sparks(at, Vector3.UP, 5, 3.0, Color(0.72, 0.45, 1.0, 1.1), 0.7, 0.5, 0.03, 5.0)


func _joint(i: int) -> Vector3:
	if _skel and is_instance_valid(_skel) and _bones[i] >= 0:
		return _skel.global_transform * _skel.get_bone_global_pose(_bones[i]).origin
	return puppet.global_position + puppet.global_basis.x * [0.32, 0.12, 0.0, -0.12, -0.32][i] + Vector3(0, [0.95, 0.5, 1.6, 0.5, 0.95][i], 0)


## Where the string of finger [param i] begins now: at its tip, while his hand is up.
func _finger(h: PowerHands, i: int) -> Vector3:
	return h.in_world(h.hand(1) * Transform3D(Basis.IDENTITY, [Vector3(-0.055, -0.045, -0.115), Vector3(-0.028, -0.050, -0.178), Vector3(-0.004, -0.052, -0.186), Vector3(0.020, -0.052, -0.176), Vector3(0.044, -0.045, -0.150)][i])).origin


func _process(delta: float) -> void:
	if _lines == null or puppet == null or _released or !is_instance_valid(puppet):
		return
	_lines.clear_surfaces()
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var h := hands()
	var up : bool = h != null and h.is_up() and h.move == &"puppet_take" and h.t < 1.25
	_held = move_toward(_held, 1.0 if up else 0.0, delta / LET_GO)
	_jerk = maxf(_jerk - delta * 2.4, 0.0)
	_mat.set_shader_parameter(&"shown", clampf(_t * 5.0, 0.0, 1.0) * clampf((PUPPET_TIME * potency() - _t) / 0.5, 0.0, 1.0))
	_mat.set_shader_parameter(&"pull", _jerk * _jerk)
	if up or _fingers.is_empty():
		_fingers.clear()
		for i in 5:
			_fingers.append(_finger(h, i) if h else global_position + forward * 0.5)
	# the cross over its head: it sways after the body
	var top := puppet.global_position + Vector3(0, 3.15 + 0.10 * _jerk, 0)
	_swing = _swing.lerp(Vector3(sin(_t * 1.9) * 0.10, 0, cos(_t * 1.4) * 0.08) - puppet.velocity * 0.05, clampf(delta * 5.0, 0.0, 1.0)) if "velocity" in puppet else Vector3.ZERO
	top += _swing
	var x := puppet.global_basis.x.normalized().rotated(Vector3.UP, sin(_t * 1.3) * 0.12)
	x.y += sin(_t * 2.7) * 0.10
	var z := puppet.global_basis.z.normalized()
	var ends := [top + x * 0.34, top + x * 0.15 - z * 0.05, top - z * 0.24, top - x * 0.15 - z * 0.05, top - x * 0.34]
	var k := smoothstep(0.0, 1.0, _held)
	var all := clampf(_t * 8.0, 0.0, 1.0) * clampf((PUPPET_TIME * potency() - _t) / 0.4, 0.0, 1.0)
	_lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var a : Vector3 = (ends[i] as Vector3).lerp(_fingers[i], k)
		var b := _joint(i)
		var sag := 0.014 * (1.0 - _jerk) * a.distance_to(b) * k
		var was := a
		var whole := a.distance_to(b)
		for s in range(1, 13):
			var u := s / 12.0
			var p := a.lerp(b, u) + Vector3(sin(_t * 31.0 + i * 2.0 + u * 9.0) * 0.012 * (0.3 + _jerk), -sin(PI * u) * sag, 0)
			_thread(cam, was, p, (s - 1) / 12.0 * whole / 4.0, u * whole / 4.0, all * (0.55 + 0.45 * _jerk + 0.25 * k))
			was = p
	var cross := all * (1.0 - k)
	if cross > 0.01:
		_thread(cam, top - x * 0.36, top + x * 0.36, 0.0, 0.1, cross * 1.2, 2.2)
		_thread(cam, top - z * 0.27, top + z * 0.20, 0.0, 0.1, cross * 1.2, 2.2)
	_lines.surface_end()


func _thread(cam: Camera3D, a: Vector3, b: Vector3, ua: float, ub: float, much: float, wide := 1.0) -> void:
	var side := (b - a).cross(a - cam.global_position)
	if side.length() < 1e-6:
		return
	side = side.normalized() * wide
	var wa := side * (0.0018 + 0.0025 * a.distance_to(cam.global_position))
	var wb := side * (0.0018 + 0.0025 * b.distance_to(cam.global_position))
	for v in [[a - wa, ua, 0.0], [a + wa, ua, 1.0], [b + wb, ub, 1.0], [a - wa, ua, 0.0], [b + wb, ub, 1.0], [b - wb, ub, 0.0]]:
		_lines.surface_set_color(Color(1, 1, 1, much))
		_lines.surface_set_uv(Vector2(v[1], v[2]))
		_lines.surface_add_vertex(v[0])


## The nearest infected in front, within RANGE and the cone, with a clear line.
func _pick() -> Infected:
	var origin := global_position
	var best : Infected = null
	var best_d := INF
	for inf in infected_in(origin, RANGE):
		var to := inf.global_position - origin
		to.y = 0.0
		if to.length() > 0.3 and forward.angle_to(to.normalized()) > deg_to_rad(CONE * 0.5):
			continue
		if !clear_to(inf, origin + Vector3(0, 0.6, 0)):
			continue
		if to.length() < best_d:
			best_d = to.length()
			best = inf
	return best


func _refund() -> void:
	refunded = true
	var pc := caster.get_node_or_null(^"PowerCaster") if caster else null
	if pc and definition:
		if !GameMode.is_free_roam() and pc.serum():
			pc.serum().add(pc.cost_of(definition.id))
		pc.cooldowns.erase(definition.id)
	var pic = caster.get("player_interaction_component") if caster else null
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, "Nothing there to take hold of.")


func _physics_process(delta: float) -> void:
	if puppet == null or _released:
		return
	_t += delta
	if !is_instance_valid(puppet) or puppet.is_dead or _t >= PUPPET_TIME * potency():
		_release()
		end()
		return
	if _t >= _next:
		_next += TICK
		_tick()


## Points the puppet at its prey, and the others near it at the puppet.
func _tick() -> void:
	var prey : Infected = null
	var best := INF
	for inf in infected_in(puppet.global_position, HUNT_RADIUS):
		if inf == puppet:
			continue
		var d := inf.global_position.distance_to(puppet.global_position)
		if d < best:
			best = d
			prey = inf
		var cats : Array = inf.perception.target_categories
		if !cats.has(CATEGORY):
			cats.append(CATEGORY)
			if !turned.has(inf):
				turned.append(inf)
	var per := puppet.perception
	if prey:
		per.target = prey
		per.can_see_target = true
		per.last_known_position = prey.global_position
		var st := puppet.current_state()
		if st != &"Chase" and st != &"Attack" and st != &"Stunned":
			puppet._go(&"Chase")
	elif puppet.current_state() == &"Chase":
		puppet._go(&"Idle")


func _on_struck(body: Node3D, _info) -> void:
	_jerk = 1.0
	if body is Infected and !struck.has(body):
		struck.append(body as Infected)
		(body as Infected).perception.notice_hit(puppet.global_position)


func _release() -> void:
	if _released:
		return
	_released = true
	if _lines and is_instance_valid(puppet) and is_inside_tree():      # they snap
		for i in 5:
			var at := _joint(i)
			for j in 4:
				particles().glow(PowerParticles.Glow.STREAK, at + Vector3(0, 0.35 * j, 0), PowerParticles._any() * 0.8 + Vector3(0, 1.6, 0), Vector2(0.03, 0.01), randf_range(0.4, 0.9), Color(0.72, 0.50, 1.0, 1.0), 4.0, 0.6, 0.06)
	for inf in turned:
		if is_instance_valid(inf):
			inf.perception.target_categories.erase(CATEGORY)
	if !is_instance_valid(puppet):
		return
	EntityRegistry.unregister_from(puppet, CATEGORY)
	if puppet.attack_landed.is_connected(_on_struck):
		puppet.attack_landed.disconnect(_on_struck)
	puppet.remove_meta(&"puppet")
	for m in _before:
		if is_instance_valid(m):
			(m as GeometryInstance3D).material_overlay = _before[m]
	_before.clear()
	puppet.perception.reset()
	puppet.perception.set_active(true)
	if !puppet.is_dead:
		puppet.stun(RELEASE_DAZE, puppet.global_position)


func _exit_tree() -> void:
	_release()
