class_name Act2Director
extends Node
## Act 2 in Taipei (WP-076, bible section 7): picks up when Act 1 has ended and runs the beats from the
## mission flags, so a loaded game resumes where it was. Added by TaipeiRegion in story mode.
##
## Stage 1 (checkpoint 0108): through the tunnels.
## - Lulu on the radio: she is in Daan, Anhe Road, lane 78 (flag a2_broadcast).
## - Mission a2_daan, with Dr. Lin following: the flood gates' crank handle (flag a2_handle, from the
##   maintenance cabinet), the winch (mrt_gate_open), the roof fall and the escape stair, exit 2's shutter
##   (anhe_exit_open), Lane 78 No. 9 (flag a2_daan_done). Dr. Lin waits in its hall; stage 2 takes her up to
##   Lulu's studio.
##
## WP-089 stage 3 (checkpoint 0143, D-156): with all four pieces of evidence (Broadcast.EVIDENCE), mission
## a4_broadcast, "Midnight Taipei" (begun here or by LastNight when Victor's orders are taken); Zhen at Lulu's desk
## with them: she takes them (a4_evidence_lulu), and Penglai is exposed in every ending.
## Stage 2 (checkpoint 0109): Lulu's studio, on No. 9's top floor (D-118).
## - Lulu at her desk from the start of Act 2. Mission a2_studio: up the stair with Dr. Lin; the meeting
##   (a2_studio.01-07); Dr. Lin stays (her camp bed; .10-.11); Lulu's lead to the night market (.08-.09,
##   flag a2_market_lead). Flag a2_studio_done. On a load: Lulu at the desk, Dr. Lin at the studio.
##
## Stage 3 (checkpoint 0110): the night market (bible Act 2 beat 2). Mission a2_market, "Under the Tarps":
## - The camp (area a2_camp); Maya in the clinic, nursing a wounded man (a2_market.01-.06, flag
##   a2_maya_met).
## - Night falls (a time skip if it is day); Ah-Hui, come over with supplies, shaking milk tea in the camp
##   kitchen (.09-.10); the raid starts (MarketRaid) and the pearls spin: Tapioca Vortex (.11, unlocked).
## - The raid won (flag a2_raid_won): Maya joins (.07-.08, flag a2_maya_joined). Flag a2_market_done.
## - Afterwards Maya and Ah-Hui live in the safehouse flat in Xinyi South.
##
## Stage 4 (checkpoint 0111): Xinyi General (bible Act 2 beat 3). Mission a2_hospital, "Where It Began":
## - Ah-Hui waits at the hospital's entrance; there (.01-.03, Dr. Lin by phone) she follows Zhen.
## - Jun: the game hours since the mission began are counted (flag a2_hosp_hours; a sleep counts in full).
##   In radiology, under JUN_HOURS: alive behind the X-ray room's door (.04-.06); later: gone, his badge on
##   the floor (.07-.08). Flag a2_jun_alive or a2_jun_gone, then a2_jun_found. Ah-Hui (and Jun) wait there.
## - Evidence 2 on 8F (a2_evidence_2; .09-.11, Dr. Lin by phone). Then a Penglai Security team comes for
##   the records (three guards on 1F, WP-144): get out of the building (flag a2_hospital_out).
## - Flag a2_hospital_done; Ah-Hui (and Jun, alive) go home to the safehouse.
##
## Stage 5 (checkpoints 0112-0113): the Nangang lab (bible Act 2 beat 4). Mission a2_lab, "The Last Truck":
## - Back at the studio, Lulu's news: Penglai is emptying the lab for the port (a2_lab_lead.01-05).
## - Near the compound: "Guards on every door" (a2_lab.01); Commander Ko on the guards' radio (a2_lab_ko.01-03).
##   Inside the walls: flag a2_lab_in.
## - The lab's props (NangangLab, D-124), in any order; the lines play as each is found:
##   - the trial schedule, evidence 3 (a2_evidence_3): .02, then Ko (.04);
##   - Victor Tsai's laptop (a2_victor_seen): his recorded message, from the laptop (.03-.05);
##   - the bioreactor panel (a2_pb7c_seen): Dr. Lin by phone, the cure needs Zhen's blood (.06-.08).
## - With all three: Ko sends every team after Zhen (.05; the lab's guards are alerted and follow him past
##   their ground). Out of the compound: flag a2_lab_out; flag a2_lab_done.
##
## Stage 6 (checkpoint 0114): Dr. Lin's fate and the end of Act 2 (bible Act 2 beat 5). Mission a2_lin,
## "Commander Ko's Offer":
## - At the studio: Ko on the emergency band (a2_lin_lead, a2_lin_choice.01-03): Dr. Lin for the safehouse.
## - The choice (DialogueBox; Escape only puts it off): protect her, make her a witness (Lulu's contact in the
##   coast guard), or give her up. Flags a2_lin_protect / a2_lin_witness / a2_lin_given, a2_lin_decided.
##   - Protect: Ko "we come for her" (a2_lin_after.protect_1); Dr. Lin follows Zhen home; Penglai's squad
##     waits in Lane A (three guards, save ids a2/squad_*); at home Maya's "good" (.protect_2). She lives in
##     the flat.
##   - Witness: Lulu calls the coast guard, Dr. Lin lists the evidence (.witness_1-2); she stays at the studio.
##   - Give up: Ko names the pickup (.give_up_1); dawn at the MRT exit (a card); she is gone; at home Ah-Hui's
##     reproach (.give_up_2).
## - Home: flag a2_lin_home. Then night: Midnight Taipei, the bridges are closing, the last ships leave Keelung
##   in two weeks (a2_bridges.01-03); flag a2_bridges_heard; Uncle Kao in the hall (a2_kao_asked); "End of Act 2"; flag a2_done.
##
## WP-213 (D-286): the bite as a thread (Maya sees it, a2_maya_bite; Ah-Hui finds out in radiology, a2_arm), Victor's first call at the studio
## (a2_victor_call), the hospital's clock (Lulu says it, _power_news; on the screen, MissionTracker.clock_text; reminders at five hours and one), the
## garbage truck through Penglai's gate (TruckRun), batch fourteen (a2_doses), Dr. Lin's three ways each with a scene (a2_lin_leaves, a2_lin_list, and
## a2_lin_flat, which is one of the SmallScenes), Uncle Kao with Zhen across the river if Old Lu's Post is done (a2_kao_left).

const MISSION_DAAN := &"a2_daan"
const MISSION_STUDIO := &"a2_studio"
const MISSION_MARKET := &"a2_market"
const NIGHT_HOUR := 19.5
const MISSION_HOSPITAL := &"a2_hospital"
const MISSION_LAB := &"a2_lab"
const MISSION_LIN := &"a2_lin"
## Penglai's squad in Lane A, if Zhen keeps Dr. Lin (stage 6): [save id, position].
const SQUAD := [["a2/squad_1", Vector3(-40.0, XinyiSouthBuilder.GROUND, 143.0)], ["a2/squad_2", Vector3(-38.5, XinyiSouthBuilder.GROUND, 170.0)],
	["a2/squad_3", Vector3(-41.5, XinyiSouthBuilder.GROUND, 178.0)]]
