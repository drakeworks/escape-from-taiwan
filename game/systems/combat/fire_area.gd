class_name FireArea
extends Node3D
## A burning patch (WP-111): ENVIRONMENTAL damage to everything with a Damageable inside [member radius]
## every TICK seconds, light and flames, a crackle infected can hear; sets off butane canisters in it;
## burns out after [member seconds]. Fire does not spread (WP-111 excluded).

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
var _flames : MeshInstance3D


func _ready() -> void:
	add_to_group(&"fire_area")
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.55, 0.2)
	_light.light_energy = 3.0
	_light.omni_range = radius * 3.0
	_light.position.y = 0.6
	add_child(_light)
	_flames = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius * 0.2
	cm.bottom_radius = radius
	cm.height = 0.8
	cm.radial_segments = 12
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.45, 0.1, 0.55)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.emission_enabled = true
	m.emission = Color(1.0, 0.4, 0.05)
	m.emission_energy_multiplier = 2.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cm.material = m
	_flames.mesh = cm
	_flames.position.y = 0.4
	_flames.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_flames)
	NoiseSystem.emit_noise(global_position, 10.0, 0.5, NoiseEvent.Type.OTHER, source)


## Turns this fire into a road flare: bright red light, small flame, and a lure.
func make_flare() -> void:
	flare = true
	_light.light_color = Color(1.0, 0.15, 0.1)
	_light.omni_range = 14.0
	_flames.scale = Vector3(0.3, 0.6, 0.3)
	var m := _flames.mesh.material as StandardMaterial3D
	if m:
		m = m.duplicate()
		m.albedo_color = Color(1.0, 0.2, 0.15, m.albedo_color.a)
		if m.emission_enabled:
			m.emission = Color(1.0, 0.15, 0.1)
		_flames.mesh = _flames.mesh.duplicate()
		_flames.mesh.material = m
	_lure_t = 0.0


func _physics_process(delta: float) -> void:
	seconds -= delta
	_light.light_energy = randf_range(4.5, 6.0) if flare else randf_range(2.2, 3.6)
	if flare:
		_lure_t -= delta
		if _lure_t <= 0.0:
			_lure_t = LURE_EVERY
			lures += 1
			NoiseSystem.emit_noise(global_position, LURE_NIGHT if GameTime.is_night(get_tree()) else LURE_DAY, 0.6, NoiseEvent.Type.ALARM, source)
	_flames.scale.y = randf_range(0.8, 1.2)
	if seconds <= 0.0:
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
