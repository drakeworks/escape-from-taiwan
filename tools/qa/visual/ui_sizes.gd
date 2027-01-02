extends Node
## WP-193 stage 3: every menu and screen at the window sizes players have, measured. Opens the main menu, the options
## (each tab), the credits, the question before a new game, and in Taipei the HUD (a prompt, a hint, a control's line and a subtitle), the inventory, the
## map, the journal's three pages, the pause menu, the workbench (crafting), the sleep menu, the household board, the
## clerk's dialogue and trade, the serum bench, the death screen and the end card; at 1280x720, 1920x1080 (16:9),
## 1680x1050 (16:10), 2560x1080 (ultrawide), 1280x800 (Steam Deck), and with the largest GUI scale (Options, 1.5)
## plus large subtitles (Accessibility) at 1280x720 and 1280x800. For every visible Label, RichTextLabel and Button:
## text wider than its box (clipped or trimmed), lines cut off, a control outside the window, one spilling out of
## its panel, and text boxes overlapping each other in the same layer. Reported by screen and node path, with a
## screenshot per screen and size (issues boxed) and a contact sheet per screen.
##   xvfb-run -s "-screen 0 2560x1440x24" godot --path . --resolution 1280x720 res://tools/qa/visual/ui_sizes.tscn -- \
##       <out_dir> [--only main_menu,inventory] [--configs 1280x720,2560x1080] [--selftest-only]
## The 3D view is drawn at a quarter of the window's size (scaling_3d_scale) to keep software rendering quick; the
## UI is drawn at full size. A test-only screen with planted faults runs first (SELFTEST PASS / FAIL).

const CONFIGS := [
	["1280x720", Vector2i(1280, 720), 1.0, false],
	["1920x1080", Vector2i(1920, 1080), 1.0, false],
	["1680x1050", Vector2i(1680, 1050), 1.0, false],
	["2560x1080", Vector2i(2560, 1080), 1.0, false],
	["1280x800", Vector2i(1280, 800), 1.0, false],
	["2560x1600", Vector2i(2560, 1600), 1.0, false],
	["1280x720_gui1.5", Vector2i(1280, 720), 1.5, true],
	["1280x800_gui1.5", Vector2i(1280, 800), 1.5, true],
]
const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const TEXT_TYPES := ["Label", "RichTextLabel", "Button", "LineEdit"]

var out := "/tmp/visual_stage3/ui_sizes"
var only : Array = []
var configs : Array = []
var selftest_only := false
var no_menus := false        # --no-menus: only the in-game screens
var append := false          # --append: add to the report already in <out_dir>
var issues : Array = []          # {screen, config, path, type, detail, rect}
var shots := {}                   # screen -> Array of [config, Image]
var screens_done : Array = []
var acc : Node
var region : Node
var p : Node
var pic : Node
var hud : Node
var lessons : Lessons
var selftest_ok := false
var _screen := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _args() -> void:
	var a := OS.get_cmdline_user_args()
	var i := 0
	configs = CONFIGS.duplicate()
	while i < a.size():
		var s : String = a[i]
		match s:
			"--only": only = Array(a[i + 1].split(",")); i += 1
			"--configs":
				var want := Array(a[i + 1].split(","))
				configs = CONFIGS.filter(func(c): return c[0] in want)
				i += 1
			"--selftest-only": selftest_only = true
			"--no-menus": no_menus = true
			"--append": append = true
			_:
				if !s.begins_with("--"):
					out = s
		i += 1


func _wanted(name: String) -> bool:
	return only.is_empty() or name in only


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## Applies a window size and GUI scale (and the large subtitles with it); waits until the window has it.
func _apply(cfg: Array) -> void:
	var win := get_window()
	win.content_scale_factor = cfg[2]
	if acc:
		acc.set("subtitle_size", 2 if cfg[3] else 1)
		acc.call("apply")
	if win.size != cfg[1]:
		win.size = cfg[1]
		for i in 60:
			await get_tree().process_frame
			if win.size == cfg[1]:
				break
	win.scaling_3d_scale = 0.25
	await _frames(4)
	await RenderingServer.frame_post_draw


