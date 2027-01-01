extends Node
class_name DiscoveryDirector
## WP-070 (D-189): a child "Discoveries" of the EFT player. When a region loads it places that region's notes and
## phones (Discoveries.ENTRIES with a region) near their anchors; reading one shows a card (the title and the
## text) and adds it to the journal. Every few seconds it adds what the story has made known (the mother's messages,
## the evidence: "A voice message got through.") and says once when something new is on the radio.

const TICK := 3.0
const CARD_LAYER := 8
const RINGS := [1.5, 2.5, 3.5, 5.0, 7.0, 10.0, 14.0, 18.0, 22.0]   # out past a road-out zone (8 x 30 m) when needed
const EXIT_MARGIN := 2.0
const PROP_GROUP := &"discovery_prop"

var props := {}                # id -> the prop placed in this region
var _since := 0.0
static var _told_radio := {}   # kept over a load (WP-197: each load told of the same programme again)
var card : CanvasLayer
var _card_title : Label
var _card_text : Label
var _card_left := 0.0
var _card_at := Vector3.ZERO
var audio : RadioPlayback      # WP-094: a voice message heard as it arrives


func _ready() -> void:
	if CogitoSceneManager.last_load_mode == CogitoSceneManager.CogitoSceneLoadMode.RESET:
		_told_radio.clear()
	audio = RadioPlayback.new()
	audio.name = "MessageAudio"
	add_child(audio)
	_build_card()
	_place.call_deferred()


func _process(delta: float) -> void:
	if _card_left > 0.0:
		_card_left -= delta
		var p := get_parent() as Node3D
		if _card_left <= 0.0 or (p and p.global_position.distance_to(_card_at) > 2.5):   # read, or walked away
			close_card()
	_since += delta
	if _since >= TICK:
		_since = 0.0
		tick()


## Adds what the story made known and tells of new radio segments.
func tick() -> void:
	var tree := get_tree()
	if tree.current_scene is FamiWayPrologue:
		return      # the night it began: "Lock your doors" was on the radio before the first customer was served (WP-247)
	for id in Discoveries.refresh(tree):
		var e := Discoveries.entry(id)
		var what := "A voice message got through: %s" if e.kind == &"voice" else "Added to the journal: %s."
		StoryKit.hint(tree, what % (e.text if e.kind == &"voice" else e.title))
		if e.has("voice"):
			audio.play(String(e.voice))
	for s in RadioSchedule.on_air(tree, RadioSchedule.hour(tree)):
		if !RadioSchedule.is_heard(tree, s.id) and !_told_radio.has(s.id):
			_told_radio[s.id] = true
			StoryKit.hint(tree, "On the radio, %s: \"%s\". (J: the journal)" % [s.name, s.title])


#region Props
func _place() -> void:
	for i in 3:
		await get_tree().process_frame
	var scene := get_tree().current_scene
	var def := RegionManager.current()
	if def == null and scene:
		def = RegionManager.region_for_scene(scene.scene_file_path)
	if scene == null or def == null:
		return
	for id in Discoveries.props_in(def.id):
		var where : String = Discoveries.entry(id).anchor
		var at := anchor(where) if where.begins_with("on:") else spot(where)   # (WP-215: "on:" lies exactly there, on something of its own)
		if at != Vector3.INF:
			props[id] = _prop(scene, id, at)


