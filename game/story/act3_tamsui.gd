class_name Act3Tamsui
extends Node
## Captain Chen and the Golden Harvest, in Tamsui (TamsuiRegion adds this in story mode). WP-079 stage 3 (D-137), written
## anew in WP-210 (D-281, documentation/design/STORYLINE.md): the mission a3_tamsui, "The Golden Harvest".
## He hammers on his boat all day so that nobody hears what is in the hold: his crew, and his son A-Hai, who knocks.
## 1. **The errands.** Chen by the bow ([member chen]), hammering ([method _work]; at night he sings instead). Zhen close to
##    him, no infected near: the meeting (flag a3_chen_met). He wants diesel (a jerry can, at his toolbox: a3_chen_diesel),
##    then a rope (the chandler's, on the wharf: a3_chen_rope_taken, a3_chen_rope), then a radio (the tackle shop next door:
##    a3_chen_radio_taken, a3_chen_radio). When he takes the rope the hammer is quiet, and something knocks, three times.
## 2. **The hold.** Zhen goes up to the hatch, with the radio or without it: Chen tells him (a3_chen_told). Zhen may show
##    him his own bite (a3_chen_knows).
## 3. **The choice.** Open it with him (a3_chen_hold_open), or let him keep them (a3_chen_hold_shut): a3_chen_decided.
##    - Open: the crew come up one by one ([constant CREW]) and Zhen fights them (a3_chen_crew_out); A-Hai is his
##      father's, and Zhen is asked to look at the sea. Then dusk at the river mouth, four lanterns on the water, and the
##      last line of the song (a3_chen_buried). A-Hai's spear gun is Zhen's.
##    - Shut: he goes back to his hammer.
##    Either way a3_chen_hold_done, and the mission's rewards: a3_tamsui_done, a3_chen_joined, a3_route_boat.
## What it changes later: the fuel pump (Act 3's end and Act 4's, below), what he says when he gives up his place
## (FinalChoice), what he remarks on (Remarks), and how the boat's way out ends (Ending).
## A save from before WP-210 with the mission done keeps it done; the hatch can still be listened at.
## [member auto_run] false (tests) waits for evaluate().

static var auto_run := true

const MISSION := &"a3_tamsui"
const INFECTED_CLEAR := 10.0
const MEET_RANGE := 5.0
const WHO := &"captain_chen"
## The crew, in the order they come up: their names, and the line with which he names them.
const CREW := [["Ah-Fu", "a3_hold.fu"], ["Rico", "a3_hold.rico"], ["Budi", "a3_hold.budi"]]
## The chandler's rope and the tackle shop's radio, in the wharf hall.
const ROPE_AT := Vector3(-171.4, 0.17, 19.0)
const RADIO_AT := Vector3(-172.0, 1.22, 25.7)
## The burial: where the sand meets the water, south of the boat.
const SHORE := Vector2(-284.6, 5.0)
const DUSK := 17.6
## He hammers between these hours, and sings outside them.
const WORK_HOURS := Vector2(5.0, 19.5)

var region : TamsuiRegion
var hold : HarvestHold
var chen : Survivor
var toolbox : StaticBody3D
var hatch : StaticBody3D
var rope : StaticBody3D
var radio : StaticBody3D
var errand : ObjectiveTarget       # where the mission's marker for the radio, or the hatch, points
var sequence : StorySequence
var box : DialogueBox
var spoken : Array[String] = []
var crew : Array[Infected] = []
var shore : Node3D                 # what stands at the river mouth afterwards
var lanterns : Array[Node3D] = []
var _busy := false
## Where the story is (tests): "" (Act 2 not over), "waiting", "met", "rope", "radio", "told", "opening", "son", "burial", "done".
var stage := ""


func _ready() -> void:
	add_to_group(&"act3_tamsui")
	if auto_run:
		evaluate.call_deferred()


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	return bool(mm().get_flag(f, false)) if mm() else false


## Where Chen stands: on the sand by the bow's south side, facing the hull.
func chen_spot() -> Vector3:
	var at := region.boat.to_global(Vector3(4.2, 0.0, TamsuiRegion.BOAT_BEAM * 0.5)) + Vector3(0, 0, 1.1)
	return Vector3(at.x, TamsuiRegion.sand_y(at.x) + 0.05, at.z)


## A place on the deck, in the boat's coordinates.
func deck(x: float, z: float) -> Vector3:
	return region.boat.to_global(Vector3(x, HarvestHold.DECK + 0.04, z))


