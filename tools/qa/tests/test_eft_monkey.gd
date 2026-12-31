extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## Monkey test (the post-polish bug hunt): a seeded random player presses the game's own actions for minutes at a
## time — walking, sprinting, jumping, crouching, attacking, interacting, switching quick slots, reloading, throwing,
## using powers, the flashlight, the camera, opening and closing the inventory, map, journal and pause menu — in
## Taipei with the infected spawning, then in Keelung. Every half second it checks what must always hold:
## - the player exists, its position is finite and above the world's floor (no fall through the ground);
## - health, stamina and the needs are finite and within their range;
## - the game is not left paused or behind a menu for long after the last menu key (no stuck UI);
## - the frame never stalls for more than two seconds.
## At the end every menu is closed and the game must be playable: not paused, no UI showing, the player moving
## when told to. Script errors fail the run (the runner checks the log). The seed is fixed (1234) so the QA runs the
## same play each time; MONKEY_SEED=<n> plays another, and a failure prints its seed.

const MINUTES_PER_REGION := 3.0
const ACTIONS := [&"forward", &"back", &"left", &"right", &"jump", &"crouch", &"sprint", &"interact", &"interact2",
	&"action_primary", &"action_secondary", &"quickslot_1", &"quickslot_2", &"quickslot_3", &"quickslot_4", &"reload",
	&"melee", &"throw", &"power_use", &"power_cycle", &"flashlight", &"camera_toggle", &"zoom_in", &"zoom_out", &"free_look"]
## Keys that open a screen: pressed now and then, and pressed again (or Escape) a moment later.
const MENU_KEYS := [&"inventory", &"map", &"journal", &"menu"]
const FLOOR_Y := -30.0

var rng := RandomNumberGenerator.new()
var held := {}            # action -> release time (s)
var menu_open_at := -1.0  # when the last menu key was pressed
var problems := []
var now := 0.0
var worst_frame := 0.0
var stuck := false
var presses := 0
var screens_seen := 0
var menus_missed := []
var last_keys := []
var _where := ""
var start_misses := 0
var walked := 0.0
var _last_pos := Vector3.INF


## Through the viewport (press/release: the polled state and the event), as a key would.
func _press(action: StringName, pressed: bool) -> void:
	if pressed:
		last_keys.append(String(action))
		if last_keys.size() > 8:
			last_keys.pop_front()
		press(String(action))
	else:
		release(String(action))


func _release_all() -> void:
	for a in held.keys():
		_press(a, false)
	held.clear()


func _note(what: String) -> void:
	if problems.size() < 30:
		problems.append("%.1fs %s" % [now, what])
		print("MONKEY problem: ", problems[-1])


## The visible full-size controls that run now: what is on screen (for the report).
func _screens() -> Array:
	var out := []
	var vp := get_tree().root.get_visible_rect().size
	for n : Control in get_tree().current_scene.find_children("*", "Control", true, false):   # (walking 30,000 nodes here stalled the frame it measured)
		if n.is_visible_in_tree() and n.size.x >= vp.x * 0.4 and n.can_process() and !(n.get_parent() is Control):
			out.append(String(n.name) + "(" + (n.get_script().resource_path.get_file() if n.get_script() else n.get_class()) + ")")
			if out.size() >= 8:
				break
	return out


func _finite(v: Vector3) -> bool:
	return is_finite(v.x) and is_finite(v.y) and is_finite(v.z)


func _check_state(label: String) -> void:
	var p := find_player() as EFTPlayer
	if p == null or !is_instance_valid(p):
		_note("%s: no player" % label)
		return
	if !_finite(p.global_position):
		_note("%s: player position not finite %s" % [label, p.global_position])
	elif p.global_position.y < FLOOR_Y:
		_note("%s: player fell through the world at %s" % [label, p.global_position])
	for a in p.player_attributes:
		var v : float = a.value_current
		if !is_finite(v) or v < -0.01 or v > a.value_max + 0.01:
			_note("%s: attribute %s out of range: %s / %s" % [label, a.attribute_name, v, a.value_max])
	# A screen up (a menu key, or a dialogue or prompt the monkey walked into): after 8 s, Escape must close it.
	var ui_up := _up()
	if _last_pos != Vector3.INF and _finite(p.global_position):
		walked += minf(p.global_position.distance_to(_last_pos), 20.0)
	_last_pos = p.global_position
	if !ui_up:
		menu_open_at = -1.0
	elif menu_open_at < 0.0:
		menu_open_at = now
	elif now - menu_open_at > 8.0:
		stuck = true


