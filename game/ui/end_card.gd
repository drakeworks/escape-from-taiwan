class_name EndCard
extends CanvasLayer
## The end of the game. WP-088 stage 2 (D-145) made it the interim card; WP-089 stage 1 (checkpoint 0141, D-154) makes
## it the ending and its epilogue: when Zhen leaves by a route (or stays), the screen fades to black, the ending
## (Ending.evaluate: the route's good or bitter version) is shown and its recorded lines play (DJ Lulu's broadcast
## if Penglai was exposed, then the route's own), then the epilogue cards one at a time (Next), the last one Zhen's
## mother; then a button returns to the main menu. The game is paused throughout.
## WP-212 stage 3 (D-285): before the pages the ending is watched ([EndFilm]), with its lines; EndFilm.enabled false goes straight to them.
## WP-177 (D-238): a last page, "The other ways out", lists every route: the one taken (good or bitter) and the
## others as not taken, a reason to play again. Nothing is unlocked or saved by it.

const NIGHT_TITLE := "Staying, with no cure to stay for"
static var current : EndCard

var route : StringName
var ending : Ending
## Which page shows: 0 the ending, then the cards (tests).
var page := 0
## The recorded lines played, in order (tests).
var played : Array[String] = []
var _fade : ColorRect
var _box : VBoxContainer
var _heading : Label
var _body : Label
var _foot : Label
var _next : Button
var _voice : AudioStreamPlayer
var _queue : Array[String] = []
## The ending being watched (null once it is over).
var film : EndFilm


static func show_for(tree: SceneTree, id: StringName) -> EndCard:
	var c := EndCard.new()
	c.route = id
	c.ending = Ending.evaluate(tree, id)
	var play_log := tree.root.get_node_or_null(^"PlayLog")   # WP-162
	if play_log:
		play_log.ending(id, c.ending.good, c.ending.score)
	tree.root.add_child(c)
	return c


func _ready() -> void:
	current = self
	layer = 30
	add_to_group(&"covers_hud")
	process_mode = Node.PROCESS_MODE_ALWAYS
	if ending == null:
		ending = Ending.evaluate(get_tree(), route)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fade)
	var centre := CenterContainer.new()   # the picture check: anchored to the centre, the text sat high
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.add_child(centre)
	_box = VBoxContainer.new()
	_box.custom_minimum_size = Vector2(760, 0)
	_box.add_theme_constant_override("separation", 20)
	_box.modulate.a = 0.0
	var room := MarginContainer.new()
	room.add_theme_constant_override("margin_bottom", 88)      # the spoken line stands there (Subtitles, WP-240)
	room.add_child(_box)
	centre.add_child(room)
	UIFit.keep(centre, true, room)
	_heading = Label.new()
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_heading.theme_type_variation = &"Title"
	_heading.add_theme_font_size_override("font_size", 46)
	_box.add_child(_heading)
	_body = Label.new()
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_theme_font_size_override("font_size", 24)
	_box.add_child(_body)
	_foot = Label.new()
	_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_foot.theme_type_variation = &"Muted"
	_foot.add_theme_font_size_override("font_size", 18)
	_box.add_child(_foot)
	_next = Button.new()
	_next.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_next.custom_minimum_size = Vector2(240, 48)
	_next.pressed.connect(next_page)
	_box.add_child(_next)
	_voice = AudioStreamPlayer.new()
	_voice.bus = VoiceLibrary.bus()
	_voice.process_mode = Node.PROCESS_MODE_ALWAYS
	_voice.finished.connect(_play_next)
	add_child(_voice)
	_show_page()
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var watched := false
	if EndFilm.enabled and EndFilm.pick(ending) != "":
		_box.hide()
		var out := create_tween()
		out.tween_property(_fade, "color:a", 1.0, 0.05 if StorySequence.fast else 1.5)
		await out.finished
		film = EndFilm.play(self, ending)
		_fade.hide()   # (the film has its own black)
		await film.finished
		if !is_inside_tree():
			return
		played.append_array(film.played)
		film.queue_free()
		film = null
		watched = true
		_fade.show()
		_box.show()
	_next.grab_focus.call_deferred()   # WP-098 stage 3: A (or Enter) turns the page with a gamepad
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.01 if watched else 1.5)
	tw.tween_property(_box, "modulate:a", 1.0, 1.0)
	if watched:
		return
	tw.tween_callback(func():
		_queue.assign(ending.lines)
		_play_next())


