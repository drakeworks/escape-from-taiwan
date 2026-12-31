class_name SideAgei
extends SideStory
## WP-215: A-gei for One (story pack, side_agei). Mrs. Yeh cooks one bowl and carries it upstairs to a locked door; three knocks come from behind it.
## - She gives Zhen the last a-gei; she has eaten already. Her husband is upstairs; he is not himself; if she is slow, he gets out.
## - Zhen takes the tray up for her, both hands full. A tidy room, an old man in a tie, his hat in his hand. He is quite well. Is the ferry in?
## - He takes Zhen for his son (side_agei_son) or is told the truth (side_agei_truth), and sends half of his bowl down: she gives me hers.
## - Something to cook for three, a table for three, a bell on the shop's door; the door upstairs stands open.
## - Afterwards: a hot a-gei once a day; at dusk the two of them on the ferry's pier, arm in arm; he asks for his son.

const HERS := Vector3(-17.7, 0.05, -13.6)      # by her stove and her table
const HIS := Vector3(-17.4, AgeiHouse.GF + 0.05, -7.05)
const TRAY := Vector3(-16.86, 0.755, -11.82)
const PIER_END := Vector3(39.4, 0.05, 86.5)
const CHAIRS := [Vector3(-16.6, 0.02, -11.05), Vector3(-16.55, 0.02, -12.95), Vector3(-17.55, 0.02, -12.05)]   # Zhen's, Mr. Yeh's, hers
const DUSK := Vector2(17.5, 18.35)
const STOVE_TOP := AgeiHouse.STOVE + Vector3(0, 1.12, 0)

var tray : InHands
var half : InHands
var mrs : Survivor
var mr : Survivor
var hat : Node3D
var _knocked := false
var _was_in := false
var _greeted := false
var _ask_again := 0.0


func _init() -> void:
	id = &"side_agei"


func _ready() -> void:
	super()
	tray = _carried("side_agei_tray", "tray_agei", "Pick up the tray", Vector3(0.42, 0.16, 0.30), Vector3(0, -0.36, -0.52))
	half = _carried("side_agei_half", "agei_half", "Pick up the bowl", Vector3(0.2, 0.12, 0.2), Vector3(0, -0.30, -0.44))


func _carried(key: String, part: String, words: String, box: Vector3, hold: Vector3) -> InHands:
	var h := InHands.new()
	h.name = key
	h.region = region
	h.key = key
	h.part = part
	h.words = words
	h.full = "Both hands are full."
	h.box = box
	h.hold = hold
	h.slow = true
	add_child(h)
	return h


func shop() -> AgeiHouse:
	return region.get("agei") as AgeiHouse if region else null


func can_start() -> bool:
	var p := player()
	return (mm().is_active(&"a3_tamsui") or mm().is_completed(&"a3_tamsui") or flag("a3_tamsui_done")) and p != null and p.global_position.distance_to(AgeiHouse.TABLE) < 19.0


func _dusk() -> bool:
	var h := RadioSchedule.hour(get_tree())
	return flag("side_agei_done") and h >= DUSK.x and h < DUSK.y