func evaluate() -> void:
	if _busy or mm() == null:
		return
	_busy = true
	region = get_parent() as TamsuiRegion
	while is_inside_tree() and !flag("a2_done"):
		await get_tree().create_timer(1.0).timeout
	if !is_inside_tree() or region == null:
		return
	while is_inside_tree() and (region.boat == null or region.hold == null):   # a slow machine: the beach is not built yet
		await get_tree().create_timer(0.2).timeout
	if !is_inside_tree():
		return
	hold = region.hold
	mm().set_flag("a3_tamsui_seen", true)   # mission a3_roads (Act3Director)
	_place()
	var m := mm()
	if !flag("a3_tamsui_done"):
		if !m.is_active(MISSION) and !m.is_completed(MISSION):
			m.start(MISSION)
		await _mission()
		if !is_inside_tree():
			return
	stage = "done"
	_busy = false
	_afterwards()


func _mission() -> void:
	stage = "waiting"
	if !flag("a3_chen_met"):
		StoryKit.hint(get_tree(), "Down on the beach past Fisherman's Wharf, someone is hammering on a beached fishing boat." if _works_now() else
			"Down on the beach past Fisherman's Wharf, someone is singing beside a beached fishing boat.")
		if !await _until(func(): return _near(chen.global_position, MEET_RANGE) and _infected_near(StoryKit.player(get_tree()).global_position) == 0):
			return   # the region was left (or another loaded) while waiting
		await _say(["a3_tamsui.01", "a3_tamsui.zhen_1", "a3_tamsui.06", "a3_tamsui.02", "a3_tamsui.zhen_2", "a3_tamsui.03", 1.2, "a3_tamsui.04"])
		_flag("a3_chen_met")
		StoryKit.hint(get_tree(), "Captain Chen wants diesel. The Zhonghe depot's pump fills a jerry can.")
	stage = "met"
	_prompts()
	if !await _until(func(): return flag("a3_chen_diesel")):
		return
	if !flag("a3_chen_rope"):
		stage = "rope"
		_prompts()
		if !await _until(func(): return flag("a3_chen_rope")):
			return
	if !flag("a3_chen_told"):
		stage = "radio"
		_prompts()
		if !await _until(func(): return flag("a3_chen_told")):
			return
	stage = "told"
	_prompts()
	if !await _see_it_through():
		return
	if !await _until(func(): return mm().is_completed(MISSION)):
		return
	StoryKit.hint(get_tree(), "The Golden Harvest is a way off the island. She still needs a fuel pump, and a high tide to float her.")


## The choice, and what it takes. False if the region was left meanwhile.
func _see_it_through() -> bool:
	if !await _until(func(): return flag("a3_chen_decided")):
		return false
	if flag("a3_chen_hold_open") and !flag("a3_chen_buried"):
		if !await _open_hold():
			return false
	_flag("a3_chen_hold_done")
	return true


## After the mission: Act 3's last line from him, the fuel pump, and for saves from before WP-210 the hatch.
func _afterwards() -> void:
	_prompts()
	if !flag("a3_chen_hold_done"):
		_late()
	_last_part()
	pump_wait()   # WP-082 stage 3


func _late() -> void:
	if await _see_it_through():
		stage = "done"


## WP-082: Act 3's end. "One more part": how he says it depends on the hold.
func _last_part() -> void:
	Act3LastShip.wait_and_say(self, chen, "a3_lastship.chen_open" if flag("a3_chen_hold_open") else "a3_lastship.03", "a3_chen_pump")


## WP-082 stage 3: while "The Fuel Pump" runs, Zhen near Chen with the pump: Chen looks it over.
func pump_wait() -> void:
	while is_inside_tree() and !flag("a4_pump_shown"):
		var m := mm()
		var p := StoryKit.player(get_tree())
		if m.is_active(&"a4_pump") and is_instance_valid(chen) and p and p.global_position.distance_to(chen.global_position) < MEET_RANGE \
				and StoryKit.count(get_tree(), &"fuel_pump") > 0:
			m.set_flag("a4_pump_shown", true)
			if flag("a3_chen_hold_open"):
				_say(["a4_pump.01", "a4_pump.chen_open"], false)
			elif flag("a3_chen_hold_shut"):
				_say(["a4_pump.01", _knock, 0.8, "a4_pump.chen_shut"], false)
			else:
				_say(["a4_pump.01"], false)
			return
		await get_tree().create_timer(0.4).timeout


