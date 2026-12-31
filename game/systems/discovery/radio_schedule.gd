class_name RadioSchedule
extends RefCounted
## WP-070 (D-189): the radio by frequency and time. Zhen's phone has an FM tuner (the bible: the radio carries the
## news, rumours and survivor messages, section 10); what is on air depends on the hour and on the story.
## - **Channels** ([constant CHANNELS]): the emergency service (FM 91.3, 06:00-22:00, from the first day) and DJ Lulu's
##   Midnight Taipei (FM 103.7, 22:00-03:00, once she has answered on 89F: a1_radio_done).
## - **Segments** unlock by story flags ("" = always). A segment is heard when the journal shows it on air (heard
##   flag "heard/<id>"); the director tells Zhen once when something new is on.
## - **Heard aloud (WP-094, D-192):** Lulu's ten voiced segments, the voiced bulletin, the attention tone before the
##   emergency service, and Midnight Taipei's song; the journal plays them (JournalPanel).

const HEARD := "heard/"

## A segment's "voice" is a line of the voice script (its text and subtitle come from there, VoiceLibrary); "song"
## plays Midnight Taipei's song after it (WP-094). "mode": "latest" plays the newest segment whose flag is set (the
## emergency service's bulletins replace each other); "in_order" plays the first one not heard yet, so a show is
## heard from its start (Midnight Taipei), and once all are heard, the newest again. "until": not played for the first time once one of these flags is
## set (another has taken its place); "sets": the flag that hearing it sets.
const CHANNELS := [
	{"id": &"emergency", "name": "FM 91.3 · Emergency Broadcast", "hours": "6-22", "needs": "", "mode": "latest", "tone": true, "segments": [
		{"id": &"r_em_1", "after": "", "title": "Lock your doors", "voice": "kiosk.emergency_2"},
		{"id": &"r_em_2", "after": "a1_tower_done", "title": "Evacuations suspended",
			"text": "Evacuations from Songshan Airport are suspended. Outbreaks are now reported in Taichung, Kaohsiung and Hualien. Do not travel south. Screening points at City Hall and Banqiao station remain open."},
		{"id": &"r_em_3", "after": "a2_done", "title": "Screening points closed",
			"text": "All screening points are closed. The Port of Keelung is under private security; civilians approaching the gates will be turned away. This message repeats every fifteen minutes."},
		{"id": &"r_em_4", "after": "a4_last_night_started", "title": "A recorded message",
			"text": "…repeat, stay indoors. This is a recorded message. This is a recorded message. This is a rec— (the carrier holds, then a long tone)"},
	]},
	{"id": &"midnight", "name": "FM 103.7 · Midnight Taipei", "hours": "22-3", "needs": "a1_radio_done", "mode": "in_order", "segments": [
		{"id": &"radio.01", "after": "a1_radio_done", "title": "On a generator and instant coffee", "voice": "radio.01"},
		{"id": &"radio.03", "after": "a1_radio_done", "title": "No karaoke, Taipei", "voice": "radio.03"},
		{"id": &"radio.02", "after": "a1_tower_done", "until": "side_rice_open|side_rice_closed", "title": "Grandma Lin's message", "voice": "radio.02"},
		{"id": &"radio.04", "after": "a1_tower_done", "title": "The water report", "voice": "radio.04"},
		{"id": &"radio.06", "after": "a2_studio_done", "title": "A song for the convenience stores", "voice": "radio.06", "song": true},
		{"id": &"radio.05", "after": "a2_studio_done", "title": "The rumour mill", "voice": "radio.05"},
		# WP-215: what Zhen has done, and the weather.
		{"id": &"radio_market.01", "after": "a2_market_done", "title": "Half sugar, less ice", "voice": "radio_market.01"},
		{"id": &"radio_bea.01", "after": "a2_lab_lead", "title": "For Bea", "voice": "radio_bea.01"},
		{"id": &"radio_tune.01", "after": "a2_studio_done", "title": "Which song", "voice": "radio_tune.01"},
		{"id": &"radio_truck.01", "after": "a2_truck_used", "title": "Evening collection", "voice": "radio_truck.01"},
		{"id": &"side_cat.14", "after": "side_cat_done", "title": "The General", "voice": "side_cat.14"},
		{"id": &"radio.09", "after": "a2_done", "title": "Across the river", "voice": "radio.09"},
		{"id": &"radio.08", "after": "a2_done", "title": "Week two", "voice": "radio.08"},
		{"id": &"radio_typhoon.01", "after": "a3_crossed", "title": "An official announcement", "voice": "radio_typhoon.01"},
		{"id": &"side_receipt.02", "after": "a3_crossed", "title": "The receipt lottery", "voice": "side_receipt.02", "sets": "side_receipt_drawn"},
		{"id": &"radio_class.01", "after": "side_class_done", "title": "All present", "voice": "radio_class.01"},
		{"id": &"radio_wharf.01", "after": "side_tickets_done", "title": "The groom came by water", "voice": "radio_wharf.01"},
		{"id": &"radio_rice.01", "after": "side_rice_open", "title": "Grandma Lin's message", "voice": "radio_rice.01"},
		{"id": &"radio_rice.02", "after": "side_rice_closed", "title": "Grandma Lin's message", "voice": "radio_rice.02"},
		{"id": &"radio.07", "after": "a3_fei_met", "title": "Keelung update", "voice": "radio.07"},
		{"id": &"radio.10", "after": "a4_last_night_started", "title": "Say their names", "voice": "radio.10"},
	]},
]
const SONG := "res://assets/Audio/Music/radio_song.ogg"
const TONE := "res://assets/Audio/Music/ebs_tone.ogg"