## Something is on screen over the game: paused, the player behind a UI, or a full-size screen that was not there
## when the region started (the map and the journal keep the world running).
func _up() -> bool:
	var p := find_player()
	if p == null:
		return false
	if get_tree().paused or bool(p.get("is_showing_ui")):
		return true
	return !_overlays().is_empty()


## The screens that leave the world running: the map, the standing, routes and journal pages.
func _overlays() -> Array:
	var out := []
	var scene := get_tree().current_scene
	for n : Node in scene.find_children("*", "CanvasLayer", true, false) + scene.find_children("*", "Control", true, false):
		if (n is WorldMap or n is StandingPanel or n is RoutesPanel or n is JournalPanel) and n.call("is_open"):
			out.append(String(n.name))
	return out


## The Escape key itself (every action bound to it: menu, ui_cancel), as the polled state and the event.
func _escape() -> void:
	for down in [true, false]:
		var k := InputEventKey.new()
		k.keycode = KEY_ESCAPE
		k.physical_keycode = KEY_ESCAPE
		k.pressed = down
		Input.parse_input_event(k)
		send(k)
		await frames(2)


## Closes whatever is open: first the menu action alone (a pad's Start), then Escape until the game runs. A screen
## that only Escape closes is noted (printed, not failed): a pad player would need B for it.
func _close_menus() -> void:
	if _up():
		var up := _screens() + _overlays()
		_press(&"menu", true)
		await frames(2)
		_press(&"menu", false)
		await frames(10)
		if _up():
			print("MONKEY note: Start (menu) did not close %s (still up: paused %s, %s)" % [up, get_tree().paused, _overlays()])
			start_misses += 1
	for i in 6:
		if !_up():
			return
		last_keys.append("Escape")
		await _escape()
		await frames(10)


## frames(), each of them timed: a stall is one frame's, not a whole menu's opening, use and closing (0249).
func frames(n: int) -> void:
	for i in n:
		var t := Time.get_ticks_msec()
		await get_tree().process_frame
		var dt := (Time.get_ticks_msec() - t) / 1000.0
		worst_frame = maxf(worst_frame, dt)
		if dt > 2.0:
			_note("%s: a frame took %.1f s after %s" % [_where, dt, last_keys.slice(-3)])