#region The things there
## Chen, his toolbox, the errands' things and the hatch, where the flags leave them.
func _place() -> void:
	if chen == null or !is_instance_valid(chen):
		var at := chen_spot()
		chen = StoryKit.npc(region, "CaptainChen", "Captain Chen", WHO, at, &"character.captain_chen")
		StoryKit.face(chen, at + Vector3(0, 0, -2.0))
		_target(chen, &"a3_chen")
		if flag("a3_chen_told") and !flag("a3_chen_decided"):   # he is still up there, waiting for an answer
			_stand(deck(1.75, 0.2), hold.to_global(HarvestHold.HATCH))
		elif !flag("a3_chen_hold_open"):
			_give_hammer()
	if toolbox == null:
		toolbox = StoryKit.prop(region, "ChenToolbox", chen_spot() + Vector3(1.3, 0.2, 0.3), "Captain Chen's toolbox", &"a3_chen_toolbox", use_toolbox, "toolbox_red", Vector3(0.6, 0.4, 0.35), PI)
	if rope == null and !flag("a3_chen_rope_taken"):
		rope = StoryKit.prop(region, "ChandlerRope", ROPE_AT, "A coil of new rope", &"a3_chen_rope", take_rope, "rope_coil", Vector3(0.66, 0.30, 0.66), 0.5)
	if radio == null and !flag("a3_chen_radio_taken"):
		radio = StoryKit.prop(region, "TackleRadio", RADIO_AT, "A marine radio", &"a3_chen_radio", take_radio, "radio_field", Vector3(0.44, 0.36, 0.34), -PI * 0.5)
	if hatch == null and hold != null:
		hatch = StoryKit.prop(hold, "HoldHatch", hold.to_global(HarvestHold.HATCH - Vector3(0, 0.12, 0)), "The hold is lashed shut", &"a3_chen_hatch", use_hatch, "", Vector3(1.94, 0.52, 1.84))
		hatch.rotation = Vector3.ZERO
	if errand == null:
		var n := Node3D.new()
		n.name = "Errand"
		region.add_child(n)
		errand = _target(n, &"a3_chen_errand")
	if flag("a3_chen_hold_open"):
		if flag("a3_chen_buried"):
			hold.close_up()
			_remember()
			_send_lanterns(true)


func _target(on: Node, id: StringName) -> ObjectiveTarget:
	var ot := ObjectiveTarget.new()
	ot.target_id = id
	on.add_child(ot)
	return ot


func _give_hammer() -> void:
	var h := chen.get("humanoid") as HumanoidCharacter
	var hand := h.visual.socket(&"hand_r") if h and h.visual else null
	if hand and hand.get_node_or_null(^"Hammer") == null:
		var n := StreetKit.single("hammer_claw", Color.WHITE, 0.3)
		n.name = "Hammer"
		n.position = Vector3(-0.01, 0.10, 0.02)
		n.rotation_degrees = Vector3(90, 0, 0)
		hand.add_child(n)


func _drop_hammer() -> void:
	var h := chen.get("humanoid") as HumanoidCharacter
	var hand := h.visual.socket(&"hand_r") if h and h.visual else null
	var n := hand.get_node_or_null(^"Hammer") if hand else null
	if n:
		n.queue_free()


## What each thing offers now.
func _prompts() -> void:
	_offer(toolbox, "Give Captain Chen the diesel" if flag("a3_chen_met") and !flag("a3_chen_diesel") else
		"Give Captain Chen the rope" if flag("a3_chen_rope_taken") and !flag("a3_chen_rope") else
		"Give Captain Chen the radio" if flag("a3_chen_radio_taken") and !flag("a3_chen_radio") and !flag("a3_chen_told") else "Captain Chen's toolbox")
	_offer(rope, "Take the coil of rope" if flag("a3_chen_diesel") else "A coil of new rope")
	_offer(radio, "Take the marine radio" if flag("a3_chen_rope") and !flag("a3_chen_told") else "A marine radio")
	_offer(hatch, "The hold" if flag("a3_chen_hold_done") else "Open the hold" if flag("a3_chen_hold_open") else
		"Talk to Captain Chen about the hold" if flag("a3_chen_told") else "Listen at the hold" if _hatch_calls() else "The hold is lashed shut")
	if errand:
		var n := errand.get_parent() as Node3D
		n.global_position = hold.to_global(HarvestHold.HATCH) if flag("a3_chen_radio") or flag("a3_chen_told") else \
			toolbox.global_position if flag("a3_chen_radio_taken") else RADIO_AT


func _offer(prop, text: String) -> void:
	if prop and is_instance_valid(prop) and prop.interaction_text != text:
		prop.text = text
		prop.interaction_text = text
		prop.object_state_updated.emit(text)


## Whether there is something to be heard at the hatch: once he has the rope, or in a save from before WP-210.
func _hatch_calls() -> bool:
	return !flag("a3_chen_decided") and (flag("a3_chen_rope") or flag("a3_tamsui_done"))
#endregion


