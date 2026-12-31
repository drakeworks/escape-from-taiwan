extends Node
## Autoload "CogitoSceneManager": scene transitions, save slots and save/load orchestration.
##
## Saving is split between [CogitoPlayerState] (player + global data, one file per slot) and
## [CogitoSceneState] (one file per slot and scene). Gameplay modules add their own data through
## save providers (see [method register_save_provider]) instead of editing this script.
##
## Slots are plain strings. "A", "B", "C" are used by the menus; "temp" carries state between scenes
## during a session and is cleared when the game starts.
##
## Every scene's state in every save (WP-065, D-158): the temp slot holds the state of each scene left
## during the game being played. Saving copies all of them into the slot beside the current scene's, and
## loading a slot copies its scene states back into the temp slot, so a region left before a save or a
## restart comes back as it was, and a slot never keeps states from an earlier game.

signal game_saved(slot: String)
signal game_loaded(slot: String)
## A save could not be written (a full disk, a folder that cannot be written to); the save before it is still there.
signal save_failed(slot: String)
## Emitted after a scene transition completed and states were restored.
signal scene_changed(scene: Node)
## Emitted by [method start_new_game] before the scene loads (autoload systems reset their state).
signal new_game_started

const TEMP_SLOT := "temp"

# Used to set active save slot. This could be set/modified, when selecting a save slot from the MainMenu.
@export var _active_slot : String = "A"

# Variables for player state
@export var _current_player_node : Node
@export var _player_state : CogitoPlayerState
# Used to pass a screenshot to the player state when saved. This is created by the TabMenu/PauseMenu
@export var _screenshot_to_save : Image

# Variables for scene state
@export var _current_scene_name : String
@export var _current_scene_path : String
@export var _scene_state : CogitoSceneState

enum CogitoSceneLoadMode {TEMP, LOAD_SAVE, RESET}
@export var scene_load_mode: CogitoSceneLoadMode

@export var cogito_state_dir : String = "user://"
@export var cogito_scene_state_prefix : String = "COGITO_scene_state_"
@export var cogito_player_state_prefix : String = "COGITO_player_state_"

## Loading screen used by [method load_next_scene].
@export var loading_screen_scene : PackedScene = preload("res://framework/scene_management/LoadingScene.tscn")

## Game-wide key/value state saved with the player state (see [method set_global]).
var global_state : Dictionary = {}

var _save_providers : Array[Object] = []
## Load mode of the latest scene transition (TEMP = moving between regions; games autosave on it).
var last_load_mode : CogitoSceneLoadMode = CogitoSceneLoadMode.RESET


func _ready() -> void:
	# The temp slot only carries state between scenes within one session.
	reset_scene_states(TEMP_SLOT)
	_player_state = get_existing_player_state(_active_slot) #Setting active slot (per default it's A)


#region SAVE PROVIDERS
## Registers an object that contributes data to player saves. The object must implement:
## [codeblock]
## func get_save_key() -> String          # unique key, e.g. "inventory"
## func get_save_data() -> Variant        # anything ResourceSaver can store
## func apply_save_data(data: Variant) -> void
## func get_save_priority() -> int        # optional, lower is applied first (default 0)
## [/codeblock]
## Node providers should register in _ready() and unregister in _exit_tree().
func register_save_provider(provider: Object) -> void:
	for method in ["get_save_key", "get_save_data", "apply_save_data"]:
		if !provider.has_method(method):
			push_error("CogitoSceneManager: save provider %s is missing %s()." % [provider, method])
			return
	if provider not in _save_providers:
		_save_providers.append(provider)


func unregister_save_provider(provider: Object) -> void:
	_save_providers.erase(provider)


func get_save_providers() -> Array[Object]:
	var valid : Array[Object] = []
	for p in _save_providers:
		if is_instance_valid(p):
			valid.append(p)
	valid.sort_custom(func(a, b): return _priority(a) < _priority(b))
	return valid


func _priority(provider: Object) -> int:
	return provider.get_save_priority() if provider.has_method("get_save_priority") else 0
#endregion


#region GLOBAL STATE
## Stores a game-wide value that is saved with the slot (world flags, counters, time of day…).
func set_global(key: String, value: Variant) -> void:
	global_state[key] = value


func get_global(key: String, default: Variant = null) -> Variant:
	return global_state.get(key, default)
#endregion


