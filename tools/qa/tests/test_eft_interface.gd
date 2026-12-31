extends "res://tools/qa/test_case.gd"
## WP-230: the interface's one look (InterfaceTheme, tools/ui/make_theme.py).
## - Controls made in code without a theme have the game's letters and boxes; the letters hold what the texts need, a middle dot with its width among them.
## - The main menu: the title is the lit exit sign (still when motion is reduced), the version stands in the corner, every entry and what it needs is on the screen.
## - No text of the menus, the options and the game's pages is smaller than 15 at the interface's own size.
## - The trade page, the workbench, the journal's three pages are drawn at their full size in a 1280 x 720 window, with everything there is in them (the trader's page
##   was drawn a sixth of its size), and stand in the middle.
const LEAST := 15


func _small(root: Node) -> Array:
	var out := []
	for c in root.find_children("*", "", true, false):
		if !(c is Label or c is Button or c is RichTextLabel) or !(c as Control).is_visible_in_tree():
			continue
		var t : String = c.get_parsed_text() if c is RichTextLabel else c.text
		var size : int = c.get_theme_font_size(&"normal_font_size" if c is RichTextLabel else &"font_size")
		if t.strip_edges() != "" and size < LEAST:
			out.append("%s %d" % [t.left(24), size])
	return out


func run() -> void:
	# ---- the theme
	var l := Label.new()
	var b := Button.new()
	var p := PanelContainer.new()
	for c : Control in [l, b, p]:
		add_child(c)
	var font := l.get_theme_font(&"font") as FontVariation
	var focus := b.get_theme_stylebox(&"focus") as StyleBoxFlat
	check(get_node_or_null(^"/root/InterfaceTheme") != null and font != null and font.base_font.resource_path.contains("Overpass") and focus != null and focus.border_width_left >= 3
			and p.get_theme_stylebox(&"panel") is StyleBoxFlat and l.get_theme_font_size(&"font_size") >= LEAST,
		"a label, a button and a panel made in code have the game's look")
	var dot := font.get_string_size("a · b").x - font.get_string_size("a").x - font.get_string_size("b").x if font else 0.0
	var gaps := font.get_string_size("  ").x if font else 1.0
	var missing := []
	for ch in "Zhen’s “ — – … · × ÷ é ā ō ǔ → ✓ ▶ ◆ ◇ • 離台灣 柯隊長 王師父 何上校":
		if font and !font.has_char(ch.unicode_at(0)):
			missing.append(ch)
	check(dot > gaps * 1.05 and missing.is_empty(), "the middle dot has its width (%.1f, two spaces %.1f); no sign the texts use is missing %s" % [dot, gaps, missing])
	for c : Control in [l, b, p]:
		c.free()

	# ---- the main menu
	get_tree().change_scene_to_file("res://game/menus/eft_main_menu.tscn")
	await frames(10)
	var menu := get_tree().current_scene
	var sign_ := menu.find_child("TitleSign", true, false) as TitleSign
	var vis := menu.get_viewport().get_visible_rect()
	var version := menu.find_child("TitleLabel2", true, false) as Label
	var outside := []
	for c in menu.find_children("*", "Button", true, false):
		if (c as Control).is_visible_in_tree() and !vis.encloses((c as Control).get_global_rect().grow(-1)):
			outside.append(String(c.name))
	check(sign_ != null and sign_.box.texture != null and vis.encloses(sign_.box.get_global_rect()) and outside.is_empty(), "the title sign and every entry are on the screen %s" % [outside])
	var vr := version.get_global_rect()
	check(vr.position.x > vis.size.x * 0.8 and vr.position.y > vis.size.y * 0.8 and vis.encloses(vr), "the version stands in the lower right corner (%s)" % version.text)
	var acc := get_node(^"/root/Accessibility")
	var was : bool = acc.reduced_motion
	acc.reduced_motion = true
	sign_._t = 0.10
	sign_._process(0.1)
	var steady := sign_.box.modulate.r
	acc.reduced_motion = was
	sign_._t = 0.0
	sign_._next = 5.0
	var least := 1.0
	for i in 10:
		sign_._process(0.08)
		least = minf(least, sign_.box.modulate.r)
	check(steady == 1.0 and least < 0.8 and sign_.box.modulate.r == 1.0, "one of its tubes stutters now and then (down to %.2f) and burns on; with reduced motion it does not" % least)
	var small := _small(menu)
	var mm := menu.get_node(^"MainMenu")
	mm.open_options_menu()
	for t in mm.options_tab_menu.get_tab_count():
		mm.options_tab_menu.current_tab = t
		await frames(3)
		small.append_array(_small(menu))
	check(small.is_empty(), "no text smaller than %d in the menu and its options %s" % [LEAST, small.slice(0, 6)])

	# ---- the game's pages
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game("res://game/world/regions/new_taipei/new_taipei_landing.tscn")
	var root := await wait_for_scene("NewTaipeiLanding", 90.0)
	await frames(20)
	var pl := StoryKit.player(get_tree())
	var f := get_node(^"/root/Factions")
	for id in f.ids():
		f.change(id, 12, "")
	var mm_ := get_node(^"/root/MissionManager")
	var routes := get_node(^"/root/Routes")
	for id in routes.ids():
		if !routes.definition(id).known_flags.is_empty():
			mm_.set_flag(routes.definition(id).known_flags[0])
	await frames(5)
	var tiny := []
	var askew := []
	small = []
	for page : String in ["StandingPanel", "RoutesPanel", "JournalPanel"]:
		var q := pl.find_child(page, true, false)
		if q == null:
			q = root.find_child(page, true, false)
		if page == "StandingPanel":
			q._show(true)
		else:
			q.open()
		await frames(12)
		var box : Control = q._panel.get_parent()
		if box.scale.x < 0.80:
			tiny.append("%s %.2f" % [page, box.scale.x])
		var mid := box.get_global_rect().get_center().x
		if absf(mid - vis.size.x * 0.5) > 6.0:
			askew.append("%s %.0f" % [page, mid])
		if !vis.grow(1).encloses(Rect2(q._panel.global_position, q._panel.size * box.scale)):
			askew.append(page + " off the screen")
		small.append_array(_small(q))
		q.close()
	check(tiny.is_empty() and askew.is_empty(), "the journal's pages at their size and in the middle, with every faction and way out on them (small: %s, askew: %s)" % [tiny, askew])
	var tm := TraderMenu.new()
	root.add_child(tm)
	tm.open(Trader.new(load("res://game/systems/trade/traders/temple_watch.tres")))
	await frames(12)
	var tp := tm._panel.get_global_rect()
	check((tm._panel.get_parent() as Control).scale.x > 0.95 and tp.size.x > 900.0 and vis.encloses(tp) and tm._theirs.get_child_count() >= 4,
		"the trade page is %.0f x %.0f, on the screen, %d goods listed" % [tp.size.x, tp.size.y, tm._theirs.get_child_count()])
	small.append_array(_small(tm))
	tm.close()
	tm.queue_free()
	check(small.is_empty(), "no text smaller than %d on the game's pages %s" % [LEAST, small.slice(0, 6)])
