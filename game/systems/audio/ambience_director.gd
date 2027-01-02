extends Node
## WP-092 stage 1 (D-175): the ambience of every place, and the space the world's sounds ring in.
## Autoload "AmbienceDirector". Four times a second it looks at where the camera is and chooses:
## - the bed (assets/Audio/Ambience/beds, tools/audio/make_beds.py): the region's outdoor bed (city, harbour,
##   airport), or a site's own (the MRT's tunnels below the street, Xinyi General and the Nangang lab indoors, the
##   night market under its awnings or not), or a room's (interior) under a roof;
## - the outside heard from inside: under a roof, the outdoor bed keeps playing quietly through a low-pass bus
##   ("AmbienceMuffled");
## - the night layer (insects) outdoors between 19:00 and 05:30;
## - the space: outdoor, interior or tunnel, which sets the reverb of the "World" bus that spatial world sounds use.
## - what the place sounds like close by (NearCity, WP-217): geckos, a shutter, somebody's wok, cicadas that stop;
## - what the city still sounds like far off (FarCity, WP-206): sirens, a helicopter, shots, thunder.
## Beds cross-fade over FADE seconds. Buses (default_bus_layout.tres): Ambience and World send to SFX, so the SFX
## slider sets them; AmbienceMuffled sends to Ambience. Outside a region (menus, the prologue) the same rules run
## with no region bed: a room under a roof, else silence.

const BEDS_DIR := "res://assets/Audio/Ambience/beds/"
const FADE := 2.5
const BED_DB := -6.0
const OUTSIDE_DB := -13.0
const NIGHT_DB := -9.0
const SILENT_DB := -60.0
const TICK := 0.25

## Region id -> its outdoor bed.
const REGION_BEDS := {&"taipei": &"city", &"new_taipei": &"city", &"tamsui": &"harbour", &"keelung": &"harbour", &"songshan": &"airport"}
## A site (the class of a navigation baker's parent) -> [its bed, when: "below" street level, "indoors", or "open":
## anywhere in it, an open-air place whose canopies and awnings do not make it a room.
const SITE_BEDS := {"MrtStation": [&"tunnel", "below"], "XinyiHospital": [&"hospital", "indoors"], "NangangLab": [&"lab", "indoors"],
	"NightMarket": [&"market", "open"]}
## Below this height a site's "below" bed applies (street level is about 0 in every region).
const BELOW_Y := -1.5
## Space -> World bus reverb [room_size, damping, wet, predelay_msec].
const SPACES := {&"outdoor": [0.25, 0.7, 0.08, 20.0], &"interior": [0.45, 0.5, 0.22, 12.0], &"tunnel": [0.85, 0.25, 0.24, 60.0]}

var bed : StringName = &""
var outside : StringName = &""
var night := false
var space : StringName = &"outdoor"
var region : StringName = &""
var site := ""
var indoors := false

var far : FarCity
var near : NearCity
var _players := {}            # "bed" / "bed_b" / "outside" / "night" -> AudioStreamPlayer
var _active := "bed"
var _streams := {}
var _t := 0.0
var _scene : Node = null
var _bakers : Array = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for k in ["bed", "bed_b", "outside", "night"]:
		var p := AudioStreamPlayer.new()
		p.name = k
		p.bus = &"AmbienceMuffled" if k == "outside" else &"Ambience"
		p.volume_db = SILENT_DB
		add_child(p)
		_players[k] = p
	far = FarCity.new()
	far.name = "FarCity"
	add_child(far)
	near = NearCity.new()
	near.name = "NearCity"
	add_child(near)


## The bed's stream, looped.
func stream(name: StringName) -> AudioStream:
	if name == &"":
		return null
	if !_streams.has(name):
		var s := load(BEDS_DIR + String(name) + ".ogg") as AudioStreamOggVorbis
		if s:
			s = s.duplicate()
			s.loop = true
		_streams[name] = s
	return _streams[name]


## What the place at [param pos] should sound like: {bed, outside, night, space, region, site, indoors}.
func evaluate(pos: Vector3, scene: Node = null) -> Dictionary:
	scene = scene if scene else get_tree().current_scene
	var reg : StringName = &""
	if scene and has_node("/root/RegionManager"):
		var def = get_node("/root/RegionManager").region_for_scene(scene.scene_file_path)
		reg = def.id if def else &""
	var inside := under_roof(pos)
	var s := ""
	var site_bed : StringName = &""
	for b in _site_bakers(scene):
		var box : AABB = (b.global_transform * b.bake_bounds).grow(2.0)
		if !box.has_point(pos):
			continue
		var cls := _site_class(b.get_parent())
		if !SITE_BEDS.has(cls):
			continue
		var rule : Array = SITE_BEDS[cls]
		if (rule[1] == "below" and pos.y < BELOW_Y) or (rule[1] == "indoors" and inside) or rule[1] == "open":
			s = cls
			site_bed = rule[0]
			if rule[1] == "open":
				inside = false
			break
	var outdoor_bed : StringName = REGION_BEDS.get(reg, &"")
	var out := {"region": reg, "site": s, "indoors": inside or site_bed == &"tunnel"}
	if site_bed != &"":
		out.bed = site_bed
	elif inside:
		out.bed = &"interior"
	else:
		out.bed = outdoor_bed
	out.outside = outdoor_bed if out.indoors and site_bed != &"tunnel" else &""
	out.space = &"tunnel" if site_bed == &"tunnel" else (&"interior" if out.indoors else &"outdoor")
	var hour := _hour()
	out.night = !out.indoors and outdoor_bed != &"" and (hour >= 19.0 or hour < 5.5)
	return out


