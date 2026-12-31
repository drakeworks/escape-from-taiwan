extends Node
## DevTools autoload (WP-003, D-058): a command registry, a debug overlay (F3) and a console (F1).
## WP-233: the test menu ([TestMenu]: the key left of 1, Cmd+T, the pause menu, the title) and "something's wrong here" (B, Cmd+B: [BugReport]). No F key is needed for anything:
## on a Mac's laptop they are the sound and the brightness.
## Off when the project setting "escape_from_taiwan/debug/enabled" is false (release exports).
##
## Other scripts add commands without touching the console:
##     DevTools.register("name", func(args: PackedStringArray) -> String: return "done", "usage – help")
## A command returns the text the console prints; start it with "error:" to report a failure.

signal command_run(line: String, output: String)

const SETTING := "escape_from_taiwan/debug/enabled"
const NOCLIP_SPEED := 12.0
const NOCLIP_FAST := 60.0
const OVERLAY_INTERVAL := 0.25

## name -> {"callable": Callable, "help": String}
var commands := {}
var enabled := true
var switches : TestSwitches
## A place ([TestPlaces]) to be put at once the region it is in stands.
var pending_place := ""
var noclip := false
var overlay : CanvasLayer
var overlay_label : Label
var console : CanvasLayer
var console_input : LineEdit
var console_output : RichTextLabel
var history : PackedStringArray = []
var _history_i := -1
var _overlay_t := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	enabled = bool(ProjectSettings.get_setting(SETTING, true))
	set_process(false)
	if !enabled:
		return
	_register_builtins()
	switches = TestSwitches.new()
	add_child(switches)
	CogitoSceneManager.scene_changed.connect(_on_scene)
	get_tree().node_added.connect(_on_node)


## The title is seen (it calls this): the game as it is again, the player's own saves.
func at_title() -> void:
	if !enabled:
		return
	pending_place = ""
	switches.all_off()
	StoryChapters.leave(get_tree())


## The pause menu gets an entry for the test menu, above "Back to the main menu" (WP-233).
func _on_node(n: Node) -> void:
	if n.name == &"PauseMenu" and n is Control:
		n.ready.connect(_into_pause.bind(n), CONNECT_ONE_SHOT)


func _into_pause(menu: Control) -> void:
	var options := menu.find_child("OptionsButton", true, false) as Button
	if options == null or options.get_parent().has_node(^"TestMenuButton"):
		return
	var b := Button.new()
	if options.get_script():
		b.set_script(options.get_script())
	b.name = "TestMenuButton"
	b.text = "Test menu"
	b.theme_type_variation = options.theme_type_variation
	b.custom_minimum_size = options.custom_minimum_size
	b.size_flags_horizontal = options.size_flags_horizontal
	b.alignment = options.alignment
	options.get_parent().add_child(b)
	options.get_parent().move_child(b, options.get_index() + 1)
	b.pressed.connect(func() -> void:
		var m := open_menu()
		if m:
			m.closed.connect(func() -> void:
				if is_instance_valid(b) and b.is_visible_in_tree():
					b.grab_focus.call_deferred()))


func _on_scene(scene: Node) -> void:
	var fc := FreeCamera.current(get_tree())
	if fc:
		fc.queue_free()
	if noclip:
		noclip = false          # (another body now)
		_update_process()
	if scene == null or pending_place == "":
		return
	var f := TestPlaces.find(pending_place)
	for i in 60:                # after the way into the region has put him where it ends
		await get_tree().process_frame
		if !is_instance_valid(scene) or !scene.is_inside_tree():
			return
	if !f.is_empty() and pending_place == String(f[1].id):
		pending_place = ""
		TestPlaces.put(get_tree(), f[1])


#region Registry
func register(name: String, callable: Callable, help := "") -> void:
	commands[name] = {"callable": callable, "help": help}


func unregister(name: String) -> void:
	commands.erase(name)


## Runs one console line; returns its output (also printed in the console).
func run(line: String) -> String:
	line = line.strip_edges()
	if line == "":
		return ""
	var parts := line.split(" ", false)
	var name := parts[0].to_lower()
	var args := parts.slice(1)
	var out := ""
	if !enabled:
		out = "error: developer tools are disabled (%s)" % SETTING
	elif !commands.has(name):
		out = "error: unknown command '%s' (type help)" % name
	else:
		var r = commands[name].callable.call(args)
		out = str(r) if r != null else ""
	history.append(line)
	_history_i = -1
	_print("> " + line)
	if out != "":
		_print(out)
	command_run.emit(line, out)
	return out
