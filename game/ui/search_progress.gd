class_name EFTSearchProgress
extends Control
## HUD bar for searching loot containers (WP-015), and for work that takes a moment (WP-258: PrologueJob, with words of its own in "bar_text").
## They call the "eft_search_ui" group.

var _bar : ProgressBar
var _label : Label
var _container : Node


func _ready() -> void:
	add_to_group("eft_search_ui")
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(PRESET_CENTER)      # under the crosshair (KI-139: "position" counts from the corner; until 0286 the bar lay half outside the window, top left)
	offset_left = -110.0
	offset_right = 110.0
	offset_top = 60.0
	offset_bottom = 100.0
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(220, 0)
	add_child(v)
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	v.add_child(_label)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(220, 8)
	_bar.max_value = 1.0
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.92, 0.86, 0.6)
	_bar.add_theme_stylebox_override("background", bg)
	_bar.add_theme_stylebox_override("fill", fill)
	v.add_child(_bar)
	visible = false


func on_search_progress(container: Node, fraction: float) -> void:
	_container = container
	_label.text = String(container.get("bar_text")) if container.get("bar_text") else "Searching %s…" % container.inventory_name
	_bar.value = fraction
	visible = true


func on_search_ended(container: Node, _completed: bool) -> void:
	if container == _container:
		visible = false
		_container = null


## Value shown (for tests).
func fraction() -> float:
	return _bar.value


## Where it is drawn (for tests).
func shown_at() -> Rect2:
	return _label.get_global_rect().merge(_bar.get_global_rect())