func _monkey(label: String, minutes: float) -> void:
	var end := now + minutes * 60.0
	var next_check := now
	var next_menu := now + rng.randf_range(10.0, 25.0)
	var last_ms := Time.get_ticks_msec()
	_where = label
	while now < end:
		await frames(1)
		var ms := Time.get_ticks_msec()
		now += minf((ms - last_ms) / 1000.0, 0.25)
		last_ms = ms
		# Release held actions whose time is up.
		for a in held.keys():
			if now >= held[a]:
				_press(a, false)
				held.erase(a)
		# Press something new now and then; movement is held longer.
		if rng.randf() < 0.12:
			var a : StringName = ACTIONS[rng.randi() % ACTIONS.size()]
			if !held.has(a):
				_press(a, true)
				presses += 1
				var move := a in [&"forward", &"back", &"left", &"right", &"sprint", &"crouch"]
				held[a] = now + (rng.randf_range(0.5, 3.0) if move else rng.randf_range(0.05, 0.3))
		# Look around (the camera's yaw), as a mouse would.
		var p := find_player()
		if p and rng.randf() < 0.2:
			p.rotate_y(rng.randf_range(-0.15, 0.15))
		# A menu now and then: open, poke at it, close.
		if now >= next_menu:
			_release_all()
			var m : StringName = MENU_KEYS[rng.randi() % MENU_KEYS.size()]
			menu_open_at = now
			_press(m, true)
			await frames(2)
			_press(m, false)
			await frames(3)
			if _up():
				screens_seen += 1
			else:
				menus_missed.append(String(m))
			for i in rng.randi_range(2, 6):
				await frames(rng.randi_range(3, 12))
				var k : StringName = [&"forward", &"back", &"left", &"right", &"interact", &"ui_next_tab", &"ui_prev_tab", &"inventory_move_item", &"inventory_use_item"][rng.randi() % 9]
				_press(k, true)
				await frames(2)
				_press(k, false)
			await frames(rng.randi_range(5, 30))
			if rng.randf() < 0.5:
				_press(m, true)
				await frames(2)
				_press(m, false)
			await _close_menus()
			next_menu = now + rng.randf_range(10.0, 25.0)
		if now >= next_check:
			next_check = now + 0.5
			_check_state(label)
		if stuck:
			stuck = false
			_release_all()
			await _close_menus()
			var pl := find_player()
			if pl and _up():
				_note("%s: a screen stays up and Escape does not close it (paused %s, ui %s; on screen: %s; last keys %s)" % [label, get_tree().paused, pl.get("is_showing_ui"), _screens(), last_keys])
				# Get out the hard way so the run goes on.
				get_tree().paused = false
				pl.set("is_showing_ui", false)
			menu_open_at = -1.0
	_release_all()
	await _close_menus()
	menu_open_at = -1.0


func _playable(label: String) -> void:
	await frames(10)
	var p := find_player() as EFTPlayer
	var calm := p != null and !get_tree().paused and !bool(p.get("is_showing_ui"))
	var moved := false
	if calm:
		var at := p.global_position
		_press(&"forward", true)
		for i in 4:
			p.rotate_y(PI / 2.0)   # some way must be open
			await seconds(0.6)
			if p.global_position.distance_to(at) > 0.5:
				moved = true
				break
		_press(&"forward", false)
	check(calm and moved, "%s after the monkey: not paused, no menu showing, the player walks (paused %s, ui %s, moved %s)" % [label,
		get_tree().paused, p.get("is_showing_ui") if p else "-", moved])


func run() -> void:
	# A fixed seed in the QA (the same run every time); MONKEY_SEED=<n> replays or explores another.
	var seed_ := int(OS.get_environment("MONKEY_SEED")) if OS.get_environment("MONKEY_SEED") != "" else 1234
	rng.seed = seed_
	print("MONKEY seed ", seed_)
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true      # deaths have their own tests; here the monkey must keep playing
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.switch_active_slot_to("qa_monkey_%d" % OS.get_process_id())
	CogitoSceneManager.saving_enabled = false
	for r in [[&"taipei", "res://game/world/regions/taipei/taipei_region.tscn", "Taipei"], [&"keelung", "res://game/world/regions/keelung/keelung_region.tscn", "Keelung"]]:
		var before := _scene_id()
		CogitoSceneManager.start_new_game(r[1])
		await wait_until(func(): return _scene_id() != before and find_player() != null, 150.0)
		await seconds(3.0)
		_last_pos = Vector3.INF
		await _monkey(r[2], MINUTES_PER_REGION)
		await _playable(r[2])
	CogitoSceneManager.saving_enabled = true
	print("MONKEY Start left %d screens open" % start_misses)
	print("MONKEY worst frame %.2f s, %d presses, %d screens opened, %.0f m moved" % [worst_frame, presses, screens_seen, walked])
	check(presses > 200 and screens_seen >= 6 and walked > 50.0, "the monkey played: %d presses, %d screens opened (keys that opened none: %s), %.0f m moved" % [presses, screens_seen, menus_missed, walked])
	check(problems.is_empty(), "%.0f minutes of random play (seed %d): the player stays in the world, values in range, no stuck menu, no stall%s" % [
		MINUTES_PER_REGION * 2, seed_, "" if problems.is_empty() else " — %d problems, first: %s" % [problems.size(), "; ".join(problems.slice(0, 4))]])
