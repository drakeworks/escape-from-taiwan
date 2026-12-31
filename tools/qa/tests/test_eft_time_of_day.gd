extends "res://tools/qa/test_case.gd"
## WP-130: time of day in story mode and the lighting pass (D-091).
## - A new story runs one clock: it opens at 16:30, a day lasts 48 real minutes, and survival, stores and
##   time skips use the same rate.
## - At night: the sky lighting is the teal night look, street lamps and lamp heads are on, a share of the
##   district windows glow and the sign boards light up like light boxes; by day the lamps are off.
## - A saved hour comes back on load.
## - Graphics quality: Low switches off SSAO, SSIL, reflections and volumetric haze; Medium has them;
##   High adds SDFGI.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_time_%d" % OS.get_process_id()


func run() -> void:
	TaipeiRegion.story_clock = true
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting")
	var p := find_player() as EFTPlayer
	var needs := p.get_node("SurvivalNeeds")
	var rate := 24.0 / (TaipeiRegion.STORY_DAY_MINUTES * 60.0)
	var h0 : float = lighting.time_of_day
	await seconds(6.0)
	var moved : float = lighting.time_of_day - h0
	check(lighting.day_night_cycle and absf(h0 - TaipeiRegion.STORY_START_HOUR) < 0.1 and moved > 0.03 and moved < 0.12
		and is_equal_approx(needs.game_hours_per_second(), rate) and is_equal_approx(GameTime.hours_per_second(get_tree()), rate),
		"a new story opens at %.2f h on a running clock (%.3f h in 6 s; a day is %d real minutes for the sky, survival and stores alike)" % [h0, moved, int(TaipeiRegion.STORY_DAY_MINUTES)])

	# Day versus night.
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var dressing := xs.dressing
	var env : Environment = lighting.world_environment.environment
	lighting.set_time_of_day(11.0)
	await frames(3)
	var day_lamps : bool = dressing.lights.all(func(l): return !l.visible or l.light_energy == 0.0)
	var day_fog : float = env.volumetric_fog_density
	var day_glow := float(StreetKit.part_material().get_shader_parameter("lit"))   # what burns in the street parts: windows, lanterns (WP-208)
	lighting.set_time_of_day(21.5)
	await frames(3)
	var steady : Array = dressing.lights.filter(func(l): return !(l in dressing.flicker_lights))
	var lamps_on : bool = steady.all(func(l): return l.visible and l.light_energy > 5.0)
	var windows_lit := float(StreetKit.part_material().get_shader_parameter("lit")) > 0.9 and lit_windows(xs.street_kit.street) > 60
	var boards : bool = StreetKit._sign_mats.all(func(m: ShaderMaterial) -> bool: return float(m.get_shader_parameter("power")) > 2.0)
	check(day_lamps and day_glow == 0.0 and lighting.night > 0.9 and GameTime.is_night(get_tree()) and lamps_on and windows_lit and boards
		and env.ambient_light_source == Environment.AMBIENT_SOURCE_SKY and env.volumetric_fog_density > day_fog,
		"by day the lamps are off and the windows plain glass; at 21:30 %d LED street lamps are on, lit windows glow, signs light up and the haze thickens" % steady.size())

	# Save and load keep the hour.
	lighting.set_time_of_day(20.0)
	await frames(2)
	CogitoSceneManager.save_game(SLOT)
	await frames(5)
	lighting.set_time_of_day(9.0)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): return !is_instance_valid(lighting), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	lighting = get_tree().get_first_node_in_group(&"t101_lighting")
	# The clock keeps running while the load finishes (about 0.25 h in 30 s); not the new-game 16:30.
	check(lighting.time_of_day >= 19.95 and lighting.time_of_day < 20.6 and lighting.day_night_cycle,
		"a loaded game comes back at its saved hour (20:00; %.2f h once loaded) with the clock running" % lighting.time_of_day)

	# Graphics quality levels.
	env = lighting.world_environment.environment
	var gq := get_node("/root/GraphicsQuality")
	var before : StringName = gq.level
	gq.set_level(&"low", false)
	await frames(2)
	var low_ok : bool = !env.ssao_enabled and !env.ssil_enabled and !env.ssr_enabled and !env.volumetric_fog_enabled and !env.sdfgi_enabled
	gq.set_level(&"medium", false)
	await frames(2)
	var med_ok : bool = env.ssao_enabled and !env.ssil_enabled and !env.ssr_enabled and env.volumetric_fog_enabled and !env.sdfgi_enabled
	gq.set_level(&"high", false)
	await frames(2)
	var high_ok : bool = env.ssao_enabled and env.ssil_enabled and env.ssr_enabled and env.volumetric_fog_enabled and !env.sdfgi_enabled
	gq.set_level(&"ultra", false)
	await frames(2)
	high_ok = high_ok and env.ssao_enabled and env.ssil_enabled and env.ssr_enabled and env.sdfgi_enabled and env.volumetric_fog_enabled
	gq.set_level(before, false)
	check(low_ok and med_ok and high_ok, "graphics quality: Low has none of the costly effects, Medium AO and haze, High bounce light and reflections too, Ultra SDFGI")
	CogitoSceneManager.delete_save_slot(SLOT)
	TaipeiRegion.story_clock = false


## Windows of [param street] with a light behind them after dark.
func lit_windows(street: StreetKit) -> int:
	var n := 0
	for name : String in ["win_a", "win_b", "win_c", "win_d", "win_small", "win_strip", "win_strip_b", "door_balcony"]:
		n += (street.parts.get(name, []) as Array).filter(func(p: Array) -> bool: return (p[1] as Color).a > 3.5).size()
	return n
