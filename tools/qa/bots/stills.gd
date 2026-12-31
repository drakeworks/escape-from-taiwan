extends "res://tools/qa/bots/campaign_bot.gd"
## QA_TIMEOUT: 20000
## WP-197: stills for a reviewer, drawn from the saves the campaign's bots left at the start of each mission
## (bot_at_<mission>, run in the same data folder, with a renderer). For each: what the player sees a few seconds in,
## turned to the objective's marker, and the place the marker stands from a few steps off. Into STILLS_OUT;
## STILLS=<mission,...> for some.


## Drawn only for the picture: the software renderer takes a second or more a frame, and the waiting needs none.
func _shot(out: String, name_: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in (int(OS.get_environment("STILL_FRAMES")) if OS.get_environment("STILL_FRAMES") != "" else 6):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out.path_join(name_ + ".jpg"), 0.85)
	RenderingServer.render_loop_enabled = false


func run() -> void:
	boot("bot_stills")
	CogitoSceneManager.saving_enabled = true
	var out := OS.get_environment("STILLS_OUT")
	if out == "":
		out = "/tmp/stills"
	DirAccess.make_dir_recursive_absolute(out)
	var only := OS.get_environment("STILLS").split(",", false)
	var ids : Array = []
	for f in DirAccess.get_files_at("user://"):
		if f.begins_with("COGITO_player_state_bot_at_") and f.ends_with(".res"):
			var id := f.trim_prefix("COGITO_player_state_bot_at_").trim_suffix(".res")
			if only.is_empty() or only.has(id):
				ids.append(id)
	ids.sort()
	var n := 0
	RenderingServer.render_loop_enabled = false
	for id in ids:
		blocked = false
		if FileAccess.file_exists(out.path_join(id + "_1.jpg")):
			continue
		var st := CogitoPlayerState.load_from_slot("bot_at_" + id)
		if st == null:
			continue
		var old := _scene_id()
		CogitoSceneManager.load_game("bot_at_" + id)
		if !await arrived(st.player_current_scene, old):
			continue
		mm.tracked = StringName(id) if mm.is_active(StringName(id)) else mm.tracked
		await seconds(5.0)
		refresh()
		var cur : MissionObjective = mm.current_objective(mm.tracked) if mm.tracked != &"" else null
		var at : Node3D = ObjectivePlaces.find(get_tree(), cur.marker_key()) if cur else null
		if at:
			_look(at.global_position + Vector3(0, 1.0, 0))
		await seconds(0.5)
		await _shot(out, id + "_1")
		at = ObjectivePlaces.find(get_tree(), cur.marker_key()) if cur else null   # (the story may have moved it)
		if at:
			var spot := at.global_position
			await go(spot, 3.5)
			await seconds(2.0)
			at = ObjectivePlaces.find(get_tree(), cur.marker_key())
			_look(spot + Vector3(0, 1.0, 0) if at == null else at.global_position + Vector3(0, 1.0, 0))
			await seconds(0.3)
			await _shot(out, id + "_2")
		n += 1
		print("BOT STILL ", id, " ", cur.text if cur else "no objective", " at ", at.global_position if is_instance_valid(at) and at else "no marker")
	RenderingServer.render_loop_enabled = true
	check(n > 0 or !ids.is_empty(), "%d missions' stills in %s" % [n, out])
