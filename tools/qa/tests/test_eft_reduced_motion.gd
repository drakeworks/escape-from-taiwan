extends "res://tools/qa/test_case.gd"
## WP-150 (D-216): reduced motion, one Accessibility switch that stills the screen.
## - Saved, loaded and reset; while on, the camera shake is off whatever its own switch says, and comes back after.
## - The menu backdrop stands still (the beam at its arc's middle, no drift, the rain's streaks frozen), and
##   moves again when the switch goes off while the menu is open.
## - The Accessibility tab has the switch; it greys the shake switch while on; reset clears it.
## - In play: no head bob (the player's head bob option is kept), no weapon sway or bob; the recoil stays.

const TEST_PATH := "user://test_reduced_motion.cfg"
const MENU := "res://game/menus/eft_main_menu.tscn"

var acc : Node


## The beam's rotation range (degrees) and the stage's largest zoom over a whole drift period.
func _sweep(bd: MenuBackdrop) -> Vector3:
	var lo := INF
	var hi := -INF
	var smax := -INF
	for i in 200:
		bd._step(MenuBackdrop.DRIFT_PERIOD * 2.0 / 200.0)
		lo = minf(lo, rad_to_deg(bd.beam.rotation))
		hi = maxf(hi, rad_to_deg(bd.beam.rotation))
		smax = maxf(smax, bd.stage.scale.x / bd.cover_scale())
	return Vector3(lo, hi, smax)


func _rain_motion(bd: MenuBackdrop) -> float:
	return float((bd.rain.material as ShaderMaterial).get_shader_parameter(&"motion"))


