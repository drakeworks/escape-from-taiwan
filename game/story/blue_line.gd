class_name BlueLine
extends Node
## Penglai's patients in Keelung (WP-212 stage 2, D-281; documentation/design/STORYLINE.md). A child of Act3Keelung, which plays
## the chapter; this holds the people in the terminal's two lines, Mr. Wu, Boss Fei's brother, and what Zhen does with what he
## knows: a blue band hides the fever and the bite, and after ten days its wearer turns.
## - **Mr. Wu** ([member wu]), the regular from the first night, in the short line in the terminal's hall. Zhen may tell him
##   and give him a dose (a3_wu_dose), tell him (a3_wu_told), or say that he looks well (a3_wu_nothing); all: a3_wu_met.
## - **Ah-Kuan** ([member kuan]) by the Crew's stores: a3_kuan_told or a3_kuan_untold ([method kuan_talk]). It is Boss Fei's price
##   in act 4.
## - **The Blue Line** (the mission a3_lastship, which ends act 3): the speakers call the blue bands to the front. Zhen tells the
##   whole island over the terminal's radio (a3_line_island: they leave the line, and some of them turn there and then, in the
##   hall: [method fight]), or Colonel Ho alone (a3_line_ho: he shuts them in, and asks what one does with them), or nobody
##   (a3_line_nobody: they go aboard). a3_line_decided, then a3_line_done.

const G := KeelungRegion.G
const PATIENTS := 340
## The hall: the long line along the queue's posts, the short one at desk one, by the door to the berth.
const LONG := [[Vector3(-88.0, G, -150.0), &"character.neighbour_woman"], [Vector3(-88.3, G, -152.1), &"character.clerk"], [Vector3(-87.8, G, -154.0), &"character.neighbour"],
	[Vector3(-88.2, G, -156.2), &"character.survivor_b"], [Vector3(-87.9, G, -158.1), &"character.survivor_c"]]
const SHORT := [[Vector3(-81.2, G, -148.0), &"character.survivor_a"], [Vector3(-82.6, G, -147.4), &"character.neighbour_woman"], [Vector3(-84.0, G, -146.8), &"character.porter"],
	[Vector3(-85.3, G, -146.0), &"character.survivor_c"]]
const WU := Vector3(-87.0, G, -144.6)
const WU_ASIDE := Vector3(-93.0, G, -140.6)
const WU_RANGE := 6.0
const KUAN := Vector3(120.6, G, -54.9)
const KUAN_ASIDE := Vector3(117.4, G, -58.4)
const RADIO := Vector3(-116.2, 1.30, -196.62)     # on the ticket counter
const BOLLARD := Vector3(-73.6, G + 0.28, -234.0)
const BERTH := Vector3(-77.0, G, -236.0)
## Those who turn in the hall, in two waves.
const WAVES := [[Vector3(-81.6, G, -149.0), Vector3(-83.8, G, -147.6), Vector3(-86.0, G, -146.4), Vector3(-90.5, G, -156.0)],
	[Vector3(-141.0, G, -127.0), Vector3(-136.0, G, -128.0), Vector3(-130.0, G, -127.0), Vector3(-126.0, G, -190.0), Vector3(-104.0, G, -190.0), Vector3(-96.0, G, -186.0)]]
const WALKER := preload("res://game/characters/infected/walker.tres")
const LEAVE_RANGE := 110.0

var k : Act3Keelung
var wu : Survivor
var kuan : Survivor
var long_line : Array[Survivor] = []
var short_line : Array[Survivor] = []
var radio : StaticBody3D
var bollard : StaticBody3D
var turned : Array[Infected] = []
var box : DialogueBox
var wave := -1
var _busy := false


