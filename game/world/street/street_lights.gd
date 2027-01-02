class_name StreetLights
extends Node3D
## The lights of a street built by StreetKit (WP-208): light boxes and the odd fluorescent tube still burning. They come on with the city's lamps
## at dusk; one tube flickers.

var signs : Array[ShaderMaterial] = []
var lamps : Array[OmniLight3D] = []
var _energy : Array[float] = []
var _tube := StandardMaterial3D.new()
var _factor := -1.0
var _t := 0.0


## A lamp or floodlight of the region's own that is to burn from dusk to dawn only, with these (WP-238: a mast's light lay white on the wet quay at noon).
static func at_dusk(l: Light3D) -> void:
	l.set_meta(&"dusk_energy", l.light_energy)
	l.add_to_group(&"dusk_light")
	l.light_energy = 0.0
	l.visible = false


## The same for something that only glows: [param m] shines with [param energy] from dusk to dawn (the faces of a lamp on a pole, the ring of light round it; WP-253).
static func glow_at_dusk(n: Node, m: Material, energy: float) -> void:
	_glow(m, 0.0)
	n.set_meta(&"glows", [m, energy])
	n.add_to_group(&"dusk_glow")


static func _glow(m: Material, energy: float) -> void:
	if m is StandardMaterial3D:
		m.emission_energy_multiplier = energy
	else:
		(m as ShaderMaterial).set_shader_parameter("power", energy)


func build(lights: Array, tubes: Array) -> void:
	for l : Array in lights:
		var o := OmniLight3D.new()
		o.light_color = (l[1] as Color).lerp(Color.WHITE, 0.25)
		o.omni_range = l[2]
		o.omni_attenuation = 1.3
		o.light_energy = 0.0
		o.visible = false
		o.shadow_enabled = false
		o.distance_fade_enabled = true
		o.distance_fade_begin = 45.0
		o.distance_fade_length = 15.0
		o.position = l[0]
		add_child(o)
		lamps.append(o)
		_energy.append(l[3])
	_tube.albedo_color = Color(0.85, 0.88, 0.88)
	_tube.emission_enabled = true
	_tube.emission = Color(0.82, 0.94, 1.0)
	_tube.emission_energy_multiplier = 0.0
	if !tubes.is_empty():
		var box := BoxMesh.new()
		box.size = Vector3(1.2, 0.05, 0.05)
		box.material = _tube
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = box
		mm.instance_count = tubes.size()
		for i in tubes.size():
			mm.set_instance_transform(i, tubes[i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.visibility_range_end = 120.0
		add_child(mi)
	_follow.call_deferred()


func _follow() -> void:
	var l := get_tree().get_first_node_in_group(&"t101_lighting") if is_inside_tree() else null
	if l == null:
		return
	if !l.night_factor_changed.is_connected(_on_night):
		l.night_factor_changed.connect(_on_night)
	_on_night(0.0)


func _on_night(_night: float) -> void:
	var l := get_tree().get_first_node_in_group(&"t101_lighting") if is_inside_tree() else null
	if l:
		set_factor(float(l.get("lamps")))


## 0 by day, 1 at night.
func set_factor(f: float) -> void:
	if is_equal_approx(f, _factor):
		return
	_factor = f
	for i in lamps.size():
		lamps[i].light_energy = _energy[i] * f
		lamps[i].visible = f > 0.01
	for l : Light3D in get_tree().get_nodes_in_group(&"dusk_light"):
		l.light_energy = float(l.get_meta(&"dusk_energy")) * f
		l.visible = f > 0.01
	for n in get_tree().get_nodes_in_group(&"dusk_glow"):
		var g : Array = n.get_meta(&"glows")
		_glow(g[0], float(g[1]) * f)
	_tube.emission_energy_multiplier = 2.6 * f
	for m in signs:
		m.set_shader_parameter("power", lerpf(1.0, 2.4, f))
	StreetKit.set_lit(f)
	set_process(f > 0.01 and lamps.size() > 2)


func _process(delta: float) -> void:
	_t += delta
	var k := fmod(_t, 5.3)   # one that is about to go
	lamps[2].light_energy = _energy[2] * _factor * (0.25 if (k < 0.08 or (k > 0.21 and k < 0.27) or (k > 1.9 and k < 1.95)) else 1.0)