## The anchor's position (Vector3.INF if the region has none).
func anchor(a: String) -> Vector3:
	var tree := get_tree()
	if a == "safehouse":
		var z := tree.get_first_node_in_group(SafeZone.GROUP) as Node3D
		return z.global_position if z else Vector3.INF
	if a.begins_with("node:") or a.begins_with("on:"):   # a named node (the first found)
		var n := tree.current_scene.find_child(a.get_slice(":", 1), true, false) as Node3D if tree.current_scene else null
		return n.global_position if n else Vector3.INF
	if a == "store":
		var stores := tree.get_nodes_in_group(&"store_outpost")
		stores.sort_custom(func(x, y): return String(x.store_id()) < String(y.store_id()))
		return (stores[0] as StoreOutpost).arrival() if stores.size() > 0 else Vector3.INF
	if a.begins_with("exit"):
		var to := StringName(a.get_slice(":", 1)) if a.contains(":") else &""
		var exits := tree.get_nodes_in_group(&"travel_exits")
		exits.sort_custom(func(x, y): return String(x.destination) < String(y.destination))
		for e in exits:
			if to == &"" or (e as TravelExit).destination == to:
				return (e as Node3D).global_position
		return (exits[0] as Node3D).global_position if exits.size() > 0 else Vector3.INF
	return Vector3.INF


## A free spot on level ground near the anchor (in its sight within 5 m), outside every road out's zone
## (Vector3.INF if none).
func spot(anchor_name: String) -> Vector3:
	var a := anchor(anchor_name)
	if a == Vector3.INF:
		return a
	var space := get_viewport().world_3d.direct_space_state
	var base := _ground(space, a + Vector3.UP, 3.0)
	if base == Vector3.INF:   # an anchor above or below its ground (a road out's marker over a raised freeway)
		base = _ground(space, a + Vector3.UP * 12.0, 30.0)
	if base != Vector3.INF and !_wide(space, base):   # an anchor over a freeway's median barrier: the road beside it (WP-204: the notes lay on the barrier)
		for k in 4:
			var beside := _ground(space, a + Vector3(cos(k * PI * 0.5), 0, sin(k * PI * 0.5)) * 1.6 + Vector3.UP, 3.0)
			if beside != Vector3.INF and beside.y < base.y and _wide(space, beside):
				base = beside
				break
	var eye := (base if base != Vector3.INF else a) + Vector3.UP * 1.0
	# WP-190 (D-258): by a road out, the note lies on the region's side, so it is reached without walking
	# through the exit's zone (Songshan's fuel log lay past the exit: the walk there brought up the journey's
	# offer). The region's side: nearer the region's arrival closest to the exit.
	var inside := _inside_ref(a) if anchor_name.begins_with("exit") else Vector3.INF
	for d in RINGS:
		if inside != Vector3.INF:
			var best := Vector3.INF
			for k in 12:
				var ang := k * TAU / 12.0
				var p : Vector3 = a + Vector3(cos(ang), 0, sin(ang)) * float(d)
				var g := _ground(space, Vector3(p.x, eye.y + 0.5, p.z), 3.5)
				if g == Vector3.INF or absf(g.y - (eye.y - 1.0)) > 0.6:
					continue
				if (float(d) <= 5.0 and _blocked(space, eye, g + Vector3.UP * 0.4)) or _crowded(space, g) or in_exit(g) or !_wide(space, g) or !_open_above(space, g) or !_reachable(space, g):
					continue
				if best == Vector3.INF or g.distance_to(inside) < best.distance_to(inside):
					best = g
			if best != Vector3.INF and best.distance_to(inside) < a.distance_to(inside) + 2.0:
				return best
			continue
		for k in 12:
			var ang := k * TAU / 12.0
			var p : Vector3 = a + Vector3(cos(ang), 0, sin(ang)) * float(d)
			var g := _ground(space, Vector3(p.x, eye.y + 0.5, p.z), 3.5)
			if g == Vector3.INF or absf(g.y - (eye.y - 1.0)) > 0.6:
				continue
			# in the anchor's sight when close (not behind a wall); farther out (past a road out's gate) level ground will do
			if (float(d) <= 5.0 and _blocked(space, eye, g + Vector3.UP * 0.4)) or _crowded(space, g) or in_exit(g) or !_wide(space, g) or !_open_above(space, g) or !_reachable(space, g):
				continue
			return g
	return Vector3.INF