const ACT_END_HOUR := 23.0
## Jun is alive if Zhen reaches radiology within this many game hours of the mission's start.
const JUN_HOURS := 10.0
const HUI_HOSPITAL := Vector3(-156.0, XinyiHospital.G, 208.5)
## Penglai's team on 1F after the records are found (lobby and the ER side).
const HOSPITAL_GUARDS := [Vector3(-160.0, XinyiHospital.GF1, 219.0), Vector3(-154.5, XinyiHospital.GF1, 222.5), Vector3(-163.5, XinyiHospital.GF1, 224.0)]
## In the camp: Maya by the clinic's treatment table; Ah-Hui at the kitchen's counter.
const MAYA_CLINIC := Vector3(-686.5, NightMarket.G, 0.2)
const HUI_KITCHEN := Vector3(-659.5, NightMarket.G, 1.5)
const NO9_GATE := Vector3(-624.3, AnheLanes.G, 156.3)
## Where Dr. Lin waits once they are there: the walk-up's hall, by the gate.
const LIN_HALL := Vector3(-622.2, AnheLanes.G, 159.4)

## The QA runner turns this off; tests call evaluate() themselves.
static var auto_run := true

var region : Node3D
var mrt : MrtStation
var anhe : AnheLanes
var dr_lin : Survivor
var lulu : Survivor
var maya : Survivor
var hospital : XinyiHospital
var hospital_area : ObjectiveArea
var hospital_guards : Array[PenglaiGuard] = []
var lab : NangangLab
var squad : Array[PenglaiGuard] = []
var truck_run : TruckRun
var choice_box : DialogueBox
var lists : Array[Node3D] = []
var end_card : Node
var _last_hour := -1.0
var camp_area : ObjectiveArea
var studio_area : ObjectiveArea
var no9_area : ObjectiveArea
var sequence : StorySequence
## Every line spoken so far, in order (tests).
var spoken : Array[String] = []
## Where the story is (tests): "" (Act 1 not over), "tunnels", "daan"; stage 2: "studio", "meeting", "studio_done";
## stage 3: "market", "maya", "night", "raid", "raid_won", "market_done"; stage 4: "hospital", "hospital_in",
## "jun", "records", "penglai", "hospital_done"; stage 5: "lab_lead", "lab_road", "lab_in", "lab_escape",
## "lab_done"; stage 6: "lin_lead", "lin_choice", "lin_home", "lin_radio", "done".
var stage := ""
var _busy := false


func _exit_tree() -> void:
	MissionTracker.clock_text = ""


func _ready() -> void:
	add_to_group(&"act2_director")
	if auto_run:
		evaluate.call_deferred()


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	return bool(mm().get_flag(f, false)) if mm() else false


func _find_world() -> void:
	if region == null:
		region = get_parent() as Node3D
	if region:
		if mrt == null:
			mrt = region.find_child("MrtStation", true, false) as MrtStation
		if anhe == null:
			anhe = region.find_child("AnheLanes", true, false) as AnheLanes


## Act 1 has ended once its director is past its end card (or there is none).
func _act1_over() -> bool:
	if !flag("a1_done"):
		return false
	var a1 := get_tree().get_first_node_in_group(&"act1_director")
	return a1 == null or String(a1.get("stage")) in ["act1_done", ""]


func evaluate() -> void:
	if _busy or mm() == null:
		return
	_busy = true
	_find_world()
	while is_inside_tree() and !_act1_over():
		await get_tree().create_timer(1.0).timeout
	if !is_inside_tree():
		return
	_place_lulu()
	_broadcast_watch()   # WP-089 stage 3: runs on its own
	if !flag("a2_daan_done"):
		await _to_daan()
	_place_lin()
	stage = "daan"
	if !flag("a2_studio_done"):
		await _studio()
	_place_lin()
	stage = "studio_done"
	if !flag("a2_market_done"):
		await _market()
	if !flag("a2_hospital_done"):
		await _power_news()   # WP-213
	_place_maya()
	stage = "market_done"
	if !flag("a2_hospital_done"):
		await _hospital()
	_place_maya()
	stage = "hospital_done"
	if !flag("a2_lab_done"):
		await _lab()
	stage = "lab_done"
	if !flag("a2_done"):
		await _lin_fate()
	stage = "done"
	_busy = false
	# The way on, in the journal (WP-197: the end card said New Taipei, and then nothing did).
	var m := mm()
	if m and !flag("a3_crossed") and !m.is_active(&"a3_temple") and !m.is_completed(&"a3_temple") and !m.is_active(&"a3_crossing"):
		m.start(&"a3_crossing")


func _say(steps: Array, wait := true, extra := {}) -> void:
	var sp := {&"zhen": StoryKit.player(get_tree())}
	sp.merge(extra)
	var jun_n = hospital.get("jun") if hospital else null
	var p := StoryKit.player(get_tree())
	for n in [dr_lin, lulu, maya, _hui(), jun_n]:
		if n and is_instance_valid(n) and (p == null or n.global_position.distance_to(p.global_position) < 40.0):   # (from further off it is the telephone)
			sp[n.voice_character] = n
	sequence = StorySequence.play(self, steps, sp)
	sequence.line_started.connect(func(id: String): spoken.append(id))
	if wait:
		await sequence.finished


## Says [param id] once per game (a flag per line, so a load does not repeat it).
func _once(id: String, wait := false) -> void:
	var f := "a2_said_" + id.replace(".", "_")
	if flag(f):
		return
	mm().set_flag(f, true)
	await _say([id], wait)


#region Stage 1: through the tunnels
func _to_daan() -> void:
	stage = "tunnels"
	var m := mm()
	if !m.is_active(MISSION_DAAN) and !m.is_completed(MISSION_DAAN):
		m.start(MISSION_DAAN)
	_lin_follow()
	if no9_area == null:
		no9_area = ObjectiveArea.new()
		no9_area.name = "No9Gate"
		no9_area.area_id = &"a2_no9"
		no9_area.size = Vector3(6, 4, 4)
		no9_area.position = NO9_GATE + Vector3(0, 1.5, 0)
		add_child(no9_area)
	if !flag("a2_broadcast"):
		await StoryKit.wait(get_tree(), 3.0)
		await _say(["a2_tunnel.01", "a2_tunnel.02"])
		m.set_flag("a2_broadcast", true)
	StoryKit.hint(get_tree(), "Daan: down the MRT west tunnel from Songshou station.")
	while is_inside_tree() and !m.is_completed(MISSION_DAAN):
		var p := StoryKit.player(get_tree())
		if p:
			var q := p.global_position
			if mrt and (flag("mrt_gate_seen") or flag("mrt_winch_seen") or q.distance_to(MrtStation.WINCH) < 14.0):
				await _once("a2_tunnel.03", true)
			if !flag("a2_handle") and StoryKit.count(get_tree(), MrtStation.WINCH_HANDLE) > 0:
				m.set_flag("a2_handle", true)
				await _once("a2_tunnel.04", true)
			if flag("mrt_gate_cranking") and !flag("mrt_gate_open"):
				_once("a2_tunnel.05")
			if flag("mrt_gate_open"):
				m.set_flag("a2_handle", true)   # a gate opened before the story asked
				await _once("a2_tunnel.06", true)
			if q.x < MrtStation.WEST_END - 10.0 and q.y < MrtStation.PAVE - 3.0:
				await _once("a2_tunnel.07", true)
			if flag("anhe_exit_open"):
				await _once("a2_tunnel.08", true)
			_lin_catch_up(q)
		await get_tree().create_timer(0.5).timeout
	await _once("a2_tunnel.09", true)
	m.set_flag("a2_daan_done", true)
	if is_instance_valid(no9_area):
		no9_area.queue_free()