static func _mm(tree: SceneTree) -> Node:
	return tree.root.get_node_or_null(^"MissionManager") if tree else null


static func _flag(tree: SceneTree, f: String) -> bool:
	var mm := _mm(tree)
	return f == "" or (mm != null and bool(mm.get_flag(f, false)))


## True if [param hour] is inside "from-to" (wrapping past midnight).
static func in_hours(window: String, hour: float) -> bool:
	var p := window.split("-")
	var a := float(p[0])
	var b := float(p[1])
	return (hour >= a and hour < b) if a < b else (hour >= a or hour < b)


## The world's hour (12 without a clock).
static func hour(tree: SceneTree) -> float:
	var env := tree.get_first_node_in_group(&"environment_controller") if tree else null
	return float(env.get("time_of_day")) if env and env.get("time_of_day") != null else 12.0


## What is on air at [param at_hour]: [{channel, name, id, title, text, voice, song, tone}], one per channel playing.
static func on_air(tree: SceneTree, at_hour: float) -> Array:
	var out := []
	for ch in CHANNELS:
		if !in_hours(ch.hours, at_hour) or !_flag(tree, ch.needs):
			continue
		var seg := {}
		for s in ch.segments:
			if !_flag(tree, s.after) or (s.has("until") and !is_heard(tree, s.id) and Array(String(s.until).split("|")).any(func(f): return _flag(tree, f))):
				continue
			if ch.mode == "in_order" and !seg.is_empty() and is_heard(tree, seg.id):
				seg = s   # heard already: the next one
			elif ch.mode != "in_order" or seg.is_empty():
				seg = s
		if !seg.is_empty():
			out.append(_full(ch, seg))
	return out


## A segment with its channel and its words (from the voice script when it is voiced).
static func _full(ch: Dictionary, s: Dictionary) -> Dictionary:
	var text : String = s.get("text", "")
	var voice : String = s.get("voice", "")
	if voice != "":
		var l := VoiceLibrary.line(voice)
		text = String(l.get("subtitle", text))
	return {"channel": ch.id, "name": ch.name, "id": s.id, "title": s.title, "text": text, "voice": voice,
		"song": bool(s.get("song", false)), "tone": bool(ch.get("tone", false)), "sets": String(s.get("sets", ""))}


static func segment(id: StringName) -> Dictionary:
	for ch in CHANNELS:
		for s in ch.segments:
			if s.id == id:
				return _full(ch, s)
	return {}


static func is_heard(tree: SceneTree, id: StringName) -> bool:
	return _flag(tree, HEARD + String(id)) if _mm(tree) else false


## Marks what is on air now as heard; returns the segments heard for the first time.
static func listen(tree: SceneTree) -> Array:
	var mm := _mm(tree)
	var fresh := []
	if mm == null:
		return fresh
	for s in on_air(tree, hour(tree)):
		if !is_heard(tree, s.id):
			mm.set_flag(HEARD + String(s.id), true)
			if s.sets != "":
				mm.set_flag(s.sets, true)
			fresh.append(s)
	return fresh


## Every segment heard, in the schedule's order.
static func heard(tree: SceneTree) -> Array[StringName]:
	var out : Array[StringName] = []
	for ch in CHANNELS:
		for s in ch.segments:
			if is_heard(tree, s.id):
				out.append(s.id)
	return out