#region The errands
func use_toolbox(_pic = null) -> void:
	if _talking():
		return
	if !flag("a3_chen_met"):
		StoryKit.hint(get_tree(), "A battered red toolbox. Its owner is somewhere close.")
	elif !flag("a3_chen_diesel"):
		give_diesel()
	elif flag("a3_chen_rope_taken") and !flag("a3_chen_rope"):
		give_rope()
	elif flag("a3_chen_radio_taken") and !flag("a3_chen_radio") and !flag("a3_chen_told"):
		give_radio()
	elif flag("a3_tamsui_done") and !flag("a4_pump_shown"):
		_say(["a4_pump.02"], false)
	else:
		StoryKit.hint(get_tree(), "Spanners, a tin of grease, and every nail straightened to be used again.")


func give_diesel(_pic = null) -> void:
	if flag("a3_chen_diesel") or !flag("a3_chen_met"):
		return
	if StoryKit.count(get_tree(), &"diesel_can") <= 0:
		_say(["a4_pump.03"], false)
		return
	StoryKit.take(get_tree(), &"diesel_can", 1)
	_flag("a3_chen_diesel")
	_say(["a3_tamsui.07", "a3_tamsui.zhen_3", "a3_tamsui.08", 1.5, "chen_song.1", "chen_song.2"], false)   # he stops before the last line


func take_rope(_pic = null) -> void:
	if !flag("a3_chen_diesel"):
		StoryKit.hint(get_tree(), "Mooring rope, forty metres to the coil. Nobody is left to sell it.")
		return
	_flag("a3_chen_rope_taken")
	rope.queue_free()
	rope = null
	StoryKit.hint(get_tree(), "You shoulder the coil. It is heavier than it looks.")


## He takes it with both hands, so for once the hammer is quiet.
func give_rope(_pic = null) -> void:
	if flag("a3_chen_rope") or !flag("a3_chen_rope_taken"):
		return
	await _say(["a3_tamsui.09", 1.6, _knock, 0.5, "a3_tamsui.zhen_4", "a3_tamsui.10", "a3_tamsui.zhen_5", "a3_tamsui.11"])
	if is_inside_tree():
		_flag("a3_chen_rope")


func take_radio(_pic = null) -> void:
	if !flag("a3_chen_rope") or flag("a3_chen_told"):
		StoryKit.hint(get_tree(), "A marine radio, still in its tray. The battery light comes on.")
		return
	_flag("a3_chen_radio_taken")
	radio.queue_free()
	radio = null


## The third errand, and he has run out of things to need.
func give_radio(_pic = null) -> void:
	if flag("a3_chen_radio") or !flag("a3_chen_radio_taken") or flag("a3_chen_told"):
		return
	await _say(["a3_tamsui.12", 1.8, _knock, 0.6, "a3_tamsui.zhen_6", 1.0, "a3_tamsui.13", 0.8, _knock, 0.8, "a3_tamsui.14", 1.4])
	if is_inside_tree():
		_flag("a3_chen_radio")
		StoryKit.hint(get_tree(), "Captain Chen has put the hammer down.")
#endregion


#region The hold
func use_hatch(_pic = null) -> void:
	if _talking() or stage in ["opening", "son", "burial"]:
		return
	if !flag("a3_chen_told"):
		if _hatch_calls():
			_tell()
		else:
			StoryKit.hint(get_tree(), "Two beams, lashed down, and a net weight on top. Somebody means it to stay shut." if !flag("a3_chen_hold_done") else "The hold. It is quiet.")
	elif !flag("a3_chen_decided"):
		_ask()
	elif flag("a3_chen_hold_open") and !flag("a3_chen_buried"):
		_wanted_open = true
	elif flag("a3_chen_hold_shut"):
		_knock()
	else:
		StoryKit.hint(get_tree(), "The hold. It is quiet.")


## Zhen bends down to listen, and there is a hand on his shoulder.
func _tell() -> void:
	_scene_on = true
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "HoldOverlay")
	_knock()
	await StoryKit.wait(get_tree(), 1.1)
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 0.35)
	_drop_hammer()
	_stand(deck(1.75, 0.2) if !_near(deck(1.75, 0.2), 1.4) else deck(3.3, 1.75), hold.to_global(HarvestHold.HATCH))
	if !_works_now() or _hour() > 17.0:
		hold.set_lamp(true)
	_look_at(chen.global_position)
	var steps := []
	if !flag("a3_chen_radio"):
		steps.append("a3_hold.01")
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 0.5)
	cover.queue_free()
	steps.append_array(["a3_hold.02", "a3_hold.zhen_1", "a3_hold.03", 0.6, _knock, 0.4, "a3_hold.04", 1.0, "a3_hold.05", "a3_hold.06", 0.8, "a3_hold.07", 0.8, "a3_hold.08", 1.2])
	await _say(steps)
	if !is_inside_tree():
		return
	_flag("a3_chen_told")
	_scene_on = false
	_ask()


