extends "res://tools/qa/test_case.gd"
## WP-157 (D-226): four small open issues.
## - KI-024: a locked door and its key: one press unlocks it and opens it (it took two).
## - KI-025: Taipei 101's fill lights are off while the building has no power, on with the generator, and lights
##   built after (streamed floors) follow; off again with the power.
## - KI-037: the objective marker is an option (saved), in Options > Controls (the gamepad's way); K toggles the
##   same option. The pause menu has a Journal button under Resume: it closes the menu and opens the journal.
## - KI-036: no region intro panel is shown at all now (its function was never called): nothing to overlap the
##   hints.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const TEST_PATH := "user://test_small_fixes_bindings.cfg"

var p : EFTPlayer


func _lights() -> Array:
	return get_tree().get_nodes_in_group(T101Fit.LIGHT_GROUP)


func run() -> void:
	var ib := get_node("/root/InputBindings")
	var real_path : String = ib.path
	ib.path = TEST_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	ib.reset_all()
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	var pic = p.player_interaction_component

	# KI-024.
	var keyed : SurvivalDoor
	for d in get_tree().get_nodes_in_group(&"survival_door"):
		if d.is_locked and d.key != null and !d.is_open:
			keyed = d
			break
	var slot := InventorySlotPD.new()
	slot.inventory_item = keyed.key
	slot.quantity = 1
	p.inventory_data.pick_up_slot_data(slot)
	keyed.interact(pic)
	var unlocked_at_once := !keyed.is_locked
	await seconds(CogitoDoor.UNLOCK_TO_OPEN + 0.3)
	check(keyed != null and unlocked_at_once and keyed.is_open, "a locked door and its key: one press unlocks it and opens it (%s)" % (keyed.name if keyed else "none"))

	# KI-025.
	var acc := T101Access.find(get_tree())
	var before := _lights()
	var dark := before.all(func(l): return !(l as Light3D).visible)
	var holder := Node3D.new()
	get_tree().current_scene.add_child(holder)
	var late_dark := !T101Fit.fill_light(holder, Vector3.ZERO).visible
	acc.set_power(true)
	var lit := _lights().all(func(l): return (l as Light3D).visible)
	var late_lit := T101Fit.fill_light(holder, Vector3.ZERO).visible
	acc.set_power(false)
	var dark_again := _lights().all(func(l): return !(l as Light3D).visible)
	holder.queue_free()
	check(acc != null and before.size() >= 1 and dark and late_dark and lit and late_lit and dark_again,
		"Taipei 101's %d fill lights: off without power, those built later too; on with the generator; off again" % before.size())

	# KI-037: the marker option.
	var tracker := p.get_node("MissionTracker") as MissionTracker
	var default_on : bool = ib.objective_marker and tracker.markers_enabled
	var opts := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(opts)
	await frames(5)
	var sw := opts.find_child("ObjectiveMarker", true, false) as CheckButton
	if sw:
		sw.button_pressed = false
	await frames(1)
	var cf := ConfigFile.new()
	var off_ok : bool = sw != null and !ib.objective_marker and !tracker.markers_enabled and cf.load(TEST_PATH) == OK and !bool(cf.get_value("options", "objective_marker", true))
	opts.queue_free()
	var k := InputEventAction.new()
	k.action = &"objective_marker"
	k.pressed = true
	tracker._unhandled_input(k)
	cf = ConfigFile.new()
	var k_ok : bool = ib.objective_marker and tracker.markers_enabled and cf.load(TEST_PATH) == OK and bool(cf.get_value("options", "objective_marker", false))
	check(default_on and off_ok and k_ok, "the objective marker: on by default; Options > Controls turns it off (saved); K turns it on again (saved)")

	# KI-037: the journal from the pause menu.
	var pm := p.get_node(p.pause_menu)
	var resume := pm.find_child("ResumeGameButton", true, false) as Button
	var jb := pm.find_child("JournalButton", true, false) as Button
	var placed := jb != null and resume != null and jb.get_parent() == resume.get_parent() and jb.get_index() == resume.get_index() + 1
	pm.open_pause_menu()
	await frames(2)
	if jb:
		jb.pressed.emit()
	await frames(5)
	var standing := p.get_node("StandingPanel") as StandingPanel
	var opened : bool = standing._panel.visible
	check(placed and !get_tree().paused and !pm.visible and opened,
		"the pause menu's Journal button (under Resume) closes the menu and opens the journal (%s)" % ["placed" if placed else "missing", ])
	standing._panel.visible = false

	# KI-036.
	check(get_tree().root.find_child("RegionIntro", true, false) == null, "no region intro panel to overlap the hints")

	ib.reset_all()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	ib.path = real_path
	ib.load_file()
