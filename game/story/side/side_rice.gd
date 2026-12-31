class_name SideRice
extends SideStory
## WP-215: There's Rice (story pack, side_rice). Lulu has read it out every night: Hao, come home, the door's unlocked, and there's rice. Hao went home. So
## did eleven others.
## - Thirteen pairs of shoes in the hall. A round table, eleven round it, shoulder to shoulder; Grandma Lin has a bowl in Zhen's hands before he can explain.
## - In the kitchen the real one, and the rice bin: one cup left. Forty chicken with rice, and nine vegetarian: a trolley ([Pushed]), three cases from the
##   catering truck, home through the gap in the fence; the wheels squeak.
## - A place for Hao, on a rice bin. What do we tell Lulu? The truth (side_rice_open), or that Hao's home (side_rice_closed); then the radio says so.
## - In the stand by the door, among nine others, an umbrella with SU on it (side_umbrella).

const AT_TABLE := 11
const SEAT_R := 1.15
const CASES := 3
const FACES : Array[StringName] = [&"character.neighbour", &"character.survivor_a", &"character.neighbour_woman", &"character.survivor_b", &"character.clerk", &"character.survivor_c", &"character.watch_man", &"character.watch_woman",
	&"character.neighbour", &"character.porter"]
const TINTS := [Color(1, 1, 1), Color(0.92, 0.94, 1.0), Color(1.0, 0.95, 0.90), Color(0.90, 0.96, 0.90), Color(0.96, 0.92, 0.98), Color(1, 1, 1), Color(1.0, 0.94, 0.86), Color(0.90, 0.92, 0.98), Color(0.98, 0.98, 0.90), Color(0.94, 0.90, 0.88)]
const TROLLEY := Vector3(147.6, 0.02, 30.2)
const LANE_TABLE := Vector3(168.6, 0.02, 31.4)       # the second one, once the radio has said that the door is unlocked
const CAME := [1, 3, 6, 9, 11]                       # who has come to it: their places
const KITCHEN_V := 5.26                # the stove's (LinHouse.KITCHEN)

var grandma : Survivor
var guest : Survivor
var hao : Survivor
var others : Array[Survivor] = []
var came : Array[Survivor] = []
var trolley : Pushed
var case_ : InHands
var _state := -1
var _near := false


func _init() -> void:
	id = &"side_rice"


func _ready() -> void:
	super()
	trolley = Pushed.new()
	trolley.name = "TrolleyPushed"
	trolley.region = region
	trolley.key = "side_rice_trolley"
	trolley.stands_first = TROLLEY
	trolley.yaw_first = 0.4
	trolley.allowed = false
	add_child(trolley)
	trolley.let_go.connect(ask_sync)
	case_ = InHands.new()
	case_.name = "Case"
	case_.region = region
	case_.key = "side_rice_case"
	case_.part = "box_meals"
	case_.words = "Pick up the case"
	case_.full = "A case of seven dinners, and very cold."
	case_.box = Vector3(0.52, 0.24, 0.36)
	case_.hold = Vector3(0, -0.52, -0.66)
	case_.slow = true
	add_child(case_)


func house() -> LinHouse:
	return region.get("lin") as LinHouse if region else null


func can_start() -> bool:
	var p := player()
	return flag("a4_hao_found") and p != null and house() != null and LinHouse.LANE.grow(3.0).has_point(Vector2(p.global_position.x, p.global_position.z))


func _truck() -> Node3D:
	var d := get_tree().get_first_node_in_group(&"act4_songshan")
	var w = d.get("wrecks") if d else null
	return w[3] if w is Array and w.size() > 3 and is_instance_valid(w[3]) else null


func cases() -> int:
	return int(mm().get_flag("side_rice_cases", 0))


func seat(k: int, n := AT_TABLE) -> Vector3:
	var t := TAU * k / float(n) + 0.14
	return LinHouse.TABLE + Vector3(cos(t), 0, sin(t)) * SEAT_R