#endregion


#region Built-in commands
func _player() -> PlayerController:
	return get_tree().get_first_node_in_group(&"Player") as PlayerController


func _register_builtins() -> void:
	register("help", _cmd_help, "help – list commands")
	register("tp", _cmd_tp, "tp <x> <y> <z> | tp <poi> | tp list – teleport")
	register("god", _cmd_god, "god – toggle invulnerability")
	register("noclip", _cmd_noclip, "noclip – toggle flying through walls (WASD, jump up, crouch down, sprint fast)")
	register("time", _cmd_time, "time <hour> – set the time of day (0-24)")
	register("weather", _cmd_weather, "weather clear|overcast|rain – set the weather now (story mode)")
	register("give", _cmd_give, "give <item_id> [n] – put items in the inventory")
	register("spawn", _cmd_spawn, "spawn infected|walker|runner|brute|crawler|patient [n] – put some 6 m in front of you")
	register("kill_all", _cmd_kill_all, "kill_all – kill every infected of the population")
	register("menu", func(_a: PackedStringArray) -> String: return "" if TestMenu.open(get_tree()) else "error: no menu", "menu – open the test menu")
	register("chapter", _cmd_chapter, "chapter <mission>|list – begin from there in the story, in a slot of its own")
	register("place", _cmd_place, "place <id>|list – go to a known place, in any region")
	register("on", _cmd_switch.bind(true), "on <switch>|list – god needs ammo unseen frozen no_new noclip no_hud numbers")
	register("off", _cmd_switch.bind(false), "off <switch>|all")
	register("heal", func(_a: PackedStringArray) -> String: return switches.heal(), "heal – full health, fed and rested")
	register("powers", func(_a: PackedStringArray) -> String: return switches.all_powers(), "powers – all of them")
	register("infection", func(a: PackedStringArray) -> String: return switches.set_infection(a[0].to_float()) if a.size() == 1 and a[0].is_valid_float() else "error: usage: infection <0-100>", "infection <0-100>")
	register("slow", _cmd_slow, "slow <pace> – 1 is normal, 0.25 a quarter")
	register("camera", func(_a: PackedStringArray) -> String: return "free camera" if FreeCamera.start(get_tree()) else "error: no camera here", "camera – fly about, Zhen stays")
	register("report", _cmd_report, "report [what is wrong] – picture, place, mission and state in one file")
	register("mode", _cmd_mode, "mode story|free_roam – switch game mode (takes full effect on the next load)")


func _cmd_help(_a: PackedStringArray) -> String:
	var names := commands.keys()
	names.sort()
	var lines := PackedStringArray()
	for n in names:
		lines.append(commands[n].help if commands[n].help != "" else n)
	return "\n".join(lines)


func _cmd_tp(a: PackedStringArray) -> String:
	var p := _player()
	if p == null:
		return "error: no player"
	if a.size() == 1 and a[0] == "list":
		return ", ".join(TaipeiPOIs.all().map(func(poi): return String(poi.id)))
	var pos : Vector3
	var label := ""
	if a.size() == 3 and a[0].is_valid_float() and a[1].is_valid_float() and a[2].is_valid_float():
		pos = Vector3(a[0].to_float(), a[1].to_float(), a[2].to_float())
		label = str(pos)
	elif a.size() == 1:
		var poi := TaipeiPOIs.get_poi(a[0])
		if poi.is_empty():
			return "error: unknown point '%s' (tp list)" % a[0]
		for st in get_tree().get_nodes_in_group(&"t101_streamer"):
			(st as T101FloorStreamer).load_now(poi.get("keys", []))
		pos = poi.pos
		label = String(poi.label)
	else:
		return "error: usage: tp <x> <y> <z> | tp <poi> | tp list"
	p.velocity = Vector3.ZERO
	p.global_position = pos
	return "teleported to %s" % label


func _cmd_god(_a: PackedStringArray) -> String:
	Damageable.god_mode = !Damageable.god_mode
	return "god mode %s" % ("on" if Damageable.god_mode else "off")


