extends Resource
class_name StatusEffect
## A status effect definition (WP-029, D-051): bleeding, limp, painkillers, later infection (WP-031).
## Active instances live in the player's [StatusEffects] component.

@export var id : StringName
@export var display_name := ""
@export var icon : Texture2D
## Seconds of (active, unpaused) time until it ends by itself; 0 = until treated.
@export var duration := 0.0
## Health lost per real minute while active (through the Damageable, ENVIRONMENTAL).
@export var health_per_minute := 0.0
## Movement speed multiplier while active and not suppressed.
@export_range(0.1, 1.0) var speed_multiplier := 1.0
## No sprinting while active and not suppressed.
@export var blocks_sprint := false
## Effects whose penalties this one suppresses while it is active (painkillers -> limp).
@export var suppresses : Array[StringName] = []
## Hint shown when it starts.
@export var hint_on_start := ""
## Hint shown when it ends by itself or is treated.
@export var hint_on_end := ""
