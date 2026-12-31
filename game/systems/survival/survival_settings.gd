extends Resource
class_name SurvivalSettings
## Balance of hunger and thirst (WP-028, D-050). Forgiving by design: survival supports play, not a chore.

## In-game hours for a full hunger bar to empty.
@export var hunger_hours_to_empty := 48.0
## In-game hours for a full thirst bar to empty.
@export var thirst_hours_to_empty := 30.0
## Below this fraction a need is "low": hint and stamina regeneration penalty.
@export_range(0.0, 1.0) var low_fraction := 0.25
## Stamina regeneration multiplier while any need is low.
@export_range(0.0, 1.0) var low_stamina_regen := 0.5
## Health lost per real minute for each need at 0.
@export var empty_damage_per_minute := 1.0
## Hunger and thirst never take health below this fraction of the maximum.
@export_range(0.0, 1.0) var empty_health_floor := 0.1
## Seconds between applications of the empty-need damage (avoids a damage flash every frame).
@export var damage_interval := 15.0
## Day length used when the region has no running day/night cycle (minutes per in-game day).
@export var fallback_day_length_minutes := 20.0
