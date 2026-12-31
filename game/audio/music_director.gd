extends Node
class_name MusicDirector
## WP-094 (D-192): the music, a child "Music" of the EFT player, on the Music bus. Four loops (tools/audio/make_music.py)
## and a state picked twice a second from what is around Zhen:
## - **combat:** an infected within [constant COMBAT_RANGE] m chasing, attacking or breaking a door, or a gunshot within
##   [constant SHOT_RANGE] m in the last [constant SHOT_HOLD] s. Held [constant COMBAT_HOLD] s after the last cause.
## - **tense:** an infected within [constant TENSE_RANGE] m investigating, searching or chasing, or any living infected
##   within [constant CLOSE_RANGE] m. Held [constant TENSE_HOLD] s.
## - **safe:** in a safe zone (the safehouse, a claimed outpost).
## - **calm:** otherwise. Calm is mostly quiet: its loop plays once now and then ([constant CALM_GAP] s apart at
##   least), then fades away. At night its place is taken by [constant DREAD] (WP-206), a little sooner each time.
## Loops cross-fade (up [constant FADE_IN] s, down [constant FADE_OUT] s). The music ducks [constant DUCK_DB] dB
## while anything plays on the Voice bus (dialogue, the radio, a message). [member enabled] off: silence (tests).

enum Mood { CALM, TENSE, COMBAT, SAFE }
const STATE_NAMES : Array[StringName] = [&"calm", &"tense", &"combat", &"safe"]
const DIR := "res://assets/Audio/Music/"
const LEVELS := {Mood.CALM: -9.0, Mood.TENSE: -7.0, Mood.COMBAT: -5.0, Mood.SAFE: -11.0}
const SILENT := -60.0
const COMBAT_RANGE := 25.0
const TENSE_RANGE := 40.0
const CLOSE_RANGE := 12.0
const SHOT_RANGE := 35.0
const SHOT_HOLD := 8.0
const COMBAT_HOLD := 6.0
const TENSE_HOLD := 4.0
const CALM_GAP := 180.0
const DREAD := "dread"
const DREAD_GAP := 110.0
const FADE_IN := 2.0
const FADE_OUT := 4.0
const DUCK_DB := 8.0
const TICK := 0.5
const COMBAT_STATES := [&"Chase", &"Attack", &"BreakDoor"]
const ALERT_STATES := [&"Investigate", &"Search", &"Chase", &"Attack", &"BreakDoor"]

static var enabled := true
## A story's own mood over whatever is about (a [enum Mood]; -1: none). Whoever sets it takes it back.
static var forced := -1

var mood : Mood = Mood.CALM
var players := {}              # Mood -> AudioStreamPlayer
var calm_streams := {}         # by day, at night -> the calm cue
var _since := 0.0
var _combat_until := -1.0
var _tense_until := -1.0
var _shot_at := -100.0
var _calm_next := 20.0         # the first calm cue comes a little after arriving
var _calm_until := -1.0
var _clock := 0.0


func _ready() -> void:
	for s in Mood.values():
		var p := AudioStreamPlayer.new()
		p.name = "Music_" + String(STATE_NAMES[s])
		p.bus = &"Music"
		var stream := _loop(String(STATE_NAMES[s]))
		p.stream = stream
		if s == Mood.CALM:
			calm_streams = {false: stream, true: _loop(DREAD)}
		p.volume_db = SILENT
		add_child(p)
		players[s] = p
	var ns := get_node_or_null(^"/root/NoiseSystem")
	if ns:
		ns.noise_emitted.connect(_on_noise)


static func _loop(n: String) -> AudioStreamOggVorbis:
	var stream := load(DIR + n + ".ogg") as AudioStreamOggVorbis
	if stream:
		stream = stream.duplicate() as AudioStreamOggVorbis
		stream.loop = true
	return stream


## Night in a region, outdoors or in (AmbienceDirector's clock).
func _dark() -> bool:
	var l := get_tree().get_first_node_in_group(&"t101_lighting") if is_inside_tree() else null
	return l != null and float(l.get("lamps")) > 0.5


func _on_noise(e: NoiseEvent) -> void:
	var me := get_parent() as Node3D
	if e.type == NoiseEvent.Type.GUNSHOT and me and e.position.distance_to(me.global_position) <= SHOT_RANGE:
		_shot_at = _clock


func _process(delta: float) -> void:
	_clock += delta
	_since += delta
	if _since >= TICK:
		_since = 0.0
		mood = pick()
	_mix(delta)


## The state now, from what is around Zhen (and the holds).
func pick() -> Mood:
	var me := get_parent() as Node3D
	if me == null:
		return Mood.CALM
	if forced >= 0:
		return forced as Mood
	var combat := _clock - _shot_at <= SHOT_HOLD
	var tense := false
	for inf in nearby(me.global_position):
		var d := inf.global_position.distance_to(me.global_position)
		if d > TENSE_RANGE:
			continue
		var st := inf.current_state()
		if d <= COMBAT_RANGE and st in COMBAT_STATES:
			combat = true
		elif st in ALERT_STATES or d <= CLOSE_RANGE:
			tense = true
	if combat:
		_combat_until = _clock + COMBAT_HOLD
	if tense:
		_tense_until = _clock + TENSE_HOLD
	if _clock < _combat_until:
		return Mood.COMBAT
	if _clock < _tense_until:
		return Mood.TENSE
	if SafeZone.is_safe(get_tree(), me.global_position):
		return Mood.SAFE
	return Mood.CALM


func _mix(delta: float) -> void:
	var duck := DUCK_DB if AudioServer.get_bus_index(&"Voice") >= 0 and AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index(&"Voice"), 0) > -45.0 else 0.0
	for s in players:
		var p : AudioStreamPlayer = players[s]
		var want := SILENT
		if enabled and s == mood:
			want = LEVELS[s] - duck
			if s == Mood.CALM and !_calm_playing():
				want = SILENT
		var rate := (SILENT * -1.0) / (FADE_IN if want > p.volume_db else FADE_OUT)
		p.volume_db = move_toward(p.volume_db, want, rate * delta)
		if p.volume_db > SILENT + 1.0 and !p.playing and p.stream:
			p.play()
		elif p.volume_db <= SILENT + 0.5 and p.playing:
			p.stop()


## Calm plays a pass of its loop now and then.
func _calm_playing() -> bool:
	if _clock < _calm_until:
		return true
	if _clock >= _calm_next:
		var p : AudioStreamPlayer = players[Mood.CALM]
		var dark := _dark()
		if !p.playing and calm_streams.get(dark):
			p.stream = calm_streams[dark]
		var length := p.stream.get_length() if p.stream else 30.0
		_calm_until = _clock + length
		_calm_next = _calm_until + (DREAD_GAP if dark else CALM_GAP)
		return true
	return false


## The living infected within TENSE_RANGE (their bodies are on the infected physics layer, mask 8).
func nearby(at: Vector3) -> Array[Infected]:
	var out : Array[Infected] = []
	var q := PhysicsShapeQueryParameters3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = TENSE_RANGE
	q.shape = sphere
	q.transform = Transform3D(Basis(), at)
	q.collision_mask = 8
	for hit in get_viewport().world_3d.direct_space_state.intersect_shape(q, 64):
		var inf := hit.collider as Infected
		if inf and !inf.is_dead and !(inf in out):
			out.append(inf)
	return out


## The level of [param s]'s loop now (dB; tests).
func level(s: Mood) -> float:
	return (players[s] as AudioStreamPlayer).volume_db
