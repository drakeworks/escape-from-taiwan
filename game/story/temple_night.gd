class_name TempleNight
extends Node
## Master Wang's son, and the night of the fireworks (WP-212 stage 1, D-281; documentation/design/STORYLINE.md). A child of
## Act3Director, which plays the chapter; this holds the people it is about and the scene in its middle.
## - **A-Ming** ([member ming]) keeps the Watch's gate, cheerful, a blue band on his wrist: Penglai's van came on the fifth
##   day. **Ting** ([member ting]), Zhen's customer from the first night, is here too; she saw his arm, and says at the gate that
##   it is sprained. Zhen may talk to both before dark ([method chats]; flags a3_ming_met, a3_ting_met).
## - The first wave of the raid is beaten back. In the quiet after it A-Ming breaks off in the middle of a sentence and falls,
##   and what gets up is not A-Ming ([method fall]): no fever, no bite, ten days to the day. Flag a3_ming_dead once he lies still.
## - "Who else here has something under his sleeve?" ([method sleeves]) Zhen owns up (a3_bite_told), or he does not and Ting
##   says it for him (a3_bite_outed): then he holds the lane alone, outside the shut gate. Flag a3_sleeve.
## - When the lane is quiet ([method after]): Master Wang gives him the band (a3_blue_band).

const G := YongheTown.G
## A-Ming at the gate, by the hives at dusk, and where he stands in the raid.
const MING_GATE := Vector3(-191.2, G, 50.9)
const MING_WAIT := Vector3(-189.3, G, 47.0)     # while the gate is shut: where he can be seen through its bars
const MING_HIVES := Vector3(-226.6, G, 43.4)
const MING_RAID := Vector3(-192.4, G, 48.6)
const TING_GATE := Vector3(-190.4, G, 48.9)
const TING_HIVES := Vector3(-242.6, G, 44.4)
const TING_RAID := Vector3(-197.4, G, 45.6)
const WANG_RAID := Vector3(-197.0, G, 48.4)
## Where Zhen is put when he is sent out.
const OUTSIDE := Vector3(-180.6, G, 48.0)
const TALK_RANGE := 3.6

var director : Act3Director
var ming : Survivor
var ting : Survivor
var turned : Infected
var shroud : Node3D
var lights : Node3D
var place : Node3D            # what is kept for him by the gate afterwards
var box : DialogueBox
var fell_at := MING_RAID


func setup(d: Act3Director) -> void:
	director = d
	name = "TempleNight"
	d.add_child(self)
	if !director.flag("a3_ming_dead") and !director.flag("a3_night_held"):
		var open := director.flag("a3_gate_open")
		ming = StoryKit.npc(d.landing, "AMing", "A-Ming", &"a_ming", MING_GATE if open else MING_WAIT, &"character.a_ming")
		StoryKit.face(ming, Act3Director.GATE_AREA)
		ting = _place_ting(TING_HIVES if open else TING_GATE)
		StoryKit.face(ting, YongheTown.RACKS[0] if open else Act3Director.GATE_AREA)
	else:
		ting = _place_ting(TING_HIVES if director.flag("a3_night_held") else TING_RAID)
		if director.flag("a3_ming_dead"):
			_remember()


func _place_ting(at: Vector3) -> Survivor:
	return StoryKit.npc(director.landing, "Ting", "Ting", &"customer_ting", at, &"character.ting")


## Who speaks in the chapter besides the director's own: voice -> body.
func speakers() -> Dictionary:
	var out := {}
	if ming and is_instance_valid(ming):
		out[&"a_ming"] = ming
	if ting and is_instance_valid(ting):
		out[&"customer_ting"] = ting
	if director.watch.size() > 1 and is_instance_valid(director.watch[1]):
		out[&"watch_auntie"] = director.watch[1]
	return out


func player() -> Node3D:
	return StoryKit.player(get_tree())


func _near(n: Node3D, r := TALK_RANGE) -> bool:
	var p := player()
	return p != null and n != null and is_instance_valid(n) and p.global_position.distance_to(n.global_position) < r


## The gate has opened: Ting goes back to the aunties and their hives.
func gate_open() -> void:
	if ting and is_instance_valid(ting):
		ting.walk_to(TING_HIVES)
	if ming and is_instance_valid(ming):
		ming.walk_to(MING_GATE)


