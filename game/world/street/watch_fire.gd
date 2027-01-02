class_name WatchFire
extends Node3D
## WP-253 (D-320): a fire somebody keeps burning, in an oil drum or on the ground: seen from far at night, and it hurts nobody. Its flames are FireArea's
## (flame.gdshader), its light wavers slowly and is weak by day.

const SEEN := 260.0
const LIT := 150.0

## In a drum with holes in it, or a heap of wood on the ground.
var in_drum := true
## How large: 1 a drum's.
var big := 1.0
var _light : OmniLight3D
var _t := 0.0
var _full := 1.0


static func place(parent: Node3D, at: Vector3, drum := true, how_big := 1.0) -> WatchFire:
	var f := WatchFire.new()
	f.in_drum = drum
	f.big = how_big
	f.position = at
	parent.add_child(f, true)
	return f


func _ready() -> void:
	name = "WatchFire"
	add_to_group(&"watch_fire")
	_t = fposmod(position.x * 0.37 + position.z * 0.61, 6.0)
	var foot := 0.86 if in_drum else 0.12
	if in_drum:
		add_child(StreetKit.single("drum", Color(0.17, 0.10, 0.07), 0.9))
	else:
		for k in 7:      # the wood: what was at hand, laid together
			var log_ := MeshInstance3D.new()
			var b := BoxMesh.new()
			b.size = Vector3(0.11, 0.09, 1.25 + 0.3 * sin(k * 2.0)) * big
			b.material = StreetKit.plain("charred", Color(0.035, 0.028, 0.024), 0.95)
			log_.mesh = b
			log_.transform = Transform3D(Basis(Vector3.UP, k * 0.9) * Basis(Vector3.RIGHT, 0.24), Vector3(0, 0.13 * big, 0))
			log_.visibility_range_end = 60.0
			add_child(log_)
	var m := FireArea.materials()[0] as ShaderMaterial
	m.set_shader_parameter("strength", 1.0)
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.center_offset = Vector3(0, 0.5, 0)
	q.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = 4 if in_drum else 9
	for k in mm.instance_count:
		var out := sqrt((k + 0.5) / mm.instance_count) * (0.20 if in_drum else 0.62 * big)
		var h := (0.95 + 0.25 * sin(k * 3.7)) * big * (0.85 if in_drum else 1.25)
		mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3(h * (0.72 if in_drum else 1.1), h, 1.0)), Vector3(cos(k * 2.4) * out, foot - 0.12 * h, sin(k * 2.4) * out)))
		mm.set_instance_custom_data(k, Color(fposmod(_t * 0.17 + k * 0.381, 1.0), 0, 0))
	var flames := MultiMeshInstance3D.new()
	flames.name = "Flames"
	flames.multimesh = mm
	flames.custom_aabb = AABB(Vector3(-1.2, 0.0, -1.2) * big, Vector3(2.4, 3.2, 2.4) * big)
	flames.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flames.visibility_range_end = SEEN
	add_child(flames)
	var sparks := CPUParticles3D.new()
	sparks.name = "Sparks"
	sparks.amount = 7 if in_drum else 14
	sparks.lifetime = 1.5
	sparks.preprocess = 1.5
	sparks.position.y = foot + 0.3
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = 0.22 * big
	sparks.direction = Vector3.UP
	sparks.spread = 16.0
	sparks.gravity = Vector3(0.25, 0.7, 0.12)
	sparks.initial_velocity_min = 0.7
	sparks.initial_velocity_max = 1.5
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sparks.visibility_range_end = 45.0
	var hot := Gradient.new()
	hot.colors = PackedColorArray([Color(3.0, 1.7, 0.6, 1.0), Color(2.2, 0.5, 0.08, 0.0)])
	sparks.color_ramp = hot
	var dot := QuadMesh.new()
	dot.size = Vector2.ONE * 0.022
	dot.material = FireArea.puff_material()
	sparks.mesh = dot
	add_child(sparks)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.56, 0.22)
	_light.omni_range = 15.0 * sqrt(big)
	_light.omni_attenuation = 1.2
	_light.position.y = foot + 0.9 * big
	_light.shadow_enabled = false
	_light.distance_fade_enabled = true
	_light.distance_fade_begin = LIT
	_light.distance_fade_length = 30.0
	add_child(_light)
	_follow.call_deferred()


func _follow() -> void:
	var l := get_tree().get_first_node_in_group(&"t101_lighting") if is_inside_tree() else null
	if l and !l.night_factor_changed.is_connected(_on_night):
		l.night_factor_changed.connect(_on_night)
	_on_night(0.0)


func _on_night(_night: float) -> void:
	var l := get_tree().get_first_node_in_group(&"t101_lighting") if is_inside_tree() else null
	_full = lerpf(0.25, 1.0, float(l.get("lamps"))) if l else 1.0


func _process(delta: float) -> void:
	_t += delta
	_light.light_energy = 2.6 * sqrt(big) * _full * (0.88 + 0.07 * sin(_t * 5.1) + 0.05 * sin(_t * 8.7 + 1.3))
