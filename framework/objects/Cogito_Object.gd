@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
extends Node3D
class_name CogitoObject

signal damage_received(damage_value:float)

var interaction_nodes : Array[Node]
## What a pickup component below carries (its slot_data: item and quantity), saved with the object so a
## dropped item that the scene state re-creates is the item dropped, not its scene's default (WP-065, D-158).
var pickup_slot : Resource:
	get:
		var c := _pickup_component()
		return c.get("slot_data") if c else null
	set(v):
		var c := _pickup_component()
		if c and v:
			c.set("slot_data", v)

func _ready():
	self.add_to_group("interactable")
	self.add_to_group("Persist") #Adding object to group for persistence
	find_interaction_nodes()


# Future method to set object state when a scene state file is loaded.
func set_state():	
	#TODO: Find a way to possibly save health of health attribute.
	pass


func find_interaction_nodes():
	interaction_nodes = find_children("", "InteractionComponent", true, false) # every attached interaction component, also those added at run time (owned=false: a store's shelves had none; WP-195)


func _pickup_component() -> Node:
	for n in find_children("*", "InteractionComponent", true, false):
		if "slot_data" in n:
			return n
	return null


# Function to handle persistence and saving
func save():
	var node_data = {
		"filename" : get_scene_file_path(),
		"parent" : get_parent().get_path(),
		#"slot_data" : slot_data,
		#"item_charge" : slot_data.inventory_item.charge_current,
		"pos_x" : position.x,
		"pos_y" : position.y,
		"pos_z" : position.z,
		"rot_x" : rotation.x,
		"rot_y" : rotation.y,
		"rot_z" : rotation.z,
		
	}
	if pickup_slot:
		node_data["pickup_slot"] = pickup_slot
	return node_data
