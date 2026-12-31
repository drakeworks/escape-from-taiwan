extends "res://tools/qa/test_case.gd"
## WP-094 (D-192): the music director and the radio heard aloud.
## - The player has the music: four looping streams on the Music bus.
## - Its mood: calm in the street with nothing near, safe in the safehouse, tense with an infected close by, combat
##   after a gunshot nearby (and held a while after), and the loops cross-fade to follow.
## - The radio: Midnight Taipei's ten voiced segments in order (the next one after each is heard), their words from
##   the voice script; the emergency service's bulletin voiced with its attention tone; the song after radio.06.
## - The journal plays what is on air when it opens; the mother's message plays as it arrives.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var music := p.get_node_or_null("Music") as MusicDirector
	var loops := 0
	if music:
		for s in music.players:
			var ap : AudioStreamPlayer = music.players[s]
			if ap.bus == &"Music" and ap.stream is AudioStreamOggVorbis and (ap.stream as AudioStreamOggVorbis).loop:
				loops += 1
	check(music != null and loops == 4, "the player has the music: %d looping streams on the Music bus" % loops)

	# The mood.
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	await frames(5)
	var zone := get_tree().get_first_node_in_group(SafeZone.GROUP) as SafeZone
	var street := p.global_position
	for k in 20:   # a street spot outside the safehouse
		if !SafeZone.is_safe(get_tree(), street):
			break
		street += Vector3(4, 0, 0)
	p.global_position = street
	await frames(3)
	var calm := music.pick()
	p.global_position = zone.global_position if zone else street
	await frames(3)
	var safe := music.pick()
	p.global_position = street
	await frames(3)
	var inf := pop.spawn_at(street + Vector3(6, 0, 0))
	inf.set_physics_process(false)
	await frames(5)
	var tense := music.pick()
	inf.global_position = street + Vector3(300, 0, 0)
	music._tense_until = -1.0
	await frames(5)
	NoiseSystem.emit_noise(street + Vector3(10, 0, 0), 45.0, 1.0, NoiseEvent.Type.GUNSHOT, null)
	var combat := music.pick()
	music.mood = combat
	await seconds(3.0)
	var combat_db := music.level(MusicDirector.Mood.COMBAT)
	music._shot_at = -100.0
	var held := music.pick()
	music._combat_until = -1.0
	var after := music.pick()
	check(calm == MusicDirector.Mood.CALM and safe == MusicDirector.Mood.SAFE and tense == MusicDirector.Mood.TENSE and combat == MusicDirector.Mood.COMBAT
		and held == MusicDirector.Mood.COMBAT and after == MusicDirector.Mood.CALM,
		"the mood: street %s, safehouse %s, an infected 6 m away %s, a gunshot %s, held %s, then %s" % [MusicDirector.STATE_NAMES[calm], MusicDirector.STATE_NAMES[safe], MusicDirector.STATE_NAMES[tense], MusicDirector.STATE_NAMES[combat], MusicDirector.STATE_NAMES[held], MusicDirector.STATE_NAMES[after]])
	var others_quiet := music.level(MusicDirector.Mood.TENSE) < -40.0 and music.level(MusicDirector.Mood.SAFE) < -40.0
	check(combat_db > -15.0 and others_quiet and (music.players[MusicDirector.Mood.COMBAT] as AudioStreamPlayer).playing,
		"combat's loop faded in (%.1f dB) while the others stayed down" % combat_db)

	# The radio.
	var mm := get_node("/root/MissionManager")
	mm.set_flag("a1_radio_done", true)
	var first : Array = RadioSchedule.on_air(get_tree(), 23.0)
	var words_ok : bool = !first.is_empty() and first[0].text == String(VoiceLibrary.line("radio.01").get("subtitle", "?")) and VoiceLibrary.stream("radio.01") != null
	mm.set_flag(RadioSchedule.HEARD + "radio.01", true)
	var second : Array = RadioSchedule.on_air(get_tree(), 23.0)
	mm.set_flag(RadioSchedule.HEARD + "radio.03", true)
	var again : Array = RadioSchedule.on_air(get_tree(), 23.0)
	var em : Array = RadioSchedule.on_air(get_tree(), 12.0)
	var voiced := 0
	for ch in RadioSchedule.CHANNELS:
		for s in ch.segments:
			if s.has("voice") and VoiceLibrary.stream(s.voice) != null:
				voiced += 1
	check(words_ok and second[0].id == &"radio.03" and again[0].id == &"radio.03" and em[0].voice == "kiosk.emergency_2" and em[0].tone and voiced == 22,
		"the radio: radio.01 first in the script's words, then radio.03, which repeats while nothing newer is unlocked; the bulletin voiced with its tone; %d voiced segments" % voiced)

	# Heard aloud.
	var journal := p.get_node("JournalPanel") as JournalPanel
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(12.0)
	await frames(2)
	journal.open()
	await frames(3)
	var tone_then_voice : bool = journal.audio.played == ["ebs_tone", "kiosk.emergency_2"] and journal.audio.is_playing()
	journal.close()
	var rp := journal.audio
	rp.played.clear()
	rp.play_segment(RadioSchedule.segment(&"radio.06"))
	var song : bool = rp.played == ["radio.06", "radio_song"]
	rp.stop()
	var d := p.get_node("Discoveries") as DiscoveryDirector
	d.audio.played.clear()
	mm.set_flag("a1_fever_done", true)
	d.tick()
	var mum : bool = d.audio.played == ["phone_mum.01"] and Discoveries.entry(&"v_mum_1").text == String(VoiceLibrary.line("phone_mum.01").subtitle)
	check(tone_then_voice and song and mum,
		"heard: the journal at noon plays the tone then the bulletin; radio.06 is followed by the song; Mom's first message plays as it arrives")
	MusicDirector.enabled = true
