extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 5400
## WP-233: every chapter of the test menu begins: the world comes up, Zhen is alive and on his feet, the mission it is named for is under way (or waits for its first step) and
## nothing of the player's own saves has changed.     CHAPTERS=a1_raid,a2_daan: only these.

func run() -> void:
	PopulationManager.default_auto_spawn = false
	# As in the game (the runner turns these off for the other tests).
	XinyiSouth.auto_start_missions = true
	FamiWayPrologue.auto_run = true
	Act1Director.auto_run = true
	Act2Director.auto_run = true
	SmallScenes.auto_run = true
	KaoAlong.auto_run = true
	Act3Director.auto_run = true
	Act3Tamsui.auto_run = true
	Act3Keelung.auto_run = true
	Act4Songshan.auto_run = true
	TaipeiRegion.story_clock = true
	var own := _own()
	var only := OS.get_environment("CHAPTERS")
	for a : Array in StoryChapters.ACTS:
		for m : Array in a[1]:
			var id : String = m[0]
			if id == "new" or (only != "" and !(id in only.split(","))):
				continue
			if !StoryChapters.has(id):
				check(false, "%s has a beginning" % id)
				continue
			var said := StoryChapters.begin(get_tree(), id)
			await frames(10)
			var t := 0.0
			while (CogitoSceneManager.is_loading or find_player() == null) and t < 120.0:
				await get_tree().create_timer(0.25, true, false, true).timeout
				t += 0.25
			await frames(60)
			var p := find_player() as EFTPlayer
			if p == null:
				check(false, "%s: %s, but no player after %d s" % [id, said, t])
				continue
			var y0 := p.global_position.y
			for i in 600:                 # (in the tower his floor is built first)
				if p.is_on_floor():
					break
				await get_tree().physics_frame
			var st := int(MissionManager.status(StringName(id)))
			var ok := !p.is_dead and p.is_on_floor() and absf(p.global_position.y - y0) < 2.0 and MissionManager.is_active(StringName(id))
			check(ok, "%s: in %s at %s (%.1f before), on the floor %s, health %d, active %s (%d)" % [id, get_tree().current_scene.name, p.global_position.snapped(Vector3.ONE * 0.1), y0, p.is_on_floor(), p.damageable.health.value_current, MissionManager.is_active(StringName(id)), st])
	check(_own() == own, "the player's own saves are as they were")


func _own() -> Array:
	var out := []
	var d := DirAccess.open("user://")
	if d:
		for f in d.get_files():
			if f.begins_with("COGITO_") and !f.contains("_test") and !f.contains("_temp"):      # (temp: the game at play)
				out.append([f, FileAccess.get_md5("user://" + f)])
	return out
