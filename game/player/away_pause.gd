class_name AwayPause
extends Node
## WP-242 (D-310): the game waits while another program is in front (Cmd+Tab, a call, a message clicked on). Nothing looked at that before: Zhen stood
## there and the infected went on eating him, and a region that finished loading behind another window started without the player.
## In play the pause menu opens, and stays until he closes it. With a page or a screen up (the bag, the map, a talk) the world is only held still, and
## goes on when the window is in front again. A child of the player; off for tests and captures, whose window is given on the command line.

## Tests switch this themselves.
static var enabled := !OptionsConstants.window_given()

const LOOK := 0.4

var _away := false
var _held := false
var _next := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_away = DisplayServer.get_name() != "headless" and !DisplayServer.window_is_focused()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			_away = true
			_next = 0.0
		NOTIFICATION_APPLICATION_FOCUS_IN:
			_back()
		NOTIFICATION_EXIT_TREE:
			if _held:
				_held = false
				get_tree().paused = false


## A key or a click that reaches the game: its window is in front, whatever was said of it.
func _input(event: InputEvent) -> void:
	if _away and (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton) and event.is_pressed():
		_back()


func _back() -> void:
	_away = false
	if _held:
		_held = false
		if is_inside_tree():
			get_tree().paused = false


func _process(delta: float) -> void:
	if !_away or !enabled:
		return
	_next -= delta
	if _next > 0.0:
		return
	_next = LOOK
	_wait()


## Holds the game, by the pause menu if it can open. Asked again and again while away: a load that ends then is caught too.
func _wait() -> void:
	if get_tree().paused or CogitoSceneManager.is_loading or ShaderWarmup.covered(get_tree()):
		return
	var p := get_parent() as EFTPlayer
	if p == null or p.is_dead:
		return
	if !p.is_showing_ui and !p._overlay_page_open():
		p.open_pause_menu()
	if !get_tree().paused:
		_held = true
		get_tree().paused = true