## How many pages: the ending, the cards, then the routes page (WP-177).
func page_count() -> int:
	return 1 + ending.cards.size() + 1


## The routes page's lines: [title, "taken: good" / "taken: bitter" / "not taken"] for every route, in order.
func route_lines() -> Array:
	var out := []
	var routes := get_node_or_null(^"/root/Routes")
	if routes == null:
		return out
	for id in routes.ids():
		var def : RouteDefinition = routes.definition(id)
		var state := "not taken"
		if id == route:
			state = "taken: the good ending" if ending.good else "taken: the bitter ending"
		elif route == Ending.NIGHT_SHIFT and routes.departed == id:
			state = "taken by the others"
		out.append([def.title if def else String(id), state])
	out.append([NIGHT_TITLE, "taken" if route == Ending.NIGHT_SHIFT else "not taken"])   # WP-212: "I stay"
	return out


func _show_page() -> void:
	if page == 0:
		var routes := get_node_or_null(^"/root/Routes")
		var def : RouteDefinition = routes.definition(route) if routes else null
		_heading.text = ending.title
		_body.text = ending.text
		_foot.text = (def.title if def else NIGHT_TITLE) + ("" if ending.good else "  ·  the bitter ending")
	elif page == page_count() - 1:
		_heading.text = "The other ways out"
		var rows := PackedStringArray()
		for r in route_lines():
			rows.append("%s  —  %s" % [r[0], r[1]])
		_body.text = "\n".join(rows) + "\n\nEach way out has a good and a bitter ending."
		_foot.text = ""
	else:
		var c : Array = ending.cards[page - 1]
		_heading.text = c[0]
		_body.text = c[1]
		_foot.text = "%d / %d" % [page, ending.cards.size()]
	_next.text = "Next" if page < page_count() - 1 else "Return to the main menu"


## The next page; after the last, the main menu.
func next_page() -> void:
	if page >= page_count() - 1:
		to_menu()
		return
	page += 1
	_show_page()


func _play_next() -> void:
	var subs := Subtitles.get_or_make(get_tree()) if is_inside_tree() else null
	if subs:   # WP-089 stage 3: the card's own lines are subtitled too (the picture check: Lulu's broadcast had none)
		subs.process_mode = Node.PROCESS_MODE_ALWAYS
		subs.clear()
	if _queue.is_empty() or !is_inside_tree():
		return
	var id : String = _queue.pop_front()
	played.append(id)
	var info := VoiceLibrary.line(id)
	if subs and !info.is_empty():
		subs.show_line(String(info.get("speaker", "")), String(info.get("subtitle", "")))
	var s : AudioStream = load(id) if id.begins_with("res://") else VoiceLibrary.stream(id)   # (a sound between the lines, WP-210: what knocks in the hold)
	if subs and id == Ending.KNOCK:
		subs.show_line("", "(Three knocks, from inside the hull.)")
	if s == null:
		_play_next()
		return
	_voice.stream = s
	_voice.play()


## Back to the main menu (a reset load, as the pause menu's button does).
func to_menu() -> void:
	close()
	var menu : String = ProjectSettings.get_setting("application/run/main_scene", "")
	if menu != "":
		CogitoSceneManager.load_next_scene(menu, "", CogitoSceneManager.TEMP_SLOT, CogitoSceneManager.CogitoSceneLoadMode.RESET)


## Removes the card and unpauses (to_menu; tests).
func close() -> void:
	var subs := Subtitles.find(get_tree())
	if subs:
		subs.clear()
	get_tree().paused = false
	if current == self:
		current = null
	queue_free()
