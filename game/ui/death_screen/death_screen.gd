extends CanvasLayer
class_name DeathScreen
## Death screen (WP-042): "Load last save", "Return to safehouse" (with the bag penalty), "Main menu".
## Built in code; runs while the tree is paused.

signal load_pressed
signal safehouse_pressed
signal menu_pressed

var load_button : Button
var safehouse_button : Button
var menu_button : Button
var note : Label


func _init() -> void:
	layer = 20
	add_to_group(&"covers_hud")
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.0, 0.0, 0.90)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(420, 0)
	v.add_theme_constant_override("separation", 12)
	center.add_child(v)
	var title := Label.new()
	title.text = "You died"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.theme_type_variation = &"Title"
	title.add_theme_font_size_override("font_size", 58)
	title.add_theme_color_override("font_color", Color(0.94, 0.27, 0.20))
	v.add_child(title)
	note = Label.new()
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.theme_type_variation = &"Muted"
	note.add_theme_font_size_override("font_size", 18)
	v.add_child(note)
	load_button = _button(v, "Load last save", load_pressed)
	safehouse_button = _button(v, "Return to safehouse", safehouse_pressed)
	menu_button = _button(v, "Main menu", menu_pressed)


func _button(parent: Control, text: String, sig: Signal) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 44)
	b.pressed.connect(func(): sig.emit())
	parent.add_child(b)
	return b


## [param has_home]: there is a safehouse in this region (WP-242: only Taipei has one).
func open(can_load: bool, has_home := true) -> void:
	safehouse_button.text = "Return to safehouse" if has_home else "Return to where you came in"
	note.text = ("Returning to the safehouse" if has_home else "Returning") + " leaves what is in your backpack in a bag where you fell. Equipped gear and what the story needs stay with you."
	load_button.disabled = !can_load
	visible = true
	(load_button if can_load else safehouse_button).grab_focus()
