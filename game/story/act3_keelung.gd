class_name Act3Keelung
extends Node
## WP-080 stage 1 (checkpoint 0125, D-138): the road to Keelung (bible section 7, Act 3 beat 4). KeelungRegion
## adds this in story mode.
## - Mission a3_road, "The Road to Keelung", once Act 2 is over: through the jam and the tunnel (area
##   a3_tunnel_east, the east mouth), then the harbour (area a3_harbour, the Ocean Plaza). Done: a3_road_done,
##   a3_keelung_reached.
## - On the freeway, a few seconds in: a3_road.01 (Zhen: every car in Taipei). Out of the tunnel's east mouth,
##   the harbour in view: a3_road.03 (Zhen: lit up like a fortress). Flags a3_road_seen, a3_road_harbour.
## - a3_road.02 (Amy Lo, in the tunnel) waits for companions travelling with Zhen (WP-054).
## [member auto_run] false (tests) waits for evaluate().
## WP-081 stage 1 (checkpoint 0129, D-142): the Port Authority (bible section 7, Act 3 beat 5).
## - Once a3_road is done: Colonel Ho at his desk beside the gate, outside the wall; five Port Authority guards
##   inside it (PenglaiGuard: faction port_authority, in their blues, territory [constant AUTHORITY_SIDE], pass_flag
##   a3_ho_pass; a dead one stays dead, flag penglai_dead_<save id>); mission a3_authority, "The Check".
##   Until the check is passed the guards shoot whoever comes in (neutral: inside their territory, D-141).
## - Near Ho (within [constant GATE_RANGE]): a3_keelung.01 ("Halt. Port Authority. ..."), flag a3_ho_met.
## - The desk (the check): passes when the infection is clear or held down by a suppressant, or when the Port
##   Authority trusts Zhen (Factions TRUSTED). Passed: a3_keelung.02 (the ship's places), flag a3_ho_pass; the
##   guards let him be unless provoked or the Authority turns hostile (any already after him stand down).
##   Refused: Ho's word as a hint.
## - The berth (within [constant BERTH_RANGE] of [constant BERTH_SPOT]) after the check: flag a3_berth_seen;
##   the mission completes (+10 with the Port Authority; flag a3_authority_done).
## WP-081 stage 2 (checkpoint 0130, D-143): the Harbour Crew and Victor Tsai, alongside (mission a3_crew, "The
## Orient Star", begun with a3_authority).
## - Boss Fei outside the Crew's office; five Harbour Crew guards (orange; faction harbour_crew; territory
##   [constant CREW_SIDE]: the stacks and the quay south of the office, so the way in from the broken fence to
##   Fei is open; pass_flag a3_fei_met). Near Fei: a3_keelung.03-04, flag a3_fei_met; the Crew's guards stand
##   down.
## - Victor Tsai at the Orient Star's quay with three Penglai guards held back (hold_fire). Once Fei is met,
##   near Victor: a3_keelung.05-08 (Zhen's .07 between), flag a3_victor_met; Victor walks up the gangway and is
##   gone, his men let loose on Zhen. Put them down or get [constant ESCAPE_RANGE] m clear: flag
##   a3_victor_escaped; the mission completes (+5 with the Harbour Crew; flag a3_crew_done).
## WP-082 stage 1 (checkpoint 0133, D-146): once both missions are done, mission a3_lastship begins (Act3LastShip):
##   the harbour speakers carry Colonel Ho's announcement (a3_lastship.01) at once; near Boss Fei, his new price
##   (.02). The director's loop runs until these two are heard.
## WP-082 stage 2 (checkpoint 0134, D-147): Act 4's Keelung missions, begun with Act 3's end (a3_done):
## - a4_papers, "Papers for the Ship": Colonel Ho sends Zhen to the terminal's infirmary until morning (a4_ho_asked), and what
##   happens there is NightDuty's (WP-212): two first-aid kits, a can of petrol, and the woman in bed nine; then his papers
##   (a4_ship_papers). +15 with the Port Authority.
## - a4_freighter, "Passage on the Orient Star": Boss Fei's price at his table (two fuel cans, two first-aid kits or
##   two suppressant doses: Zhen picks); at night ([constant NIGHT]), the fort's searchlight switched off
##   (a4_port_night_way; the light stays out). A Port Authority guard who sees it done costs 15 standing. +10 with
##   the Harbour Crew. The freighter sails at night (its route's needs). The people's words are recorded lines
##   (WP-211: a4_papers, a4_freighter, keelung_offer).
## - Loads: the dead stay dead. A load after Victor went aboard ends the scene: his men have gone with him
##   (flag a3_victor_escaped; the fight does not resume, and getting clear is measured only in the session that saw
##   him; a player loading far away would otherwise "escape" at once).