#region SLOTS
func switch_active_slot_to(slot_name:String):
	_player_state = get_existing_player_state(slot_name)
	if !_player_state:
		print("CSM: Existing player state for slot ", slot_name, " not found.")
	_active_slot = slot_name
	print("CSM: Active slot switched to ", _active_slot)


func get_existing_player_state(passed_slot) -> CogitoPlayerState:
	return CogitoPlayerState.load_from_slot(passed_slot)


func slot_exists(slot: String) -> bool:
	return CogitoPlayerState.exists_for_slot(slot)


## Returns the names of all slots that have a player state on disk (excluding the temp slot).
func list_save_slots() -> PackedStringArray:
	var slots := PackedStringArray()
	var dir := DirAccess.open(cogito_state_dir)
	if dir == null:
		return slots
	for file in dir.get_files():
		if file.begins_with(cogito_player_state_prefix) and file.ends_with(".res"):
			var slot := file.trim_prefix(cogito_player_state_prefix).trim_suffix(".res")
			if slot != TEMP_SLOT:
				slots.append(slot)
	slots.sort()
	return slots


## Deletes every file belonging to [param slot] (player state, scene states, screenshot).
func delete_save_slot(slot: String) -> void:
	_delete_files_with_prefix(cogito_player_state_prefix + slot + ".")
	reset_scene_states(slot)
	if slot == _active_slot:
		_player_state = null


## Deletes the scene state files of [param slot] (default: the temp slot).
func reset_scene_states(slot: String = TEMP_SLOT) -> void:
	_delete_files_with_prefix(cogito_scene_state_prefix + slot + "_")
	if slot == TEMP_SLOT:
		_delete_files_with_prefix(cogito_player_state_prefix + TEMP_SLOT + ".")


func _delete_files_with_prefix(prefix: String) -> void:
	var dir := DirAccess.open(cogito_state_dir)
	if dir == null:
		return
	for file in dir.get_files():
		if file.begins_with(prefix):
			dir.remove(file)
#endregion


#region HIGH LEVEL SAVE / LOAD
## When false, [method save_game] does nothing (debug or sandbox modes that must not touch save slots).
var saving_enabled : bool = true

## A load always builds the region anew, also when the save is from the region being played (WP-197). Putting the
## saved state onto the running region left its story directors where they were: play past a story moment, load the
## save from before it, and that mission could never be finished. False (the test runner's setting) applies the state
## in place at once; tests of what a save holds use that.
var reload_on_load : bool = true
## True from a load being asked for until the loaded region is in place. No save is written meanwhile (an autosave in
## that half second would overwrite the very slot being loaded).
var is_loading : bool = false

## When this session's progress was last safe (engine ms): a save, a load, a new game. See minutes_unsaved().
var _safe_at : int = 0


## Whole minutes played since the last save, load or new game of this session.
func minutes_unsaved() -> int:
	return int((Time.get_ticks_msec() - _safe_at) / 60000.0)


## Seconds since the last save, load or new game.
func seconds_unsaved() -> float:
	return (Time.get_ticks_msec() - _safe_at) / 1000.0


## Saves player and current scene into [param slot] (defaults to the active slot). True when every file was written.
func save_game(slot: String = _active_slot) -> bool:
	if is_loading:
		push_warning("CogitoSceneManager: a game is being loaded; slot '%s' not written." % slot)
		return false
	if !saving_enabled:
		push_warning("CogitoSceneManager: saving is disabled in this mode; slot '%s' not written." % slot)
		return false
	_current_scene_name = get_tree().current_scene.get_name()
	_current_scene_path = get_tree().current_scene.scene_file_path
	if save_player_state(_current_player_node, slot) != OK:
		save_failed.emit(slot)
		return false
	if slot != TEMP_SLOT:
		copy_scene_states(TEMP_SLOT, slot)   # the other scenes, as they were left
	if save_scene_state(_current_scene_name, slot) != OK:
		save_failed.emit(slot)
		return false
	if slot != TEMP_SLOT:
		_safe_at = Time.get_ticks_msec()
	game_saved.emit(slot)
	return true


## Loads [param slot] (defaults to the active slot), changing scene if needed.
func load_game(slot: String = _active_slot) -> void:
	_current_scene_name = get_tree().current_scene.get_name()
	_current_scene_path = get_tree().current_scene.scene_file_path
	loading_saved_game(slot)