## Before the hives are lit, A-Ming and Ting talk to Zhen when he comes near, once each.
func chats() -> void:
	while is_inside_tree() and !director.flag("a3_hives_lit"):
		if director.flag("a3_gate_open") and get_tree().get_first_node_in_group(&"story_sequence") == null and player() \
				and director._infected_near(player().global_position) == 0 and director.stage != "hives":
			if !director.flag("a3_ming_met") and _near(ming) and !ming.is_moving:
				director.mm().set_flag("a3_ming_met", true)
				await director._say(["a3_ming.01", "a3_ming.zhen_1", "a3_ming.02", "a3_ming.zhen_2", "a3_ming.03"])
			elif !director.flag("a3_ting_met") and _near(ting) and !ting.is_moving:
				director.mm().set_flag("a3_ting_met", true)
				await director._say(["a3_ting.01", "a3_ting.zhen_1", "a3_ting.02", "a3_ting.zhen_2", "a3_ting.03", 0.8, "a3_ting.04"])
				if is_inside_tree() and ting and is_instance_valid(ting):
					StoryKit.turn(ting, YongheTown.RACKS[0])
		await get_tree().create_timer(0.4).timeout


## Dusk: he would not miss it.
func to_hives() -> void:
	if ming and is_instance_valid(ming):
		ming.walk_to(MING_HIVES)


## Two work lights inside the gate, for the night: who fights there, and who falls, is seen.
func light_up() -> void:
	if lights:
		return
	lights = Node3D.new()
	lights.name = "GateLights"
	director.landing.add_child(lights)
	for w in [[Vector3(-190.4, G, 45.2), 0.9], [Vector3(-201.4, G, 50.6), -2.2]]:
		var lamp := StreetKit.single("lamp_flood", Color.WHITE, 0.3)
		lights.add_child(lamp)
		lamp.position = w[0]
		lamp.rotation.y = w[1]
		var o := OmniLight3D.new()
		o.light_color = Color(1.0, 0.86, 0.66)
		o.light_energy = 2.6
		o.omni_range = 11.0
		o.omni_attenuation = 1.1
		o.position = Vector3(0, 2.3, 0)
		lamp.add_child(o)


## The raid: everybody to the gate.
func to_gate() -> void:
	light_up()
	for w in [[ming, MING_RAID], [ting, TING_RAID], [director.wang, WANG_RAID]]:
		var n := w[0] as Survivor
		if n and is_instance_valid(n) and n.global_position.distance_to(w[1]) > 1.5:
			n.walk_to(w[1], true)


#region The fall
## The first wave is down. False if the region was left meanwhile.
func fall() -> bool:
	director.stage = "fall"
	add_to_group(&"story_sequence")   # nobody jokes from here on
	if ming and is_instance_valid(ming):
		if ming.global_position.distance_to(MING_RAID) > 6.0:   # he never came through (a load, a blocked way)
			ming.global_position = MING_RAID
		ming.stop()
		StoryKit.turn(ming, player().global_position)
		await director._say(["a3_ming.05"])
		if !is_inside_tree():
			return false
		await StoryKit.wait(get_tree(), 0.7 * _pace())
		var lies := await Turning.fall(ming, _pace())
		if lies.is_empty() or !is_inside_tree():
			return false
		fell_at = lies[0]
		StoryKit.turn(director.wang, fell_at)
		await StoryKit.wait(get_tree(), 1.6 * _pace())
		await director._say(["a3_fall.wang_1"])
		await StoryKit.wait(get_tree(), 1.2 * _pace())
		if !is_inside_tree():
			return false
		ming.queue_free()
		ming = null
		turned = Turning.rise(director.landing, "AMingTurned", &"character.infected_ming", fell_at, lies[1], 1.5, _pace())
	while is_inside_tree() and turned and is_instance_valid(turned) and !turned.is_dead:
		await get_tree().create_timer(0.25).timeout
	if !is_inside_tree():
		return false
	if turned and is_instance_valid(turned):
		fell_at = turned.global_position
	director.mm().set_flag("a3_ming_dead", true)
	return true
#endregion


#region Sleeves
## A father beside his son, and then the question. False if the region was left meanwhile.
func sleeves() -> bool:
	director.stage = "sleeves"
	light_up()
	add_to_group(&"story_sequence")
	var wang := director.wang
	var beside := fell_at + Vector3(-0.95, 0, -0.35)
	wang.walk_to(beside)
	await _arrive(wang, beside, 5.0)
	if !is_inside_tree():
		return false
	StoryKit.turn(wang, fell_at)
	StoryKit.pose(wang, &"kneel")
	await StoryKit.wait(get_tree(), 1.4 * _pace())
	await director._say(["a3_fall.wang_2", 0.6, "a3_fall.ting_1", 0.6, "a3_fall.zhen_1", 0.8, "a3_fall.auntie_1", "a3_fall.auntie_2"], true, false)
	if !is_inside_tree():
		return false
	for n in director.watch.slice(0, 2) + [ting]:
		StoryKit.turn(n, player().global_position)
	var pick := ""
	while is_inside_tree() and pick == "":
		pick = await _ask()
		if pick == "" and is_inside_tree():
			await get_tree().create_timer(0.8).timeout
	if !is_inside_tree():
		return false
	StoryKit.pose(wang, &"")
	if pick == "true":
		await director._say(["a3_fall.zhen_true", 1.0, "a3_fall.wang_true"])
		if !is_inside_tree():
			return false
		director.mm().set_flag("a3_bite_told", true)
	else:
		await director._say(["a3_fall.zhen_lie", 0.8, "a3_fall.ting_2", 1.0, "a3_fall.wang_lie"])
		if !is_inside_tree():
			return false
		director.mm().set_flag("a3_bite_outed", true)
		await send_out()
	remove_from_group(&"story_sequence")
	if !is_inside_tree():
		return false
	director.mm().set_flag("a3_sleeve", true)
	return true