func run() -> void:
	acc = get_node("/root/Accessibility")
	var real_path : String = acc.path
	acc.path = TEST_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	acc.reset()

	# The option: saved, loaded, reset; the shake follows it.
	var default_off : bool = !acc.reduced_motion and acc.motion() == 1.0 and CombatFeedback.shake_enabled()
	acc.set_option("reduced_motion", true)
	var still_shake : bool = !CombatFeedback.shake_enabled() and acc.camera_shake
	acc.reduced_motion = false
	acc.load_file()
	var loaded : bool = acc.reduced_motion and acc.motion() == 0.0
	acc.set_option("reduced_motion", false)
	var shake_back : bool = CombatFeedback.shake_enabled()
	acc.set_option("reduced_motion", true)
	acc.reset()
	check(default_off and still_shake and loaded and shake_back and !acc.reduced_motion and CombatFeedback.shake_enabled(),
		"off by default; on, it turns the camera shake off (its own switch kept) and is saved; off brings the shake back; reset clears it")

	# The menu backdrop: still with the switch on, moving again when it goes off.
	acc.set_option("reduced_motion", true)
	var menu := (load(MENU) as PackedScene).instantiate() as Control
	add_child(menu)
	await frames(3)
	var bd := menu.get_child(0) as MenuBackdrop
	var mid := lerpf(MenuBackdrop.BEAM_ARC.x, MenuBackdrop.BEAM_ARC.y, 0.5)
	var held := _sweep(bd)
	var held_ok : bool = bd.still and absf(held.x - mid) < 0.01 and absf(held.y - mid) < 0.01 and absf(held.z - 1.0) < 0.0001 and _rain_motion(bd) == 0.0
	acc.set_option("reduced_motion", false)
	var moving := _sweep(bd)
	var moving_ok : bool = !bd.still and moving.y - moving.x > 50.0 and moving.z > 1.03 and _rain_motion(bd) == 1.0
	check(held_ok and moving_ok,
		"the menu backdrop opened with reduced motion stands still (beam %.1f to %.1f at the arc's middle %.1f, zoom %.3f, rain %.0f); switched off, it sweeps %.0f to %.0f and drifts to %.3f"
		% [held.x, held.y, mid, held.z, 0.0 if held_ok else _rain_motion(bd), moving.x, moving.y, moving.z])
	menu.queue_free()

	# The Accessibility tab.
	var opts := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(opts)
	await frames(5)
	var panel := opts.find_child("AccessibilityPanel", true, false) as AccessibilityPanel
	var sw := panel.find_child("ReducedMotion", true, false) as CheckButton if panel else null
	var found : bool = sw != null and !sw.button_pressed and !panel.shake.disabled
	if sw:
		sw.button_pressed = true
	await frames(1)
	var on_ok : bool = sw != null and acc.reduced_motion and panel.shake.disabled and panel.shake.button_pressed
	var cf := ConfigFile.new()
	var saved : bool = cf.load(TEST_PATH) == OK and bool(cf.get_value("accessibility", "reduced_motion", false))
	if panel:
		panel.reset_all()
	var reset_ok : bool = sw != null and !sw.button_pressed and !acc.reduced_motion and !panel.shake.disabled
	check(found and on_ok and saved and reset_ok, "the Accessibility tab's switch turns reduced motion on and saves it, greys the shake switch; reset clears both")
	opts.queue_free()

	# In play: head bob, weapon sway and bob.
	var ib := get_node("/root/InputBindings")
	var player := (load("res://game/player/eft_player.tscn") as PackedScene).instantiate() as EFTPlayer
	get_tree().root.add_child(player)
	await frames(3)
	var bob_on : float = player.WIGGLE_ON_WALKING_INTENSITY
	acc.set_option("reduced_motion", true)
	var bob_still := Vector3(player.WIGGLE_ON_WALKING_INTENSITY, player.WIGGLE_ON_SPRINTING_INTENSITY, player.WIGGLE_ON_CROUCHING_INTENSITY)
	var comfort_kept : bool = is_equal_approx(player.headbob_comfort, ib.headbob)
	acc.set_option("reduced_motion", false)
	check(bob_on > 0.0 and bob_still == Vector3.ZERO and comfort_kept and is_equal_approx(player.WIGGLE_ON_WALKING_INTENSITY, bob_on),
		"head bob: %.3f, none with reduced motion (the head bob option %.1f kept), %.3f again after" % [bob_on, ib.headbob, player.WIGGLE_ON_WALKING_INTENSITY])

	var inv := player.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"baseball_bat", 1))
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item).id == &"baseball_bat":
			inv.use_slot_data(i)
			break
	await seconds(1.2)
	var rig := player.get_node("Neck/Head/FPRig") as FPWeaponRig
	await wait_until(func(): return rig._wielded != null, 2.0)
	var mm := InputEventMouseMotion.new()
	mm.relative = Vector2(120, 40)
	var offsets := []
	for reduced in [false, true]:
		acc.set_option("reduced_motion", reduced)
		rig._sway = Vector2.ZERO
		rig._bob_phase = PI * 0.5
		rig._recoil = 0.0
		rig._input(mm)
		var sway := rig._sway.length()
		rig._apply(0.0)
		var rest := rig.wieldables.position
		rig._apply(3.0)
		var bob := rig.wieldables.position.distance_to(rest)
		rig._recoil = 0.05
		rig._apply(3.0)
		var recoil := rig.wieldables.position.z - rest.z
		offsets.append(Vector3(sway, bob, recoil))
	acc.set_option("reduced_motion", false)
	check(rig._wielded != null and offsets[0].x > 0.0 and offsets[0].y > 0.005 and offsets[1].x == 0.0 and offsets[1].y < 0.00001 and absf(offsets[1].z - 0.05) < 0.0001,
		"the bat's sway %.3f rad and bob %.4f m; with reduced motion %.3f and %.5f, the recoil kept (%.3f m)"
		% [offsets[0].x, offsets[0].y, offsets[1].x, offsets[1].y, offsets[1].z] if offsets.size() == 2 else "no weapon wielded")
	player.queue_free()
	await frames(2)

	acc.reset()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	acc.path = real_path
	acc.load_file()
