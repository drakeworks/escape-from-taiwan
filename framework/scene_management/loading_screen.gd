extends CanvasLayer
## Loading screen used by CogitoSceneManager.load_next_scene(). Loads the next scene on a thread,
## swaps it in, restores temp or slot state, then moves the player to the requested connector.

## Adds a forced wait time to the loading screen. Used to avoid loading screen flickering if load time is too short.
@export var forced_delay : float = 0.5

var next_scene_path : String
var connector_name : String
var next_scene_state_filename : String
var passed_slot : String
var load_mode : int = CogitoSceneManager.CogitoSceneLoadMode.TEMP

func _ready():
	# The world that is left stands still meanwhile, and this goes on by itself: it ran on unseen, he could be killed in it, and the menu key
	# opened the pause menu underneath, which stopped the loading for good.
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	var err := ResourceLoader.load_threaded_request(next_scene_path) # Start loading the next scene
	if err != OK:
		push_error("Loading screen: cannot load %s (%s)" % [next_scene_path, error_string(err)])
		CogitoSceneManager.is_loading = false
		get_tree().paused = false
		queue_free()


func _process(_delta):
	var status := ResourceLoader.load_threaded_get_status(next_scene_path)
	if status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		push_error("Loading screen: failed to load " + next_scene_path)
		CogitoSceneManager.is_loading = false
		get_tree().paused = false
		set_process(false)
		queue_free()
		return
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		print("Loading screen: Attempting to load ", next_scene_path)
		set_process(false)
		await get_tree().create_timer(forced_delay).timeout
		var new_scene_packed: PackedScene = ResourceLoader.load_threaded_get(next_scene_path)
		var new_scene_node = new_scene_packed.instantiate()
		var tree := get_tree()
		var current_scene = tree.current_scene # Stores currently active scene so it can be set later
		# EFT (WP-062): take the previous scene out of the tree before the new one enters, so its nodes leave
		# (and stop being save providers) first. Otherwise the state loaded below was also applied to the old
		# scene's player and managers, and its _exit_tree ran after the new scene had set things up.
		# This loading screen lives under the old scene, so it moves to the root first.
		if current_scene and current_scene != self and current_scene.is_ancestor_of(self):
			reparent(tree.root)
		if current_scene and current_scene.get_parent() == tree.root:
			tree.root.remove_child(current_scene)
			# Freed now, not at the end of the frame: out of the tree its HUD, player and managers still heard the
			# autoloads' signals while the save state below was loaded (the inventory screen and the mission
			# tracker reached for /root from outside the tree; found by test_eft_leak_watch_taipei).
			current_scene.free()
			current_scene = null
		tree.paused = false
		tree.root.add_child(new_scene_node) # Adds the instatiated new scene as a node.
		tree.current_scene = new_scene_node

		print("Loading screen: Load_mode is ", load_mode)

		#If load_mode asks for it, scene state will be loaded.
		if load_mode != CogitoSceneManager.CogitoSceneLoadMode.RESET:
			next_scene_state_filename = new_scene_node.get_name()

			if load_mode == CogitoSceneManager.CogitoSceneLoadMode.LOAD_SAVE:
				print("Loading screen: Attempting to load a save for passsed_slot ", passed_slot)
				CogitoSceneManager._current_scene_name = new_scene_node.name #Manually setting new scene name
				CogitoSceneManager.apply_loaded_game(passed_slot)
			else:
				print("Loading screen: Attempting to load scene state: ", next_scene_state_filename)
				CogitoSceneManager.load_scene_state(next_scene_state_filename, CogitoSceneManager.TEMP_SLOT) # Loading temp scene state
				CogitoSceneManager.load_player_state(CogitoSceneManager._current_player_node, CogitoSceneManager.TEMP_SLOT) # Loading temp player state.


		if connector_name != "": #If a connector name has been passed, move the player to it. This requires the target scene to have a cogito scene script attached to it's root scene node.
			if new_scene_node.has_method("move_player_to_connector"):
				new_scene_node.move_player_to_connector(connector_name)
			else:
				push_warning("Loading screen: %s has no cogito_scene.gd script, connector '%s' ignored." % [next_scene_path, connector_name])
		if current_scene and is_instance_valid(current_scene):
			current_scene.queue_free() # Removing previous scene (already out of the tree).
		CogitoSceneManager.scene_changed.emit(new_scene_node)
		queue_free()
