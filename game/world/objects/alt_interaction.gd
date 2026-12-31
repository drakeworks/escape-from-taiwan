extends InteractionComponent
class_name AltInteraction
## A second interaction (E, `interact2`) on any object that has `alt_text` and `interact_alt(pic)`
## (WP-044: "Sleep" on the safehouse bed). Disabled while alt_text is empty. Doors use
## DoorActionInteraction (same idea, WP-010).

@onready var target = get_parent()


func _ready() -> void:
	input_map_action = "interact2"
	if target.has_signal(&"object_state_updated"):
		target.object_state_updated.connect(func(_t): _sync())
	_sync.call_deferred()


func interact(player_interaction_component) -> void:
	target.interact_alt(player_interaction_component)


func _sync() -> void:
	interaction_text = String(target.get("alt_text"))
	is_disabled = interaction_text == ""
