extends InteractionComponent
class_name DoorActionInteraction
## The survival door's second interaction (WP-010) on `interact2` (E): "Barricade" or "Force open";
## disabled when the door offers neither. Calls the door's interact_alt().

@onready var door = get_parent()


func _ready() -> void:
	input_map_action = "interact2"
	door.object_state_updated.connect(func(_t): _sync())
	_sync.call_deferred()


func interact(player_interaction_component) -> void:
	door.interact_alt(player_interaction_component)


func _sync() -> void:
	interaction_text = door.alt_text
	is_disabled = door.alt_text == "" or door.is_broken
