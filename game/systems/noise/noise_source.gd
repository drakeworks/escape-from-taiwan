class_name NoiseSource
extends Node
## Makes its parent noisy (WP-017): when the parent emits [member trigger_signal], a noise is emitted at
## the parent's position. Used for doors (InteriorKit.door: "door_state_changed").

@export var trigger_signal : StringName = &"door_state_changed"
@export var radius := 8.0
@export_range(0.0, 1.0) var loudness := 0.4
@export var type : NoiseEvent.Type = NoiseEvent.Type.DOOR


static func attach(parent: Node, p_signal: StringName, p_radius: float, p_loudness: float, p_type: NoiseEvent.Type) -> NoiseSource:
	var n := NoiseSource.new()
	n.name = "NoiseSource"
	n.trigger_signal = p_signal
	n.radius = p_radius
	n.loudness = p_loudness
	n.type = p_type
	parent.add_child(n)
	return n


func _ready() -> void:
	var p := get_parent()
	if p.has_signal(trigger_signal):
		p.connect(trigger_signal, _on_trigger)
	else:
		push_warning("NoiseSource: %s has no signal %s" % [p.name, trigger_signal])


func _on_trigger(_a = null, _b = null, _c = null) -> void:
	var p := get_parent() as Node3D
	if p:
		NoiseSystem.emit_noise(p.global_position, radius, loudness, type, p)