#region Who is where
func sync() -> void:
	if region == null or _playing or house() == null or GameMode.is_free_roam():
		return
	var h := house()
	mark(&"side_rice_door", Vector3((LinHouse.DOOR.x + LinHouse.DOOR.y) * 0.5, 1.4, LinHouse.HOUSE.position.y - 0.6))
	mark(&"side_rice_kitchen", h.kitchen.at(2.4, 2.6, 1.2))
	mark(&"side_rice_truck", _truck().global_position if _truck() else Vector3(170.0, 1.0, -134.0))
	var found := flag("a4_hao_found")
	var home := flag("side_rice_home")
	var empty := flag("side_rice_empty")
	var meals := flag("side_rice_meals")
	var done := flag("side_rice_done")
	h.steam.emitting = found
	show_if(&"shoes", found, "shoes_rows", h.hall.at(2.9, 2.35, 0.012), PI)
	show_if(&"stand", found, "umbrella_stand", LinHouse.STAND)
	show_if(&"table", found, "table_lin", LinHouse.TABLE)
	show_if(&"bin", found, "rice_bin" if meals or done else "rice_bin_open", h.kitchen.at(0.75, 4.3, 0.014) if !(meals or done) else seat(11, 12) + Vector3(0.0, 0, 0.0))
	show_if(&"wok", found, "wok_rice", h.kitchen.at(3.55, KITCHEN_V, 0.905))
	show_if(&"table_2", done and flag("side_rice_open"), "table_lin", LANE_TABLE)
	show_if(&"lamp_2", done and flag("side_rice_open"), "lamp_table", LANE_TABLE + Vector3(0, 2.62, 0.1))
	if shown.has(&"lamp_2") and shown[&"lamp_2"].get_child_count() == 0:   # on its flex out of the window, over the lane
		var warm := OmniLight3D.new()
		warm.light_color = Color(1.0, 0.78, 0.50)
		warm.light_energy = 2.0
		warm.omni_range = 7.0
		warm.position.y = -0.95
		shown[&"lamp_2"].add_child(warm)
	_people(found and _near)
	# Outside.
	trolley.allowed = empty and !meals
	trolley.show_handle()
	var by_truck : bool = _truck() != null and trolley.at().distance_to(_truck().global_position) < 9.5 and !trolley.pushing
	for k in CASES:
		var there := k < cases() and !done and !meals
		_on_the_trolley(k, there)
	offer(&"case", empty and !meals and by_truck and cases() < CASES and !case_.carried(), _truck().global_position + Vector3(0, 0.4, 3.6) if _truck() else Vector3.ZERO, "Take a case of meals (%d of 3)" % cases(), &"side_rice_truck", _take_case, "",
		Vector3(2.0, 1.4, 0.8))
	offer(&"load", empty and !meals and case_.carried() and !trolley.pushing, trolley.at() + Vector3(0, 0.55, 0), "Put it on the trolley", &"side_rice_load", _load_it, "", Vector3(1.3, 0.8, 1.3))
	offer(&"umbrella", home and !flag("side_umbrella_back"), LinHouse.STAND + Vector3(0, 0.75, 0), "That's mine", &"side_umbrella", _thats_mine, "", Vector3(0.45, 0.6, 0.45))


func _on_the_trolley(k: int, there: bool) -> void:
	var key := StringName("load_%d" % k)
	var n : Node3D = shown.get(key)
	if there and (n == null or !is_instance_valid(n)) and trolley.node:
		n = StreetKit.single("box_meals_veg" if k == 2 else "box_meals", Color.WHITE, -0.2)
		trolley.node.add_child(n)
		n.position = [Vector3(0, 0.245, -0.32), Vector3(0, 0.245, 0.14), Vector3(0.02, 0.488, -0.12)][k]
		n.rotation.y = [0.05, -0.04, 0.10][k]
		shown[key] = n
	elif !there and n:
		if is_instance_valid(n):
			n.queue_free()
		shown.erase(key)


