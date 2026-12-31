extends Resource
class_name FatigueSettings
## Balance of fatigue (WP-030, D-061). Numbers PROPOSED until play-tested.
## The "rest" bar: full = rested, 0 = exhausted. It never costs health.

## In-game hours awake for a full rest bar to empty without any exertion.
@export var hours_awake_to_empty := 40.0
## Rest lost per point of stamina spent (sprinting, jumping, swinging, coughing).
@export var per_stamina_spent := 0.05
## Below this fraction the player is tired: max stamina x tired_stamina_max.
@export_range(0.0, 1.0) var tired_fraction := 0.3
@export_range(0.1, 1.0) var tired_stamina_max := 0.75
## Below this fraction the player is exhausted: max stamina x exhausted_stamina_max.
@export_range(0.0, 1.0) var exhausted_fraction := 0.1
@export_range(0.1, 1.0) var exhausted_stamina_max := 0.5
## Rest restored per in-game hour of sleep (WP-044 calls Fatigue.rest(hours)); 8 h fills the bar.
@export var rest_per_hour := 12.5