static var auto_run := true

const MISSION := &"a3_road"
const TUNNEL_AREA := Vector3(-180.0, KeelungRegion.G, 0.0)
const HARBOUR_AREA := Vector3(0.0, KeelungRegion.G, -22.0)
const ROAD_LINE_DELAY := 4.0
## Stage 1 of WP-081: the Port Authority.
const AUTH_MISSION := &"a3_authority"
const HO_SPOT := Vector3(-94.0, KeelungRegion.G, -14.4)        # behind his desk, east of the gate
const DESK := Vector3(-94.0, KeelungRegion.G + 0.45, -13.0)
const GATE_RANGE := 14.0
const BERTH_SPOT := Vector3(-77.0, KeelungRegion.G, -240.0)    # the boarding area's south end
const BERTH_RANGE := 14.0
const AUTHORITY_SIDE := Rect2(-190.0, -420.0, 130.0, 404.0)   # behind the wall: the yard, the terminal, the berth, the fort
const PORT_GUARD_SENSES := "res://game/characters/penglai/port_guard_senses.tres"
## Stage 2 of WP-081: the Harbour Crew and Victor.
const CREW_MISSION := &"a3_crew"
const FEI_SPOT := Vector3(123.5, KeelungRegion.G, -50.0)       # outside the Crew's office (KeelungRegion.CREW_OFFICE)
const FEI_RANGE := 10.0
const CREW_SIDE := Rect2(60.0, -420.0, 90.0, 358.0)            # the stacks and the quay, south of z -62
const CREW_GUARD_SENSES := "res://game/characters/penglai/crew_guard_senses.tres"
const CREW_GUARDS := [["kl_hc_office", Vector3(121.0, KeelungRegion.G, -66.0), Vector3(0, 0, -1), []],
	["kl_hc_aisle", Vector3(104.0, KeelungRegion.G, -70.0), Vector3(0, 0, -1), [Vector3(104.0, KeelungRegion.G, -70.0), Vector3(104.0, KeelungRegion.G, -200.0)]],
	["kl_hc_cranes", Vector3(70.0, KeelungRegion.G, -150.0), Vector3(0, 0, -1), []],
	["kl_hc_quay", Vector3(64.0, KeelungRegion.G, -205.0), Vector3(0, 0, -1), []],
	["kl_hc_east", Vector3(138.0, KeelungRegion.G, -80.0), Vector3(0, 0, -1), [Vector3(138.0, KeelungRegion.G, -80.0), Vector3(138.0, KeelungRegion.G, -300.0)]]]
const VICTOR_SPOT := Vector3(61.6, KeelungRegion.G, -236.0)    # by the Orient Star's hull, between two cranes
const VICTOR_RANGE := 14.0
const ESCAPE_RANGE := 60.0
## Stage 2 of WP-082: the Keelung routes' needs.
const PAPERS_MISSION := &"a4_papers"
const FREIGHTER_MISSION := &"a4_freighter"
## Boss Fei's price: [label, item, count] (no gold in the game: fuel, medicine or doses).
const FEI_PRICE := [["Two fuel cans", &"fuel_can", 2], ["Two first-aid kits", &"first_aid_kit", 2], ["Two suppressant doses", &"suppressant", 2]]
const FEI_TABLE := Vector3(121.8, KeelungRegion.G + 0.4, -47.2)
## WP-056 (D-187): the Crew's stores, a trader beside the office (Ah-Kuan), open once Boss Fei knows Zhen.
const CREW_TRADER := preload("res://game/systems/trade/traders/harbour_crew.tres")
const CREW_STORES := Vector3(122.0, KeelungRegion.G + 0.45, -53.5)
const SWITCH := Vector3(-127.6, KeelungRegion.FORT_H + 0.6, -414.0)   # at the searchlight's foot
const NIGHT := "18-5"
const SEEN_RANGE := 30.0
const CAUGHT_COST := -15
const ESCORT := [["kl_vic_a", Vector3(61.6, KeelungRegion.G, -231.0), Vector3(0, 0, -1)],
	["kl_vic_b", Vector3(61.6, KeelungRegion.G, -241.0), Vector3(0, 0, 1)],
	["kl_vic_c", Vector3(64.5, KeelungRegion.G, -239.5), Vector3(1, 0, 0.3)]]   # off to the side: Victor is seen
