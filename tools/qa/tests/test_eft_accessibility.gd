extends "res://tools/qa/test_case.gd"
## WP-098 stage 1 (D-166): accessibility options (the Accessibility autoload, the options menu's tab).
## - Saved and loaded; reset restores the defaults.
## - Camera shake and the infection blur follow their options.
## - Every palette has every colour; under a simulation of each colour-vision deficiency (Machado et al. 2009,
##   full severity, in linear RGB) the matching palette keeps the six survival bars, the head and kill hit
##   markers, and the current and done objectives apart, better than the normal palette does.
## - In play: the HUD's bars take the palette at once; subtitles off hide the line (still recorded), the size
##   changes the font.
## - The options menu has an Accessibility tab whose controls change and save the options.

const TEST_PATH := "user://test_accessibility.cfg"
const MACHADO := {
	"protanopia": [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]],
	"deuteranopia": [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]],
	"tritanopia": [[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.303900]],
}
const BARS := [&"health", &"stamina", &"hunger", &"thirst", &"fatigue", &"serum"]
const PAIRS := [[&"hit_head", &"hit_kill"], [&"current", &"done"]]


static func _sim(c: Color, m: Array) -> Vector3:
	var l := c.srgb_to_linear()
	var v := Vector3(l.r, l.g, l.b)
	return Vector3(
		clampf(m[0][0] * v.x + m[0][1] * v.y + m[0][2] * v.z, 0.0, 1.0),
		clampf(m[1][0] * v.x + m[1][1] * v.y + m[1][2] * v.z, 0.0, 1.0),
		clampf(m[2][0] * v.x + m[2][1] * v.y + m[2][2] * v.z, 0.0, 1.0))


## The smallest distance between the bars (and the marker and objective pairs) as someone with [param kind] sees
## [param palette].
static func _closest(palette: Dictionary, kind: String) -> float:
	var m : Array = MACHADO[kind]
	var d := INF
	for i in BARS.size():
		for j in range(i + 1, BARS.size()):
			d = minf(d, _sim(palette[BARS[i]], m).distance_to(_sim(palette[BARS[j]], m)))
	for p in PAIRS:
		d = minf(d, _sim(palette[p[0]], m).distance_to(_sim(palette[p[1]], m)))
	return d


func run() -> void:
	var acc := get_node("/root/Accessibility")
	var real_path : String = acc.path
	acc.path = TEST_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	acc.reset()

	# Saved and loaded; effects follow.
	acc.set_option("subtitles", false)
	acc.set_option("subtitle_size", 2)
	acc.set_option("vision", "tritanopia")
	acc.set_option("camera_shake", false)
	acc.set_option("infection_effects", false)
	var effects_off := !CombatFeedback.shake_enabled() and !Infection.visual_effects_enabled()
	acc.subtitles = true
	acc.vision = "normal"
	acc.load_file()
	var loaded : bool = !acc.subtitles and acc.subtitle_size == 2 and acc.vision == "tritanopia" and !acc.camera_shake and !acc.infection_effects
	acc.reset()
	check(effects_off and loaded and acc.vision == "normal" and acc.subtitles and CombatFeedback.shake_enabled() and Infection.visual_effects_enabled(),
		"options saved and loaded; camera shake and the infection blur follow them; reset restores the defaults")

	# Palettes.
	var complete := true
	for v in Accessibility.VISIONS:
		for k in Accessibility.PALETTES["normal"]:
			complete = complete and (Accessibility.PALETTES[v] as Dictionary).has(k)
	var report := []
	var better := true
	for kind in MACHADO:
		var own := _closest(Accessibility.PALETTES[kind], kind)
		var normal := _closest(Accessibility.PALETTES["normal"], kind)
		report.append("%s %.3f (normal %.3f)" % [kind, own, normal])
		better = better and own > normal and own >= 0.05
	check(complete and better, "each colour-vision palette keeps the HUD's colours apart under its deficiency, better than the normal one: %s" % ", ".join(report))

	# In play.
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(20)
	var bars := get_tree().root.find_children("*", "", true, false).filter(func(n): return n.get_script() and String(n.get_script().resource_path).ends_with("UI_AttributeComponent.gd") and n.assigned_player_attribute != null)
	var health_bar = bars.filter(func(b): return b.assigned_player_attribute.attribute_name == "health")
	acc.set_option("vision", "deuteranopia")
	await frames(2)
	var fill := (health_bar[0].attribute_bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color if !health_bar.is_empty() else Color.BLACK
	var sub := Subtitles.get_or_make(get_tree())
	await frames(2)
	acc.set_option("subtitles", false)
	sub.show_line("Zhen", "Testing.")
	var hidden : bool = !sub.panel.visible and sub.current_text == "Testing."
	acc.set_option("subtitles", true)
	acc.set_option("subtitle_size", 2)
	sub.show_line("Zhen", "Testing again.")
	var big : bool = sub.panel.visible and sub.label.get_theme_font_size(&"normal_font_size") == 30
	sub.clear()
	check(bars.size() >= 6 and fill.is_equal_approx(Accessibility.PALETTES["deuteranopia"][&"health"]) and hidden and big,
		"in play: the health bar takes the deuteranopia colour at once (%d bars); subtitles off hide the line, large ones are 30 px" % bars.size())

	# The options menu.
	acc.reset()
	var menu := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate() as OptionsTabMenu
	get_tree().root.add_child(menu)
	await frames(3)
	var panel := menu.find_child("AccessibilityPanel", true, false) as AccessibilityPanel
	var tab_ok := panel != null and menu.get_tab_title(menu.get_tab_count() - 1) == "Accessibility" and menu.nodes_to_focus.size() == menu.get_tab_count()
	if panel:
		panel.vision_opt.select(1)
		panel.vision_opt.item_selected.emit(1)
		panel.shake.button_pressed = false
	var cf := ConfigFile.new()
	cf.load(TEST_PATH)
	check(tab_ok and acc.vision == "deuteranopia" and !acc.camera_shake and String(cf.get_value("accessibility", "vision", "")) == "deuteranopia",
		"the options menu's Accessibility tab changes and saves the options (gamepad focus listed for it)")
	if panel:
		panel.reset_all()
	menu.queue_free()
	acc.path = real_path
	acc.load_file()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
