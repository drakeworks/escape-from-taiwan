class_name StorySequence
extends Node
## A short voiced scene (WP-071): voice lines from the voice script (VoiceLibrary) with subtitles, pauses
## and script steps, in order. The player keeps control; a line is spoken from its speaker's node when the
## scene names one (3D, on the Voice bus), otherwise flat (phone, radio, inner voice).
##
##   var seq := StorySequence.play(self, ["a1_fever.01", 1.0, func(): door.open(), "a1_fever.02"], {&"dr_lin_room": lin})
##   await seq.finished
##
## Steps: a line id (String), a pause in seconds (float/int), or a Callable (awaited if it is a coroutine).

signal line_started(line_id: String)
signal finished

## Tests: every line lasts FAST_LINE seconds instead of its audio length (the audio still starts).
static var fast := false
const FAST_LINE := 0.05
## Silence after each line.
const GAP := 0.3

var steps : Array = []
## character id (voice_cast.csv) -> Node3D the line comes from.
var speakers := {}
## Lines spoken so far, in order (for tests and saves).
var played : Array[String] = []
var running := false
## False: nobody turns to who speaks (they are looking at something together).
var turning := true
## One of the short scenes between the big ones (SmallScenes): a big one that begins cuts it short, and it is played again another time.
var small := false
var cut := false
var _player : Node
var _stopped := false


## Starts a sequence under [param parent].
static func play(parent: Node, sequence_steps: Array, speaker_nodes := {}) -> StorySequence:
	var s := StorySequence.new()
	s.name = "StorySequence"
	s.steps = sequence_steps
	s.speakers = speaker_nodes
	parent.add_child(s)
	s._run.call_deferred()
	return s


func _run() -> void:
	running = true
	if !small:
		for q in get_tree().get_nodes_in_group(&"story_sequence"):
			if q is StorySequence and q.small and q.running:
				q.stop()
	add_to_group(&"story_sequence")   # Remarks keep quiet meanwhile
	for step in steps:
		if _stopped or !is_inside_tree():
			break
		if step is String:
			await _line(step)
		elif step is float or step is int:
			await get_tree().create_timer(FAST_LINE if fast else float(step)).timeout
		elif step is Callable:
			await (step as Callable).call()
	_end()


## Ends the sequence now (the current line stops).
func stop() -> void:
	_stopped = true
	cut = running
	_cut_audio()
	_end()


func _end() -> void:
	if !running:
		return
	running = false
	_rest()
	var player := StoryKit.player(get_tree()) as Node3D if is_inside_tree() else null
	if turning and player and _last_speaker:   # it is over: they look at Zhen again
		for k in speakers:
			var n = speakers[k]
			if is_instance_valid(n) and n is Node3D and n != player and (n as Node3D).is_inside_tree() and (n as Node3D).global_position.distance_to(player.global_position) < HEAR_RANGE:
				StoryKit.turn(n, player.global_position)
	var sub := Subtitles.find(get_tree()) if is_inside_tree() else null
	if sub:
		sub.clear()
	finished.emit()
	queue_free()


func _line(line_id: String) -> void:
	var e := VoiceLibrary.line(line_id)
	if e.is_empty():
		push_warning("StorySequence: no voice line %s" % line_id)
		return
	played.append(line_id)
	line_started.emit(line_id)
	var sub := Subtitles.get_or_make(get_tree())
	if sub:
		sub.show_line(e.get("speaker", ""), e.get("subtitle", ""))
	var stream := VoiceLibrary.stream(line_id)
	var length := float(e.get("seconds", 1.0))
	if stream:
		_cut_audio()
		var node : Node3D = speakers.get(StringName(e.get("character", "")), speakers.get(e.get("character", ""), null))
		if node and is_instance_valid(node) and node.is_inside_tree():
			var p := AudioStreamPlayer3D.new()
			p.unit_size = 6.0
			p.max_db = 0.0      # (WP-249: nobody louder for being nearer)
			p.position = Vector3(0, 1.6, 0)
			p.bus = VoiceLibrary.bus()
			p.stream = stream
			node.add_child(p)
			p.play()
			_player = p
			LipSync.speak(node, line_id, p)
		else:
			var p := AudioStreamPlayer.new()
			p.bus = VoiceLibrary.bus()
			p.stream = stream
			add_child(p)
			p.play()
			_player = p
		length = stream.get_length()
	_act(StringName(e.get("character", "")))
	await get_tree().create_timer(FAST_LINE if fast else length + GAP).timeout
	_cut_audio()
	_rest()
	# Who Zhen spoke to nods now and then.
	if StringName(e.get("character", "")) == &"zhen" and _last_speaker and is_instance_valid(_last_speaker) and _last_speaker != StoryKit.player(get_tree()) \
			and length > 1.4 and _last_speaker.get("is_moving") != true and randf() < 0.4:
		var h := _last_speaker.get("humanoid") as HumanoidCharacter
		if h:
			h.play_action(&"nod")


#region People act while they talk (WP-214)
var _last_speaker : Node3D
var _talking : Node3D
const HEAR_RANGE := 9.0


## Who speaks turns to whom they answer and uses their hands; the others there look at them.
func _act(who: StringName) -> void:
	_rest()
	var player := StoryKit.player(get_tree()) as Node3D
	var speaker : Node3D = speakers.get(who, speakers.get(String(who), null))
	if speaker == null or !is_instance_valid(speaker) or !speaker.is_inside_tree():
		_last_speaker = null
		return
	var to : Node3D = _last_speaker if _last_speaker and is_instance_valid(_last_speaker) and _last_speaker != speaker else player
	if turning and to and speaker != player and to.global_position.distance_to(speaker.global_position) < HEAR_RANGE:
		StoryKit.turn(speaker, to.global_position)
	for k in speakers:
		var n = speakers[k]
		if turning and is_instance_valid(n) and n is Node3D and n != speaker and n != player and (n as Node3D).is_inside_tree() \
				and (n as Node3D).global_position.distance_to(speaker.global_position) < HEAR_RANGE:
			StoryKit.turn(n, speaker.global_position)
	if speaker == player:
		return   # (who he answers stays the one before him)
	var h := speaker.get("humanoid") as HumanoidCharacter
	if h == null or !(h.pose in [&"kneel", &"sit"]):   # (who is on his knees stays there)
		StoryKit.pose(speaker, &"talk")
		_talking = speaker
	_last_speaker = speaker


func _rest() -> void:
	if _talking and is_instance_valid(_talking):
		StoryKit.pose(_talking, &"")
	_talking = null
#endregion


func _cut_audio() -> void:
	if _player and is_instance_valid(_player):
		_player.queue_free()
	_player = null


func _exit_tree() -> void:
	_cut_audio()
