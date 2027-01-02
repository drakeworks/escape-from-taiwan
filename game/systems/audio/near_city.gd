class_name NearCity
extends Node3D
## WP-217: what Taiwan sounds like close by: the owner's sounds (assets/Audio/Taiwan) in the places they belong to. A child of AmbienceDirector, which
## tells it where Zhen is ([method tick], four times a second). Three kinds:
## - **Now and then** ([constant ROWS]): one sound from somewhere near, by region, hour and weather: a gecko on the wall, a shutter in the wind, a scooter
##   two streets off.
## - **There** ([constant PLACES]): a sound that belongs to one spot and is heard only near it: a wok in the camp's kitchen, the wooden fish before the altar,
##   somebody's mahjong behind a wall.
## - **Cicadas**, by day, wherever there is a tree: they stop when something loud happens (a shot, a scream), and that silence is worth hearing.
## The air-raid siren is far off, and rare (three nights in the whole story). Nothing here is a noise the infected hear.

const DIR := "res://assets/Audio/Taiwan/"
const FIRST := 18.0
## id: [files, hours (from, to), regions (none: all), seconds between (from, to), metres off (from, to), height, level (dB), where, seconds it lasts (0: its own
## length), weight in rain]. Where: "out", "in", "any".
const ROWS := {
	&"gecko": [["gecko_0", "gecko_1", "gecko_2"], Vector2(18.3, 5.6), [], Vector2(45, 150), Vector2(3, 8), 2.3, -9.0, "any", 0.0, 0.3],
	&"frogs": [["frogs"], Vector2(18.8, 4.8), [], Vector2(120, 300), Vector2(14, 26), 0.2, -15.0, "out", 13.0, 3.0],
	&"ac_drip": [["ac_drip"], Vector2(0.0, 24.0), [&"taipei", &"new_taipei"], Vector2(110, 260), Vector2(3, 6), 1.2, -13.0, "out", 11.0, 0.2],
	&"shutter": [["shutter_bang_0", "shutter_bang_1", "shutter_bang_2"], Vector2(0.0, 24.0), [], Vector2(130, 320), Vector2(12, 26), 1.4, -10.0, "out", 0.0, 3.0],
	&"scooter": [["scooter_pass_0", "scooter_pass_1"], Vector2(6.0, 20.0), [&"taipei", &"new_taipei", &"keelung"], Vector2(260, 620), Vector2(48, 80), 1.0, -13.0, "out", 0.0, 0.3],
	&"three_wheeler": [["three_wheeler_pass"], Vector2(5.5, 18.5), [&"taipei", &"new_taipei", &"tamsui"], Vector2(420, 900), Vector2(45, 75), 1.0, -13.0, "out", 0.0, 0.3],
	# A tape on a slow truck, two streets off, that nobody has switched off: screens and window panes by day, rice dumplings by night.
	&"vendor_repair": [["vendor_repair"], Vector2(9.0, 16.5), [&"taipei", &"new_taipei"], Vector2(700, 1500), Vector2(42, 65), 2.0, -14.0, "out", 24.0, 0.2],
	&"vendor_dumplings": [["vendor_dumplings"], Vector2(20.5, 23.8), [&"taipei", &"new_taipei"], Vector2(700, 1500), Vector2(42, 65), 2.0, -14.0, "out", 22.0, 0.2],
	&"alarm": [["scooter_alarm"], Vector2(0.0, 24.0), [&"taipei", &"new_taipei", &"keelung"], Vector2(600, 1300), Vector2(38, 60), 1.0, -16.0, "out", 13.0, 0.4],
	&"buzzer": [["door_buzzer"], Vector2(20.0, 4.0), [&"taipei", &"new_taipei"], Vector2(500, 1100), Vector2(8, 16), 1.5, -16.0, "out", 0.0, 0.5],
	&"firecrackers": [["firecrackers"], Vector2(17.0, 23.0), [&"new_taipei", &"keelung"], Vector2(500, 1100), Vector2(70, 110), 1.0, -13.0, "out", 0.0, 0.0],
	&"drum": [["temple_drum_0", "temple_drum_1"], Vector2(17.0, 19.0), [&"new_taipei"], Vector2(30, 70), Vector2(40, 60), 2.0, -14.0, "out", 0.0, 0.5],
}
## [region, files, the spot, hours, metres it carries, level (dB), needs (flags; "!x": not), seconds between (0: it goes on by itself)].
const PLACES := [
	# The camp of the Linjiang night market: supper, tea again since the barricade held, a table of mahjong in the evening.
	[&"taipei", ["wok"], Vector3(-672.0, 1.1, -11.2), Vector2(17.0, 20.5), 17.0, -9.0, ["a2_maya_met"], 0.0],
	[&"taipei", ["frying"], Vector3(-668.6, 1.1, -11.4), Vector2(16.5, 21.0), 13.0, -12.0, ["a2_maya_met"], 0.0],
	[&"taipei", ["tea_shaker", "cup_sealer", "tea_shaker"], Vector3(-664.4, 1.1, -11.6), Vector2(10.0, 21.0), 14.0, -8.0, ["a2_market_done"], 14.0],
	[&"taipei", ["mahjong"], Vector3(-682.0, 0.9, -1.0), Vector2(19.5, 1.0), 14.0, -10.0, ["a2_market_done"], 0.0],
	# Anhe's lanes: behind a wall on the second floor, every night. Nobody has ever found the door.
	[&"taipei", ["mahjong_wall"], Vector3(-634.0, 5.2, 172.0), Vector2(20.5, 2.5), 20.0, -9.0, [], 0.0],
	# Lulu's studio has the only air conditioner in the city that still runs: it can be heard from the lane.
	[&"taipei", ["window_ac"], Vector3(-616.0, 10.6, 157.4), Vector2(0.0, 24.0), 15.0, -13.0, [], 0.0],
	# Zhen's kitchen: the rice is done; a wok, when Ah-Hui cooks.
	[&"taipei", ["rice_cooker"], Vector3(-26.3, 10.4, 160.6), Vector2(17.4, 18.4), 9.0, -6.0, ["a1_hui_home", "!a2_kitchen_closed"], 900.0],
	[&"taipei", ["frying"], Vector3(-26.4, 10.2, 159.6), Vector2(17.0, 18.0), 9.0, -15.0, ["a1_hui_home", "!a2_kitchen_closed"], 0.0],
	# The station, when its gate has been cranked open: a train is announced that will not come. Once an hour at most.
	[&"taipei", ["mrt_arrival", "mrt_arrival", "mrt_door"], Vector3(-190.0, -9.0, 75.0), Vector2(0.0, 24.0), 42.0, -9.0, ["mrt_gate_open"], 1500.0],
	# The Watch's temple in Yonghe: the wooden fish before the altar, the gong on the hour of the evening rice.
	[&"new_taipei", ["wooden_fish"], Vector3(-230.0, 1.4, 78.0), Vector2(5.0, 21.0), 24.0, -9.0, [], 0.0],
	[&"new_taipei", ["temple_gong"], Vector3(-224.0, 2.0, 76.0), Vector2(17.5, 18.5), 60.0, -8.0, [], 700.0],
	[&"new_taipei", ["wok"], Vector3(-205.0, 1.1, 40.0), Vector2(16.5, 19.5), 18.0, -9.0, [], 0.0],
	# Keelung's temple market.
	[&"keelung", ["wooden_fish"], Vector3(65.0, 1.4, 118.0), Vector2(5.0, 20.0), 20.0, -10.0, [], 0.0],
	[&"keelung", ["frying"], Vector3(57.0, 1.1, 98.0), Vector2(16.0, 22.0), 15.0, -11.0, ["a3_fei_met"], 0.0],
]
## Regions with trees enough for cicadas, by day; how loud.
const CICADAS := {&"taipei": -19.0, &"new_taipei": -18.0, &"tamsui": -16.0, &"songshan": -20.0}
const HUSH := 38.0                 # seconds they are silent after something loud
const LOUD := 28.0                 # a noise that carries this far is loud to them
const AWAY := 70.0
## Story flag -> the night it is heard on: the siren, very far off (once each).
const SIRENS := ["a2_done", "a3_crossed", "a4_last_night_started"]

