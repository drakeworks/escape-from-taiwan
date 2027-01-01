extends Control

@onready var attribute_icon: TextureRect = $HBoxContainer/AttributeIcon
@onready var attribute_bar: ProgressBar = $HBoxContainer/AttributeBar
@onready var attribute_label: Label = $HBoxContainer/AttributeLabel

@export var bar_stylebox: StyleBoxFlat

var assigned_player_attribute : CogitoAttribute

## How long a bar stays after it has changed (s), and how large a change counts for one that is not always there.
const STAYS := 4.0
const LINGERS := 1.5
const JUMP := 1.0
## Shown whatever the attribute says about the HUD (a copy in a screen of its own).
var always := false
var _left := 0.0
var _seen := 0.0


func initiate_attribute_ui(_player_attribute: CogitoAttribute):
	assigned_player_attribute = _player_attribute
	
	#Setting up icon, bar and label
	attribute_icon.texture = assigned_player_attribute.attribute_icon
	attribute_label.text = str(int(assigned_player_attribute.value_current))
	_recolour()
	# WP-098 (D-166): the colour-vision palette, applied again when it changes.
	var acc := get_node_or_null(^"/root/Accessibility")
	if acc and !acc.changed.is_connected(_recolour):
		acc.changed.connect(_recolour)

	#Setting bar to correct values
	attribute_bar.max_value = assigned_player_attribute.value_max
	attribute_bar.value = assigned_player_attribute.value_current
	
	_player_attribute.attribute_changed.connect(on_attribute_changed)
	_seen = assigned_player_attribute.value_current
	_player_attribute.shown_in_hud_changed.connect(func(_on: bool): _settle())
	_settle()
	
	
## Whether its bar is wanted now.
func wanted() -> bool:
	var a := assigned_player_attribute
	if a == null or !a.shown_in_hud:
		return false
	match a.hud_when if !always else CogitoAttribute.HudWhen.ALWAYS:
		CogitoAttribute.HudWhen.NOT_FULL:
			return _left > 0.0 or a.value_current < a.value_max - 0.01
		CogitoAttribute.HudWhen.CHANGED_OR_LOW:
			return _left > 0.0 or a.is_low()
	return true


## As it should be, without a fade.
func _settle() -> void:
	var on := wanted()
	modulate.a = 1.0 if on else 0.0
	_place()


## One that comes and goes all the time keeps its place, so nothing else jumps.
func _place() -> void:
	var a := assigned_player_attribute
	visible = a.shown_in_hud and (modulate.a > 0.0 or (a.hud_when == CogitoAttribute.HudWhen.NOT_FULL and !always))


func _process(delta: float) -> void:
	if assigned_player_attribute == null:
		return
	_left = maxf(0.0, _left - delta)
	var to := 1.0 if wanted() else 0.0
	if modulate.a != to:
		modulate.a = move_toward(modulate.a, to, delta * (6.0 if to > 0.0 else 2.0))
		_place()
	elif to > 0.0 and !visible:
		_place()


func _recolour() -> void:
	if assigned_player_attribute == null:
		return
	var c := assigned_player_attribute.attribute_color
	var acc := get_node_or_null(^"/root/Accessibility")
	if acc:
		c = acc.colour(StringName(assigned_player_attribute.attribute_name), c)
	bar_stylebox = bar_stylebox.duplicate() if bar_stylebox else StyleBoxFlat.new()
	bar_stylebox.bg_color = c
	attribute_bar.add_theme_stylebox_override("fill", bar_stylebox)


func on_attribute_changed(_attribute_name:String,_value_current:float,_value_max:float,_has_increased:bool):
	attribute_bar.max_value = _value_max
	attribute_bar.value = _value_current
	attribute_label.text = str(int(_value_current))
	_number()
	var a := assigned_player_attribute
	if a.hud_when == CogitoAttribute.HudWhen.NOT_FULL:
		if absf(_value_current - _seen) > 0.01:
			_left = LINGERS
	elif absf(_value_current - _seen) >= JUMP or _quarter(_value_current, _value_max) != _quarter(_seen, _value_max):
		_left = STAYS
	_seen = _value_current


static func _quarter(v: float, whole: float) -> int:
	return ceili(v / maxf(whole, 0.01) * 4.0 - 0.001)


func _number() -> void:
	if assigned_player_attribute.is_low():
		var acc := get_node_or_null(^"/root/Accessibility")
		var red := Color(1.0, 0.42, 0.32)
		attribute_label.add_theme_color_override("font_color", acc.colour(&"danger", red) if acc else red)
	else:
		attribute_label.remove_theme_color_override("font_color")