func _cmd_noclip(_a: PackedStringArray) -> String:
	var p := _player()
	if p == null:
		return "error: no player"
	var fr := p.get_node_or_null(^"FreeRoam")
	if fr and fr.has_method("set_noclip"):
		fr.set_noclip(!fr.noclip)
		return "noclip %s (free roam)" % ("on" if fr.noclip else "off")
	noclip = !noclip
	p.set_physics_process(!noclip)
	p.velocity = Vector3.ZERO
	_update_process()
	return "noclip %s" % ("on" if noclip else "off")


func _cmd_weather(args: PackedStringArray) -> String:
	var w := Weather.find(get_tree())
	if w == null:
		return "no weather here (story mode only)"
	var i := Weather.STATE_NAMES.find(StringName(args[0])) if args.size() > 0 else -1
	if i < 0:
		return "weather: %s (rain %.2f, wet %.2f) – usage: weather clear|overcast|rain|fog|storm" % [Weather.STATE_NAMES[w.state], w.rain, w.wetness]
	w.set_state(i, true, 1.0 if i in [Weather.State.RAIN, Weather.State.STORM] else 0.0, Weather.BLOCK_HOURS)   # holds for a block
	return "weather: " + args[0]


func _cmd_time(a: PackedStringArray) -> String:
	if a.size() != 1 or !a[0].is_valid_float():
		return "error: usage: time <hour>"
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env == null:
		return "error: no environment controller in this scene"
	env.set_time_of_day(clampf(a[0].to_float(), 0.0, 24.0))
	return "time of day %.2f" % env.time_of_day


func _cmd_give(a: PackedStringArray) -> String:
	if a.is_empty():
		return "error: usage: give <item_id> [n]"
	var p := _player()
	var id := StringName(a[0])
	if !ItemDatabase.has_item(id):
		return "error: unknown item '%s'" % a[0]
	var n := a[1].to_int() if a.size() > 1 and a[1].is_valid_int() else 1
	if p == null or !("inventory_data" in p):
		return "error: no player inventory"
	var given := 0
	var stack : int = maxi(ItemDatabase.get_item(id).stack_size, 1) if ItemDatabase.get_item(id).is_stackable else 1
	while given < n:
		var q := mini(stack, n - given)
		if !p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, q)):
			break
		given += q
	return "gave %d x %s" % [given, a[0]] + ("" if given == n else " (inventory full)")


func _cmd_spawn(a: PackedStringArray) -> String:
	if a.is_empty() or !(a[0] in ["infected", "walker", "runner", "brute", "crawler", "patient"]):
		return "error: usage: spawn infected|walker|runner|brute|crawler|patient [n]"
	var kind : InfectedSettings = null
	for k : Array in TestMenu.KINDS:
		if String(k[0]).to_lower() == a[0]:
			kind = load(k[1])
	var pop := PopulationManager.find(get_tree())
	var p := _player()
	if pop == null or p == null:
		return "error: no population manager in this scene"
	var n := a[1].to_int() if a.size() > 1 and a[1].is_valid_int() else 1
	var map : RID = p.get_world_3d().navigation_map
	var fwd := -p.global_transform.basis.z
	fwd.y = 0.0
	var spawned := 0
	for i in n:
		var side := fwd.normalized().cross(Vector3.UP) * (float(i) - float(n - 1) * 0.5) * 1.2
		var pt := NavigationServer3D.map_get_closest_point(map, p.global_position + fwd.normalized() * 6.0 + side)
		var inf := pop.spawn_at(pt)
		if inf:
			spawned += 1
			if kind and inf.settings != kind:
				inf.settings = kind
				inf.apply_settings()
	return "spawned %d %s" % [spawned, a[0]]


func _cmd_chapter(a: PackedStringArray) -> String:
	if a.size() != 1 or a[0] == "list":
		return ", ".join(StoryChapters.ids())
	return StoryChapters.begin(get_tree(), a[0])


func _cmd_place(a: PackedStringArray) -> String:
	if a.size() != 1 or a[0] == "list":
		var out := PackedStringArray()
		for r : Array in TestPlaces.regions():
			out.append("%s: %s" % [r[1], ", ".join((r[2] as Array).map(func(p: Dictionary) -> String: return String(p.id)))])
		return "\n".join(out)
	return TestPlaces.go(get_tree(), a[0])


func _cmd_switch(a: PackedStringArray, yes: bool) -> String:
	if a.size() == 1 and a[0] == "all" and !yes:
		switches.all_off()
		return "everything is off"
	if a.size() != 1 or !TestSwitches.NAMES.has(a[0]):
		return ", ".join(TestSwitches.NAMES.keys().map(func(k: String) -> String: return k + (" (on)" if switches.is_on(k) else "")))
	switches.set_on(a[0], yes)
	return "%s: %s" % [TestSwitches.NAMES[a[0]][0], "on" if yes else "off"]


