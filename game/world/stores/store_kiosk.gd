class_name StoreKiosk
extends CanvasLayer
## The kiosk of a convenience store (WP-116, D-069): 7GO "GO Station", FamiWay "FamiWay Hub". Works only
## when the store has power (StorePower). Services follow the brand's kiosk_services:
## - news: the news feed, newest first, following the story (WP-187, D-254: [constant NEWS]; the same words as the
##   voiced kiosk lines and the radio's emergency bulletins);
## - board: the survivor request board, which starts side missions (BOARD_MISSIONS);
## - map ("printing"): prints the district map once (item district_map; flag map_flag, read by the world
##   map in WP-064);
## - pass ("tickets"): prints a transport pass once (item transport_pass; flag "pass/printed", used by the
##   escape routes in WP-088).
## - points (WP-119): scans the receipts carried into loyalty points and lists the rewards (one button each,
##   "Service_redeem_<item>", and Back); album: files collectible pieces and pays completed sets (Money).
## Opening it pauses the player's movement like the inventory; Escape or Close leaves.

signal service_used(service: StringName)

const BOARD_MISSIONS := [&"board_medicine", &"t101_pharmacy"]   # one accepted per visit, in order
## The news feed (WP-187, D-254): each item shows once its story flag is set ("" = from the first night), newest
## first, at most [constant NEWS_SHOWN]. "voice" takes the words from the voice script (the anchor's and the
## announcer's lines), "radio" from the emergency service's bulletin of that id (RadioSchedule).
const NEWS := [
	{"after": "", "title": "Violence at Xinyi General Hospital", "voice": "kiosk.news_1"},
	{"after": "a1_prologue_done", "title": "Emergency broadcast: evacuation buses", "voice": "kiosk.emergency"},
	{"after": "a1_prologue_done", "title": "MRT stopped on every line", "voice": "kiosk.news_2"},
	{"after": "a1_morning_done", "title": "Emergency broadcast: lock your doors", "voice": "kiosk.emergency_2"},
	{"after": "a1_tower_done", "title": "Cases across Taiwan; all flights grounded", "voice": "kiosk.news_3"},
	{"after": "a1_tower_done", "title": "Evacuations suspended", "radio": &"r_em_2"},
	{"after": "a2_done", "title": "Screening points closed", "radio": &"r_em_3"},
	{"after": "a4_last_night_started", "title": "This is a recorded message", "radio": &"r_em_4"},
]
const NEWS_SHOWN := 3

var power : StorePower
## Flag set by printing the map: "map/<district>" (the store's "district" meta, set by its district).
var map_flag := ""
var map_printed := false
var pass_printed := false
## The screen page: &"" (services) or &"points" (the rewards).
var page : StringName = &""
var is_open := false
var player : Node
var pic
var _panel : PanelContainer
var _text : Label
var _buttons : VBoxContainer


static func attach(p: StorePower) -> StoreKiosk:
	var k := StoreKiosk.new()
	k.name = "Kiosk"
	k.power = p
	k.layer = 8
	p.add_child(k)
	return k


func kiosk_name() -> String:
	var b := power.store.brand if power and power.store else null
	if b and String(b.get("kiosk_name")) != "":
		return String(b.kiosk_name)
	return (String(b.display_name) if b else "Store") + " Kiosk"


func services() -> Array[StringName]:
	var out : Array[StringName] = [&"news", &"board"]
	var b := power.store.brand if power and power.store else null
	var listed : PackedStringArray = b.kiosk_services if b else PackedStringArray()
	if "printing" in listed:
		out.append(&"map")
	if "tickets" in listed:
		out.append(&"pass")
	out.append(&"points")
	out.append(&"album")
	return out


func _ready() -> void:
	visible = false
	if map_flag == "" and power and power.store:
		map_flag = "map/" + String(power.store.get_meta(&"district", "local"))
	_build_ui()


#region Opening
func open(p_pic) -> bool:
	pic = p_pic
	player = pic.get_parent() if pic else null
	if !power.store.power_on:
		_hint("%s: no power." % kiosk_name())
		return false
	is_open = true
	visible = true
	page = &""
	_rebuild_buttons()
	_show_text("%s\nChoose a service." % kiosk_name())
	if player:
		player.set("is_showing_ui", true)
		if player.has_method("_on_pause_movement"):
			player._on_pause_movement()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	return true


func close() -> void:
	if !is_open:
		return
	is_open = false
	visible = false
	if player:
		player.set("is_showing_ui", false)
		if player.has_method("_on_resume_movement"):
			player._on_resume_movement()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
#endregion


#region Services
## The news items the story has reached, newest first: [{title, text}] (WP-187).
static func news_items(tree: SceneTree) -> Array:
	var out := []
	for n in NEWS:
		if !RadioSchedule._flag(tree, n.after):
			continue
		var text := ""
		if n.has("voice"):
			var l := VoiceLibrary.line(n.voice)
			text = String(l.get("subtitle", l.get("text", "")))
		else:
			text = String(RadioSchedule.segment(n.radio).get("text", ""))
		out.push_front({"title": n.title, "text": text})
	return out