## The Port Authority's guards: [save id, post, facing, patrol points].
## The gate's two face each other across the way in (facing the wall, they could not see who came through).
const PORT_GUARDS := [["kl_pa_gate_w", Vector3(-108.0, KeelungRegion.G, -20.5), Vector3(1, 0, 0.3), []],
	["kl_pa_gate_e", Vector3(-100.0, KeelungRegion.G, -20.5), Vector3(-1, 0, 0.3), []],
	["kl_pa_yard", Vector3(-86.0, KeelungRegion.G, -30.0), Vector3(0, 0, 1), [Vector3(-86.0, KeelungRegion.G, -30.0), Vector3(-86.0, KeelungRegion.G, -110.0)]],
	["kl_pa_terminal", Vector3(-66.0, KeelungRegion.G, -157.0), Vector3(1, 0, 0), []],
	["kl_pa_berth", Vector3(-80.0, KeelungRegion.G, -226.0), Vector3(0, 0, 1), []],
	["kl_pa_fort", Vector3(-140.0, KeelungRegion.FORT_H, -376.0), Vector3(0, 0, 1), []]]

var crew_trader : Trader   # WP-056
var crew_stores : StaticBody3D
var crew_trade_menu : TraderMenu
var region : KeelungRegion
var tunnel_area : ObjectiveArea
var harbour_area : ObjectiveArea
var sequence : StorySequence
var spoken : Array[String] = []
var _busy := false
## Where the story is (tests): "" (Act 2 not over), "road", "harbour", "done" (the road), "authority",
## "authority_done".
var stage := ""
var ho : Survivor
var desk : StaticBody3D
var guards : Array[PenglaiGuard] = []
var fei : Survivor
var victor : Survivor
var crew_guards : Array[PenglaiGuard] = []
var escort : Array[PenglaiGuard] = []
## The Crew's side of the story (tests): "", "crew", "victor" (his men loose), "crew_done".
var crew_stage := ""
var fei_table : StaticBody3D
var switch_box : StaticBody3D
## The last choice offered (tests): its DialogueBox while open.
var box : DialogueBox
## The two lines in the terminal, Mr. Wu, Ah-Kuan (WP-212).
var line : BlueLine
## The night in the infirmary, once act 3 is over (WP-212).
var night : NightDuty
var _act4_on := false
var _people_placed := false
var _saying := false


func _ready() -> void:
	add_to_group(&"act3_keelung")
	if auto_run:
		evaluate.call_deferred()


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	return bool(mm().get_flag(f, false)) if mm() else false


func evaluate() -> void:
	if _busy or mm() == null:
		return
	_busy = true
	region = get_parent() as KeelungRegion
	while is_inside_tree() and !flag("a2_done"):
		await get_tree().create_timer(1.0).timeout
	if !is_inside_tree():
		return
	var m := mm()
	m.set_flag("a3_keelung_seen", true)   # mission a3_roads (Act3Director)
	if flag("a3_road_done"):
		stage = "done"
		await _authority()
		_busy = false
		return
	if !m.is_active(MISSION) and !m.is_completed(MISSION):
		m.start(MISSION)
	tunnel_area = _area(&"a3_tunnel_east", TUNNEL_AREA, Vector3(10, 6, 16))
	harbour_area = _area(&"a3_harbour", HARBOUR_AREA, Vector3(60, 5, 18))
	stage = "road"
	if !flag("a3_road_seen"):
		await get_tree().create_timer(0.2 if StorySequence.fast else ROAD_LINE_DELAY).timeout
		if !is_inside_tree():
			return
		await _say(["a3_road.01"])
		m.set_flag("a3_road_seen", true)
	while is_inside_tree() and !m.is_objective_done(MISSION, &"tunnel"):
		await get_tree().create_timer(0.3).timeout
	if !is_inside_tree():   # the region was left (or another loaded) while waiting
		return
	stage = "harbour"
	if !flag("a3_road_harbour"):
		await _say(["a3_road.03"])
		m.set_flag("a3_road_harbour", true)
		StoryKit.hint(get_tree(), "The Port Authority holds the west quay behind its wall of containers; the Harbour Crew the east. Keelung Station is south of the road.")
	while is_inside_tree() and !m.is_completed(MISSION):
		await get_tree().create_timer(0.3).timeout
	if !is_inside_tree():
		return
	stage = "done"
	for a in [tunnel_area, harbour_area]:
		if is_instance_valid(a):
			a.queue_free()
	await _authority()
	_busy = false


