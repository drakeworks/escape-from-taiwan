@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name T101Lighting
extends EnvironmentController
## Time-of-day lighting for the Taipei 101 level, built on the framework's EnvironmentController
## (time of day, sun motion, save provider). Adds:
## - four presets (dawn, day, dusk, night) switched with the "t101_time_next" action or [method apply_time_preset];
## - an optional slow continuous cycle ([member day_night_cycle], toggled with "t101_time_cycle");
## - sky / ambient / fog / exposure curves per hour, a moon light at night;
## - the global shader parameter `t101_night` (lit office windows) and night facade/street lighting.

signal night_factor_changed(night: float)

const PRESETS := {"dawn": 6.1, "day": 11.0, "dusk": 17.9, "night": 21.5}
const PRESET_ORDER := ["dawn", "day", "dusk", "night"]

@export var moon : DirectionalLight3D
## Nodes (or MultiMesh parents) whose emissive materials and lights follow the night factor.
@export var facade_light_material : StandardMaterial3D
## Night colour scheme of the tower: "weekday" (a different colour each day of the week, as the real
## tower does), "white" (gold-white), or "custom" ([member custom_colour]).
@export_enum("weekday", "white", "custom") var colour_mode := "weekday"
@export var custom_colour := Color(1.0, 0.85, 0.55)
## Day of the week used by "weekday" mode (0 = Sunday); -1 uses the system date.
@export_range(-1, 6) var weekday := -1
## V (widely reported; the colour shows on the crown and spire): Monday red, Tuesday orange, Wednesday yellow, Thursday green, Friday blue,
## Saturday indigo, Sunday purple. E: exact shades.
const WEEKDAY_COLOURS := [Color(0.62, 0.3, 1.0), Color(1.0, 0.18, 0.15), Color(1.0, 0.5, 0.1), Color(1.0, 0.88, 0.2),
	Color(0.25, 1.0, 0.35), Color(0.2, 0.5, 1.0), Color(0.35, 0.25, 1.0)]
@export var night_light_root : Node3D

var night := 0.0
## Street lamps, signs and window lights (0 off .. 1 full): they come on around sunset, as the sun drops
## below ~11 degrees, before it is fully dark (WP-130).
var lamps := 0.0
## Outbreak state of the level (T101World.outbreak). The outbreak has only just happened (D-091): the
## tower is still floodlit with its crown colour, about a third of its windows are lit, shop signs stay
## on; only decorative night lights (the showcase's) are off.
var outbreak := false
## Share of the normal lit windows still lit in the outbreak state (people sheltering at home, D-091).
@export_range(0.0, 1.0) var outbreak_lit_scale := 0.35
## Values last sent to the global shader parameters (readable without a renderer, e.g. in tests).
var applied_lit_scale := 1.0
var applied_wash_energy := 0.0
var applied_crown_energy := 0.0
var preset_name := "day"
var _sky : ProceduralSkyMaterial


func _ready() -> void:
	add_to_group(&"t101_lighting")
	outbreak = T101World.outbreak_for(self)
	if world_environment and world_environment.environment:
		var env := world_environment.environment
		if env.sky and env.sky.sky_material is ProceduralSkyMaterial:
			_sky = env.sky.sky_material
	var base := T101Spec.elevation(27)
	var mod_h := T101Spec.elevation(35) - base
	RenderingServer.global_shader_parameter_set(&"t101_modules", Vector4(base, mod_h, base + 8.0 * mod_h, 0.0))
	if facade_light_material == null:
		facade_light_material = T101Materials.get_material("facade_light") as StandardMaterial3D
	super()
	set_time_of_day(time_of_day)


func _unhandled_input(event: InputEvent) -> void:
	if InputMap.has_action("t101_time_next") and event.is_action_pressed("t101_time_next"):
		next_preset()
	elif InputMap.has_action("t101_time_cycle") and event.is_action_pressed("t101_time_cycle"):
		day_night_cycle = !day_night_cycle


