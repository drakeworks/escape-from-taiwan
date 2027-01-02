extends "res://tools/qa/test_case.gd"
## WP-104: game modes and the free-roam debug mode.

const MENU := "res://game/menus/eft_main_menu.tscn"
const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	# Menu entry sets the mode.
	var menu := await open_scene(MENU)
	await frames(5)
	check(GameMode.is_story(), "menu starts in story mode")
	var tm := DevTools.open_menu() as TestMenu      # (WP-254: it stood on the title)
	tm.show_page("places")
	var fr := tm.find_child("Maker_free_roam", true, false) as Button
	check(fr != null and !fr.disabled, "Free Roam is in the test menu, and can be chosen at the title")
	if fr == null:
		return
	fr.pressed.emit()
	check(GameMode.is_free_roam(), "Free Roam entry sets free-roam mode")
	check(!CogitoSceneManager.saving_enabled, "saving disabled in free roam")
	var region := await wait_for_scene("TaipeiRegion", 60.0) as TaipeiRegion
	check(region != null, "Free Roam loads the Taipei region")
	if region == null:
		return
	await frames(30)
	var fr_ctl := region.free_roam
	check(fr_ctl != null, "free-roam controller present")
	if fr_ctl == null:
		return
	var p := find_player() as PlayerController
	var cc : PlayerCameraController = p.get_node("CameraController")
	check(cc.enabled_modes.size() == 3, "all camera modes available (%d)" % cc.enabled_modes.size())
	var save_button := region.find_child("SaveButton", true, false) as Button
	check(save_button == null or save_button.disabled, "pause-menu save button disabled")

	# Invulnerable.
	var health := p.find_children("*", "CogitoHealthAttribute", true, false)
	check(health.size() > 0 and fr_ctl.is_invulnerable(), "health attributes locked")
	if health.size() > 0:
		var h := health[0] as CogitoAttribute
		h.subtract(10000)
		check(h.value_current == h.value_max, "damage has no effect (%.0f/%.0f)" % [h.value_current, h.value_max])

	# Saving never writes a slot.
	var slot := "eft_free_roam_test"
	CogitoSceneManager.delete_save_slot(slot)
	CogitoSceneManager.save_game(slot)
	check(!CogitoSceneManager.slot_exists(slot), "free roam does not write save slots")

	# Noclip through the safehouse building east of Lane A (west wall at x -34).
	place_player(p, Vector3(-40, 1.15, 165), Vector3(0, 1.15, 165))
	await frames(5)
	fr_ctl.set_noclip(true)
	var start := p.global_position
	press("forward")
	await seconds(1.2)
	release("forward")
	var space := p.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(start, p.global_position)
	q.exclude = [p.get_rid()]
	var blocked := !space.intersect_ray(q).is_empty()
	check(p.global_position.x > start.x + 8.0 and blocked, "noclip passes through a wall (x %.1f -> %.1f, wall %s)" % [start.x, p.global_position.x, blocked])
	var y0 := p.global_position.y
	press("jump")
	await seconds(0.5)
	release("jump")
	check(p.global_position.y > y0 + 3.0, "noclip flies up (%.1f -> %.1f)" % [y0, p.global_position.y])
	fr_ctl.set_noclip(false)
	check(p.is_physics_processing(), "walking physics restored after noclip")

	# Teleport to every point of interest.
	for poi in TaipeiPOIs.all():
		fr_ctl.teleport(poi)
		await seconds(1.5)
		var ok : bool = p.is_on_floor() and absf(p.global_position.y - poi.pos.y) < 0.6 \
			and Vector2(p.global_position.x - poi.pos.x, p.global_position.z - poi.pos.z).length() < 1.5
		check(ok, "teleport '%s' lands on a floor (%s)" % [poi.id, p.global_position])

	# Teleport panel.
	fr_ctl.show_panel(true)
	check(fr_ctl.is_panel_open() and p.is_showing_ui, "teleport panel opens and frees the mouse")
	var buttons := region.find_children("POI_*", "Button", true, false)
	check(buttons.size() == TaipeiPOIs.all().size(), "panel lists every POI (%d)" % buttons.size())
	(region.find_child("POI_safehouse", true, false) as Button).pressed.emit()
	await seconds(1.0)
	check(!fr_ctl.is_panel_open() and !p.is_showing_ui, "choosing a POI closes the panel")
	check(p.global_position.distance_to(TaipeiPOIs.SAFEHOUSE_POS) < 1.5, "panel teleport to the safehouse")

	# Back to the menu: story mode again, saving on, and New Game has no free-roam controller.
	menu = await open_scene(MENU)
	await frames(5)
	check(GameMode.is_story() and CogitoSceneManager.saving_enabled, "returning to the menu restores story mode and saving")
	CogitoSceneManager.start_new_game(REGION)
	region = await wait_for_scene("TaipeiRegion", 60.0) as TaipeiRegion
	await frames(30)
	check(region != null and region.free_roam == null, "story New Game has no free-roam controller")
	p = find_player() as PlayerController
	var h2 := p.find_children("*", "CogitoHealthAttribute", true, false)
	check(h2.size() > 0 and !(h2[0] as CogitoAttribute).locked, "story mode health is not locked")
