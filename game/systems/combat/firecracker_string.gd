class_name FirecrackerString
extends Node3D
## A string of firecrackers popping where it landed (WP-111): an ALARM noise every 0.15-0.4 s for
## [member seconds], each with a small flash. Infected hear it and come to investigate: a lure.

var seconds := 5.0
var noise_radius := 22.0
var source : Node
var pops := 0
var _t := 0.0
var _light : OmniLight3D
var _string : MeshInstance3D
var _whole := 5.0
var _spark := 0.0


func _ready() -> void:
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.85, 0.5)
	_light.omni_range = 4.0
	_light.light_energy = 0.0
	_light.position.y = 0.3
	add_child(_light)
	_string = MeshInstance3D.new()      # WP-240: before, one heard it and saw nothing
	_string.mesh = ItemModels.mesh(&"firecracker_string")
	_string.position.y = 0.02
	add_child(_string)
	_whole = maxf(seconds, 0.1)


func _physics_process(delta: float) -> void:
	seconds -= delta
	_light.light_energy = maxf(0.0, _light.light_energy - delta * 20.0)
	if seconds <= 0.0:
		queue_free()
		return
	_spark -= delta
	if _spark <= 0.0:
		_spark = randf_range(0.09, 0.16)
		ImpactFx.burst(get_tree(), global_position + Vector3(randf_range(-0.22, 0.22), randf_range(0.04, 0.22), randf_range(-0.22, 0.22)), Vector3.UP, &"crackle")
		_string.scale = Vector3.ONE * clampf(seconds / _whole + 0.25, 0.25, 1.0)      # it eats itself up
	_t -= delta
	if _t > 0.0:
		return
	_t = randf_range(0.15, 0.4)
	pops += 1
	_light.light_energy = 3.0
	NoiseSystem.emit_noise(global_position, noise_radius, 0.9, NoiseEvent.Type.ALARM, source)