func loading_saved_game(passed_slot: String):
	if is_loading:
		return
	print("CSM: Loading saved game from slot ", passed_slot)
	var state := CogitoPlayerState.load_from_slot(passed_slot)
	if state == null:
		print("CSM: Player state of passed slot doesn't exist.")
		return
	_player_state = state
	if passed_slot != TEMP_SLOT:
		copy_scene_states(passed_slot, TEMP_SLOT)   # the loaded game's other scenes replace this session's

	if _current_scene_name == _player_state.player_current_scene and !reload_on_load:
		apply_loaded_game(passed_slot)
		return
	print("CSM: Loading ", _player_state.player_current_scene, " for slot ", passed_slot, "...")
	is_loading = true
	load_next_scene(_player_state.player_current_scene_path, "", passed_slot, CogitoSceneLoadMode.LOAD_SAVE)


## Puts the state in [param passed_slot] onto the scene in place (the loading screen calls it once the saved game's
## region stands).
func apply_loaded_game(passed_slot: String) -> void:
	is_loading = false
	_safe_at = Time.get_ticks_msec()
	load_scene_state(_player_state.player_current_scene, passed_slot)
	load_player_state(_current_player_node, passed_slot)
	game_loaded.emit(passed_slot)
#endregion


#region PLAYER SAVE HANDLING
func load_player_state(player, passed_slot:String):
	print("CSM: Loading player state...")
	var state := CogitoPlayerState.load_from_slot(passed_slot)
	if state == null:
		print("CSM: Player state of slot ", passed_slot, " doesn't exist.")
		return
	if !is_instance_valid(player):
		print("CSM: No player in scene, player state not applied.")
		return
	_player_state = state

	# Attributes: by name (v2), falling back to child order (v1 files).
	if !_player_state.player_attribute_values.is_empty():
		for attribute in player.player_attributes:
			if _player_state.player_attribute_values.has(attribute.attribute_name):
				var v : Vector2 = _player_state.player_attribute_values[attribute.attribute_name]
				attribute.set_attribute(v.x, v.y)
	else:
		var loaded_attribute_data = _player_state.player_attributes
		for i in mini(loaded_attribute_data.size(), player.player_attributes.size()):
			player.player_attributes[i].set_attribute(loaded_attribute_data[i].x,loaded_attribute_data[i].y)

	player.global_position = _player_state.player_position
	player.global_rotation = _player_state.player_rotation
	if "head" in player and player.head:
		player.head.rotation.x = _player_state.player_head_pitch
	if "velocity" in player:
		player.velocity = Vector3.ZERO

	global_state = _player_state.global_state.duplicate(true)

	for provider in get_save_providers():
		var key : String = provider.get_save_key()
		if _player_state.extension_data.has(key):
			provider.apply_save_data(_player_state.extension_data[key])
		elif provider.has_method("reset_save_data"):
			provider.reset_save_data()   # the save predates this provider: start it empty

	player.player_state_loaded.emit()


func save_player_state(player, slot:String) -> Error:
	if !is_instance_valid(player):
		push_warning("CSM: No player to save.")
		return ERR_DOES_NOT_EXIST
	if !_player_state:
		print("CSM: State doesn't exist. Creating for slot ", slot, "...")
		_player_state = CogitoPlayerState.new()

	_player_state.player_current_scene = _current_scene_name
	_player_state.player_current_scene_path = _current_scene_path
	_player_state.player_position = player.global_position
	_player_state.player_rotation = player.global_rotation
	if "head" in player and player.head:
		_player_state.player_head_pitch = player.head.rotation.x

	_player_state.clear_saved_attribute_data()
	for attribute in player.player_attributes:
		var attribute_data : Vector2 = Vector2(attribute.value_current,attribute.value_max)
		_player_state.add_player_attribute_to_state_data(attribute_data)
		_player_state.player_attribute_values[attribute.attribute_name] = attribute_data

	_player_state.global_state = global_state.duplicate(true)

	for provider in get_save_providers():
		_player_state.extension_data[provider.get_save_key()] = provider.get_save_data()

	## Adding a screenshot
	var screenshot_path : String = cogito_state_dir + cogito_player_state_prefix + slot + ".png"
	if _screenshot_to_save and slot != TEMP_SLOT:
		_screenshot_to_save.save_png(screenshot_path)
		_player_state.player_state_screenshot_file = screenshot_path

	_player_state.player_state_savetime = int(Time.get_unix_time_from_system())
	_player_state.player_state_slot_name = slot

	return _player_state.write_state(slot)