var enabled := true
var last : StringName = &""
var played := 0
var next_in := {}
var cicadas := AudioStreamPlayer3D.new()
var siren := AudioStreamPlayer3D.new()
var roof := AudioStreamPlayer.new()          # rain on a tin roof, the wind of a typhoon
var hush := 0.0
var spots := {}                              # index of PLACES -> AudioStreamPlayer3D
var _spot_in := {}
var _one := {}                               # id -> AudioStreamPlayer3D
var _streams := {}
var _rng := RandomNumberGenerator.new()
var _region : StringName = &""


func _ready() -> void:
	_rng.randomize()
	for p : AudioStreamPlayer3D in [cicadas, siren]:
		p.bus = &"Ambience"
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		p.panning_strength = 1.2
		add_child(p)
	cicadas.name = "Cicadas"
	siren.name = "Siren"
	roof.name = "Roof"
	roof.bus = &"Ambience"
	add_child(roof)
	var ns := get_node_or_null(^"/root/NoiseSystem")
	if ns:
		ns.noise_emitted.connect(_on_noise)


func stream(what: String) -> AudioStream:
	if !_streams.has(what):
		_streams[what] = load(DIR + what + ".ogg")
	return _streams[what]


static func in_hours(h: Vector2, hour: float) -> bool:
	return (hour >= h.x and hour < h.y) if h.x < h.y else (hour >= h.x or hour < h.y)


