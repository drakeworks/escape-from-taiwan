extends Node3D
class_name VehicleAudio
## A drivable car's sounds (WP-092 stage 4, D-178): the starter and then the engine loop while the engine runs
## (pitched by the speed and the throttle, louder under throttle), a door on getting in and out, and a crash on a
## damaging contact. On the World bus, so a car in the tunnel booms. A stowed car is silent.

const DIR := "res://assets/Audio/Vehicles/"
const IDLE_PITCH := 0.85
const PITCH_PER_KMH := 0.018
const PITCH_MAX := 2.6
const ENGINE_DB := -11.0
const THROTTLE_DB := 5.0
const LEVELS := {&"horn": -3.0, &"door": -3.0}          # (dB, where the caller says nothing)
const START_TIME := 0.8   # the starter cranks this long before the engine catches

var car : DrivableCar
var engine_player : AudioStreamPlayer3D
var fx_player : AudioStreamPlayer3D
var counts := {}
var running := false
var _start_left := 0.0


func _ready() -> void:
	car = get_parent() as DrivableCar
	engine_player = _make(ENGINE_DB)
	var small := car != null and car.body_kind == &"scooter"   # (WP-217: 125 cc, and the starter that nearly has it)
	var loop := load("res://assets/Audio/Taiwan/scooter_idle.ogg" if small else DIR + "engine.ogg") as AudioStreamOggVorbis
	if loop:
		loop = loop.duplicate() as AudioStreamOggVorbis
		loop.loop = true
	engine_player.stream = loop
	fx_player = _make(0.0)
	if car:
		car.entered.connect(func(_p):
			play(&"door")
			if car.fuel <= 0.0 and car.body_kind == &"scooter":
				play(&"no_start", -3.0))
		car.exited.connect(func(_p): play(&"door"))
		car.crashed.connect(func(strength: float): play(&"crash", clampf(-10.0 + strength, -10.0, 6.0)))


func _make(db: float) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.bus = &"World"
	p.unit_size = 8.0
	p.max_distance = 90.0
	add_child(p)
	Ear.level(p, db)
	return p


func play(name: StringName, db := 0.0) -> void:
	counts[name] = int(counts.get(name, 0)) + 1
	var s := load("res://assets/Audio/Taiwan/scooter_start_fail.ogg" if name == &"no_start" else DIR + String(name) + ".ogg") as AudioStream
	if s == null or !is_inside_tree():
		return
	fx_player.stream = s
	Ear.level(fx_player, db + float(LEVELS.get(name, 0.0)))
	fx_player.play()


## The engine's pitch for a speed (km/h) and throttle (−1..1).
static func engine_pitch(kmh: float, throttle: float) -> float:
	return clampf(IDLE_PITCH + kmh * PITCH_PER_KMH + absf(throttle) * 0.25, IDLE_PITCH, PITCH_MAX)


func _process(delta: float) -> void:
	if car == null:
		return
	var on := car.engine_on and !car.stowed
	if on and !running:
		running = true
		_start_left = START_TIME
		play(&"start", -4.0)
	elif !on and running:
		running = false
		engine_player.stop()
	if !running:
		return
	if _start_left > 0.0:
		_start_left -= delta
		if _start_left > 0.0:
			return
	if !engine_player.playing:
		engine_player.play()
	engine_player.pitch_scale = engine_pitch(car.speed_kmh(), car.throttle_input)
	Ear.level(engine_player, ENGINE_DB + absf(car.throttle_input) * THROTTLE_DB)
