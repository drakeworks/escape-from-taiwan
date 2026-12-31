class_name SideFerry
extends SideStory
## WP-215: The Ferry (story pack, side_ferry). Two hundred and twelve names on four sheets beside the terminal's door; every morning a woman in a good winter
## coat leaves an orange under number 188. That is her own name: she sold her place, for three thousand dollars and the coat.
## - In the coat's pocket a key with a wooden tag, 56. In the lane by the night market a stall, its shutter down since that day ([Stall56]): the pan
##   scrubbed, the apron folded, a licence with a photograph. Kuo Hsiu-feng. Fried squid.
## - What would you do? Told (side_ferry_told): she says it to Colonel Ho, who gets up, goes to the wall himself and asks how one writes it. Kept
##   (side_ferry_kept): she will be the two of them, and bring two oranges.
## - Afterwards: line 188 in his handwriting, two oranges, and stall 56 open; or two oranges, and a colonel who wonders why.

const LIST := Vector3(-99.4, 1.62, -119.955)
const HERS := Vector3(-99.0, 0.05, -118.55)
const ORANGE := Vector3(-98.86, 0.022, -119.72)
const LINE := Vector3(0.58, -0.051, 0.0216)
const DESK_RANGE := 7.0

var zhu : Survivor
var _called := 0.0
var _heard := false
var _state := -1
var _fry : AudioStreamPlayer3D


func _init() -> void:
	id = &"side_ferry"


func stall() -> Stall56:
	return region.get("stall") as Stall56 if region else null


func director() -> Act3Keelung:
	return get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung


func _hour() -> float:
	return RadioSchedule.hour(get_tree())


func _day() -> bool:
	return _hour() >= 6.0 and _hour() < 18.5


func ready_() -> bool:
	return mm().is_completed(&"a3_authority") or flag("a3_authority_done")


func can_start() -> bool:
	var p := player()
	return ready_() and _day() and p != null and p.global_position.distance_to(LIST) < 14.0


#region Who is where
func sync() -> void:
	if region == null or _playing or GameMode.is_free_roam() or stall() == null:
		return
	mark(&"side_ferry_wall", LIST + Vector3(0, 0, 0.8))
	mark(&"side_ferry_stall", stall().to_global(Vector3(0, 1.3, 1.2)))
	mark(&"side_ferry_desk", Act3Keelung.DESK + Vector3(0, 1.0, 1.0))
	var met := flag("side_ferry_met")
	var key := flag("side_ferry_key")
	var open_ := flag("side_ferry_open")
	var told := flag("side_ferry_told")
	var kept := flag("side_ferry_kept")
	var done := flag("side_ferry_done")
	show_if(&"list", ready_(), "list_ferry", LIST)
	show_if(&"line", done and told, "list_line", LIST + LINE)
	show_if(&"orange", ready_(), "orange_one", ORANGE)
	show_if(&"orange_2", done, "orange_one", ORANGE + Vector3(0.11, 0, 0.02), 1.7)
	# A-Zhu.
	var at_stall := done and told
	if at_stall:
		if _hour() >= 9.0 and _hour() < 23.0:
			zhu = somebody(zhu, "AZhu", "A-Zhu", &"a_zhu", &"character.a_zhu", stall().to_global(Vector3(-0.15, 0.08, -0.52)), stall().to_global(Vector3(-0.15, 0, 4.0)))
			zhu.set_physics_process(false)
		else:
			_send_home()
	elif ready_() and (_day() or told):
		if !(told and zhu and is_instance_valid(zhu) and zhu.mode == &"Follow"):
			zhu = somebody(zhu, "AZhu", "A-Zhu", &"a_zhu", &"character.a_zhu", HERS, LIST)
		if told and !done and zhu:
			zhu.set_mode(&"Follow")
	else:
		_send_home()
	_frying(at_stall and zhu != null)
	offer(&"pocket", met and !key and zhu != null, HERS + Vector3(0.0, 0.95, 0.12), "Look in the pocket", &"side_ferry_wall", _pocket, "", Vector3(0.7, 0.5, 0.6))
	offer(&"shutter", !open_ and ready_(), stall().to_global(Vector3(0, 1.0, 0.72)), "Open the shutter" if key else "Stall 56: locked", &"side_ferry_stall", _shutter, "", Vector3(1.9, 1.2, 0.16))
	offer(&"squid", at_stall and zhu != null and hours() - float(mm().get_flag("side_ferry_meal_at", -99.0)) >= 24.0, stall().to_global(Vector3(0.62, 1.08, 0.30)), "Fried squid, once a day", &"side_ferry_meal", _squid,
		"squid_tray", Vector3(0.3, 0.2, 0.25))
	if stall().up < 0.5 and open_:
		stall().set_up(1.0)
		stall().lamp.light_energy = 0.9