func setup(d: Act3Keelung) -> void:
	k = d
	name = "BlueLine"
	d.add_child(self)
	var gone := k.flag("a3_line_nobody") or k.flag("a3_line_island")
	if !k.flag("a3_line_island"):
		for i in LONG.size():
			long_line.append(_waiting("Waiting_%d" % i, LONG[i][0], LONG[i][1], KeelungRegion.TERMINAL_DOORS[0]))
	if !gone:
		for i in SHORT.size():
			var n := _waiting("BlueBand_%d" % i, SHORT[i][0], SHORT[i][1], KeelungRegion.TERMINAL_DOORS[1])
			wear(n)
			short_line.append(n)
	if !k.flag("a3_line_nobody") or k.flag("a3_wu_told") or k.flag("a3_wu_dose"):
		wu = StoryKit.npc(k.region, "MrWu", "Mr. Wu", &"customer_wu", WU_ASIDE if k.flag("a3_wu_told") or k.flag("a3_wu_dose") else WU, &"character.mr_wu")
		wear(wu)
		StoryKit.face(wu, SHORT[0][0])
		_target(wu, &"a3_wu")
	if !k.flag("a3_done"):
		kuan = StoryKit.npc(k.region, "AhKuan", "Ah-Kuan", &"", KUAN_ASIDE if k.flag("a3_kuan_told") else KUAN, &"character.neighbour")
		wear(kuan)
		StoryKit.face(kuan, KUAN + Vector3(-3, 0, 1))
	radio = StoryKit.prop(k.region, "TerminalRadio", RADIO, "The terminal's radio", &"a3_line_radio", use_radio, "radio_field", Vector3(0.44, 0.36, 0.34))
	bollard = StoryKit.prop(k.region, "BerthBollard", BOLLARD, "The evacuation ship's berth", &"a3_line_berth", use_berth, "bollard", Vector3(0.56, 0.56, 0.56))
	prompts()


func _waiting(n: String, at: Vector3, model: StringName, door: Vector2) -> Survivor:
	var s := StoryKit.npc(k.region, n, "Waiting for the ship", &"", at, model)
	StoryKit.face(s, Vector3(-70.0, G, (door.x + door.y) * 0.5))
	return s


func _target(on: Node, id: StringName) -> void:
	var ot := ObjectiveTarget.new()
	ot.target_id = id
	on.add_child(ot)


## Penglai's band on somebody's left wrist, alive or not.
static func wear(n: Node) -> void:
	var h := n.get_node_or_null(^"Model/Humanoid") as HumanoidCharacter
	var s := h.visual.socket(&"hand_l") if h and h.visual else null
	if s and s.get_node_or_null(^"Band") == null:
		var b := StreetKit.single("band_blue", Color.WHITE, 0.1)
		b.name = "Band"
		b.position = Vector3(0, -0.02, 0)
		s.add_child(b)


func speakers() -> Dictionary:
	return {&"customer_wu": wu} if wu and is_instance_valid(wu) else {}


## Whether the speakers have called the blue bands, and nothing has been done about it yet.
func open() -> bool:
	return k.mm().is_active(Act3LastShip.MISSION) and k.flag("a3_ho_announce") and !k.flag("a3_line_decided")


func prompts() -> void:
	k._relabel(radio, "Call Lulu, and tell the whole island" if open() else "The terminal's radio")
	k._relabel(bollard, "Say nothing, and let them board" if open() else "The evacuation ship's berth")
	if open() and is_instance_valid(k.desk):
		k._relabel(k.desk, "Tell Colonel Ho what the blue bands are")


#region Mr. Wu
func near_wu(at: Vector3) -> bool:
	return wu != null and is_instance_valid(wu) and !_busy and at.distance_to(wu.global_position) < WU_RANGE


func wu_talk() -> void:
	_busy = true
	if !k.flag("a3_wu_seen"):
		await k._say(["a3_wu.01", "a3_wu.02", "a3_wu.zhen_1", "a3_wu.03"])
		if !is_inside_tree():
			return
		k.mm().set_flag("a3_wu_seen", true)
	var ways := []
	if StoryKit.count(get_tree(), &"suppressant") > 0:
		ways.append(["dose", "Tell him what the band is, and give him one of your doses."])
	ways.append(["told", "Tell him what the band is."])
	ways.append(["nothing", "\"No reason. You look well, Mr. Wu.\""])
	var pick := await _choose("Mr. Wu", "Eight days ago. Why? You look like my doctor.", ways)
	if !is_inside_tree():
		return
	match pick:
		"dose":
			StoryKit.take(get_tree(), &"suppressant", 1)
			await k._say(["a3_wu.zhen_tell", 1.2, "a3_wu.04", "a3_wu.zhen_dose", 0.8, "a3_wu.05"])
		"told":
			await k._say(["a3_wu.zhen_tell", 1.2, "a3_wu.04", 1.0, "a3_wu.06"])
		"nothing":
			await k._say(["a3_wu.zhen_nothing", "a3_wu.07"])
		_:
			await StoryKit.wait(get_tree(), 0.2 if StorySequence.fast else 6.0)   # he will ask again
			_busy = false
			return
	if !is_inside_tree():
		return
	match pick:
		"dose":
			k.mm().set_flag("a3_wu_dose", true)
		"told":
			k.mm().set_flag("a3_wu_told", true)
		"nothing":
			k.mm().set_flag("a3_wu_nothing", true)
	k.mm().set_flag("a3_wu_met", true)
	if pick != "nothing" and wu and is_instance_valid(wu):   # he steps out of the line
		wu.walk_to(WU_ASIDE)
	_busy = false