## Dr. Lin, with Zhen since the raid: follows through the tunnels.
func _lin_follow() -> void:
	var p := StoryKit.player(get_tree())
	if dr_lin == null or !is_instance_valid(dr_lin):
		var at := p.global_position + p.global_basis.z * 1.5 - Vector3(0, 0.9, 0) if p else Vector3.ZERO
		dr_lin = StoryKit.npc(region if region else self, "DrLin", "Dr. Lin", &"dr_lin_room", at, &"character.dr_lin")
	await get_tree().process_frame
	if is_instance_valid(dr_lin):
		dr_lin.set_mode(&"Follow")


## Left far behind (out of sight round a corner, or stuck at the gate): she catches up.
func _lin_catch_up(q: Vector3) -> void:
	if dr_lin == null or !is_instance_valid(dr_lin):
		return
	if dr_lin.global_position.distance_to(q) > 30.0:
		var map := dr_lin.get_world_3d().navigation_map
		var p := StoryKit.player(get_tree())
		var behind := q + (p.global_basis.z * 3.0 if p else Vector3(0, 0, 3.0))
		dr_lin.global_position = NavigationServer3D.map_get_closest_point(map, behind) + Vector3(0, 0.1, 0)
		dr_lin.set_mode(&"Follow")


## After the tunnels: Dr. Lin waits in No. 9's hall; once she has met Lulu, she stays at the studio.
func _place_lin() -> void:
	if !flag("a2_daan_done"):
		return
	if flag("a2_lin_given"):
		_doses_list()
	if flag("a2_lin_given") or (flag("a2_lin_sent") and flag("a2_lin_home")):   # handed to Penglai at dawn (stage 6), or gone to Keelung
		if dr_lin and is_instance_valid(dr_lin):
			dr_lin.queue_free()
		dr_lin = null
		return
	var spot := LIN_HALL
	if flag("a2_studio_done"):
		spot = _studio_floor(AnheLanes.STUDIO_COT + Vector3(0.9, 0.0, -1.7))
	if flag("a2_lin_home") and flag("a2_lin_protect") and _safehouse():
		spot = _safehouse().flat_point(3.4, 5.6)
	if dr_lin == null or !is_instance_valid(dr_lin):
		dr_lin = StoryKit.npc(region if region else self, "DrLin", "Dr. Lin", &"dr_lin_room", spot, &"character.dr_lin")
	elif dr_lin.global_position.distance_to(spot) > 1.5 and stage != "studio":
		dr_lin.set_mode(&"Wait")
		dr_lin.walk_to(spot)
#endregion


#region Stage 2: Lulu's studio
## A point on the studio's floor at [param p] (x, z).
static func _studio_floor(p: Vector3) -> Vector3:
	return Vector3(p.x, AnheLanes.walkup_levels(4)[3], p.z)


## Lulu, at her desk from the start of Act 2 (a story extra: she does not leave the studio).
func _place_lulu() -> void:
	if lulu and is_instance_valid(lulu):
		return
	var at := _studio_floor(Vector3(AnheLanes.STUDIO.end.x - 1.35, 0, AnheLanes.STUDIO_DESK_Z + 0.4))
	lulu = StoryKit.npc(region if region else self, "DJLulu", "DJ Lulu", &"dj_lulu_room", at, &"character.lulu")
	StoryKit.face(lulu, at + Vector3(1.0, 0, 0))
	var ot := ObjectiveTarget.new()   # WP-089 stage 3: the evidence goes to her
	ot.target_id = &"a4_lulu"
	lulu.add_child(ot)


## WP-089 stage 3 (D-156): all four pieces to Lulu's desk.
const BROADCAST_RANGE := 3.5


func _broadcast_watch() -> void:
	while is_inside_tree() and !flag("a4_evidence_lulu"):
		if Broadcast.has_all(get_tree()):
			Broadcast.begin(get_tree())
			var p := StoryKit.player(get_tree())
			if p and lulu and is_instance_valid(lulu) and p.global_position.distance_to(lulu.global_position) < BROADCAST_RANGE \
					and absf(p.global_position.y - lulu.global_position.y) < 1.5:
				Broadcast.deliver(get_tree(), lulu)
				return
		await get_tree().create_timer(0.5).timeout


func _studio() -> void:
	stage = "studio"
	var m := mm()
	if !m.is_active(MISSION_STUDIO) and !m.is_completed(MISSION_STUDIO):
		m.start(MISSION_STUDIO)
	if studio_area == null:
		studio_area = ObjectiveArea.new()
		studio_area.name = "StudioArea"
		studio_area.area_id = &"a2_studio"
		var st := AnheLanes.STUDIO
		studio_area.size = Vector3(st.size.x - 1.0, 3.0, st.size.y - 4.0)
		studio_area.position = _studio_floor(Vector3(st.get_center().x, 0, st.get_center().y - 1.0)) + Vector3(0, 1.5, 0)
		add_child(studio_area)
	if dr_lin and is_instance_valid(dr_lin):
		dr_lin.set_mode(&"Follow")   # she comes up with Zhen
	StoryKit.hint(get_tree(), "Lulu's studio: up No. 9's stair to the top floor.")
	while is_inside_tree() and !flag("a2_studio_in"):
		var p := StoryKit.player(get_tree())
		if p and studio_area.global_position.distance_to(p.global_position) < 6.0 and absf(p.global_position.y - studio_area.global_position.y) < 2.0:
			m.set_flag("a2_studio_in", true)
		if p:
			_lin_catch_up(p.global_position)
		await get_tree().create_timer(0.4).timeout
	stage = "meeting"
	var p := StoryKit.player(get_tree())
	if dr_lin and is_instance_valid(dr_lin) and p and dr_lin.global_position.distance_to(p.global_position) > 8.0:
		dr_lin.global_position = _studio_floor(Vector3(AnheLanes.STUDIO.position.x + 1.0, 0, (AnheLanes.STUDIO_DOOR.x + AnheLanes.STUDIO_DOOR.y) * 0.5)) + Vector3(0, 0.1, 0)   # just behind Zhen
	if lulu and is_instance_valid(lulu) and p:
		StoryKit.face(lulu, p.global_position)
	await _say(["a2_studio.01", "a2_studio.02", "a2_studio.03", "a2_studio.04", "a2_studio.05", "a2_studio.06", "a2_studio.07"])
	if dr_lin and is_instance_valid(dr_lin):
		dr_lin.set_mode(&"Wait")
		dr_lin.walk_to(_studio_floor(AnheLanes.STUDIO_COT + Vector3(0.9, 0.0, -1.7)))
	await _say(["a2_studio.10", "a2_studio.11"])
	await _say(["a2_studio.08", "a2_studio.09"])
	if !flag("a2_victor_called"):
		await _victor_calls()
	m.set_flag("a2_market_lead", true)
	m.set_flag("a2_studio_met", true)
	while is_inside_tree() and !m.is_completed(MISSION_STUDIO):
		await get_tree().create_timer(0.3).timeout
	m.set_flag("a2_studio_done", true)
	if is_instance_valid(studio_area):
		studio_area.queue_free()
	StoryKit.hint(get_tree(), "Lulu keeps the news. The Linjiang night market is across Xinyi Road, west of Keelung Road.")