func _send_home() -> void:
	if zhu and is_instance_valid(zhu) and (player() == null or player().global_position.distance_to(zhu.global_position) > 30.0 or StorySequence.fast):
		zhu.queue_free()
		zhu = null


func _frying(on: bool) -> void:
	if on and (_fry == null or !is_instance_valid(_fry)):
		_fry = AudioStreamPlayer3D.new()
		_fry.stream = load("res://assets/Audio/Taiwan/frying.ogg")
		_fry.bus = &"World"
		_fry.unit_size = 3.5
		_fry.max_distance = 30.0
		region.add_child(_fry)
		_fry.global_position = stall().to_global(Vector3(-0.42, 1.0, 0))
		_fry.finished.connect(_fry.play)
		_fry.play()
		var s := Steam.make(Vector3(0.2, 0.02, 0.15), 12, 0.4)
		_fry.add_child(s)
	elif !on and _fry and is_instance_valid(_fry):
		_fry.queue_free()
		_fry = null
#endregion


func tick(dt: float) -> void:
	if player() == null or stall() == null:
		return
	_called -= dt
	var state := int(_day()) + 2 * int(_hour() >= 9.0 and _hour() < 23.0) + 4 * int(ready_())
	if state != _state and !_playing:
		_state = state
		sync()
	if _playing:
		return
	var done := flag("side_ferry_done")
	if (open() or can_start()) and !flag("side_ferry_met"):
		if zhu and near(zhu.global_position, 5.5):
			_one_eight_eight()
	elif flag("side_ferry_open") and !flag("side_ferry_name"):
		if near(stall().to_global(Vector3(0, 1.0, 1.0)), 2.6):
			_washed_the_pan()
	elif flag("side_ferry_name") and !flag("side_ferry_told") and !flag("side_ferry_kept"):
		if zhu and near(zhu.global_position, 4.5) and _called <= 0.0:
			_her_name()
	elif flag("side_ferry_told") and !done:
		if player().global_position.distance_to(Act3Keelung.DESK) < DESK_RANGE and zhu and zhu.global_position.distance_to(player().global_position) < 14.0:
			_how_do_you_write()
	elif done and flag("side_ferry_told"):
		if zhu and _called <= 0.0 and near(zhu.global_position, 9.0):
			_called = 240.0
			_playing = true
			await say(["side_ferry.14"], {&"a_zhu": zhu})
			_playing = false
	elif done and flag("side_ferry_kept") and !flag("side_ferry_why"):
		var d := director()
		if d and d.ho and is_instance_valid(d.ho) and near(d.ho.global_position, 5.0):
			_playing = true
			if await say(["side_ferry.17"], {&"colonel_ho": d.ho}):
				put("side_ferry_why")
			_playing = false


#region What happens
func _one_eight_eight() -> void:
	_playing = true
	if !mm().is_active(id) and !over():
		(get_parent() as SideStories).start(id)
	StoryKit.turn(zhu, player().global_position)
	var ok := await say(["side_ferry.01", "side_ferry.02", 1.5, "side_ferry.03", "side_ferry.04", "side_ferry.05", "side_ferry.06"], {&"a_zhu": zhu})
	_playing = false
	if ok:
		put("side_ferry_met")
	ask_sync()


func _pocket(_pic) -> void:
	SideStory.sound(region, "res://assets/Audio/Story/notes_count.ogg", HERS + Vector3(0, 1, 0), 1.5, -14.0)
	put("side_ferry_key")
	page("In the coat's pocket", "A small key on a loop of wire, and a wooden tag. On the tag, in red paint: 56.\n\nThe stalls of the night market have numbers.")
	ask_sync()


func _shutter(_pic) -> void:
	if _playing:
		return
	if !flag("side_ferry_key"):
		hint("Stall 56. A padlock the size of a thumb.")
		return
	_playing = true
	offer(&"shutter", false, Vector3.ZERO, "", &"", _shutter)
	SideStory.sound(region, "res://assets/Audio/Taiwan/steel_door_lock.ogg", stall().to_global(Vector3(0, 0.3, 0.7)), 2.0, -12.0)
	await StoryKit.wait(get_tree(), 0.8)
	await stall().roll_up()
	_playing = false
	put("side_ferry_open")
	ask_sync()


