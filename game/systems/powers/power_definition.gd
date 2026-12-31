class_name PowerDefinition
extends Resource
## One signature power (WP-105, D-083), authored as a resource in game/systems/powers/powers/.
## Casting: serum_cost from the player's serum meter, then windup seconds of activation, then the
## effect (a PowerEffect script, instanced in front of the player), then cooldown seconds.

@export var id : StringName = &""
@export var display_name := ""
@export var icon : Texture2D
@export_multiline var description := ""
@export var serum_cost := 25.0
@export var cooldown := 12.0
## Activation time before the effect (anticipation; the effect script may run its own phases after).
@export var windup := 0.4
## Script extending PowerEffect.
@export var effect : Script
## Item that unlocks it (PowerUnlockItemPD).
@export var unlock_item : StringName = &""
