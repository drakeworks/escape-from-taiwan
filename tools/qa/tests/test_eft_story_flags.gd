extends "res://tools/qa/test_case.gd"
## WP-197: every story flag the game asks about is set somewhere in the game. Until this test nothing set "a1_kao"
## but the tests themselves: Uncle Kao was missing from the household, the last choice and the epilogue of every real
## playthrough, and every test of those passed.

const DIRS := ["res://game", "res://framework", "res://taipei101"]
## Flags set under a name put together at run time: [prefix, where].
const BUILT := [["a2_lin_", "res://game/story/act2_director.gd"], ["a4_stays_", "res://game/story/final_choice.gd"],
	["a3_truck_", "res://game/story/act3_director.gd"], ["a4_ho_", "res://game/story/act3_keelung.gd"],
	["a4_wreck_", "res://game/story/act4_songshan.gd"], ["a2_said_", "res://game/story/act2_director.gd"],
	["penglai_dead_", "res://game/characters/penglai/penglai_guard.gd"], ["found/", ""], ["map/", ""], ["siren/", ""],
	["heard_home_", "res://game/story/small_scenes.gd"], ["side_lu_box_", "res://game/story/side/side_lu.gd"], ["red_stool_", "res://game/story/home_things.gd"],
	["side_cat_note_", "res://game/story/side/side_cat.gd"], ["side_receipt_drawn", "res://game/systems/radio/radio_schedule.gd"],
	["side_song_live", "res://game/story/side/side_song.gd"], ["side_song_machine", "res://game/story/side/side_song.gd"], ["side_song_box", "res://game/story/side/in_hands.gd"],
	["side_agei_", "res://game/story/side/side_agei.gd"], ["side_ferry_", "res://game/story/side/side_ferry.gd"], ["side_rice_", "res://game/story/side/side_rice.gd"],
	["side_envelope_", "res://game/story/side/side_envelope.gd"], ["side_dice_", "res://game/story/side/side_dice.gd"], ["side_vote_", "res://game/story/side/side_vote.gd"]]
## Handed over as an argument: [flag, file, text that must be in it].
const PASSED := [["a3_amy_runway", "res://game/story/act3_director.gd", "wait_and_say(self, amy"],
	["a3_chen_pump", "res://game/story/act3_tamsui.gd", "wait_and_say(self, chen"]]
const READS := ["(?:\\bflag|has_flag|get_flag|_flag_set|\\bf)\\(\\s*\"([a-z0-9_/]+)\"", "(?m)^flag = \"([a-z0-9_]+)\""]
## (SmallScenes' rows set the flag under "done"; a side story sets its own with put().)
const WRITES := ["(?:set_flag|\\b_flag|_story_flag|\\bput)\\(\\s*\"([a-z0-9_/]+)\"", "\"done\": \"([a-z0-9_]+)\"", "(?m)^kind = 0\\nkey = \"([a-z0-9_]+)\""]
const LISTS_READ := "(?m)^(?:known_flags|required_flags|fail_flags|mission_unless) = Array\\[String\\]\\(\\[(.*?)\\]\\)"
const LISTS_WRITTEN := "(?m)^reward_flags = Array\\[String\\]\\(\\[(.*?)\\]\\)"
## Lists in code that name flags: [file, pattern whose first group is the flag].
const TABLES := [["res://game/world/safehouse/household.gd", "\\[\"[^\"]+\", \\[\"([a-z0-9_]+)\""],
	["res://game/story/final_choice.gd", "\\[\"[a-z]+\", \"[^\"]+\", \"([a-z0-9_]+)\""]]

var reads := {}
var writes := {}


func run() -> void:
	for d in DIRS:
		_scan(d)
	for t in TABLES:
		for m in RegEx.create_from_string(t[1]).search_all(FileAccess.get_file_as_string(t[0])):
			reads[m.get_string(1)] = t[0]
	check(reads.size() > 120 and writes.size() > 120, "the game's story flags are read (%d asked about, %d set)" % [reads.size(), writes.size()])
	for p in PASSED:
		check((FileAccess.get_file_as_string(p[1]) as String).contains(p[2]), "%s is still handed over in %s" % [p[0], p[1].get_file()])
	var never := []
	for f in reads:
		if writes.has(f) or PASSED.any(func(p): return p[0] == f) or BUILT.any(func(b): return String(f).begins_with(b[0])):
			continue
		never.append("%s (%s)" % [f, String(reads[f]).get_file()])
	check(never.is_empty(), "no flag is asked about that nothing sets %s" % [never])


func _scan(dir: String) -> void:
	for sub in DirAccess.get_directories_at(dir):
		_scan(dir.path_join(sub))
	for file in DirAccess.get_files_at(dir):
		if !(file.ends_with(".gd") or file.ends_with(".tres")):
			continue
		var path := dir.path_join(file)
		var text := FileAccess.get_file_as_string(path)
		if file.ends_with(".gd"):   # not what is commented out
			text = RegEx.create_from_string("(?m)^\\s*#.*$").sub(text, "", true)
		for r in READS:
			for m in RegEx.create_from_string(r).search_all(text):
				reads[m.get_string(1)] = path
		for w in WRITES:
			for m in RegEx.create_from_string(w).search_all(text):
				writes[m.get_string(1)] = path
		for m in RegEx.create_from_string(LISTS_READ).search_all(text):
			for q in RegEx.create_from_string("\"([^\"]+)\"").search_all(m.get_string(1)):
				reads[q.get_string(1)] = path
		for m in RegEx.create_from_string(LISTS_WRITTEN).search_all(text):
			for q in RegEx.create_from_string("\"([^\"]+)\"").search_all(m.get_string(1)):
				writes[q.get_string(1)] = path
