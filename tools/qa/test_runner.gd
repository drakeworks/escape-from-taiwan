extends Node
## Runs one functional test script inside a live SceneTree (autoloads available).
## Usage: godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/tests/test_x.gd
## A test script extends tools/qa/test_case.gd and implements `func run() -> void` (may await).

const HOST_NAME := "QARunnerHost"


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		get_window().size = Vector2i(1280, 720)   # without a screen the window is 64 dots square, and a pointer's place means nothing (WP-207)
	# The runner scene is the current scene, and a test that changes scenes for real (e.g. New Game through
	# CogitoSceneManager) frees it, which would kill this coroutine and the watchdog: the process would
	# never print a result or quit. Run from a host node outside the current scene instead.
	if name != HOST_NAME:
		var host := Node.new()
		host.set_script(get_script())
		host.name = HOST_NAME
		get_tree().root.add_child.call_deferred(host)
		return
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		print("TEST FAIL no test script given")
		get_tree().quit(1)
		return
	_run.call_deferred(args[0])


func _run(path: String) -> void:
	var script: Script = load(path)
	if script == null:
		print("TEST FAIL cannot load ", path)
		get_tree().quit(1)
		return
	if !script.can_instantiate():
		print("TEST FAIL cannot instantiate (parse error?) ", path)
		get_tree().quit(1)
		return
	# Hard timeout so a broken test never hangs the suite: 240 s, or the test's own "## QA_TIMEOUT: <s>" line less
	# 20 s (WP-190), so the runner reports it before the shell's limit cuts it off.
	var limit := 240.0
	var m := RegEx.create_from_string("(?m)^## QA_TIMEOUT: (\\d+)").search(FileAccess.get_file_as_string(path))
	if m:
		limit = maxf(240.0, m.get_string(1).to_float() - 20.0)
	get_tree().create_timer(limit, true, false, true).timeout.connect(func():
		print("TEST FAIL timeout ", path)
		get_tree().quit(1))
	# Infected population (WP-025): no automatic spawning unless a test enables it on its manager, so
	# the tests that walk around Xinyi South are not ambushed.
	PopulationManager.default_auto_spawn = false
	StreetDirector.auto_run = false   # WP-250: nobody is sent after the player but in tests that ask for it
	XinyiSouth.auto_start_missions = false   # WP-040: the first mission starts only in tests that ask for it
	FamiWayPrologue.auto_run = false   # WP-071: story scenes run only in tests that start them
	Act1Director.auto_run = false
	Act2Director.auto_run = false   # WP-076
	SmallScenes.auto_run = false
	KaoAlong.auto_run = false
	Act3Director.auto_run = false   # WP-078
	Act3Tamsui.auto_run = false     # WP-079 stage 3
	Act3Keelung.auto_run = false    # WP-080
	StorySequence.fast = false
	CogitoSceneManager.reload_on_load = false   # WP-197: applied in place at once; the mission bots turn it on
	TaipeiRegion.story_clock = false   # WP-130: fixed 11:00 unless a test turns the story clock on
	get_node("/root/EFTSave").autosave_on_region_change = false   # WP-041: only the save tests autosave
	# WP-178 (KI-041): the headless renderer's null-mesh errors, kept out of the logs (see HeadlessMeshKeeper).
	var keeper : HeadlessMeshKeeper = null
	if HeadlessMeshKeeper.active():
		keeper = HeadlessMeshKeeper.new()
		keeper.name = "HeadlessMeshKeeper"
		get_tree().root.add_child(keeper)
	var test: Node = script.new()
	test.name = "TestCase"
	get_tree().root.add_child(test)
	print("TEST START ", path)
	await test.run()
	if test.failed:
		print("TEST FAIL ", path, " (", test.fail_count, " failed checks)")
	else:
		print("TEST PASS ", path)
	await get_tree().process_frame
	if is_instance_valid(keeper):
		keeper.before_quit()
	get_tree().quit(1 if test.failed else 0)
