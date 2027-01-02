class_name InfectedVoice
extends Node3D
## WP-092 stage 3 (D-177): the infected's voice and footsteps, on the World bus (they ring in the space they are
## heard in). Sounds: assets/Audio/Infected (tools/audio/make_infected_voice.py), played at the variant's
## voice_pitch (the brute deeper, the runner thinner), a little varied per take.
## - a groan now and then (GROAN_GAP seconds apart, at random) while it idles, wanders, searches or feeds;
## - a scream when it screams (Infected.screamed), a snarl as an attack starts, a cry when hurt (at most every
##   HURT_GAP s), a death rattle as it dies; a death or a scream cuts off whatever it was saying;
## - a growl now and then while it hunts (WP-249): from behind, this and its feet are all the warning he has;
## - a footstep every step_length metres it moves on the ground, by the surface under it (FootstepSurfaces); running feet are louder.
## Walls muffle both (Ear).
## Nothing is played farther than HEAR_RANGE from the camera, or while the body is frozen far away (LOD) or pooled.

const DIR := "res://assets/Audio/Infected/"
const TAKES := {&"groan": 8, &"scream": 5, &"snarl": 6, &"hurt": 6, &"death": 5}
## WP-172: whose voice it is. The takes are five people's (tools/audio/make_infected_voice.py says which); each infected is one of them for good, so that
## nobody groans like an old man and screams like a girl.
const PEOPLE := {
	&"big": {&"groan": [0, 4], &"scream": [0], &"snarl": [2, 0], &"hurt": [4, 0], &"death": [0]},
	&"woman": {&"groan": [5, 2], &"scream": [1], &"snarl": [1, 3], &"hurt": [1, 5], &"death": [1]},
	&"young": {&"groan": [1, 7], &"scream": [2], &"snarl": [3, 1], &"hurt": [5, 1], &"death": [4]},
	&"old": {&"groan": [3, 2], &"scream": [3], &"snarl": [4, 0], &"hurt": [2, 0], &"death": [3]},
	&"wet": {&"groan": [6, 0], &"scream": [4], &"snarl": [5, 0], &"hurt": [3, 2], &"death": [2]},
}
const GROAN_GAP := Vector2(5.0, 14.0)
const HURT_GAP := 0.6
const HEAR_RANGE := 45.0
const STEP_RANGE := 25.0
## WP-249 (D-316): how loud within MOUTH_UNIT metres (dB over the file). Less than before beside him, and more where it counts: at 8 to 18 m.
const VOICE_DB := {&"groan": -6.0, &"scream": -2.0, &"snarl": -6.0, &"growl": -7.0, &"hurt": -11.0, &"death": -9.0}
const MOUTH_UNIT := 12.0
const FEET_UNIT := 12.0
const STEP_DB := -3.0
const HUNT_STEP_DB := 2.0          # running feet
## WP-249: one that hunts is heard: a growl every so often (its snarls, lower), never two of them in the same moment.
const GROWL_GAP := Vector2(1.6, 3.4)
const GROWL_APART := 0.35
const HUNTING := [&"Chase", &"Attack", &"BreakDoor"]

## Of a crowd only so many are heard in the same moment, by kind, and one more of those within CLOSE metres. Twelve at once were one loud noise
## in which nobody was anywhere.
const AT_ONCE := {&"groan": 2, &"growl": 2, &"scream": 2, &"snarl": 2, &"hurt": 2, &"death": 2}
const STEPS_AT_ONCE := 2           # in a fifth of a second
const CLOSE := 4.0

static var _growled_at := -10.0
static var _sounding : Array = []  # the voices that said something, as long as it sounds
static var _stepped : Array = []   # when (ms)

static var _streams := {}

var inf : Infected
var mouth : AudioStreamPlayer3D
var feet : AudioStreamPlayer3D
var last_kind : StringName = &""
var person : StringName = &""     # of PEOPLE
var counts := {}             # kind -> times played (tests)
var steps_played := 0
var last_step_surface : StringName = &""
var _next_groan := 0.0
var _next_growl := 1.0
var _hurt_at := -10.0
var _walked := 0.0
var _last_pos := Vector3.ZERO


## The takes of [param kind] that [param who] has (&"": everybody's).
static func stream(kind: StringName, who := &"") -> AudioStreamRandomizer:
	var key := String(who) + "/" + String(kind)
	if !_streams.has(key):
		var r := AudioStreamRandomizer.new()
		r.random_pitch = 1.06
		r.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
		var of := &"snarl" if kind == &"growl" else kind
		for i in (PEOPLE[who][of] if PEOPLE.has(who) else range(TAKES[of])):
			var s := load("%s%s_%d.ogg" % [DIR, of, i]) as AudioStream
			if s:
				r.add_stream(-1, s)
		_streams[key] = r
	return _streams[key]


## Who this one was: a brute is big; the women are women, mostly; the rest anybody. Chosen once, by the body's look.
func _whose() -> StringName:
	var s := inf.infected_settings()
	if s and s.variant_id == &"brute":
		return &"big"
	var woman : bool = inf.humanoid != null and String(AssetCatalog.entry(inf.humanoid.catalog_id).get("anims", "")).contains("women")
	var from : Array = [&"woman", &"woman", &"woman", &"young", &"old", &"wet"] if woman else [&"big", &"young", &"young", &"old", &"wet", &"wet"]
	return from[randi() % from.size()]


