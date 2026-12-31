class_name CogitoSceneState
extends Resource
## Scene half of a save slot, one file per scene:
## [code]user://COGITO_scene_state_<slot>_<scene>.res[/code].
##
## [member saved_nodes]: nodes in the "Persist" group. They are deleted and re-instantiated from their
## scene file on load (objects that can be created/destroyed: pickups, dropped items, carried boxes).
## [member saved_states]: nodes in the "save_object_state" group. Their properties are applied in place,
## then [code]set_state()[/code] is called (objects that always exist: doors, switches).
## Both use the node's [code]save() -> Dictionary[/code] method.

const CURRENT_VERSION : int = 2

@export var version : int = 1
@export var saved_nodes : Array
@export var saved_states : Array

## Keys that are handled by the loader itself and never applied with set().
const RESERVED_KEYS := ["filename", "parent", "node_path", "pos_x", "pos_y", "pos_z", "rot_x", "rot_y", "rot_z",
	"item_charge", "interaction_nodes"]


static func get_file_path(state_slot: String, scene_name: String) -> String:
	return CogitoSceneManager.cogito_state_dir + CogitoSceneManager.cogito_scene_state_prefix + state_slot + "_" + scene_name + ".res"


func clear_saved_nodes():
	saved_nodes.clear()

func clear_saved_states():
	saved_states.clear()

func add_node_data_to_array(node_data):
	saved_nodes.append(node_data)

func add_state_data_to_array(state_data):
	saved_states.append(state_data)

func write_state(state_slot : String, scene_name : String) -> Error:
	version = CURRENT_VERSION
	var scene_state_file = get_file_path(state_slot, scene_name)
	var err := SaveFiles.write(self, scene_state_file)
	if err != OK:
		push_error("CogitoSceneState: could not write %s (%s)" % [scene_state_file, error_string(err)])
	else:
		print("Scene state saved as ", scene_state_file)
	return err


static func exists_for_slot(state_slot : String, scene_name : String) -> bool:
	return ResourceLoader.exists(get_file_path(state_slot, scene_name))


func state_exists(state_slot : String, scene_name : String) -> bool:
	return exists_for_slot(state_slot, scene_name)


static func load_from_slot(state_slot : String, scene_name : String) -> CogitoSceneState:
	var path := get_file_path(state_slot, scene_name)
	if !ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as CogitoSceneState


func load_state(state_slot : String, scene_name : String) -> Resource:
	return load_from_slot(state_slot, scene_name)


## Group given to the root of streamed world-section content. Nodes below it are saved by the
## WorldStreamer (per section), not by the scene-level state.
const SECTION_CONTENT_GROUP := &"world_section_content"


## Collects every persistent node of [param tree] into this state.
## With [param scope], only nodes inside that subtree are collected (used for world sections);
## without it, nodes inside streamed sections are skipped.
func capture(tree: SceneTree, scope: Node = null) -> void:
	clear_saved_nodes()
	for node in _nodes_in_scope(tree, "Persist", scope):
		if node.scene_file_path.is_empty(): # Check the node is an instanced scene so it can be instanced again during load.
			print("persistent node '%s' is not an instanced scene, skipped" % node.name)
			continue
		if !node.has_method("save"):
			print("persistent node '%s' is missing a save() function, skipped" % node.name)
			continue
		add_node_data_to_array(_sanitize(node.save()))

	clear_saved_states()
	for node in _nodes_in_scope(tree, "save_object_state", scope):
		if !node.has_method("save"):
			print("persistent node '%s' is missing a save() function, skipped" % node.name)
			continue
		add_state_data_to_array(_sanitize(node.save()))


static func _nodes_in_scope(tree: SceneTree, group: String, scope: Node) -> Array[Node]:
	var result : Array[Node] = []
	for node in tree.get_nodes_in_group(group):
		if scope != null:
			if scope == node or scope.is_ancestor_of(node):
				result.append(node)
		elif !is_section_owned(node):
			result.append(node)
	return result


## True if [param node] lives inside streamed world-section content.
static func is_section_owned(node: Node) -> bool:
	var n := node
	while n != null:
		if n.is_in_group(SECTION_CONTENT_GROUP):
			return true
		n = n.get_parent()
	return false


## Restores this state into [param tree] (or only into [param scope]). Persist nodes are replaced,
## stateful nodes updated in place.
func apply(tree: SceneTree, scope: Node = null) -> void:
	var root := tree.root
	# Deleting all current nodes that are in the Persist group as to not clone objects.
	for node in _nodes_in_scope(tree, "Persist", scope):
		node.remove_from_group("Persist")
		node.queue_free()

	for node_data in saved_nodes:
		if !ResourceLoader.exists(node_data["filename"]):
			push_warning("CogitoSceneState: scene %s no longer exists, skipped." % node_data["filename"])
			continue
		var new_object = load(node_data["filename"]).instantiate()
		var parent : Node = root.get_node_or_null(node_data["parent"])
		if parent == null:
			push_warning("CogitoSceneState: parent %s not found for %s." % [node_data["parent"], node_data["filename"]])
			new_object.free()
			continue
		parent.add_child(new_object)
		new_object.position = Vector3(node_data["pos_x"],node_data["pos_y"],node_data["pos_z"])
		new_object.rotation = Vector3(node_data["rot_x"],node_data["rot_y"],node_data["rot_z"])
		for key in node_data.keys():
			if key in RESERVED_KEYS:
				continue
			new_object.set(key, node_data[key])
		if new_object.has_method("update_wieldable_data") and node_data.has("item_charge"): #Check if item is wieldable
			new_object.slot_data.inventory_item.charge_current = node_data["item_charge"]

	for state_data in saved_states:
		var node_to_set : Node = root.get_node_or_null(state_data["node_path"])
		if node_to_set == null:
			push_warning("CogitoSceneState: node %s not found, skipped." % state_data["node_path"])
			continue
		node_to_set.position = Vector3(state_data["pos_x"],state_data["pos_y"],state_data["pos_z"])
		node_to_set.rotation = Vector3(state_data["rot_x"],state_data["rot_y"],state_data["rot_z"])
		for key in state_data.keys():
			if key in RESERVED_KEYS:
				continue
			node_to_set.set(key, state_data[key])
		if node_to_set.has_method("set_state"):
			node_to_set.set_state()


## Live node references cannot be serialised; drop them.
static func _sanitize(data: Dictionary) -> Dictionary:
	var clean := {}
	for key in data:
		var value = data[key]
		if value is Node:
			continue
		if key == "interaction_nodes":
			continue
		clean[key] = value
	return clean
