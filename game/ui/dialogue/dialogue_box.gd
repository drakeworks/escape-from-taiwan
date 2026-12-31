class_name DialogueBox
extends CanvasLayer
## Subtitle-style dialogue UI (WP-053): speaker and line at the bottom of the screen, the player's
## choices numbered below. Keyboard: 1-9 pick a choice, Up / Down and Enter (or interact) pick the focused
## one, Enter / interact continues a line without choices, Escape ends. Gamepad: the same through the
## ui_* actions. Movement is paused while it is open.

signal closed

var dialogue := Dialogue.new()
var player : Node
var _speaker : Label
var _line : Label
var _choices : VBoxContainer
var _hint : Label
var _buttons : Array[Button] = []
## Speaks each line that has audio in the voice script (WP-142); [member voice_line_id] is the line playing.
var voice : AudioStreamPlayer
var voice_line_id := ""
var _who : Node3D        # who is talked to: turns to Zhen and uses their hands while they speak (WP-214)


static func open(def: DialogueDefinition, speaker: Node, pic) -> DialogueBox:
	var tree := Engine.get_main_loop() as SceneTree
	var box := DialogueBox.new()
	box.name = "DialogueBox"
	tree.current_scene.add_child(box)
	box.begin(def, speaker, pic.get_parent() if pic else tree.get_first_node_in_group(&"Player"))
	return box


static func current(tree: SceneTree) -> DialogueBox:
	return tree.get_first_node_in_group(&"dialogue_box") as DialogueBox


func _init() -> void:
	layer = 9


func _ready() -> void:
	add_to_group(&"dialogue_box")
	voice = AudioStreamPlayer.new()
	voice.name = "Voice"
	voice.bus = VoiceLibrary.bus()
	voice.finished.connect(func():
		if _who and is_instance_valid(_who):
			StoryKit.pose(_who, &""))
	add_child(voice)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.15
	panel.anchor_right = 0.85
	panel.anchor_top = 0.735   # above the vitals and the hotbar (they showed through the choices until 0114), growing up from there
	panel.anchor_bottom = 0.735
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	_speaker = Label.new()
	_speaker.theme_type_variation = &"HUDLabel"
	_speaker.add_theme_color_override("font_color", UILook.LIT)
	col.add_child(_speaker)
	_line = Label.new()
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.add_theme_font_size_override("font_size", 21)
	col.add_child(_line)
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 4)
	col.add_child(_choices)
	_hint = Label.new()
	_hint.theme_type_variation = &"Muted"
	col.add_child(_hint)
	dialogue.node_entered.connect(func(_n): _show())
	dialogue.finished.connect(_on_finished)


## The key press that began the conversation is still on its way through the input chain when the box opens. Taken here
## too, it picked the first answer, or skipped the first line, before the player saw it (WP-197).
var _opened_on := -1


func begin(def: DialogueDefinition, speaker: Node, p: Node) -> void:
	_who = speaker as Node3D
	player = p
	if player:
		player.set("is_showing_ui", true)
		if player.has_method("_on_pause_movement"):
			player._on_pause_movement()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_opened_on = Engine.get_process_frames()
	dialogue.start(def, speaker, p)


func _show() -> void:
	_speaker.text = dialogue.speaker_name()
	_line.text = dialogue.line()
	_speak()
	for b in _buttons:
		b.queue_free()
	_buttons.clear()
	var cs := dialogue.choices()
	for i in cs.size():
		var b := Button.new()
		b.text = "%d. %s" % [i + 1, Dialogue.tr_text(cs[i].text)]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(dialogue.choose.bind(i))
		_choices.add_child(b)
		_buttons.append(b)
	if !_buttons.is_empty():
		_buttons[0].grab_focus.call_deferred()
	_hint.text = Dialogue.tr_text("[1-%d] choose   [Esc] leave") % _buttons.size() if !_buttons.is_empty() else Dialogue.tr_text("[Enter] continue   [Esc] leave")


func _speak() -> void:
	voice.stop()
	voice_line_id = ""
	if _who and is_instance_valid(_who):
		StoryKit.pose(_who, &"")
	if dialogue.definition == null or dialogue.current == null:
		return
	var id := VoiceLibrary.dialogue_line_id(dialogue.definition.id, dialogue.current.id)
	var s := VoiceLibrary.stream(id)
	if s:
		voice_line_id = id
		voice.stream = s
		voice.play()
		if _who and is_instance_valid(_who) and String(VoiceLibrary.line(id).get("character", "")) != "zhen":
			StoryKit.turn(_who, StoryKit.player(get_tree()).global_position)
			StoryKit.pose(_who, &"talk")
			LipSync.speak(_who, id, voice)


## Choices on screen (their text), for tests and accessibility.
func choice_texts() -> Array[String]:
	var out : Array[String] = []
	for b in _buttons:
		out.append(b.text)
	return out


func line_text() -> String:
	return _line.text


func _unhandled_input(event: InputEvent) -> void:
	if !dialogue.is_running:
		return
	if Engine.get_process_frames() == _opened_on:
		if event.is_action_pressed(&"interact"):
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and !event.echo:
		var k : int = (event as InputEventKey).keycode
		if k >= KEY_1 and k <= KEY_9:
			dialogue.choose(k - KEY_1)
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"menu"):
		dialogue.end()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact"):
		if _buttons.is_empty():
			dialogue.advance()
		else:
			var f := get_viewport().gui_get_focus_owner()
			var i := _buttons.find(f)
			dialogue.choose(maxi(i, 0))
		get_viewport().set_input_as_handled()


func _on_finished() -> void:
	voice.stop()
	if _who and is_instance_valid(_who):
		StoryKit.pose(_who, &"")
	if player:
		player.set("is_showing_ui", false)
		if player.has_method("_on_resume_movement"):
			player._on_resume_movement()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	closed.emit()
	queue_free()