## "You're somebody's son. You tell me." Closed without an answer: he waits by the hatch.
func _ask() -> void:
	if box or flag("a3_chen_decided"):
		return
	_scene_on = true
	await _say(["a3_hold.09"])
	var pick := await _choose()
	if !is_inside_tree():
		return
	if pick == "arm":
		_flag("a3_chen_knows")
		await _say(["a3_hold.zhen_arm", 1.6, "a3_hold.10", "a3_hold.zhen_2", "a3_hold.11", "a3_hold.zhen_3", "a3_hold.12", 1.0])
		pick = await _choose() if is_inside_tree() else ""
	match pick:
		"open":
			await _say(["a3_hold.open", 0.8, "a3_hold.open_reply"])
			if is_inside_tree():
				_flag("a3_chen_hold_open")
				_flag("a3_chen_decided")
		"shut":
			await _say(["a3_hold.shut", 0.5, "a3_hold.shut_reply", "a3_hold.16", 0.6, "a3_hold.zhen_4"])
			if is_inside_tree():
				_flag("a3_chen_hold_shut")
				_flag("a3_chen_decided")
				_back_to_work()
		_:
			StoryKit.hint(get_tree(), "Captain Chen is waiting by the hold.")
	_scene_on = false
	_prompts()


func _choose() -> String:
	var def := DialogueDefinition.new()
	def.id = &"a3_hold_choice"
	def.speaker = "Captain Chen"
	var start := DialogueNode.new()
	start.id = &"start"
	start.text = "You're somebody's son. You tell me."
	var ways := [["open", "Open it with him: \"We open it. Together. And then we do it properly.\""], ["shut", "Let him keep them: \"Leave it shut. He's your son. She's your boat.\""]]
	if !flag("a3_chen_knows"):
		ways.append(["arm", "Roll up your sleeve and show him the bite."])
	for w in ways:
		var ch := DialogueChoice.new()
		ch.text = w[1]
		ch.next = StringName(w[0])
		start.choices.append(ch)
		var n := DialogueNode.new()
		n.id = StringName(w[0])
		def.nodes.append(n)
	def.nodes.append(start)
	box = DialogueBox.open(def, self, null)
	var picked := [""]
	box.dialogue.node_entered.connect(func(n: DialogueNode):
		if n.id != &"start":
			picked[0] = String(n.id)
			box.dialogue.end.call_deferred())
	await box.closed
	box = null
	return picked[0]


## Let them be: he goes back down to his hammer.
func _back_to_work() -> void:
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "HoldOverlay")
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 0.7)
	hold.set_lamp(false)
	_stand(chen_spot(), chen_spot() + Vector3(0, 0, -2.0))
	_give_hammer()
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 0.9)
	cover.queue_free()
#endregion


#region Opening it
var _wanted_open := false


## Together. True once they are buried; false if the region was left meanwhile (it begins again at the hatch).
func _open_hold() -> bool:
	_wanted_open = false
	_drop_hammer()
	if chen.global_position.y < deck(-2.35, 0.9).y - 0.6:   # (a load: he is not up there yet)
		_stand(deck(-2.35, 0.9), hold.to_global(HarvestHold.HATCH))
	else:
		chen.walk_to(deck(-2.35, 0.9))
	hold.set_lamp(true)
	_prompts()
	if !flag("a3_chen_crew_out"):
		stage = "told"
		StoryKit.hint(get_tree(), "Open the hold when you are ready. Three of them will come up.")
		if !await _until(func(): return _wanted_open):
			return false
		stage = "opening"
		add_to_group(&"story_sequence")   # nobody jokes over these: the remarks keep quiet
		_offer(hatch, "The hold is open")
		if chen.global_position.distance_to(deck(-2.35, 0.9)) > 1.2:
			_stand(deck(-2.35, 0.9), hold.to_global(HarvestHold.HATCH))
		else:
			StoryKit.turn(chen, hold.to_global(HarvestHold.HATCH))
		hold.open_up()
		await StoryKit.wait(get_tree(), 1.9)
		for i in CREW.size():
			if !is_inside_tree():
				return false
			crew.append(hold.climb(i, region))
			_say([0.5, CREW[i][1]], false)
			var since := Time.get_ticks_msec()
			if !await _until(func(): return !is_instance_valid(crew[i]) or crew[i].is_dead or Time.get_ticks_msec() - since > 9000):   # the next one does not wait for ever
				return false
		if !await _until(func(): return crew.all(func(c): return !is_instance_valid(c) or c.is_dead)):
			return false
		_flag("a3_chen_crew_out")
	else:
		add_to_group(&"story_sequence")
		hold.open_up(true)
	return await _son()