#endregion


## WP-213: the red lamp on Lulu's desk: a man on the emergency band who knows Zhen's name, and says please.
func _victor_calls() -> void:
	var at := StoryKit.on_top(region, _studio_floor(Vector3(AnheLanes.STUDIO.end.x - 0.74, 0, AnheLanes.STUDIO_DESK_Z - 0.97)) + Vector3(0, 0.8, 0)) - Vector3(0, 0.16, 0)
	var box := StreetKit.single("lamp_call", Color.WHITE, -0.2)
	box.rotation.y = -PI * 0.5
	add_child(box)
	box.global_position = at
	var red := OmniLight3D.new()
	red.light_color = Color(1.0, 0.12, 0.08)
	red.omni_range = 2.6
	red.light_energy = 1.6
	box.add_child(red)
	red.position = Vector3(0, 0.12, 0.06)
	var blink := red.create_tween().set_loops()
	blink.tween_property(red, ^"light_energy", 0.25, 0.5)
	blink.tween_property(red, ^"light_energy", 1.6, 0.5)
	await _say([1.0, "a2_victor_call.01", 0.8, "phone_victor.01", "a2_victor_call.02", "phone_victor.02", func():
		blink.kill()
		red.light_energy = 0.0, 1.0, "a2_victor_call.03", "a2_victor_call.04", "a2_victor_call.05"])
	mm().set_flag("a2_victor_called", true)
	box.queue_free()
#endregion


#region Stage 3: the night market
## Act 1's Ah-Hui (her node belongs to Act1Director, which places her in the flat).
func _hui() -> Survivor:
	var a1 := get_tree().get_first_node_in_group(&"act1_director")
	var h = a1.get("ah_hui") if a1 else null
	return h as Survivor if h and is_instance_valid(h) else null


func _safehouse() -> Node:
	var xs := region.find_child("XinyiSouth", true, false) if region else null
	return xs.get("safehouse") if xs else null


func _market() -> void:
	stage = "market"
	var m := mm()
	if !m.is_active(MISSION_MARKET) and !m.is_completed(MISSION_MARKET):
		m.start(MISSION_MARKET)
	var market := region.find_child("NightMarket", true, false) as NightMarket if region else null
	if maya == null or !is_instance_valid(maya):
		maya = StoryKit.npc(market if market else self, "Maya", "Maya", &"maya", MAYA_CLINIC, &"character.maya")
		StoryKit.face(maya, MAYA_CLINIC + Vector3(0, 0, 1.0))
	if camp_area == null:
		camp_area = ObjectiveArea.new()
		camp_area.name = "CampArea"
		camp_area.area_id = &"a2_camp"
		camp_area.size = Vector3(30.0, 4.0, 16.0)
		camp_area.position = Vector3(-675.0, NightMarket.G + 2.0, -8.0)
		add_child(camp_area)
	if !flag("a2_maya_met"):
		StoryKit.hint(get_tree(), "The Linjiang night market: across Xinyi Road, west of Keelung Road. The camp is at its west end.")
		while is_inside_tree() and !_near(maya, 5.0):
			await get_tree().create_timer(0.4).timeout
		stage = "maya"
		StoryKit.face(maya, StoryKit.player(get_tree()).global_position)
		await _say(["a2_market.01", "a2_market.02", "a2_market.03", "a2_market.04", "a2_market.05", "a2_market.06"])
		m.set_flag("a2_maya_met", true)
	if !flag("a2_raid_won"):
		await _nightfall()
		stage = "night"
		var hui := _hui()
		if hui:
			hui.set_mode(&"Wait")
			hui.global_position = HUI_KITCHEN + Vector3(0, 0.1, 0)   # came over with supplies (Lulu's call)
			StoryKit.face(hui, HUI_KITCHEN + Vector3(0, 0, -1.0))
		await _once("a2_market.09", true)
		await _once("a2_market.10", true)
		stage = "raid"
		var raid := market.raid if market else null
		if raid:
			raid.start()
		await StoryKit.wait(get_tree(), 2.0)
		await _once("a2_market.11", true)
		var p := StoryKit.player(get_tree())
		var caster = p.get_node_or_null(^"PowerCaster") if p else null
		if caster and caster.has_method("unlock"):
			caster.unlock(&"tapioca_vortex")
		StoryKit.hint(get_tree(), "Tapioca Vortex: Auntie's pearls, spinning. Switch powers to use it. Hold the barricade!")
		while is_inside_tree() and raid and raid.state == &"running":
			await get_tree().create_timer(0.5).timeout
		m.set_flag("a2_raid_won", true)
	stage = "raid_won"
	if !flag("a2_maya_joined"):
		StoryKit.hint(get_tree(), "The camp held. Maya is in the clinic.")
		while is_inside_tree() and !_near(maya, 5.0):
			await get_tree().create_timer(0.4).timeout
		if !flag("a2_maya_knows"):   # WP-213: his bandage has come loose in the fight
			await _say(["a2_maya_bite.01", "a2_maya_bite.02", "a2_maya_bite.03", _unwind, 3.5, "a2_maya_bite.04", 1.0, "a2_maya_bite.05", "a2_maya_bite.06"])
			m.set_flag("a2_maya_knows", true)
		await _say(["a2_market.07", "a2_market.08", 0.6, "a2_bea.01", "a2_bea.02", "a2_bea.03", "a2_bea.04", 0.8, "a2_bea.05", "a2_bea.06"])
		m.set_flag("a2_bea_known", true)
		m.set_flag("a2_maya_joined", true)
	while is_inside_tree() and !m.is_completed(MISSION_MARKET):
		await get_tree().create_timer(0.3).timeout
	m.set_flag("a2_market_done", true)
	if is_instance_valid(camp_area):
		camp_area.queue_free()
	StoryKit.hint(get_tree(), "Maya will stay at the safehouse in Xinyi South with Ah-Hui. Lulu will have news.")


## She unwinds it, looks at what is under it, and her hands stop.
func _unwind() -> void:
	if maya and is_instance_valid(maya) and maya.humanoid:
		maya.humanoid.play_action(&"interact")


func _near(n: Node3D, r: float) -> bool:
	var p := StoryKit.player(get_tree())
	return p != null and n != null and is_instance_valid(n) and p.global_position.distance_to(n.global_position) < r


