extends "res://tools/qa/test_case.gd"
## WP-100: licensing and credits (AssetRegister, CreditsScreen; D-169).
## - Every media file in the project (models, textures, images, audio, fonts) belongs to exactly one entry of the
##   register (assets/licenses.json); no entry matches nothing.
## - A file in a new folder would be caught; the wildcards keep to their folder.
## - Every licence is one of the allowed (no non-commercial or no-derivatives terms); every licence file named is
##   there; CC BY assets carry their credit; OFL fonts ship their licence.
## - Every entry is described in assets/LICENSES.md.
## - The credits hold every credit line, the disclaimer, the code and font licence texts, and Godot's licence and
##   components; CREDITS.md is current (as tools/licensing/write_credits.gd writes it).
## - The main menu has Credits above Quit; it opens the credits with Back focused; B (ui_cancel) closes them and the
##   focus returns to Credits.


func run() -> void:
	var a := AssetRegister.audit()
	var reg := AssetRegister.load_register()
	check(a.files > 1000 and a.unmatched.is_empty() and a.ambiguous.is_empty(),
		"%d media files, each in exactly one register entry (unmatched %s, ambiguous %s)" % [a.files, a.unmatched.slice(0, 8), a.ambiguous.slice(0, 4)])
	check(a.stale.is_empty() and reg.get("assets", []).size() == a.per_entry.size(),
		"%d entries, none matching nothing %s: %s" % [a.per_entry.size(), a.stale, a.per_entry])
	check(a.bad_licence.is_empty() and a.missing_files.is_empty(),
		"licences all allowed %s; licence files present %s; CC BY with credit; OFL fonts with their licence" % [a.bad_licence, a.missing_files])

	# The audit would catch a newcomer; the wildcards keep to their folder.
	var stray := AssetRegister.entries_for(reg, "assets/NewPack/thing.glb").is_empty() and AssetRegister.entries_for(reg, "game/new_art.png").is_empty()
	var wild := AssetRegister.path_matches("assets/Models/*.glb", "assets/Models/ladder.glb") and !AssetRegister.path_matches("assets/Models/*.glb", "assets/Models/Kenney/barrel.glb") \
		and AssetRegister.path_matches("assets/Models/Kenney/CarKit/*", "assets/Models/Kenney/CarKit/Textures/colormap.png") and AssetRegister.path_matches("game/systems/*/icons/*", "game/systems/status/icons/limp.png")
	check(stray and wild, "a file in a new folder belongs to no entry (the audit would list it); '*' keeps to its folder, a last '/*' takes the tree")

	var md := FileAccess.get_file_as_string("res://assets/LICENSES.md")
	var undescribed := []
	for e in reg.assets:
		if !md.contains("`%s`" % e.key):
			undescribed.append(e.key)
	check(undescribed.is_empty(), "every entry described in assets/LICENSES.md %s" % [undescribed])

	var credits := AssetRegister.credits_text(false)
	var missing := []
	for e in reg.assets:
		if e.get("ship", true) and e.has("credit") and !credits.contains(String(e.credit)):
			missing.append(e.key)
	for c in reg.code:
		if !credits.contains(String(c.name)):
			missing.append(c.name)
	var godot_ok := credits.contains(Engine.get_license_text().strip_edges().get_slice("\n", 0)) and credits.contains("FreeType")
	var texts_ok := credits.contains("SIL OPEN FONT LICENSE Version 1.1") and credits.contains("Nathan Hoad") and credits.contains("Phazorknight")
	var md_now := FileAccess.get_file_as_string("res://CREDITS.md")
	var current := md_now.contains(credits)
	check(missing.is_empty() and godot_ok and texts_ok and credits.contains(String(reg.project.disclaimer)) and current,
		"credits: every credit line %s, the disclaimer, the MIT and OFL texts, Godot's licence and components; CREDITS.md current (%s)" % [missing, current])

	var menu := (load("res://game/menus/eft_main_menu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(menu)
	await frames(6)
	var cb := menu.find_child("CreditsButton", true, false) as Button
	var quit := menu.find_child("QuitButton", true, false) as Button
	var above_quit := cb != null and quit != null and cb.get_parent() == quit.get_parent() and cb.get_index() == quit.get_index() - 1
	if cb:
		cb.grab_focus()
		cb.pressed.emit()
	await frames(4)
	var screen := menu.find_child("CreditsScreen", true, false) as CreditsScreen
	var shown := screen != null and screen.text.get_parsed_text().contains("Poyekhali") and screen.text.get_parsed_text().contains("Godot Engine")
	var back_focused := screen != null and get_viewport().gui_get_focus_owner() == screen.back
	await seconds(1.0)
	var scrolled := screen != null and screen.text.get_v_scroll_bar().value > 0.0
	var e := InputEventAction.new()
	e.action = "ui_cancel"
	e.pressed = true
	send(e)
	await frames(4)
	var closed := menu.find_child("CreditsScreen", true, false) == null
	var focus_back := get_viewport().gui_get_focus_owner() == cb
	check(above_quit and shown and back_focused and scrolled and closed and focus_back,
		"main menu: Credits above Quit; the credits open (Back focused, scrolling by themselves); B closes them, focus back on Credits [%s %s %s %s %s %s]" % [above_quit, shown, back_focused, scrolled, closed, focus_back])
	menu.queue_free()
	await frames(2)