## The fourth one knocks. He is his father's.
func _son() -> bool:
	stage = "son"
	add_to_group(MissionTracker.QUIET)
	hold.show_son()
	await StoryKit.wait(get_tree(), 2.2)
	if !is_inside_tree():
		return false
	await _say([_knock, 0.4, "a3_hold.13"])
	if !is_inside_tree():
		return false
	hold.set_lamp(true, Vector3(2.30, 1.80, 0.62))
	chen.walk_to(deck(1.95, 0.1))
	var since := Time.get_ticks_msec()
	await _until(func(): return chen.global_position.distance_to(deck(1.95, 0.1)) < 0.9 or Time.get_ticks_msec() - since > 4500)
	if !is_inside_tree():
		return false
	if chen.global_position.distance_to(deck(1.95, 0.1)) < 0.95:
		chen.stop()
		StoryKit.turn(chen, hold.to_global(HarvestHold.HATCH))
	else:
		_stand(deck(1.95, 0.1), hold.to_global(HarvestHold.HATCH))
	await _say([0.8, "chen_song.2", 1.2, "a3_hold.14"])
	if !is_inside_tree():
		return false
	StoryKit.hint(get_tree(), "Leave him alone with his son. Turn away from the hold.")
	since = Time.get_ticks_msec()
	if !await _until(func(): return _looks_away() or Time.get_ticks_msec() - since > (400 if StorySequence.fast else 25000)):
		return false
	# Nothing of it is seen: weight on the ladder, a word, and then only the sea.
	chen.hide()
	await StoryKit.wait(get_tree(), hold.sound("ladder", 0.0) * _pace())
	await _say(["a3_hold.15"], true, {WHO: hold})
	if !is_inside_tree():
		return false
	await StoryKit.wait(get_tree(), 1.8 * _pace())
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "HoldOverlay")
	hold.sound("hold_end", -4.0)
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 3.0 * _pace())
	return await _burial(cover)


## Dusk at the river mouth. They go out with the tide, and he sings the line he never sings.
func _burial(cover: CanvasLayer) -> bool:
	stage = "burial"
	var card := StoryKit.card(get_tree(), "The river mouth", "There is sailcloth in the locker, and needles. It takes what is left of the day.")
	var lighting := get_tree().get_first_node_in_group(&"environment_controller")
	if lighting:   # an evening, or the night it already is
		var wait := TimeSkip.hours_until(float(lighting.get("time_of_day")), DUSK)
		if wait < 13.0:
			TimeSkip.skip(get_tree(), wait)
	for c in crew:
		if is_instance_valid(c):
			c.queue_free()
	crew.clear()
	hold.close_up()
	hold.set_lamp(false)
	_drop_hammer()
	_remember()
	var dead := Node3D.new()
	dead.name = "Shrouds"
	region.add_child(dead)
	for i in 4:
		var s := StreetKit.single("shroud", Color.WHITE, 0.3)
		dead.add_child(s)
		s.global_position = _sand(SHORE.x - 0.6, SHORE.y - 2.4 + i * 1.6) + Vector3(0, 0.0, 0)
		s.rotation = Vector3(0, PI + [0.05, -0.04, 0.02, -0.03][i], 0.023)   # their heads to the sea
		if i == 3:
			s.scale = Vector3(0.95, 0.94, 0.92)
	_send_lanterns(false)
	var p := StoryKit.player(get_tree())
	if p:
		p.global_position = _sand(SHORE.x + 5.6, SHORE.y + 1.1) + Vector3(0, 0.15, 0)
		if "velocity" in p:
			p.velocity = Vector3.ZERO
	chen.show()
	_stand(_sand(SHORE.x + 2.6, SHORE.y - 1.5), _sand(SHORE.x - 6.0, SHORE.y))
	_look_at(_sand(SHORE.x - 3.0, SHORE.y))
	await StoryKit.wait(get_tree(), 4.5 * _pace())
	if !is_inside_tree():
		return false
	card.queue_free()
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 2.2 * _pace())
	await _say([1.0, "a3_burial.01", 1.2, "a3_burial.02", 0.8, "a3_burial.04", 1.0], true, {}, false)
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 1.6 * _pace())
	if !is_inside_tree():
		return false
	dead.queue_free()
	_send_lanterns(true)
	await StoryKit.wait(get_tree(), 1.6 * _pace())
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 2.0 * _pace())
	cover.queue_free()
	await _say([2.5, "a3_burial.zhen_1", 0.8, "a3_burial.03", 1.0])
	if !is_inside_tree():
		return false
	StoryKit.turn(chen, _sand(SHORE.x - 6.0, SHORE.y), 1.2)   # he sings it to them
	await _say([1.4, "chen_song.3", 2.0], true, {}, false)
	await _say(["a3_burial.05"])
	if !is_inside_tree():
		return false
	StoryKit.give(get_tree(), &"speargun", 1)
	StoryKit.give(get_tree(), &"speargun_spear", 4)
	await _say([0.5, "a3_burial.06"])
	if !is_inside_tree():
		return false
	remove_from_group(&"story_sequence")
	remove_from_group(MissionTracker.QUIET)
	_flag("a3_chen_buried")
	return true


