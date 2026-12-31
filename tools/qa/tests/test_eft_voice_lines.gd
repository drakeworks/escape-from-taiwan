extends "res://tools/qa/test_case.gd"
## WP-142: the voice script. Every spoken dialogue line is in voice_lines.csv with the same text; every
## line in the script has its audio, generated from what is in the script now (same hash as the
## generator); the Voice bus exists; the dialogue box speaks each line and stops when closed.

const DIALOGUES := "res://game/dialogues/"


func run() -> void:
	var cast := {}
	for c in VoiceLibrary.read_csv(VoiceLibrary.CAST_CSV):
		cast[c["character"]] = c
	var lines := VoiceLibrary.read_csv(VoiceLibrary.LINES_CSV)
	var by_id := {}
	var bad : Array[String] = []
	for l in lines:
		if by_id.has(l["id"]) or !cast.has(l["character"]) or !(l["status"] in ["placeholder", "recorded", "final", "cut"]):
			bad.append(l["id"])
		by_id[l["id"]] = l
	check(cast.size() >= 1 and lines.size() >= 1 and bad.is_empty(),
		"the voice script and cast read: %d lines, %d characters; problem rows: %s" % [lines.size(), cast.size(), bad])

	# The script follows the game's dialogue.
	var missing : Array[String] = []
	var differs : Array[String] = []
	var node_ids := {}
	var dialogue_ids := {}
	for f in DirAccess.get_files_at(DIALOGUES):
		var path := DIALOGUES + f.trim_suffix(".remap")
		if !path.ends_with(".tres"):
			continue
		var def := load(path) as DialogueDefinition
		if def == null:
			continue
		dialogue_ids[String(def.id)] = true
		for n in def.nodes:
			if n.text.strip_edges() == "":
				continue
			var id := VoiceLibrary.dialogue_line_id(def.id, n.id)
			node_ids[id] = true
			if !by_id.has(id):
				missing.append(id)
			elif by_id[id]["text"] != n.text:
				differs.append(id)
	var stale : Array[String] = []
	for id in by_id:
		if String(id).get_slice(".", 0) in dialogue_ids and !node_ids.has(id) and by_id[id]["status"] != "cut":
			stale.append(id)
	check(!node_ids.is_empty() and missing.is_empty() and differs.is_empty() and stale.is_empty(),
		"every dialogue line (%d) is in the voice script with the same text; missing %s, text differs %s, no longer in the game %s"
			% [node_ids.size(), missing, differs, stale])

	# Each line has audio made from the script as it is now.
	var man := VoiceLibrary.manifest()
	var no_audio : Array[String] = []
	var outdated : Array[String] = []
	var broken : Array[String] = []
	var total := 0.0
	for l in lines:
		if l["status"] == "cut":
			continue
		var e = man.get(l["id"])
		if !(e is Dictionary):
			no_audio.append(l["id"])
			continue
		if e.get("hash", "") != VoiceLibrary.line_hash(l, cast[l["character"]]):
			outdated.append(l["id"])
		var s := VoiceLibrary.stream(l["id"])
		if s == null or s.get_length() < 0.3 or absf(s.get_length() - float(e.get("seconds", 0))) > 0.3:
			broken.append(l["id"])
		else:
			total += s.get_length()
	check(no_audio.is_empty() and outdated.is_empty() and broken.is_empty(),
		"every line has its audio (%.1f s in all), made from its current text and voice; no audio %s, out of date %s (run tools/voice/generate_voice.py), unreadable %s"
			% [total, no_audio, outdated, broken])

	check(AudioServer.get_bus_index(&"Voice") != -1 and AudioServer.get_bus_send(AudioServer.get_bus_index(&"Voice")) == &"Master",
		"the project has a Voice bus (sent to Master)")

	# The dialogue box speaks.
	var def := load(DIALOGUES + "survivor_intro.tres") as DialogueDefinition
	var box := DialogueBox.open(def, null, null)
	await frames(5)
	var first := box.voice_line_id
	check(box.voice.playing and first == "survivor_intro.start" and box.voice.bus == &"Voice",
		"opening the survivor's conversation speaks its first line on the Voice bus (%s)" % first)
	var i := 0
	for c in box.dialogue.choices():
		if c.next == &"wait":
			break
		i += 1
	box.dialogue.choose(i)
	await frames(5)
	check(box.voice.playing and box.voice_line_id == "survivor_intro.wait",
		"choosing a reply speaks the next line (%s)" % box.voice_line_id)
	var player := box.voice
	box.dialogue.end()
	await frames(3)
	check(!is_instance_valid(player) or !player.playing, "leaving the conversation stops the voice")
