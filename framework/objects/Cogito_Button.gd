@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
extends Node3D
signal object_state_updated(interaction_text: String) #used to display correct interaction prompts
signal pressed()

@export_group("Cogito Button Settings")
## Sound that plays when pressed.
@export var press_sound : AudioStream
## Default prompt text when button can be pressed
@export var usable_interaction_text : String = "Press"
## Toggle if button can be interacted with repeatedly or not.
@export var allows_repeated_interaction : bool = true
## Forced time until button can be pressed again 
@export var press_cooldown_time : float
## Hint that displays after this has been used.
@export var has_been_used_hint : String
## Prompt text when button has been pressed and can't be used repeatedly.
@export var unusable_interaction_text : String = "Unavailable"
## Check this if player needs to have an item in the inventory to switch.
@export var needs_item_to_operate : bool
## The item (any Resource, e.g. an InventoryItemPD) the player must provide. Checked through
## PlayerInteractionComponent.try_use_required_item(), so it only works with an item module installed.
@export var required_item : Resource
## Hint that gets displayed if the switch requires an item that the player currently doesn't have.
@export var item_hint : String

## Nodes that will have their interact function called when this switch is used.
@export var objects_call_interact : Array[NodePath]
@export var objects_call_delay : float = 0

var has_been_used : bool = false
var interaction_text : String 
var player_interaction_component : PlayerInteractionComponent
var interaction_nodes : Array[Node]
var cooldown : float

func _ready() -> void:
	self.add_to_group("interactable")
	add_to_group("save_object_state")
	interaction_nodes = find_children("", "InteractionComponent", true, false) # every attached interaction component, also those added at run time (owned=false: a store's shelves had none; WP-195)
	cooldown = 0 #Enabling button to be pressed right away.
	interaction_text = usable_interaction_text
	object_state_updated.emit(interaction_text)

func _physics_process(delta: float) -> void:
	if cooldown > 0:
		cooldown -= delta


func interact(_player_interaction_component:PlayerInteractionComponent):
	if cooldown > 0:
		return
		
	player_interaction_component = _player_interaction_component
	if !allows_repeated_interaction and has_been_used:
		player_interaction_component.send_hint(null, has_been_used_hint)
		return
	if needs_item_to_operate:
		if check_for_item() == true:
			press()
	else:
		press()


func press():
	pressed.emit()
	Audio.play_sound_3d(press_sound).global_position = global_position
	
	if !allows_repeated_interaction:
		has_been_used = true
		interaction_text = unusable_interaction_text
		object_state_updated.emit(interaction_text)
	else:
		cooldown = press_cooldown_time
	
	if !objects_call_interact:
		return
	for nodepath in objects_call_interact:
		await get_tree().create_timer(objects_call_delay).timeout
		if nodepath != null:
			var object = get_node(nodepath)
			object.interact(player_interaction_component)
	



## Asks the interactor for the required item. Without an item module installed this always fails.
func check_for_item() -> bool:
	if player_interaction_component.try_use_required_item(required_item):
		return true

	if item_hint != "":
		player_interaction_component.send_hint(null,item_hint) # Sends the key hint with the default hint icon.
	return false
	

func set_state():
	if has_been_used:
		interaction_text = unusable_interaction_text
	else:
		interaction_text = usable_interaction_text

	object_state_updated.emit(interaction_text)
	

func save():
	var state_dict = {
		"node_path" : self.get_path(),
		"has_been_used" : has_been_used,
		"pos_x" : position.x,
		"pos_y" : position.y,
		"pos_z" : position.z,
		"rot_x" : rotation.x,
		"rot_y" : rotation.y,
		"rot_z" : rotation.z,
		
	}
	return state_dict