## --------------------------------------------------------------------------------------------- measuring

func _layer_of(c: Node) -> Node:
	var n := c.get_parent()
	while n:
		if n is CanvasLayer:
			return n
		n = n.get_parent()
	return get_tree().root


func _shown(c: Control) -> bool:
	if !c.is_visible_in_tree():
		return false
	var a := 1.0
	var n : Node = c
	while n:
		if n is CanvasLayer and !(n as CanvasLayer).visible:
			return false
		if n is CanvasItem:
			a *= (n as CanvasItem).modulate.a * (n as CanvasItem).self_modulate.a if n == c else (n as CanvasItem).modulate.a
		n = n.get_parent()
	return a > 0.05


func _rect(c: Control) -> Rect2:
	var xf := c.get_global_transform_with_canvas()
	return Rect2(xf.origin, c.size * xf.get_scale())


func _text(c: Control) -> String:
	if c is Label:
		return (c as Label).text
	if c is RichTextLabel:
		return (c as RichTextLabel).get_parsed_text()
	if c is Button:
		return (c as Button).text
	if c is LineEdit:
		return (c as LineEdit).text
	return ""


func _font(c: Control) -> Array:
	if c is Label and (c as Label).label_settings:
		var ls := (c as Label).label_settings
		return [ls.font if ls.font else c.get_theme_font("font"), ls.font_size]
	return [c.get_theme_font("font"), c.get_theme_font_size("font_size")]


func _width(c: Control, s: String) -> float:
	var f : Array = _font(c)
	var font : Font = f[0]
	if font == null:
		return 0.0
	var w := 0.0
	for line in s.split("\n"):
		w = maxf(w, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, f[1]).x)
	return w


## The box the text itself takes inside a Label (its rect is often wider than the words).
func _text_rect(c: Control) -> Rect2:
	var r := _rect(c)
	if c is Label:
		var l := c as Label
		var sc := c.get_global_transform_with_canvas().get_scale()
		var w := minf(r.size.x, _width(c, l.text) * sc.x) if l.autowrap_mode == TextServer.AUTOWRAP_OFF else r.size.x
		var h := minf(r.size.y, float(l.get_visible_line_count()) * l.get_line_height() * sc.y)
		var x := r.position.x
		match l.horizontal_alignment:
			HORIZONTAL_ALIGNMENT_CENTER: x += (r.size.x - w) * 0.5
			HORIZONTAL_ALIGNMENT_RIGHT: x += r.size.x - w
		var y := r.position.y
		match l.vertical_alignment:
			VERTICAL_ALIGNMENT_CENTER: y += (r.size.y - h) * 0.5
			VERTICAL_ALIGNMENT_BOTTOM: y += r.size.y - h
		return Rect2(x, y, w, h)
	return r


func _clipped_by_scroll(c: Node) -> bool:
	var n := c.get_parent()
	while n and n is Control:
		if n is ScrollContainer or (n as Control).clip_contents:
			return true
		n = n.get_parent()
	return false


## A text's box, of it only what the scrolling list it is in lets through.
func _seen_of(c: Control) -> Rect2:
	var r := _text_rect(c)
	var n := c.get_parent()
	while n and n is Control:
		if n is ScrollContainer or (n as Control).clip_contents:
			r = r.intersection(_rect(n))
		n = n.get_parent()
	return r


## Wholly outside the scrolling list it is in: nobody sees it.
func _scrolled_out(c: Node, r: Rect2) -> bool:
	var n := c.get_parent()
	while n and n is Control:
		if n is ScrollContainer and !_rect(n).grow(-2.0).intersects(r.grow(-r.size.y * 0.3)):
			return true
		n = n.get_parent()
	return false


func _add(cfg: String, c: Control, type: String, detail: String, r: Rect2) -> void:
	var path := String(c.get_path())
	issues.append({"screen": _screen, "config": cfg, "path": path, "type": type, "detail": detail,
		"rect": [int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)], "text": _text(c).left(60)})


