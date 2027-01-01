extends Node
## A picture-taking run on a computer somebody is using: the window takes no keys, no clicks and never keeps the mouse, and stays small.
## add_child(preload("res://tools/qa/visual/hands_off.gd").new()) as the run begins. (Taking the front of the screen as Godot starts is stopped outside: tools/qa/visual/quietly.sh.)

var size := Vector2i(640, 480)


## For the tools that draw on any computer: with EFT_HANDS_OFF=<w>x<h> set (tools/qa/visual/drawn.sh does, on a Mac).
static func if_asked(tree: SceneTree) -> void:
	var s := OS.get_environment("EFT_HANDS_OFF").split("x")
	if s.size() == 2:
		var h : Node = load("res://tools/qa/visual/hands_off.gd").new()
		h.size = Vector2i(int(s[0]), int(s[1]))
		tree.root.add_child.call_deferred(h)


func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000
	var w := get_window()
	w.unfocusable = true
	w.mouse_passthrough = true
	AwayPause.enabled = false      # its window is never in front: the game would wait for that (WP-243)


func _process(_delta: float) -> void:
	var w := get_window()
	if w.mode != Window.MODE_WINDOWED or w.size != size:       # (the game's own options make it fill the screen)
		w.mode = Window.MODE_WINDOWED
		w.size = size
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _input(_event: InputEvent) -> void:
	get_viewport().set_input_as_handled()
