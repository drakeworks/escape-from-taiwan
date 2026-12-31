extends Survivor
class_name StoreClerk
## WP-120 (D-197): a store run by its surviving clerk. Ah-Bing, the 7GO's night clerk in Xinyi South, stands behind
## his counter; talking to him (a dialogue built each time) offers:
## - **Trade** (a Trader: `seven_go_clerk.tres`, the usual barter by value).
## - **News:** a rumour, a new one each day.
## - **A favour:** one request at a time ([constant REQUESTS]): bring what he asks and get the reward; the next
##   request comes the day after.
## **The store's state** follows the world (WorldEvents' records and the day count):
## - each new day the shelves restock one of each item below the starting stock;
## - a supply drop in the region in the last day adds two bottles of water and two tins to his stock;
## - after a horde through the region (the last [constant SHUT_HOURS] hours) or at Extreme threat, the shutter is
##   down: "Not today."
## State in the global "clerk/<id>" (saved); the stock in the trader's own ("trade/<id>").

const SHUT_HOURS := 12.0
const RUMOURS := ["Penglai's trucks come down Civic Boulevard before dawn, lights off. They don't stop for anyone.",
	"The FamiWay across the lane? Its night man went home sick on the first night. Some say he came back.",
	"There's a woman on the radio at night reading names. People write theirs on their doors for her.",
	"The aunties at the temple in Yonghe trade rice for diesel. Be polite, they have fireworks.",
	"Somebody's living on the 33rd floor of the tower. Lights, some nights.",
	"Keelung's port is closed, they say, unless you have papers. Or friends. Or money, and money's paper now."]
## [what he asks (id -> count), what he gives (id -> count), what he says]
const REQUESTS := [
	[{&"batteries": 2}, {&"canned_food": 3}, "My radio's dying. Two batteries and the tins under the counter are yours."],
	[{&"bandage": 2}, {&"ammo_9mm": 12}, "I cut my hand on a shutter. Two bandages, and you can have the box a cop left here."],
	[{&"bottled_water": 3}, {&"painkillers": 2}, "The pipes went dry. Three bottles of water for my last painkillers."],
	[{&"duct_tape": 2}, {&"batteries": 3}, "The back door won't hold. Two rolls of tape for three batteries."],
]
const TRADER := preload("res://game/systems/trade/traders/seven_go_clerk.tres")

var clerk_id := "seven_go"
var store : Node3D
var trader : Trader
var trade_menu : TraderMenu
var _pic


## Puts a clerk behind [param s]'s counter (in its staff gap, facing the sales floor), as a child of [param parent]
## (outside the navigation region: the store is baked, the clerk is not).
static func place(parent: Node, s: StoreInstance, display := "Ah-Bing, the 7GO's night clerk") -> StoreClerk:
	var c := (load(StoryKit.SURVIVOR_SCENE) as PackedScene).instantiate()
	c.set_script(load("res://game/world/stores/store_clerk.gd"))
	var clerk := c as StoreClerk
	clerk.name = "Clerk"
	clerk.display_name = display
	clerk.voice_character = &""
	clerk.store = s
	var h := clerk.get_node_or_null(^"Model/Humanoid")
	if h:
		h.set("catalog_id", &"character.clerk")   # the 7GO's stripes
	var r : Rect2 = s.areas.get(&"counter", Rect2(0, -3, 2, 1))
	var local := Vector3(r.position.x + StoreBuilder.COUNTER.z + StoreBuilder.STAFF_GAP * 0.5, 0.1, r.get_center().y)
	parent.add_child(clerk)
	clerk.global_position = s.to_global(local)
	var toward := s.to_global(local + Vector3(-1, 0, 0))
	StoryKit.face(clerk, toward)
	return clerk


func _ready() -> void:
	super._ready()
	trader = Trader.new(TRADER)
	protected = true
	story_npc = true
	dialogue = DialogueDefinition.new()   # rebuilt each time he is spoken to
	_update_text()


func state() -> Dictionary:
	var key := "clerk/" + clerk_id
	var st = CogitoSceneManager.get_global(key)
	if !(st is Dictionary):
		st = {"day": -1, "request": 0, "request_day": -1, "drop_seen": -1.0}
		CogitoSceneManager.set_global(key, st)
	return st


## The world's hours (WorldEvents' count) and day.
static func hours() -> float:
	return float(WorldEvents.state().get("hours", 0.0))


static func day() -> int:
	return int(hours() / 24.0)


## "" if the store is open, else why not.
func shut_reason() -> String:
	var region := RegionManager.current()
	var rid := String(region.id) if region else ""
	var hordes : Dictionary = WorldEvents.state().get("last_horde", {})
	if hordes.has(rid) and hours() - float(hordes[rid]) < SHUT_HOURS:
		return "\"Not today. A horde came through. I'm not lifting that shutter till they're gone. Come back tomorrow.\""
	if RegionManager.threat_of(StringName(rid)) >= 1.5 and rid != "":
		return "\"Not with the streets like this. Come back when it's quieter.\""
	return ""