#region Who is where
func sync() -> void:
	var s := shop()
	if s == null or _playing or GameMode.is_free_roam():
		return
	mark(&"side_agei_shop", AgeiHouse.TABLE + Vector3(0, 1.0, 0))
	mark(&"side_agei_room", Vector3(-17.1, AgeiHouse.GF + 1.2, -14.3))
	var met := flag("side_agei_met")
	var key := flag("side_agei_key")
	var up := flag("side_agei_up")
	var told := flag("side_agei_told")
	var done := flag("side_agei_done")
	if _dusk():
		mrs = somebody(mrs, "MrsYeh", "Mrs. Yeh", &"mrs_yeh", &"character.mrs_yeh", PIER_END + Vector3(0.44, 0, 0), PIER_END + Vector3(0.44, 0, 30.0))
		mr = somebody(mr, "MrYeh", "Mr. Yeh", &"mr_yeh", &"character.mr_yeh", PIER_END, PIER_END + Vector3(0, 0, 30.0))
	else:
		mrs = somebody(mrs, "MrsYeh", "Mrs. Yeh", &"mrs_yeh", &"character.mrs_yeh", HERS, AgeiHouse.TABLE + Vector3(0.6, 0, 3.0))
		if done:
			mr = somebody(mr, "MrYeh", "Mr. Yeh", &"mr_yeh", &"character.mr_yeh", CHAIRS[1], AgeiHouse.TABLE, &"sit")
		else:
			mr = somebody(mr, "MrYeh", "Mr. Yeh", &"mr_yeh", &"character.mr_yeh", HIS, HIS + Vector3(-0.2, 0, 6.0))
	_hat(!done or _dusk())
	s.door.is_locked = !flag("side_agei_open")
	if done and !s.door.is_open:
		s.door.open_door(mrs)
	show_if(&"bell", done, "bell_shop", Vector3(-15.0, AgeiHouse.GF - 0.70, AgeiHouse.SHOP - 0.21), PI)
	show_if(&"bowl", !told or up and told and !done, "agei_bowl" if !told else "agei_half", AgeiHouse.TABLE + Vector3(0.18, 0.755, 0.24))
	offer(&"tray", met and !key, TRAY + Vector3(0, 0.08, 0), "Carry it up for her", &"side_agei_shop", _take_tray, "tray_agei", Vector3(0.42, 0.16, 0.30), 0.2)
	offer(&"door", key and !flag("side_agei_open"), Vector3(-17.1, AgeiHouse.GF + 1.05, -14.42), "Unlock the door", &"side_agei_room", _unlock, "", Vector3(0.9, 1.0, 0.16))
	offer(&"serve", up and !told, AgeiHouse.TABLE + Vector3(-0.2, 0.86, 0), "Put it in front of her", &"side_agei_shop", _serve, "", Vector3(0.7, 0.3, 0.7))
	offer(&"cook", told and !done, STOVE_TOP, "Give her something to cook for three", &"side_agei_shop", _cook, "", Vector3(1.5, 0.5, 0.7))
	offer(&"fish", told and !done and !flag("side_agei_fish") and _chen() != null, _fish_at(), "Ask Captain Chen for a fish", &"side_agei_fish_here", _fish, "saucer_fish", Vector3(0.5, 0.4, 0.5))
	offer(&"daily", done and hours() - float(mm().get_flag("side_agei_meal_at", -99.0)) >= 24.0, STOVE_TOP + Vector3(0.45, 0.02, 0.1), "A hot a-gei, once a day", &"side_agei_meal", _meal, "agei_bowl", Vector3(0.24, 0.2, 0.24))


func _chen() -> Act3Tamsui:
	var d := get_tree().get_first_node_in_group(&"act3_tamsui") as Act3Tamsui
	return d if d and flag("a3_tamsui_seen") and is_instance_valid(d.chen) and d.chen != null else null


func _fish_at() -> Vector3:
	var d := _chen()
	return set_on(d.chen_spot() + Vector3(-1.15, 0.5, 0.35), 1.0, 2.0) + Vector3(0, 0.02, 0) if d else Vector3.ZERO


## His hat, in his hand.
func _hat(on: bool) -> void:
	if on and (hat == null or !is_instance_valid(hat)) and mr and mr.humanoid and mr.humanoid.visual:
		var hand : Node3D = mr.humanoid.visual.socket(&"hand_l")
		if hand:
			hat = StreetKit.single("hat_felt", Color.WHITE, -0.3)
			hand.add_child(hat)
			hat.position = Vector3(-0.02, 0.12, 0.0)
			hat.rotation = Vector3(PI * 0.5, 0.0, 0.3)
	elif !on and hat and is_instance_valid(hat):
		hat.queue_free()
		hat = null
#endregion