#endregion


#region Ah-Kuan
## After Boss Fei's terms: his brother, nine days. Only if Zhen has A-Ming's band to show.
func kuan_talk() -> void:
	if !k.flag("a3_blue_band") or k.flag("a3_kuan_told") or k.flag("a3_kuan_untold"):
		return
	await k._say(["a3_fei.01"])
	if !is_inside_tree():
		return
	var pick := ""
	while is_inside_tree() and pick == "":
		pick = await _choose("Boss Fei", "He had a bite on his leg you could put a fist in. Now he dances.", [["told", "Put A-Ming's band on the table: \"How long has he had that band?\""], ["untold", "Say nothing."]])
		if pick == "" and is_inside_tree():
			await get_tree().create_timer(0.5).timeout
	if !is_inside_tree():
		return
	if pick == "told":
		await k._say(["a3_fei.zhen_1", "a3_fei.02", "a3_fei.zhen_2", 1.8, "a3_fei.03", 0.8])
		if !is_inside_tree():
			return
		if kuan and is_instance_valid(kuan):
			kuan.walk_to(KUAN_ASIDE)
		await k._say(["a3_fei.04"])
		if !is_inside_tree():
			return
		k.mm().set_flag("a3_fei_price", true)   # his price does not go up: he owes Zhen one
		k.mm().set_flag("a3_kuan_told", true)
	else:
		k.mm().set_flag("a3_kuan_untold", true)
#endregion


#region The Blue Line
func use_radio(_pic = null) -> void:
	if !open() or _busy or k._saying:
		if !open():
			StoryKit.hint(get_tree(), "A set for talking to ships. Somebody has kept it dusted.")
		return
	_busy = true
	k._saying = true
	await k._say(["a3_line.lulu_1", "a3_line.zhen_2", "a3_line.lulu_2", 0.8, "a3_line.zhen_3", 0.8, "a3_line.zhen_4", 1.0], true, {&"dj_lulu": radio})
	k._saying = false
	if !is_inside_tree():
		return
	k.mm().set_flag("a3_line_island", true)
	_decide()
	_scatter()
	await fight()
	_busy = false


func tell_ho() -> void:
	if _busy:
		return
	_busy = true
	k._saying = true
	if is_instance_valid(k.ho):
		StoryKit.turn(k.ho, StoryKit.player(get_tree()).global_position)
	await k._say(["a3_line.zhen_ho_1", "a3_line.ho_1", "a3_line.zhen_ho_2", 1.4, "a3_line.ho_2", 1.4, "a3_line.ho_3", 1.0, "a3_line.ho_4", 0.8, "a3_line.zhen_ho_3", 0.8, "a3_line.ho_5"])
	k._saying = false
	_busy = false
	if !is_inside_tree():
		return
	k.mm().set_flag("a3_line_ho", true)
	_decide()
	k.mm().set_flag("a3_line_done", true)
	StoryKit.hint(get_tree(), "The terminal's shutters come down over the short line. Somebody inside is already asking for a telephone.")


func use_berth(_pic = null) -> void:
	if !open() or _busy or k._saying:
		if !open():
			StoryKit.hint(get_tree(), "The evacuation ship, high at the quay.")
		return
	_busy = true
	k._saying = true
	var there := short_line.duplicate()
	var waves := wu != null and is_instance_valid(wu) and k.flag("a3_wu_nothing")
	if waves:
		there.append(wu)
	for i in there.size():   # from the door onto the quay
		var n := there[i] as Survivor
		if is_instance_valid(n):
			n.global_position = Vector3(-69.0 - 1.4 * (i % 2), G, -148.0 - 1.8 * i)
			n.walk_to(BERTH + Vector3(-1.0 + 0.5 * (i % 3), 0, 2.0 * i - 3.0))
	await StoryKit.wait(get_tree(), 0.2 if StorySequence.fast else 14.0)
	await k._say((["a3_line.wu_wave", 1.6] if waves else []) + ["a3_line.zhen_5"])
	k._saying = false
	_busy = false
	if !is_inside_tree():
		return
	for n in there:
		if is_instance_valid(n):
			n.queue_free()
	short_line.clear()
	if waves:
		wu = null
	k.mm().set_flag("a3_line_nobody", true)
	_decide()
	k.mm().set_flag("a3_line_done", true)