func _measure(cfg: String) -> Array:
	var found_before := issues.size()
	var vis := get_viewport().get_visible_rect()
	var texts : Array = []
	for n in get_tree().root.find_children("*", "Control", true, false):
		var c := n as Control
		if !_shown(c) or c.size.x < 1.0 or c.size.y < 1.0:
			continue
		var r := _rect(c)
		var txt := _text(c)
		var is_text := c.get_class() in TEXT_TYPES or c is Button or c is Label or c is RichTextLabel
		if is_text and txt.strip_edges() == "":
			is_text = false
		# Outside the window.
		if (is_text or c is PanelContainer or c is Panel) and !_clipped_by_scroll(c):
			var over := [vis.position.x - r.position.x, vis.position.y - r.position.y, r.end.x - vis.end.x, r.end.y - vis.end.y]
			if over.max() > 1.5 and !(r.encloses(vis) and !is_text):
				_add(cfg, c, "outside_window", "past the window by left %d, top %d, right %d, bottom %d px" % over.map(func(v): return maxi(0, int(v))), r)
		# Spilling out of its panel or container.
		var par := c.get_parent() as Control
		if par and (par is Container or par is Panel) and !(par is ScrollContainer) and !par.clip_contents and par.size.x > 4 and par.size.y > 4 and _shown(par):
			var pr := _rect(par)
			var sp := [pr.position.x - r.position.x, pr.position.y - r.position.y, r.end.x - pr.end.x, r.end.y - pr.end.y]
			if sp.max() > 2.5:
				_add(cfg, c, "spills_parent", "out of %s by left %d, top %d, right %d, bottom %d px" % ([par.name] + sp.map(func(v): return maxi(0, int(v)))), r)
		if !is_text:
			continue
		if !_scrolled_out(c, r):
			texts.append(c)
		# Text that does not fit its box.
		if c is Label:
			var l := c as Label
			if l.autowrap_mode == TextServer.AUTOWRAP_OFF:
				var need := _width(c, l.text)
				if need > c.size.x + 1.5:
					var how : String = "clipped" if l.clip_text else ("trimmed (%s)" % ["", "chars", "words", "ellipsis", "word ellipsis"][l.text_overrun_behavior] if l.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING else "wider than its box")
					_add(cfg, c, "text_cut", "text %s: needs %d px, has %d" % [how, int(need), int(c.size.x)], r)
			var lines := l.get_line_count()
			var shown_lines := l.get_visible_line_count()
			if lines > shown_lines:
				_add(cfg, c, "lines_cut", "%d of %d lines shown%s" % [shown_lines, lines, " (max_lines_visible)" if l.max_lines_visible >= 0 else ""], r)
		elif c is RichTextLabel:
			var rt := c as RichTextLabel
			if !rt.fit_content and !rt.scroll_active and rt.get_content_height() > c.size.y + 1.5:
				_add(cfg, c, "lines_cut", "rich text %d px tall in a %d px box (no scroll)" % [rt.get_content_height(), int(c.size.y)], r)
			if rt.autowrap_mode == TextServer.AUTOWRAP_OFF and rt.get_content_width() > c.size.x + 1.5:
				_add(cfg, c, "text_cut", "rich text needs %d px, has %d" % [rt.get_content_width(), int(c.size.x)], r)
		elif c is Button:
			var b := c as Button
			if b.clip_text or b.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING:
				var sb := b.get_theme_stylebox("normal")
				var need := _width(c, b.text) + (sb.get_minimum_size().x if sb else 0.0)
				if b.icon:
					need += b.icon.get_width() + b.get_theme_constant("h_separation")
				if need > c.size.x + 1.5:
					_add(cfg, c, "text_cut", "button text %s: needs %d px, has %d" % ["clipped" if b.clip_text else "trimmed", int(need), int(c.size.x)], r)
	# Text boxes overlapping in the same layer (neither inside the other).
	for i in texts.size():
		var a := texts[i] as Control
		var ra := _seen_of(a)
		var la := _layer_of(a)
		for j in range(i + 1, texts.size()):
			var b := texts[j] as Control
			if _layer_of(b) != la or a.is_ancestor_of(b) or b.is_ancestor_of(a):
				continue
			var rb := _seen_of(b)
			var x := ra.intersection(rb)
			if x.has_area() and x.get_area() > 30.0 and x.get_area() > 0.2 * minf(ra.get_area(), rb.get_area()):
				_add(cfg, a, "overlap", "overlaps %s (%d px²)" % [String(b.get_path()), int(x.get_area())], ra)
	return issues.slice(found_before)