## Night over the market: a fade and a time skip if it is still day ("they come at night, when the lights
## go on").
func _nightfall() -> void:
	var lighting := region.get_node_or_null(^"Lighting") if region else null
	var now := float(lighting.get("time_of_day")) if lighting else NIGHT_HOUR
	if now >= 19.0 or now < 4.5:
		return
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "NightfallOverlay")
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 1.5)
	StoryKit.hint(get_tree(), "Night falls over Linjiang Street.")
	TimeSkip.skip(get_tree(), TimeSkip.hours_until(now, NIGHT_HOUR))
	await StoryKit.wait(get_tree(), 1.0)
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 1.5)
	cover.queue_free()


## After the market: Maya lives in the safehouse flat, and Ah-Hui is back in it.
func _place_maya() -> void:
	if !flag("a2_maya_joined"):
		return
	var sh := _safehouse()
	if sh == null:
		return
	var spot : Vector3 = sh.flat_point(2.62, 3.62)   # (she stood in the table until WP-213)
	if maya == null or !is_instance_valid(maya):
		maya = StoryKit.npc(region, "Maya", "Maya", &"maya", spot, &"character.maya")
	else:
		_home_unseen(maya, spot)
	var hui := _hui()
	if hui and hui.global_position.distance_to(sh.flat_point(0.95, 4.0)) > 3.0 and (flag("a2_hospital_done") or !flag("a2_market_done") or !mm().is_active(MISSION_HOSPITAL)):
		_home_unseen(hui, sh.flat_point(0.95, 4.0))
	if flag("a2_hospital_done") and flag("a2_jun_alive"):   # Jun lives with his mother now
		var h := region.find_child("XinyiHospital", true, false) if region else null
		var jn = h.get("jun") if h else null
		if jn == null or !is_instance_valid(jn):
			jn = StoryKit.npc(region, "Jun", "Jun", &"jun", sh.flat_point(0.72, 2.25), &"character.jun")   # (beside the kitchen's doorway, not in it)
			if h:
				h.set("jun", jn)
#endregion


## WP-213: [param n] goes home when Zhen cannot see it: at once if he is far off, or once he is.
func _home_unseen(n: Survivor, spot: Vector3) -> void:
	var from := stage
	while is_inside_tree() and is_instance_valid(n):
		var p := StoryKit.player(get_tree())
		if p == null or StorySequence.fast or p.global_position.distance_to(n.global_position) > 22.0 or n.global_position.distance_to(spot) < 3.0:
			break
		await get_tree().create_timer(0.7).timeout
		if stage != from and n.mode == &"Follow":
			return   # the story has her with him meanwhile
	if is_inside_tree() and is_instance_valid(n):
		n.global_position = spot + Vector3(0, 0.1, 0)
		n.set_mode(&"Wait")


#region Stage 4: Xinyi General
## WP-213: Lulu, wherever he is: the generator at Xinyi General runs dry tonight, and the doors in there have electric locks. Ah-Hui goes.
func _power_news() -> void:
	if flag("a2_power_heard"):
		return
	var m := mm()
	if !m.is_active(MISSION_HOSPITAL) and !m.is_completed(MISSION_HOSPITAL):
		m.start(MISSION_HOSPITAL)
	await StoryKit.wait(get_tree(), 4.0)
	await _say(["a2_power.01", "a2_power.02", "a2_power.03"])
	m.set_flag("a2_power_heard", true)


## The hospital's power, on the screen and on the radio, until Zhen is in radiology.
func _power_clock() -> void:
	_count_hours()
	var left := JUN_HOURS - float(mm().get_flag("a2_hosp_hours", 0.0))
	if left <= 0.0:
		MissionTracker.clock_text = ""
		if !flag("a2_power_out"):
			mm().set_flag("a2_power_out", true)
			if hospital:
				hospital.power_out()
			_once("a2_power.06")
		return
	MissionTracker.clock_text = "The hospital's power: %d h %02d m" % [int(left), int(fmod(left, 1.0) * 60.0)]
	MissionTracker.clock_urgent = left <= 1.0
	if left <= 1.0:
		_once("a2_power.05")
	elif left <= 5.0:
		_once("a2_power.04")


func _hospital() -> void:
	stage = "hospital"
	var m := mm()
	hospital = region.find_child("XinyiHospital", true, false) as XinyiHospital if region else null
	if !m.is_active(MISSION_HOSPITAL) and !m.is_completed(MISSION_HOSPITAL):
		m.start(MISSION_HOSPITAL)
	var hui := _hui()
	if !flag("a2_hosp_met") and hui:
		hui.set_mode(&"Wait")
		hui.global_position = HUI_HOSPITAL + Vector3(0, 0.1, 0)   # she went ahead
		StoryKit.face(hui, HUI_HOSPITAL + Vector3(0, 0, -1.0))
	if hospital:
		hospital.place_lift_panel(_lift_panel)
		if flag("a2_power_out"):
			hospital.power_out()
	if hospital_area == null:
		hospital_area = ObjectiveArea.new()
		hospital_area.name = "HospitalFront"
		hospital_area.area_id = &"a2_hospital_front"
		hospital_area.size = Vector3(14.0, 4.0, 10.0)
		hospital_area.position = HUI_HOSPITAL + Vector3(0, 2.0, 0)
		add_child(hospital_area)
	StoryKit.hint(get_tree(), "Xinyi General Hospital: south of Xinyi South. Ah-Hui is going to look for Jun.")
	if !flag("a2_hosp_met"):
		while is_inside_tree() and !(hui and _near(hui, 6.0)):
			_power_clock()
			await get_tree().create_timer(0.5).timeout
			hui = _hui()
		stage = "hospital_in"
		await _say(["a2_hospital.01", "a2_hospital.02", "a2_hospital.03"])
		m.set_flag("a2_hosp_met", true)
	if hui and !flag("a2_jun_found"):
		hui.set_mode(&"Follow")
	if flag("a2_jun_found") and flag("a2_jun_alive") and hospital and hospital.jun == null:   # a load after the reunion
		hospital.place_jun(true)
		hospital.open_xray()
	if !flag("a2_jun_found"):
		stage = "jun"
		var rad := hospital.get_node("HospitalRadiology") as Node3D if hospital else null
		while is_inside_tree() and !(rad and _near(rad, 7.0)):
			_power_clock()
			await get_tree().create_timer(0.5).timeout
		MissionTracker.clock_text = ""
		var alive := float(m.get_flag("a2_hosp_hours", 0.0)) < JUN_HOURS
		if hospital:
			hospital.place_jun(alive)
		var xr := hospital.get_node("HospitalXray") as Node3D if hospital else null
		if alive:
			while is_inside_tree() and !(xr and _near(xr, 4.0)):
				await get_tree().create_timer(0.4).timeout
			await _say(["a2_hospital.04"])
			hospital.open_xray()
			await _say(["a2_hospital.05", "a2_hospital.06", 0.6,   # WP-213: he holds the door for them, and the sleeve slides up
				"a2_arm.01", "a2_arm.02", "a2_arm.03", "a2_arm.04", "a2_arm.05", 1.0, "a2_arm.06", "a2_arm.07", 2.0, "a2_arm.08"])
			m.set_flag("a2_hui_knows", true)
			m.set_flag("a2_jun_alive", true)
		else:
			while is_inside_tree() and StoryKit.count(get_tree(), &"jun_badge") <= 0:
				await get_tree().create_timer(0.4).timeout
			await _say(["a2_hospital.07", "a2_hospital.08", 3.0,   # WP-213: she takes the badge, and does not let go of his hand
				"a2_arm.02", "a2_arm.03", "a2_arm.04", "a2_arm.05", 1.0, "a2_arm.06", "a2_arm.07", 2.0, "a2_arm.09"])
			m.set_flag("a2_hui_knows", true)
			m.set_flag("a2_jun_gone", true)
		m.set_flag("a2_jun_found", true)
		hui = _hui()
		if hui and xr:
			hui.set_mode(&"Wait")
			hui.walk_to(xr.global_position + Vector3(0.5, 0, 0.5))
		StoryKit.hint(get_tree(), "They will wait in the X-ray room. The trial ward is on 8F.")
	if !flag("a2_evidence_found_said"):
		stage = "records"
		while is_inside_tree() and !flag("a2_evidence_2"):
			await get_tree().create_timer(0.5).timeout
		await _say(["a2_hospital.09", "a2_hospital.10", "a2_hospital.11"])
		m.set_flag("a2_evidence_found_said", true)
	if !flag("a2_hospital_out"):
		stage = "penglai"
		_spawn_hospital_guards()
		StoryKit.hint(get_tree(), "Penglai Security is downstairs, come for the records. Get out of the building.")
		var out := hospital.B.grow(4.0) if hospital else Rect2()
		while is_inside_tree():
			var p := StoryKit.player(get_tree())
			if p and !out.has_point(Vector2(p.global_position.x, p.global_position.z)) and p.global_position.y < XinyiHospital.GF1 + 2.5:
				break
			await get_tree().create_timer(0.4).timeout
		m.set_flag("a2_hospital_out", true)
	while is_inside_tree() and !m.is_completed(MISSION_HOSPITAL):
		await get_tree().create_timer(0.3).timeout
	m.set_flag("a2_hospital_done", true)
	if is_instance_valid(hospital_area):
		hospital_area.queue_free()
	_home_from_hospital()
	StoryKit.hint(get_tree(), "Ah-Hui made it out the back%s. Evidence 2 is with you." % (" with Jun" if flag("a2_jun_alive") else ""))