#region WP-081 stage 1: the Port Authority
func _authority() -> void:
	if !is_inside_tree():
		return
	var m := mm()
	_place_people()
	for mid in [AUTH_MISSION, CREW_MISSION]:
		if !m.is_active(mid) and !m.is_completed(mid) and !flag(String(mid) + "_done"):
			m.start(mid)
	stage = "authority_done" if flag("a3_authority_done") else "authority"
	crew_stage = "crew_done" if flag("a3_crew_done") else ("victor" if flag("a3_victor_met") else "crew")
	while is_inside_tree() and !(flag("a3_authority_done") and flag("a3_crew_done") and flag("a3_ho_announce") and flag("a3_fei_price")
			and flag("a4_papers_done") and flag("a4_freighter_done")):
		var p := StoryKit.player(get_tree()) as Node3D
		if p and !_saying:
			var at := p.global_position
			if !flag("a3_ho_met") and at.distance_to(HO_SPOT) < GATE_RANGE:
				await meet_ho()
			elif flag("a3_ho_pass") and !flag("a3_wu_met") and !flag("a3_done") and line.near_wu(at):
				_saying = true
				await line.wu_talk()
				_saying = false
			elif flag("a3_ho_pass") and !flag("a3_berth_seen") and at.distance_to(BERTH_SPOT) < BERTH_RANGE:
				m.set_flag("a3_berth_seen", true)
				StoryKit.hint(get_tree(), "The evacuation ship rides high at the quay, her gangway up. Not enough places for everyone in Keelung. East, past the Crew's broken fence, Boss Fei sells passage on the Orient Star.")
			elif !flag("a3_fei_met") and at.distance_to(FEI_SPOT) < FEI_RANGE:
				await meet_fei()
			elif flag("a3_fei_met") and !flag("a3_victor_met") and at.distance_to(VICTOR_SPOT) < VICTOR_RANGE:
				await meet_victor()
			elif flag("a3_victor_met") and !flag("a3_victor_escaped") and (_escort_down() or at.distance_to(VICTOR_SPOT) > ESCAPE_RANGE):
				m.set_flag("a3_victor_escaped", true)
			elif flag("a3_done") and !_act4_on:
				_act4_begin()
			elif flag("a3_authority_done") and flag("a3_crew_done") and !flag("a3_done"):
				# WP-082 stage 1: Act 3's end begins here.
				if !m.is_active(Act3LastShip.MISSION) and !m.is_completed(Act3LastShip.MISSION):
					m.start(Act3LastShip.MISSION)
				if !flag("a3_ho_announce"):
					_saying = true
					await _say(["a3_lastship.01", "a3_line.pa", 1.2, "a3_line.zhen_1"])   # the harbour speakers: no one stands there
					_saying = false
					if is_inside_tree():
						m.set_flag("a3_ho_announce", true)
						line.prompts()
						StoryKit.hint(get_tree(), "Somebody should know: Colonel Ho at his desk, or the whole island, over the radio on the terminal's ticket counter. Or nobody.")
			elif flag("a3_done") and !flag("a3_fei_price") and is_instance_valid(fei) and at.distance_to(fei.global_position) < Act3LastShip.RANGE:
				_saying = true
				StoryKit.face(fei, at)
				await _say(["a4_freighter.untold" if flag("a3_kuan_untold") else "a3_lastship.02"])
				_saying = false
				if is_inside_tree():
					m.set_flag("a3_fei_price", true)
		if !is_inside_tree():
			return
		if flag("a3_authority_done"):
			stage = "authority_done"
		if flag("a3_crew_done"):
			crew_stage = "crew_done"
		await get_tree().create_timer(0.3).timeout
	if !is_inside_tree():
		return
	stage = "authority_done"
	crew_stage = "crew_done"


