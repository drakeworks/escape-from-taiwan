extends Resource
class_name InjurySettings
## When damage causes injuries (WP-029, D-051).

## Chance that a sharp hit starts bleeding.
@export_range(0.0, 1.0) var bleed_chance_sharp := 0.4
## Chance that a bite starts bleeding.
@export_range(0.0, 1.0) var bleed_chance_bite := 0.6
## Hits removing less health than this never cause bleeding.
@export var bleed_min_damage := 3.0
## Fall damage from this amount causes a limp.
@export var limp_fall_damage := 8.0
## Hit zone name of the legs. The player has no hit zones yet, so today only falls cause a limp.
@export var leg_zone : StringName = &"legs"
## Damage to the legs hit zone from this amount causes a limp.
@export var limp_leg_damage := 15.0
## Seconds between applications of damage over time (avoids a damage flash every frame).
@export var damage_interval := 5.0