## Game hours since the mission began (a time skip or a sleep counts in full).
func _count_hours() -> void:
	var lighting := region.get_node_or_null(^"Lighting") if region else null
	if lighting == null:
		return
	var now := float(lighting.get("time_of_day"))
	if _last_hour >= 0.0:
		var d := fposmod(now - _last_hour, 24.0)
		if d > 0.0 and d < 23.9:
			mm().set_flag("a2_hosp_hours", float(mm().get_flag("a2_hosp_hours", 0.0)) + d)
	_last_hour = now


## The panel by the lifts on 1F: one, two, three, five.
func _lift_panel(pic) -> void:
	if flag("a2_jun_found") and !flag("a2_jun_gone") and !flag("a2_lift_seen") and (sequence == null or !is_instance_valid(sequence)):
		mm().set_flag("a2_lift_seen", true)
		_say(["a2_lift.01"], false)
	elif pic and pic.has_method("send_hint"):
		pic.send_hint(null, "The lift is dead. The buttons: 1, 2, 3, 5, 6, 7, 8, 9.")


## Penglai Security's team on 1F, come for the records (WP-144): three guards, the lobby and the ER side.
func _spawn_hospital_guards() -> void:
	if !hospital_guards.is_empty():
		return
	for i in HOSPITAL_GUARDS.size():
		var g := (load("res://game/characters/penglai/penglai_guard.tscn") as PackedScene).instantiate() as PenglaiGuard
		g.name = "PenglaiGuard%d" % i
		g.post_facing = Vector3(0, 0, 1)
		if i == 0:
			g.patrol = PackedVector3Array([HOSPITAL_GUARDS[0], HOSPITAL_GUARDS[0] + Vector3(0, 0, 4.0)])
		(hospital if hospital else region).add_child(g)
		g.global_position = HOSPITAL_GUARDS[i]
		hospital_guards.append(g)


## After the hospital: Ah-Hui (and Jun) home in the safehouse flat; the guards stay where they are.
func _home_from_hospital() -> void:
	var sh := _safehouse()
	var hui := _hui()
	if sh and hui:
		hui.set_mode(&"Wait")
		hui.global_position = sh.flat_point(0.95, 4.0) + Vector3(0, 0.1, 0)
	var jun_n = hospital.get("jun") if hospital else null
	if sh and jun_n and is_instance_valid(jun_n):
		jun_n.set_mode(&"Wait")
		jun_n.global_position = sh.flat_point(1.6, 2.4) + Vector3(0, 0.1, 0)
#endregion


#region Stage 5: the Nangang lab
func _lab() -> void:
	stage = "lab_lead"
	var m := mm()
	lab = region.get("lab") as NangangLab if region else null
	if !m.is_active(MISSION_LAB) and !m.is_completed(MISSION_LAB):
		m.start(MISSION_LAB)
	if !flag("a2_lab_lead"):
		StoryKit.hint(get_tree(), "Lulu has news. Back to her studio in the Anhe lanes.")
		var at := _studio_floor(Vector3(AnheLanes.STUDIO.get_center().x, 0, AnheLanes.STUDIO.get_center().y - 1.0))
		while is_inside_tree():
			var p := StoryKit.player(get_tree())
			if p and Vector2(p.global_position.x - at.x, p.global_position.z - at.z).length() < 5.0 and absf(p.global_position.y - 1.0 - at.y) < 1.5:
				break
			await get_tree().create_timer(0.4).timeout
		var p := StoryKit.player(get_tree())
		for n in [lulu, dr_lin]:
			if n and is_instance_valid(n) and p:
				StoryKit.face(n, p.global_position)
		await _say(["a2_lab_lead.01", "a2_lab_lead.02", "a2_lab_lead.03", "a2_lab_lead.04", "a2_lab_lead.05"])
		m.set_flag("a2_lab_lead", true)
	if !flag("a2_lab_in"):
		stage = "lab_road"
		StoryKit.hint(get_tree(), "Penglai's Nangang lab: east of Songren Road, between Songshou and Xinyi Roads. Quietly: the breach in the north wall. Or the garbage truck at the end of Lane A: a can of petrol, and through the main gate.")
		_truck()
		while is_inside_tree():
			var q := _player_xz()
			if NangangLab.AREA.grow(35.0).has_point(q) and !flag("a2_lab_ko_hello"):
				m.set_flag("a2_lab_ko_hello", true)
				await _say(["a2_lab.01", 1.5, "a2_lab_ko.01", "a2_lab_ko.02", "a2_lab_ko.03"])
			if NangangLab.AREA.has_point(_player_xz()):
				break
			await get_tree().create_timer(0.4).timeout
		m.set_flag("a2_lab_in", true)
		if !flag("a2_truck_used") and !flag("a2_truck_started"):
			m.set_flag("a2_lab_quiet", true)
	stage = "lab_in"
	var laptop : Node3D = lab.props[1] if lab and lab.props.size() > 1 else null
	while is_inside_tree() and !(flag("a2_lab_said_schedule") and flag("a2_lab_said_victor") and flag("a2_lab_said_pb7c")):
		if flag("a2_evidence_3") and !flag("a2_lab_said_schedule"):
			m.set_flag("a2_lab_said_schedule", true)
			await _say(["a2_lab.02", 2.0, "a2_lab_ko.04"])
		elif flag("a2_victor_seen") and !flag("a2_lab_said_victor"):
			m.set_flag("a2_lab_said_victor", true)
			await _say(["a2_lab.03", "a2_lab.04", "a2_lab.05"], true, {&"victor_tsai": laptop} if laptop else {})
		elif flag("a2_pb7c_seen") and !flag("a2_lab_said_pb7c"):
			m.set_flag("a2_lab_said_pb7c", true)
			await _say(["a2_doses.01", "a2_doses.02", 0.8, "a2_doses.03", 1.6, "a2_doses.04", 0.8, "a2_lab.06", "a2_lab.07", "a2_lab.08"])   # WP-213: batch fourteen
			m.set_flag("a2_batch14_seen", true)
		await get_tree().create_timer(0.4).timeout
	if !flag("a2_lab_out"):
		stage = "lab_escape"
		if !flag("a2_lab_said_escape"):
			m.set_flag("a2_lab_said_escape", true)
			_alert_lab()
			await _say(["a2_lab_ko.05"])
		StoryKit.hint(get_tree(), "Every guard in the compound is coming. Get out: the dock gate on Xinyi Road is closest.")
		while is_inside_tree() and NangangLab.AREA.grow(2.0).has_point(_player_xz()):
			await get_tree().create_timer(0.4).timeout
		m.set_flag("a2_lab_out", true)
	while is_inside_tree() and !m.is_completed(MISSION_LAB):
		await get_tree().create_timer(0.3).timeout
	m.set_flag("a2_lab_done", true)
	StoryKit.hint(get_tree(), "Evidence 3 is with you. Lulu and Dr. Lin are waiting at the studio.")


