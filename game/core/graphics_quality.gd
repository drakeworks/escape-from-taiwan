extends Node
## Graphics quality (WP-130, D-091; four levels since WP-239, D-308): one setting, Low / Medium / High / Ultra, that decides which costly effects run.
## The lighting controller sets the look (colours, fog amounts) every time the hour changes and then calls
## [method apply] so the level decides what is switched on. Saved in the options file (user://options.cfg).
## - Low: screen-space AO, indirect light (SSIL), reflections and volumetric fog off; 2K sun shadows.
## - Medium (default): SSAO (quick), volumetric fog (coarse), 4K sun shadows.
## - High: Medium plus SSIL (half resolution), screen-space reflections, light through the skin. (This was Medium until 0268: on an M1 it cost
##   5 ms a frame more, and side by side the pictures hardly differ.)
## - Ultra: High plus SDFGI (bounce light from the whole scene), finer volumetric fog, soft shadows.
## Target (D-017): a GTX 1660 / RX 580 at 1080p, 60 fps on Medium. Measured on an M1 with tools/qa/perf/frame_times.gd (KI-004).

signal changed(level: StringName)

const LEVELS : Array[StringName] = [&"low", &"medium", &"high", &"ultra"]
const CONFIG_KEY := "graphics_quality"

var level : StringName = &"medium"


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(OptionsConstants.config_file_name) == OK:
		var saved := StringName(str(cfg.get_value(OptionsConstants.section_name, CONFIG_KEY, "medium")))
		if saved in LEVELS:
			level = saved
	_apply_viewport()


## Changes the level, applies it everywhere and (unless [param save] is false) saves it.
func set_level(new_level: StringName, save := true) -> void:
	if !(new_level in LEVELS):
		return
	level = new_level
	if save:
		OptionsConstants.store({CONFIG_KEY: String(level)})
	_apply_viewport()
	RangeFade.apply_all(get_tree(), index() >= 2)   # WP-190: draw-distance fades on High and Ultra only
	changed.emit(level)


func index() -> int:
	return LEVELS.find(level)


## Switches the effects in [param env] for the current level. Called by the lighting after it sets the look.
func apply(env: Environment) -> void:
	if env == null:
		return
	var low := level == &"low"
	var high := index() >= 2
	var ultra := level == &"ultra"
	env.ssao_enabled = !low
	env.ssil_enabled = high
	env.ssr_enabled = high
	env.sdfgi_enabled = ultra
	if ultra:
		env.sdfgi_use_occlusion = true
		env.sdfgi_cascades = 4
		env.sdfgi_min_cell_size = 0.2
		env.sdfgi_energy = 1.0
	env.volumetric_fog_enabled = !low and env.volumetric_fog_density > 0.0


func _apply_viewport() -> void:
	var low := level == &"low"
	var high := index() >= 2
	var ultra := level == &"ultra"
	RenderingServer.directional_shadow_atlas_set_size(2048 if low else 4096, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(
		RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if ultra else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	RenderingServer.sub_surface_scattering_set_quality(RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_DISABLED if !high else (RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_MEDIUM if ultra else RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_LOW))   # skin (WP-220)
	RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_MEDIUM if high else RenderingServer.ENV_SSAO_QUALITY_LOW, true, 0.5, 2, 50.0, 300.0)
	RenderingServer.environment_set_ssil_quality(RenderingServer.ENV_SSIL_QUALITY_MEDIUM if ultra else RenderingServer.ENV_SSIL_QUALITY_LOW, !ultra, 0.5, 4, 50.0, 300.0)
	RenderingServer.environment_set_volumetric_fog_volume_size(64 if ultra else 48, 96 if ultra else 64)
	RenderingServer.environment_set_sdfgi_ray_count(RenderingServer.ENV_SDFGI_RAY_COUNT_32)
