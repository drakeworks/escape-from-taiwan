extends Resource
class_name InfectionSettings
## Balance of the infection (WP-031, D-060). All numbers PROPOSED until play-tested.
## No game over: infection never damages health by itself; it weakens and exposes the player.

## Exposure at which stages 1 (Mild), 2 (Moderate) and 3 (Severe) begin (0-100).
@export var stage_thresholds : Array[float] = [20.0, 45.0, 70.0]
@export var stage_names : Array[String] = ["Clear", "Mild", "Moderate", "Severe"]
## A bite adds InfectedSettings.bite_exposure times this (0.2 -> 20 exposure).
@export var bite_scale := 100.0
## Below stage 2 the body fights the infection off: exposure lost per in-game hour.
@export var natural_recovery_per_hour := 2.0
## From stage 2 on the infection grows by this per in-game hour unless suppressed (caps at 100).
@export var progression_per_hour := 1.0
## Extra exposure lost per in-game hour of rest in the safehouse (WP-044) at stage 0-1.
@export var rest_recovery_per_hour := 4.0
## Real seconds between blurred-vision pulses per stage (0 = none).
@export var blur_interval : Array[float] = [0.0, 90.0, 45.0, 20.0]
## Real seconds between coughs per stage (0 = none). A cough is a VOICE noise that infected hear.
@export var cough_interval : Array[float] = [0.0, 0.0, 75.0, 40.0]
@export var cough_noise_radius := 14.0
@export var cough_noise_loudness := 0.6
## Stamina lost per cough.
@export var cough_stamina := 8.0
## Stamina regeneration multiplier per stage.
@export var stamina_regen : Array[float] = [1.0, 1.0, 0.8, 0.6]
## After dying and returning to the safehouse exposure is at most this.
@export var respawn_max_exposure := 30.0
