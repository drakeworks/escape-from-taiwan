class_name UIFit
## WP-173 (D-239): keeps a screen inside the visible canvas at large GUI scales. The GUI scale (Options,
## 0.25-1.5) multiplies the canvas scale, so at 1.5 the canvas is 853 x 480 units in a 16:9 window and the
## largest screens (the inventory, the journal) no longer fit. These helpers shrink only what would not fit,
## and only as much as needed; at a GUI scale of 1 nothing changes.


## WP-186: how large the text of a screen drawn at [param s] is, against a GUI scale of 1.
static func text_scale(root: Control, s: float) -> float:
	return root.get_window().content_scale_factor * s


## The least it should be (WP-186): what the GUI scale asks for, up to a quarter more than plain.
static func wanted_text(root: Control) -> float:
	return minf(root.get_window().content_scale_factor, 1.25) - 0.005


## A screen that fills the canvas (anchored full rect): when [param content]'s minimum size is larger than
## the visible canvas, [param root] is laid out on a larger rectangle and scaled down to fit. Returns the scale.
## [param inset]: what it keeps free at the left and the top (the pause menu stood against the window's edge: WP-248).
static func fit_full(root: Control, content: Control, inset := Vector2.ZERO) -> float:
	if root == null or !root.is_inside_tree():
		return 1.0
	var vis := root.get_viewport().get_visible_rect()
	var need := inset + (content.get_combined_minimum_size() if content else root.get_combined_minimum_size())
	var s := 1.0
	if need.x > 0.0 and need.y > 0.0:
		s = minf(1.0, minf(vis.size.x / need.x, vis.size.y / need.y))
	if s >= 0.999:
		if root.scale != Vector2.ONE:
			root.scale = Vector2.ONE
			root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			root.offset_left = inset.x
			root.offset_top = inset.y
		return 1.0
	root.set_anchors_preset(Control.PRESET_TOP_LEFT)
	root.scale = Vector2(s, s)
	root.global_position = vis.position + inset * s
	root.size = vis.size / s - inset
	return s


## A full-rect screen laid out at fixed positions (no minimum size to measure): scaled down so [param design]
## (the extent of its content, in canvas units) fits the visible canvas, laid out on the larger rectangle so its
## full-rect background still covers the screen. Returns the scale.
static func fit_design(root: Control, design: Vector2) -> float:
	if root == null or !root.is_inside_tree():
		return 1.0
	var vis := root.get_viewport().get_visible_rect()
	var s := minf(1.0, minf(vis.size.x / design.x, vis.size.y / design.y))
	if s >= 0.999:
		if root.scale != Vector2.ONE:
			root.scale = Vector2.ONE
			root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		return 1.0
	root.set_anchors_preset(Control.PRESET_TOP_LEFT)
	root.scale = Vector2(s, s)
	root.global_position = vis.position
	root.size = vis.size / s
	return s


## A box placed by anchors or margins (a centred panel): if it would reach past the visible canvas
## (less [param pad]), it is scaled down about its top-left and moved back inside. Returns the scale.
static func fit_box(box: Control, pad := 8.0) -> float:
	if box == null or !box.is_inside_tree():
		return 1.0
	box.scale = Vector2.ONE
	var vis := box.get_viewport().get_visible_rect().grow(-pad)
	var m := box.get_combined_minimum_size()
	var size := Vector2(maxf(box.size.x, m.x), maxf(box.size.y, m.y))
	var pos := box.global_position
	var s := minf(1.0, minf(vis.size.x / size.x, vis.size.y / size.y)) if size.x > 0.0 and size.y > 0.0 else 1.0
	if s >= 0.999 and vis.encloses(Rect2(pos, size)):
		return 1.0
	box.scale = Vector2(s, s)
	var sz : Vector2 = size * s
	box.global_position = Vector2(clampf(pos.x, vis.position.x, maxf(vis.position.x, vis.end.x - sz.x)),
		clampf(pos.y, vis.position.y, maxf(vis.position.y, vis.end.y - sz.y)))
	return s


## Keeps [param box] fitted (WP-193, found by the ui_sizes audit at GUI scale 1.5): refits whenever it is shown,
## its content changes size or the window does, deferred so the layout has settled. [param full]: a full-rect
## screen (fit_full with [param content]); otherwise a placed box (fit_box).
static func keep(box: Control, full := false, content: Control = null, inset := Vector2.ZERO) -> void:
	if box == null:
		return
	var refit := func() -> void:
		if is_instance_valid(box) and box.is_visible_in_tree():
			if full:
				fit_full(box, content, inset)
			else:
				fit_box(box)
	var later := func() -> void: refit.call_deferred()
	box.visibility_changed.connect(later)
	box.minimum_size_changed.connect(later)
	if box.is_inside_tree():
		box.get_viewport().size_changed.connect(later)
	else:
		box.tree_entered.connect(func() -> void: box.get_viewport().size_changed.connect(later), CONNECT_ONE_SHOT)
	later.call()
