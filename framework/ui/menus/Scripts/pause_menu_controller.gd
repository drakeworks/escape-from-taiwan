extends Control
signal resume
signal back_to_main_pressed

@onready var resume_game_button: Button = %ResumeGameButton
@onready var save_button: CogitoUiButton = %SaveButton
@onready var load_button: CogitoUiButton = %LoadButton
@onready var label_active_slot: Label = %Label_ActiveSlot
@onready var options_tab_menu: OptionsTabMenu = $Content/OptionsTabMenu
@onready var game_menu: MarginContainer = $Content/GameMenu

@export var nodes_to_focus: Array[Control]
## Scene loaded by "Back to main menu". Empty = the project's main scene (application/run/main_scene).
@export_file("*.tscn") var main_menu_scene : String

#region UI AUDIO
@export var sound_hover : AudioStream
@export var sound_click : AudioStream
var playback : AudioStreamPlaybackPolyphonic
var temp_screenshot : Image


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
		# and play a sound. A button that leaves the tree and comes back (a region change) is added again:
		# connect once (WP-097: the all-region soak logged "already connected" 90 times in 30 minutes).
		if !node.mouse_entered.is_connected(_play_hover):
			node.mouse_entered.connect(_play_hover)
		if !node.focus_entered.is_connected(_play_hover):
			node.focus_entered.connect(_play_hover)
		if !node.pressed.is_connected(_play_pressed):
			node.pressed.connect(_play_pressed)


func _play_hover() -> void:
	playback.play_stream(sound_hover, 0, 0, 1)


func _play_pressed() -> void:
	playback.play_stream(sound_click, 0, 0, 1)
#endregion


func _ready() -> void:
	# EFT (WP-193): at a large GUI scale the title rose above the screen; the menu scales to fit.
	var content := get_node_or_null(^"Content") as Control
	UIFit.keep(content, true, null, Vector2(content.offset_left, content.offset_top) if content else Vector2.ZERO)
	game_menu.visibility_changed.connect(func(): %SlotCard.visible = game_menu.visible)
	options_tab_menu.back.connect(close_options_menu)
	options_tab_menu.visibility_changed.connect(func(): ($Content/PauseMenuLabel as Label).text = "Options" if options_tab_menu.visible else "Paused")
	var switcher = get_node_or_null("MenuSceneSwitcher")
	if switcher and main_menu_scene != "":
		switcher.main_menu_scene = main_menu_scene


func open_pause_menu():
	#Stops game and shows pause menu
	_opened_frame = Engine.get_process_frames()
	get_tree().paused = true
	# EFT (WP-193): the HUD (vitals, prompts) drew under the menu's buttons; it steps aside while paused.
	_hud = get_tree().current_scene.find_child("Player_HUD", true, false) as CanvasItem if get_tree().current_scene else null
	if _hud and _hud.visible:
		_hud.visible = false
	else:
		_hud = null
	# The subtitle box (a layer above every menu) covered Options and Back to Main Menu.
	_subs = Subtitles.find(get_tree())
	if _subs and _subs.visible:
		_subs.visible = false
	else:
		_subs = null
	label_active_slot.text = "Slot " + CogitoSceneManager._active_slot
	temp_screenshot = grab_temp_screenshot()
	show()
	game_menu.show()
	options_tab_menu.hide()
	load_current_slot_data()
	# WP-207: what cannot be done now is not offered (it closed the menu and did nothing).
	load_button.disabled = !CogitoSceneManager.slot_exists(CogitoSceneManager._active_slot)
	save_button.disabled = !CogitoSceneManager.saving_enabled or CogitoSceneManager.is_loading
	save_button.tooltip_text = "" if CogitoSceneManager.saving_enabled else "This mode is not saved."
	resume_game_button.grab_focus.call_deferred()


func open_options_menu():
	options_tab_menu.show()
	options_tab_menu.nodes_to_focus[0].grab_focus.call_deferred()
	game_menu.hide()


func close_options_menu():
	options_tab_menu.hide()
	game_menu.show()
	resume_game_button.grab_focus.call_deferred()


func grab_temp_screenshot() -> Image:
	return get_viewport().get_texture().get_image()


