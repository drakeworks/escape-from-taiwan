extends CanvasLayer
class_name WorldMap
## WP-064 (D-188): the map (the "map" action: M, or hold Back on a pad). Two halves on one screen:
## - **Here:** the current region drawn from above inside its RegionDefinition.map_rect: a height picture made by
##   rays straight down (water, streets, low things, buildings lighter the taller), built a few rows a frame the
##   first time the map opens in a region and kept for the session; and markers: Zhen (an arrow
##   with his heading), the roads out (TravelExit: where they go), the safehouse (SafeZone), claimed store outposts,
##   the district's stores once its map is printed at a kiosk (flag "map/<district>", WP-116), crates of world
##   events still waiting (WP-067), and the tracked mission's current objective.
## - **Greater Taipei:** every region: its name, whether Zhen has been there, its danger (RegionThreat, WP-068),
##   and which one he is in.
## Opening it frees the mouse; the map, Escape or the menu close it. Free roam and the story both have it.

const LAYER := 7
const CELLS := 256             # the picture's longer side, in cells (at least 2 m each)
const ROWS_PER_FRAME := 12
const RAY_MASK := 1            # the world's static geometry
const MARKER_COLOURS := {&"player": Color(1, 1, 1), &"exit": Color(0.45, 0.75, 1.0), &"safehouse": Color(0.55, 1.0, 0.55),
	&"outpost": Color(1.0, 0.85, 0.4), &"store": Color(0.85, 0.85, 0.85), &"event": Color(0.6, 1.0, 0.85), &"objective": Color(1.0, 0.45, 0.25)}

var root : Control
var canvas : Control           # the region's ground (drawn once per opening)
var overlay : Control          # the markers (drawn every frame while open)
var title : Label
var overview_box : VBoxContainer
var region : RegionDefinition
var ground : TextureRect      # the height picture
var _pic : Dictionary          # this region's picture: {img, tex, row, step, ref, w, h}
static var _pictures := {}     # region id -> picture, for the session
var _rect := Rect2()           # the region's map_rect (world x, z)
var _area := Rect2()           # where it is drawn (canvas space)
var _mouse_before := Input.MOUSE_MODE_CAPTURED


## The extent of the map's layout (the picture at 40..800, the side column to 1220; 670 down), in canvas units.
const DESIGN := Vector2(1240, 690)


func _ready() -> void:
	add_to_group(&"eft_overlay_page")   # the menu key closes an open page before it pauses (player_controller)
	get_viewport().size_changed.connect(func() -> void: if visible: UIFit.fit_design.call_deferred(root, DESIGN))
	layer = LAYER
	visible = false
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	var bg := ColorRect.new()
	bg.color = Color(0.025, 0.045, 0.052, 0.98)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	title = Label.new()
	title.position = Vector2(40, 14)
	title.theme_type_variation = &"Title"
	root.add_child(title)
	canvas = Control.new()
	canvas.position = Vector2(40, 70)
	canvas.size = Vector2(760, 600)
	canvas.clip_contents = true
	root.add_child(canvas)
	root.add_to_group(&"hud_page")      # (WP-248)
	ground = TextureRect.new()
	ground.stretch_mode = TextureRect.STRETCH_SCALE
	ground.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	canvas.add_child(ground)
	overlay = Control.new()
	overlay.position = canvas.position
	overlay.size = canvas.size
	overlay.clip_contents = true
	overlay.draw.connect(_draw_markers)
	root.add_child(overlay)
	var right := VBoxContainer.new()
	right.position = Vector2(840, 70)
	right.custom_minimum_size = Vector2(380, 0)
	root.add_child(right)
	right.add_theme_constant_override(&"separation", 8)
	right.add_child(UILook.heading("Greater Taipei"))
	overview_box = VBoxContainer.new()
	overview_box.add_theme_constant_override(&"separation", 4)
	right.add_child(overview_box)
	right.add_child(UILook.gap(1, 10))
	var keys := GridContainer.new()
	keys.columns = 2
	keys.add_theme_constant_override(&"h_separation", 24)
	keys.add_theme_constant_override(&"v_separation", 4)
	right.add_child(keys)
	for k : Array in [[&"player", "Zhen"], [&"objective", "Objective"], [&"exit", "Roads out"], [&"safehouse", "Safehouse"], [&"outpost", "Your outposts"], [&"store", "Stores (printed map)"], [&"event", "Crates"]]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 9)
		var mark := Control.new()
		mark.custom_minimum_size = Vector2(20, 22)
		mark.draw.connect(func() -> void: _mark(mark, k[0], Vector2(10, 11), 0.0))
		row.add_child(mark)
		row.add_child(UILook.muted(k[1]))
		keys.add_child(row)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"map"):
		toggle()
		get_viewport().set_input_as_handled()
	elif visible and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"menu")):
		close()
		get_viewport().set_input_as_handled()


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func is_open() -> bool:
	return visible


