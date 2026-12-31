extends CogitoUiButton
class_name CogitoSaveSlotButton

@onready var screenshot_spot: TextureRect = $MarginContainer/HBoxContainer/Screenshot_Spot
@onready var slot_name_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/SlotName
@onready var save_time_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/SaveTime

@export var save_slot_manager_node : Control
@export var manual_save_slot_name : String

var player_state : CogitoPlayerState

func _ready() -> void:
	pressed.connect(_on_save_slot_button_pressed)

	### BRINGING THIS OVER FROM CogitoUiButton due to the override.
	#Attempt to make this work with focus
	self.focus_entered.connect(_on_focus_entered)
	self.focus_exited.connect(_on_focus_exited)
	self.pressed.connect(_on_pressed)
	
	_take_boxes()


## What the slot holds: "" nothing, "save" a game, "damaged" files that cannot be read.
var holds := ""
var _again : Button = null


func set_data_from_state(_player_state:CogitoPlayerState):
	player_state = _player_state
	holds = "save" if player_state else "damaged" if CogitoSceneManager.slot_exists(manual_save_slot_name) else ""
	_offer_again()
	screenshot_spot.modulate.a = 1.0
	if holds != "save":
		slot_name_label.text = "New game" if holds == "" else "This save cannot be read"
		save_time_label.text = "Slot %s%s" % [manual_save_slot_name, " is empty" if holds == "" else ""]
		screenshot_spot.texture = load(EMPTY_PICTURE)
		screenshot_spot.modulate.a = 0.55
		return
	var line := String((player_state.extension_data.get("eft_save", {}) as Dictionary).get("line", ""))   # "Day 3, Taipei" (EFTSave)
	var id := player_state.player_state_slot_name if player_state.player_state_slot_name != "" else manual_save_slot_name
	slot_name_label.text = line if line != "" else "Slot " + id
	save_time_label.text = "Slot %s, %s" % [id, when(player_state.player_state_savetime)]
	var image_path : String = player_state.player_state_screenshot_file
	var image : Image = Image.load_from_file(image_path) if image_path != "" and FileAccess.file_exists(image_path) else null
	if image:
		screenshot_spot.texture = ImageTexture.create_from_image(image)


const EMPTY_PICTURE := "res://game/assets/branding/eft_slot_empty.png"


static func when(savetime: int) -> String:
	if savetime <= 0:
		return ""
	var d := Time.get_datetime_dict_from_unix_time(savetime + Time.get_time_zone_from_system().bias * 60)
	return "%d %s %d, %02d:%02d" % [d.day, ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][d.month - 1], d.year, d.hour, d.minute]


## WP-207: a slot with a game in it could only be loaded; with all three used there was no way to start again. A small button
## at the slot's right clears it, after asking.
func _offer_again() -> void:
	if holds == "":
		if _again:
			_again.queue_free()
			_again = null
		return
	if _again:
		return
	_again = Button.new()
	_again.name = "StartOver"
	_again.text = "Start over"
	_again.tooltip_text = "Delete this save and begin a new game in its slot"
	_again.theme_type_variation = &"SmallEntry"
	_again.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	_again.custom_minimum_size = Vector2(104, 36)
	add_child(_again)
	_place_again()
	resized.connect(_place_again)
	_again.pressed.connect(ask_start_over)
	focus_neighbor_right = get_path_to(_again)
	_again.focus_neighbor_left = _again.get_path_to(self)


func _place_again() -> void:
	if _again:
		_again.position = Vector2(size.x + 8.0, (size.y - _again.custom_minimum_size.y) * 0.5)


func ask_start_over() -> void:
	var what := "%s, %s" % [slot_name_label.text, save_time_label.text.get_slice(", ", 1) + ", " + save_time_label.text.get_slice(", ", 2)] if holds == "save" else "a save that cannot be read"
	AskPanel.ask(self, "Start over in slot %s?" % manual_save_slot_name, "The game saved there (%s) is deleted." % what, ["Delete it and start a new game", "Delete it", "Keep it"], func(i: int):
		if i == 2:
			return
		CogitoSceneManager.delete_save_slot(manual_save_slot_name)
		set_data_from_state(null)
		grab_focus.call_deferred()
		if i == 0:
			_on_save_slot_button_pressed())


func _on_save_slot_button_pressed() -> void:
	if CogitoSceneManager.is_loading:
		return
	if holds == "damaged":
		ask_start_over()
	elif !player_state:
		if save_slot_manager_node:
			CogitoSceneManager.switch_active_slot_to(manual_save_slot_name)
			save_slot_manager_node.start_new_game()
	else:
		load_slot(get_tree(), manual_save_slot_name, manual_save_slot_name)


## Loads [param slot]; saves then go to [param active] (an autosave is loaded into the slot it was made from).
static func load_slot(tree: SceneTree, slot: String, active: String) -> void:
	CogitoSceneManager.switch_active_slot_to(active)
	CogitoSceneManager._current_scene_name = tree.current_scene.get_name()
	CogitoSceneManager._current_scene_path = tree.current_scene.scene_file_path
	CogitoSceneManager.loading_saved_game(slot)