## What stays at the river mouth: four pairs of boots, the bowls, incense.
func _remember() -> void:
	hold.boots.hide()
	hold.bowls.hide()
	if shore:
		return
	shore = Node3D.new()
	shore.name = "FourOfThem"
	region.add_child(shore)
	for part in [["boots_four", Vector2(1.5, 0.0), PI * -0.5], ["bowls_four", Vector2(2.1, 0.05), PI * -0.5], ["incense_pot", Vector2(2.1, 0.95), 0.0]]:
		var n := StreetKit.single(part[0], Color.WHITE, 0.3)
		shore.add_child(n)
		n.global_position = _sand(SHORE.x + part[1].x, SHORE.y + part[1].y)
		n.rotation.y = part[2]


## 水燈: four lanterns on the water, one for each. [param out]: already on their way.
func _send_lanterns(out: bool) -> void:
	if lanterns.is_empty():
		if out and _hour() > 7.0 and _hour() < 16.5:
			return   # by day there are none
		for i in 4:
			var l := StreetKit.single("water_lantern", Color.WHITE, 0.2)
			region.add_child(l)
			var paper := MeshInstance3D.new()
			var b := BoxMesh.new()
			b.size = Vector3(0.235, 0.17, 0.155)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.95, 0.72, 0.42)
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.62, 0.26)
			mat.emission_energy_multiplier = 2.4
			b.material = mat
			paper.mesh = b
			paper.position.y = 0.15
			l.add_child(paper)
			if i % 2 == 0:
				var o := OmniLight3D.new()
				o.light_color = Color(1.0, 0.66, 0.34)
				o.light_energy = 1.1
				o.omni_range = 4.5
				o.position.y = 0.5
				l.add_child(o)
			lanterns.append(l)
	for i in 4:
		var near := Vector3(SHORE.x - 4.6 - 0.5 * (i % 2), TamsuiRegion.SEA_Y + 0.02, SHORE.y - 2.4 + i * 1.6)
		var l := lanterns[i]
		l.global_position = near + (Vector3(-3.0 - 1.1 * i, 0, 0.5 * sin(i * 2.0)) if out else Vector3.ZERO)
		l.rotation.y = PI * 0.5 + 0.3 * sin(i * 1.7)
		if out:
			var t := l.create_tween()
			t.tween_property(l, ^"global_position", near + Vector3(-34.0 - 6.0 * i, 0, 6.0 + 4.0 * sin(i * 2.3)), 240.0)
			t.parallel().tween_property(l, ^"rotation:y", l.rotation.y + 1.2, 240.0)


func _sand(x: float, z: float) -> Vector3:
	return Vector3(x, TamsuiRegion.sand_y(x), z)
#endregion


#region His day: the hammer, the knocking, the song
var _scene_on := false        # a scene between the lines (a fade, a question)
var _beat := 2.0              # until the next blow, knock or verse
var _blows := 0
var _since_blow := -1.0
var _voice : AudioStreamPlayer3D


func _process(delta: float) -> void:
	if region == null or chen == null or !is_instance_valid(chen) or hold == null:
		return
	if _since_blow >= 0.0:   # the sound comes when the hammer lands
		_since_blow += delta
		if _since_blow > 0.34:
			_since_blow = -1.0
			hold.sound("hammer_%d" % (1 + randi() % 4), 1.0 if stage != "done" else -3.0, Vector3(4.2, 0.9, TamsuiRegion.BOAT_BEAM * 0.5))
	if _talking() or stage == "" or !_near(chen.global_position, 70.0):
		if _voice:
			_voice.queue_free()
			_voice = null
		_beat = maxf(_beat, 1.4)
		return
	_beat -= delta
	if _beat <= 0.0:
		_work()


