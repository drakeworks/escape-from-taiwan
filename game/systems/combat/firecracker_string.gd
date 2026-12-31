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


func _ready() -> void:
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.85, 0.5)
	_light.omni_range = 4.0
	_light.light_energy = 0.0
	_light.position.y = 0.3
	add_child(_light)


func _physics_process(delta: float) -> void:
	seconds -= delta
	_light.light_energy = maxf(0.0, _light.light_energy - delta * 20.0)
	if seconds <= 0.0:
		queue_free()
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = randf_range(0.15, 0.4)
	pops += 1
	_light.light_energy = 3.0
	NoiseSystem.emit_noise(global_position, noise_radius, 0.9, NoiseEvent.Type.ALARM, source)
