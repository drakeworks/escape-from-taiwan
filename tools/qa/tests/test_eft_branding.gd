extends "res://tools/qa/test_case.gd"
## WP-148 (D-214): the game's own icon, boot splash and empty save-slot picture in place of COGITO's (KI-021).
## The project's icon (what the Mac's Dock, the Windows taskbar and the window show) and boot splash are the
## game's; the pictures load at their sizes, the icon a rounded tile on transparency; the menu's save slots show
## the game's mark when empty; no scene a player sees uses COGITO's branding; the licence register and the
## generator cover the new files.

const DIR := "res://game/assets/branding/"


func run() -> void:
	var icon_path := String(ProjectSettings.get_setting("application/config/icon", ""))
	var splash_path := String(ProjectSettings.get_setting("application/boot_splash/image", ""))
	var bg : Color = ProjectSettings.get_setting("application/boot_splash/bg_color", Color.BLACK)
	check(icon_path == DIR + "eft_icon.png" and splash_path == DIR + "eft_splash.png" and bool(ProjectSettings.get_setting("application/boot_splash/fullsize", false)) and bg.is_equal_approx(Color(0.055, 0.09, 0.13)),
		"the project's icon and boot splash are the game's (%s, %s), the splash full size on night blue" % [icon_path, splash_path])

	var icon := (load(icon_path) as Texture2D).get_image()
	var splash := (load(splash_path) as Texture2D).get_image()
	var slot := (load(DIR + "eft_slot_empty.png") as Texture2D).get_image()
	if icon.is_compressed():
		icon.decompress()
	var corner := icon.get_pixel(4, 4).a
	var centre := icon.get_pixel(512, 512).a
	check(icon.get_width() == 1024 and icon.get_height() == 1024 and corner < 0.05 and centre > 0.95 and splash.get_width() == 1280 and splash.get_height() == 720 and slot.get_width() == 256,
		"the icon is a 1024 px tile with clear corners (alpha %.2f / %.2f); the splash 1280 x 720; the slot picture 256 px" % [corner, centre])

	var btn := (load("res://framework/ui/menus/Components/SaveSlotButton.tscn") as PackedScene).instantiate()
	add_child(btn)
	var spot := btn.get_node("MarginContainer/HBoxContainer/Screenshot_Spot") as TextureRect
	var slot_tex := spot.texture.resource_path if spot.texture else ""
	btn.queue_free()
	# No scene or resource a player sees refers to COGITO's branding (the demos and the editor's node icons aside).
	var found := []
	for dir in ["res://game", "res://framework/ui", "res://taipei101"]:
		_scan(dir, found)
	check(slot_tex == DIR + "eft_slot_empty.png" and found.is_empty(), "an empty save slot shows the game's mark; no game scene uses COGITO's branding (%s)" % [found])

	var lic := FileAccess.get_file_as_string("res://assets/licenses.json")
	var md := FileAccess.get_file_as_string("res://assets/LICENSES.md")
	var gen := FileAccess.get_file_as_string("res://tools/branding/make_branding.py")
	check(lic.contains('"branding_generated"') and lic.contains('"game/assets/branding/*"') and md.contains("`branding_generated`") and gen.contains("eft_icon.png") and gen.contains("eft_splash.png") and gen.contains("eft_slot_empty.png"),
		"the licence register covers game/assets/branding (project-owned) and make_branding.py draws all three")


func _scan(dir: String, found: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".tscn") or f.ends_with(".tres"):
			var t := FileAccess.get_file_as_string(dir.path_join(f))
			for name in ["COGITO_icon", "COGITO_banner", "COGITO_Card", "CogitoNodeIcon", "CogitoSpinner"]:
				if t.contains(name):
					found.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_scan(dir.path_join(d), found)
