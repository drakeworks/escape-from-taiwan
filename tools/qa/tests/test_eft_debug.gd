extends "res://tools/qa/test_case.gd"
## WP-003: developer tools. F3 toggles the overlay (values listed, no processing while hidden); F1 opens
## the console (movement paused; Esc closes it without opening the pause menu); the listed commands work;
## other scripts register commands; an unknown command reports an error; disabled tools do nothing.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"

var dt : Node
var p : EFTPlayer


func _key(code: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = true
	send(ev)
	await frames(2)
	var up := ev.duplicate()
	up.pressed = false
	send(up)
	await frames(2)


func run() -> void:
	dt = get_node("/root/DevTools")
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	p.get_node("SurvivalNeeds").enabled = false
	var builtins := ["help", "tp", "god", "noclip", "time", "give", "spawn", "kill_all", "mode"]
	check(dt.enabled and builtins.all(func(c): return dt.commands.has(c)) and !dt.is_processing(), "DevTools is enabled with the built-in commands and does nothing per frame by default")

	# Overlay.
	await _key(KEY_F3)
	var v : Dictionary = dt.overlay_values()
	await seconds(0.3)
	var text : String = dt.overlay_label.text
	check(dt.is_overlay_open() and dt.is_processing() and v.position.distance_to(p.global_position) < 0.1 and v.mode == "Story" and v.scene == "TaipeiRegion"
		and text.contains("draw calls") and text.contains("primitives") and text.contains("FPS") and text.contains("floor"),
		"F3 shows the overlay: FPS, frame time, draw calls, objects, primitives, position, movement, scene, floor, mode")
	await _key(KEY_F3)
	check(!dt.is_overlay_open() and !dt.is_processing(), "F3 hides it again and processing stops")

	# Console.
	await _key(KEY_F1)
	var opened : bool = dt.is_console_open() and p.is_movement_paused and p.is_showing_ui
	await _key(KEY_ESCAPE)
	check(opened and !dt.is_console_open() and !p.is_movement_paused and !p.is_showing_ui and !get_tree().paused,
		"F1 opens the console and pauses movement; Esc closes it without opening the pause menu")

	# Commands.
	var out : String = dt.run("tp -40 1.2 140")
	await frames(3)
	var tp_ok := p.global_position.distance_to(Vector3(-40, 1.2, 140)) < 0.5
	var pois : String = dt.run("tp list")
	var first_poi := pois.split(", ")[0]
	var out2 : String = dt.run("tp " + first_poi)
	await frames(3)
	var poi_ok := p.global_position.distance_to(TaipeiPOIs.get_poi(first_poi).pos) < 0.5
	check(out.begins_with("teleported") and tp_ok and poi_ok and out2.begins_with("teleported"), "tp <x y z> and tp <poi> (%s) move the player" % first_poi)
	var bad : String = dt.run("fly_to_the_moon")
	var bad_args : String = dt.run("tp somewhere_else")
	check(bad.begins_with("error: unknown command") and bad_args.begins_with("error: unknown point"), "an unknown command or point reports an error (%s)" % bad)
	dt.run("tp -40 1.2 140")
	await frames(3)
	var g : String = dt.run("give bandage 3")
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item).id == &"bandage":
			n += s.quantity
	var gu : String = dt.run("give no_such_item")
	check(g == "gave 3 x bandage" and n == 3 and gu.begins_with("error"), "give puts items in the inventory and rejects unknown ids")
	var pop := PopulationManager.find(get_tree())
	var a0 := pop.alive_total
	var sp : String = dt.run("spawn infected 2")
	await frames(3)
	var a1 := pop.alive_total
	var ka : String = dt.run("kill_all")
	await frames(3)
	check(sp == "spawned 2 infected" and a1 == a0 + 2 and ka.begins_with("killed") and pop.alive_total == 0, "spawn infected 2 and kill_all use the population manager (WP-025 hooks)")
	var god0 := Damageable.god_mode
	dt.run("god")
	var god1 := Damageable.god_mode
	dt.run("god")
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	var tm : String = dt.run("time 19.5")
	check(god1 != god0 and Damageable.god_mode == god0 and is_equal_approx(env.time_of_day, 19.5) and tm.begins_with("time of day"), "god toggles invulnerability; time sets the time of day")
	var nc : String = dt.run("noclip")
	var flying : bool = dt.noclip and !p.is_physics_processing() and dt.is_processing()
	dt.run("noclip")
	check(nc == "noclip on" and flying and !dt.noclip and p.is_physics_processing(), "noclip turns the player's physics off for flying and back on")
	dt.run("mode free_roam")
	var fr := GameMode.is_free_roam()
	dt.run("mode story")
	check(fr and !GameMode.is_free_roam() and dt.run("mode nonsense").begins_with("error"), "mode switches between story and free roam")

	# Registry from other scripts; input through the console's line edit.
	dt.register("qa_echo", func(args: PackedStringArray) -> String: return "echo " + " ".join(args), "qa_echo <text> – test command")
	dt.show_console(true)
	dt.console_input.text = "qa_echo hello taipei"
	dt.console_input.text_submitted.emit(dt.console_input.text)
	await frames(2)
	var printed : String = dt.console_output.get_parsed_text()
	dt.show_console(false)
	check(printed.contains("echo hello taipei") and dt.run("help").contains("qa_echo"), "a command registered by another script runs from the console and appears in help")
	dt.unregister("qa_echo")

	# Disabled.
	dt.enabled = false
	var off : String = dt.run("god")
	await _key(KEY_F3)
	await _key(KEY_F1)
	var nothing : bool = !dt.is_overlay_open() and !dt.is_console_open()
	dt.enabled = true
	check(off.begins_with("error: developer tools are disabled") and nothing, "with the tools disabled, commands are refused and F1 / F3 do nothing")