## WP-082 stage 2: Act 4's two Keelung missions, Fei's table and the searchlight's switch.
## Once for each time the region is there. It went by whether "Papers for the Ship" had begun, and Routes, which looks once a second, begins it as well: when
## that came first there was no infirmary, and no papers to be had until the next load (KI-138).
func _act4_begin() -> void:
	_act4_on = true
	var m := mm()
	for mid in [PAPERS_MISSION, FREIGHTER_MISSION]:
		if !m.is_active(mid) and !m.is_completed(mid) and !flag(String(mid) + "_done"):
			m.start(mid)
	if is_instance_valid(desk):
		_relabel(desk, "Ask Colonel Ho about papers")
	if night == null and !flag("a4_ship_papers"):
		night = NightDuty.new()
		night.setup(self)
	line.after_dark()


func _act4_props() -> void:
	fei_table = StoryKit.prop(region, "FeiTable", FEI_TABLE, "Pay Boss Fei", &"a4_fei_pay", pay_fei, "table_boss", Vector3(1.2, 0.8, 0.8))
	switch_box = StoryKit.prop(region, "SearchlightSwitch", SWITCH, "Switch off the searchlight", &"a4_searchlight", switch_off, "switch_search", Vector3(0.5, 0.7, 0.3))
	line = BlueLine.new()   # WP-212
	line.setup(self)
	line.resume()
	if flag("a4_port_night_way"):
		_light_out()
	if flag("a3_done"):
		_relabel(desk, "Ask Colonel Ho about papers")
		if !flag("a4_ship_papers"):
			night = NightDuty.new()
			night.setup(self)


## Colonel Ho's papers. He does not write them from a list any more: be of use until morning (NightDuty), then ask again.
func papers(_pic = null) -> void:
	if flag("a4_ship_papers"):
		_word(["a4_papers.05"])
	elif !flag("a4_ho_asked"):
		_saying = true
		await _say(["a4_night.ho_1", 0.8, "a4_night.ho_2"])
		_saying = false
		if is_inside_tree():
			mm().set_flag("a4_ho_asked", true)
	else:
		_word(["a4_night.ho_2"])


## Boss Fei's price: Zhen picks how he pays.
func pay_fei(_pic = null) -> void:
	if flag("a4_fei_paid"):
		_word(["a4_freighter.05"])
		return
	if !flag("a3_done") or box != null:
		_word(["a4_freighter.01"])
		return
	if flag("a3_kuan_told"):   # WP-212: he owes Zhen one
		mm().set_flag("a4_fei_paid", true)
		_word(["a4_freighter.told"])
		return
	var times := 2 if flag("a3_kuan_untold") else 1
	var options := []
	for o in FEI_PRICE:
		options.append("%s (you have %d)" % [o[0] if times == 1 else String(o[0]).replace("Two", "Four"), StoryKit.count(get_tree(), o[1])])
	var pick := await _choose("Boss Fei", "\"Passage on the Orient Star. Fuel, medicine or doses. What are you paying with?\"", options)
	if pick < 0 or !is_inside_tree():
		return
	var o : Array = FEI_PRICE[pick]
	if StoryKit.count(get_tree(), o[1]) < int(o[2]) * times:
		_word(["a4_freighter.03"])
		return
	StoryKit.take(get_tree(), o[1], int(o[2]) * times)
	mm().set_flag("a4_fei_paid", true)
	_word(["a4_freighter.04"])


## The fort's searchlight: only at night; seen by an Authority guard, it costs standing.
func switch_off(_pic = null) -> void:
	if flag("a4_port_night_way"):
		return
	if !flag("a3_done"):
		StoryKit.hint(get_tree(), "The searchlight's switch box. No reason to touch it, yet.")
		return
	if !Routes.in_hours(NIGHT, _clock()):
		StoryKit.hint(get_tree(), "In daylight the searchlight is off anyway. Come back at night.")
		return
	mm().set_flag("a4_port_night_way", true)
	_light_out()
	if seen_by_authority():
		var f := get_node_or_null(^"/root/Factions")
		if f:
			f.change(&"port_authority", CAUGHT_COST, "the searchlight")
		StoryKit.hint(get_tree(), "The searchlight dies, and an Authority guard saw you do it.")
	else:
		StoryKit.hint(get_tree(), "The searchlight dies. Out over the harbour, nobody saw a thing. Boss Fei's men will be watching for it.")


