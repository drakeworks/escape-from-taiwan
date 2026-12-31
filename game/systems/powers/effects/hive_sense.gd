extends PowerEffect
## HIVE SENSE (蜂巢感, WP-108 power 2, D-202): for a few seconds Zhen feels the hive around him: every living
## infected within RADIUS glows red through walls, floors and doors, so he can count them and read where they
## stand before he opens a door or turns a corner.
## - At once and every REFRESH s for SENSE_TIME s: infected within RADIUS of Zhen (where he is now) glow; ones
##   that leave the radius or die stop glowing.
## - The glow is an overlay drawn without the depth test (seen through everything), red, fading in and out: a body of dark glass, its outline alight, a heart
##   beating in it (WP-223, fx/hive.gdshader).
## - A wave runs out from Zhen at the start over the street and the walls (WAVE s to the edge of what he feels) and lights each of them as it gets there; the
##   edges of his own sight close in red and beat with it (PowerFx.veil). Nothing is heard: the sense is silent.
## The infected are not alerted, hurt or slowed: it is information only.

const RADIUS := 30.0
const SENSE_TIME := 6.0
const REFRESH := 0.5
const FADE := 0.4
const GLOW := Color(1.0, 0.12, 0.08)
const WAVE := 1.1

## Infected glowing now, and every one that glowed at some point.
var sensed : Array[Infected] = []
var ever : Array[Infected] = []
var _t := 0.0
var _next := 0.0
var _mat : ShaderMaterial
var _veil : ShaderMaterial
var _eye := Vector3.ZERO
## Mesh -> its overlay before the sense (restored after).
var _before := {}


func begin() -> void:
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://game/systems/powers/fx/hive.gdshader")
	_mat.set_shader_parameter(&"tint", GLOW)
	_mat.set_shader_parameter(&"shown", 0.0)
	_mat.render_priority = 10
	_veil = PowerFx.veil(self, Color(0.86, 0.07, 0.05)).material_override as ShaderMaterial
	_eye = global_position + Vector3(0, 0.6, 0)
	for m in [_mat, _veil]:
		m.set_shader_parameter(&"from", _eye)
	_veil.set_shader_parameter(&"reach", RADIUS * potency())
	if caster:
		sound(&"sense_open", caster.global_position + Vector3(0, 0.7, 0), -3.0, 1.0, 3.0)      # in his head only
	_refresh()
	_next = REFRESH


func _physics_process(delta: float) -> void:
	if caster:
		global_position = caster.global_position
	_t += delta
	if _t >= _next and _t < SENSE_TIME:
		_next += REFRESH
		_refresh()
	var a := clampf(_t / FADE, 0.0, 1.0) * clampf((SENSE_TIME - _t) / FADE, 0.0, 1.0)
	var beat := PowerFx.heart(get_tree(), _t)
	var front := RADIUS * potency() * pow(_t / WAVE, 1.35) + 0.5            # it gathers speed
	_mat.set_shader_parameter(&"shown", a)
	_veil.set_shader_parameter(&"edge", 0.55 * a if _own_eyes() else 0.0)
	for m in [_mat, _veil]:
		m.set_shader_parameter(&"beat", beat)
		m.set_shader_parameter(&"front", front)
	if _t >= SENSE_TIME:
		_clear_all()
		end()


func _refresh() -> void:
	var now := infected_in(global_position, RADIUS * potency())
	for inf in sensed.duplicate():
		if !is_instance_valid(inf) or inf.is_dead or !now.has(inf):
			_unmark(inf)
	for inf in now:
		if !sensed.has(inf):
			_mark(inf)


func _meshes(inf: Infected) -> Array[GeometryInstance3D]:
	var out : Array[GeometryInstance3D] = []
	var root : Node = inf.humanoid.visual if inf.humanoid and inf.humanoid.visual else inf
	for n in root.find_children("*", "MeshInstance3D", true, false):
		out.append(n as GeometryInstance3D)
	return out


func _mark(inf: Infected) -> void:
	sensed.append(inf)
	if !ever.has(inf):
		ever.append(inf)
	for m in _meshes(inf):
		if !_before.has(m):
			_before[m] = m.material_overlay
		m.material_overlay = _mat


func _unmark(inf: Infected) -> void:
	sensed.erase(inf)
	if !is_instance_valid(inf):
		return
	for m in _meshes(inf):
		if _before.has(m):
			m.material_overlay = _before[m]
			_before.erase(m)


func _clear_all() -> void:
	for inf in sensed.duplicate():
		_unmark(inf)
	for m in _before:   # bodies freed or pooled meanwhile
		if is_instance_valid(m) and m.material_overlay == _mat:
			m.material_overlay = _before[m]
	_before.clear()


func _exit_tree() -> void:
	_clear_all()


## Whether [param inf] glows now (for the tests).
func glowing(inf: Infected) -> bool:
	if !sensed.has(inf):
		return false
	var ms := _meshes(inf)
	return ms.size() > 0 and ms.all(func(m): return m.material_overlay == _mat)

