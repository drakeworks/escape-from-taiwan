class_name SafehouseLock
extends StaticBody3D
## Bolt on the inside of the safehouse door (WP-035): locks and unlocks the closed door from inside.
## A bolted door cannot be opened from either side until the bolt is drawn back.

signal object_state_updated(interaction_text: String)

const LOCKED_HINT := "Bolted from the inside."

var door : Node3D
var interaction_text := ""
var interaction_nodes : Array[Node] = []


func _ready() -> void:
	add_to_group("interactable")
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	if door and !door.object_state_updated.is_connected(_on_door_state):
		door.object_state_updated.connect(_on_door_state)
	_update()


func interact(player_interaction_component) -> void:
	if door.is_open:
		if player_interaction_component:
			player_interaction_component.send_hint(null, "Close the door first.")
		return
	door.is_locked = !door.is_locked
	door.set_state()
	if door.audio_stream_player_3d and door.unlock_sound:
		door.audio_stream_player_3d.stream = door.unlock_sound
		door.audio_stream_player_3d.play()
	if player_interaction_component:
		player_interaction_component.send_hint(null, "Door bolted." if door.is_locked else "Bolt drawn back.")
	_update()


func _on_door_state(_text) -> void:
	_update()


func _update() -> void:
	interaction_text = "Unbolt door" if door and door.is_locked else "Bolt door"
	object_state_updated.emit(interaction_text)
