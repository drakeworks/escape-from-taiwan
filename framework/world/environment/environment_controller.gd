@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name EnvironmentController
extends Node
## Owns a world's lighting: a WorldEnvironment, a sun (DirectionalLight3D), an optional day/night cycle
## and blending between [EnvironmentPreset]s (pushed by [EnvironmentZone]s or code).
## Time of day is saved through the save-provider API.

signal time_of_day_changed(hour: float)
signal preset_changed(preset: EnvironmentPreset)

@export var world_environment : WorldEnvironment
@export var sun : DirectionalLight3D
## Look used when no zone overrides it.
@export var default_preset : EnvironmentPreset

@export_group("Day / night")
@export var day_night_cycle : bool = false
## 0-24.
@export_range(0.0, 24.0) var time_of_day : float = 10.0
## Real-time minutes for a full 24h cycle.
@export var day_length_minutes : float = 20.0
## Sun elevation is scaled by this curve over the day (x: 0-1 day fraction, y: energy multiplier).
@export var sun_energy_curve : Curve
## Sun yaw in degrees (direction the sun travels across).
@export var sun_yaw_deg : float = -30.0

@export_group("Blending")
@export var blend_time : float = 1.5

var _preset_stack : Array[EnvironmentPreset] = []
var _current : EnvironmentPreset
var _tween : Tween
var _sun_energy_base : float = 1.0


func _ready() -> void:
	add_to_group(&"environment_controller")
	if world_environment and world_environment.environment == null:
		world_environment.environment = Environment.new()
	if default_preset:
		apply_preset(default_preset, true)
	_update_sun()
	CogitoSceneManager.register_save_provider(self)


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)


func _process(delta: float) -> void:
	if day_night_cycle and day_length_minutes > 0.0:
		set_time_of_day(fmod(time_of_day + delta * 24.0 / (day_length_minutes * 60.0), 24.0))


func set_time_of_day(hour: float) -> void:
	time_of_day = clampf(hour, 0.0, 24.0)
	_update_sun()
	time_of_day_changed.emit(time_of_day)


func _update_sun() -> void:
	if sun == null:
		return
	# 6h = sunrise (horizon, east), 12h = zenith, 18h = sunset.
	var day_fraction := time_of_day / 24.0
	var elevation := sin((day_fraction - 0.25) * TAU) * 80.0
	sun.rotation_degrees = Vector3(-elevation, sun_yaw_deg, 0.0)
	var factor := sun_energy_curve.sample(day_fraction) if sun_energy_curve else clampf(elevation / 30.0, 0.0, 1.0)
	sun.light_energy = _sun_energy_base * factor
	sun.visible = factor > 0.001


## Makes [param preset] the active look (blended unless [param instant]).
## Daylight factor 0 (night) .. 1 (full day) for the current time of day (same curve as the sun).
func daylight() -> float:
	var day_fraction := time_of_day / 24.0
	if sun_energy_curve:
		return clampf(sun_energy_curve.sample(day_fraction), 0.0, 1.0)
	return clampf(sin((day_fraction - 0.25) * TAU) * 80.0 / 30.0, 0.0, 1.0)


func apply_preset(preset: EnvironmentPreset, instant: bool = false) -> void:
	if preset == null:
		return
	_current = preset
	_sun_energy_base = preset.sun_energy
	var env : Environment = world_environment.environment if world_environment else null
	var sky_mat := _sky_material(env)
	if _tween:
		_tween.kill()
	if env:
		env.fog_enabled = preset.fog_enabled
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	var duration := 0.0 if instant else blend_time
	if duration <= 0.0:
		if sun:
			sun.light_color = preset.sun_color
		if env:
			env.ambient_light_color = preset.ambient_color
			env.ambient_light_energy = preset.ambient_energy
			env.fog_light_color = preset.fog_color
			env.fog_density = preset.fog_density
		if sky_mat:
			sky_mat.sky_top_color = preset.sky_top_color
			sky_mat.sky_horizon_color = preset.sky_horizon_color
			sky_mat.ground_horizon_color = preset.sky_horizon_color
	else:
		_tween = create_tween().set_parallel(true)
		if sun:
			_tween.tween_property(sun, "light_color", preset.sun_color, duration)
		if env:
			_tween.tween_property(env, "ambient_light_color", preset.ambient_color, duration)
			_tween.tween_property(env, "ambient_light_energy", preset.ambient_energy, duration)
			_tween.tween_property(env, "fog_light_color", preset.fog_color, duration)
			_tween.tween_property(env, "fog_density", preset.fog_density, duration)
		if sky_mat:
			_tween.tween_property(sky_mat, "sky_top_color", preset.sky_top_color, duration)
			_tween.tween_property(sky_mat, "sky_horizon_color", preset.sky_horizon_color, duration)
			_tween.tween_property(sky_mat, "ground_horizon_color", preset.sky_horizon_color, duration)
	_update_sun()
	preset_changed.emit(preset)


## Temporarily overrides the look (e.g. while inside a zone). Pair with [method pop_preset].
func push_preset(preset: EnvironmentPreset) -> void:
	_preset_stack.append(preset)
	apply_preset(preset)


func pop_preset(preset: EnvironmentPreset) -> void:
	_preset_stack.erase(preset)
	apply_preset(_preset_stack.back() if !_preset_stack.is_empty() else default_preset)


func get_current_preset() -> EnvironmentPreset:
	return _current


func _sky_material(env: Environment) -> ProceduralSkyMaterial:
	if env and env.sky and env.sky.sky_material is ProceduralSkyMaterial:
		return env.sky.sky_material
	return null


#region Save provider
## Keyed by the scene this controller belongs to (the root child above it), not by current_scene: while a
## save loads from another scene (a menu), current_scene is still that scene (fixed in WP-041).
func get_save_key() -> String:
	var n : Node = self
	while n.get_parent() and n.get_parent() != get_tree().root:
		n = n.get_parent()
	return "environment:" + str(n.name)


func get_save_data() -> Variant:
	return {"time_of_day": time_of_day}


func apply_save_data(data: Variant) -> void:
	if data is Dictionary and data.has("time_of_day"):
		set_time_of_day(data["time_of_day"])
#endregion