#endregion


func get_active_slot_player_state_screenshot_path() -> String:
	var state := CogitoPlayerState.load_from_slot(_active_slot)
	if state:
		_player_state = state
		return _player_state.player_state_screenshot_file
	return ""


#region SCENE SAVE HANDLING
func load_scene_state(_scene_name_to_load:String, slot:String):
	print("CSM: Load scene state for:", _scene_name_to_load, ". Slot: ", slot)
	var state := CogitoSceneState.load_from_slot(slot, _scene_name_to_load)
	if state == null:
		print("CSM: Scene state doesn't exist.")
		return
	_scene_state = state
	_scene_state.apply(get_tree())
	print("CSM: Loading scene state finished.")


## The names of the scenes with a state in [param slot].
func scene_states_in(slot: String) -> PackedStringArray:
	var out := PackedStringArray()
	var prefix := cogito_scene_state_prefix + slot + "_"
	var dir := DirAccess.open(cogito_state_dir)
	if dir == null:
		return out
	for file in dir.get_files():
		if file.begins_with(prefix) and file.ends_with(".res"):
			out.append(file.trim_prefix(prefix).trim_suffix(".res"))
	out.sort()
	return out


## Replaces the scene states of [param to] with copies of those of [param from] (the player state is
## left alone). Returns the number copied.
func copy_scene_states(from: String, to: String) -> int:
	if from == to:
		return 0
	_delete_files_with_prefix(cogito_scene_state_prefix + to + "_")
	var n := 0
	for scene in scene_states_in(from):
		var src := ProjectSettings.globalize_path(CogitoSceneState.get_file_path(from, scene))
		var dst := ProjectSettings.globalize_path(CogitoSceneState.get_file_path(to, scene))
		if DirAccess.copy_absolute(src, dst) == OK:
			n += 1
		else:
			push_error("CSM: could not copy the scene state of %s from slot %s to %s" % [scene, from, to])
	return n


## The size on disk of [param slot]: its player state, scene states and screenshot (bytes).
func slot_size(slot: String) -> int:
	var total := 0
	var dir := DirAccess.open(cogito_state_dir)
	if dir == null:
		return 0
	for file in dir.get_files():
		if file.begins_with(cogito_scene_state_prefix + slot + "_") or file.begins_with(cogito_player_state_prefix + slot + "."):
			var f := FileAccess.open(cogito_state_dir.path_join(file), FileAccess.READ)
			if f:
				total += f.get_length()
	return total


func save_scene_state(_scene_name_to_save, slot: String) -> Error:
	if !_scene_state:
		_scene_state = CogitoSceneState.new()
	_scene_state.capture(get_tree())
	return _scene_state.write_state(slot, _scene_name_to_save)
#endregion


# Function to transition to another scene via the loading screen.
func load_next_scene(target : String, connector_name: String, passed_slot: String, load_mode: CogitoSceneLoadMode) -> void:
	last_load_mode = load_mode
	var loading_screen = loading_screen_scene.instantiate()
	loading_screen.next_scene_path = target
	loading_screen.connector_name = connector_name
	loading_screen.passed_slot = passed_slot
	loading_screen.load_mode = load_mode
	get_tree().current_scene.add_child(loading_screen)


## Starts a fresh game in [param scene_path]: clears session state and loads without restoring anything.
func start_new_game(scene_path: String) -> void:
	reset_scene_states(TEMP_SLOT)
	global_state.clear()
	# A fresh player state: the one in memory (the slot read at start-up, or the game left) would carry its
	# providers' data, those of regions not yet visited included, into the new game's saves (WP-065).
	_player_state = null
	_safe_at = Time.get_ticks_msec()
	new_game_started.emit()
	load_next_scene(scene_path, "", TEMP_SLOT, CogitoSceneLoadMode.RESET)


## Saves temp state and moves to another scene, keeping player/world state (used by transition zones).
func transition_to_scene(scene_path: String, connector_name: String = "") -> void:
	_current_scene_name = get_tree().current_scene.get_name()
	_current_scene_path = get_tree().current_scene.scene_file_path
	save_scene_state(_current_scene_name, TEMP_SLOT)
	save_player_state(_current_player_node, TEMP_SLOT)
	load_next_scene(scene_path, connector_name, TEMP_SLOT, CogitoSceneLoadMode.TEMP)
