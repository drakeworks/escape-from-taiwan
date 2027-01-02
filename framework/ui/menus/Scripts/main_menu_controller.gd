extends Control
signal start_game_pressed

@export var first_focus_button: Button
## Scene started by "New game" from a save slot. Passed to the MainMenu_SaveSlotManager child.
@export_file("*.tscn") var start_game_scene : String
## Extra menu entries that start another scene directly (label -> scene path), shown above "Options".
## Useful for projects that ship more than one level, e.g. {"Taipei 101": "res://taipei101/scenes/taipei101.tscn"}.
@export var extra_entries : Dictionary = {}
@onready var game_menu: MarginContainer = $ContentMain/GameMenu
@onready var options_tab_menu: OptionsTabMenu = $ContentMain/OptionsTabMenu
@onready var options_button: CogitoUiButton = $ContentMain/GameMenu/VBoxContainer/OptionsButton

#region UI AUDIO
@export var sound_hover : AudioStream
@export var sound_click : AudioStream
var playback : AudioStreamPlaybackPolyphonic


func _enter_tree() -> void:
	# Create an audio player
	var player = AudioStreamPlayer.new()
	add_child(player)

	# Create a polyphonic stream so we can play sounds directly from it
	var stream = AudioStreamPolyphonic.new()
	stream.polyphony = 32
	player.stream = stream
	player.play()
	# Get the polyphonic playback stream to play sounds
	playback = player.get_stream_playback()

	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node:Node) -> void:
	if node is Button:
		# If the added node is a button we connect to its mouse_entered and pressed signals
		# and play a sound
		# and play a sound; once per button (a button re-added to the tree is added again: WP-097/099).
		if !node.mouse_entered.is_connected(_play_hover):
			node.mouse_entered.connect(_play_hover)
		if !node.pressed.is_connected(_play_pressed):
			node.pressed.connect(_play_pressed)


func _play_hover() -> void:
	playback.play_stream(sound_hover, 0, 0, 1)


func _play_pressed() -> void:
	playback.play_stream(sound_click, 0, 0, 1)
#endregion


func _ready():
	var slot_manager = get_node_or_null("MainMenu_SaveSlotManager")
	if slot_manager and start_game_scene != "":
		slot_manager.start_game_scene = start_game_scene
	_add_extra_entries()
	options_tab_menu.back.connect(close_options_menu)
	first_focus_button.grab_focus()


func _add_extra_entries() -> void:
	var box := options_button.get_parent()
	for label in extra_entries:
		var b := Button.new()
		b.name = "Extra_" + String(label).validate_node_name()
		b.text = String(label)
		b.custom_minimum_size = options_button.custom_minimum_size
		b.size_flags_horizontal = options_button.size_flags_horizontal
		var scene_path : String = extra_entries[label]
		if !ResourceLoader.exists(scene_path):
			b.free()
			continue   # a scene left out of this build (an export without the demos): no entry
		b.pressed.connect(func(): CogitoSceneManager.start_new_game(scene_path))
		box.add_child(b)
		box.move_child(b, options_button.get_index())


func quit():
	get_tree().quit()


func _input(event):
	if (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")) and !game_menu.visible:
		accept_event()
		close_options_menu()


func close_options_menu():
	options_tab_menu.hide()
	game_menu.show()
	options_button.grab_focus.call_deferred()


func open_options_menu():
	options_tab_menu.show()
	options_tab_menu.nodes_to_focus[0].grab_focus.call_deferred()
	game_menu.hide()


func _on_start_game_button_pressed():
	emit_signal("start_game_pressed")
