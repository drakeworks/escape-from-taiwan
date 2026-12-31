class_name LipSync
extends Node
## WP-234: a mouth that says the line one hears. [method speak] ties a person's face to the player of the sound: the mouth is where the sound is (it stops when the sound is cut off, waits when it is
## paused) and shuts afterwards. What the mouth does when is in voice_lips.json (tools/voice/make_lips.py); what it can do is in the model (tools/assets/people/lips.py: open, bare, wide, round,
## purse, press, tuck). Nothing is done for who has no such face, or is far from the camera: speak() may be called for anybody (but not for the guards of Penglai: under a gas mask only the chin would come out).

const TRACKS := "res://game/audio/voice/voice_lips.json"
const NEAR := 14.0              ## metres from the camera within which a mouth moves
const AHEAD := 0.045            ## seconds the mouth is ahead of the sound, as mouths are
const SOFT := 0.045             ## seconds in which it goes most of the way to the next shape
## What each of Rhubarb's letters is made of.
const SHAPES := {
	"X": {},
	"A": {&"press": 0.75},
	"B": {&"open": 0.10, &"bare": 0.42, &"wide": 0.30},
	"C": {&"open": 0.30, &"bare": 0.30, &"wide": 0.18},
	"D": {&"open": 0.44, &"bare": 0.28, &"wide": 0.10},
	"E": {&"open": 0.26, &"round": 0.50},
	"F": {&"open": 0.10, &"purse": 0.72, &"round": 0.12},
	"G": {&"open": 0.06, &"tuck": 0.80, &"bare": 0.10},
	"H": {&"open": 0.24, &"bare": 0.34, &"wide": 0.12},
}

static var _tracks := {}

var face : MeshInstance3D
var teeth : MeshInstance3D
var line := ""
var _sound : Node               # AudioStreamPlayer or AudioStreamPlayer3D
var _stream : AudioStream
var _at : Array = []
var _shape := ""
var _i := 0
var _now := {}                  # shape -> how much
var _index := {}                # shape -> its number in the mesh


## The line's track: {"at": [hundredths of a second], "shape": letters}, {} when it has none.
static func track(line_id: String) -> Dictionary:
	if _tracks.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string(TRACKS)) if FileAccess.file_exists(TRACKS) else null
		_tracks = d if d is Dictionary and !d.is_empty() else {"": {}}
	return _tracks.get(line_id, {})


## [param who] (a body with a "humanoid", a HumanoidCharacter, or anything with such a face under it) says [param line_id] with the sound of [param sound].
static func speak(who: Node, line_id: String, sound: Node) -> LipSync:
	if who == null or !is_instance_valid(who) or sound == null or track(line_id).is_empty():
		return null
	var h = who.get("humanoid")
	var root : Node = h if h is Node and is_instance_valid(h) else who
	var l := root.get_node_or_null(^"LipSync") as LipSync
	if l == null or l.face == null or !is_instance_valid(l.face):
		var f := _face(root)
		if f == null:
			return null
		if l == null:
			l = LipSync.new()
			l.name = "LipSync"
			root.add_child(l)
		l._take(f)
	l._begin(line_id, sound)
	return l


static func _face(root: Node) -> MeshInstance3D:
	for mi : MeshInstance3D in root.find_children("Face", "MeshInstance3D", true, false):
		if mi.mesh and mi.mesh is ArrayMesh and mi.find_blend_shape_by_name(&"open") >= 0:
			return mi
	return null


func _take(f: MeshInstance3D) -> void:
	face = f
	teeth = f.get_parent().get_node_or_null(^"Teeth") as MeshInstance3D
	_index.clear()
	_now.clear()
	for i in face.get_blend_shape_count():
		var n := StringName((face.mesh as ArrayMesh).get_blend_shape_name(i))
		_index[n] = i
		_now[n] = 0.0


func _begin(line_id: String, sound: Node) -> void:
	line = line_id
	_sound = sound
	_stream = sound.get("stream")
	var t := track(line_id)
	_at = t.at
	_shape = t.shape
	_i = 0
	set_process(true)


## Seconds into the line, or -1 when it is no longer to be heard.
func _where() -> float:
	if _sound == null or !is_instance_valid(_sound) or !_sound.is_inside_tree() or _sound.get("stream") != _stream or !(_sound.get("playing") or _sound.get("stream_paused")):
		return -1.0
	return _sound.call("get_playback_position") + (0.0 if _sound.get("stream_paused") else AudioServer.get_time_since_last_mix()) - AudioServer.get_output_latency() + AHEAD


## The letter at [param t] seconds.
func letter(t: float) -> String:
	if _shape == "" or t < 0.0:
		return "X"
	var c := t * 100.0
	if _i >= _at.size() or c < float(_at[_i]):
		_i = 0
	while _i + 1 < _at.size() and c >= float(_at[_i + 1]):
		_i += 1
	return _shape[_i]


func _process(delta: float) -> void:
	if face == null or !is_instance_valid(face):
		set_process(false)
		return
	var t := _where()
	var cam := get_viewport().get_camera_3d()
	var seen := cam != null and face.is_visible_in_tree() and cam.global_position.distance_to(face.global_position) < NEAR
	var to : Dictionary = SHAPES[letter(t)] if t >= 0.0 and seen else {}
	var k := 1.0 - exp(-delta / SOFT)
	var left := 0.0
	for n : StringName in _index:
		var v := lerpf(_now[n], to.get(n, 0.0), k)
		if v < 0.003 and !to.has(n):
			v = 0.0
		_now[n] = v
		left += v
		face.set_blend_shape_value(_index[n], v)
		if teeth:
			teeth.set_blend_shape_value(_index[n], v)
	if teeth:
		teeth.visible = left > 0.0
	if t < 0.0 and left == 0.0:
		line = ""
		_sound = null
		set_process(false)


## How far the mouth is from its rest (0: shut).
func amount() -> float:
	var s := 0.0
	for n in _now:
		s += _now[n]
	return s
