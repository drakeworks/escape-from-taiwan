class_name CogitoPlayerState
extends Resource
## Player half of a save slot: where the player is, its attributes, global game state and data from
## save providers (modules). Written with ResourceSaver to
## [code]user://COGITO_player_state_<slot>.res[/code].
##
## Format history:
## [br]- v1 (COGITO 202403): inventory, quests and wieldable charges stored in dedicated typed fields.
## [br]- v2 (framework): module data moved to [member extension_data]; attributes stored by name;
##   head pitch and [member global_state] added. v1 files still load: position, rotation, attributes,
##   screenshot and save time are read; v1 inventory/quest data is not migrated (see CHANGELOG).

const CURRENT_VERSION : int = 2

## Default 1 so that files written by COGITO (which never changed this field) report version 1.
@export var version : int = 1

@export var player_current_scene : String
@export var player_current_scene_path : String
@export var player_position : Vector3
@export var player_rotation : Vector3
## Pitch of the player's head (look up/down), radians. v2+.
@export var player_head_pitch : float

## v1 attribute storage (by child order). Still written for tools that read it.
@export var player_attributes : Array[Vector2]
## v2 attribute storage: attribute_name -> Vector2(current, max).
@export var player_attribute_values : Dictionary

## Data written by save providers, keyed by provider key (e.g. "inventory", "quests").
@export var extension_data : Dictionary
## Game-wide key/value state that is not tied to a node (flags, counters, time of day…).
@export var global_state : Dictionary

#Saving some extra data for save game management/UI
@export var player_state_screenshot_file : String
@export var player_state_savetime : int
@export var player_state_slot_name : String


static func get_file_path(state_slot: String) -> String:
	return CogitoSceneManager.cogito_state_dir + CogitoSceneManager.cogito_player_state_prefix + state_slot + ".res"


func add_player_attribute_to_state_data(attribute_data:Vector2):
	player_attributes.append(attribute_data)

func clear_saved_attribute_data():
	player_attributes.clear()
	player_attribute_values.clear()


func write_state(state_slot : String) -> Error:
	version = CURRENT_VERSION
	var player_state_file = get_file_path(state_slot)
	var err := SaveFiles.write(self, player_state_file, state_slot != CogitoSceneManager.TEMP_SLOT)
	if err != OK:
		push_error("CogitoPlayerState: could not write %s (%s)" % [player_state_file, error_string(err)])
	else:
		print("Player state saved as ", player_state_file)
	return err


static func exists_for_slot(state_slot : String) -> bool:
	return FileAccess.file_exists(get_file_path(state_slot)) or FileAccess.file_exists(get_file_path(state_slot) + ".old")


## Instance wrapper kept for COGITO compatibility.
func state_exists(state_slot : String) -> bool:
	return exists_for_slot(state_slot)


static func load_from_slot(state_slot : String) -> CogitoPlayerState:
	var path := get_file_path(state_slot)
	if !exists_for_slot(state_slot):
		return null
	var state := SaveFiles.read(path) as CogitoPlayerState
	if state:
		state.migrate()
	return state


## Instance wrapper kept for COGITO compatibility.
func load_state(state_slot : String) -> Resource:
	return load_from_slot(state_slot)


## Brings older formats up to date in memory.
func migrate() -> void:
	if version < 2:
		print("CogitoPlayerState: migrating save from v%d to v%d (module data from v1 is not carried over)." % [version, CURRENT_VERSION])
	version = CURRENT_VERSION