## WP-213: evening collection. The truck that has stood at the end of Lane A since the first night, if Zhen wants to go in by the front.
func _truck() -> void:
	if truck_run and is_instance_valid(truck_run):
		return
	truck_run = TruckRun.new()
	truck_run.director = self
	truck_run.region = region
	add_child(truck_run)


func _player_xz() -> Vector2:
	var p := StoryKit.player(get_tree())
	return Vector2(p.global_position.x, p.global_position.z) if p else Vector2(1e6, 1e6)


## "All teams": every guard still standing in the lab hunts Zhen, past the compound's walls.
func _alert_lab() -> void:
	var p := StoryKit.player(get_tree())
	if lab == null or p == null:
		return
	for g in lab.guards:
		if is_instance_valid(g) and !g.is_dead:
			g.provoked = true
			g.alert_to(p.global_position, p)
#endregion


#region Stage 6: Dr. Lin's fate, the end of Act 2
func _lin_fate() -> void:
	stage = "lin_lead"
	var m := mm()
	if !m.is_active(MISSION_LIN) and !m.is_completed(MISSION_LIN):
		m.start(MISSION_LIN)
	if !flag("a2_lin_call"):
		StoryKit.hint(get_tree(), "Lulu: someone on the emergency band is asking for you by name. Back to the studio.")
		await _wait_studio()
		_face_studio()
		await _say(["a2_lin_lead.01", "a2_lin_lead.02", 1.0, "a2_lin_choice.01", "a2_lin_choice.02", 1.0, "a2_lin_choice.03"])
		m.set_flag("a2_lin_call", true)
	if !flag("a2_lin_decided"):
		stage = "lin_choice"
		var pick := ""
		while is_inside_tree() and pick == "":
			pick = await _ask_ko()
			if pick == "":
				StoryKit.hint(get_tree(), "Commander Ko is waiting for an answer.")
				await get_tree().create_timer(2.0).timeout
		m.set_flag("a2_lin_" + {"protect": "protect", "witness": "witness", "give_up": "given"}[pick], true)
		m.set_flag("a2_lin_choice", true)
		await _say(["a2_lin_choice." + pick, 1.0, "a2_lin_choice.%s_reply" % pick])
		match pick:
			"protect":
				await _say(["a2_lin_after.protect_1"])
			"witness":
				await _say(["a2_lin_after.witness_1", "a2_lin_after.witness_2", 1.0,
					"a2_lin_leaves.01", "a2_lin_leaves.02", "a2_lin_leaves.03", 1.0, "a2_lin_leaves.04"])   # WP-213: a car at four
				m.set_flag("a2_lin_sent", true)
			"give_up":
				await _say(["a2_lin_after.give_up_1"])
				await _handover()
		m.set_flag("a2_lin_decided", true)
	if !flag("a2_lin_home"):
		stage = "lin_home"
		if flag("a2_lin_protect"):
			StoryKit.hint(get_tree(), "Take Dr. Lin home to the safehouse. Penglai knows where it is.")
			_place_squad()
			if dr_lin and is_instance_valid(dr_lin):
				dr_lin.set_mode(&"Follow")
		else:
			StoryKit.hint(get_tree(), "Home to the safehouse.")
		while is_inside_tree() and !_home():
			if flag("a2_lin_protect"):
				var p := StoryKit.player(get_tree())
				if p:
					_lin_catch_up(p.global_position)
			await get_tree().create_timer(0.5).timeout
		m.set_flag("a2_lin_home", true)
		if flag("a2_lin_sent"):
			_place_lin()   # the car came at four
		await _homecoming()
	if !flag("a2_bridges_heard"):
		stage = "lin_radio"
		await _night_broadcast()
		m.set_flag("a2_bridges_heard", true)
	if !flag("a2_kao_asked"):
		await _ask_kao()
	while is_inside_tree() and !m.is_completed(MISSION_LIN):
		await get_tree().create_timer(0.3).timeout
	await _end_act()
	m.set_flag("a2_done", true)


func _wait_studio() -> void:
	var at := _studio_floor(Vector3(AnheLanes.STUDIO.get_center().x, 0, AnheLanes.STUDIO.get_center().y - 1.0))
	while is_inside_tree():
		var p := StoryKit.player(get_tree())
		if p and Vector2(p.global_position.x - at.x, p.global_position.z - at.z).length() < 5.0 and absf(p.global_position.y - 1.0 - at.y) < 1.5:
			return
		await get_tree().create_timer(0.4).timeout


func _face_studio() -> void:
	var p := StoryKit.player(get_tree())
	for n in [lulu, dr_lin]:
		if n and is_instance_valid(n) and p:
			StoryKit.face(n, p.global_position)


