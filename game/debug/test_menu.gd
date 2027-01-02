class_name TestMenu
extends CanvasLayer
## WP-233: the test menu: everything for trying the game out, to be clicked. Opened with the key left of 1 (` on an American keyboard, § or ` on a European Mac), with Cmd+T, or
## from the pause menu and the title; no F key is needed for anything. The game stands still while it is open.
## Pages: the story's chapters, places, Zhen, the infected, time and weather, the view, a report of something wrong. What is switched is [TestSwitches]; the console's commands do the same.

signal closed

const PAGES := [["story", "Story"], ["places", "Places"], ["zhen", "Zhen"], ["infected", "Infected"], ["world", "Time and weather"], ["view", "View"], ["report", "Something's wrong"]]
const HOURS := [["Before dawn", 4.5], ["Sunrise", 6.0], ["Morning", 9.0], ["Noon", 12.0], ["Afternoon", 16.0], ["Sunset", 18.0], ["Evening", 20.0], ["Midnight", 0.0]]
const SKIES := [["Clear", "clear"], ["Overcast", "overcast"], ["Rain", "rain"], ["Fog", "fog"], ["Storm", "storm"]]
const PACES := [["Normal", 1.0], ["Half", 0.5], ["A quarter", 0.25], ["A tenth", 0.1], ["Twice", 2.0]]
const KINDS := [["Walker", "res://game/characters/infected/walker.tres"], ["Runner", "res://game/characters/infected/variants/runner.tres"], ["Brute", "res://game/characters/infected/variants/brute.tres"],
	["Crawler", "res://game/characters/infected/variants/crawler.tres"], ["Patient", "res://game/characters/infected/variants/patient.tres"]]
## Bundles of things to carry: [name, [[item, how many], ...]].
const KITS := [["Medicine", [["bandage", 4], ["first_aid_kit", 2], ["painkillers", 2], ["suppressant", 3]]], ["Food and water", [["bottled_water", 3], ["instant_noodles", 2], ["bento", 2]]],
	["Weapons", [["baseball_bat", 1], ["police_pistol", 1], ["ammo_9mm", 45], ["police_shotgun", 1], ["ammo_12gauge", 12]]], ["Torch and keys", [["torch", 1], ["batteries", 4], ["keycard_skylobby", 1], ["keycard_observatory", 1], ["crowbar", 1]]],
	["Fuel and parts", [["fuel_can", 2], ["diesel_can", 1]]]]
## What is for the makers (WP-254; they stood on the title): [id, name, scene, in a finished build too, what it is]. A build has the showcase's parts as the Taipei
## region's, but its own scene quits to the framework's demo menu, and the demo is not in it at all (WP-099, D-174).
const MAKERS := [["free_roam", "Free roam", "res://game/world/regions/taipei/taipei_region.tscn", true, "No infected, no hunger, nothing saved, every camera: for looking round."],
	["showcase", "Taipei 101 by itself", "res://taipei101/scenes/taipei101.tscn", false, "The tower with its people, before the outbreak."],
	["demo", "The framework's demo", "res://demo/demo_world.tscn", false, "The room the framework came with."]]
const WIDE := 1040.0
const HIGH := 470.0

static var last_page := "story"

var shot : Image                 # the screen as it was before this opened
var facts := {}
var said : Label
var _body : VBoxContainer
var _scroll : ScrollContainer
var _tabs := {}
var _was_paused := false
var _mouse := Input.MOUSE_MODE_CAPTURED
var _note : LineEdit
var _sent := ""


static func current(tree: SceneTree) -> TestMenu:
	return tree.get_first_node_in_group(&"test_menu") as TestMenu


static func open(tree: SceneTree, page := "") -> TestMenu:
	var old := current(tree)
	if old:
		if page != "":
			old.show_page(page)
		return old
	var m := TestMenu.new()
	m.shot = BugReport.picture(tree)
	m.facts = BugReport.facts(tree)
	if page != "":
		last_page = page
	tree.root.add_child(m)
	return m