## What he does when nobody talks to him. While the hold is shut: some blows and a rest, and in the rest, once the rope is
## his, the knocking; at night the song, up to its last line, and then nothing knocks. Once it is empty: no hammer, no
## knocking, and at night the whole song.
func _work() -> void:
	var open := flag("a3_chen_hold_open")
	if open and !flag("a3_chen_buried"):
		_beat = 2.0
		return
	if !_works_now():
		_sing("chen_song.all" if open else ["chen_song.1", "chen_song.2"][_blows % 2])
		_blows += 1
		return
	if open or flag("a3_chen_told") and !flag("a3_chen_decided") or flag("a3_chen_radio") and !flag("a3_chen_decided"):
		StoryKit.pose(chen, &"fold" if open else &"")
		_beat = 3.0
		return
	if _blows < 7:
		if _blows == 0:
			StoryKit.turn(chen, chen.global_position + Vector3(0, 0, -2.0))
		_blows += 1
		var h := chen.get("humanoid") as HumanoidCharacter
		if h:
			h.play_action(&"melee_1h")
		_since_blow = 0.0
		_beat = randf_range(0.95, 1.2)
		return
	_blows = 0
	_beat = randf_range(3.4, 5.0)
	if flag("a3_chen_rope") or flag("a3_tamsui_done"):
		var t := get_tree().create_timer(1.3)
		t.timeout.connect(func():
			if is_inside_tree() and !_talking() and !flag("a3_chen_hold_open") and _near(chen.global_position, 30.0):
				hold.knock(hold.knocks < 3))


func _sing(line: String) -> void:
	var s := VoiceLibrary.stream(line)
	if s == null:
		_beat = 10.0
		return
	if _voice:
		_voice.queue_free()
	_voice = AudioStreamPlayer3D.new()
	_voice.bus = VoiceLibrary.bus()
	_voice.unit_size = 5.0
	_voice.max_distance = 60.0
	_voice.volume_db = -5.0
	_voice.position = Vector3(0, 1.6, 0)
	_voice.stream = s
	chen.add_child(_voice)
	_voice.play()
	LipSync.speak(chen, line, _voice)
	_beat = s.get_length() + (1.0 if line == "chen_song.1" else 9.0)


func _knock() -> void:
	await StoryKit.wait(get_tree(), hold.knock(true) * _pace())


func _hour() -> float:
	return RadioSchedule.hour(get_tree())


func _works_now() -> bool:
	return _hour() >= WORK_HOURS.x and _hour() < WORK_HOURS.y


func _talking() -> bool:
	return _scene_on or (sequence != null and is_instance_valid(sequence) and sequence.running) or box != null
#endregion


#region Helpers
func _flag(f: String) -> void:
	mm().set_flag(f, true)
	_prompts()


## Waits for [param what]; false if the director left the tree meanwhile.
func _until(what: Callable) -> bool:
	while is_inside_tree():
		if StoryKit.player(get_tree()) and what.call():
			return true
		await get_tree().create_timer(0.05 if StorySequence.fast else 0.3).timeout
	return false


## Tests: pauses that are not lines are short too.
func _pace() -> float:
	return 0.04 if StorySequence.fast else 1.0


func _near(at: Vector3, r: float) -> bool:
	var p := StoryKit.player(get_tree())
	return p != null and p.global_position.distance_to(at) < r


## Chen at [param at], looking at [param to].
func _stand(at: Vector3, to: Vector3) -> void:
	chen.stop()
	chen.global_position = at
	chen.velocity = Vector3.ZERO
	StoryKit.face(chen, to)


## Turns the player's eyes to [param at] (under a black screen).
func _look_at(at: Vector3) -> void:
	var p := StoryKit.player(get_tree())
	if p:
		var d := at - p.global_position
		p.rotation.y = atan2(-d.x, -d.z)
		var head := p.get_node_or_null(^"Neck/Head") as Node3D
		if head:
			head.rotation.x = -0.06


## Whether Zhen has turned his back on the hatch, a step or two away from it.
func _looks_away() -> bool:
	var p := StoryKit.player(get_tree())
	var cam := p.get_node_or_null(^"Neck/Head/Eyes/Camera") as Node3D
	var d := hold.to_global(HarvestHold.HATCH) - p.global_position
	d.y = 0.0
	if cam == null:
		return true
	var f := -cam.global_basis.z
	f.y = 0.0
	return f.normalized().dot(d.normalized()) < -0.1


## Says [param steps]; [param from]: who speaks from somewhere else than where they stand. [param facing]: the speakers
## turn to each other.
func _say(steps: Array, wait := true, from := {}, facing := true) -> void:
	var sp := {&"zhen": StoryKit.player(get_tree())}
	if chen and is_instance_valid(chen):
		sp[WHO] = chen
	sp.merge(from, true)
	sequence = StorySequence.play(self, steps, sp)
	sequence.turning = facing
	sequence.line_started.connect(func(id: String): spoken.append(id))
	if wait:
		await sequence.finished


func _infected_near(at: Vector3) -> int:
	var n := 0
	for inf in EntityRegistry.get_entities(&"infected"):
		if inf is Node3D and is_instance_valid(inf) and !bool(inf.get("is_dead")) and (inf as Node3D).global_position.distance_to(at) < INFECTED_CLEAR:
			n += 1
	return n
#endregion
