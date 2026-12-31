extends InteractionComponent
class_name PickupComponent

@export var slot_data : InventorySlotPD

var player_interaction_component


func _ready() -> void:
	# Small loose items (keys, cards, pages) are often thinner than the distance they fall in one physics
	# tick, so they tunnel through zero-thickness (trimesh) floors. Continuous collision detection on the
	# pickup's physics body prevents it.
	var body := get_parent() as RigidBody3D
	if body:
		body.continuous_cd = true

func interact(_player_interaction_component: PlayerInteractionComponent):
	if !is_disabled:
		pick_up(_player_interaction_component)


func pick_up(_player_interaction_component: PlayerInteractionComponent):
	if _player_interaction_component.get_parent().inventory_data.pick_up_slot_data(slot_data):
		_player_interaction_component.send_hint(slot_data.inventory_item.icon, slot_data.inventory_item.name + " added to inventory.")
		was_interacted_with.emit(interaction_text,input_map_action)
		Audio.play_sound(slot_data.inventory_item.sound_pickup)
		self.get_parent().queue_free()

func get_item_type() -> int:
	if slot_data and slot_data.inventory_item:
		return slot_data.inventory_item.item_type
	else:
		return -1
