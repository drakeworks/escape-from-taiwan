extends Control

@onready var save_slot_a: CogitoSaveSlotButton = %SaveSlot_A
@onready var save_slot_b: CogitoSaveSlotButton = %SaveSlot_B
@onready var save_slot_c: CogitoSaveSlotButton = %SaveSlot_C

## Filepath to the scene the player should start in, when pressing "Start game" button.
@export_file("*.tscn") var start_game_scene

## The game's own question before a new game: called with what starts it ("How hard should it be?"). None: it starts at once.
var before_new_game := Callable()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	save_slot_a.set_data_from_state(load_slot_data(save_slot_a.manual_save_slot_name))
	save_slot_b.set_data_from_state(load_slot_data(save_slot_b.manual_save_slot_name))
	save_slot_c.set_data_from_state(load_slot_data(save_slot_c.manual_save_slot_name))


func load_slot_data(save_slot: String) -> CogitoPlayerState:
	# Set CSM active slot to slot to load
	CogitoSceneManager.switch_active_slot_to(save_slot)
	if CogitoSceneManager._player_state == null:
		return null
	else:
		return CogitoSceneManager._player_state
	

func start_new_game():
	if before_new_game.is_valid():
		before_new_game.call(_start)
	else:
		_start()


func _start() -> void:
	if start_game_scene: 
		CogitoSceneManager.start_new_game(start_game_scene)
	else:
		print("No start game scene set.")
