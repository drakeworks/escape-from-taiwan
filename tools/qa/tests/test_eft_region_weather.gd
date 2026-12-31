extends "res://tools/qa/test_case.gd"
## WP-093 stage 4 (D-182): the story clock and the weather in every region (RegionWeather).
## - In story mode New Taipei, Tamsui, Keelung and Songshan each have a Weather with puddles on their own roads,
##   and their lighting runs on the story clock (48-minute days), as Taipei's does; in free roam, none.
## - Rain in Keelung: rain round the camera, wet asphalt (the shared material), puddles, a dimmer sun and thicker
##   haze from the lighting, rain masking quiet noises.
## - The clock runs: time moves on in Keelung.
## - A journey carries the weather with the clock: Keelung in the rain at 20:00 -> Tamsui arrives at 20:00, raining
##   and wet.

const ASPHALT := "res://taipei101/materials/asphalt.tres"
const REGIONS := [&"new_taipei", &"tamsui", &"keelung", &"songshan"]
var SLOT := "qa_eft_rw_%d" % OS.get_process_id()


func _load(id: StringName) -> Node:
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(id)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	CogitoSceneManager.start_new_game(def.scene_path)
	var arrived := func() -> bool:
		var cs := get_tree().current_scene
		return cs != null and cs.get_instance_id() != before and cs.scene_file_path == def.scene_path and find_player() != null
	await wait_until(arrived, 120.0)
	await frames(10)
	return get_tree().current_scene


func run() -> void:
	TaipeiRegion.story_clock = true
	EFTSave.autosave_on_region_change = false
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)

	# Free roam: no weather.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	await _load(&"keelung")
	var free_none := Weather.find(get_tree()) == null

	GameMode.set_mode(GameMode.Mode.STORY)
	var bad := []
	for id in REGIONS:
		await _load(id)
		var w := Weather.find(get_tree())
		var lighting := get_tree().get_first_node_in_group(&"t101_lighting")
		var pud := w.get_node_or_null("Puddles") as MultiMeshInstance3D if w else null
		var ok : bool = w != null and w.running and pud != null and pud.multimesh.instance_count >= 10 and lighting != null
		if !ok or !bool(lighting.get("day_night_cycle")) or !is_equal_approx(float(lighting.get("day_length_minutes")), TaipeiRegion.STORY_DAY_MINUTES):
			bad.append(id)
	check(free_none and bad.is_empty(), "story mode: all four regions have weather, puddles on their roads and the story clock (%s); free roam has none" % [bad])

	# Rain in Keelung.
	await _load(&"keelung")
	var w := Weather.find(get_tree())
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting")
	var env : Environment = lighting.world_environment.environment
	var asphalt := load(ASPHALT) as StandardMaterial3D
	lighting.day_night_cycle = false
	lighting.set_time_of_day(12.0)
	w.set_state(Weather.State.CLEAR, true, 0.0)
	await frames(3)
	lighting.set_time_of_day(12.05)
	await frames(3)
	var dry_rough := asphalt.roughness
	var clear_sun : float = lighting.sun.light_energy
	var clear_fog := env.fog_density
	w.set_state(Weather.State.RAIN, true, 1.0, 6.0)
	lighting.set_time_of_day(12.1)
	await frames(3)
	var cam := get_viewport().get_camera_3d()
	var follows : bool = w.rain_particles.global_position.distance_to(cam.global_position + Vector3(0, 14, 0)) < 0.5
	check(w.rain > 0.95 and w.rain_particles.emitting and follows and asphalt.roughness < dry_rough - 0.3 and w.get_node("Puddles").visible
		and lighting.sun.light_energy < clear_sun * 0.5 and env.fog_density > clear_fog and Weather.noise_factor(get_tree(), NoiseEvent.Type.FOOTSTEP) < 1.0,
		"rain in Keelung: rain round the camera, wet asphalt (roughness %.2f -> %.2f), puddles, the sun dimmed (%.2f -> %.2f), thicker haze, quiet noises masked"
		% [dry_rough, asphalt.roughness, clear_sun, lighting.sun.light_energy])

	# The clock runs.
	lighting.day_night_cycle = true
	lighting.set_time_of_day(10.0)
	await seconds(3.0)
	var moved : float = float(lighting.time_of_day) - 10.0
	check(moved > 0.01 and moved < 0.2, "Keelung's clock runs on the story clock (%.3f h in 3 s)" % moved)

	# A journey carries the weather with the clock.
	lighting.set_time_of_day(20.0)
	await frames(3)   # the weather catches up with the jump first (a jump forward is time passing)
	w.set_state(Weather.State.RAIN, true, 1.0, 6.0)
	await frames(2)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	get_node("/root/RegionManager").travel_to(&"tamsui")
	var arrived := func() -> bool:
		var cs := get_tree().current_scene
		return cs != null and cs.get_instance_id() != before and cs.scene_file_path.contains("tamsui") and find_player() != null
	await wait_until(arrived, 120.0)
	await frames(15)
	var tw := Weather.find(get_tree())
	var tl := get_tree().get_first_node_in_group(&"t101_lighting")
	var hour : float = float(tl.get("time_of_day")) if tl else -1.0
	check(tw != null and tw != w and tw.state == Weather.State.RAIN and tw.wetness > 0.9 and absf(hour - 20.0) < 0.3 and asphalt.roughness < dry_rough - 0.3,
		"Keelung in the rain at 20:00, then Tamsui: arrives at %.2f, raining (%s), wet (%.2f)" % [hour, tw.state if tw else -1, tw.wetness if tw else -1.0])
	TaipeiRegion.story_clock = false
	CogitoSceneManager.delete_save_slot(SLOT)
