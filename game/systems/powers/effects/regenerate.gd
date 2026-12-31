extends PowerEffect
## REGENERATE (再生, WP-108 power 4, D-204): Zhen lets the virus mend him, at a price. Over HEAL_TIME s his
## wounds close (HEAL health in all, in even steps) and any bleeding stops; the infection in him takes its fee at
## once (EXPOSURE added to his exposure, D-033: it can push him to the next stage). A dull green glow pulses
## under his skin while it works: it runs along his veins with his heart, the cut across the back of his hand draws together (WP-223), and the edges of
## his sight beat green with it. It does not stop him moving or fighting; taking damage does not interrupt it.
## Nothing is heard.

const HEAL := 50.0
const HEAL_TIME := 5.0
const EXPOSURE := 12.0
const BLEEDING := &"bleeding"

## What it healed and what it cost (for the tests).
var healed := 0.0
var exposure_added := 0.0
var stopped_bleeding := false
var _t := 0.0
var _light : OmniLight3D
var _veil : ShaderMaterial
var _motes := 0.0


func begin() -> void:
	var inf := caster.get_node_or_null(^"Infection") if caster else null
	if inf and inf.has_method("add_exposure"):
		exposure_added = float(inf.add_exposure(EXPOSURE))
	var se := caster.get_node_or_null(^"StatusEffects") if caster else null
	if se and se.has_method("remove") and se.has(BLEEDING):
		stopped_bleeding = bool(se.remove(BLEEDING, true))
	_light = OmniLight3D.new()
	_light.light_color = Color(0.45, 0.9, 0.4)
	_light.omni_range = 2.5
	_light.light_energy = 0.0
	_light.position = Vector3(0, 0.4, 0)
	add_child(_light)
	var h := hands()
	if h and h.is_up():
		h.glow(Color(0.30, 1.0, 0.26), 2.1)
	_veil = PowerFx.veil(self, Color(0.20, 0.72, 0.18)).material_override as ShaderMaterial
	if caster:
		sound(&"regen_beat", caster.global_position + Vector3(0, 0.4, 0), -4.0, 1.0, 3.0)      # his own blood: nobody else hears it


func _physics_process(delta: float) -> void:
	if caster:
		global_position = caster.global_position
	var step := minf(delta, HEAL_TIME - _t)
	_t += delta
	if step > 0.0:
		var h : CogitoAttribute = caster.get_attribute("health") if caster and caster.has_method("get_attribute") else null
		if h:
			var before : float = h.value_current
			h.add(HEAL * potency() * step / HEAL_TIME)
			healed += h.value_current - before
	if _light:
		var on := clampf(_t / 0.4, 0.0, 1.0) * clampf((HEAL_TIME - _t) / 0.8, 0.0, 1.0)
		var beat := PowerFx.heart(get_tree(), _t)
		_light.light_energy = (0.06 + 0.30 * beat) * on
		_veil.set_shader_parameter(&"edge", 0.38 * on if _own_eyes() else 0.0)
		_veil.set_shader_parameter(&"beat", beat)
		_motes += delta * 9.0 * on
		while _motes >= 1.0:              # what it burns up of itself goes off him in motes
			_motes -= 1.0
			var a := randf() * TAU
			particles().glow(PowerParticles.Glow.EMBER, global_position + Vector3(cos(a) * 0.32, randf_range(-0.6, 0.45), sin(a) * 0.32), Vector3(0, randf_range(0.25, 0.7), 0), Vector2(0.014, 0.004), randf_range(0.7, 1.3), Color(0.45, 1.0, 0.35, 0.8), 0.0, 0.4)
	if _t >= HEAL_TIME:
		end()