## Ko's offer on screen, Zhen's three answers. Returns "protect", "witness", "give_up", or "" if the box was
## closed without an answer.
func _ask_ko() -> String:
	var def := DialogueDefinition.new()
	def.id = &"a2_lin_offer"
	def.speaker = "Commander Ko"
	var offer := DialogueNode.new()
	offer.id = &"start"
	offer.text = "Give us Doctor Lin, and we forget your safehouse exists. Your auntie, your old man. Everyone sleeps easy."
	for c in [["protect", "Protect her: \"She stays with us. Come and get her.\""],
			["witness", "Make her a witness: \"Lulu knows someone in the coast guard. You're going to tell them everything, Doctor.\""],
			["give_up", "Give her up: \"Where do you want her?\""]]:
		var ch := DialogueChoice.new()
		ch.text = c[1]
		ch.next = StringName(c[0])
		offer.choices.append(ch)
		var n := DialogueNode.new()
		n.id = StringName(c[0])
		def.nodes.append(n)
	def.nodes.append(offer)
	choice_box = DialogueBox.open(def, self, null)
	var picked := [""]
	choice_box.dialogue.node_entered.connect(func(n: DialogueNode):
		if n.id != &"start":
			picked[0] = String(n.id)
			choice_box.dialogue.end.call_deferred())
	await choice_box.closed
	choice_box = null
	return picked[0]


## Give up: dawn at the MRT exit; Penglai takes her.
func _handover() -> void:
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "HandoverOverlay")
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 2.0)
	var card := StoryKit.card(get_tree(), "Dawn", "The MRT exit on Songren Road. A white van with no markings. Dr. Lin gets in without being asked, and does not look back.")
	var lighting := region.get_node_or_null(^"Lighting") if region else null
	if lighting:
		TimeSkip.skip(get_tree(), TimeSkip.hours_until(float(lighting.get("time_of_day")), 6.0))
	if dr_lin and is_instance_valid(dr_lin):
		dr_lin.queue_free()
	dr_lin = null
	await StoryKit.wait(get_tree(), 5.0)
	card.queue_free()
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 2.0)
	cover.queue_free()


## Protect: Penglai's squad waits in Lane A, by the safehouse (not one this game has killed).
func _place_squad() -> void:
	for sq in SQUAD:
		if PenglaiGuard.is_dead_saved(get_tree(), sq[0]):
			continue
		var g := (load("res://game/characters/penglai/penglai_guard.tscn") as PackedScene).instantiate() as PenglaiGuard
		g.name = "Squad_" + String(sq[0]).get_file()
		g.save_id = sq[0]
		g.provoked = true   # they came for Zhen: no ground to keep to
		g.post_facing = Vector3(0, 0, -1)
		region.add_child(g)
		g.global_position = sq[1]
		squad.append(g)


func _home() -> bool:
	var sh := _safehouse()
	var p := StoryKit.player(get_tree())
	if sh == null or p == null:
		return false
	return sh.flat_rect().has_point(Vector2(p.global_position.x, p.global_position.z)) and absf(p.global_position.y - 1.0 - sh.level(SafehouseInterior.STOREY)) < 1.5


func _homecoming() -> void:
	var sh := _safehouse()
	var p := StoryKit.player(get_tree())
	if flag("a2_lin_protect"):
		if dr_lin and is_instance_valid(dr_lin) and sh:
			if p:
				_lin_catch_up(p.global_position)   # left behind on the way: she comes in after him
			dr_lin.set_mode(&"Wait")
			dr_lin.walk_to(sh.flat_point(3.4, 5.6))
		if maya and is_instance_valid(maya) and p:
			StoryKit.face(maya, p.global_position)
		await _say(["a2_lin_after.protect_2"])
	elif flag("a2_lin_given"):
		await _say(["a2_lin_after.give_up_2"])   # she does not look at him


## Night at the safehouse: Midnight Taipei, the bridges close.
func _night_broadcast() -> void:
	var lighting := region.get_node_or_null(^"Lighting") if region else null
	var now := float(lighting.get("time_of_day")) if lighting else ACT_END_HOUR
	if now > 4.5 and now < ACT_END_HOUR - 0.5:
		var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "NightOverlay")
		await StoryKit.fade(cover, Color(0, 0, 0, 1), 1.5)
		StoryKit.hint(get_tree(), "Night. The radio in the flat.")
		TimeSkip.skip(get_tree(), TimeSkip.hours_until(now, ACT_END_HOUR))
		await StoryKit.wait(get_tree(), 1.0)
		await StoryKit.fade(cover, Color(0, 0, 0, 0), 1.5)
		cover.queue_free()
	await _say(["a2_bridges.01", "a2_bridges.02", 1.5, "a2_bridges.03"])


## WP-213: down in the hall, on the way out. Whether Uncle Kao can leave his building is decided by Old Lu's Post.
func _ask_kao() -> void:
	stage = "lin_kao"
	var m := mm()
	var a1 := get_tree().get_first_node_in_group(&"act1_director")
	var kao : Survivor = a1.get("kao") if a1 else null
	if kao and is_instance_valid(kao):
		StoryKit.hint(get_tree(), "Tell Uncle Kao. He's in the lobby.")
		while is_inside_tree() and is_instance_valid(kao) and !(_near(kao, 6.0) and absf(StoryKit.player(get_tree()).global_position.y - 1.0 - kao.global_position.y) < 1.6):
			await get_tree().create_timer(0.4).timeout
		var sp := {&"uncle_kao": kao}
		if flag("side_lu_done"):
			await _say(["a2_kao.01", 1.5, "a2_bridges.04", "a2_kao.02"], true, sp)
			m.set_flag("a2_kao_left", true)
		else:
			await _say(["a2_kao.01", 1.2, "a2_kao.03"], true, sp)
			m.set_flag("a2_kao_stayed", true)
	m.set_flag("a2_kao_asked", true)


## WP-213: given up, she left him a list: every dose, every day, up to New Year. By her camp bed at the studio, and (if he does not go back there) on
## the table at home.
func _doses_list() -> void:
	if flag("a2_lin_list_read") or !lists.is_empty():
		return
	var spots := [StoryKit.on_top(region, _studio_floor(AnheLanes.STUDIO_COT) + Vector3(-0.3, 0.45, 0.0))]
	if _safehouse():
		spots.append(StoryKit.on_top(region, _safehouse().flat_point(1.95, 4.98, 0.78)))
	for i in spots.size():
		var q := StoryKit.prop(region if region else self, "DosesList%d" % i, spots[i] - Vector3(0, 0.1, 0), "A list, in her handwriting", &"a2_lin_list", _read_list, "list_squared", Vector3(0.26, 0.10, 0.32), 0.3)
		lists.append(q)


func _read_list(_pic) -> void:
	if flag("a2_lin_list_read") or (sequence and is_instance_valid(sequence)):
		return
	mm().set_flag("a2_lin_list_read", true)
	for q in lists:
		if is_instance_valid(q):
			q.remove_from_group("interactable")
			q.collision_layer = 0
	await _say(["a2_lin_list.01", 1.2, "a2_lin_list.02"])


func _end_act() -> void:
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "ActEndOverlay")
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 2.0)
	end_card = StoryKit.card(get_tree(), "End of Act 2", "The bridges close at dawn. Act 3: across the river, New Taipei.")
	await StoryKit.wait(get_tree(), 6.0)
	for g in squad:
		if is_instance_valid(g) and !g.is_dead:
			g.queue_free()
	squad.clear()
	end_card.queue_free()
	end_card = null
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 2.0)
	cover.queue_free()
#endregion