func open() -> void:
	region = RegionManager.current()
	if region == null and get_tree().current_scene:
		region = RegionManager.region_for_scene(get_tree().current_scene.scene_file_path)
	_rect = region.map_rect if region and region.map_rect.has_area() else Rect2(-200, -200, 400, 400)
	var s := minf(canvas.size.x / _rect.size.x, canvas.size.y / _rect.size.y)
	var size := _rect.size * s
	_area = Rect2((canvas.size - size) * 0.5, size)
	title.text = (region.title if region else "Here") + (", danger: " + RegionThreat.word(RegionManager.threat()).to_lower() if region else "")
	_start_picture()
	_fill_overview()
	visible = true
	UIFit.fit_design(root, DESIGN)   # at a large GUI scale the map and its side column ran off the screen (WP-193)
	_mouse_before = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	overlay.queue_redraw()


func close() -> void:
	if !visible:
		return
	visible = false
	Input.mouse_mode = _mouse_before


func _process(_delta: float) -> void:
	if visible:
		_grow_picture(ROWS_PER_FRAME)
		overlay.queue_redraw()


## World position -> canvas position.
func to_map(p: Vector3) -> Vector2:
	var u := (p.x - _rect.position.x) / _rect.size.x
	var v := (p.z - _rect.position.y) / _rect.size.y
	return _area.position + Vector2(u, v) * _area.size


## True once the region's picture is complete.
func picture_done() -> bool:
	return !_pic.is_empty() and int(_pic.row) >= int(_pic.h)


func _start_picture() -> void:
	var key : StringName = region.id if region else &"?"
	_pic = _pictures.get(key, {})
	if _pic.is_empty():
		var step := maxf(2.0, maxf(_rect.size.x, _rect.size.y) / CELLS)
		var w := ceili(_rect.size.x / step)
		var h := ceili(_rect.size.y / step)
		var img := Image.create(w, h, false, Image.FORMAT_RGB8)
		_heights = PackedFloat32Array()
		_heights.resize(w)
		img.fill(Color(0.1, 0.11, 0.12))
		_pic = {"img": img, "tex": ImageTexture.create_from_image(img), "row": 0, "step": step, "w": w, "h": h, "ref": _street_level()}
		if region:
			_pictures[key] = _pic
	ground.texture = _pic.tex
	ground.position = _area.position
	ground.size = _area.size


## The street level: a low quarter of the heights met by a coarse grid of rays.
func _street_level() -> float:
	var hs : Array[float] = []
	for i in 20:
		for j in 20:
			var hit := _ray(_rect.position.x + _rect.size.x * (i + 0.5) / 20.0, _rect.position.y + _rect.size.y * (j + 0.5) / 20.0, 600.0, -200.0)
			if !hit.is_empty():
				hs.append((hit.position as Vector3).y)
	if hs.is_empty():
		return 0.0
	hs.sort()
	return hs[hs.size() / 4]


func _ray(x: float, z: float, top: float, bottom: float) -> Dictionary:
	var space := get_viewport().world_3d.direct_space_state if get_viewport() and get_viewport().world_3d else null
	if space == null:
		return {}
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, top, z), Vector3(x, bottom, z), RAY_MASK)
	return space.intersect_ray(q)


## Adds up to n rows to the picture.
func _grow_picture(n: int) -> void:
	if _pic.is_empty() or picture_done():
		return
	var img : Image = _pic.img
	var step : float = _pic.step
	var ref : float = _pic.ref
	var last := mini(int(_pic.row) + n, int(_pic.h))
	for r in range(int(_pic.row), last):
		var z := _rect.position.y + (r + 0.5) * step
		var west := INF
		if _heights.size() != int(_pic.w):   # (another region's picture went on being made meanwhile)
			_heights.resize(int(_pic.w))
			_heights.fill(INF)
		for c in int(_pic.w):
			var hit := _ray(_rect.position.x + (c + 0.5) * step, z, ref + 400.0, ref - 100.0)
			var high : float = INF if hit.is_empty() else (hit.position as Vector3).y - ref
			var ink := colour_for(high)
			if high != INF:   # a little light from the north-west: what stands higher than its neighbours there is lit, what lies behind them is in their shade
				var side := (high - (_heights[c] if r > 0 and _heights[c] != INF else high)) + (high - (west if c > 0 and west != INF else high))
				if absf(side) > 1.0:
					ink = ink.lightened(clampf(side * 0.010, 0.0, 0.20)) if side > 0.0 else ink.darkened(clampf(-side * 0.012, 0.0, 0.42))
			west = high
			_heights[c] = high
			img.set_pixel(c, r, ink)
	_pic.row = last
	(_pic.tex as ImageTexture).update(img)


