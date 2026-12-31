extends "res://tools/qa/test_case.gd"
## WP-211: every recorded line is heard. (1) No line of the voice script that nothing in the game plays, but those named
## below with the package they wait for. (2) Zhen's remarks: said when something happens, one at a time, not again too
## soon, not during a scene, not when the player wants none; the powers, the body, what he finds. (3) The people with him
## speak from where they stand, by the hour and by how he looks. (4) The calls reach the journal. (5) Songshan's Amy
## speaks from beside the plane.
const WAITING := {
	"a3_industrial.02": "Maya in New Taipei (WP-212)",
	"a3_road.02": "Amy in the tunnel (WP-212)",
}
## Lines whose ids are put together from parts: [prefix, where].
const BUILT := {"a2_lin_choice.": "a2_lin_choice."}


func run() -> void:
	_script()
	await _remarks()
	await _amy()


func _script() -> void:
	var src := ""
	for f in _files("res://game") + _files("res://framework"):
		var t := FileAccess.get_file_as_string(f)
		if f.ends_with(".gd"):
			var keep := PackedStringArray()
			for l in t.split("\n"):
				if !l.strip_edges().begins_with("#"):
					keep.append(l)
			t = "\n".join(keep)
		src += t
	var dead := []
	var waiting := 0
	var rows := VoiceLibrary.read_csv(VoiceLibrary.LINES_CSV)
	for r in rows:
		var id : String = r.id
		if src.contains("\"%s\"" % id) or BUILT.keys().any(func(p): return id.begins_with(p) and src.contains(BUILT[p])):
			continue
		var d := "res://game/dialogues/%s.tres" % id.get_slice(".", 0)
		if ResourceLoader.exists(d) and (load(d) as DialogueDefinition).nodes.any(func(n): return String(n.id) == id.get_slice(".", 1)):
			continue
		if WAITING.has(id):
			waiting += 1
			continue
		if id == "keelung_offer.start" and src.contains("keelung_offer"):   # the dialogue made in the code
			continue
		dead.append(id)
	check(rows.size() > 360 and dead.is_empty() and waiting == WAITING.size(), "the script's %d lines are all played somewhere (%d wait for a named package); not: %s" % [rows.size(), waiting, dead])
	var texts := []   # nobody's words in a pop-up
	for f in _files("res://game/story"):
		for l in FileAccess.get_file_as_string(f).split("\n"):
			if l.contains("StoryKit.hint(") and l.contains(": \\\""):
				texts.append("%s: %s" % [f.get_file(), l.strip_edges().left(90)])
	check(texts.is_empty(), "no one's words are told in a pop-up in game/story %s" % [texts])


func _files(dir: String) -> Array:
	var out := []
	for f in DirAccess.get_files_at(dir):
		if f.get_extension() in ["gd", "tres", "tscn"]:
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out += _files(dir.path_join(d))
	return out