func next_preset() -> void:
	var i := (PRESET_ORDER.find(preset_name) + 1) % PRESET_ORDER.size()
	apply_time_preset(PRESET_ORDER[i])


func apply_time_preset(name: String) -> void:
	preset_name = name
	set_time_of_day(PRESETS[name])


func set_time_of_day(hour: float) -> void:
	super(hour)
	_light_sun()      # (the framework has just given it a clear day's light: with the clock running, rain had full sun but for one frame in 2.4 s)
	# The running clock calls this every frame: the atmosphere is re-applied when the hour has moved by
	# ATMOSPHERE_STEP (2.4 s of real time on the story clock), and always on a direct call (a jump).
	if !day_night_cycle or absf(wrapf(hour - _atmosphere_hour, -12.0, 12.0)) >= ATMOSPHERE_STEP:
		_apply_atmosphere()


## The sun's light at this hour, under this weather.
func _light_sun() -> void:
	if sun == null:
		return
	var w := Weather.find(get_tree()) if is_inside_tree() else null
	var day := clampf(sin((time_of_day / 24.0 - 0.25) * TAU) * 1.6, 0.0, 1.0)
	var cloud := w.cloud if w else 0.0
	sun.light_energy = 1.15 * day * (1.0 - 0.9 * cloud) * (1.0 - 0.35 * (w.wind if w else 0.0))
	sun.shadow_blur = lerpf(1.2, 4.0, cloud)      # under cloud the light comes from everywhere: next to no shadow, and a soft one
	sun.visible = day > 0.01


## In-game hours between two atmosphere updates while the clock runs.
const ATMOSPHERE_STEP := 0.02
var _atmosphere_hour := -100.0


## Colour/brightness curves keyed by hour (E: tuned for a believable subtropical day).
## Colour the tower is lit in tonight.
func night_colour() -> Color:
	match colour_mode:
		"white":
			return Color(1.0, 0.86, 0.6)
		"custom":
			return custom_colour
	var d := weekday if weekday >= 0 else int(Time.get_date_dict_from_system().weekday)
	return WEEKDAY_COLOURS[d % 7]


## WP-072: how far underground the player is (0 street .. 1 below; MrtStation sets it). Re-apply with
## refresh_atmosphere().
static var underground := 0.0
## WP-074: how deep inside a dark building the player is (0 outside .. 1; XinyiHospital sets it: the sky's
## light dims as underground, less). The stronger of the two applies. Re-apply with refresh_atmosphere().
static var indoor_dim := 0.0


## KI-066: how far the camera is in a room (0 outside .. 1): rain and fog stay outside. Eases with Weather.in_room.
const SHELTER_SEC := 0.8
const MIST_INDOORS := 0.12        # what is left of the haze that catches the light
var shelter := 0.0
## WP-232: the haze lies over the city and thins out above it: from the tower's upper floors (380 m and more) the basin is seen to its hills, where the
## street's haze made it a white sheet. 0 at the street .. 1 up there; what is left of the haze then.
const HAZE_FROM := 40.0
const HAZE_TO := 300.0
const HAZE_HIGH := 0.17
var high := 0.0
var _bottom := Color(0.25, 0.24, 0.22)
var _outside := {"mist": 0.0, "fog": 0.0, "thick": 0.0}


func _process(delta: float) -> void:
	super(delta)
	var w := Weather.find(get_tree())
	var want := 1.0 if w and w.in_room else 0.0
	var cam := get_viewport().get_camera_3d()
	var up := smoothstep(HAZE_FROM, HAZE_TO, cam.global_position.y) if cam else 0.0
	if shelter != want or absf(up - high) > 0.004:
		shelter = move_toward(shelter, want, delta / SHELTER_SEC)
		high = up
		_shelter()


