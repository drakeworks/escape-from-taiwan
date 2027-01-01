class_name Subtitles
extends CanvasLayer
## Subtitles for spoken lines (WP-071): the speaker's name and the line, at the bottom of the screen.
## One per scene, made on demand under the current scene (so a scene change clears it).

const GROUP := &"subtitles"
const SIDE := 0.24         # of the width, free at either side
const EDGE := 34.0

var panel : PanelContainer
var label : RichTextLabel
## The line on screen ("" when hidden), for tests.
var current_text := ""
var current_speaker := ""


static func find(tree: SceneTree) -> Subtitles:
	return tree.get_first_node_in_group(GROUP) as Subtitles


static func get_or_make(tree: SceneTree) -> Subtitles:
	var s := find(tree)
	if s == null and tree.current_scene:
		s = Subtitles.new()
		s.name = "Subtitles"
		tree.current_scene.add_child(s)
	return s


func _ready() -> void:
	add_to_group(GROUP)
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	panel = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.anchor_left = SIDE
	panel.anchor_right = 1.0 - SIDE
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN   # longer or larger lines grow up, clear of the HUD (WP-098)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UILook.NIGHT, 0.74)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	panel.add_theme_stylebox_override(&"panel", sb)
	root.add_child(panel)
	label = RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.scroll_active = false
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override(&"normal_font_size", 20)
	label.add_theme_font_size_override(&"bold_font_size", 20)
	panel.add_child(label)
	panel.hide()


## Low, where nothing else stands since the bars have gone to the corner (WP-248; until 0277 they pushed it up into the picture), and between that corner
## and what he holds where the window is narrow for its text. Gone with the picture while the game is paused.
func _place() -> void:
	var screen := panel.get_viewport_rect().size
	var left := maxf(screen.x * SIDE, Vitals.corner(get_tree()).end.x + 8.0)
	var right := minf(screen.x * (1.0 - SIDE), Vitals.hand(get_tree()).position.x - 8.0)
	panel.offset_left = left - screen.x * SIDE
	panel.offset_right = right - screen.x * (1.0 - SIDE)
	var up := EDGE
	if get_tree().get_nodes_in_group(&"covers_hud").any(func(n): return (n as CanvasLayer).visible):      # the buttons of such a screen stand here (WP-240)
		up = 12.0
	panel.offset_bottom = -up
	panel.offset_top = -up - 44.0


func _process(_delta: float) -> void:
	visible = !get_tree().paused
	if panel.visible:
		_place()


func show_line(speaker: String, text: String) -> void:
	current_speaker = speaker
	current_text = text
	# WP-098 (D-166): the player's subtitle options (the line is still recorded when they are off).
	var acc := get_node_or_null(^"/root/Accessibility")
	if acc:
		var size : int = acc.subtitle_font_size()
		label.add_theme_font_size_override(&"normal_font_size", size)
		label.add_theme_font_size_override(&"bold_font_size", size)
		if !acc.subtitles:
			panel.hide()
			return
	var who := "[b][color=#%s]%s:[/color][/b] " % [UILook.LIT.to_html(false), speaker] if speaker != "" else ""
	label.text = "[center]%s%s[/center]" % [who, text.replace("[", "[lb]")]
	panel.show()
	_place()


func clear() -> void:
	current_speaker = ""
	current_text = ""
	panel.hide()