func _ready() -> void:
	name = "TestMenu"
	layer = 70
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group(&"test_menu")
	_was_paused = get_tree().paused
	_mouse = Input.mouse_mode
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	UILook.dim(self, 0.74, true)
	var made := UILook.page("Test menu", WIDE, "Key left of 1, or Cmd+T")
	var v : VBoxContainer = made[1]
	var h := HBoxContainer.new()
	h.add_theme_constant_override(&"separation", 18)
	v.add_child(h)
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = 214
	side.add_theme_constant_override(&"separation", 4)
	h.add_child(side)
	for p : Array in PAGES:
		var b := Button.new()
		b.text = p[1]
		b.name = "Page_" + p[0]
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 42
		b.pressed.connect(show_page.bind(p[0]))
		side.add_child(b)
		_tabs[p[0]] = b
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.custom_minimum_size = Vector2(0, HIGH)
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override(&"separation", 8)
	var air := MarginContainer.new()          # between the buttons and the bar that scrolls
	air.add_theme_constant_override(&"margin_right", 12)
	air.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	air.add_child(_body)
	_scroll.add_child(air)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override(&"separation", 10)
	said = UILook.muted("")
	said.name = "Said"
	said.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	said.clip_text = true
	foot.add_child(said)
	var all_off := Button.new()
	all_off.text = "Switch everything off"
	all_off.pressed.connect(func() -> void:
		DevTools.switches.all_off()
		say("Everything is off: the game as it is.")
		show_page(last_page))
	foot.add_child(all_off)
	var done := Button.new()
	done.text = "Back to the game" if _in_world() else "Close"
	done.custom_minimum_size.x = 170
	done.pressed.connect(close)
	foot.add_child(done)
	v.add_child(foot)
	UILook.centred(self, made[0])
	show_page(last_page)


func close() -> void:
	if is_queued_for_deletion():
		return
	remove_from_group(&"test_menu")
	if !_was_paused:
		get_tree().paused = false
		Input.mouse_mode = _mouse
	closed.emit()
	queue_free()


func say(t: String) -> void:
	said.text = t
	said.add_theme_color_override(&"font_color", UILook.BAD if t.begins_with("error") else UILook.LIT)


## Does [param what] (a console line, or a call that answers with words) and says what came of it.
func _do(what: Variant) -> void:
	say(String(DevTools.run(what) if what is String else (what as Callable).call()))


func _in_world() -> bool:
	return get_tree().get_first_node_in_group(&"Player") != null


func show_page(id: String) -> void:
	last_page = id
	for k : String in _tabs:
		(_tabs[k] as Button).set_pressed_no_signal(k == id)
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()
	_scroll.scroll_vertical = 0
	match id:
		"story":
			_story()
		"places":
			_places()
		"zhen":
			_zhen()
		"infected":
			_infected()
		"world":
			_world()
		"view":
			_view()
		"report":
			_report()
	(_tabs[id] as Button).grab_focus()


#region What the pages are made of
func _head(text: String, about := "") -> void:
	if _body.get_child_count() > 0:
		_body.add_child(UILook.gap(1, 6))
	_body.add_child(UILook.heading(text, 20))
	if about != "":
		_body.add_child(UILook.muted(about, true))