## The picture's colour for a height above the street (INF: nothing below, water or void).
static func colour_for(h: float) -> Color:
	if h == INF:
		return Color(0.05, 0.13, 0.19)
	if h < -1.5:
		return Color(0.12, 0.16, 0.17)
	if h < 0.8:
		return Color(0.18, 0.23, 0.235)
	if h < 3.5:
		return Color(0.25, 0.32, 0.31)
	var t := clampf((h - 3.5) / 60.0, 0.0, 1.0)
	return Color(0.40, 0.46, 0.44).lerp(Color(0.84, 0.88, 0.82), sqrt(t))


## The markers now: [{kind, label, world, map}].
func markers() -> Array:
	var out := []
	var tree := get_tree()
	for e in tree.get_nodes_in_group(&"travel_exits"):
		var te := e as TravelExit
		var d := RegionManager.get_definition(te.destination)
		out.append({"kind": &"exit", "label": "To " + (d.title if d else String(te.destination)), "world": te.global_position})
	for z in tree.get_nodes_in_group(SafeZone.GROUP):
		out.append({"kind": &"safehouse", "label": (z as SafeZone).zone_name, "world": (z as Node3D).global_position})
	var mm := get_node_or_null(^"/root/MissionManager")
	for o in tree.get_nodes_in_group(&"store_outpost"):
		var so := o as StoreOutpost
		if so.is_claimed():
			out.append({"kind": &"outpost", "label": so.title(), "world": so.global_position})
		elif mm and so.store and so.store.has_meta(&"district") and mm.has_flag("map/" + String(so.store.get_meta(&"district"))):
			# the district map printed at a store's kiosk (WP-116) shows the district's stores
			out.append({"kind": &"store", "label": so.title(), "world": so.global_position})
	for c in tree.get_nodes_in_group(&"world_event"):   # WP-067: a crate still waiting
		out.append({"kind": &"event", "label": String(c.get_meta(&"event_label", "Crate")), "world": (c as Node3D).global_position})
	for i in SideVote.reported(tree):   # what Mr. Hung has seen on his round (WP-215)
		out.append({"kind": &"dead", "label": "", "world": (i as Node3D).global_position})
	var obj := objective_node()
	if obj:
		out.append({"kind": &"objective", "label": "Objective", "world": obj.global_position})
	var p := tree.get_first_node_in_group(&"Player") as Node3D
	if p:
		out.append({"kind": &"player", "label": "Zhen", "world": p.global_position, "yaw": p.global_rotation.y})
	for m in out:
		m["map"] = to_map(m.world)
	return out


## The tracked mission's current objective's marker node (as the HUD's), or null.
func objective_node() -> Node3D:
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm == null or mm.tracked == &"":
		return null
	var o : MissionObjective = mm.current_objective(mm.tracked)
	if o == null:
		return null
	return ObjectivePlaces.find(get_tree(), o.marker_key())


var _placed : Array[Rect2] = []
var _heights := PackedFloat32Array()      # the row of the picture made last, for its light and shade


## A marker's name: right of it, or left when it would leave the map; moved down past names already placed.
func _label(font: Font, at: Vector2, text: String, c: Color) -> void:
	var size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	var r := Rect2(at + Vector2(11, -10), size)
	if r.end.x > _area.end.x:
		r.position.x = at.x - 9 - size.x
	r.position.y = clampf(r.position.y, _area.position.y + 3.0, _area.end.y - size.y - 3.0)
	for i in 6:
		var hit := false
		for q in _placed:
			if q.intersects(r):
				hit = true
				break
		if !hit:
			break
		r.position.y += 18
	_placed.append(r)
	overlay.draw_rect(r.grow_individual(4, 1, 4, 0), Color(0.02, 0.04, 0.05, 0.72))      # (over pale roofs the letters were lost: WP-248)
	overlay.draw_string_outline(font, r.position + Vector2(0, 15), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color(0.02, 0.04, 0.05, 0.85))
	overlay.draw_string(font, r.position + Vector2(0, 15), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, c)