## True if a Port Authority guard can see Zhen now, within [constant SEEN_RANGE].
func seen_by_authority() -> bool:
	var p := StoryKit.player(get_tree()) as Node3D
	for g in guards:
		if is_instance_valid(g) and !g.is_dead and p and g.global_position.distance_to(p.global_position) < SEEN_RANGE \
				and g.perception.visibility_of(p) > 0.0:
			return true
	return false


func _light_out() -> void:
	var k := region as KeelungRegion
	if k and is_instance_valid(k.searchlight):
		k.searchlight.visible = false   # its lens too
	if is_instance_valid(switch_box):
		_relabel(switch_box, "The searchlight's switch: off")


func _clock() -> float:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	return float(env.get("time_of_day")) if env else 12.0


## Offers [param options] (and "Not now"); the index picked, or -1.
func _choose(speaker: String, question: String, options: Array) -> int:
	var d := DialogueDefinition.new()
	d.id = &"keelung_offer"
	d.speaker = speaker
	var n := DialogueNode.new()
	n.id = &"start"
	n.text = question
	for i in options.size() + 1:
		var ch := DialogueChoice.new()
		ch.text = options[i] if i < options.size() else "Not now"
		ch.next = StringName("o%d" % i)
		n.choices.append(ch)
		var e := DialogueNode.new()
		e.id = StringName("o%d" % i)
		d.nodes.append(e)
	d.nodes.append(n)
	box = DialogueBox.open(d, self, null)
	var picked := [-1]
	box.dialogue.node_entered.connect(func(x: DialogueNode):
		if x.id != &"start":
			picked[0] = int(String(x.id).substr(1))
			box.dialogue.end.call_deferred())
	await box.closed
	box = null
	return picked[0] if picked[0] < options.size() else -1


## Colonel Ho at his desk, the desk (the check), the berth's marker, the Port Authority's guards still alive;
## Boss Fei, the Crew's guards, Victor and his men (story mode, once the road is done; placed once).
func _place_people() -> void:
	if _people_placed:
		return
	_people_placed = true
	ho = StoryKit.npc(region, "ColonelHo", "Colonel Ho", &"colonel_ho", HO_SPOT, &"character.ho")   # coast-guard navy
	StoryKit.face(ho, HO_SPOT + Vector3(0, 0, 3.0))
	var ot := ObjectiveTarget.new()
	ot.target_id = &"a3_ho"
	ho.add_child(ot)
	desk = StoryKit.prop(region, "PortCheck", DESK, "Go through the infection check", &"a3_check", check, "desk_check", Vector3(1.8, 0.9, 0.8))   # the thermal camera on it
	var lamp := OmniLight3D.new()   # a work lamp over the desk: Ho is seen at night
	lamp.position = Vector3(0.0, 2.0, 0.8)
	lamp.light_color = Color(1.0, 0.9, 0.72)
	lamp.light_energy = 1.4
	lamp.omni_range = 7.0
	desk.add_child(lamp)
	var bt := ObjectiveTarget.new()
	bt.target_id = &"a3_berth"
	region.add_child(bt)
	bt.global_position = BERTH_SPOT + Vector3(0, 1.0, 0)
	for g in PORT_GUARDS:
		var guard := _guard(g, PORT_GUARD_SENSES, &"port_authority", AUTHORITY_SIDE, "a3_ho_pass")
		if guard:
			guards.append(guard)
	# Stage 2: Boss Fei, the Crew's guards; Victor and his men until he has gone aboard (his men after, if alive).
	fei = StoryKit.npc(region, "BossFei", "Boss Fei", &"boss_fei", FEI_SPOT, &"character.fei")
	StoryKit.face(fei, FEI_SPOT + Vector3(-3.0, 0, 0))
	var ft := ObjectiveTarget.new()
	ft.target_id = &"a3_fei"
	fei.add_child(ft)
	for g in CREW_GUARDS:
		var guard := _guard(g, CREW_GUARD_SENSES, &"harbour_crew", CREW_SIDE, "a3_fei_met")
		if guard:
			crew_guards.append(guard)
	_act4_props()   # WP-082 stage 2
	_crew_stores()   # WP-056
	if flag("a3_crew_done"):
		return
	if flag("a3_victor_escaped"):
		return
	# Loaded between Victor going aboard and getting clear: his men are still there, and after Zhen (WP-197: they
	# were gone, so a save and a load won the fight).
	if !flag("a3_victor_met"):
		victor = StoryKit.npc(region, "VictorTsai", "Victor Tsai", &"victor_room", VICTOR_SPOT, &"character.victor")   # the suit
		StoryKit.face(victor, VICTOR_SPOT + Vector3(3.0, 0, 0))
	var quay_lamp := OmniLight3D.new()   # the Crew lit the quay for their buyer
	quay_lamp.light_color = Color(1.0, 0.86, 0.62)
	quay_lamp.light_energy = 2.0
	quay_lamp.omni_range = 14.0
	region.add_child(quay_lamp)
	quay_lamp.global_position = VICTOR_SPOT + Vector3(3.0, 4.5, 0.0)
	var vt := ObjectiveTarget.new()
	vt.target_id = &"a3_orient"
	region.add_child(vt)
	vt.global_position = VICTOR_SPOT + Vector3(0, 1.0, 0)
	for g in ESCORT:
		var guard := _guard([g[0], g[1], g[2], []], "res://game/characters/penglai/guard_senses.tres", &"penglai", Rect2(), "")
		if guard:
			guard.hold_fire = !flag("a3_victor_met")
			escort.append(guard)
			if flag("a3_victor_met"):
				var p := StoryKit.player(get_tree()) as Node3D
				if p:
					guard.alert_to.call_deferred(p.global_position, p)


