extends "res://tools/qa/test_case.gd"
## WP-254 (D-321): the settings.
## - The field of view: 75 for a new player, 65 to 100 on the options page; a new player's camera reads it, a nonsense value in the file is dropped, the slider acts at
##   once, is kept, and "Reset this page" puts it back. Aiming shows what the weapon always showed, at every setting, and gives the view back.
## - Pressing aim twice quickly leaves the view as it was (KI-135); the zoom keys work with a weapon in the hands (KI-136).
## - The options page takes the whole window; what the chosen setting does stands at its right, for every row of every page; with a large interface the same words come up
##   under the mouse instead. "Back" under the page closes it, at the title and in the pause menu.
## - What is for the makers is in the test menu, not on the title; a finished build has free roam only.

const MENU := "res://game/menus/eft_main_menu.tscn"
const START := "res://game/world/regions/taipei/taipei_region.tscn"


func _saved() -> Variant:
	var cfg := ConfigFile.new()
	cfg.load(OptionsConstants.config_file_name)
	return cfg.get_value(OptionsConstants.section_name, OptionsConstants.fov_key, null)


func run() -> void:
	var cfg_path := OptionsConstants.config_file_name
	var backup := FileAccess.get_file_as_bytes(cfg_path) if FileAccess.file_exists(cfg_path) else PackedByteArray()
	PopulationManager.default_auto_spawn = false
	StreetDirector.auto_run = false
	await _at_the_title()
	await _in_the_game()
	if backup.is_empty():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_path))
	else:
		var f := FileAccess.open(cfg_path, FileAccess.WRITE)
		f.store_buffer(backup)
		f.close()


func _at_the_title() -> void:
	var menu := await open_scene(MENU)
	await frames(5)
	check(menu.find_children("Extra_*", "Button", true, false).is_empty(), "nothing for the makers on the title")
	check(TestMenu.makers(false).map(func(m): return m[0]) == ["free_roam", "showcase", "demo"] and TestMenu.makers(true).map(func(m): return m[0]) == ["free_roam"],
		"it is in the test menu: free roam, the showcase and the demo; a finished build has free roam only")
	var tm := DevTools.open_menu("places") as TestMenu
	await frames(2)
	var there := tm.find_children("Maker_*", "Button", true, false)
	check(there.size() == 3 and there.all(func(b): return !b.disabled and b.tooltip_text != ""), "its buttons can be pressed at the title, and say what they are")
	tm.close()
	await frames(3)

	var fw := menu.get_node(^"MainMenu")
	fw.open_options_menu()      # for the first time: the page came out at less than half its size
	await frames(5)
	var o := fw.options_tab_menu as OptionsTabMenu
	_page_is_whole(o, "at the title")
	await _all_told(o)
	# A large interface leaves no room for both: the settings alone, and the words under the mouse.
	var was := get_window().content_scale_factor
	get_window().content_scale_factor = 1.5
	await frames(5)
	var row := o.fov_slider.hslider
	var narrow := !o.help.visible and row.tooltip_text == OptionHelp.WORDS["Field of view"]
	_page_is_whole(o, "with a large interface")
	get_window().content_scale_factor = was
	await frames(5)
	check(narrow and o.help.visible and row.tooltip_text == "", "a large interface leaves no room for the words at the right: they come up under the mouse; with room again they are at the right")
	var title := menu.find_child("TitleLabel", true, false) as Label
	var sign_ : Control = menu.find_children("*", "TitleSign", true, false)[0]
	check(title.is_visible_in_tree() and title.text == "Options" and !sign_.visible, "over the page it says 'Options', in place of the sign")
	var b := menu.find_child("OptionsBack", true, false) as Button
	check(b != null and b.is_visible_in_tree(), "'Back' stands under the page")
	if b:
		b.pressed.emit()
	await frames(5)
	check(!o.visible and fw.game_menu.visible and sign_.visible and !title.visible and !b.is_visible_in_tree(), "'Back' leads to the title, and the sign is lit again")


func _page_is_whole(o: OptionsTabMenu, at: String) -> void:
	var vis := o.get_viewport().get_visible_rect().size
	var r := o.get_global_rect()
	check(r.size.x >= minf(vis.x - OptionsTabMenu.ASIDE * 2.0 - 2.0, OptionsTabMenu.WIDEST) * 0.98 and r.end.x <= vis.x and r.end.y <= vis.y,
		"%s the page takes the window's whole width, and ends inside it (%.0f of %.0f)" % [at, r.size.x, vis.x])


## Every setting on every page has its words, and they come up when one is on it.
func _all_told(o: OptionsTabMenu) -> void:
	var silent := []
	var n := 0
	for i in o.get_tab_count():
		o.current_tab = i
		await frames(2)
		check(o.help.get_parent() == o.get_tab_control(i) and o.help.showing == o.get_tab_title(i), "'%s': the panel at the right is there and says what the page is for" % o.get_tab_title(i))
		for c : Control in o.get_tab_control(i).find_children("*", "Control", true, false):
			if !(c is BaseButton or c is Slider) or o.help.is_ancestor_of(c) or !c.is_visible_in_tree():
				continue
			n += 1
			var title := OptionHelp.name_of(c)
			o.help.showing = ""
			c.focus_entered.emit()
			if title == "" or o.help.showing != title:
				silent.append("%s: '%s' (%s)" % [o.get_tab_title(i), title, c.name])
	o.current_tab = 0
	await frames(2)
	check(n > 60 and silent.is_empty(), "every one of %d settings tells what it does %s" % [n, silent.slice(0, 6)])


