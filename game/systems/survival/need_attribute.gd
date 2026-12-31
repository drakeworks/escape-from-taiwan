extends CogitoAttribute
class_name NeedAttribute
## A survival need (hunger, thirst; WP-028): full = satisfied, 0 = starving / dehydrated.
## A plain CogitoAttribute child of the player, so the HUD builds a bar and the save system stores it by name.


func _ready() -> void:
	value_current = value_start


## Current value as a fraction of the maximum (0..1).
func fraction() -> float:
	return value_current / value_max if value_max > 0.0 else 0.0