## Boxes the issues on a copy of the shot (canvas -> window pixels).
func _annotated(img: Image, found: Array) -> Image:
	var im := img.duplicate() as Image
	im.convert(Image.FORMAT_RGB8)
	var vis := get_viewport().get_visible_rect()
	var s := Vector2(im.get_width(), im.get_height()) / vis.size
	for f in found:
		var r := Rect2(Vector2(f.rect[0], f.rect[1]) * s, Vector2(f.rect[2], f.rect[3]) * s)
		var col : Color = {"text_cut": Color.RED, "lines_cut": Color.ORANGE_RED, "outside_window": Color.MAGENTA, "spills_parent": Color.YELLOW, "overlap": Color.CYAN}.get(f.type, Color.WHITE)
		var ri := Rect2i(r).intersection(Rect2i(0, 0, im.get_width(), im.get_height()))
		if ri.size.x <= 0 or ri.size.y <= 0:
			continue
		for k in 2:
			im.fill_rect(Rect2i(ri.position.x, ri.position.y + k, ri.size.x, 1), col)
			im.fill_rect(Rect2i(ri.position.x, ri.end.y - 1 - k, ri.size.x, 1), col)
			im.fill_rect(Rect2i(ri.position.x + k, ri.position.y, 1, ri.size.y), col)
			im.fill_rect(Rect2i(ri.end.x - 1 - k, ri.position.y, 1, ri.size.y), col)
	return im


## Measures and shoots the open screen at every size.
func _sweep(screen: String) -> void:
	_screen = screen
	shots[screen] = []
	for cfg in configs:
		await _apply(cfg)
		var img := get_viewport().get_texture().get_image()
		var found := _measure(cfg[0])
		var ann := _annotated(img, found)
		ann.save_jpg(out.path_join("shots/%s__%s.jpg" % [screen, cfg[0]]), 0.85)
		shots[screen].append([cfg[0], ann])
		print("ui %s @ %s: %d issue(s)" % [screen, cfg[0], found.size()])
	await _apply(configs[0])
	_sheet(screen)
	screens_done.append(screen)
	_write()


func _sheet(screen: String) -> void:
	var list : Array = shots[screen]
	if list.is_empty():
		return
	var h := 270
	var tiles := []
	var w := 0
	for e in list:
		var im := (e[1] as Image).duplicate() as Image
		im.resize(int(im.get_width() * float(h) / im.get_height()), h)
		tiles.append(im)
		w = maxi(w, im.get_width())
	var cols := 3
	var rows := (tiles.size() + cols - 1) / cols
	var sheet := Image.create(cols * (w + 4), rows * (h + 4), false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.15, 0.15, 0.15))
	for k in tiles.size():
		var t : Image = tiles[k]
		sheet.blit_rect(t, Rect2i(0, 0, t.get_width(), h), Vector2i((k % cols) * (w + 4), (k / cols) * (h + 4)))
	sheet.save_jpg(out.path_join("sheets/%s.jpg" % screen), 0.85)