## Brings the store up to date: the day's restock and a supply drop's share.
func catch_up() -> void:
	var st := state()
	var stock := trader.stock()
	if int(st.day) < day():
		for item in TRADER.stock:
			if int(stock.get(item, 0)) < int(TRADER.stock[item]):
				stock[item] = int(stock.get(item, 0)) + 1
		st.day = day()
	var region := RegionManager.current()
	var drops : Dictionary = WorldEvents.state().get("last_drop", {})
	if region and drops.has(String(region.id)):
		var at := float(drops[String(region.id)])
		if at > float(st.drop_seen) and hours() - at < 24.0:
			st.drop_seen = at
			stock[&"bottled_water"] = int(stock.get(&"bottled_water", 0)) + 2
			stock[&"canned_food"] = int(stock.get(&"canned_food", 0)) + 2
	trader._save_stock(stock)


func rumour() -> String:
	return RUMOURS[(day() + clerk_id.length()) % RUMOURS.size()]


## The request now ([] if none until tomorrow).
func request() -> Array:
	var st := state()
	if int(st.request) >= REQUESTS.size() or int(st.request_day) >= day():
		return []
	return REQUESTS[int(st.request)]


## Can Zhen meet the request with what he carries?
func can_meet(inv: InventoryPD) -> bool:
	var r := request()
	if r.is_empty() or inv == null:
		return false
	for item in r[0]:
		if Crafting.count(item, [inv]) < int(r[0][item]):
			return false
	return true


## Hands over what the request asks and takes the reward; returns false if it could not.
func meet_request(inv: InventoryPD) -> bool:
	if !can_meet(inv):
		return false
	var r := request()
	for item in r[0]:
		Crafting._take(inv, item, int(r[0][item]))
	for item in r[1]:
		if !inv.pick_up_slot_data(ItemDatabase.make_slot(item, int(r[1][item]))):
			var it := ItemDatabase.get_item(item)
			StoryKit.hint(get_tree(), "No room for the %s: Ah-Bing keeps them for you under the counter." % (it.name if it else String(item)))
	var st := state()
	st.request = int(st.request) + 1
	st.request_day = day()
	return true


#region Talking
func interact(pic) -> void:
	if is_dead or DialogueBox.current(get_tree()) != null:
		return
	_pic = pic
	catch_up()
	dialogue = _build_dialogue()
	DialogueBox.open(dialogue, self, pic)


func _node(id: StringName, text: String, choices: Array, actions: Array = []) -> DialogueNode:
	var n := DialogueNode.new()
	n.id = id
	n.speaker = display_name
	n.text = text
	for c in choices:
		var ch := DialogueChoice.new()
		ch.text = c[0]
		ch.next = c[1]
		n.choices.append(ch)
	for a in actions:
		n.actions.append(a)
	return n


func _call(method: String) -> DialogueAction:
	var a := DialogueAction.new()
	a.kind = DialogueAction.Kind.CALL_SPEAKER
	a.key = method
	a.value = ""
	return a


func _build_dialogue() -> DialogueDefinition:
	var d := DialogueDefinition.new()
	d.id = &"store_clerk"
	d.speaker = display_name
	d.start = &"start"
	var shut := shut_reason()
	if shut != "":
		d.nodes.append(_node(&"start", shut, [["All right.", &""]]))
		return d
	var r := request()
	var choices := [["Let's trade.", &"trade"], ["Any news?", &"news"]]
	if !r.is_empty():
		choices.append(["You need something?", &"favour"])
	choices.append(["See you.", &""])
	d.nodes.append(_node(&"start", "\"Still breathing? Good. Shop's open, more or less.\"", choices))
	d.nodes.append(_node(&"trade", "\"Let's see what you've got.\"", [], [_call("open_trade")]))
	d.nodes.append(_node(&"news", "\"%s\"" % rumour(), [["Anything else?", &"start"], ["See you.", &""]]))
	if !r.is_empty():
		var inv : InventoryPD = CogitoSceneManager._current_player_node.get("inventory_data") if CogitoSceneManager._current_player_node else null
		var fav := [["I'll keep an eye out.", &""]]
		if can_meet(inv):
			fav = [["Here.", &"thanks"], ["Later.", &""]]
		d.nodes.append(_node(&"favour", "\"%s\"" % r[2], fav))
		d.nodes.append(_node(&"thanks", "\"You're a lifesaver. Here, as promised.\"", [], [_call("give_request")]))
	return d


## Dialogue hooks (CALL_SPEAKER).
## The dialogue closes first (it gives the mouse back to the game as it goes), then the trade opens.
func open_trade() -> void:
	if trade_menu == null:
		trade_menu = TraderMenu.new()
		trade_menu.name = "ClerkTradeMenu"
		add_child(trade_menu)
	var box := DialogueBox.current(get_tree())
	if box:
		box.closed.connect(func(): trade_menu.open(trader, _pic), CONNECT_ONE_SHOT)
		box.dialogue.end.call_deferred()
	else:
		trade_menu.open(trader, _pic)


func give_request() -> void:
	var inv : InventoryPD = CogitoSceneManager._current_player_node.get("inventory_data") if CogitoSceneManager._current_player_node else null
	meet_request(inv)


func _update_text() -> void:
	if is_dead:
		interaction_text = ""
	else:
		interaction_text = "Talk to %s" % display_name.split(",")[0]
	object_state_updated.emit(interaction_text)
#endregion