func tick(dt: float) -> void:
	if shop() == null or player() == null or _playing:
		return
	_ask_again -= dt
	var p := player().global_position
	_bell(p)
	if AgeiHouse.TABLE.distance_to(p) < 60.0 or p.distance_to(PIER_END) < 60.0:
		if (mrs != null) and _dusk() != (mrs.global_position.distance_to(PIER_END) < 4.0):
			sync()
	if (open() or can_start()) and !flag("side_agei_met"):
		if AgeiHouse.inside(p) and p.z < AgeiHouse.SHOP - 0.4:
			_one_left()
	elif flag("side_agei_key") and !flag("side_agei_up"):
		if AgeiHouse.upstairs(p):
			if !_knocked and !flag("side_agei_open"):
				_knocked = true
				_knock()
			elif flag("side_agei_open") and shop().up.has(p) and _ask_again <= 0.0 and p.distance_to(HIS) < 6.4:
				_the_ferry()
	elif flag("side_agei_done") and flag("side_agei_son") and !flag("side_agei_sunday") and hours() - float(mm().get_flag("side_agei_at", 0.0)) > 3.0:
		if AgeiHouse.inside(p) and mrs and near(mrs.global_position, 5.0):
			_playing = true
			if await say(["side_agei.19"], {&"mrs_yeh": mrs}):
				put("side_agei_sunday")
			_playing = false


## The bell over the shop's door says that somebody has come in, or gone.
func _bell(p: Vector3) -> void:
	var is_in : bool = AgeiHouse.inside(p) and p.z < AgeiHouse.SHOP
	if is_in != _was_in and flag("side_agei_done") and absf(p.z - AgeiHouse.SHOP) < 3.0:
		SideStory.sound(region, "res://assets/Audio/Story/shop_bell.ogg", Vector3(-15.0, AgeiHouse.GF - 0.85, AgeiHouse.SHOP), 4.0, -4.0)
	_was_in = is_in


func _knock() -> void:
	SideStory.sound(region, "res://assets/Audio/Story/knocks.ogg", Vector3(-17.1, AgeiHouse.GF + 1.2, -14.0), 6.0, 3.0)


#region What happens
func _one_left() -> void:
	_playing = true
	if !mm().is_active(id) and !over():
		(get_parent() as SideStories).start(id)
	StoryKit.turn(mrs, player().global_position)
	var a := await say(["side_agei.01", "side_agei.02", "side_agei.03"], {&"mrs_yeh": mrs})
	if a:
		await StoryKit.wait(get_tree(), 0.6)
		_knock()
		a = await say([1.5, "side_agei.04", "side_agei.05"], {&"mrs_yeh": mrs})
	_playing = false
	if a:
		put("side_agei_met")
	ask_sync()


## She lifts it, and has to put it down again; she does not look at him.
func _take_tray(_pic) -> void:
	if mrs:
		StoryKit.turn(mrs, HERS + Vector3(-3.0, 0, 1.0))
	SideStory.sound(region, "res://assets/Audio/Story/cups_ring.ogg", TRAY, 2.0, -12.0)
	put("side_agei_key")
	tray.take()
	hint("Her key is on the tray, under the napkin. The stair is at the back, on the right.")
	ask_sync()


func _unlock(_pic) -> void:
	if _playing:
		return
	_playing = true
	SideStory.sound(region, "res://assets/Audio/Taiwan/steel_door_lock.ogg", Vector3(-17.0, AgeiHouse.GF + 1.0, -14.4), 3.0, -8.0)
	await StoryKit.wait(get_tree(), 0.9)
	put("side_agei_open")
	var d := shop().door
	d.is_locked = false
	d.open_door(player())
	_playing = false
	ask_sync()


## An old man at the window, in a clean shirt and a tie.
func _the_ferry() -> void:
	_playing = true
	if !_greeted:
		StoryKit.turn(mr, player().global_position)
		if !await say([0.5, "side_agei.06", 1.5, "side_agei.07", "side_agei.08", 1.0, "side_agei.09"], {&"mr_yeh": mr}):
			_playing = false
			_ask_again = 2.0
			return
		_greeted = true
	var said := await choose("Mr. Yeh", "You've got tall. Did you come on the train?", [["son", "\"Yes, Dad. It was full.\""], ["truth", "\"I'm not your son, sir.\""]])
	if said == "":
		_playing = false
		_ask_again = 6.0
		return
	put("side_agei_" + said)
	var bowl := StreetKit.single("agei_half", Color.WHITE, -0.3)
	var hand : Node3D = mr.humanoid.visual.socket(&"hand_r") if mr.humanoid and mr.humanoid.visual else null
	if said == "son":
		await say(["side_agei.10"], {&"mr_yeh": mr})
	else:
		await say(["side_agei.12"], {&"mr_yeh": mr})
	if hand:
		hand.add_child(bowl)
		bowl.position = Vector3(0, -0.09, 0.05)
		StoryKit.pose(mr, &"show")
	await say(["side_agei.11" if said == "son" else "side_agei.13"], {&"mr_yeh": mr})
	StoryKit.pose(mr, &"")
	bowl.queue_free()
	tray.gone()
	half.take()
	_playing = false
	put("side_agei_up")
	StoryKit.turn(mr, HIS + Vector3(-0.2, 0, 6.0))
	ask_sync()


