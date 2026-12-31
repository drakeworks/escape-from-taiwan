extends Node
class_name RadioPlayback
## WP-094 (D-192): plays what Zhen hears on his phone, one piece after another on the Voice bus: the emergency
## service's attention tone, a voiced line (VoiceLibrary), Midnight Taipei's song. The music director ducks while
## it plays (it listens to the Voice bus). A new request replaces what is playing.

var player : AudioStreamPlayer
var queue : Array[AudioStream] = []
var played : Array[String] = []     # what was started, by name (tests)


func _ready() -> void:
	player = AudioStreamPlayer.new()
	player.name = "Player"
	player.bus = VoiceLibrary.bus()
	add_child(player)
	player.finished.connect(_next)


## Plays [param voice] (a voice line id, may be ""), with the attention tone before it and the song after it if asked.
## Returns false when there is nothing to play.
func play(voice: String, tone := false, song := false) -> bool:
	stop()
	if tone:
		_add(RadioSchedule.TONE)
	if voice != "":
		var s := VoiceLibrary.stream(voice)
		if s:
			queue.append(s)
			played.append(voice)
	if song:
		_add(RadioSchedule.SONG)
	if queue.is_empty():
		return false
	_next()
	return true


## Plays a radio segment (RadioSchedule.segment/on_air) or a voiced journal entry.
func play_segment(seg: Dictionary) -> bool:
	return play(String(seg.get("voice", "")), bool(seg.get("tone", false)), bool(seg.get("song", false)))


func stop() -> void:
	queue.clear()
	if player:
		player.stop()


func is_playing() -> bool:
	return player != null and (player.playing or !queue.is_empty())


func _add(path: String) -> void:
	if ResourceLoader.exists(path):
		queue.append(load(path) as AudioStream)
		played.append(path.get_file().get_basename())


func _next() -> void:
	if queue.is_empty():
		return
	player.stream = queue.pop_front()
	player.play()