func _ask() -> String:
	var def := DialogueDefinition.new()
	def.id = &"a3_sleeves"
	def.speaker = "Auntie Chin"
	var start := DialogueNode.new()
	start.id = &"start"
	start.text = "You. Show us your arms. Both of them, this time."
	for w in [["true", "Roll up your sleeve: \"The first night. A doctor gave me something that holds it.\""], ["lie", "Keep it down: \"It's sprained. I told you.\""]]:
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


## Out: the gate shut, Zhen on the wrong side of it.
func send_out() -> void:
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "GateOverlay")
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 0.8 * _pace())
	director.gate.global_position = Act3Director.GATE_SHUT
	var p := player()
	if p:
		p.global_position = OUTSIDE + Vector3(0, 0.2, 0)
		p.rotation.y = -PI * 0.5   # looking down the lane, away from the gate
	await StoryKit.wait(get_tree(), 0.5 * _pace())
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 0.8 * _pace())
	cover.queue_free()
	StoryKit.hint(get_tree(), "The gate is shut behind you. The lane is yours to hold.")
#endregion


#region Afterwards
## The lane is quiet. Whoever stood outside is let in; Master Wang has a question. False if the region was left meanwhile.
func after() -> bool:
	director.stage = "after"
	light_up()
	_cover_him()
	var wang := director.wang
	var out := director.flag("a3_bite_outed") and !director.flag("a3_gate_back")
	var by_gate := Vector3(-188.0, G, 48.4)
	wang.walk_to(by_gate if out else WANG_RAID)
	StoryKit.hint(get_tree(), "The lane is quiet. Master Wang is standing behind the bars." if out else "The lane is quiet. Master Wang is standing where his son fell.")
	while is_inside_tree():
		if player() and player().global_position.distance_to(wang.global_position) < (6.5 if out else 4.5) and director._infected_near(player().global_position) == 0:
			break
		await get_tree().create_timer(0.4).timeout
	if !is_inside_tree():
		return false
	add_to_group(&"story_sequence")
	if out:
		await director._say(["a3_fall.wang_out"])
		if !is_inside_tree():
			return false
		await director._open_gate()
		director.mm().set_flag("a3_gate_back", true)
	else:
		await director._say(["a3_fall.wang_in"])
	await director._say([1.4, "a3_fall.wang_3", 0.8, "a3_fall.zhen_2", 1.0, "a3_fall.wang_4"])
	remove_from_group(&"story_sequence")
	if !is_inside_tree():
		return false
	director.mm().set_flag("a3_blue_band", true)
	StoryKit.hint(get_tree(), "A-Ming's blue band. It is very light.")
	_remember()
	if ting and is_instance_valid(ting):
		ting.walk_to(TING_HIVES)
	return true


## Somebody has laid a cloth over him.
func _cover_him() -> void:
	if shroud == null:
		shroud = StreetKit.single("shroud", Color.WHITE, 0.2)
		director.landing.add_child(shroud)
		shroud.global_position = Vector3(fell_at.x, G + 0.01, fell_at.z)
		shroud.rotation.y = 0.35
	if turned and is_instance_valid(turned):
		turned.queue_free()
	turned = null


## Incense by the gate, where he used to stand.
func _remember() -> void:
	if place:
		return
	place = Node3D.new()
	place.name = "ForAMing"
	director.landing.add_child(place)
	for w in [["incense_pot", Vector3(0, 0, 0)], ["bowls_four", Vector3(0.0, 0, 0.55)]]:
		var n := StreetKit.single(w[0], Color.WHITE, 0.3)
		place.add_child(n)
		n.position = w[1]
	place.global_position = MING_GATE + Vector3(0, 0.02, 0)
#endregion


func _arrive(n: Survivor, at: Vector3, limit: float) -> void:
	var since := Time.get_ticks_msec()
	while is_inside_tree() and n.global_position.distance_to(at) > 1.0 and Time.get_ticks_msec() - since < int(limit * 1000.0):
		await get_tree().create_timer(0.15).timeout
	if is_inside_tree() and n.global_position.distance_to(at) > 3.0:
		n.stop()
		n.global_position = at


func _pace() -> float:
	return 0.04 if StorySequence.fast else 1.0
