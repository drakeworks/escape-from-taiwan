class_name NoiseEvent
extends RefCounted
## One noise (WP-017, D-040), as delivered to a [NoiseListener].

## SCREAM (WP-027): an infected alerting others; only infected react to it. VEHICLE (WP-057): a running
## engine. Appended last so saved indices of the older types stay valid.
enum Type { FOOTSTEP, LANDING, JUMP, GUNSHOT, IMPACT, DOOR, SEARCH, INTERACTION, ALARM, VOICE, OTHER, SCREAM, VEHICLE }

var position : Vector3
## Distance (m) at which a listener with hearing 1.0 hears it in the open.
var radius : float
## 0..1, how loud it is at the source (AI uses it to rank noises, WP-022).
var loudness : float
var type : Type
var source : Node
## Filled per listener on delivery.
var distance := 0.0
var occluded := false
## The radius after occlusion for this listener.
var effective_radius := 0.0


func _init(p_position := Vector3.ZERO, p_radius := 0.0, p_loudness := 0.5, p_type := Type.OTHER, p_source : Node = null) -> void:
	position = p_position
	radius = p_radius
	loudness = clampf(p_loudness, 0.0, 1.0)
	type = p_type
	source = p_source


## A copy for one listener (each listener gets its own distance/occlusion).
func for_listener(dist: float, is_occluded: bool, eff_radius: float) -> NoiseEvent:
	var e := NoiseEvent.new(position, radius, loudness, type, source)
	e.distance = dist
	e.occluded = is_occluded
	e.effective_radius = eff_radius
	return e


static func type_name(t: Type) -> String:
	return String(Type.keys()[t]).to_lower()