## From the tower's upper floors (KI-094) the moon is this much brighter: down in the street the lamps and the dark between them are the night, up there the
## roofs and the streets between them are to be made out. It keeps out of the rooms then: it casts shadows.
const MOON_HIGH := 7.0
var _cloud := 0.0


func _moonlight(cloud := -1.0) -> void:
	if moon == null:
		return
	if cloud >= 0.0:
		_cloud = cloud
	moon.light_energy = 0.07 * night * lerpf(1.0, MOON_HIGH * (1.0 - 0.6 * _cloud), high)
	moon.light_volumetric_fog_energy = 1.0 / lerpf(1.0, MOON_HIGH, high)      # the mist before one's eyes stays as it was
	moon.shadow_enabled = high > 0.02
	moon.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY if high > 0.02 else DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY      # (its glow in the sky lit the haze before the hills)


func _shelter() -> void:
	_moonlight()
	var env := world_environment.environment if world_environment else null
	if env:
		env.volumetric_fog_density = _outside.mist * lerpf(1.0, MIST_INDOORS, shelter)
		if _sky:      # under the horizon, where the hills end: haze, not the dark of the ground
			_sky.ground_bottom_color = _bottom.lerp(_sky.sky_horizon_color, high)
		env.fog_density = _outside.fog * lerpf(1.0, 1.0 - 0.65 * _outside.thick, shelter) * lerpf(1.0, HAZE_HIGH, high)   # (still there in the street beyond the window)


func refresh_atmosphere() -> void:
	_apply_atmosphere()


