extends "res://tools/qa/test_case.gd"
## WP-146 (D-212): the macOS build. The build itself is made and checked by tools/build/build.py --platform macos
## (an export; minutes, not in the suite): the bundle's Info.plist, both slices of the universal binary signed, the
## executable bit, the seals, the pack's contents and a smoke run of the Mac's pack. This test keeps what that rests
## on true in every checkpoint:
## - the macOS preset: universal, Godot's built-in ad-hoc signing, no notarisation, S3TC/BPTC textures, the bundle
##   id, macOS 10.15, Retina, the same filters as Linux, a zip into exports/macos/; build.py knows the platform; the
##   Mac read-me says how to get past Gatekeeper, the smoke command and the trackpad;
## - a Mac trackpad's two-finger scroll and pinch zoom the camera like the wheel (TrackpadGestures), and scroll the
##   credits;
## - the render scale before the player sets one: the screen's point size on a high-density screen.

const PRESETS := "res://export_presets.cfg"


class Listener:
	extends Node
	var got : Array[StringName] = []
	func _unhandled_input(e: InputEvent) -> void:
		for a in [&"zoom_in", &"zoom_out"]:
			if e.is_action_pressed(a):
				got.append(a)


func _pan(y: float, x := 0.0) -> InputEventPanGesture:
	var e := InputEventPanGesture.new()
	e.delta = Vector2(x, y)
	return e


func _mag(f: float) -> InputEventMagnifyGesture:
	var e := InputEventMagnifyGesture.new()
	e.factor = f
	return e


func run() -> void:
	# The preset.
	var cfg := ConfigFile.new()
	var err := cfg.load(PRESETS)
	var mac := ""
	var linux := ""
	for s in cfg.get_sections():
		if s.ends_with(".options"):
			continue
		if cfg.get_value(s, "platform", "") == "macOS":
			mac = s
		elif cfg.get_value(s, "platform", "") == "Linux/X11":
			linux = s
	var o := mac + ".options"
	var want := {"binary_format/architecture": "universal", "codesign/codesign": 1, "notarization/notarization": 0,
		"texture_format/s3tc_bptc": true, "application/bundle_identifier": "com.escapefromtaiwan.game",
		"application/min_macos_version": "10.15", "display/high_res": true, "application/app_category": "Games",
		"codesign/entitlements/app_sandbox/enabled": false}
	var wrong := []
	if mac != "":
		for k in want:
			if cfg.get_value(o, k, null) != want[k]:
				wrong.append(k)
		for k in ["include_filter", "exclude_filter", "export_filter"]:
			if cfg.get_value(mac, k, "") != cfg.get_value(linux, k, "?"):
				wrong.append(k)
		if cfg.get_value(mac, "export_path", "") != "exports/macos/EscapeFromTaiwan-macOS.zip":
			wrong.append("export_path")
	# The textures are imported as S3TC/BPTC for the desktop presets (Apple silicon reads them on macOS 11+).
	var s3tc := bool(cfg.get_value(linux + ".options", "texture_format/s3tc", false))
	check(err == OK and mac != "" and wrong.is_empty() and s3tc,
		"the macOS preset: universal, ad-hoc signed, S3TC/BPTC, com.escapefromtaiwan.game, macOS 10.15, Linux's filters (wrong: %s)" % [wrong])

	var build := FileAccess.get_file_as_string("res://tools/build/build.py")
	var readme := FileAccess.get_file_as_string("res://tools/build/mac_readme.txt")
	var says := ["10.15", "Open Anyway", "xattr -dr com.apple.quarantine", "--smoke-test", "two-finger", "Application Support"]
	var missing := says.filter(func(t): return !readme.contains(t))
	check(build.contains('"macos": ("macOS", "exports/macos/EscapeFromTaiwan-macOS.zip")') and build.contains("def mac_check") and build.contains("--main-pack") and missing.is_empty(),
		"build.py builds and checks the Mac bundle; the Mac read-me covers Gatekeeper, the smoke run and the trackpad (missing %s)" % [missing])

	# The trackpad: counting.
	var tg := TrackpadGestures.new()
	var a1 := tg.feed(_pan(0.4), 1000) + tg.feed(_pan(0.4), 1050) + tg.feed(_pan(0.4), 1100)
	var a2 := tg.feed(_pan(-2.3), 1150)   # 0.2 left over, so -2.1: two steps
	var side := tg.feed(_pan(0.1, 3.0), 1200)
	var fresh := tg.feed(_pan(0.7), 3000)   # after a pause the 0.2 left over is gone: 0.7 is no step
	var pinch := tg.feed(_mag(1.13), 4000) + tg.feed(_mag(0.75), 4050)
	var other := tg.feed(InputEventKey.new(), 4100)
	tg.free()
	check(a1 == [&"zoom_out"] and a2 == [&"zoom_in", &"zoom_in"] and side.is_empty() and fresh.is_empty() and pinch == [&"zoom_in", &"zoom_out", &"zoom_out"] and other.is_empty(),
		"trackpad counting: scroll down zooms out, up zooms in, one per wheel step; sideways, a pause and other events do nothing; pinch zooms (%s %s %s)" % [a1, a2, pinch])

	# Through the input pipeline, as the camera would see it.
	var shim := InputBindings.get_node_or_null("TrackpadGestures")
	var l := Listener.new()
	add_child(l)
	await frames(2)
	for i in 3:
		send(_pan(-0.5))
		await frames(1)
	send(_mag(1.3))
	await frames(3)
	check(shim is TrackpadGestures and l.got.count(&"zoom_in") == 3,
		"InputBindings carries the shim; a trackpad scroll up and a spread reach the game as zoom_in, like the wheel (%s)" % [l.got])
	l.queue_free()

	# The credits scroll with two fingers.
	var screen := CreditsScreen.open(self)
	await frames(3)
	screen.auto_scroll = false
	var bar := screen.text.get_v_scroll_bar()
	bar.value = 0.0
	send(_pan(3.0))
	await frames(2)
	var moved := bar.value
	screen.close()
	# The render scale before the player sets one.
	var rs := [OptionsConstants.default_render_scale(1.0), OptionsConstants.default_render_scale(2.0), OptionsConstants.default_render_scale(1.5), OptionsConstants.default_render_scale(3.0), OptionsConstants.default_render_scale()]
	check(moved > 50.0 and is_equal_approx(rs[0], 1.0) and is_equal_approx(rs[1], 0.5) and absf(rs[2] - 0.6667) < 0.001 and is_equal_approx(rs[3], 0.5) and is_equal_approx(rs[4], 1.0),
		"the credits scroll with two fingers (%.0f px); the default render scale is the screen's point size: %s" % [moved, rs])
	# An options file from before that default holds a 1 nobody chose: put right once; what was chosen since stays (WP-239).
	var got := []
	for row in [[1.0, 1, 2.0], [0.8, 1, 2.0], [1.0, OptionsConstants.VERSION, 2.0], [1.0, 1, 1.0]]:
		var old := ConfigFile.new()
		old.set_value(OptionsConstants.section_name, OptionsConstants.render_scale_key, row[0])
		if row[1] > 1:
			old.set_value(OptionsConstants.section_name, OptionsConstants.version_key, row[1])
		OptionsConstants.repair(old, row[2])
		got.append(old.get_value(OptionsConstants.section_name, OptionsConstants.render_scale_key))
	check(got == [0.5, 0.8, 1.0, 1.0], "an old options file's full sharpness is put right on a Retina screen, a chosen one stays: %s" % [got])
