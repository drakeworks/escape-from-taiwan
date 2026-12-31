class_name Discoveries
extends RefCounted
## WP-070 (D-189): what Zhen finds to read and hear: notes and documents, abandoned phones, his mother's voice
## messages, the evidence, the radio. Each entry is found once; the journal (JournalPanel) keeps them.
## - **Found** is a MissionManager flag "found/<id>" (saved with the missions; nothing else to save).
## - **Props** ([constant ENTRIES] with "region" and "anchor"): placed by DiscoveryPlacer when the region loads,
##   near an anchor: "safehouse" (the region's SafeZone), "node:<name>" (a named node, such as the safehouse's
##   StreetDoor), "store" (a store's sales floor), "exit" or "exit:<to>" (a road out). Reading one shows it (ReadingCard), adds it to the journal, and may start a mission ("starts").
## - **By the story** (entries with "known_by"): known as soon as that flag is set, no prop (the mother's six voice
##   messages, the evidence). [method refresh] adds them. A voiced entry ("voice", WP-094) is played when it arrives
##   and when chosen in the journal.
## The radio is RadioSchedule; what was heard there is in the journal too.

const FLAG := "found/"
const KINDS := [&"note", &"phone", &"voice", &"evidence"]
const KIND_NAMES := {&"note": "Notes and documents", &"phone": "Phones", &"voice": "Voice messages", &"evidence": "Evidence"}