func _grid(columns: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = columns
	g.add_theme_constant_override(&"h_separation", 8)
	g.add_theme_constant_override(&"v_separation", 8)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_child(g)
	return g


func _button(into: Control, text: String, what: Variant, can := true, why := "") -> Button:
	var b := Button.new()
	b.text = text
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UILook.clipped(b)
	b.disabled = !can
	b.tooltip_text = why if !can else ""
	b.pressed.connect(func() -> void: _do(what))
	into.add_child(b)
	return b


func _switch(what: String) -> CheckButton:
	var n : Array = TestSwitches.NAMES[what]
	var h := HBoxContainer.new()
	h.custom_minimum_size.y = 46
	h.add_theme_constant_override(&"separation", 14)
	var v := VBoxContainer.new()
	v.add_theme_constant_override(&"separation", -2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var l := Label.new()
	l.text = n[0]
	v.add_child(l)
	var m := UILook.muted(n[1])
	m.add_theme_font_size_override(&"font_size", 15)
	v.add_child(m)
	h.add_child(v)
	var c := CheckButton.new()
	c.name = "Switch_" + what
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.button_pressed = DevTools.switches.is_on(what)
	c.disabled = !_in_world()
	c.toggled.connect(func(yes: bool) -> void:
		DevTools.switches.set_on(what, yes)
		say("%s: %s" % [n[0], "on" if yes else "off"]))
	h.add_child(c)
	_body.add_child(h)
	return c


func _need_world() -> bool:
	if _in_world():
		return false
	_body.add_child(UILook.muted("This works inside the game. Begin somewhere first: Story, or Places.", true))
	return true
#endregion


#region The pages
func _story() -> void:
	_head("Begin anywhere in the story", "Zhen has what a player has by then: his things, his powers, his people. Your own saves are not touched.")
	for a : Array in StoryChapters.ACTS:
		_head(a[0])
		var g := _grid(2)
		for m : Array in a[1]:
			var id : String = m[0]
			_button(g, m[1], func() -> String:
				close()
				if _was_paused:
					get_tree().paused = false
				return StoryChapters.begin(get_tree(), id), StoryChapters.has(id), "No save was made for this one.").name = "Chapter_" + id


func _places() -> void:
	var rm := get_node_or_null(^"/root/RegionManager")
	var here : StringName = rm.current_id if rm and _in_world() else &""
	_head("Go to a place", "In another region the journey takes as long as loading it. The story stays where it is.")
	for r : Array in TestPlaces.regions():
		_head(r[1] + ("  (here)" if r[0] == here else ""))
		var g := _grid(2)
		for p : Dictionary in r[2]:
			_button(g, p.label, func() -> String:
				close()
				if _was_paused:
					get_tree().paused = false
				return TestPlaces.go(get_tree(), p.id)).name = "Place_" + String(p.id)


	_head("Outside the story", "From the title only." if _in_world() else "")
	var g := _grid(3)
	for m : Array in makers():
		var b := _button(g, m[1], func() -> String:
			close()
			GameMode.set_mode(GameMode.Mode.FREE_ROAM if m[0] == "free_roam" else GameMode.Mode.STORY)
			CogitoSceneManager.start_new_game(m[2])
			return "", !_in_world(), "Go back to the title first.")
		b.name = "Maker_" + String(m[0])
		if !_in_world():
			b.tooltip_text = m[4]


## Those of MAKERS that this build has.
static func makers(build := EFTMainMenu.is_export()) -> Array:
	return MAKERS.filter(func(m: Array) -> bool: return (m[3] or !build) and ResourceLoader.exists(m[2]))


func _zhen() -> void:
	if _need_world():
		return
	var s : TestSwitches = DevTools.switches
	for w in ["god", "needs", "ammo"]:
		_switch(w)
	_head("At once")
	var g := _grid(2)
	_button(g, "Full health, fed and rested", s.heal)
	_button(g, "All powers", s.all_powers)
	_head("Infection")
	var h := HBoxContainer.new()
	h.add_theme_constant_override(&"separation", 14)
	var sl := HSlider.new()
	sl.name = "InfectionLevel"
	sl.max_value = 100
	sl.step = 5
	sl.custom_minimum_size.y = 30
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var i := s.infection()
	sl.value = i.exposure if i else 0.0
	var val := Label.new()
	val.custom_minimum_size.x = 170
	var word := func() -> void: val.text = "%d  %s" % [roundi(i.exposure), i.stage_name()] if i else "-"
	word.call()
	sl.value_changed.connect(func(x: float) -> void:
		say(s.set_infection(x))
		word.call())
	h.add_child(sl)
	h.add_child(val)
	_body.add_child(h)
	_head("Put in his bag")
	g = _grid(3)
	for k : Array in KITS:
		var things : Array = k[1]
		var b := _button(g, k[0], func() -> String:
			var got := PackedStringArray()
			for t : Array in things:
				if ItemDatabase.has_item(StringName(t[0])):
					var r := String(DevTools.run("give %s %d" % [t[0], t[1]]))
					if r.begins_with("error") or r.contains("gave 0"):
						return "The bag is full." if got.is_empty() else "%s; then the bag was full." % ", ".join(got)
					got.append("%d %s" % [t[1], ItemDatabase.get_item(StringName(t[0])).name])
			return ", ".join(got))
		b.tooltip_text = ", ".join(things.map(func(t: Array) -> String: return String(t[0]).replace("_", " ")))


func _infected() -> void:
	if _need_world():
		return
	for w in ["unseen", "frozen", "no_new"]:
		_switch(w)
	_head("Put some in front of Zhen", "Six metres away, where they can stand.")
	var g := _grid(3)
	for k : Array in KINDS:
		_button(g, k[0], "spawn %s 1" % String(k[0]).to_lower())
	_button(g, "Five walkers", "spawn walker 5")
	_button(g, "One of each", func() -> String:
		for k : Array in KINDS:
			DevTools.run("spawn %s 1" % String(k[0]).to_lower())
		return "one of each kind")
	_head("Take them away")
	g = _grid(2)
	_button(g, "Kill every one", "kill_all")


func _world() -> void:
	if _need_world():
		return
	_head("Time of day")
	var g := _grid(4)
	for t : Array in HOURS:
		_button(g, t[0], "time %.2f" % float(t[1]))
	_head("Weather")
	g = _grid(5)
	for w : Array in SKIES:
		_button(g, w[0], "weather " + String(w[1]))
	var acc := T101Access.find(get_tree())
	if acc:
		_head("Taipei 101")
		g = _grid(2)
		_button(g, "The power back on" if !acc.power else "The power off", func() -> String:
			acc.set_power(!acc.power)
			show_page("world")
			return "the tower has power" if acc.power else "the tower is dark")


func _view() -> void:
	if _need_world():
		return
	_head("How fast the world runs")
	var g := _grid(5)
	for p : Array in PACES:
		var b := _button(g, p[0], func() -> String:
			Engine.time_scale = p[1]
			show_page("view")
			return "the world runs at %s" % ("its own pace" if p[1] == 1.0 else "%s times its pace" % str(p[1])))
		if is_equal_approx(Engine.time_scale, p[1]):
			b.add_theme_color_override(&"font_color", UILook.LIT)
	_body.add_child(UILook.gap(1, 4))
	for w in ["no_hud", "noclip", "numbers"]:
		_switch(w)
	_head("Look from anywhere")
	g = _grid(2)
	_button(g, "Free camera", func() -> String:
		close()
		if _was_paused:
			get_tree().paused = false
		return "free camera" if FreeCamera.start(get_tree()) else "error: no camera here")
	_button(g, "Type a command", func() -> String:
		close()
		DevTools.show_console(true)
		return "")


func _report() -> void:
	_head("Something's wrong here", "Saves the picture from before this menu opened, the exact spot, the mission and the state of the game in one file on your desktop. Attach that file to your next message. The B key brings you straight here.")
	var h := HBoxContainer.new()
	h.add_theme_constant_override(&"separation", 16)
	_body.add_child(h)
	if shot:
		var t := TextureRect.new()
		t.texture = ImageTexture.create_from_image(shot)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(330, 186)
		t.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		h.add_child(t)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override(&"separation", 10)
	h.add_child(v)
	v.add_child(UILook.muted("What is wrong? (a few words, if you like)"))
	_note = LineEdit.new()
	_note.name = "Note"
	_note.placeholder_text = "the door is open but I cannot get in"
	_note.text_submitted.connect(func(_t: String) -> void: save_report())
	v.add_child(_note)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 10)
	v.add_child(row)
	var b := Button.new()
	b.name = "SaveReport"
	b.text = "Save the report"
	b.pressed.connect(save_report)
	row.add_child(b)
	var f := Button.new()
	f.name = "ShowReport"
	f.text = "Show the file"
	f.disabled = _sent == ""
	f.pressed.connect(func() -> void: OS.shell_show_in_file_manager(_sent, true))
	row.add_child(f)
	v.add_child(UILook.muted("Region %s, at %s" % [facts.get("region", "-"), str(facts.get("zhen", "-"))] if facts.has("zhen") else "On the title screen", true))
	_note.grab_focus.call_deferred()


func save_report() -> String:
	_sent = BugReport.write(get_tree(), shot, facts, _note.text.strip_edges() if _note else "")
	say("Saved: " + _sent.get_file() + (" on your desktop" if _sent.contains("Desktop") else "") if _sent != "" else "error: the file could not be written")
	var f := find_child("ShowReport", true, false) as Button
	if f:
		f.disabled = _sent == ""
	return _sent
#endregion


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"menu") or event.is_action_pressed(&"ui_cancel") or (DevTools.is_menu_key(event) and !(get_viewport().gui_get_focus_owner() is LineEdit)):
		close()
		get_viewport().set_input_as_handled()
