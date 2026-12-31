@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name EnvironmentPreset
extends Resource
## A lighting/atmosphere look that [EnvironmentController] can blend to (outdoor day, interior, cave…).

@export var sun_color : Color = Color(1.0, 0.96, 0.9)
@export var sun_energy : float = 1.0
@export var ambient_color : Color = Color(0.6, 0.65, 0.7)
@export var ambient_energy : float = 1.0
@export var sky_top_color : Color = Color(0.38, 0.55, 0.8)
@export var sky_horizon_color : Color = Color(0.7, 0.75, 0.8)
@export var fog_enabled : bool = false
@export var fog_color : Color = Color(0.7, 0.75, 0.8)
@export var fog_density : float = 0.005
