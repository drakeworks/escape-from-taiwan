extends Button
class_name CogitoUiButton

signal pressed_string(text:String)

var tween_time : float = 0.2
var tween_stylebox : StyleBoxFlat
var styleboxes : Dictionary = {}
var current_state = BaseButton.DRAW_NORMAL
## Key of the box a button with the focus has (WP-230: chosen with the keys or a pad looked the same as pointed at).
const FOCUSED := 99

# Will accept ui_accept keys as long as other shortcuts have been used in context
@export var accepts_contextual_enter : bool = false
static var used_shortcut = false

var tween : Tween

func _ready() -> void:
	#Attempt to make this work with focus
	self.focus_entered.connect(_on_focus_entered)
	self.focus_exited.connect(_on_focus_exited)
	self.pressed.connect(_on_pressed)
	_take_boxes()


## Takes the theme's boxes as targets and puts one box, which turns from one to the other, in their place.
func _take_boxes() -> void:
	# Duplicate the normal stylebox. We are going to use it as our base stylebox
	tween_stylebox = get_theme_stylebox('normal').duplicate()
	
	# Save the different styleboxes to be able to tween between their properties later
	styleboxes[BaseButton.DRAW_NORMAL] = get_theme_stylebox('normal').duplicate()
	styleboxes[BaseButton.DRAW_HOVER] = get_theme_stylebox('hover').duplicate()
	styleboxes[BaseButton.DRAW_PRESSED] = get_theme_stylebox('pressed').duplicate()
	styleboxes[BaseButton.DRAW_HOVER_PRESSED] = get_theme_stylebox('pressed').duplicate()
	styleboxes[FOCUSED] = get_theme_stylebox('focus').duplicate() if get_theme_stylebox('focus') is StyleBoxFlat else styleboxes[BaseButton.DRAW_HOVER]
	# Disabled buttons: use the theme's 'disabled' box when it is a flat box, else the normal one.
	var disabled_box := get_theme_stylebox('disabled')
	styleboxes[BaseButton.DRAW_DISABLED] = (disabled_box if disabled_box is StyleBoxFlat else get_theme_stylebox('normal')).duplicate()
	
	# Override all the other styleboxes with our tween stylebox
	add_theme_stylebox_override('normal', tween_stylebox)
	add_theme_stylebox_override('hover', tween_stylebox)
	add_theme_stylebox_override('focus', tween_stylebox)
	add_theme_stylebox_override('pressed', tween_stylebox)

func press_button_manually():
	pressed.emit()
	_turn_to(BaseButton.DRAW_PRESSED)
	tween.connect('finished',unpress)


## Lets the button's box become the one of [param state].
func _turn_to(state: int) -> void:
	if state == BaseButton.DRAW_NORMAL and has_focus():
		state = FOCUSED
	var target = styleboxes.get(state, styleboxes[BaseButton.DRAW_NORMAL]) as StyleBoxFlat
	if tween and tween.is_running(): # Kill the running tween
		tween.kill()
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).set_parallel()
	tween.tween_property(tween_stylebox, "bg_color", target.bg_color, tween_time)
	tween.tween_property(tween_stylebox, "border_color", target.border_color, tween_time)
	tween.tween_property(tween_stylebox, "border_width_left", target.border_width_left, tween_time)

func unpress():
	if not tween or tween.is_running() or not tween.is_valid:
		# we've likely been overridden since, so don't mess with anything
		return
	current_state = BaseButton.DRAW_PRESSED # this will be changed on the next frame

func _process(_delta: float) -> void:
	if get_draw_mode() != current_state:
		# If the draw mode changed
		current_state = get_draw_mode()
		_turn_to(current_state)


func _on_focus_entered() -> void:
	used_shortcut = false # focus changing implies not using shortcuts
	_turn_to(FOCUSED)

func in_context() -> bool:
	var context = get_viewport().gui_get_focus_owner()
	if context:
		var context_owner = context.shortcut_context or context.get_parent_control()
		var our_context = shortcut_context or get_parent_control()
		return context_owner == our_context
	return false

func _on_focus_exited() -> void:
	if get_viewport().gui_get_focus_owner() == null:
		# lost focus to a GUI completely
		used_shortcut = false
	_turn_to(BaseButton.DRAW_NORMAL)

func _input(event : InputEvent):
	if in_context():
		if shortcut and shortcut.matches_event(event):
			# let other CogitoButtons know that the current context has had a shortcut used
			used_shortcut = true
		elif used_shortcut and accepts_contextual_enter and event.is_action_pressed("ui_accept"):
			accept_event()
			press_button_manually()

func _on_pressed():
	pressed_string.emit(text)
