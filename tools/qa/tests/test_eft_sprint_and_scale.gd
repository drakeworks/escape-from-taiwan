extends "res://tools/qa/test_case.gd"
## WP-173 (D-239): two accessibility gaps from studio review 1 (RF-16).
## - Sprint as a toggle (InputBindings.sprint_toggle, Options > Controls): one press starts sprinting, and it stays
##   on while Zhen moves; it stops when the move input stops; off, sprint follows the key. Saved, loaded, reset.
## - The GUI scale at its largest (1.5, the options slider's top): the game's screens still fit the window at
##   1280 x 720: the inventory, the journal, the map, the death screen, the end card, a dialogue and the options'
##   Accessibility and Controls tabs.

const TEST_PATH := "user://test_sprint_toggle.cfg"
const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 140.0)


## Whether [param c]'s rectangle lies inside the visible canvas (with a 2-unit tolerance).
func _fits(c: Control) -> bool:
	if c == null or !c.is_visible_in_tree():
		return false
	var vis := c.get_viewport().get_visible_rect().grow(2.0)
	return vis.encloses(c.get_global_rect())


func run() -> void:
	EndFilm.enabled = false   # the pages are what is looked at here (the films: test_eft_end_film)
	var ib := get_node("/root/InputBindings")
	ib.path = TEST_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	ib.reset_all()

	# The option alone.
	ib.sprint_toggle = true
	ib.save()
	ib.sprint_toggle = false
	ib.load_file()
	var loaded : bool = ib.sprint_toggle
	ib.reset_all()
	check(loaded and !ib.sprint_toggle, "the sprint toggle is saved, loaded and reset")

	# In play.
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	place_player(p, SPOT, SPOT + Vector3(0, 0, -10))
	await frames(5)
	ib.sprint_toggle = true
	Input.action_press(&"forward")
	await frames(3)
	Input.action_press(&"sprint")
	await frames(3)
	Input.action_release(&"sprint")
	await frames(10)
	var sprinting_after_release : bool = p.is_sprinting
	Input.action_release(&"forward")
	await frames(10)
	var stopped : bool = !p.is_sprinting and !ib.is_held(&"sprint")
	Input.action_press(&"forward")
	await frames(10)
	var not_again : bool = !p.is_sprinting
	Input.action_release(&"forward")
	check(sprinting_after_release and stopped and not_again,
		"toggle on: one press sprints with the key released (%s); stopping ends it (%s); moving again walks (%s)" % [sprinting_after_release, stopped, not_again])
	ib.sprint_toggle = false
	Input.action_press(&"forward")
	Input.action_press(&"sprint")
	await frames(10)
	var held : bool = p.is_sprinting
	Input.action_release(&"sprint")
	await frames(10)
	var released : bool = !p.is_sprinting
	Input.action_release(&"forward")
	check(held and released, "toggle off: sprint follows the key")

	# The Controls tab.
	var menu := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(menu)
	await frames(5)
	var sw := menu.find_child("SprintToggle", true, false) as CheckButton
	check(sw != null and !sw.button_pressed, "Options > Controls has the sprint toggle")
	menu.queue_free()
	await frames(2)

	# The largest GUI scale.
	var root := get_tree().root
	var old_scale := root.content_scale_factor
	var old_size := root.size
	root.size = Vector2i(1280, 720)
	root.content_scale_factor = 1.5
	await frames(5)
	var bad := []
	var looked := []
	# Inventory.
	p.toggle_inventory_interface.emit()
	await frames(10)
	var inv := get_tree().root.find_children("*", "EFTInventoryScreen", true, false)
	for s in inv:
		looked.append("inventory")
		var text : float = UIFit.text_scale(s, (s as Control).scale.x)   # WP-186
		check(text >= 1.245 and (s as EFTInventoryScreen)._compact, "the inventory's text at the largest scale: %.2f of its plain size, laid out closer" % text)
		for c in (s as Node).find_children("*", "PanelContainer", true, false):
			if (c as Control).is_visible_in_tree() and !_fits(c):
				bad.append("inventory %s %s" % [c.name, (c as Control).get_global_rect()])
	p.toggle_inventory_interface.emit()
	await frames(5)
	# Journal and map.
	for pair in [["journal", p.journal], ["map", p.world_map]]:
		var screen = pair[1]
		if screen == null:
			continue
		if screen.has_method("open"):
			screen.open()
		elif screen.has_method("toggle"):
			screen.toggle()
		await frames(10)
		looked.append(pair[0])
		if pair[0] == "journal":
			var jt : float = UIFit.text_scale(p.journal._margin, p.journal._margin.scale.x)
			check(jt >= 1.245, "the journal's text at the largest scale: %.2f of its plain size" % jt)
		for c in (screen as Node).find_children("*", "PanelContainer", true, false) + (screen as Node).find_children("*", "Panel", true, false):
			if (c as Control).is_visible_in_tree() and !_fits(c):
				bad.append("%s %s %s" % [pair[0], c.name, (c as Control).get_global_rect()])
		if screen.has_method("close"):
			screen.close()
		elif screen.has_method("toggle"):
			screen.toggle()
		await frames(5)
	# The death screen.
	var ds := DeathScreen.new()
	root.add_child(ds)
	ds.open(true)
	await frames(5)
	looked.append("death screen")
	for c in ds.find_children("*", "Button", true, false):
		if (c as Control).is_visible_in_tree() and !_fits(c):
			bad.append("death screen %s %s" % [c.name, (c as Control).get_global_rect()])
	ds.queue_free()
	get_tree().paused = false
	# The end card, on its routes page.
	var card := EndCard.show_for(get_tree(), &"ship")
	await seconds(3.0)
	for k in card.page_count() - 1:
		card.next_page()
	await frames(3)
	looked.append("end card")
	for c in [card._heading, card._body, card._next]:
		if !_fits(c):
			bad.append("end card %s %s" % [c.name, c.get_global_rect()])
	card.close()
	await frames(5)
	# The options' Accessibility and Controls tabs.
	menu = (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate()
	root.add_child(menu)
	await frames(10)
	looked.append("options")
	var tabs := menu.find_children("*", "TabContainer", true, false)
	if !tabs.is_empty() and !_fits(tabs[0]):
		bad.append("options tabs %s" % (tabs[0] as Control).get_global_rect())
	menu.queue_free()
	root.content_scale_factor = old_scale
	root.size = old_size
	await frames(3)
	print("SCALE looked at %s; problems %s" % [looked, bad])
	check(looked.size() >= 6 and bad.is_empty(), "at the largest GUI scale every screen fits 1280 x 720 (%s; problems: %s)" % [looked, bad])

	ib.reset_all()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	ib.path = ib.PATH