func _decide() -> void:
	k.mm().set_flag("a3_line_decided", true)
	prompts()
	k._relabel(k.desk, "Go through the infection check")


## The hall empties, as fast as it can.
func _scatter() -> void:
	for i in long_line.size():
		if is_instance_valid(long_line[i]):
			long_line[i].walk_to(Vector3(-110.0 + i, G, -108.0), true)
	for i in short_line.size():
		if is_instance_valid(short_line[i]):
			short_line[i].walk_to(Vector3(-66.0, G, -146.0 + 1.5 * i), true)
	if wu and is_instance_valid(wu):
		wu.walk_to(Vector3(-108.0, G, -106.0), true)


## Some of them had counted wrong. Two waves among the ticket counters; it is over when they lie still, or Zhen has left.
func fight() -> void:
	StoryKit.hint(get_tree(), "The hall is emptying. Not everybody in it is running.")
	await StoryKit.wait(get_tree(), 0.2 if StorySequence.fast else 3.0)
	var left := false
	for i in WAVES.size():
		if !is_inside_tree():
			return
		if left:
			break
		wave = i
		for j in WAVES[i].size():
			turned.append(_turn(WAVES[i][j], j))
		if i == 0:
			for n in short_line + long_line:
				if is_instance_valid(n):
					n.queue_free()
			short_line.clear()
			long_line.clear()
		while is_inside_tree() and turned.any(func(x): return is_instance_valid(x) and !x.is_dead):
			var p := StoryKit.player(get_tree())
			if p and p.global_position.distance_to(KeelungRegion.TERMINAL.get_center().x * Vector3.RIGHT + KeelungRegion.TERMINAL.get_center().y * Vector3.BACK) > LEAVE_RANGE:
				left = true
				break
			await get_tree().create_timer(0.3).timeout
	if !is_inside_tree():
		return
	if wu and is_instance_valid(wu):
		wu.walk_to(WU_ASIDE)
	await _ho_comes()


func _turn(at: Vector3, i: int) -> Infected:
	var s : InfectedSettings = WALKER.duplicate()
	s.leash_distance = 0.0
	var inf := (load(StoryKit.INFECTED_SCENE) as PackedScene).instantiate() as Infected
	inf.settings = s
	inf.position = at + Vector3(0.2 * (i % 2), 0.05, 0)
	k.region.add_child(inf)
	wear(inf)
	inf.humanoid.play_action(&"stagger")
	var p := StoryKit.player(get_tree())
	if p:
		inf.perception.notice_hit(p.global_position)
	return inf


## Colonel Ho in the terminal's door.
func _ho_comes() -> void:
	var door := Vector3(-110.0, G, -123.5)
	if is_instance_valid(k.ho):
		k.ho.global_position = Vector3(-110.0, G, -112.0)
		k.ho.walk_to(door)
	StoryKit.hint(get_tree(), "Colonel Ho is standing in the terminal's door.")
	while is_inside_tree():
		var p := StoryKit.player(get_tree())
		if p and is_instance_valid(k.ho) and p.global_position.distance_to(k.ho.global_position) < 6.0:
			break
		await get_tree().create_timer(0.3).timeout
	if !is_inside_tree():
		return
	k._saying = true
	await k._say([0.8, "a3_line.ho_6", 1.4, "a3_line.ho_7"])
	k._saying = false
	if !is_inside_tree():
		return
	k.ho.walk_to(Act3Keelung.HO_SPOT)
	k.mm().set_flag("a3_line_done", true)


## A load after the decision: the hall's fight begins again; anything else is over.
func resume() -> void:
	if k.flag("a3_line_decided") and !k.flag("a3_line_done"):
		if k.flag("a3_line_island"):
			_busy = true
			await fight()
			_busy = false
		else:
			k.mm().set_flag("a3_line_done", true)
#endregion


## The act is over: Ah-Kuan's ten days were up in the night. He goes while nobody is looking (after a load he is not there).
func after_dark() -> void:
	while is_inside_tree() and kuan and is_instance_valid(kuan):
		var p := StoryKit.player(get_tree())
		if p and p.global_position.distance_to(kuan.global_position) > 60.0:
			kuan.queue_free()
			kuan = null
			return
		await get_tree().create_timer(1.0).timeout


func _choose(who: String, says: String, ways: Array) -> String:
	var def := DialogueDefinition.new()
	def.id = &"blue_line"
	def.speaker = who
	var start := DialogueNode.new()
	start.id = &"start"
	start.text = says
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
