class_name FarCity
extends Node3D
## WP-206: the dying city over the roofs. Outdoors in a region, now and then: a siren that nobody answers, a helicopter that does not land, shots
## some streets away, thunder when it rains. More often at night. Heard from one side, far off, on the Ambience bus; a child of
## AmbienceDirector, which tells it where Zhen is ([method tick]). Quiet for [constant FIRST] s after arriving. Nothing here is a noise the infected hear.

const DIR := "res://assets/Audio/Ambience/"
const SHOT := "res://assets/Audio/Generated/rifle_shot.wav"
const FIRST := 35.0
const GAP_DAY := Vector2(110.0, 240.0)
const GAP_NIGHT := Vector2(70.0, 160.0)
const AWAY := 60.0                 # how far off the source stands (m): only for its direction
## What -> [weight by day, by night, level (dB)].
const WHAT := {&"sirens": [5.0, 5.0, -9.0], &"helicopter": [3.0, 2.0, -8.0], &"shots": [3.0, 5.0, -15.0]}
const STORM_DB := -7.0
const FADE := 3.0

var player := AudioStreamPlayer3D.new()
var last : StringName = &""
var played := 0
var enabled := true
var next_in := FIRST
var _rng := RandomNumberGenerator.new()
var _streams := {}
var _shots_left := 0
var _shot_in := 0.0
var _hush := 0.0                   # 0 heard .. 1 gone (indoors, below ground, a menu)


func _ready() -> void:
	_rng.randomize()
	player.name = "Far"
	player.bus = &"Ambience"
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	player.panning_strength = 1.4
	player.max_distance = 0.0
	player.max_polyphony = 3
	add_child(player)


func _stream(what: StringName) -> AudioStream:
	if !_streams.has(what):
		_streams[what] = load(SHOT if what == &"shots" else DIR + "far_%s.ogg" % what)
	return _streams[what]


## Called by the director every quarter of a second: [param at] the ears, [param outdoors] in a region's open air, [param night], [param rain] 0..1.
func tick(delta: float, at: Vector3, outdoors: bool, night: bool, rain := 0.0) -> void:
	global_position = at
	_hush = move_toward(_hush, 0.0 if outdoors and enabled else 1.0, delta / FADE)
	if player.playing and last != &"shots":
		player.volume_db = _level(last) - 34.0 * _hush
		if _hush >= 1.0 and !outdoors:
			player.stop()
	if _shots_left > 0:
		_shot_in -= delta
		if _shot_in <= 0.0:
			_shots_left -= 1
			_shot_in = _rng.randf_range(0.14, 0.2) if _rng.randf() < 0.7 else _rng.randf_range(0.5, 1.6)
			player.pitch_scale = _rng.randf_range(0.55, 0.62)
			player.play()
	if !outdoors or !enabled:
		return
	next_in -= delta
	if next_in <= 0.0 and !player.playing:
		start(pick(night, rain))
		var gap := GAP_NIGHT if night else GAP_DAY
		next_in = _rng.randf_range(gap.x, gap.y) + (player.stream.get_length() if player.stream else 0.0)


func pick(night: bool, rain := 0.0) -> StringName:
	if rain > 0.45 and _rng.randf() < 0.65:
		return &"storm"
	var sum := 0.0
	var k := 1 if night else 0
	for w : StringName in WHAT:
		sum += WHAT[w][k] * (0.4 if w == last else 1.0)
	var r := _rng.randf() * sum
	for w : StringName in WHAT:
		r -= WHAT[w][k] * (0.4 if w == last else 1.0)
		if r <= 0.0:
			return w
	return &"sirens"


func _level(what: StringName) -> float:
	return STORM_DB if what == &"storm" else float(WHAT[what][2]) if WHAT.has(what) else -12.0


func start(what: StringName) -> void:
	last = what
	played += 1
	var a := _rng.randf() * TAU
	player.position = Vector3(cos(a), 0.35, sin(a)) * AWAY
	player.stream = _stream(what)
	player.volume_db = _level(what) - 34.0 * _hush
	player.pitch_scale = _rng.randf_range(0.94, 1.03)
	player.attenuation_filter_cutoff_hz = 1300.0 if what == &"shots" else 20500.0
	if what == &"shots":
		_shots_left = _rng.randi_range(2, 7)
		_shot_in = 0.0
		return
	player.play()