func _write() -> void:
	var f := FileAccess.open(out.path_join("ui_sizes.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"configs": configs.map(func(c): return c[0]), "screens": screens_done, "selftest": selftest_ok, "issues": issues}, " "))
	f = null
	# Grouped: one line per node and issue type, with the sizes and screens it shows at.
	var groups := {}
	for i in issues:
		if (i.screen as String).begins_with("selftest"):
			continue
		var k : String = "%s|%s" % [i.type, i.path]
		if !groups.has(k):
			groups[k] = {"type": i.type, "path": i.path, "detail": i.detail, "text": i.text, "screens": {}, "configs": {}}
		groups[k].screens[i.screen] = true
		groups[k].configs[i.config] = true
	var md := ["# UI sizes", "", "Sizes: " + ", ".join(configs.map(func(c): return c[0])), "Screens: " + ", ".join(screens_done),
		"Self-test (planted faults found, clean control quiet): " + ("PASS" if selftest_ok else "FAIL"), "",
		"%d issue(s) in %d place(s). Screenshots: shots/<screen>__<size>.jpg (red: text cut; orange: lines cut; magenta: outside the window; yellow: out of its panel; cyan: overlap); sheets/<screen>.jpg." % [issues.filter(func(i): return !(i.screen as String).begins_with("selftest")).size(), groups.size()], ""]
	var keys := groups.keys()
	keys.sort_custom(func(a, b): return groups[a].configs.size() > groups[b].configs.size() if groups[a].type == groups[b].type else groups[a].type < groups[b].type)
	var last := ""
	for k in keys:
		var g : Dictionary = groups[k]
		if g.type != last:
			md.append("## " + g.type)
			last = g.type
		md.append("- `%s` \"%s\": %s. Sizes: %s. Screens: %s." % [g.path, g.text, g.detail, ", ".join(g.configs.keys()), ", ".join(g.screens.keys())])
	var m := FileAccess.open(out.path_join("ui_sizes.md"), FileAccess.WRITE)
	m.store_string("\n".join(md) + "\n")


## --------------------------------------------------------------------------------------------- the self-test

## A test-only screen with planted faults: a clipped label, a label past the window's right edge, two labels on top
## of each other, a wrapped label with lines cut off; and one that fits (it must stay quiet).
func _selftest() -> void:
	var layer := CanvasLayer.new()
	layer.name = "UISizesSelfTest"
	layer.layer = 60
	add_child(layer)
	var root := Control.new()
	root.name = "Plants"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	var mk := func(n: String, t: String, pos: Vector2, sz: Vector2) -> Label:
		var l := Label.new()
		l.name = n
		l.text = t
		l.position = pos
		l.size = sz
		root.add_child(l)
		return l
	var clip : Label = mk.call("PlantClipped", "This label's text is much too long for its box", Vector2(40, 40), Vector2(120, 26))
	clip.clip_text = true
	clip.size = Vector2(120, 26)   # with clip_text the box may be smaller than the words
	mk.call("PlantOffscreen", "A label hanging past the right edge of the window", Vector2(1180, 120), Vector2(10, 26))
	mk.call("PlantOverlapA", "First label here", Vector2(40, 200), Vector2(10, 26))
	mk.call("PlantOverlapB", "Second label on it", Vector2(60, 204), Vector2(10, 26))
	var wrap : Label = mk.call("PlantLinesCut", "A wrapped label whose many words need four or five lines in its narrow box", Vector2(40, 300), Vector2(160, 30))
	wrap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wrap.clip_text = true
	wrap.size = Vector2(160, 30)
	mk.call("PlantFits", "Fits", Vector2(600, 400), Vector2(200, 30))
	await _frames(3)
	var saved := configs
	configs = [CONFIGS[0]]
	await _sweep("selftest_plants")
	configs = saved
	var got := {}
	for i in issues:
		if i.screen == "selftest_plants":
			got[(i.path as String).get_file() + ":" + i.type] = true
	var want := ["PlantClipped:text_cut", "PlantOffscreen:outside_window", "PlantOverlapA:overlap", "PlantLinesCut:lines_cut"]
	var missing := want.filter(func(k): return !got.has(k))
	var noisy := got.keys().filter(func(k): return (k as String).begins_with("PlantFits"))
	selftest_ok = missing.is_empty() and noisy.is_empty()
	print("UI SIZES SELFTEST %s: planted %s; found %s; missing %s; false alarms on the fitting label %s" % ["PASS" if selftest_ok else "FAIL", want, got.keys(), missing, noisy])
	layer.queue_free()
	await _frames(2)


## --------------------------------------------------------------------------------------------- the screens

func _close_generic(n: Node) -> void:
	if n == null or !is_instance_valid(n):
		return
	for m in ["close", "close_menu", "close_pause_menu"]:
		if n.has_method(m):
			n.call(m)
			return
	if n is CanvasItem:
		(n as CanvasItem).visible = false
	elif n is CanvasLayer:
		(n as CanvasLayer).visible = false


func _unpause() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _menus() -> void:
	if _wanted("main_menu") or _wanted("credits") or _wanted("how_hard"):
		var menu := (load("res://game/menus/eft_main_menu.tscn") as PackedScene).instantiate()
		add_child(menu)
		await _frames(20)
		if _wanted("main_menu"):
			await _sweep("main_menu")
		if _wanted("how_hard"):
			menu.ask_how_hard(func(): pass)
			await _frames(5)
			await _sweep("how_hard")
			AskPanel.current(get_tree()).queue_free()
			await _frames(3)
		if _wanted("credits") and menu.has_method("open_credits"):
			var cr = menu.call("open_credits")
			await _frames(10)
			await _sweep("credits")
			_close_generic(cr)
		menu.queue_free()
		await _frames(3)
	# The options where the player meets them (WP-254): opened from the title, which makes the page as large as the window.
	var title := (load("res://game/menus/eft_main_menu.tscn") as PackedScene).instantiate()
	add_child(title)
	await _frames(10)
	var fw := title.get_node(^"MainMenu")
	fw.open_options_menu()
	var opt := fw.options_tab_menu as TabContainer
	await _frames(5)
	for i in opt.get_tab_count():
		var nm := "options_" + opt.get_tab_title(i).to_lower().replace(" ", "_")
		if !_wanted(nm) and !_wanted("options"):
			continue
		opt.current_tab = i
		await _frames(3)
		await _sweep(nm)
	title.queue_free()
	await _frames(3)


func _world() -> bool:
	# Loaded straight into the tree (not through the loading screen: less memory at its peak), as the shot tools do.
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	RenderingServer.render_loop_enabled = false
	var scene := (load(TAIPEI) as PackedScene).instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	RegionManager._set_current(RegionManager.region_for_scene(TAIPEI))
	await _frames(30)
	RenderingServer.render_loop_enabled = true
	region = get_tree().current_scene
	if region == null or region.name != "TaipeiRegion":
		print("ui_sizes: Taipei did not load")
		return false
	await _frames(60)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env:
		env.call("set_time_of_day", 14.0)
	p = get_tree().get_first_node_in_group("Player")
	pic = p.get("player_interaction_component")
	hud = p.get_node(p.get("player_hud")) if p.get("player_hud") else null
	p.set_physics_process(false)
	for it in [[&"bandage", 3], [&"canned_food", 2], [&"bottled_water", 2], [&"metal_pipe", 1], [&"batteries", 2]]:
		p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(it[0], it[1]))
	return true


## The HUD at its fullest (WP-248): every bar low, a power, a gun in hand, what ails him, a hint and a long line spoken.
func _hud_full() -> void:
	var back := {}
	for a : CogitoAttribute in p.player_attributes:
		back[a] = a.value_current
	var caster := p.get_node(^"PowerCaster") as PowerCaster
	caster.unlock(&"divine_slipper")
	MissionManager.start(&"a2_hospital")
	var se := p.get_node_or_null(^"StatusEffects") as StatusEffects
	for e in [&"bleeding", &"limp"]:
		se.add(e)
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"police_pistol", 1))
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"ammo_9mm", 12))
	for i in p.inventory_data.inventory_slots.size():
		var it : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if it and it.inventory_item is RangedWeaponItemPD:
			p.inventory_data.use_slot_data(i)
			break
	await get_tree().create_timer(1.6, true).timeout
	for a : CogitoAttribute in p.player_attributes:
		a.set_attribute(a.value_max * 0.18, a.value_max)
	pic.send_hint(null, "Hint: a hint as long as the longest the game shows, to see where it wraps or runs off the screen.")
	Subtitles.get_or_make(get_tree()).show_line("Zhen", "A subtitle line as long as a long line of dialogue gets, to see how it wraps at each size.")
	await get_tree().create_timer(0.6, true).timeout
	await _sweep("hud_full")
	Subtitles.get_or_make(get_tree()).clear()
	for e in [&"bleeding", &"limp"]:
		se.remove(e)
	for a in back:
		a.set_attribute(back[a], a.value_max)
	caster.unlocked.clear()
	caster.equipped = &""
	caster._update_hud()