func _flag(f: String) -> bool:
	var mm := get_node_or_null(^"/root/MissionManager")
	if f == "a2_kitchen_closed":
		return mm != null and bool(mm.get_flag("a2_kitchen_shut", false)) and !bool(mm.get_flag("a2_kitchen_open", false))
	return mm != null and bool(mm.get_flag(f, false))


func _needs(list: Array) -> bool:
	return list.all(func(f): return !_flag(String(f).substr(1)) if String(f).begins_with("!") else _flag(f))


## Called by the director: [param at] the ears, [param region] ("" outside one), [param indoors], the [param hour], [param rain] and [param wind] 0..1.
func tick(delta: float, at: Vector3, region: StringName, indoors: bool, below: bool, hour: float, rain := 0.0, wind := 0.0) -> void:
	if region != _region:
		_region = region
		next_in.clear()
		for i in spots.keys():
			spots[i].queue_free()
		spots.clear()
		_spot_in.clear()
	var on := region != &"" and enabled
	_cicadas(delta, at, on and !indoors and !below, hour, rain)
	_the_siren(on and !indoors and !below, at, hour)
	_the_roof(delta, on and !below, indoors, rain, wind)
	if !on:
		return
	_places(delta, at, hour)
	if below:
		return
	for id : StringName in ROWS:
		var r : Array = ROWS[id]
		if !next_in.has(id):
			next_in[id] = FIRST + _rng.randf_range(0.0, (r[3] as Vector2).y * 0.6)
		next_in[id] -= delta * (lerpf(1.0, float(r[9]), clampf(rain * 1.4, 0.0, 1.0)) if rain > 0.0 else 1.0)
		if next_in[id] > 0.0:
			continue
		next_in[id] = _rng.randf_range((r[3] as Vector2).x, (r[3] as Vector2).y)
		if in_hours(r[1], hour) and ((r[2] as Array).is_empty() or (r[2] as Array).has(region)) and (r[7] == "any" or (r[7] == "in") == indoors):
			start(id, at)


## One of [constant ROWS], somewhere round [param at].
func start(id: StringName, at: Vector3) -> void:
	var r : Array = ROWS[id]
	last = id
	played += 1
	var a := _rng.randf() * TAU
	var d := _rng.randf_range((r[4] as Vector2).x, (r[4] as Vector2).y)
	var p := _player(id)
	p.global_position = Vector3(at.x + cos(a) * d, at.y - 1.5 + float(r[5]), at.z + sin(a) * d)
	p.unit_size = maxf(d * 0.7, 3.0)
	p.max_distance = d * 4.0
	p.stream = stream((r[0] as Array)[_rng.randi() % (r[0] as Array).size()])
	Ear.heard(p, float(r[6]), 4.0)
	p.pitch_scale = _rng.randf_range(0.95, 1.05)
	p.play()
	if float(r[8]) > 0.0:   # (a loop: it goes on for a while, and fades)
		var tw := create_tween()
		tw.tween_interval(float(r[8]) - 2.0)
		tw.tween_property(p, "volume_db", -50.0, 2.0)
		tw.tween_callback(p.stop)


func _player(id: StringName) -> AudioStreamPlayer3D:
	if !_one.has(id):
		var p := AudioStreamPlayer3D.new()
		p.name = String(id)
		p.bus = &"World"
		p.top_level = true
		add_child(p)
		_one[id] = p
	return _one[id]