## One guard from [param g] ([save id, post, facing, patrol]) unless it died in this save; null if it did.
func _guard(g: Array, senses_path: String, faction: StringName, territory: Rect2, pass_flag: String) -> PenglaiGuard:
	if flag("penglai_dead_" + String(g[0])):
		return null
	var guard := (load("res://game/characters/penglai/penglai_guard.tscn") as PackedScene).instantiate() as PenglaiGuard
	guard.name = String(g[0])
	guard.settings = load(senses_path) as InfectedSettings
	guard.faction = faction
	guard.pass_flag = pass_flag
	guard.territory = territory
	guard.save_id = String(g[0])
	guard.post_facing = g[2]
	guard.patrol = PackedVector3Array(g[3])
	guard.position = g[1]
	region.add_child(guard)
	return guard


## Boss Fei's terms; the Crew's guards let Zhen be after.
func meet_fei() -> void:
	if _saying or flag("a3_fei_met"):
		return
	_saying = true
	if is_instance_valid(fei):
		StoryKit.face(fei, StoryKit.player(get_tree()).global_position)
	await _say(["a3_keelung.03", "a3_keelung.04"])
	if is_inside_tree():
		await line.kuan_talk()
	_saying = false
	if !is_inside_tree():
		return
	mm().set_flag("a3_fei_met", true)
	for g in crew_guards:
		if is_instance_valid(g):
			g.stand_down()
	StoryKit.hint(get_tree(), "Boss Fei's crew lets you walk the terminal now. The Orient Star is moored on the quay, past the cranes.")


## Victor at the Orient Star: his offer, Zhen's answer; then he goes aboard and lets his men loose.
func meet_victor() -> void:
	if _saying or flag("a3_victor_met"):
		return
	_saying = true
	if is_instance_valid(victor):
		StoryKit.face(victor, StoryKit.player(get_tree()).global_position)
	await _say(["a3_keelung.05", "a3_keelung.06", 0.6, "a3_victor.01", 0.6, "a3_keelung.07", "a3_keelung.08"])
	_saying = false
	if !is_inside_tree():
		return
	mm().set_flag("a3_victor_met", true)
	crew_stage = "victor"
	if is_instance_valid(victor):
		victor.queue_free()
	victor = null
	StoryKit.hint(get_tree(), "Victor walks up the Orient Star's gangway. Boss Fei's men raise it behind him. His own men turn on you.")
	var p := StoryKit.player(get_tree()) as Node3D
	for g in escort:
		if is_instance_valid(g) and !g.is_dead:
			g.hold_fire = false
			g.alert_to(p.global_position, p)


func _escort_down() -> bool:
	for g in escort:
		if is_instance_valid(g) and !g.is_dead:
			return false
	return true


