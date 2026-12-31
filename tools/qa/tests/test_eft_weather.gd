extends "res://tools/qa/test_case.gd"
## WP-131: weather and wet streets (D-092).
## - A new story opens overcast; the scripted first evening rains from 19:30; the streets get wet: asphalt
##   and paving lose their roughness and darken, puddles appear, rain falls round the camera, the haze
##   thickens.
## - Rain masks quiet noises (footsteps carry 30% less far; gunshots do not) and shortens infected sight.
## - After the rain the streets dry over a few hours.
## - The weather and the wetness are saved and come back on load.
## - The chain over many blocks gives clear, overcast and rain, with rain in a plausible share (fog and storms:
##   test_eft_weather_extremes, WP-066).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_weather_%d" % OS.get_process_id()
const ASPHALT := "res://taipei101/materials/asphalt.tres"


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
	var w := Weather.find(get_tree())
	var asphalt := load(ASPHALT) as StandardMaterial3D
	var dry_rough := asphalt.roughness
	var env : Environment = lighting.world_environment.environment
	var clear_fog := env.fog_density
	check(w != null and w.running and w.state == Weather.State.OVERCAST and w.cloud > 0.5 and w.rain == 0.0 and w.wetness == 0.0 and dry_rough > 0.7,
		"a new story opens overcast and dry (cloud %.2f)" % (w.cloud if w else -1.0))

	# The scripted first evening: rain from 19:30 (time jumps, as sleeping makes them).
	for h in [18.5, 19.6, 20.2, 21.0]:
		lighting.set_time_of_day(h)
		await frames(3)
	var p := find_player()
	var cam := p.get_viewport().get_camera_3d()
	var follows : bool = w.rain_particles.global_position.distance_to(cam.global_position + Vector3(0, 14, 0)) < 0.5
	check(w.state == Weather.State.RAIN and w.rain > 0.95 and w.wetness > 0.8 and asphalt.roughness < 0.25 and w.rain_particles.emitting
		and w.rain_particles.amount_ratio > 0.9 and follows and w.get_node("Puddles").visible and env.fog_density > clear_fog,
		"by 21:00 it pours (rain %.2f): wet asphalt (roughness %.2f), puddles, rain round the camera, thicker haze" % [w.rain, asphalt.roughness])

	# KI-066: the mist stays outside.
	var street : bool = !w.in_room
	var mist := env.volumetric_fog_density
	var was := p.global_position
	p.global_position = SafehouseInterior.START + Vector3(-3.0, 0, 2.6)      # from the balcony into his flat
	await wait_until(func(): return lighting.shelter >= 1.0, 6.0)
	var inside_mist := env.volumetric_fog_density
	p.global_position = was
	await wait_until(func(): return lighting.shelter <= 0.0, 6.0)
	check(street and inside_mist < mist * 0.2 and absf(env.volumetric_fog_density - mist) < 0.002,
		"in his flat the rain's mist is gone (%.4f, in the street %.4f), and back outside it is back" % [inside_mist, mist])

	# Rain masks quiet noises and shortens sight.
	var radii := {}
	var cb := func(e: NoiseEvent): radii[e.type] = e.radius
	NoiseSystem.noise_emitted.connect(cb)
	NoiseSystem.emit_noise(p.global_position, 10.0, 0.4, NoiseEvent.Type.FOOTSTEP, p)
	NoiseSystem.emit_noise(p.global_position, 40.0, 1.0, NoiseEvent.Type.GUNSHOT, p)
	NoiseSystem.noise_emitted.disconnect(cb)
	check(is_equal_approx(radii.get(NoiseEvent.Type.FOOTSTEP, 0.0), 10.0 * (1.0 - Weather.NOISE_MASK * w.rain)) and is_equal_approx(radii.get(NoiseEvent.Type.GUNSHOT, 0.0), 40.0)
		and Weather.sight_factor(get_tree()) < 0.85,
		"in the rain a footstep carries %.1f m instead of 10, a gunshot its full 40 m; infected see %d%% as far" % [radii.get(NoiseEvent.Type.FOOTSTEP, 0.0), int(Weather.sight_factor(get_tree()) * 100)])

	# Saved and loaded.
	CogitoSceneManager.save_game(SLOT)
	await frames(5)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): return !is_instance_valid(w), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	w = Weather.find(get_tree())
	lighting = get_tree().get_first_node_in_group(&"t101_lighting")
	check(w != null and w.state == Weather.State.RAIN and w.wetness > 0.8 and asphalt.roughness < 0.25,
		"after loading it is still raining on wet streets (wetness %.2f)" % (w.wetness if w else -1.0))

	# Drying: clear skies for a few hours.
	w.set_state(Weather.State.CLEAR, false, -1.0, 8.0)   # held, so the chain cannot bring rain back
	for h in [22.0, 23.5, 1.0, 2.5, 4.0]:
		lighting.set_time_of_day(h)
		await frames(3)
	check(w.rain == 0.0 and w.wetness < 0.15 and asphalt.roughness > dry_rough - 0.15 and !w.get_node("Puddles").visible and !w.rain_particles.emitting,
		"after the rain stops the streets dry over a few hours (wetness %.2f at 04:00)" % w.wetness)

	# The sun keeps to the weather while the clock runs (until WP-219 it was a clear day's sun but for one frame in 2.4 s).
	lighting.set_time_of_day(12.0)
	await frames(3)
	w.set_state(Weather.State.RAIN, true, -1.0, 4.0)
	await frames(3)
	var low := 9.0
	var high := 0.0
	for k in 60:
		await frames(1)
		low = minf(low, lighting.sun.light_energy)
		high = maxf(high, lighting.sun.light_energy)
	check(lighting.day_night_cycle and high < 0.2 and high - low < 0.01, "a rainy noon stays a rainy noon while the clock runs (sun %.3f to %.3f)" % [low, high])

	# The chain.
	var chain := Weather.new()
	chain.opening = false
	chain.seed_value = 4242
	chain._rng.seed = 4242
	var counts := [0, 0, 0, 0, 0]   # clear, overcast, rain, fog, storm (WP-066: test_eft_weather_extremes)
	for k in 300:
		chain.advance(Weather.BLOCK_HOURS, fmod(k * Weather.BLOCK_HOURS, 24.0))
		counts[chain.state] += 1
	chain.free()
	var rain_share : float = float(counts[2]) / 300.0
	check(counts.slice(0, 3).all(func(c): return c > 20) and rain_share > 0.12 and rain_share < 0.45,
		"over 300 blocks the chain gives clear %d, overcast %d, rain %d (fog %d, storm %d)" % counts)
	CogitoSceneManager.delete_save_slot(SLOT)
	TaipeiRegion.story_clock = false