func _serve(_pic) -> void:
	if _playing:
		return
	if !half.carried():
		hint("His half bowl is still where you put it down.")
		return
	_playing = true
	half.gone()
	var bowl := look("agei_half", AgeiHouse.TABLE + Vector3(-0.22, 0.755, 0.05))
	StoryKit.turn(mrs, bowl.global_position)
	var ok := await say([1.0, "side_agei.14", 2.0, "side_agei.15", "side_agei.16"], {&"mrs_yeh": mrs})
	_playing = false
	bowl.queue_free()
	put("side_agei_told")
	if ok:
		hint("Bring something to cook for three: any three things to eat.")
	ask_sync()


## Everything in the bag that can be cooked or warmed, the plainest first: [value, id] each.
func foods() -> Array:
	var out := []
	var p := player()
	var inv = p.get("inventory_data") if p else null
	if inv == null:
		return out
	for s in inv.inventory_slots:
		if s and s.inventory_item is FoodItemPD:
			var e := EFTItemData.of(s.inventory_item)
			if e and e.category == &"food" and e.id != &"spoiled_food":
				for k in s.quantity:
					out.append([e.value, e.id])
	out.sort_custom(func(a, b): return a[0] < b[0])
	return out


func _fish(_pic) -> void:
	put("side_agei_fish")
	hint("He takes one out of the bucket, wraps it in last month's paper, and does not ask whom it is for.")
	ask_sync()


func _cook(_pic) -> void:
	if _playing:
		return
	var all := foods()
	var need := 2 if flag("side_agei_fish") else 3
	if all.size() < need:
		hint("Something for three: you have %d. Any food will do%s." % [all.size() + (3 - need), "" if flag("side_agei_fish") else ", and Captain Chen has fish"])
		return
	_playing = true
	for k in need:
		StoryKit.take(get_tree(), all[k][1], 1)
	var seat : Array[Seated] = []
	await dark(func():
		for k in [&"bowl", &"cook"]:
			if shown.has(k):
				(shown[k] as Node3D).queue_free()
				shown.erase(k)
		offer(&"cook", false, Vector3.ZERO, "", &"", _cook)
		show_if(&"meal", true, "table_three", AgeiHouse.TABLE + Vector3(0, 0.755, 0), 0.2)
		for w : Array in [[mr, 1], [mrs, 2]]:
			var who := w[0] as Survivor
			who.set_physics_process(false)
			who.collision_layer = 0
			who.global_position = CHAIRS[w[1]]
			StoryKit.face(who, AgeiHouse.TABLE)
			StoryKit.pose(who, &"sit")
		_hat(false)
		seat.append(Seated.down(player(), CHAIRS[0] + Vector3(0, 0.98, 0.12), AgeiHouse.TABLE + Vector3(-0.2, 0, -0.4), 0.42))
		SideStory.sound(region, "res://assets/Audio/Story/steps_rest.ogg", AgeiHouse.TABLE, 3.0, -10.0)
		await StoryKit.wait(get_tree(), 1.2), 1.4, 1.8)
	await say(["side_agei.17", 0.8, "side_agei.18", 2.0], {&"mrs_yeh": mrs, &"mr_yeh": mr})
	ate(45.0, 15.0)
	await dark(func():
		for s in seat:
			s.up()
		show_if(&"meal", false, "", Vector3.ZERO)
		put("side_agei_at", hours())
		_playing = false
		put("side_agei_done")
		sync()
		await StoryKit.wait(get_tree(), 0.4), 1.0, 1.4)


func _meal(_pic) -> void:
	if StoryKit.give(get_tree(), &"a_gei", 1):
		put("side_agei_meal_at", hours())
		ask_sync()
#endregion