## Colonel Ho's warning at the gate.
func meet_ho() -> void:
	if _saying or flag("a3_ho_met"):
		return
	_saying = true
	await _say(["a3_keelung.01"])
	_saying = false
	if is_inside_tree():
		mm().set_flag("a3_ho_met", true)


## True if Zhen passes Ho's check now: no fever (infection clear, or held down by a suppressant), or the Port
## Authority trusts him.
func passes_check() -> bool:
	var f := get_node_or_null(^"/root/Factions")
	if f and f.at_least(&"port_authority", f.Tier.TRUSTED):
		return true
	var p := StoryKit.player(get_tree())
	var inf := p.get_node_or_null(^"Infection") as Infection if p else null
	return inf == null or inf.stage == 0 or inf.is_suppressed()


## The desk: the infection check (WP-082: once Act 3 is over and the check passed, the papers).
func check(_pic = null) -> void:
	if _saying:
		return
	if line and line.open():
		line.tell_ho()
		return
	if flag("a3_ho_pass") and flag("a3_done"):
		papers()
		return
	if flag("a3_ho_pass"):
		_word(["a3_keelung.09"])
		return
	if !flag("a3_ho_met"):
		await meet_ho()
		if !is_inside_tree():
			return
	if passes_check():
		mm().set_flag("a3_ho_pass", true)
		for g in guards:   # whoever was already after him stands down
			if is_instance_valid(g):
				g.stand_down()
		StoryKit.hint(get_tree(), "The scanner reads your temperature and beeps green. Colonel Ho waves you through.")
		_saying = true
		await _say(["a3_keelung.02", 0.8, "a3_ho.01", 0.8, "a3_ho.zhen_1", "a3_ho.02"])
		_saying = false
	else:
		_word(["a3_keelung.10"])
		StoryKit.hint(get_tree(), "The scanner beeps red. (A suppressant taken just before the check would hide the fever.)")


## A prop's prompt changed (the interaction takes it from the signal).
## WP-056: the Crew's stores beside the office. Until Boss Fei has met Zhen the storekeeper sends him to Fei.
func _crew_stores() -> void:
	if crew_trader == null:
		crew_trader = Trader.new(CREW_TRADER)
	if crew_stores == null or !is_instance_valid(crew_stores):
		crew_stores = StoryKit.prop(region, "CrewStores", CREW_STORES, "Trade with Ah-Kuan", &"a3_crew_stores", open_crew_trade, "stores_crew", Vector3(0.9, 0.9, 0.7), -PI * 0.5)


func open_crew_trade(pic = null) -> void:
	if !flag("a3_fei_met"):
		StoryKit.hint(get_tree(), "\"Talk to the boss first.\" Ah-Kuan nods at Boss Fei by the office door.")
		return
	if crew_trade_menu == null:
		crew_trade_menu = TraderMenu.new()
		crew_trade_menu.name = "CrewTradeMenu"
		add_child(crew_trade_menu)
	crew_trade_menu.open(crew_trader, pic)


func _relabel(prop: Node, text: String) -> void:
	if is_instance_valid(prop):
		prop.set("text", text)
		prop.set("interaction_text", text)
		prop.emit_signal(&"object_state_updated", text)


#endregion


## A word from whoever stands there, cutting an earlier one short.
func _word(steps: Array) -> void:
	if sequence and is_instance_valid(sequence):
		sequence.stop()
	_say(steps, false)


func _say(steps: Array, wait := true, from := {}) -> void:
	var sp := {&"zhen": StoryKit.player(get_tree())}
	if line:
		sp.merge(line.speakers())
	if night and is_instance_valid(night):
		sp.merge(night.speakers())
	sp.merge(from)
	if ho and is_instance_valid(ho):
		sp[&"colonel_ho"] = ho
	if fei and is_instance_valid(fei):
		sp[&"boss_fei"] = fei
	if victor and is_instance_valid(victor):
		sp[&"victor_room"] = victor
	sequence = StorySequence.play(self, steps, sp)
	sequence.line_started.connect(func(id: String): spoken.append(id))
	if wait:
		await sequence.finished


func _area(id: StringName, at: Vector3, size: Vector3) -> ObjectiveArea:
	var a := ObjectiveArea.new()
	a.name = String(id)
	a.area_id = id
	a.size = size
	add_child(a)
	a.global_position = at + Vector3(0, size.y * 0.5, 0)
	return a