func _in_world() -> void:
	var xs := region.find_child("XinyiSouth", true, false)
	var sh = xs.get("safehouse") if xs else null
	# The HUD: a prompt (at the bed), a long hint and a subtitle.
	if _wanted("hud"):
		if sh and sh.get("bed"):
			var bed := sh.bed as Node3D
			p.global_position = bed.global_position + Vector3(1.3, 0.95, 0)
			for i in 12:
				await get_tree().physics_frame
			get_viewport().get_camera_3d().look_at(bed.global_position + Vector3(0, 0.3, 0), Vector3.UP)
		await _frames(10)
		if pic and pic.has_method("send_hint"):
			pic.send_hint(null, "Hint: a hint as long as the longest the game shows, to see where it wraps or runs off the screen.")
		Subtitles.get_or_make(get_tree()).show_line("Zhen", "A subtitle line as long as a long line of dialogue gets, to see how it wraps at each size.")
		lessons = Lessons.of(p)      # the longest line about a control (WP-247)
		lessons._show(&"crouch")
		lessons._offered[&"crouch"] = true
		await get_tree().create_timer(0.4, true).timeout
		await _sweep("hud")
		lessons._offered.erase(&"crouch")
		Subtitles.get_or_make(get_tree()).clear()   # a line stays until its caller clears it
	if _wanted("hud_full"):
		await _hud_full()
	if _wanted("inventory") and hud and hud.has_method("toggle_inventory_interface"):
		hud.toggle_inventory_interface()
		await _frames(6)
		await _sweep("inventory")
		hud.toggle_inventory_interface()
		await _frames(4)
	if _wanted("map") and p.get("world_map"):
		var map = p.world_map
		map.open()
		for i in 600:
			if map.picture_done():
				break
			await get_tree().process_frame
		await _sweep("map")
		map.close()
		await _frames(3)
	var standing := p.find_child("StandingPanel", true, false)
	if _wanted("journal_standing") and standing:
		standing.toggle()
		await _frames(4)
		await _sweep("journal_standing")
		standing.close()
	var routes := p.find_child("RoutesPanel", true, false)
	if _wanted("journal_routes") and routes:
		routes.open()
		await _frames(4)
		await _sweep("journal_routes")
		routes.close()
	if _wanted("journal_notes") and p.get("journal"):
		p.journal.open()
		await _frames(4)
		await _sweep("journal_notes")
		p.journal.close()
	await _frames(3)
	if _wanted("pause") and p.has_method("open_pause_menu"):
		p.open_pause_menu()
		await _frames(5)
		await _sweep("pause")
		var pm = p.get_node_or_null(p.get("pause_menu")) if p.get("pause_menu") else null
		if pm:
			pm.close_pause_menu()
		_unpause()
		await _frames(3)
	if _wanted("test_menu"):
		var tm := TestMenu.open(get_tree())
		for pg : Array in TestMenu.PAGES:
			tm.show_page(pg[0])
			await _frames(4)
			await _sweep("test_menu_" + String(pg[0]))
		tm.close()
		_unpause()
		await _frames(3)
	if sh and _wanted("crafting") and sh.get("workbench"):
		sh.workbench.interact(pic)
		await _frames(5)
		await _sweep("crafting")
		_close_generic(sh.workbench.get("menu"))
		_unpause()
		await _frames(3)
	if sh and _wanted("sleep") and sh.get("bed"):
		var before := get_tree().root.find_children("*", "CanvasLayer", true, false)
		sh.bed.interact_alt(pic)
		await _frames(5)
		await _sweep("sleep")
		var m = sh.bed.get("menu")
		if m:
			_close_generic(m)
		else:
			for l in get_tree().root.find_children("*", "CanvasLayer", true, false):
				if !(l in before):
					_close_generic(l)
		_unpause()
		await _frames(3)
	if _wanted("household"):
		var ints := region.find_children("*", "SafehouseInterior", true, false)
		if !ints.is_empty() and ints[0].get("household"):
			var hh = ints[0].household
			hh.open_menu()
			await _frames(5)
			await _sweep("household")
			_close_generic(hh.get("menu"))
			_unpause()
			await _frames(3)
	var clerk = xs.get("clerk") if xs else null
	if clerk and _wanted("dialogue"):
		clerk.interact(pic)
		await _frames(5)
		var box := DialogueBox.current(get_tree())
		if box:
			await _sweep("dialogue")
			box.dialogue.end()
		_unpause()
		await _frames(3)
	if clerk and _wanted("trade"):
		clerk.open_trade()
		await _frames(5)
		var tm = clerk.get("trade_menu")
		if tm:
			for id in [&"bottled_water", &"canned_food"]:
				if tm.has_method("set_take"):
					tm.set_take(id, 1)
			await _sweep("trade")
			tm.close()
		_unpause()
		await _frames(3)
	if _wanted("serum_bench"):
		var sb := SerumBenchMenu.new()
		region.add_child(sb)
		sb.caster = p.get_node_or_null(^"PowerCaster")
		sb.inventory = p.inventory_data
		await _frames(2)
		sb.open()
		await _frames(4)
		await _sweep("serum_bench")
		sb.close_menu()
		sb.queue_free()
		_unpause()
		await _frames(3)
	if _wanted("death_screen"):
		var ds := DeathScreen.new()
		get_tree().root.add_child(ds)
		ds.open(true)
		await _frames(5)
		await _sweep("death_screen")
		ds.queue_free()
		_unpause()
		await _frames(3)
	if _wanted("end_card"):
		EndFilm.enabled = false
		var card := EndCard.show_for(get_tree(), &"ship")
		await get_tree().create_timer(3.0, true).timeout
		await _sweep("end_card")
		for k in card.page_count() - 1:
			card.next_page()
		await _frames(4)
		await _sweep("end_card_last_page")
		card.close()
		_unpause()
		await _frames(3)