func _ready() -> void:
	inf = get_parent() as Infected
	mouth = AudioStreamPlayer3D.new()
	mouth.name = "Mouth"
	mouth.bus = &"World"
	mouth.position = Vector3(0, 1.55, 0)
	mouth.unit_size = MOUTH_UNIT
	mouth.max_distance = HEAR_RANGE
	mouth.max_polyphony = 1
	add_child(mouth)
	feet = AudioStreamPlayer3D.new()
	feet.name = "Feet"
	feet.bus = &"World"
	feet.unit_size = FEET_UNIT
	feet.max_distance = STEP_RANGE + 7.0
	feet.max_polyphony = 2
	add_child(feet)
	_next_groan = randf_range(1.0, GROAN_GAP.y)
	if inf:
		inf.screamed.connect(func(): say(&"scream", true))
		inf.attack_started.connect(func(_k): say(&"snarl"))
		inf.damageable.damaged.connect(_on_hurt)
		inf.infected_died.connect(func(_i, _info): say(&"death", true))
		_last_pos = inf.global_position


## Plays a take of [param kind] at the variant's pitch; [param urgent] cuts off what it was saying.
func say(kind: StringName, urgent := false) -> bool:
	if inf == null or !is_inside_tree() or (inf.is_dead and kind != &"death") or !_heard(HEAR_RANGE):
		return false
	if mouth.playing and !urgent:
		return false
	if !_room_for(kind):
		return false
	_sounding.append(self)
	var s := inf.infected_settings()
	if person == &"":
		person = _whose()
	mouth.stream = stream(kind, person)
	mouth.pitch_scale = (s.voice_pitch if s else 1.0) * (0.86 if kind == &"growl" else 1.0)
	Ear.heard(mouth, VOICE_DB.get(kind, -6.0))
	mouth.play()
	last_kind = kind
	counts[kind] = int(counts.get(kind, 0)) + 1
	return true


## Whether one more [param kind] may be heard now.
func _room_for(kind: StringName) -> bool:
	_sounding = _sounding.filter(func(x): return is_instance_valid(x) and x != self and x.is_inside_tree() and x.mouth.playing)
	return _sounding.filter(func(x): return x.last_kind == kind).size() < int(AT_ONCE.get(kind, 3)) + int(_heard(CLOSE))


## The same for a step, which is counted.
func _room_for_step() -> bool:
	var now := Time.get_ticks_msec()
	_stepped = _stepped.filter(func(x): return now - x < 200)
	if _stepped.size() >= STEPS_AT_ONCE + int(_heard(CLOSE)):
		return false
	_stepped.append(now)
	return true


func _on_hurt(info: DamageInfo) -> void:
	var now := PlayClock.seconds()
	if inf.is_dead or now - _hurt_at < HURT_GAP:
		return
	_hurt_at = now
	say(&"hurt", true)


func _physics_process(delta: float) -> void:
	if inf == null or inf.is_dead or !inf.is_inside_tree() or inf.lod != Infected.Lod.FULL:
		_last_pos = inf.global_position if inf and inf.is_inside_tree() else _last_pos
		return
	# Groans while it is not hunting, growls while it is.
	var hunting : bool = inf.current_state() in HUNTING
	_next_growl = _next_growl - delta if hunting else randf_range(0.5, GROWL_GAP.x)
	if _next_growl <= 0.0 and PlayClock.seconds() - _growled_at >= GROWL_APART:
		_next_growl = randf_range(GROWL_GAP.x, GROWL_GAP.y)
		if say(&"growl"):
			_growled_at = PlayClock.seconds()
	_next_groan -= delta
	if _next_groan <= 0.0:
		_next_groan = randf_range(GROAN_GAP.x, GROAN_GAP.y)
		if !(inf.current_state() in [&"Chase", &"Attack", &"Stunned", &"Dead"]):
			say(&"groan")
	# Steps.
	var p := inf.global_position
	var d := Vector2(p.x - _last_pos.x, p.z - _last_pos.z).length()
	_last_pos = p
	if d > 2.0 or !inf.is_on_floor():   # a teleport or a fling is not a step
		_walked = 0.0
		return
	_walked += d
	var s := inf.infected_settings()
	if _walked >= (s.step_length if s else 0.75):
		_walked = 0.0
		if _heard(STEP_RANGE) and _room_for_step():
			var hit := inf.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.3, 0), p + Vector3(0, -0.6, 0), 1))
			last_step_surface = FootstepSurfaces.surface_of(get_tree(), hit)[0]
			feet.stream = FootstepSurfaces.steps(last_step_surface)
			feet.pitch_scale = 0.9 if s == null else clampf(0.75 + 0.15 * s.voice_pitch, 0.7, 1.0)
			Ear.heard(feet, HUNT_STEP_DB if hunting else STEP_DB, 0.0, mouth.global_position)
			feet.play()
			steps_played += 1


func _heard(range_m: float) -> bool:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	return cam != null and cam.global_position.distance_to(global_position) <= range_m