func _process(delta: float) -> void:
	_t += delta
	if _t >= TICK:
		_t = 0.0
		_update()
	_fade(delta)


func _update() -> void:
	var cam := get_viewport().get_camera_3d()
	var scene := get_tree().current_scene
	if cam == null or scene == null or !(scene is Node3D):
		_apply({"bed": &"", "outside": &"", "night": false, "space": &"outdoor", "region": &"", "site": "", "indoors": false})
		far.tick(TICK, Vector3.ZERO, false, false)
		near.tick(TICK, Vector3.ZERO, &"", false, false, 12.0)
		return
	_apply(evaluate(cam.global_position, scene))
	var sky := Weather.find(get_tree())
	far.tick(TICK, cam.global_position, region != &"" and !indoors and bed != &"" and !get_tree().paused, night, sky.rain if sky else 0.0)
	if !get_tree().paused:
		near.tick(TICK, cam.global_position, region, indoors, cam.global_position.y < BELOW_Y, _hour(), sky.rain if sky else 0.0, float(sky.get("wind")) if sky and sky.get("wind") is float else 0.0)


func _apply(e: Dictionary) -> void:
	region = e.region
	site = e.site
	indoors = e.indoors
	night = e.night
	if e.bed != bed:
		bed = e.bed
		var next := "bed_b" if _active == "bed" else "bed"
		var p : AudioStreamPlayer = _players[next]
		p.stream = stream(bed)
		if p.stream:
			p.volume_db = SILENT_DB
			p.play(randf() * 20.0)
		else:
			p.stop()
		_active = next
	if e.outside != outside:
		outside = e.outside
		var o : AudioStreamPlayer = _players.outside
		o.stream = stream(outside)
		if o.stream:
			o.play(randf() * 20.0)
	var np : AudioStreamPlayer = _players.night
	if night and !np.playing:
		np.stream = stream(&"night")
		np.play(randf() * 20.0)
	if e.space != space:
		space = e.space
		_set_space(space)


func _fade(delta: float) -> void:
	var step := (60.0 / FADE) * delta
	var want := {"bed": SILENT_DB, "bed_b": SILENT_DB, "outside": OUTSIDE_DB if outside != &"" else SILENT_DB, "night": NIGHT_DB if night else SILENT_DB}
	if bed != &"":
		want[_active] = BED_DB
	for k in want:
		var p : AudioStreamPlayer = _players[k]
		p.volume_db = move_toward(p.volume_db, want[k], step)
		if p.playing and p.volume_db <= SILENT_DB + 0.01 and want[k] <= SILENT_DB:
			p.stop()


## The World bus's reverb for a space (outdoor, interior, tunnel).
func _set_space(s: StringName) -> void:
	var idx := AudioServer.get_bus_index(&"World")
	if idx < 0:
		return
	for i in AudioServer.get_bus_effect_count(idx):
		var fx := AudioServer.get_bus_effect(idx, i)
		if fx is AudioEffectReverb:
			var v : Array = SPACES[s]
			fx.room_size = v[0]
			fx.damping = v[1]
			fx.wet = v[2]
			fx.predelay_msec = v[3]


## The level a player hears now (dB), for tests: "bed" (the active bed), "outside", "night".
func level(which: String) -> float:
	var k := _active if which == "bed" else which
	return (_players[k] as AudioStreamPlayer).volume_db if (_players[k] as AudioStreamPlayer).playing else SILENT_DB


func playing_stream(which: String) -> AudioStream:
	var k := _active if which == "bed" else which
	return (_players[k] as AudioStreamPlayer).stream


## Under a roof: no open sky above [param pos] (five rays, 40 m up, as the rain uses), or inside Taipei 101.
func under_roof(pos: Vector3) -> bool:
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer")
	if streamer and streamer.has_method("player_inside") and streamer.player_inside():
		return true
	var scene := get_tree().current_scene
	if scene == null or !(scene is Node3D):
		return false
	var space_state := (scene as Node3D).get_world_3d().direct_space_state
	for o in [Vector3.ZERO, Vector3(1.5, 0, 0), Vector3(-1.5, 0, 0), Vector3(0, 0, 1.5), Vector3(0, 0, -1.5)]:
		var from : Vector3 = pos + o
		var q := PhysicsRayQueryParameters3D.create(from, from + Vector3(0, 40, 0), 1)
		q.hit_back_faces = true
		if space_state.intersect_ray(q).is_empty():
			return false
	return true


func _hour() -> float:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	return float(env.time_of_day) if env and "time_of_day" in env else 12.0


func _site_bakers(scene: Node) -> Array:
	if scene != _scene:
		_scene = scene
		_bakers = scene.find_children("*", "NavigationAutoBaker", true, false) if scene else []
	return _bakers.filter(func(b): return is_instance_valid(b))


static var _classes := {}   # script path -> class_name (Godot 4.2 has no Script.get_global_name)


static func _site_class(n: Node) -> String:
	if _classes.is_empty():
		for c in ProjectSettings.get_global_class_list():
			_classes[c.path] = String(c["class"])
	var s := n.get_script() as Script
	while s:
		if _classes.has(s.resource_path):
			return _classes[s.resource_path]
		s = s.get_base_script()
	return String(n.name)