static func news_text(tree: SceneTree) -> String:
	var parts := PackedStringArray()
	for n in news_items(tree).slice(0, NEWS_SHOWN):
		parts.append("%s\n%s" % [String(n.title).to_upper(), n.text])
	return "NEWS FEED · newest first\n\n" + "\n\n".join(parts)


#region Services
func use(service: StringName) -> String:
	if !power.store.power_on:
		return _show_text("The screen is dark.")
	var text := ""
	match service:
		&"news":
			text = news_text(get_tree())
		&"board":
			text = _board()
		&"map":
			text = _print(&"district_map", "map")
		&"pass":
			text = _print(&"transport_pass", "pass")
		&"points":
			text = _points()
		&"album":
			text = _album()
		&"back":
			page = &""
			text = "%s\nChoose a service." % kiosk_name()
		_:
			if String(service).begins_with("redeem_"):
				var item := StringName(String(service).trim_prefix("redeem_"))
				text = Money.redeem(_player_inv(), item, player as Node3D) + "\n\n" + _rewards_text()
			else:
				text = "Not available here."
	service_used.emit(service)
	_rebuild_buttons()
	return _show_text(text)


func _player_inv() -> InventoryPD:
	return player.get("inventory_data") as InventoryPD if player else null


func _points() -> String:
	page = &"points"
	var got := Money.scan_receipts(_player_inv())
	var head := ("Scanned your receipts: +%d points.\n" % got) if got > 0 else ""
	return "LOYALTY POINTS\n" + head + _rewards_text()


func _rewards_text() -> String:
	var lines := ["Balance: %d points." % Money.points()]
	for id in Money.REWARDS:
		lines.append("%s: %d" % [ItemDatabase.get_item(id).name, int(Money.REWARDS[id])])
	return "\n".join(lines)


func _album() -> String:
	var lines : Array[String] = ["COLLECTOR'S ALBUM"]
	lines.append_array(Money.file_pieces(_player_inv(), player as Node3D))
	lines.append_array(Money.album_lines())
	return "\n".join(lines)


func _board() -> String:
	var lines := ["SURVIVOR REQUEST BOARD"]
	var started := false
	for id in BOARD_MISSIONS:
		var def := MissionManager.definition(id)
		if def == null:
			continue
		var st := MissionManager.status(id)
		if st == MissionManager.Status.AVAILABLE and !started and MissionManager.start(id):
			started = true
			lines.append("Accepted: %s" % def.title)
		else:
			lines.append("%s (%s)" % [def.title, String(MissionManager.Status.keys()[st]).to_lower()])
	if lines.size() == 1:
		lines.append("No requests.")
	return "\n".join(lines)


func _print(item: StringName, what: String) -> String:
	var done := map_printed if what == "map" else pass_printed
	if done:
		return "Out of paper."
	var inv := player.get("inventory_data") as InventoryPD if player else null
	if inv == null or !inv.pick_up_slot_data(ItemDatabase.make_slot(item, 1)):
		return "Your hands are full."
	if what == "map":
		map_printed = true
		MissionManager.set_flag(map_flag)
	else:
		pass_printed = true
		MissionManager.set_flag("pass/printed")
	NoiseSystem.emit_noise(power.store.global_position, 6.0, 0.3, NoiseEvent.Type.OTHER, power.store)   # printer
	return "Printed: %s." % ItemDatabase.get_item(item).name
#endregion


#region UI
func _build_ui() -> void:
	var pg := UILook.page("Service machine", 800.0)
	_panel = pg[0]
	UILook.centred(self, _panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 22)
	(pg[1] as Control).add_child(row)
	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override(&"separation", 4)
	_buttons.custom_minimum_size = Vector2(280, 0)
	row.add_child(_buttons)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(450, 330)
	row.add_child(_text)


func _rebuild_buttons() -> void:
	for c in _buttons.get_children():
		_buttons.remove_child(c)
		c.queue_free()
	var names := {&"news": "News", &"board": "Request board", &"map": "Print district map", &"pass": "Print transport pass",
		&"points": "Loyalty points", &"album": "Collector's album"}
	var list : Array[StringName] = services()
	if page == &"points":
		list.clear()
		for id in Money.REWARDS:
			var rid := StringName("redeem_" + String(id))
			list.append(rid)
			names[rid] = "%s (%d)" % [ItemDatabase.get_item(id).name, int(Money.REWARDS[id])]
		list.append(&"back")
		names[&"back"] = "Back"
	for s in list:
		var b := Button.new()
		b.text = names[s]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.name = "Service_" + String(s)
		b.pressed.connect(use.bind(s))
		_buttons.add_child(b)
	var close_b := Button.new()
	close_b.text = "Close"
	close_b.name = "Close"
	close_b.pressed.connect(close)
	_buttons.add_child(close_b)
	if is_open:
		_focus_first.call_deferred()


## Deferred: by then a quicker rebuild may have replaced the buttons, so the first live one takes the focus.
func _focus_first() -> void:
	for c in _buttons.get_children():
		if c is Button and c.is_inside_tree() and !c.is_queued_for_deletion():
			(c as Button).grab_focus()
			return


func button_names() -> Array:
	return _buttons.get_children().map(func(c): return String(c.name))


func _show_text(t: String) -> String:
	_text.text = t
	return t


func _hint(text: String) -> void:
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)
#endregion
