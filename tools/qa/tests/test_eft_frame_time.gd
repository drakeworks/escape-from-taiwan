extends "res://tools/qa/test_case.gd"
## WP-161 (D-234): the frame-rate readout for measuring real hardware (KI-004).
## - Accessibility.show_frame_rate: off by default, saved, loaded, reset.
## - FrameTimeOverlay (an autoload, not DevTools, so it works in release exports) shows fps, the average and the
##   worst frame time of the last second while the option is on, and nothing while it is off.
## - The Accessibility tab has the switch ("ShowFrameRate"); reset clears it.
## - The readout sits in the top-right corner, clear of the subtitles at the bottom.

const TEST_PATH := "user://test_frame_time.cfg"


func run() -> void:
	var acc := get_node("/root/Accessibility")
	var real_path : String = acc.path
	acc.path = TEST_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	acc.reset()
	var ov := get_node("/root/FrameTimeOverlay") as CanvasLayer
	check(ov != null and !acc.show_frame_rate and !ov.visible, "the frame-rate readout is off by default")

	acc.set_option("show_frame_rate", true)
	await seconds(1.6)
	var text : String = ov.label.text
	var sane : bool = ov.fps > 0.0 and ov.avg_ms > 0.0 and ov.worst_ms >= ov.avg_ms - 0.001
	check(ov.visible and text.contains("fps") and text.contains("avg") and text.contains("worst") and sane,
		"on: the readout shows the frame rate and frame times (%s)" % text)
	var cf := ConfigFile.new()
	cf.load(TEST_PATH)
	acc.show_frame_rate = false
	acc.load_file()
	check(bool(cf.get_value("accessibility", "show_frame_rate", false)) and acc.show_frame_rate, "the option is saved and loaded")
	var r : Rect2 = ov.label.get_global_rect()
	var vp := ov.get_viewport().get_visible_rect().size
	check(r.position.x > vp.x * 0.5 and r.end.y < vp.y * 0.25, "the readout sits top right (%s in %s), clear of the subtitles" % [r, vp])

	acc.set_option("show_frame_rate", false)
	await frames(3)
	check(!ov.visible and !ov.is_processing(), "off: hidden and not measuring")

	var panel := AccessibilityPanel.new()
	get_tree().root.add_child(panel)
	await frames(2)
	var sw := panel.find_child("ShowFrameRate", true, false) as CheckButton
	var has := sw != null and !sw.button_pressed
	if sw:
		sw.button_pressed = true
	var turned_on : bool = acc.show_frame_rate and ov.visible
	panel.reset_all()
	check(has and turned_on and !acc.show_frame_rate and sw and !sw.button_pressed, "the Accessibility tab's switch turns it on; reset clears it")
	panel.queue_free()

	acc.path = real_path
	acc.load_file()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