const ENTRIES := {
	# Taipei.
	&"n_stairwell": {"kind": &"note", "region": &"taipei", "anchor": "node:StreetDoor", "title": "A note on a stairwell door",
		"text": "Mrs. Chou, 3F: gone to my daughter's in Banqiao. The cat is fed until Friday. If you are reading this and you are healthy, the water in the tank on the roof is clean. If you are not healthy, please go away."},
	&"n_clinic_flyer": {"kind": &"note", "region": &"taipei", "anchor": "store", "title": "A flyer by the till", "starts": &"board_medicine",
		"text": "LANE B, NO. 14, 2F. Old Mr. Lai's back is bad and the clinic is shut. Painkillers, any kind, two packs. We can pay in rice. Knock three times. Please."},
	&"p_rider": {"kind": &"phone", "region": &"taipei", "anchor": "on:RiderPhone", "title": "A delivery rider's phone",
		"text": "ORDER 2291. One congee, no scallions. Your rider is 2 minutes away. Last messages, Thursday, 18:42. DISPATCH: All riders return to hub. HIM: There are people here with nothing in the house. A few more doors. DISPATCH: No network. MA: Where are you? MA: Answer me. HIM (unsent): Ma, the road is full of them. One more. Two minutes."},
	# New Taipei.
	&"n_memo_collection": {"kind": &"note", "region": &"new_taipei", "anchor": "exit", "title": "A Penglai Security memo",
		"text": "PENGLAI SECURITY, INTERNAL. Collection teams: care homes and hospital wards first, then shelters. Subjects to be logged by age and blood type. Families are to be told the patients were moved for screening. Do not discuss PB-7 on open channels."},
	&"p_student": {"kind": &"phone", "region": &"new_taipei", "anchor": "exit:taipei", "title": "A student's phone",
		"text": "Group chat, 'Yonghe High, third years'. JIAYI 3-1: Anyone still at school? The gate is chained. ACHENG 3-2: We are. All of us. Mr. Peng chained it. JIAYI 3-1: My grandma went to the temple. The aunties there have knives and fireworks lol. JIAYI 3-1: Not lol. They're keeping bowls for you. ACHENG 3-2: Coming. When he's finished the register."},
	# Tamsui.
	&"n_tide_table": {"kind": &"note", "region": &"tamsui", "anchor": "exit", "title": "A fisherman's tide table",
		"text": "Pencilled on a tide table: if you want a boat, there is only Captain Chen. The Golden Harvest is on the beach past the wharf, and he won't leave her. He wants diesel. He sings at night; don't be frightened. He never gets to the end of it, and nobody asks him why. Stay off the pier: the pier is theirs now."},
	# Keelung.
	&"n_memo_manifest": {"kind": &"note", "region": &"keelung", "anchor": "exit", "title": "A torn manifest",
		"text": "PENGLAI SECURITY / PORT OF KEELUNG. Berth 6, outbound. Passengers: 40 (paid, verified). Cargo: cold chain, 12 units, PB-7 series, do not open. Released by: V. Tsai. Someone has written across it in red: 'They're shipping the cure, not the people.'"},
	&"p_docker": {"kind": &"phone", "region": &"keelung", "anchor": "exit:taipei", "title": "A dock worker's phone",
		"text": "Voicemail, 03:10. \"Ah-Kuan, it's me. The Authority shut the gates. Fei says we hold the warehouses and trade, no shooting. If you get this, bring tins, not money. Money is paper now.\""},
	# Songshan.
	&"n_fuel_log": {"kind": &"note", "region": &"songshan", "anchor": "exit", "title": "A ground crew's fuel log",
		"text": "Last departure 19:05 Thursday, then the tower went quiet. Fuel farm: power's off, but the hand pump still fills a drum. The flight school's trainer is airworthy except the magneto; spares are in the hangar's parts cage, and the padlock key went home with Lee. Use a crowbar."},
	# The story (no prop).
	# Zhen's mother's voice messages (WP-094: the voice script's phone_mum lines; their words come from it).
	&"v_mum_1": {"kind": &"voice", "known_by": "a1_fever_done", "title": "Mom: \"Call me back\"", "voice": "phone_mum.01"},
	&"v_mum_2": {"kind": &"voice", "known_by": "a1_tower_done", "title": "Mom: \"Get off the island\"", "voice": "phone_mum.02"},
	&"v_mum_3": {"kind": &"voice", "known_by": "a2_studio_done", "title": "Mom: \"Just answer once\"", "voice": "phone_mum.03"},
	&"v_mum_4": {"kind": &"voice", "known_by": "a3_fei_met", "title": "Mom: \"Are you going?\"", "voice": "phone_mum.04"},
	&"v_mum_5": {"kind": &"voice", "known_by": "a3_night_held", "title": "Mom: \"Your room\"", "voice": "phone_mum.05"},
	&"v_mum_6": {"kind": &"voice", "known_by": "a4_last_night_started", "title": "Mom: \"Your grandpa\"", "voice": "phone_mum.06"},
	# Calls that did not get through and left a message (WP-211: the voice script's phone_victor and phone_lin).
	&"v_victor_1": {"kind": &"voice", "known_by": "a2_market_done", "title": "Victor Tsai: \"You don't know me\"", "voice": "phone_victor.01"},
	&"v_victor_2": {"kind": &"voice", "known_by": "a2_lab_done", "title": "Victor Tsai: \"A brilliant woman\"", "voice": "phone_victor.02"},
	&"v_victor_3": {"kind": &"voice", "known_by": "a3_crossed", "title": "Victor Tsai: \"Everyone has a price\"", "voice": "phone_victor.03"},
	&"v_lin_1": {"kind": &"voice", "known_by": "calls/lin_fever", "title": "Dr. Lin: \"How's the fever?\"", "voice": "phone_lin.01"},
	&"v_lin_2": {"kind": &"voice", "known_by": "calls/lin_late", "title": "Dr. Lin: \"Past the safe point\"", "voice": "phone_lin.02"},
	&"v_lin_3": {"kind": &"voice", "known_by": "a2_hospital_done", "title": "Dr. Lin: \"I wanted to fix hearts\"", "voice": "phone_lin.03"},
	&"e_payoff": {"kind": &"evidence", "known_by": "a1_evidence_1", "title": "The payoff (33F)",
		"text": "Ten million NT dollars to a family in Nangang \"for their understanding\", fourteen months before the outbreak: the first victim, a technician at Penglai's lab. Signed on the 33rd floor of Taipei 101."},
	&"e_care_home": {"kind": &"evidence", "known_by": "a2_evidence_2", "title": "The care-home report (Xinyi General)",
		"text": "A care home in Wanhua, five months before the outbreak: a patient on the PB-7 trial attacked a nurse. Stamped \"do not file\". The trial went on."},
	&"e_schedule": {"kind": &"evidence", "known_by": "a2_evidence_3", "title": "The trial schedule (the Nangang lab)",
		"text": "The schedule of the PB-7 trial from the Nangang lab, signed off after both incidents. They knew, and they went ahead."},
	&"e_orders": {"kind": &"evidence", "known_by": "a4_evidence_4", "title": "Victor's orders (the last night)",
		"text": "Victor Tsai's own orders for the last night: the ship, the cargo, and who is to be left on the quay."},
	&"n_guard_note": {"kind": &"note", "known_by": "t101_note_read", "title": "A guard's note (Taipei 101 lobby)",
		"text": "In a guard's hand: \"Old Kao. If it's you who finds this: the radio is on 89, the generator is in B2. Don't stand about in the lobby, you make it look untidy. I'm still on duty. Lu.\""},
	&"n_lu_book": {"kind": &"note", "known_by": "side_lu_found", "title": "The guards' logbook (Taipei 101, B2)",
		"text": "Thirty years of \"nothing to report\", and then four days of everything. The last page: \"All floors locked. One guard inside. Handover: nobody to hand over to.\" In the envelope, an army paper: \"BRIDGE POST: WITHDRAW AT ONCE. Received 21:40, first night.\" Under it, in newer ink: \"You were so proud, Kao. By the second day I couldn't tell you.\""},
}