func _places(delta: float, at: Vector3, hour: float) -> void:
	for i in PLACES.size():
		var r : Array = PLACES[i]
		var on : bool = r[0] == _region and at.distance_to(r[2]) < float(r[4]) * 1.6 and in_hours(r[3], hour) and _needs(r[6])
		if !on:
			if spots.has(i) and spots[i].playing and float(r[7]) == 0.0:
				spots[i].stop()
			continue
		if !spots.has(i):
			var p := AudioStreamPlayer3D.new()
			p.name = "Spot%d" % i
			p.bus = &"World"
			p.top_level = true
			p.unit_size = float(r[4]) * 0.32
			p.max_distance = float(r[4]) * 1.6
			Ear.level(p, float(r[5]), 5.0)
			add_child(p)
			p.global_position = r[2]
			spots[i] = p
			_spot_in[i] = _rng.randf_range(1.0, 4.0)
		var s : AudioStreamPlayer3D = spots[i]
		_spot_in[i] = float(_spot_in[i]) - delta
		if s.playing or float(_spot_in[i]) > 0.0:
			continue
		s.stream = stream((r[1] as Array)[_rng.randi() % (r[1] as Array).size()])
		s.play(_rng.randf() * 3.0 if float(r[7]) == 0.0 else 0.0)
		_spot_in[i] = float(r[7]) * _rng.randf_range(0.7, 1.3)
		played += 1
		last = StringName((r[1] as Array)[0])


#region The cicadas, the siren, the roof
func _cicadas(delta: float, at: Vector3, on: bool, hour: float, rain: float) -> void:
	hush = maxf(hush - delta, 0.0)
	var want : bool = on and CICADAS.has(_region) and hour >= 6.0 and hour < 18.6 and rain < 0.2
	if want and !cicadas.playing:
		cicadas.stream = stream("cicadas")
		cicadas.volume_db = -60.0
		cicadas.play(_rng.randf() * 11.0)
	if !cicadas.playing:
		return
	cicadas.global_position = at + Vector3(22.0, 7.0, -14.0)
	var level : float = CICADAS.get(_region, -20.0) if want and hush <= 0.0 else -60.0
	cicadas.volume_db = move_toward(cicadas.volume_db, level, delta * (6.0 if level > cicadas.volume_db else 60.0))
	if !want and cicadas.volume_db <= -59.0:
		cicadas.stop()


## Something loud near by: they stop all at once.
func _on_noise(e: NoiseEvent) -> void:
	if e.radius < LOUD or !cicadas.playing or hush > 0.0 or cicadas.volume_db < -40.0:
		if e.radius >= LOUD and hush > 0.0:
			hush = HUSH
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.global_position.distance_to(e.position) > maxf(e.radius, AWAY):
		return
	hush = HUSH
	var p := _player(&"cicadas_stop")
	p.bus = &"Ambience"
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	p.global_position = cicadas.global_position
	p.stream = stream("cicadas_stop")
	p.volume_db = cicadas.volume_db + 1.0
	cicadas.volume_db = -60.0
	p.play()


## Very far off, on the night after each of three things; and its all-clear, twenty minutes later, which nobody has sounded since.
func _the_siren(on: bool, at: Vector3, hour: float) -> void:
	if !on or siren.playing or !in_hours(Vector2(19.5, 3.0), hour):
		return
	for f in SIRENS:
		if _flag(f) and !_flag("siren/" + f):
			get_node(^"/root/MissionManager").set_flag("siren/" + f, true)
			siren.stream = stream("air_raid_far")
			siren.global_position = at + Vector3(-60.0, 20.0, 40.0)
			siren.volume_db = -22.0
			siren.play()
			last = &"air_raid_far"
			var tw := create_tween()
			tw.tween_property(siren, "volume_db", -14.0, 9.0)
			tw.tween_interval(20.0)
			tw.tween_property(siren, "volume_db", -40.0, 9.0)
			tw.tween_callback(siren.stop)
			return


func _the_roof(delta: float, on: bool, indoors: bool, rain: float, wind: float) -> void:
	var what := "typhoon" if on and wind > 0.75 and rain > 0.5 else "tin_rain" if on and indoors and rain > 0.35 else ""
	var level := -60.0
	if what == "typhoon":
		level = -12.0 if !indoors else -17.0
	elif what == "tin_rain":
		level = lerpf(-24.0, -15.0, clampf(rain, 0.0, 1.0))
	if what != "" and (!roof.playing or roof.stream != stream(what)) and roof.volume_db <= -45.0:
		roof.stream = stream(what)
		roof.volume_db = -50.0
		roof.play(_rng.randf() * 8.0)
	elif what != "" and roof.playing and roof.stream != stream(what):
		level = -60.0
	roof.volume_db = move_toward(roof.volume_db, level, delta * 14.0)
	if roof.playing and roof.volume_db <= -58.0:
		roof.stop()
#endregion