func load_current_slot_data():
	# Load screenshot
	var image_path : String = CogitoSceneManager.get_active_slot_player_state_screenshot_path()
	if image_path != "":
		var image : Image = Image.load_from_file(image_path) if FileAccess.file_exists(image_path) else null
		if image:
			%Screenshot_Spot.texture = ImageTexture.create_from_image(image)
	else:
		print("No screenshot for slot ", CogitoSceneManager._active_slot, " found.")
		
	# Load save state time
	var savetime : int
	if CogitoSceneManager._player_state:
		savetime = CogitoSceneManager._player_state.player_state_savetime
	if savetime == null or typeof(savetime) != TYPE_INT or savetime <= 0:   # EFT (WP-193): no save yet, not "1970-01-01"
		%Label_SaveTime.text = "No save yet"
		%Screenshot_Spot.texture = load(CogitoSaveSlotButton.EMPTY_PICTURE)
		%Screenshot_Spot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	else:
		%Label_SaveTime.text = "Saved " + CogitoSaveSlotButton.when(savetime)
		%Screenshot_Spot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var line := String((CogitoSceneManager._player_state.extension_data.get("eft_save", {}) as Dictionary).get("line", ""))
		label_active_slot.text = "Slot %s%s" % [CogitoSceneManager._active_slot, ": " + line if line != "" else ""]


func close_pause_menu():
	get_tree().paused = false
	if is_instance_valid(_hud):
		_hud.visible = true
	_hud = null
	if is_instance_valid(_subs):
		_subs.visible = true
	_subs = null
	hide()
	emit_signal("resume")


func _on_resume_game_button_pressed():
	close_pause_menu()


## WP-207: leaving with progress that is not saved asks first. Under this many seconds since a save it goes straight away.
const ASK_AFTER := 15.0


func _unsaved() -> bool:
	return CogitoSceneManager.saving_enabled and CogitoSceneManager.seconds_unsaved() > ASK_AFTER and is_instance_valid(CogitoSceneManager._current_player_node)


func _since_save() -> String:
	var m := CogitoSceneManager.minutes_unsaved()
	return "less than a minute" if m < 1 else "a minute" if m == 1 else "%d minutes" % m


## Asks before [param leave] ([param doing]: "Quit", "Leave") when something would be lost.
func _ask_then(doing: String, leave: Callable) -> void:
	if !_unsaved():
		leave.call()
		return
	AskPanel.ask(self, doing + " without saving?", "Your last save is %s of play ago. What happened since would be lost." % _since_save(),
		["Save, then " + doing.to_lower(), doing + " without saving", "Keep playing"], func(i: int):
			if i == 2:
				return
			if i == 0:
				CogitoSceneManager._screenshot_to_save = temp_screenshot
				if !CogitoSceneManager.save_game(CogitoSceneManager._active_slot):
					_save_problem()
					return
			leave.call())


func _save_problem() -> void:
	AskPanel.ask(self, "The game was not saved", "The save could not be written. Is the disk full? The save before it is still there.", ["Back"], func(_i: int): pass)


func _ask_quit() -> void:
	_ask_then("Quit", _on_quit_button_pressed)


func _ask_back_to_menu() -> void:
	_ask_then("Leave", _on_back_to_menu_button_pressed)


func _ask_load() -> void:
	if CogitoSceneManager.seconds_unsaved() <= ASK_AFTER:
		_on_load_button_pressed()
		return
	AskPanel.ask(self, "Load the last save?", "You go back %s of play. What happened since is lost." % _since_save(), ["Load", "Keep playing"], func(i: int):
		if i == 0:
			_on_load_button_pressed())


func _on_quit_button_pressed():
	get_tree().quit()


func _on_back_to_menu_button_pressed():
	close_pause_menu()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	emit_signal("back_to_main_pressed")


## EFT: the frame the menu opened in. The menu key (Escape, a pad's Start) that opened it must not also close it.
var _opened_frame := -1
var _hud : CanvasItem = null
var _subs : CanvasLayer = null


## EFT: a pad's Start (the menu action) closes the menu it opened, as Escape and B do (found by test_eft_monkey).
func _closing(event: InputEvent) -> bool:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		return true
	return visible and InputMap.has_action("menu") and event.is_action_pressed("menu") and Engine.get_process_frames() > _opened_frame + 1


func _input(event):
	if AskPanel.current(get_tree()):
		return   # a question is up: its answers first
	if _closing(event) and !game_menu.visible:
		accept_event()
		close_options_menu()
		return
		
	if _closing(event) and visible:
		accept_event()
		close_pause_menu()



func _on_save_button_pressed() -> void:
	CogitoSceneManager._screenshot_to_save = temp_screenshot
	if !CogitoSceneManager.save_game(CogitoSceneManager._active_slot):
		_save_problem()
		return
	_on_resume_game_button_pressed()
	

func _on_load_button_pressed() -> void:
	CogitoSceneManager.load_game(CogitoSceneManager._active_slot)
	
	_on_resume_game_button_pressed()
