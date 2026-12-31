extends "res://tools/qa/test_case.gd"
## WP-001: Escape from Taiwan identity and entry flow.
## Project name and main scene; EFT menu entries (New Game opens the Act 1 prologue since WP-071, D-109);
## a game started in the Taipei region (as the prologue's back door, free roam and saves do) has a first-person
## player standing at the Xinyi South start marker (the safehouse balcony since WP-035); the showcase and demo stay reachable.

const MENU := "res://game/menus/eft_main_menu.tscn"
const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const PROLOGUE := "res://game/story/prologue/famiway_prologue.tscn"


func run() -> void:
	check(ProjectSettings.get_setting("application/config/name") == "Escape from Taiwan", "project is named Escape from Taiwan")
	check(ProjectSettings.get_setting("application/run/main_scene") == MENU, "main scene is the EFT main menu")
	check(!DirAccess.dir_exists_absolute("res://COGITO"), "empty leftover COGITO/ tree removed")

	var menu := await open_scene(MENU)
	await frames(5)
	var title := menu.find_child("TitleLabel", true, false) as Label
	check(title != null and title.text == "ESCAPE FROM TAIWAN", "menu shows the game title")
	var main_menu := menu.get_node("MainMenu")
	check(main_menu.start_game_scene == PROLOGUE, "New Game starts the Act 1 prologue (WP-071)")
	var slots := menu.find_child("MainMenu_SaveSlotManager", true, false)
	check(slots != null and slots.start_game_scene == PROLOGUE, "save-slot New Game uses the prologue too")
	for label in ["Free Roam (debug)", "Framework demo", "Taipei 101 (showcase)"]:
		var b := menu.find_child("Extra_" + String(label).validate_node_name(), true, false) as Button
		check(b != null and b.visible, "menu entry '%s'" % label)
	check(ResourceLoader.exists(main_menu.extra_entries["Framework demo"]), "framework demo scene exists")
	check(ResourceLoader.exists(main_menu.extra_entries["Taipei 101 (showcase)"]), "Taipei 101 showcase scene exists")

	# A game started in Taipei through the scene manager (the prologue's back door leads here too).
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 60.0)
	check(region is TaipeiRegion, "New Game reaches the Taipei region")
	if region == null:
		return
	var p := find_player()
	check(p != null, "player present")
	if p == null:
		return
	await frames(60)
	var marker := region.get_node("Connectors/XinyiSouthSafehouse") as Node3D
	var flat := Vector2(p.global_position.x - marker.global_position.x, p.global_position.z - marker.global_position.z)
	check(flat.length() < 1.0, "player starts at the Xinyi South marker (offset %.2f m)" % flat.length())
	# WP-035: the marker is on the balcony of the safehouse flat (4F).
	var floor_y := SafehouseInterior.GROUND + SafehouseInterior.STOREY * SafehouseInterior.SH
	check(p.is_on_floor() and absf(p.global_position.y - 1.0 - floor_y) < 0.3, "player stands on the safehouse floor (4F, y %.2f)" % p.global_position.y)
	check(Vector2(marker.global_position.x, marker.global_position.z).distance_to(Vector2.ZERO) < 250.0
		and marker.global_position.z > 95.0, "marker is south of Xinyi Rd near Taipei 101")
	var to_tower := (Vector3.ZERO - p.global_position) * Vector3(1, 0, 1)
	var look := -p.camera.global_transform.basis.z * Vector3(1, 0, 1)
	check(look.normalized().dot(to_tower.normalized()) > 0.95, "player starts facing Taipei 101 (dot %.2f)" % look.normalized().dot(to_tower.normalized()))

	var cc : PlayerCameraController = p.get_node("CameraController")
	check(cc.mode == PlayerCameraController.CameraMode.FIRST_PERSON, "first-person camera")
	check(cc.enabled_modes.size() == 1 and cc.enabled_modes[0] == PlayerCameraController.CameraMode.FIRST_PERSON,
		"story mode allows first person only (D-021)")
	check(p.camera.far >= 8000.0, "camera far clip suits the tower")
	var pause := region.get_node("PauseMenu")
	check(pause.main_menu_scene == MENU, "pause menu returns to the EFT menu")

	# Line of sight to the tower: nothing solid between the eye and the tower's upper shaft.
	var space := p.get_world_3d().direct_space_state
	var eye := p.camera.global_position
	# From the 4F balcony (WP-035) the line to the shaft at 150 m clears the balcony opening's top.
	var q := PhysicsRayQueryParameters3D.create(eye, Vector3(0, 150, 0))
	q.exclude = [p.get_rid()]
	var hit := space.intersect_ray(q)
	check(!hit.is_empty() and Vector2(hit.position.x, hit.position.z).length() < 40.0,
		"Taipei 101 is visible from the start (first hit %s)" % [hit.get("position", "none")])

	# The player can walk: a short walk from the balcony into the living room moves the player.
	var start := p.global_position
	place_player(p, start, start + Vector3(0, 0, 5))
	await frames(2)
	press("forward")
	await seconds(1.5)
	release("forward")
	check(p.global_position.distance_to(start) > 2.0, "player can walk from the start (%.1f m)" % p.global_position.distance_to(start))
