class_name SmokeTest
extends RefCounted
## WP-099 (D-174): the smoke run of a build. `<game> --headless -- --smoke-test` (the main menu starts it): loads what a
## player's first minutes and the data files need, prints one SMOKE line per step and quits with 0 if all passed, 1
## if not. tools/build/build.py runs it on the Linux build it exports. It proves the build's pack holds what the game
## reads at runtime (scenes, the json and csv data, the licence texts), not that it plays well.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


static func run(tree: SceneTree) -> void:
	var fails := 0
	var t0 := Time.get_ticks_msec()
	print("SMOKE start: Escape from Taiwan v%s, export %s, %s" % [ProjectSettings.get_setting("application/config/version", "?"), OS.has_feature("template"), OS.get_name()])
	# Data files read with FileAccess: they must be in the pack (export include filter).
	var reg := AssetRegister.load_register()
	var credits := AssetRegister.credits_text(false, false)
	fails += _step(reg.has("assets") and credits.contains("SIL OPEN FONT LICENSE"), "the asset register and the licence texts (credits %d characters)" % credits.length())
	var data := ["res://game/world/regions/taipei/xinyi_south/signage.json", "res://game/systems/travel/travel_signage.json", "res://taipei101/data/office_floors.json",
		"res://game/audio/voice/voice_lines.csv", "res://assets/licenses.json", "res://assets/Fonts/Montserrat/OFL.txt"]
	var missing := data.filter(func(f): return !FileAccess.file_exists(f) or FileAccess.get_file_as_string(f).length() == 0)
	fails += _step(missing.is_empty(), "data files read at runtime (%d checked; missing %s)" % [data.size(), missing])
	fails += _step(VoiceLibrary.manifest().size() > 100, "the voice manifest (%d lines)" % VoiceLibrary.manifest().size())
	fails += _step(tree.root.get_node("MissionManager").definitions.size() >= 30 and tree.root.get_node("Routes").definitions.size() == 5,
		"missions (%d) and routes from their folders" % tree.root.get_node("MissionManager").definitions.size())
	fails += _step(tree.root.get_node("ItemDatabase")._items.size() > 50, "items (%d)" % tree.root.get_node("ItemDatabase")._items.size())
	if ProjectSettings.get_setting("escape_from_taiwan/debug/enabled", true):
		var none := []
		for a : Array in StoryChapters.ACTS:
			for m : Array in a[1]:
				if !StoryChapters.has(m[0]):
					none.append(m[0])
		fails += _step(none.is_empty(), "the test menu's chapters (%d; missing %s)" % [StoryChapters.ids().size(), none])
	# A new game in Taipei: the region, Xinyi South (its signage json) and the player.
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(TAIPEI)
	var waited := 0.0
	while waited < 120.0 and (tree.current_scene == null or tree.current_scene.scene_file_path != TAIPEI or tree.get_first_node_in_group(&"Player") == null):
		await tree.create_timer(0.5).timeout
		waited += 0.5
	for k in 60:
		await tree.process_frame
	var xs := tree.current_scene.find_child("XinyiSouth", true, false) if tree.current_scene else null
	var signs := xs.find_children("*", "Label3D", true, false).size() if xs else 0
	fails += _step(tree.get_first_node_in_group(&"Player") != null and xs != null and signs > 20, "a new game in Taipei: the player in Xinyi South, %d signs from its signage (%.0f s)" % [signs, waited])
	print("SMOKE %s: %d failed, %.1f s" % ["OK" if fails == 0 else "FAILED", fails, (Time.get_ticks_msec() - t0) / 1000.0])
	tree.quit(0 if fails == 0 else 1)


static func _step(ok: bool, what: String) -> int:
	print("SMOKE %s %s" % ["ok  " if ok else "FAIL", what])
	return 0 if ok else 1