func _cmd_slow(a: PackedStringArray) -> String:
	if a.size() != 1 or !a[0].is_valid_float():
		return "error: usage: slow <pace> (1 is normal)"
	Engine.time_scale = clampf(a[0].to_float(), 0.02, 8.0)
	return "the world runs at %s" % str(Engine.time_scale)


func _cmd_report(a: PackedStringArray) -> String:
	var path := BugReport.write(get_tree(), BugReport.picture(get_tree()), BugReport.facts(get_tree()), " ".join(a))
	return "saved " + path if path != "" else "error: the file could not be written"


func _cmd_kill_all(_a: PackedStringArray) -> String:
	var pop := PopulationManager.find(get_tree())
	if pop == null:
		return "error: no population manager in this scene"
	return "killed %d infected" % pop.kill_all()


func _cmd_mode(a: PackedStringArray) -> String:
	if a.size() != 1 or !(a[0] in ["story", "free_roam"]):
		return "error: usage: mode story|free_roam"
	GameMode.set_mode(GameMode.Mode.FREE_ROAM if a[0] == "free_roam" else GameMode.Mode.STORY)
	return "mode %s (reload the region for every effect)" % GameMode.mode_name()
#endregion


#region Keys
const MENU_KEYS := [KEY_QUOTELEFT, KEY_ASCIITILDE, KEY_SECTION, 0xB1]       # ` ~ § ±


## The test menu's key: the one left of 1, whatever is printed on it (` ~ on an American keyboard; on a European Mac § ±, and there ` sits beside the left Shift: both do), or Cmd+T.
func is_menu_key(event: InputEvent) -> bool:
	var k := event as InputEventKey
	if k == null or !k.pressed or k.echo:
		return false
	if k.is_action_pressed(&"dev_menu"):
		return true
	if int(k.keycode) in MENU_KEYS or int(k.physical_keycode) in MENU_KEYS:
		return true
	return k.meta_pressed and (k.keycode == KEY_T or k.physical_keycode == KEY_T)


## "Something's wrong here": B, or Cmd+B.
func is_report_key(event: InputEvent) -> bool:
	var k := event as InputEventKey
	if k == null or !k.pressed or k.echo or k.ctrl_pressed or k.alt_pressed:
		return false
	return k.is_action_pressed(&"dev_report") or (k.meta_pressed and (k.keycode == KEY_B or k.physical_keycode == KEY_B))


## Whether a letter now goes into a text, not to the game.
func _writing() -> bool:
	var f := get_viewport().gui_get_focus_owner()
	return f is LineEdit or f is TextEdit


func open_menu(page := "") -> TestMenu:
	if !enabled or CogitoSceneManager.is_loading:
		return null
	if is_console_open():
		show_console(false)
	return TestMenu.open(get_tree(), page)
#endregion


#region Overlay (F3) and console (F1)
func _input(event: InputEvent) -> void:
	if !enabled:
		return
	if !_writing() and TestMenu.current(get_tree()) == null and (is_menu_key(event) or is_report_key(event)):
		var fc := FreeCamera.current(get_tree())
		if fc and is_menu_key(event):
			fc.stop()
		else:
			open_menu("report" if is_report_key(event) else "")
		get_viewport().set_input_as_handled()
		return
	if is_console_open():
		if event.is_action_pressed(&"menu") or event.is_action_pressed(&"dev_console"):
			show_console(false)
			get_viewport().set_input_as_handled()
		elif event is InputEventKey and event.pressed and (event.keycode == KEY_UP or event.keycode == KEY_DOWN):
			_browse_history(-1 if event.keycode == KEY_UP else 1)
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"dev_overlay"):
		show_overlay(!is_overlay_open())
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"dev_console") and !get_tree().paused:
		show_console(true)
		get_viewport().set_input_as_handled()


func is_overlay_open() -> bool:
	return overlay != null and overlay.visible


func is_console_open() -> bool:
	return console != null and console.visible


func show_overlay(on: bool) -> void:
	if on and overlay == null:
		_build_overlay()
	if overlay:
		overlay.visible = on
	_overlay_t = 0.0
	_update_process()
	if on:
		refresh_overlay()