static func _mm(tree: SceneTree) -> Node:
	return tree.root.get_node_or_null(^"MissionManager") if tree else null


## An entry; a voiced one (WP-094) takes its text from the voice script's subtitle.
static func entry(id: StringName) -> Dictionary:
	var e : Dictionary = ENTRIES.get(id, {})
	if e.has("voice") and !e.has("text"):
		e = e.duplicate()
		e["text"] = String(VoiceLibrary.line(e.voice).get("subtitle", ""))
	return e


static func is_found(tree: SceneTree, id: StringName) -> bool:
	var mm := _mm(tree)
	return mm != null and bool(mm.get_flag(FLAG + String(id), false))


## Marks [param id] found (once): the journal has it; a mission it starts is offered. Returns true the first time.
static func find(tree: SceneTree, id: StringName) -> bool:
	var mm := _mm(tree)
	var e := entry(id)
	if mm == null or e.is_empty() or is_found(tree, id):
		return false
	mm.set_flag(FLAG + String(id), true)
	var m : StringName = e.get("starts", &"")
	if m != &"" and mm.status(m) == mm.Status.AVAILABLE:
		mm.start(m)
	return true


## Adds the entries the story has made known (their flags set).
static func refresh(tree: SceneTree) -> Array[StringName]:
	var mm := _mm(tree)
	var added : Array[StringName] = []
	if mm == null:
		return added
	for id in ENTRIES:
		var by : String = ENTRIES[id].get("known_by", "")
		if by != "" and bool(mm.get_flag(by, false)) and find(tree, id):
			added.append(id)
	return added


## The found entries of [param kind], in the catalogue's order.
static func found(tree: SceneTree, kind: StringName) -> Array[StringName]:
	var out : Array[StringName] = []
	for id in ENTRIES:
		if ENTRIES[id].kind == kind and is_found(tree, id):
			out.append(id)
	return out


## The entries with a prop in [param region].
static func props_in(region: StringName) -> Array[StringName]:
	var out : Array[StringName] = []
	for id in ENTRIES:
		if ENTRIES[id].get("region", &"") == region:
			out.append(id)
	return out