## The region's arrival nearest [param exit_pos] (Vector3.INF if the region has none).
func _inside_ref(exit_pos: Vector3) -> Vector3:
	var root := get_tree().current_scene
	var best := Vector3.INF
	if root and "connectors" in root:
		for c in root.get("connectors"):
			var p := (c as Node3D).global_position
			if best == Vector3.INF or p.distance_to(exit_pos) < best.distance_to(exit_pos):
				best = p
	return best


## True inside a road out's zone (with a margin): reading there would bring up the journey's offer.
func in_exit(g: Vector3) -> bool:
	for e in get_tree().get_nodes_in_group(&"travel_exits"):
		var te := e as TravelExit
		var l := te.to_local(g)
		if absf(l.x) <= te.size.x * 0.5 + EXIT_MARGIN and absf(l.z) <= te.size.z * 0.5 + EXIT_MARGIN and absf(l.y) <= te.size.y:
			return true
	return false


## Ground as wide as a step on each side: not the top of a barrier or a kerb's edge.
func _wide(space: PhysicsDirectSpaceState3D, g: Vector3) -> bool:
	for k in 4:
		var f := _ground(space, g + Vector3(cos(k * PI * 0.5), 0, sin(k * PI * 0.5)) * 0.35 + Vector3.UP * 0.3, 0.6)
		if f == Vector3.INF or absf(f.y - g.y) > 0.12:
			return false
	return true


## Open sky or ceiling height over a spot: nothing within 1.8 m above it. A note found by the ground probe on a
## shelf inside a kiosk was out of reach (Keelung's torn manifest, under furniture; WP-195 interaction sweep).
func _open_above(space: PhysicsDirectSpaceState3D, g: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(g + Vector3.UP * 0.05, g + Vector3.UP * 1.8, 1)
	return space.intersect_ray(q).is_empty()


## Somewhere to stand within arm's reach: on one of eight sides, floor 0.9 m off with headroom, and a clear line from
## the eye there to the spot. Keelung's two notes on a kiosk's deep counter passed the other checks and could not be
## picked up from any side (WP-195 interaction sweep).
func _reachable(space: PhysicsDirectSpaceState3D, g: Vector3) -> bool:
	for k in 8:
		var dir := Vector3(cos(k * TAU / 8.0), 0, sin(k * TAU / 8.0))
		var f := _ground(space, g + dir * 0.9 + Vector3.UP * 1.0, 3.0)
		if f == Vector3.INF or f.y > g.y + 0.1 or g.y - f.y > 1.2:
			continue
		if !space.intersect_ray(PhysicsRayQueryParameters3D.create(f + Vector3.UP * 0.1, f + Vector3.UP * 1.7, 1)).is_empty():
			continue
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(f + Vector3.UP * 1.5, g + Vector3.UP * 0.1, 1)).is_empty():
			return true
	return false


func _ground(space: PhysicsDirectSpaceState3D, from: Vector3, depth: float) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * depth, 1)
	var hit := space.intersect_ray(q)
	if hit.is_empty() or (hit.normal as Vector3).y < 0.85:
		return Vector3.INF
	return hit.position


func _blocked(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b, 1)
	return !space.intersect_ray(q).is_empty()


func _crowded(space: PhysicsDirectSpaceState3D, g: Vector3) -> bool:
	# Two finds by one anchor took the same spot, one covering the other (New Taipei's collection memo under the
	# student's phone; WP-195 interaction sweep): keep each clear of those already placed.
	for other in props.values():
		if is_instance_valid(other) and (other as Node3D).global_position.distance_to(g) < 1.2:
			return true
	var q := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 1.2, 0.8)
	q.shape = box
	q.transform = Transform3D(Basis(), g + Vector3.UP * 0.7)
	q.collision_mask = 1
	return !space.intersect_shape(q, 1).is_empty()