func show_console(on: bool) -> void:
	if !enabled:
		return
	if on and console == null:
		_build_console()
	if console == null:
		return
	console.visible = on
	var p := _player()
	if p:
		# Movement and gameplay input pause while typing (survival timers stop on is_showing_ui too).
		p.is_showing_ui = on
		if on:
			p._on_pause_movement()
		else:
			p._on_resume_movement()
	if on:
		console_input.clear()
		console_input.grab_focus()
	else:
		console_input.release_focus()


func _update_process() -> void:
	set_process(is_overlay_open() or noclip)


func _process(delta: float) -> void:
	if noclip:
		_noclip_step(delta)
	if is_overlay_open():
		_overlay_t -= delta
		if _overlay_t <= 0.0:
			_overlay_t = OVERLAY_INTERVAL
			refresh_overlay()


func _noclip_step(delta: float) -> void:
	var p := _player()
	if p == null or get_tree().paused or p.is_showing_ui:
		return
	var input := Input.get_vector("left", "right", "forward", "back")
	var basis := p.camera.global_transform.basis if p.camera else p.global_transform.basis
	var dir := basis * Vector3(input.x, 0, input.y)
	if Input.is_action_pressed("jump"):
		dir += Vector3.UP
	if Input.is_action_pressed("crouch"):
		dir += Vector3.DOWN
	if dir.length() > 1.0:
		dir = dir.normalized()
	p.global_position += dir * (NOCLIP_FAST if Input.is_action_pressed("sprint") else NOCLIP_SPEED) * delta


## Current overlay values (tests read them).
func overlay_values() -> Dictionary:
	var p := _player()
	var scene := get_tree().current_scene
	var floor_name := "-"
	for st in get_tree().get_nodes_in_group(&"t101_streamer"):
		if st.has_method("current_floor_name"):
			floor_name = st.current_floor_name()
	return {
		"fps": Engine.get_frames_per_second(),
		"frame_ms": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		"physics_ms": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
		"draw_calls": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"objects": int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		"primitives": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		"position": p.global_position if p else Vector3.ZERO,
		"movement": String(p.get_movement_state()) if p and p.has_method("get_movement_state") else "-",
		"scene": String(scene.name) if scene else "-",
		"floor": floor_name,
		"mode": GameMode.mode_name(),
	}


func refresh_overlay() -> void:
	if overlay_label == null:
		return
	var v := overlay_values()
	overlay_label.text = "FPS %d   frame %.2f ms   physics %.2f ms\ndraw calls %d   objects %d   primitives %d\npos %s   %s\nscene %s   floor %s   mode %s" % [
		v.fps, v.frame_ms, v.physics_ms, v.draw_calls, v.objects, v.primitives,
		"(%.1f, %.1f, %.1f)" % [v.position.x, v.position.y, v.position.z], v.movement, v.scene, v.floor, v.mode]


func _build_overlay() -> void:
	overlay = CanvasLayer.new()
	overlay.name = "DebugOverlay"
	overlay.layer = 50
	overlay.visible = false
	add_child(overlay)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.6)
	sb.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	panel.position = Vector2(12, 110)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(panel)
	overlay_label = Label.new()
	overlay_label.add_theme_font_size_override("font_size", 14)
	overlay_label.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
	panel.add_child(overlay_label)


func _build_console() -> void:
	console = CanvasLayer.new()
	console.name = "DevConsole"
	console.layer = 60
	console.visible = false
	add_child(console)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.02, 0.04, 0.85)
	sb.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.custom_minimum_size = Vector2(0, 300)
	console.add_child(panel)
	var v := VBoxContainer.new()
	panel.add_child(v)
	console_output = RichTextLabel.new()
	console_output.scroll_following = true
	console_output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	console_output.add_theme_font_size_override("normal_font_size", 14)
	v.add_child(console_output)
	console_input = LineEdit.new()
	console_input.placeholder_text = "command (help)"
	console_input.text_submitted.connect(func(t: String):
		run(t)
		console_input.clear())
	v.add_child(console_input)
	_print("Developer console – type help. F1 or Esc closes.")


func _print(text: String) -> void:
	if console_output:
		console_output.append_text(text.replace("[", "[lb]") + "\n")


func _browse_history(step: int) -> void:
	if history.is_empty():
		return
	_history_i = clampi((history.size() if _history_i < 0 else _history_i) + step, 0, history.size() - 1)
	console_input.text = history[_history_i]
	console_input.caret_column = console_input.text.length()
#endregion