## Whoever eats there. They are only there when somebody could see them.
func _people(on: bool) -> void:
	if !on:
		for v : Survivor in others + came + [grandma, guest]:
			if v and is_instance_valid(v):
				v.queue_free()
		others.clear()
		came.clear()
		grandma = null
		guest = null
		if hao and is_instance_valid(hao) and hao.mode != &"Follow":
			hao.queue_free()
			hao = null
		return
	var h := house()
	var done := flag("side_rice_done")
	var places := AT_TABLE + int(done or flag("side_rice_meals"))   # they move up for Hao
	if others.is_empty():
		for k in AT_TABLE - 1:
			others.append(StoryKit.npc(region, "AtTheTable%d" % k, "A guest", &"", seat(k + 1, places), FACES[k], TINTS[k]))
	elif others[0].global_position.distance_to(seat(1, places)) < 0.02:
		places = 0   # as they sit
	for k in others.size() if places else 0:
		others[k].global_position = seat(k + 1, places)
		_sit_down(others[k], LinHouse.TABLE)
	if done and flag("side_rice_open") and came.is_empty():
		for k in CAME.size():
			var t : float = TAU * CAME[k] / 12.0 + 0.3
			var v := StoryKit.npc(region, "InTheLane%d" % k, "A guest", &"", LANE_TABLE + Vector3(cos(t), 0.0, sin(t)) * SEAT_R, FACES[(k * 3 + 1) % FACES.size()], TINTS[(k * 3 + 2) % TINTS.size()])
			_sit_down(v, LANE_TABLE)
			came.append(v)
	guest = somebody(guest, "OneOfTheHaos", "A guest", &"rice_guest", &"character.guest", seat(0), LinHouse.TABLE, &"sit", true)
	grandma = somebody(grandma, "GrandmaLin", "Grandma Lin", &"grandma_lin", &"character.grandma_lin", h.room.at(7.4, 5.6, 0.05) if !done else h.room.at(7.6, 3.2, 0.05), LinHouse.TABLE)
	if flag("side_rice_empty") and !flag("side_rice_meals"):
		if hao == null or !is_instance_valid(hao):
			hao = StoryKit.npc(region, "HaoAtHome", "Hao", &"hao", h.room.at(1.1, 2.0, 0.05), &"character.hao")
		hao.set_mode(&"Follow")
	elif done or flag("side_rice_meals"):
		hao = somebody(hao, "HaoAtHome", "Hao", &"hao", &"character.hao", seat(11, 12) + Vector3(0, 0.0, 0), LinHouse.TABLE, &"sit", true)
	else:
		hao = somebody(hao, "HaoAtHome", "Hao", &"hao", &"character.hao", h.kitchen.at(3.35, 4.25, 0.05), h.kitchen.at(3.5, 6.0))


func _sit_down(v: Survivor, looking_at: Vector3) -> void:
	v.set_physics_process(false)
	v.collision_layer = 0
	StoryKit.face.call_deferred(v, looking_at)
	StoryKit.pose.call_deferred(v, &"sit")
#endregion


func tick(_dt: float) -> void:
	if player() == null or house() == null or _playing:
		return
	var p := player().global_position
	var close := p.distance_to(LinHouse.TABLE) < (60.0 if _near else 46.0)
	if close != _near:
		_near = close
		sync()
	if !(open() or can_start()):
		return
	var h := house()
	if !flag("side_rice_shoes"):
		if h.in_hall(p):
			_shoes_off()
	elif !flag("side_rice_home"):
		if h.in_room(p) and p.x > LinHouse.ROOM.position.x + 0.7:
			_another_hao()
	elif !flag("side_rice_empty"):
		if hao and near(hao.global_position, 3.4) and h.in_kitchen(p):
			_one_cup()
	elif !flag("side_rice_meals"):
		if cases() >= CASES and trolley.at().distance_to(Vector3(LinHouse.DOOR.x, 0, LinHouse.HOUSE.position.y - 1.0)) < 5.5 and p.distance_to(trolley.at()) < 8.0:
			trolley.leave()
			_nine_vegetarian()


#region What happens
func _shoes_off() -> void:
	_playing = true
	if !mm().is_active(id) and !over():
		(get_parent() as SideStories).start(id)
	var ok := await say([0.6, "side_rice.01", 0.4, "side_rice.02"], {&"grandma_lin": grandma})
	_playing = false
	if ok:
		put("side_rice_shoes")


func _another_hao() -> void:
	_playing = true
	StoryKit.turn(grandma, player().global_position)
	grandma.walk_to(player().global_position + (grandma.global_position - player().global_position).normalized() * 1.25)
	var bowl := StreetKit.single("bowl_rice", Color.WHITE, -0.3)
	region.add_child(bowl)
	bowl.visible = false
	var who := {&"grandma_lin": grandma, &"hao": hao, &"rice_guest": guest}
	await StoryKit.wait(get_tree(), 0.8)
	_offers(bowl)
	await say(["side_rice.03"], who)
	bowl.queue_free()
	if grandma and is_instance_valid(grandma):
		BodyPose.let_go(grandma.humanoid)
	ate(16.0, 0.0)
	var ok := await say(["side_rice.04", 0.5, "side_rice.05", "side_rice.06"], who)
	_playing = false
	if ok:
		put("side_rice_home")
	ask_sync()