func _remarks() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	Act1Director.auto_run = false
	FamiWayPrologue.auto_run = false
	Act2Director.auto_run = false
	await open_scene("res://game/world/regions/taipei/taipei_region.tscn")
	await seconds(2.0)
	var p := find_player()
	var r : Remarks = p.remarks
	check(r != null, "the player has his remarks")
	if r == null:
		return
	r.set_process(false)   # the test sets the clock
	Remarks.certain = true
	var ready := func(): r.hush(); r._next.clear(); r._companion_at = 0.0; r.said.clear()
	# One at a time, and not again too soon.
	ready.call()
	var first := r.say(&"heavy")
	var sub := Subtitles.find(get_tree())
	var shown := sub.current_text if sub else ""
	var second := r.say(&"locked")
	r.hush()
	var third := r.say(&"heavy")
	var fourth := r.say(&"locked")
	check(first and !second and !third and fourth and shown.contains("Too heavy") and r.said == ["bark_zhen.heavy", "bark_zhen.locked"],
		"one voice at a time, with a subtitle ('%s'); the same not again at once %s" % [shown, r.said])
	# Every kind has its lines.
	var missing := []
	for k in Remarks.KINDS:
		for id in Remarks.KINDS[k][0]:
			if VoiceLibrary.stream(id) == null:
				missing.append(id)
	for who in Remarks.COMPANIONS:
		for l in Remarks.COMPANIONS[who]:
			if VoiceLibrary.stream(l[0]) == null:
				missing.append(l[0])
	check(missing.is_empty(), "every remark is recorded %s" % [missing])
	# A scene hushes him; he does not speak in one.
	ready.call()
	r.say(&"rain")
	var scene := StorySequence.play(get_tree().current_scene, [3.0], {})
	await frames(3)
	r._process(0.1)
	var hushed := r.speaking == ""
	var silent := !r.say(&"tired")
	scene.stop()
	await frames(2)
	check(hushed and silent and r.say(&"tired"), "a scene cuts a remark short (%s) and none is said in it (%s); after it, again" % [hushed, silent])
	# The player's wish.
	ready.call()
	var acc := get_node(^"/root/Accessibility")
	acc.remarks = "never"
	var never := !r.say(&"rain")
	acc.remarks = "often"
	check(never and r.say(&"rain"), "none when the player wants none")
	# What happens to him: a wound, a dose, a power, the fever (and Dr. Lin's call).
	var heard := func(what: String) -> bool: return r.said.any(func(x): return String(x).begins_with(what))
	ready.call()
	Damageable.on(p).damaged.emit(DamageInfo.new(12.0, DamageInfo.Type.BITE))
	var hurt : bool = heard.call("bark_zhen.hurt")
	ready.call()
	p.find_child("PowerCaster", true, false).cast_started.emit(&"divine_slipper")
	var power : bool = heard.call("bark_zhen.slipper")
	ready.call()
	var mm := get_node(^"/root/MissionManager")
	mm.set_flag("a1_fever_done", true)
	(p.get_node(^"Infection") as Infection).stage_changed.emit(3, 1)
	var fever : bool = heard.call("bark_zhen.infection_high")
	check(hurt and power and fever, "a wound (%s), the slipper (%s), the fever (%s) make him speak" % [hurt, power, fever])
	for f in ["a2_market_done", "a2_lab_done", "a3_crossed", "a2_hospital_done"]:
		mm.set_flag(f, true)
	Discoveries.refresh(get_tree())
	var calls := [&"v_lin_1", &"v_lin_2", &"v_lin_3", &"v_victor_1", &"v_victor_2", &"v_victor_3"].filter(func(id): return Discoveries.is_found(get_tree(), id))
	check(calls.size() == 6, "Dr. Lin's three calls and Victor's three are in the journal %s" % [calls])
	# The people with him.
	var at := p.global_position
	var results := []
	for c in [[&"ah_hui", 7.0, "a1_supply.08|bark_companions.hui_morning"], [&"ah_hui", 21.0, "bark_companions.hui_night"], [&"uncle_kao", 22.0, "bark_companions.kao_guard"],
			[&"maya", 14.0, "bark_companions.maya_daughter"], [&"captain_chen", 12.0, "bark_companions.chen_sea"]]:
		ready.call()
		get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(c[1])
		var n := StoryKit.npc(get_tree().current_scene, "Companion", "Companion", c[0], at + p.global_basis.x * 1.2)
		await frames(4)
		r._quiet = 100.0
		var spoke := r._companions(false)
		var from := r._out3 != null and is_instance_valid(r._out3) and r._out3.get_parent() == n
		results.append([c[0], spoke and from and !r.said.is_empty() and String(c[2]).split("|").has(r.said[0]), r.said.duplicate()])
		r.hush()
		n.queue_free()
		await frames(2)
	check(results.all(func(x): return x[1]), "the people with him speak from where they stand, by the hour %s" % [results])
	# People act while they talk (WP-214): who speaks turns to whom they answer and uses their hands, the others look at them.
	r.hush()
	Remarks.certain = false
	var root := get_tree().current_scene
	var a := StoryKit.npc(root, "TalkA", "A", &"ah_hui", at + Vector3(2.0, 0, 0), &"character.ah_hui")
	var b := StoryKit.npc(root, "TalkB", "B", &"uncle_kao", at + Vector3(3.6, 0, 0), &"character.kao")
	await frames(4)
	var looks := func(n: Survivor, to: Node3D) -> float:
		var way := to.global_position - n.global_position
		way.y = 0.0
		return (-n.facing_node.global_basis.z).dot(way.normalized())
	var talk := StorySequence.play(root, ["a1_raid.05", "a1_raid.07"], {&"ah_hui": a, &"uncle_kao": b})
	await wait_until(func(): return talk.played.size() == 1, 4.0)
	await seconds(1.6)
	var one := [a.humanoid.pose, b.humanoid.pose, snappedf(looks.call(b, a), 0.01), snappedf(looks.call(a, p), 0.01), float(a.humanoid.tree.get(HumanoidCharacter.PARAM_TALK)) > 0.9]
	await wait_until(func(): return !is_instance_valid(talk) or talk.played.size() == 2, 12.0)
	await seconds(1.2)
	var two := [a.humanoid.pose, b.humanoid.pose, snappedf(looks.call(b, a), 0.01)]
	if is_instance_valid(talk):
		talk.stop()
	await frames(3)
	check(one[0] == &"talk" and one[1] == &"" and one[2] > 0.95 and one[3] > 0.95 and one[4] and two[0] == &"" and two[1] == &"talk" and two[2] > 0.95 and b.humanoid.pose == &"",
		"who speaks uses their hands and turns to whom they answer, the others look at them %s %s" % [one, two])
	a.queue_free()
	b.queue_free()
	Remarks.certain = false


func _amy() -> void:
	StorySequence.fast = true
	Act4Songshan.auto_run = false
	await open_scene("res://game/world/regions/songshan/songshan_region.tscn")
	await seconds(1.0)
	var d := get_tree().get_first_node_in_group(&"act4_songshan") as Act4Songshan
	if d == null:
		for n in get_tree().root.find_children("*", "", true, false):
			if n is Act4Songshan:
				d = n
	check(d != null, "Songshan's story is there")
	if d == null:
		return
	d.say(["a4_plane.01", "a4_plane.03"])
	await seconds(0.8)
	check(d.spoken == ["a4_plane.01", "a4_plane.03"], "Amy and Zhen speak at the plane %s" % [d.spoken])
	StorySequence.fast = false