func _run() -> void:
	_args()
	for d in ["", "shots", "sheets"]:
		DirAccess.make_dir_recursive_absolute(out.path_join(d))
	acc = get_node_or_null(^"/root/Accessibility")
	if acc:
		acc.set("path", "user://ui_sizes_accessibility.cfg")   # nothing the player saved is touched
		acc.call("reset")
	# A watchdog: a screen that stops the script must not hang the run.
	var dog := Timer.new()
	dog.wait_time = 3600.0
	dog.one_shot = true
	dog.process_mode = Node.PROCESS_MODE_ALWAYS
	dog.timeout.connect(func(): print("ui_sizes: watchdog, stopping"); _write(); get_tree().quit(2))
	add_child(dog)
	dog.start()
	var t0 := Time.get_ticks_msec()
	if append and FileAccess.file_exists(out.path_join("ui_sizes.json")):
		var old = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("ui_sizes.json")))
		if old is Dictionary:
			issues = (old.get("issues", []) as Array).filter(func(i): return !(i.screen as String).begins_with("selftest"))
			screens_done = (old.get("screens", []) as Array).filter(func(n): return !(n as String).begins_with("selftest"))
	await _apply(configs[0])
	await _selftest()
	if !selftest_only:
		if !no_menus:
			await _menus()
		var world_wanted := only.is_empty() or only.any(func(s): return !(s in ["main_menu", "credits"]) and !(s as String).begins_with("options"))
		if world_wanted and await _world():
			await _in_world()
	_write()
	if acc:
		acc.call("reset")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(acc.get("path")))
		acc.set("path", acc.get("PATH"))
		acc.call("load_file")
	var real := issues.filter(func(i): return !(i.screen as String).begins_with("selftest"))
	print("UI SIZES %d screens x %d sizes: %d issue(s), selftest %s, %.0f s -> %s" % [screens_done.size() - 1, configs.size(), real.size(), "PASS" if selftest_ok else "FAIL", (Time.get_ticks_msec() - t0) / 1000.0, out.path_join("ui_sizes.md")])
	get_tree().quit(0 if selftest_ok else 1)
