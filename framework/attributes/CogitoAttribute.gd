extends Node
class_name CogitoAttribute
## Generic numeric attribute (health, stamina, energy, reputation…) attached as a child node.
## The player finds every CogitoAttribute child automatically; the HUD builds a bar for each.

## How a value change is applied (used by PlayerController.increase_attribute and item modules).
enum ValueType {CURRENT, MAX}

## Triggered whenever any of the attribute values changes.
signal attribute_changed(attribute_name:String, value_current:float, value_max:float, has_increased:bool)
## Triggered when this attribute current value reaches 0.
signal attribute_reached_zero(attribute_name:String, value_current:float, value_max:float)

## Used for scripting / condition checks, so should not include spaces and be all lowercase.
@export var attribute_name : String
## Used for UI
@export var attribute_display_name : String
## Used for UI / HUD.
@export var attribute_color : Color
## Used for UI  /HUD.
@export var attribute_icon : Texture2D
## Maximum value of this attribute. Can be changed/saved during runtime.
@export var value_max : float
## Value this attribute starts with per default.
@export var value_start : float

## When its bar stands on the HUD (EFT, WP-248): always; while it is not full and a moment longer; or only when it jumps, passes a quarter or is low.
enum HudWhen {ALWAYS, NOT_FULL, CHANGED_OR_LOW}
@export var hud_when : HudWhen = HudWhen.ALWAYS
## Low, as a part of the whole: its number turns red, and a CHANGED_OR_LOW bar stays.
@export_range(0.0, 1.0) var hud_low : float = 0.25

var value_current : float
## Whether the HUD shows its bar (EFT, WP-247: no serum bar before there is serum).
signal shown_in_hud_changed(shown: bool)
var shown_in_hud : bool = true:
	set(v):
		if v != shown_in_hud:
			shown_in_hud = v
			shown_in_hud_changed.emit(v)
## When true, [method subtract] has no effect (debug invulnerability, scripted moments).
var locked : bool = false

# Used when loading/setting an attribute
func set_attribute(_value_current:float, _value_max:float):
	value_current = _value_current
	value_max = _value_max
	attribute_changed.emit(attribute_name,value_current,value_max,true)


func add(amount):
	value_current += amount
	
	if value_current > value_max:
		value_current = value_max
	attribute_changed.emit(attribute_name,value_current,value_max,true)


func is_low() -> bool:
	return value_max > 0.0 and value_current <= value_max * hud_low


func subtract(amount):
	if locked:
		return
	value_current -= amount
	
	if value_current <= 0:
		value_current = 0
		attribute_reached_zero.emit(attribute_name,value_current,value_max)
		
	attribute_changed.emit(attribute_name,value_current,value_max,false)
