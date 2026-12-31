extends "res://tools/qa/test_case.gd"
## WP-149 (D-215): the main menu's backdrop. Behind the menu: the night picture (drawn by make_menu_backdrop.py),
## a searchlight sweeping within its arc right of the menu, rain (a shader), a slow drift in. The picture covers
## the window at any shape, centred; nothing in the backdrop takes input, so the menu's buttons still work.

const MENU := "res://game/menus/eft_main_menu.tscn"


func run() -> void:
	var menu := (load(MENU) as PackedScene).instantiate() as Control
	add_child(menu)
	await frames(3)
	var bd := menu.get_child(0) as MenuBackdrop
	var parts := [bd, bd.stage, bd.picture, bd.beam, bd.rain] if bd else []
	var ignore := parts.all(func(c): return (c as Control).mouse_filter == Control.MOUSE_FILTER_IGNORE)
	var rain_shader := (bd.rain.material as ShaderMaterial).shader if bd else null
	check(bd != null and menu.get_child(1).name == "MainMenu" and bd.size.is_equal_approx(menu.size) and ignore
		and bd.picture.texture.get_size() == MenuBackdrop.SIZE and bd.beam.texture != null and rain_shader != null and rain_shader.resource_path == MenuBackdrop.RAIN,
		"the backdrop is behind the menu, full size, takes no input: the picture (%s), the beam, the rain shader" % [bd.picture.texture.get_size() if bd else null])

	# Covering: at any window shape the picture fills it, centred.
	var bad := []
	for s in [Vector2(1280, 720), Vector2(1024, 768), Vector2(2560, 1080), Vector2(800, 1200), Vector2(1920, 1200)]:
		bd.size = s
		bd._fit()
		var sc := bd.stage.scale.x
		var tl := bd.stage.position + bd.stage.pivot_offset * (1.0 - sc)
		var br := tl + MenuBackdrop.SIZE * sc
		var centred := absf((tl.x + br.x) * 0.5 - s.x * 0.5) < 1.0 and absf((tl.y + br.y) * 0.5 - s.y * 0.5) < 1.0
		if tl.x > 0.5 or tl.y > 0.5 or br.x < s.x - 0.5 or br.y < s.y - 0.5 or !centred:
			bad.append(s)
	bd.size = menu.size
	bd._fit()
	check(bad.is_empty(), "the picture covers the window, centred, at 16:9, 4:3, 21:9, portrait and 16:10 (bad: %s)" % [bad])

	# The beam's sweep and the drift.
	var lo := INF
	var hi := -INF
	var smin := INF
	var smax := -INF
	var cover := bd.cover_scale()
	bd.t = 0.0
	for i in 400:
		bd._step(MenuBackdrop.DRIFT_PERIOD * 2.0 / 400.0)
		lo = minf(lo, rad_to_deg(bd.beam.rotation))
		hi = maxf(hi, rad_to_deg(bd.beam.rotation))
		smin = minf(smin, bd.stage.scale.x / cover)
		smax = maxf(smax, bd.stage.scale.x / cover)
	var arc := MenuBackdrop.BEAM_ARC
	# The beam's far end at the arc's left limit stays right of the menu's column (the left 40%).
	var far := MenuBackdrop.BEAM_FROM + Vector2.from_angle(deg_to_rad(arc.x)) * bd.beam.size.x
	var top_x := MenuBackdrop.BEAM_FROM.x + (0.0 - MenuBackdrop.BEAM_FROM.y) / tan(deg_to_rad(arc.x))
	check(absf(lo - arc.x) < 0.5 and absf(hi - arc.y) < 0.5 and smin >= 0.999 and absf(smax - (1.0 + MenuBackdrop.DRIFT)) < 0.002 and minf(far.x, top_x) > MenuBackdrop.SIZE.x * 0.4,
		"the searchlight sweeps %.0f to %.0f degrees, right of the menu (it leaves the top at x %.0f); the drift zooms 0 to %.1f%%" % [lo, hi, top_x, (smax - 1.0) * 100.0])

	# The menu's buttons still take clicks through the backdrop: Credits opens the credits.
	var credits := menu.find_child("CreditsButton", true, false) as Button
	var at := credits.get_global_rect().get_center()
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = at
		e.global_position = at
		send(e)
		await frames(1)
	await frames(3)
	var opened := menu.find_children("*", "CreditsScreen", true, false)
	var lic := FileAccess.get_file_as_string("res://assets/licenses.json")
	check(opened.size() == 1 and lic.contains("make_menu_backdrop.py") and FileAccess.file_exists("res://tools/branding/make_menu_backdrop.py"),
		"a click on Credits through the backdrop opens the credits; the licence register names make_menu_backdrop.py")
	for c in opened:
		(c as CreditsScreen).close()
	menu.queue_free()
