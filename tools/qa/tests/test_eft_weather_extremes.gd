extends "res://tools/qa/test_case.gd"
## WP-066 (D-190): fog and storms (Weather.State.FOG, STORM).
## - Fog: a thick haze (the lighting's fog far denser than clear weather's); infected sight 0.55 of clear; sounds as
##   in clear weather.
## - A storm: full rain driven slantwise by the wind; quiet sounds carry 0.45 as far, gunshots 0.8; sight shortened.
## - The chain over 2000 blocks: fog only in blocks starting 20:00-08:00, storms rare (1-12%) and lasting more than a
##   block on average, never straight from clear weather.
## - Fog and wind are saved and come back.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	TaipeiRegion.story_clock = true
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting")
	var w := Weather.find(get_tree())
	var env : Environment = lighting.world_environment.environment
	lighting.set_time_of_day(11.0)
	w.set_state(Weather.State.CLEAR, true, 0.0, 8.0)
	await frames(3)
	var clear_fog := env.fog_density
	var step := Weather.noise_factor(get_tree(), NoiseEvent.Type.FOOTSTEP)

	# Fog.
	w.set_state(Weather.State.FOG, true, 0.0, 8.0)
	await frames(3)
	var fog_density := env.fog_density
	var fog_sight := Weather.sight_factor(get_tree())
	var fog_step := Weather.noise_factor(get_tree(), NoiseEvent.Type.FOOTSTEP)
	check(w.fog > 0.99 and fog_density > clear_fog + 0.015 and absf(fog_sight - 0.55) < 0.01 and is_equal_approx(fog_step, 1.0) and is_equal_approx(step, 1.0),
		"fog: haze %.4f (clear %.4f), infected sight x%.2f, footsteps x%.2f" % [fog_density, clear_fog, fog_sight, fog_step])

	# A storm.
	w.set_state(Weather.State.STORM, true, 1.0, 8.0)
	await frames(3)
	var pm := w.rain_particles.process_material as ParticleProcessMaterial
	var s_step := Weather.noise_factor(get_tree(), NoiseEvent.Type.FOOTSTEP)
	var s_shot := Weather.noise_factor(get_tree(), NoiseEvent.Type.GUNSHOT)
	var s_sight := Weather.sight_factor(get_tree())
	check(w.rain > 0.99 and w.wind > 0.99 and w.rain_particles.emitting and pm.direction.x > 0.5 and absf(s_step - 0.45) < 0.01
		and absf(s_shot - 0.8) < 0.01 and s_sight < 0.65 and s_sight >= Weather.MIN_SIGHT,
		"a storm: rain slanted (%.2f), footsteps x%.2f, gunshots x%.2f, sight x%.2f" % [pm.direction.x, s_step, s_shot, s_sight])

	# The chain.
	var chain := Weather.new()
	chain.opening = false
	chain.seed_value = 777
	chain._rng.seed = 777
	var counts := [0, 0, 0, 0, 0]
	var fog_by_day := 0
	var storm_from_clear := 0
	var storm_runs := 0
	var prev := Weather.State.OVERCAST
	for k in 2000:
		var start := fmod(k * Weather.BLOCK_HOURS, 24.0)
		chain.advance(Weather.BLOCK_HOURS, fmod(start + Weather.BLOCK_HOURS, 24.0))
		var st : int = chain.state
		counts[st] += 1
		if st == Weather.State.FOG and prev != Weather.State.FOG and k > 0 and !RadioSchedule.in_hours(Weather.FOG_HOURS, fmod(start + Weather.BLOCK_HOURS, 24.0)):   # a block is picked as the hours reach it
			fog_by_day += 1
		if st == Weather.State.STORM and prev != Weather.State.STORM:
			storm_runs += 1
			if prev == Weather.State.CLEAR:
				storm_from_clear += 1
		prev = st
	chain.free()
	var storm_share := float(counts[4]) / 2000.0
	var storm_len := float(counts[4]) / maxf(1.0, storm_runs)
	check(counts[3] > 20 and fog_by_day == 0 and storm_share > 0.01 and storm_share < 0.12 and storm_len > 1.3 and storm_from_clear == 0,
		"over 2000 blocks: %s (clear, overcast, rain, fog, storm); fog formed by day %d times; storms %.1f%%, %.1f blocks long; from clear %d" % [counts, fog_by_day, storm_share * 100.0, storm_len, storm_from_clear])

	# Saved.
	w.set_state(Weather.State.FOG, true, 0.0, 8.0)
	var data : Dictionary = w.get_save_data()
	w.set_state(Weather.State.CLEAR, true, 0.0, 8.0)
	w.apply_save_data(data)
	check(w.state == Weather.State.FOG and w.fog > 0.99 and is_equal_approx(w.wind, 0.0) and data.has("fog") and data.has("wind"),
		"fog and wind saved and loaded back")
	TaipeiRegion.story_clock = false