## The bowl in both her hands, held out to him.
func _offers(bowl: Node3D) -> void:
	var p := BodyPose.hold(grandma.humanoid) if grandma and is_instance_valid(grandma) else null
	if p == null:
		return
	var f := p.forward()
	var r := p.right()
	for s : Array in [[".R", 1.0], [".L", -1.0]]:
		p.aim("UpperArm" + s[0], "LowerArm" + s[0], f * 0.50 + Vector3.DOWN * 0.84 + r * 0.10 * s[1])
		p.aim("LowerArm" + s[0], "Wrist" + s[0], f * 0.92 + Vector3.UP * 0.16 - r * 0.34 * s[1])
	bowl.global_position = grandma.global_position + f * 0.42 + Vector3(0, 1.10 * grandma.humanoid.visual.global_basis.get_scale().y, 0)
	bowl.visible = true


func _one_cup() -> void:
	_playing = true
	StoryKit.turn(hao, player().global_position)
	var ok := await say(["side_rice.07", 0.8, "side_rice.08", "side_rice.09", "side_rice.10", 1.5, "side_rice.11"], {&"hao": hao})
	_playing = false
	if ok:
		put("side_rice_empty")
		hint("There is a trolley in the lane, by the gap in the fence. The catering truck stands out on the field.")
	ask_sync()


func _take_case(_pic) -> void:
	case_.part = "box_meals_veg" if cases() == 2 else "box_meals"
	SideStory.sound(region, "res://assets/Audio/Story/truck_door.ogg", player().global_position, 3.0, -14.0)
	case_.take()
	if cases() == 0:
		hint("Hao looks at the card on it, and puts his hands in his pockets.")
	ask_sync()


func _load_it(_pic) -> void:
	case_.gone()
	put("side_rice_cases", cases() + 1)
	SideStory.sound(region, "res://assets/Audio/Story/tape_turn.ogg", trolley.at(), 2.0, -6.0)
	hint("Two more." if cases() == 1 else "One more: the vegetarian ones." if cases() == 2 else "That is all of them. Home, through the gap in the fence.")
	ask_sync()


func _nine_vegetarian() -> void:
	_playing = true
	var h := house()
	await dark(func():
		_playing = false
		put("side_rice_meals")
		sync()
		_playing = true
		grandma.global_position = LinHouse.TABLE + Vector3(-0.2, 0.05, -2.0)
		StoryKit.face(grandma, LinHouse.TABLE + Vector3(-1.4, 0, -2.6))
		player().global_position = h.room.at(1.5, 2.4, 1.0)
		var to := LinHouse.TABLE - player().global_position
		player().global_rotation.y = atan2(-to.x, -to.z)
		await StoryKit.wait(get_tree(), 1.2), 1.4, 1.8)
	var who := {&"grandma_lin": grandma, &"hao": hao, &"rice_guest": guest}
	await say([0.8, "side_rice.12", 1.0, "side_rice.13"], who)
	var said := ""
	while said == "" and is_inside_tree():
		said = await choose("Hao", "What do we tell her?", [["open", "\"The truth. The door's unlocked, and there's chicken.\""], ["closed", "\"Tell her Hao's home. Let your grandma sleep.\""]])
	put("side_rice_" + said)
	await say(["side_rice.14"] if said == "open" else ["side_rice.15", "side_rice.16"], who)
	ate(45.0, 20.0)
	_playing = false
	put("side_rice_done")
	ask_sync()


## Nine umbrellas, and one with a strip of white tape on its handle.
func _thats_mine(_pic) -> void:
	if _playing:
		return
	_playing = true
	var ok := await say(["side_umbrella.02", "side_umbrella.03", 1.0, "side_umbrella.04"], {&"rice_guest": guest})
	_playing = false
	if ok:
		put("side_umbrella_back")
		hint("Zhen has his umbrella back.")
	ask_sync()
#endregion