func _in_the_game() -> void:
	# A new player's camera: what nobody chose, what is nonsense, what was chosen.
	for c : Array in [[null, 75.0], [4000.0, 75.0], ["wide", 75.0], [90.0, 90.0]]:
		OptionsConstants.store({OptionsConstants.fov_key: c[0]})
		var pl : Node = load("res://game/player/eft_player.tscn").instantiate()
		get_tree().root.add_child(pl)
		await frames(2)
		var fov : float = pl.camera.fov
		pl.queue_free()
		await frames(2)
		check(absf(fov - c[1]) < 0.1, "with %s in the file a player sees %.0f degrees (%.1f)" % [c[0], c[1], fov])
	OptionsConstants.store({OptionsConstants.fov_key: null})

	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(START)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.name == "TaipeiRegion" and find_player() != null and !CogitoSceneManager.is_loading, 90.0)
	await seconds(1.0)
	var p := find_player() as EFTPlayer
	check(p != null and absf(p.camera.fov - 75.0) < 0.1, "a new game begins with 75 degrees")
	if p == null:
		return
	var cc : PlayerCameraController = p.get_node(^"CameraController")
	var pause := get_tree().root.find_child("PauseMenu", true, false)
	pause.open_pause_menu()
	await frames(3)
	pause.open_options_menu()
	await frames(5)
	var o := pause.options_tab_menu as OptionsTabMenu
	_page_is_whole(o, "in the pause menu")
	o.fov_slider.hslider.value = 100.0
	check(is_equal_approx(o.fov_slider.hslider.min_value, 65.0) and is_equal_approx(o.fov_slider.hslider.max_value, 100.0) and absf(p.camera.fov - 100.0) < 0.1,
		"the slider goes from 65 to 100 and acts at once (%.1f)" % p.camera.fov)
	o.fov_slider.hslider.grab_focus()
	await frames(2)
	check(o.help.showing == "Field of view" and o.help._eye != null and absf(o.help._eye.fov - 100.0) < 0.1, "beside it a picture of what he would see")
	await get_tree().create_timer(0.7, true, false, true).timeout
	check(is_equal_approx(float(_saved() if _saved() != null else 0.0), 100.0), "it is kept (%s)" % [_saved()])
	o.reset_page("Gameplay")
	check(absf(p.camera.fov - 75.0) < 0.1 and is_equal_approx(o.fov_slider.hslider.value, 75.0), "'Reset this page' puts 75 back")
	o.fov_slider.hslider.value = 100.0
	var b := pause.find_child("OptionsBack", true, false) as Button
	check(b != null and b.is_visible_in_tree(), "'Back' stands under the page in the pause menu too")
	if b:
		b.pressed.emit()
	await frames(3)
	check(!o.visible and pause.game_menu.visible and pause.visible, "'Back' leads to the pause menu")
	pause.close_pause_menu()
	await frames(5)
	check(absf(p.camera.fov - 100.0) < 0.1, "and the game goes on with 100 degrees")

	# A weapon in the hands.
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"police_pistol", 1))
	for i in p.inventory_data.inventory_slots.size():
		var sl : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if sl and EFTItemData.of(sl.inventory_item) and EFTItemData.of(sl.inventory_item).id == &"police_pistol":
			p.inventory_data.use_slot_data(i)
			break
	await seconds(2.0)
	var rig : Node = p.find_children("*", "FPWeaponRig", true, false)[0]
	var ads := float(rig.wielded_node().get_meta(&"fp_ads_fov")) if rig.wielded_node() else 0.0
	for fov : float in [65.0, 75.0, 100.0]:
		get_tree().call_group(&"field_of_view", &"set_fov", fov)
		press("action_secondary")
		await seconds(1.0)
		var aimed := p.camera.fov
		release("action_secondary")
		await seconds(1.0)
		check(ads > 0.0 and absf(aimed - ads) < 0.5 and absf(p.camera.fov - fov) < 0.5, "at %.0f degrees aiming shows the weapon's own %.0f (%.1f) and gives the view back (%.1f)" % [fov, ads, aimed, p.camera.fov])
	get_tree().call_group(&"field_of_view", &"set_fov", 75.0)
	for n in 3:
		for k in 2:
			press("action_secondary")
			await seconds(0.1)
			release("action_secondary")
			await seconds(0.05)
		await seconds(1.0)
	check(absf(p.camera.fov - 75.0) < 0.5, "pressing aim twice quickly, three times over, leaves the view as it was (%.1f; it got narrower each time: KI-135)" % p.camera.fov)
	tap("zoom_in")
	await seconds(1.0)
	var near := p.camera.fov
	press("action_secondary")
	await seconds(1.0)
	release("action_secondary")
	await seconds(1.0)
	var still := p.camera.fov
	tap("zoom_out")
	await seconds(1.0)
	check(absf(near - 65.0) < 0.5 and absf(still - near) < 0.5 and absf(p.camera.fov - 75.0) < 0.5,
		"the zoom keys work with a weapon in the hands (%.1f), aiming keeps his zoom (%.1f), and out again (%.1f; KI-136)" % [near, still, p.camera.fov])