func _prop(scene: Node, id: StringName, at: Vector3) -> StaticBody3D:
	var e := Discoveries.entry(id)
	var phone : bool = e.kind == &"phone"
	var b := StaticBody3D.new()
	b.name = "Discovery_" + String(id)
	b.set_script(load("res://game/world/regions/taipei/t101_prop.gd"))
	b.set("text", "Look at the phone" if phone else "Read")
	b.set("action", func(_pic): read(id))
	b.collision_layer = 1
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.45, 0.12, 0.45)
	cs.shape = bs
	cs.position.y = 0.06
	b.add_child(cs)
	var on : bool = String(e.anchor).begins_with("on:")   # (what it lies on shows it)
	var mi := StreetKit.single("phone_lost" if phone else "note_sheet", Color.WHITE, -0.2)
	mi.position.y = 0.022   # over the paint and patches drawn on a road
	mi.visible = !on
	if phone and !on:   # its screen is still lit: easier to see at night
		var glow := OmniLight3D.new()
		glow.light_color = Color(0.6, 0.75, 1.0)
		glow.light_energy = 0.25
		glow.omni_range = 0.9
		glow.shadow_enabled = false
		glow.distance_fade_enabled = true
		glow.distance_fade_begin = 18.0
		glow.distance_fade_length = 6.0
		glow.position.y = 0.12
		b.add_child(glow)
	mi.rotation.y = float(hash(id) % 628) / 100.0
	b.add_child(mi)
	var ot := ObjectiveTarget.new()
	ot.target_id = StringName("discovery_" + String(id))
	b.add_child(ot)
	b.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	b.add_to_group(PROP_GROUP)
	scene.add_child(b)
	b.global_position = at
	return b
#endregion


#region Reading
## Zhen reads [param id]: the card shows it; the journal has it (a mission it starts is offered).
func read(id: StringName) -> void:
	var first := Discoveries.find(get_tree(), id)
	var e := Discoveries.entry(id)
	show_card(e.title, e.text)
	if first:
		StoryKit.hint(get_tree(), "Added to the journal: %s." % e.title)


func show_card(title: String, text: String) -> void:
	_card_title.text = title
	_card_text.text = text
	card.visible = true
	var p := get_parent() as Node3D
	_card_at = p.global_position if p else Vector3.ZERO
	_card_left = clampf(4.0 + text.split(" ").size() / 3.0, 8.0, 25.0)


func close_card() -> void:
	card.visible = false
	_card_left = 0.0


func is_card_open() -> bool:
	return card.visible


func _unhandled_input(event: InputEvent) -> void:
	if card.visible and event.is_action_pressed(&"ui_cancel"):
		close_card()
		get_viewport().set_input_as_handled()


func _build_card() -> void:
	card = CanvasLayer.new()
	card.layer = CARD_LAYER
	card.visible = false
	add_child(card)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(c)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.93, 0.91, 0.84, 0.96)
	sb.set_content_margin_all(22)
	sb.set_corner_radius_all(3)
	panel.add_theme_stylebox_override(&"panel", sb)
	panel.custom_minimum_size = Vector2(560, 0)
	c.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override(&"separation", 12)
	panel.add_child(v)
	_card_title = Label.new()
	_card_title.add_theme_font_size_override(&"font_size", 20)
	_card_title.add_theme_color_override(&"font_color", Color(0.25, 0.18, 0.1))
	v.add_child(_card_title)
	_card_text = Label.new()
	_card_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_text.custom_minimum_size = Vector2(516, 0)
	_card_text.add_theme_font_size_override(&"font_size", 17)
	_card_text.add_theme_color_override(&"font_color", Color(0.12, 0.1, 0.08))
	v.add_child(_card_text)
	var k := Label.new()
	k.text = "Kept in the journal (J)."
	k.add_theme_font_size_override(&"font_size", 13)
	k.add_theme_color_override(&"font_color", Color(0.4, 0.35, 0.3))
	v.add_child(k)
#endregion
