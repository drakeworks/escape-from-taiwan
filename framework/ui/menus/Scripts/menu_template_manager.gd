extends Node
const OptionConstants = preload("res://framework/ui/menus/Scripts/options_constants.gd")
const InputMapUpdater = preload("res://framework/ui/menus/Scripts/input_map_updater.gd")

@onready var ControllerEchoInputGenerator = $ControllerEchoInputGenerator
@onready var startup_loader = $StartupLoader

# Called when the node enters the scene tree for the first time.
func _ready():
	var updater := InputMapUpdater.new()   # WP-187: freed after use (it leaked a node at every quit)
	updater._ready()
	updater.free()