func _draw_markers() -> void:
	overlay.draw_rect(_area, Color(0.6, 0.6, 0.6), false, 1.0)
	_placed.clear()
	var font := ThemeDB.fallback_font
	for m in markers():
		var at : Vector2 = m.map
		if !_area.grow(4).has_point(at):
			continue
		var c : Color = MARKER_COLOURS.get(m.kind, Color.WHITE)
		_mark(overlay, m.kind, at, float(m.get("yaw", 0.0)))
		if m.kind in [&"exit", &"outpost", &"event", &"store"]:
			_label(font, at, m.label, c)


## A marker's shape, dark round the edge so that it stands out from pale roofs; on the map and in its key.
func _mark(on: Control, kind: StringName, at: Vector2, yaw: float) -> void:
	var c : Color = MARKER_COLOURS.get(kind, Color.WHITE)
	var dark := Color(0.02, 0.04, 0.05, 0.9)
	match kind:
		&"player":
			var f := Vector2(-sin(yaw), -cos(yaw))   # -Z forward in the world, up on the map
			var r := Vector2(-f.y, f.x)
			on.draw_colored_polygon(PackedVector2Array([at + f * 14, at - f * 9 + r * 10, at - f * 4, at - f * 9 - r * 10]), dark)
			on.draw_colored_polygon(PackedVector2Array([at + f * 11, at - f * 6 + r * 7, at - f * 2.5, at - f * 6 - r * 7]), c)
		&"dead":
			on.draw_circle(at, 3.5, Color(0.86, 0.16, 0.12))
		&"exit":
			on.draw_rect(Rect2(at - Vector2(8, 8), Vector2(16, 16)), dark)
			on.draw_rect(Rect2(at - Vector2(6, 6), Vector2(12, 12)), c)
		&"safehouse":
			for q : Array in [[11.0, dark], [8.0, c]]:
				on.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -q[0]), at + Vector2(q[0], 0), at + Vector2(0, q[0]), at + Vector2(-q[0], 0)]), q[1])
		&"outpost":
			on.draw_circle(at, 8, dark)
			on.draw_circle(at, 6, c)
		&"event":
			on.draw_rect(Rect2(at - Vector2(7, 7), Vector2(14, 14)), dark)
			on.draw_rect(Rect2(at - Vector2(5, 5), Vector2(10, 10)), c, false, 2.0)
			on.draw_line(at - Vector2(5, 0), at + Vector2(5, 0), c, 1.5)
		&"store":
			on.draw_arc(at, 6, 0, TAU, 20, dark, 5, true)
			on.draw_arc(at, 6, 0, TAU, 20, c, 2, true)
		&"objective":
			for q : Array in [[9.0, 7.0, dark], [7.0, 3.0, c]]:
				on.draw_line(at - Vector2(q[0], q[0]), at + Vector2(q[0], q[0]), q[2], q[1])
				on.draw_line(at - Vector2(q[0], -q[0]), at + Vector2(q[0], -q[0]), q[2], q[1])


## The overview's rows: [{id, title, visited, here, danger}].
func overview() -> Array:
	var out := []
	for id in [&"taipei", &"new_taipei", &"tamsui", &"keelung", &"songshan"]:
		var d := RegionManager.get_definition(id)
		if d == null:
			continue
		out.append({"id": id, "title": d.title, "visited": RegionManager.visited.has(id), "here": RegionManager.current_id == id,
			"danger": RegionThreat.word(RegionManager.threat_of(id))})
	return out


func _fill_overview() -> void:
	for c in overview_box.get_children():
		overview_box.remove_child(c)
		c.queue_free()
	for r in overview():
		var card := UILook.card()
		(card[0] as Control).custom_minimum_size.x = 380
		var l := Label.new()
		l.theme_type_variation = &"HUDLabel"
		l.text = r.title
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		(card[1] as Control).add_child(l)
		if r.here:
			(card[1] as Control).add_child(UILook.tag("you are here", true))
		(card[1] as Control).add_child(UILook.muted("danger " + String(r.danger).to_lower() if r.visited or r.here else "not yet visited"))
		(card[0] as Control).modulate.a = 1.0 if r.visited or r.here else 0.62
		overview_box.add_child(card[0])
