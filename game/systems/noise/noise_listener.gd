class_name NoiseListener
extends Node3D
## Hears noises from the NoiseSystem (WP-017). Put it at the ears of an AI (infected WP-021/022, survivors).
## Registered in EntityRegistry under &"noise_listener" while in the tree.

signal heard(event: NoiseEvent)

const CATEGORY := &"noise_listener"

## Multiplies every noise radius for this listener (1 = normal; blind infected hear more, WP-024).
@export var hearing := 1.0
@export var enabled := true

var last_event : NoiseEvent
var heard_count := 0


func _enter_tree() -> void:
	EntityRegistry.register(self, [CATEGORY])


func _exit_tree() -> void:
	EntityRegistry.unregister(self)


## Called by the NoiseSystem.
func receive(event: NoiseEvent) -> void:
	last_event = event
	heard_count += 1
	heard.emit(event)


## Physics bodies the occlusion ray ignores (this listener's own body).
func occlusion_exclude() -> Array[RID]:
	var out : Array[RID] = []
	var p := get_parent()
	if p is CollisionObject3D:
		out.append((p as CollisionObject3D).get_rid())
	return out