func _washed_the_pan() -> void:
	_playing = true
	var ok := await say([1.2, "side_ferry.07"])
	_playing = false
	if ok:
		put("side_ferry_name")
	ask_sync()


func _her_name() -> void:
	_playing = true
	StoryKit.turn(zhu, player().global_position)
	if !_heard:
		if !await say(["side_ferry.08", 1.5, "side_ferry.09", "side_ferry.10"], {&"a_zhu": zhu}):
			_playing = false
			_called = 3.0
			return
		_heard = true
	var said := await choose("A-Zhu", "What would you do?", [["told", "\"Tell him. I'll come with you.\""], ["kept", "\"Keep the name. Look after it.\""]])
	if said == "":
		_playing = false
		_called = 8.0
		return
	put("side_ferry_" + said)
	if said == "kept":
		await say(["side_ferry.15", "side_ferry.16"], {&"a_zhu": zhu})
		_playing = false
		put("side_ferry_done")
	else:
		zhu.set_mode(&"Follow")
		_playing = false
		hint("The Colonel's desk is by the gate. She comes with you.")
	ask_sync()


## He gets up, goes to the wall himself, and takes the cap off his pen.
func _how_do_you_write() -> void:
	_playing = true
	var d := director()
	var ho : Survivor = d.ho if d and d.ho and is_instance_valid(d.ho) else null
	if ho:
		StoryKit.turn(ho, player().global_position)
	zhu.set_mode(&"Wait")
	var ok := await say(["side_ferry.11", "side_ferry.12", 2.5], {&"a_zhu": zhu, &"colonel_ho": ho})
	if !ok:
		_playing = false
		zhu.set_mode(&"Follow")
		return
	var was : Vector3 = ho.global_position if ho else Vector3.ZERO
	await dark(func():
		if ho:
			ho.global_position = LIST + Vector3(0.62, 0.05 - LIST.y, 0.85)
			StoryKit.face(ho, LIST + Vector3(0.62, 0, 0))
			_writes(ho, true)
		zhu.global_position = LIST + Vector3(-0.35, 0.05 - LIST.y, 1.25)
		StoryKit.face(zhu, LIST + Vector3(0.6, 0, 0))
		player().global_position = LIST + Vector3(1.35, 1.0 - LIST.y, 2.15)
		var to := LIST + Vector3(0.4, 0, 0) - player().global_position
		player().global_rotation.y = atan2(-to.x, -to.z)
		await StoryKit.wait(get_tree(), 0.8), 1.2, 1.8)
	SideStory.sound(region, "res://assets/Audio/Story/pen_name.ogg", LIST, 2.0, -2.0)
	await StoryKit.wait(get_tree(), 0.9)
	await say(["side_ferry.13"], {&"colonel_ho": ho})
	await StoryKit.wait(get_tree(), 2.6)
	show_if(&"line", true, "list_line", LIST + LINE)
	await StoryKit.wait(get_tree(), 2.4)
	await dark(func():
		if ho:
			_writes(ho, false)
			ho.global_position = was
			StoryKit.face(ho, was + Vector3(0, 0, 4.0))
		zhu.set_mode(&"Wait")
		_playing = false
		put("side_ferry_done")
		sync()
		await StoryKit.wait(get_tree(), 0.5), 1.0, 1.6)


## His pen at the wall, his other hand flat on the sheet.
func _writes(ho: Survivor, on: bool) -> void:
	if !on:
		BodyPose.let_go(ho.humanoid)
		return
	var p := BodyPose.hold(ho.humanoid)
	if p == null:
		return
	var f := p.forward()
	var r := p.right()
	p.aim("UpperArm.R", "LowerArm.R", f * 0.72 + Vector3.DOWN * 0.34 + r * 0.36)
	p.aim("LowerArm.R", "Wrist.R", f * 0.70 + Vector3.UP * 0.62 - r * 0.30)
	p.aim("Wrist.R", "Middle1.R", f * 0.85 + Vector3.UP * 0.35)
	p.aim("UpperArm.L", "LowerArm.L", f * 0.80 + Vector3.DOWN * 0.10 - r * 0.40)
	p.aim("LowerArm.L", "Wrist.L", f * 0.80 + Vector3.UP * 0.58)
	p.bend("Neck", r, 8.0)


func _squid(_pic) -> void:
	if StoryKit.give(get_tree(), &"fried_squid", 1):
		put("side_ferry_meal_at", hours())
		ask_sync()
#endregion