func _apply_atmosphere() -> void:
	# The look per hour (D-091, VISUAL_POLISH_PLAN.md): a humid, hazy subtropical day; a golden dusk; a teal
	# city night (cool LED street lamps, warm interiors and lanterns, neon) after the user's references.
	# Ambient light comes from the sky, so shade takes the sky's colour instead of one flat grey-blue; the
	# graphics level then adds bounce light (SSIL, SDFGI) and volumetric haze (GraphicsQuality).
	var h := time_of_day
	_atmosphere_hour = h
	var s_alt := sin((h / 24.0 - 0.25) * TAU)                           # ~sun altitude, -1..1
	var day := clampf(s_alt * 1.6, 0.0, 1.0)                              # 0 night .. 1 midday
	var low_sun := clampf(1.0 - absf(s_alt) * 3.5, 0.0, 1.0)              # golden hour / twilight glow
	night = 1.0 - smoothstep(-0.2, 0.06, s_alt)
	# Weather (WP-131): cloud dims the sun and greys the sky; rain thickens the haze.
	var w := Weather.find(get_tree()) if is_inside_tree() else null
	var cloud := w.cloud if w else 0.0
	var wet_rain := w.rain if w else 0.0
	var fog_w := w.fog if w else 0.0      # WP-066: fog
	var wind_w := w.wind if w else 0.0    # WP-066: a storm
	if w and !w.changed.is_connected(_on_weather_changed):
		w.changed.connect(_on_weather_changed)
	lamps = 1.0 - smoothstep(-0.05, 0.2, s_alt)
	RenderingServer.global_shader_parameter_set("t101_night", night)
	night_factor_changed.emit(night)
	if sun:
		sun.light_color = Color(1.0, 0.96, 0.9).lerp(Color(1.0, 0.56, 0.3), low_sun)
		_light_sun()
		sun.shadow_enabled = day > 0.01
	if moon:
		moon.visible = night > 0.5
		moon.light_color = Color(0.62, 0.78, 1.0)
		_moonlight(cloud)
	if world_environment and world_environment.environment:
		var env := world_environment.environment
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
		# Shade: part sky, part a warm bounce colour by day (sunlit streets and walls), teal city glow at night.
		env.ambient_light_color = Color(0.62, 0.56, 0.48).lerp(Color(0.1, 0.21, 0.25), night)
		env.ambient_light_sky_contribution = lerpf(0.42, 0.45, night)   # less blue in the shade (WP-208)
		env.ambient_light_energy = lerpf(0.8, 0.85, night) * (1.0 + 0.22 * cloud * day * (1.0 - wind_w))   # (what the sun no longer gives)
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		env.tonemap_white = lerpf(1.0, 2.2, night)                        # room for neon highlights at night
		env.tonemap_exposure = lerpf(0.92, 1.3, night) * (1.0 - 0.3 * wind_w * (1.0 - night))   # a storm's dark day (WP-066)
		env.fog_enabled = true
		env.fog_light_color = Color(0.8, 0.82, 0.84).lerp(Color(0.95, 0.62, 0.48), low_sun * (1.0 - cloud)).lerp(Color(0.05, 0.13, 0.16), night)
		if cloud > 0.0:   # overcast: a grey day; at night low cloud lit teal by the city (reference 04)
			env.fog_light_color = env.fog_light_color.lerp(Color(0.62, 0.65, 0.67).lerp(Color(0.08, 0.17, 0.19), night), cloud * 0.6)
		env.fog_light_energy = 1.0
		env.fog_density = lerpf(0.0011, 0.0035, night) + 0.0012 * cloud + 0.004 * wet_rain + 0.022 * fog_w + 0.004 * wind_w   # humid haze; fog (WP-066)
		env.fog_aerial_perspective = 0.45
		env.fog_sky_affect = lerpf(0.2, 0.6, night)
		env.volumetric_fog_density = lerpf(0.004, 0.018, night) + 0.012 * wet_rain + 0.03 * fog_w
		env.volumetric_fog_albedo = Color(0.86, 0.88, 0.9).lerp(Color(0.62, 0.8, 0.86), night)
		env.volumetric_fog_emission = Color(0.012, 0.03, 0.036) * night
		env.volumetric_fog_emission_energy = 1.0
		env.volumetric_fog_anisotropy = lerpf(0.3, 0.65, night)          # halos round the lamps
		env.volumetric_fog_length = 90.0
		env.volumetric_fog_detail_spread = 2.0
		env.volumetric_fog_sky_affect = 0.25
		env.volumetric_fog_ambient_inject = lerpf(0.4, 0.15, night)
		env.glow_enabled = true
		env.glow_intensity = lerpf(0.25, 0.95, night)
		env.glow_bloom = lerpf(0.0, 0.06, night)
		env.glow_hdr_threshold = lerpf(1.2, 0.9, night)
		env.adjustment_enabled = true
		env.adjustment_contrast = lerpf(1.1, 1.06, night)
		env.adjustment_saturation = lerpf(1.04, 1.15, night)
		env.adjustment_brightness = 1.0
		var gq := get_node_or_null(^"/root/GraphicsQuality")
		if gq:
			gq.apply(env)
			if !gq.changed.is_connected(_on_quality_changed):
				gq.changed.connect(_on_quality_changed)
		# WP-072: underground (the MRT station) the sky's light and haze do not reach: 0 = street, 1 = below.
		# WP-074: inside the hospital (indoor_dim) the same, partly.
		var u := clampf(maxf(underground, indoor_dim), 0.0, 1.0)
		if u > 0.0:
			env.ambient_light_energy *= lerpf(1.0, 0.12, u)
			env.ambient_light_sky_contribution *= 1.0 - u
			env.ambient_light_color = env.ambient_light_color.lerp(Color(0.12, 0.11, 0.1), u)
			env.fog_density *= lerpf(1.0, 0.1, u)
			env.fog_light_color = env.fog_light_color.lerp(Color(0.015, 0.014, 0.013), u)
			env.fog_sky_affect *= 1.0 - u
			env.fog_aerial_perspective *= 1.0 - u
			env.volumetric_fog_density *= lerpf(1.0, 0.05, u)
			env.volumetric_fog_ambient_inject *= 1.0 - u
			env.volumetric_fog_sky_affect *= 1.0 - u
			env.volumetric_fog_emission = env.volumetric_fog_emission.lerp(Color.BLACK, u)
			env.tonemap_exposure = lerpf(env.tonemap_exposure, 1.25, u)
		_outside = {"mist": env.volumetric_fog_density, "fog": env.fog_density, "thick": clampf(maxf(wet_rain * 0.6, fog_w), 0.0, 1.0)}
		_shelter()
	if _sky:
		_sky.sky_top_color = Color(0.35, 0.51, 0.72).lerp(Color(0.36, 0.38, 0.62), low_sun).lerp(Color(0.015, 0.04, 0.09), night)
		_sky.sky_horizon_color = Color(0.76, 0.8, 0.84).lerp(Color(0.98, 0.6, 0.45), low_sun).lerp(Color(0.06, 0.17, 0.21), night)
		if cloud > 0.0:
			var grey_top := Color(0.5, 0.54, 0.58).lerp(Color(0.04, 0.09, 0.11), night)
			var grey_hor := Color(0.68, 0.7, 0.72).lerp(Color(0.09, 0.19, 0.21), night)
			_sky.sky_top_color = _sky.sky_top_color.lerp(grey_top, cloud * 0.85)
			_sky.sky_horizon_color = _sky.sky_horizon_color.lerp(grey_hor, cloud * 0.85)
		if wind_w > 0.0:   # a storm: a low, slate sky (WP-066)
			_sky.sky_top_color = _sky.sky_top_color.lerp(Color(0.2, 0.22, 0.25).lerp(Color(0.02, 0.03, 0.04), night), wind_w * 0.8)
			_sky.sky_horizon_color = _sky.sky_horizon_color.lerp(Color(0.36, 0.38, 0.4).lerp(Color(0.04, 0.07, 0.08), night), wind_w * 0.7)
		_sky.ground_horizon_color = _sky.sky_horizon_color
		_bottom = Color(0.25, 0.24, 0.22).lerp(Color(0.01, 0.015, 0.02), night)
		_sky.ground_bottom_color = _bottom.lerp(_sky.sky_horizon_color, high)
		_sky.sun_angle_max = 30.0
		_sky.sky_energy_multiplier = lerpf(1.0, 0.8, night)
	# Body: warm white-gold floodlighting; crown, parapet light lines and spire: the colour of the day.
	var day_colour := night_colour()
	var lit_on := 1.0   # the tower stays floodlit in the outbreak too (D-091)
	applied_lit_scale = outbreak_lit_scale if outbreak else 1.0
	applied_wash_energy = 1.4 * lit_on
	applied_crown_energy = lit_on
	RenderingServer.global_shader_parameter_set(&"t101_lit_scale", applied_lit_scale)
	RenderingServer.global_shader_parameter_set(&"t101_wash", Vector4(1.0, 0.82, 0.55, applied_wash_energy))
	RenderingServer.global_shader_parameter_set(&"t101_crown", Vector4(day_colour.r, day_colour.g, day_colour.b, applied_crown_energy))
	if facade_light_material:
		facade_light_material.emission = day_colour
		facade_light_material.emission_energy_multiplier = 4.0 * night * lit_on
	for key in ["emissive_warm", "emissive_cool"]:
		var m := T101Materials.get_material(key) as StandardMaterial3D
		if m:
			m.emission_energy_multiplier = lerpf(0.6, 3.0, night) * (0.6 if outbreak else 1.0)
	if night_light_root:
		for l in night_light_root.find_children("", "Light3D", true, false):
			(l as Light3D).visible = night > 0.3 and !outbreak
			(l as Light3D).light_energy = (l as Light3D).get_meta("base_energy", (l as Light3D).light_energy) * night


func _on_quality_changed(_level: StringName) -> void:
	_apply_atmosphere()


func _on_weather_changed() -> void:
	_apply_atmosphere()
