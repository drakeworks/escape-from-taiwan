extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## WP-215: whoever a story puts somewhere stands on the ground there: not on a chair that was already in that place (Mr. Yeh at his window, 0258: the chair
## for watching the ferry stood where he does, and pushed him up on its seat), not in a wall, not fallen through a floor. Every region, the side stories
## step by step.

## region -> [an hour, what has happened by then] ...
const STEPS := {
	"taipei/taipei_region": [[12.0, ["a1_prologue_done", "a1_home", "a1_rules_heard", "a1_fever_done", "a1_morning_done", "a1_kao", "a1_hui_met", "a1_hui_home", "a1_kao_word", "a1_kao_pills_done", "a1_done", "a1_stool_seen"]],
		[12.0, ["a2_daan_done", "a2_studio_met", "a2_studio_done", "side_order_met"]], [16.0, ["a2_market_done", "a2_maya_joined", "a2_hospital_done", "a2_jun_alive", "a2_jun_told", "a2_lab_done"]],
		[20.5, ["a3_crossed", "side_cat_done"]], [10.0, ["a3_done"]], [10.0, ["side_vote_met", "side_screens_met", "side_tofu_met"]], [20.0, ["side_vote_lamp"]],
		[20.5, ["side_vote_done", "side_vote_kao", "side_dice_seen", "side_dice_done", "side_dice_honest"]]],
	"new_taipei/new_taipei_landing": [[12.0, ["a1_done", "a2_done", "a3_crossed", "a3_gate_open", "a3_rested", "a3_temple_in", "done:a3_temple"]], [12.0, ["side_class_met", "side_class_gate"]], [16.0, ["a3_industrial_done", "side_song_met", "side_song_bao"]],
		[12.0, ["side_class_done"]]],
	"tamsui/tamsui_region": [[18.6, ["a1_done", "a2_done", "a3_tamsui_done"]], [18.6, ["side_agei_met", "side_agei_open", "side_agei_up"]], [12.0, ["side_agei_told", "side_agei_done"]], [17.8, []], [21.0, ["side_tickets_met"]],
		[21.0, ["side_tickets_light", "side_tickets_boat", "side_tickets_met_groom", "side_tickets_done"]]],
	"keelung/keelung_region": [[12.0, ["a1_done", "a2_done", "a3_tamsui_done", "a3_authority_done"]], [21.5, ["a3_fei_met", "side_table_met"]], [12.0, ["side_ferry_met", "side_ferry_key", "side_ferry_open", "side_ferry_name", "side_ferry_told", "side_ferry_done"]], [12.0, ["side_table_done"]]],
	"songshan/songshan_region": [[19.0, ["a1_done", "a2_done", "a3_done", "a4_hao_found"], LinHouse.LANE], [19.0, ["side_rice_home"]], [19.0, ["side_rice_empty", "side_rice_meals"]], [19.0, ["side_rice_done"]]],
}


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	var mm := get_node("/root/MissionManager")
	for r : String in STEPS:
		CogitoSceneManager.start_new_game("res://game/world/regions/%s.tscn" % r)
		await seconds(1.0)
		await wait_until(func(): return StoryKit.player(get_tree()) != null and PopulationManager.find(get_tree()) != null, 120.0)
		await wait_until(func(): return SmallScenes.find(get_tree()) != null and SmallScenes.find(get_tree()).stories != null, 60.0)
		await frames(60)
		PopulationManager.find(get_tree()).kill_all()
		var bad := {}
		var seen := {}
		var most := 0.0
		for step : Array in STEPS[r]:
			for l in get_tree().get_nodes_in_group(&"environment_controller"):
				l.set_time_of_day(step[0])
			for f : String in step[1]:
				if f.begins_with("done:"):
					mm.complete(StringName(f.substr(5)), true)
				else:
					mm.set_flag(f, true)
			if step.size() > 2 and step[2] is Rect2:
				StoryKit.player(get_tree()).global_position = Vector3((step[2] as Rect2).get_center().x, 1.2, (step[2] as Rect2).get_center().y)
			if r.begins_with("taipei"):
				_home()
			await frames(10)
			var s := SmallScenes.find(get_tree())
			for c in s.stories.stories:
				c.sync()
			await seconds(1.6)
			for e in EntityRegistry.get_entities(&"survivor"):
				var v := e as Survivor
				if v == null or !is_instance_valid(v) or !v.is_inside_tree() or v.is_dead or !v.has_meta(&"put_at"):
					continue
				var at : Vector3 = v.get_meta(&"put_at")
				var off := v.global_position - at
				if v.mode == &"Follow" or v.get_parent() != v.owner and v.get_parent() is AnimatableBody3D or Vector2(off.x, off.z).length() > 0.7:
					continue   # (he has gone somewhere since)
				seen[v.name] = true
				most = maxf(most, absf(off.y))
				if off.y > 0.16 or off.y < -0.45:
					bad["%s at %s o'clock" % [v.name, step[0]]] = "%.2f m %s his place %s" % [absf(off.y), "over" if off.y > 0.0 else "under", at.snapped(Vector3.ONE * 0.01)]
		check(seen.size() > 0 and bad.is_empty(), "%s: %d people stand where they were put (at most %.2f m off; %s): %s" % [r.get_file(), seen.size(), most, bad, seen.keys()])
	Damageable.god_mode = false
	StorySequence.fast = false


## The people of the flat and the lobby, as after a load.
func _home() -> void:
	var a1 := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	a1._find_world()
	a1._place_kao()
	a1._place_people()
	a1._update_kao()
	for a2 in get_tree().get_nodes_in_group(&"act2_director"):
		a2._place_maya()
