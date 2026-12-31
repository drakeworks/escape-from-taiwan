class_name EndFilm
extends CanvasLayer
## The ending, watched before it is read (WP-212 stage 3, D-285): half a minute to a minute of the way out Zhen took, played on a
## stage of its own ([EndStage]) in a viewport over the game, with its lines and sounds, before EndCard's pages. Which film is
## [method pick]'s: the deck, the tenth night, the Orient Star, the Golden Harvest (sung, silent, or with her hold shut), over the
## tower, the mirror, the shutter going up, the lab, the night shift. If Penglai was exposed, Lulu reads its papers over it.
## Skip: the button, or Escape, or B on a gamepad. Reduced motion: the camera stands still.

signal finished

## Off: EndCard goes straight to its pages, as before WP-212.
static var enabled := true
const SOUNDS := "res://assets/Audio/Story/"
const BEDS := "res://assets/Audio/Ambience/beds/"

var ending : Ending
var film := ""
var stage : EndStage
var over := false
## The recorded lines played, in order (tests; EndCard keeps them).
var played : Array[String] = []
var shots := 0
var _view : SubViewport
var _shade : ColorRect
var _voice : AudioStreamPlayer
var _bed : AudioStreamPlayer
var _skip : Button
var _was_3d := false


static func pick(e: Ending) -> String:
	match e.route:
		&"ship":
			return "tenth_night" if e.f("a3_line_nobody") else "deck"
		&"freighter":
			return "orient"
		&"boat":
			return "hold" if e.f("a3_chen_hold_shut") else "harvest"
		&"plane":
			return "tower" if e.good else "mirror"
		&"stay":
			return "opening" if e.good else "lab"
		Ending.NIGHT_SHIFT:
			return "night_shift"
	return ""


static func play(parent: Node, e: Ending) -> EndFilm:
	var n := EndFilm.new()
	n.name = "EndFilm"
	n.ending = e
	n.film = pick(e)
	parent.add_child(n)
	return n


func _ready() -> void:
	layer = 29
	process_mode = Node.PROCESS_MODE_ALWAYS
	var box := SubViewportContainer.new()
	box.stretch = true
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(box)
	_view = SubViewport.new()
	_view.own_world_3d = true
	_view.msaa_3d = get_viewport().msaa_3d
	_view.scaling_3d_scale = get_viewport().scaling_3d_scale
	_view.audio_listener_enable_3d = false
	box.add_child(_view)
	stage = EndStage.new()
	_view.add_child(stage)
	for k in 2:   # the bars of a film, above and below
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.set_anchors_preset(Control.PRESET_TOP_WIDE if k == 0 else Control.PRESET_BOTTOM_WIDE)
		bar.anchor_bottom = 0.085 if k == 0 else 1.0
		bar.anchor_top = 0.0 if k == 0 else 0.915
		bar.offset_top = 0.0
		bar.offset_bottom = 0.0
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bar)
	_shade = ColorRect.new()
	_shade.color = Color.BLACK
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)
	_skip = Button.new()
	_skip.text = "Skip"
	_skip.flat = true
	_skip.modulate = Color(1, 1, 1, 0.55)
	_skip.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_skip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_skip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_skip.offset_right = -28.0
	_skip.offset_bottom = -14.0
	_skip.pressed.connect(skip)
	add_child(_skip)
	_voice = AudioStreamPlayer.new()
	_voice.bus = VoiceLibrary.bus()
	add_child(_voice)
	_bed = AudioStreamPlayer.new()
	_bed.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
	add_child(_bed)
	_was_3d = get_viewport().disable_3d
	get_viewport().disable_3d = true   # nothing of the city is seen meanwhile
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_skip.grab_focus.call_deferred()
	_run.call_deferred()


func _exit_tree() -> void:
	if is_instance_valid(get_viewport()):
		get_viewport().disable_3d = _was_3d


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		skip()


func skip() -> void:
	if !over:
		_end()


func _run() -> void:
	if film == "" or !has_method("_" + film):
		_end()
		return
	await call("_" + film)
	if !over:
		await _fade(1.0, 2.2)
	_end()


func _end() -> void:
	if over:
		return
	over = true
	_voice.stop()
	_bed.stop()
	var subs := Subtitles.find(get_tree())
	if subs:
		subs.clear()
	finished.emit()


#region Tools
func _rest(sec: float) -> void:
	if !over and is_inside_tree():
		await get_tree().create_timer(0.02 if StorySequence.fast else sec, true).timeout


func _fade(to: float, sec: float) -> void:
	if over:
		return
	if StorySequence.fast:
		_shade.color.a = to
		return
	var t := create_tween()
	t.tween_property(_shade, "color:a", to, sec)
	await t.finished


## A new picture: [param n]th (tests, pictures).
func _shot(from: Vector3, look: Vector3, to := Vector3.INF, look_to := Vector3.INF, sec := 0.0, fov := 45.0) -> void:
	if over:
		return
	shots += 1
	stage.shot(from, look, to, look_to, sec, fov)


## A cut through black.
func _cut() -> void:
	await _fade(1.0, 0.9)
	await _rest(0.5)


func _bed_of(path: String, db := -8.0) -> void:
	var s := load(path) as AudioStream
	if s is AudioStreamOggVorbis:
		s = s.duplicate()
		(s as AudioStreamOggVorbis).loop = true
	_bed.stream = s
	_bed.volume_db = db
	_bed.play()


## One sound over the film; returns its length.
func _sound(path: String, db := 0.0) -> float:
	if over or !is_inside_tree():
		return 0.0
	var s := load(path) as AudioStream
	var a := AudioStreamPlayer.new()
	a.stream = s
	a.volume_db = db
	a.bus = _bed.bus
	add_child(a)
	a.finished.connect(a.queue_free)
	a.play()
	return s.get_length()


func _line(id: String, after := 0.5) -> void:
	if over or !is_inside_tree():
		return
	played.append(id)
	var info := VoiceLibrary.line(id)
	var s := VoiceLibrary.stream(id)
	var subs := Subtitles.get_or_make(get_tree())
	if subs and !info.is_empty():
		subs.process_mode = Node.PROCESS_MODE_ALWAYS
		subs.show_line(String(info.get("speaker", "")), String(info.get("subtitle", "")))
	if s:
		_voice.stream = s
		_voice.play()
		await _rest(s.get_length())
	if subs and !over:
		subs.clear()
	await _rest(after)


func _knock() -> void:
	if over:
		return
	played.append(Ending.KNOCK)
	var subs := Subtitles.get_or_make(get_tree())
	if subs:
		subs.process_mode = Node.PROCESS_MODE_ALWAYS
		subs.show_line("", "(Three knocks, from inside the hull.)")
	await _rest(_sound(Ending.KNOCK, 2.0) + 0.4)
	if subs and !over:
		subs.clear()


## Lulu, if she had it to read: over the speakers, the wireless, whatever there is.
func _lulu() -> void:
	if ending.exposed:
		for id in Ending.EVIDENCE_LINES:
			await _line(id, 0.7)


func f(flag: String) -> bool:
	return ending.f(flag)


## Zhen's people, as far as they came: [key, look].
func _company() -> Array:
	var out := []
	for p in FinalChoice.PEOPLE:
		if f(p[2]) and !f("a4_stays_" + p[0]):
			out.append(p[0])
			if p[0] == "hui" and f("a2_jun_alive"):
				out.append("jun")
	return out
#endregion


## His umbrella has come along, if he got it back (WP-215): folded, in [param who]'s left hand.
func _umbrella(who: HumanoidVisual) -> void:
	if f("side_umbrella_back") and who:
		LocalNorth.in_hand(who)


#region The ship
## A ship's rail along x, the sea at -z far below it. [param boxes]: containers behind instead of the deckhouse.
func _rail(boxes: bool) -> void:
	var s := stage
	var steel := s.paint("deck", Color(0.15, 0.24, 0.20) if !boxes else Color(0.30, 0.12, 0.09), 0.62)
	var white := s.paint("white", Color(0.56, 0.57, 0.56), 0.6)
	var rail := s.paint("rail", Color(0.86, 0.85, 0.80), 0.4, 0.1)
	s.kit.box(steel, Vector3(0, -0.1, 2.2), Vector3(44, 0.2, 4.8))
	s.kit.box(white, Vector3(0, -0.02, -0.12), Vector3(44, 0.18, 0.10))
	for y in [0.38, 0.72, 1.06]:
		s.kit.tube(rail, Vector3(-22, y, 0), Vector3(22, y, 0), 0.030 if y > 1.0 else 0.016, 8)
	for k in 30:
		s.kit.tube(rail, Vector3(-21.75 + k * 1.5, 0, 0), Vector3(-21.75 + k * 1.5, 1.06, 0), 0.020, 8)
	if boxes:
		for k in 6:
			s.part("container_40", Vector3(-19.0 + k * 12.6 * 0.62, 0.0, 4.9), 0.0, [Color(0.42, 0.13, 0.10), Color(0.10, 0.24, 0.36), Color(0.36, 0.30, 0.12)][k % 3], 0.6)
			s.part("container_40", Vector3(-17.0 + k * 12.6 * 0.62, 2.6, 5.0), 0.0, [Color(0.12, 0.28, 0.22), Color(0.42, 0.13, 0.10), Color(0.26, 0.27, 0.28)][k % 3], 0.6)
	else:
		s.kit.box(white, Vector3(0, 1.55, 4.7), Vector3(44, 3.1, 0.2))
		s.kit.box(white, Vector3(0, 3.16, 3.4), Vector3(44, 0.14, 2.8))
		var lit := s.paint("lit", Color(1.0, 0.80, 0.50), 0.5, 0.0, 1.6)
		for k in 9:
			if k % 3 == 2:
				s.part("door_fire", Vector3(-16.5 + k * 4.0, 0.0, 4.60), PI, Color(0.40, 0.46, 0.46), 0.3)
			else:
				s.kit.box(rail, Vector3(-16.5 + k * 4.0, 1.62, 4.585), Vector3(0.96, 0.76, 0.05))
				s.kit.box(lit, Vector3(-16.5 + k * 4.0, 1.62, 4.575), Vector3(0.80, 0.60, 0.05))
		for x in [-9.0, 0.0, 9.0]:
			s.lamp(Vector3(x, 2.85, 3.6), Color(1.0, 0.82, 0.58), 1.6, 7.0)
	s.part("lifebuoy", Vector3(-2.6, 0.02, 0.08), 0.0, Color.WHITE, 0.2)


## The island, going: hills, and what lights there still are.
func _island(z: float, lights: int, col: Color) -> void:
	var s := stage
	var land := s.paint("land", col, 1.0)
	StreetKit.ridge(s.kit, land, z, -1500.0, 1500.0, [[-520.0, 150.0, 260.0], [60.0, 210.0, 330.0], [700.0, 120.0, 240.0]], 14.0, 3.0)
	var on := s.paint("shore", Color(1.0, 0.78, 0.48), 0.5, 0.0, 3.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for k in lights:
		s.kit.box(on, Vector3(rng.randf_range(-620.0, 620.0), rng.randf_range(2.0, 34.0) * rng.randf(), -z * -1.0 + 66.0), Vector3(1.6, 1.4, 0.4))


func _deck() -> void:
	var s := stage
	var together := ending.good
	s.light_up(Color(0.12, 0.17, 0.30), Color(0.86, 0.52, 0.34), Color(0.42, 0.44, 0.56), 0.55, Color(0.62, 0.44, 0.40), 0.0011, Color(1.0, 0.62, 0.38), 1.05, 7.0, 168.0)
	s.sea(Color(0.02, 0.04, 0.055), Color(0.16, 0.13, 0.12), 0.7, Vector3(0, -9.0, 0))
	_rail(false)
	_island(-820.0, 46, Color(0.10, 0.095, 0.12))
	s.built()
	var with := _company() if together else []
	var x := -0.55 * with.size() * 0.5
	_umbrella(s.person("zhen", &"character.zhen", Vector3(x, 0, 0.42), Vector3(x + 0.1, 0, -10), &"idle", 0.4))
	for i in with.size():
		var at := Vector3(x + 0.78 * (i + 1) - (1.55 * (i + 1) if i % 2 else 0.0), 0, 0.44 + 0.05 * (i % 3))
		s.person(with[i], EndStage.PEOPLE_LOOKS[with[i]], at, at + Vector3(0.25 * sin(i * 2.0), 0, -4), &"fold" if i % 3 == 1 else &"idle", 0.7 * i)
	var band := StreetKit.single("band_blue", Color.WHITE, 0.1)
	s.add_child(band)
	band.position = Vector3(x + 0.30, 1.105, 0.0)
	band.rotation = Vector3(0.0, 0.7, PI * 0.5)
	_bed_of(BEDS + "harbour.ogg", -10.0)
	_shot(Vector3(3.4, 1.95, 4.1), Vector3(-0.4, 1.35, -8.0), Vector3(1.7, 1.85, 3.5), Vector3(-0.3, 1.35, -8.0), 15.0, 52.0)
	await _fade(0.0, 1.8)
	await _line("a4_endings.ship", 0.4)
	await _rest(minf(_sound(SOUNDS + "ship_horn.ogg", -5.0), 5.0))
	await _rest(2.0)
	await _cut()
	_shot(Vector3(-2.6, 1.55, -1.5), Vector3(-0.6, 1.42, 0.45), Vector3(2.2, 1.55, -1.6), Vector3(0.5, 1.42, 0.45), 20.0 if ending.exposed else 10.0, 40.0)
	await _fade(0.0, 1.0)
	await _lulu()
	await _rest(3.0 if ending.exposed else 9.0)
	await _cut()
	_shot(band.position + Vector3(0.42, 0.16, 0.44), band.position + Vector3(-0.03, 0.0, -0.05), band.position + Vector3(0.30, 0.20, 0.52), band.position + Vector3(0, 0.02, -0.2), 7.0, 36.0)
	await _fade(0.0, 1.0)
	await _rest(5.5)


## The lights go out on one deck, and then on the next.
func _tenth_night() -> void:
	var s := stage
	s.light_up(Color.BLACK, Color.BLACK, Color(0.10, 0.12, 0.17), 0.30, Color(0.02, 0.02, 0.03), 0.02, Color.WHITE, 0.0, 40.0, 0.0)
	var wall := s.paint("panel", Color(0.70, 0.68, 0.60), 0.45)
	var wood := s.paint("wood", Color(0.33, 0.20, 0.12), 0.5)
	var carpet := s.paint("carpet", Color(0.12, 0.17, 0.26), 0.95)
	var top := s.paint("ceiling", Color(0.74, 0.73, 0.68), 0.8)
	var brass := s.paint("brass", Color(0.70, 0.55, 0.28), 0.35, 0.7)
	const L := 31.0
	s.kit.box(carpet, Vector3(0, -0.05, -L * 0.5 + 2.0), Vector3(1.9, 0.1, L + 4.0))
	s.kit.box(top, Vector3(0, 2.35, -L * 0.5 + 2.0), Vector3(1.9, 0.1, L + 4.0))
	for side in [-1.0, 1.0]:
		s.kit.box(wall, Vector3(side * 0.98, 1.55, -L * 0.5 + 2.0), Vector3(0.08, 1.6, L + 4.0))
		s.kit.box(wood, Vector3(side * 0.975, 0.38, -L * 0.5 + 2.0), Vector3(0.09, 0.76, L + 4.0))
		s.kit.tube(brass, Vector3(side * 0.88, 0.94, 3.0), Vector3(side * 0.88, 0.94, -L + 1.0), 0.022, 8)
		for k in 9:
			s.part("door_wood", Vector3(side * 0.93, 0, -0.6 - k * 3.6 + (0.5 if side > 0 else -0.5)), -side * PI * 0.5, Color(0.46, 0.30, 0.19), 0.15)
	s.kit.box(wall, Vector3(0, 1.2, -L + 0.6), Vector3(1.9, 2.4, 0.1))
	var tubes := []
	for k in 8:
		var z := -0.8 - k * 3.9
		s.kit.box(wall, Vector3(0, 2.262, z), Vector3(0.56, 0.05, 1.14))
		var glow := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.44, 0.02, 1.02)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.95, 0.96, 0.90)
		m.emission_enabled = true
		m.emission = Color(1.0, 0.95, 0.82)
		m.emission_energy_multiplier = 1.8
		b.material = m
		glow.mesh = b
		glow.position = Vector3(0, 2.225, z)
		s.add_child(glow)
		tubes.append(glow)
		s.lamp(Vector3(0, 2.0, z), Color(1.0, 0.93, 0.80), 1.05, 4.6)
	s.built()
	var wu := s.person("wu", &"character.mr_wu", Vector3(0.05, 0, -28.6), Vector3(0, 0, 5), &"idle", 0.3)
	s.band_on(wu)
	var more := []
	for k in 3:
		var n := s.person("other%d" % k, [&"character.neighbour_woman", &"character.porter", &"character.survivor_a"][k], Vector3([-0.42, 0.44, -0.30][k], 0, -29.8 - 0.7 * k), Vector3(0, 0, 5), &"idle", 0.9 * k)
		s.band_on(n)
		n.hide()
		more.append(n)
	_bed_of(BEDS + "interior.ogg", -12.0)
	_shot(Vector3(0.22, 1.52, 2.6), Vector3(0.0, 1.25, -12.0), Vector3(0.10, 1.50, 1.0), Vector3(0.0, 1.25, -12.0), 26.0, 38.0)
	await _fade(0.0, 1.6)
	if f("a3_wu_nothing"):
		await _line("a3_wu.07", 1.2)
	await _lulu()
	await _rest(2.4)
	for k in range(7, -1, -1):
		if over:
			return
		_sound(SOUNDS + "lamp_clack.ogg", -14.0 + (7 - k) * 1.4)
		s.lamps[k].light_energy = 0.0
		(tubes[k] as Node3D).hide()
		if k > 0:   # in the dark they come one lamp nearer
			var z := -0.8 - (k - 1) * 3.9 - 0.5
			wu.position = Vector3(0.05, 0, z)
			for i in more.size():
				(more[i] as Node3D).visible = k < 7 - i
				(more[i] as Node3D).position.z = z - 0.9 - 0.7 * i
		await _rest([0.0, 1.9, 1.6, 1.5, 1.6, 1.9, 2.2, 2.6][k] if k > 0 else 0.0)
	_shade.color.a = 1.0
	_bed.stop()
	await _rest(3.4)


## The Orient Star: Boss Fei at the rail, and what is below.
func _orient() -> void:
	var s := stage
	s.light_up(Color(0.22, 0.32, 0.46), Color(0.80, 0.66, 0.56), Color(0.52, 0.55, 0.62), 0.6, Color(0.66, 0.62, 0.62), 0.0016, Color(1.0, 0.80, 0.58), 1.3, 11.0, 200.0)
	s.sea(Color(0.02, 0.05, 0.065), Color(0.14, 0.16, 0.16), 0.75, Vector3(0, -7.0, 0))
	_rail(true)
	s.built()
	s.person("zhen", &"character.zhen", Vector3(-0.35, 0, 0.44), Vector3(-0.2, 0, -8), &"idle", 0.5)
	s.person("fei", &"character.fei", Vector3(0.75, 0, 0.50), Vector3(0.2, 0, -6), &"fold", 0.2)
	var with := _company()
	for i in mini(with.size(), 4):
		var at := Vector3(-3.4 - 0.9 * i, 0, 1.2 + 0.7 * (i % 2))
		s.person(with[i], EndStage.PEOPLE_LOOKS[with[i]], at, at + Vector3(-1.0, 0, -3.0 + i), &"idle", 0.6 * i)
	_bed_of(BEDS + "harbour.ogg", -9.0)
	_shot(Vector3(4.6, 1.75, -2.1), Vector3(0.3, 1.45, 0.45), Vector3(2.7, 1.62, -1.7), Vector3(0.2, 1.48, 0.45), 16.0, 40.0)
	await _fade(0.0, 1.8)
	await _lulu()
	await _rest(1.4)
	await _line("a4_endings.fei_told" if f("a3_kuan_told") else "a4_endings.fei_untold" if f("a3_kuan_untold") else "a4_endings.fei", 2.4)
	if !f("a4_victor_arrested") and !f("a4_victor_deal"):
		await _rest(4.0)
		return
	await _cut()
	if over:
		return
	# Below: a container with a lamp in it.
	var y := -60.0
	var tin := MeshKit.new()
	s.kit = tin
	s._mats.clear()
	var wall := s.paint("tin", Color(0.20, 0.26, 0.28), 0.6, 0.3)
	var floor_ := s.paint("ply", Color(0.27, 0.19, 0.12), 0.85)
	for k in 24:   # corrugated, two sides and the end
		for side in [-1.0, 1.0]:
			tin.box(wall, Vector3(side * (1.18 + 0.03 * (k % 2)), y + 1.3, 1.6 - k * 0.24), Vector3(0.05, 2.6, 0.25))
		if k < 10:
			tin.box(wall, Vector3(-1.1 + k * 0.245, y + 1.3, -4.2 - 0.03 * (k % 2)), Vector3(0.25, 2.6, 0.05))
	tin.box(floor_, Vector3(0, y - 0.05, -1.4), Vector3(2.5, 0.1, 6.4))
	tin.box(wall, Vector3(0, y + 2.65, -1.4), Vector3(2.5, 0.1, 6.4))
	tin.build_into(s, "Below", false)
	s.part("office_chair", Vector3(0.05, y, -2.9), 0.15, Color.WHITE, 0.4)
	var victor := s.person("victor", &"character.victor", Vector3(0.05, y + 0.02, -2.86), Vector3(0.2, y, 4.0), &"sit", 0.6)
	s.band_on(victor)
	if f("a4_victor_deal"):
		s.part("aid_box", Vector3(-0.72, y, -2.7), 0.2, Color.WHITE, 0.2)
		s.part("iv_stand", Vector3(0.70, y, -3.1), 0.0, Color.WHITE, 0.2)
	else:
		s.part("water_jugs", Vector3(-0.78, y, -3.3), 0.4, Color.WHITE, 0.4)
	s.lamp(Vector3(0.0, y + 2.25, -2.3), Color(1.0, 0.86, 0.62), 1.3, 4.6)
	s.sun.visible = false
	s.env.ambient_light_energy = 0.10
	_bed_of(BEDS + "interior.ogg", -10.0)
	_shot(Vector3(0.5, y + 1.55, 1.0), Vector3(0.05, y + 1.0, -2.8), Vector3(0.30, y + 1.40, -0.4), Vector3(0.05, y + 1.05, -2.8), 9.0, 42.0)
	await _fade(0.0, 1.2)
	await _rest(2.2)
	await _line("a4_endings.victor_deal" if f("a4_victor_deal") else "a4_endings.victor_hold", 3.0)
#endregion


#region The Golden Harvest
func _afloat(dawn: bool) -> HarvestHold:
	var s := stage
	if dawn:
		s.light_up(Color(0.24, 0.34, 0.50), Color(0.98, 0.66, 0.42), Color(0.55, 0.54, 0.62), 0.55, Color(0.86, 0.62, 0.48), 0.0014, Color(1.0, 0.70, 0.42), 1.7, 8.0, 205.0)
	else:
		s.light_up(Color(0.05, 0.075, 0.12), Color(0.22, 0.27, 0.34), Color(0.30, 0.36, 0.46), 0.42, Color(0.20, 0.25, 0.31), 0.004, Color(0.62, 0.74, 0.95), 0.35, 34.0, 200.0)
	s.sea(Color(0.02, 0.045, 0.055), Color(0.15, 0.14, 0.13), 0.55)
	_island(-1100.0, 14, Color(0.16, 0.14, 0.17) if dawn else Color(0.045, 0.055, 0.07))
	s.built()
	var boat := s.part("boat_fishing", Vector3(0, 0.05, 0), 0.0, Color(0.72, 0.52, 0.16), 0.4)
	boat.name = "Boat"
	var hold := HarvestHold.new()
	boat.add_child(hold)
	s.marks["boat"] = boat
	_swell(boat)
	return hold


## She rides the sea.
func _swell(boat: Node3D) -> void:
	if StorySequence.fast or EndStage.still():
		return
	var t := boat.create_tween().set_loops()
	for q in [[Vector3(0.030, 0, 0.018), 0.10], [Vector3(-0.022, 0, -0.014), -0.02]]:
		t.tween_property(boat, ^"rotation", q[0], 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		t.parallel().tween_property(boat, ^"position:y", 0.05 + float(q[1]), 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _aboard(who: String, look: StringName, at: Vector3, to: Vector3, clip := &"idle", late := 0.0) -> HumanoidVisual:
	var v := stage.person(who, look, at, to, clip, late)
	v.reparent(stage.marks["boat"], true)
	return v


func _harvest() -> void:
	var s := stage
	var sung := ending.good
	var hold := _afloat(true)
	var D := HarvestHold.DECK
	_aboard("chen", &"character.captain_chen", Vector3(-1.05, D, -0.55), Vector3(9, D, -1.2), &"idle", 0.2)
	_umbrella(_aboard("zhen", &"character.zhen", Vector3(1.2, D, -0.95), Vector3(9, D, -2.5), &"idle", 0.8))
	if sung:
		var with := _company()
		for i in mini(with.size(), 3):
			_aboard(with[i], EndStage.PEOPLE_LOOKS[with[i]], Vector3(0.35 - 0.75 * i, D, 0.95 - 0.12 * i), Vector3(6, D, 6), &"idle", 0.5 * i)
	if f("a3_chen_hold_open"):
		hold.close_up()
		for i in 4:   # what was sent out for four of them
			var l := s.part("water_lantern", Vector3(-9.0 - 2.2 * i, 0.02, 3.4 - 1.7 * (i % 2)), 0.5 * i, Color.WHITE, 0.2)
			s.lamp(l.position + Vector3(0, 0.4, 0), Color(1.0, 0.66, 0.34), 1.1, 3.6)
	_bed_of(BEDS + "harbour.ogg", -10.0)
	_shot(Vector3(15.0, 1.3, 11.0), Vector3(0.0, 2.0, 0.0), Vector3(11.0, 1.6, 9.0), Vector3(-0.5, 2.1, 0.0), 15.0, 42.0)
	await _fade(0.0, 2.0)
	await _lulu()
	if sung:
		await _line("a4_endings.boat", 1.2)
	else:
		await _rest(7.0)
	await _cut()
	_shot(Vector3(2.4, 3.0, -3.7), Vector3(-0.9, 2.62, -0.5), Vector3(1.1, 3.0, -2.9), Vector3(-1.15, 2.78, -0.5), 14.0, 40.0)
	await _fade(0.0, 1.0)
	if sung:
		await _line("chen_song.all" if f("a3_chen_hold_open") else "chen_song.1", 1.5)
	else:
		await _rest(8.0)
	_shot(Vector3(-15.0, 2.2, 5.0), Vector3(2.0, 2.0, 0.0), Vector3(-19.0, 3.2, 6.0), Vector3(2.0, 1.6, 0.0), 8.0, 44.0)
	await _rest(5.5)


func _hold() -> void:
	var hold := _afloat(false)
	var s := stage
	var D := HarvestHold.DECK
	_aboard("chen", &"character.captain_chen", Vector3(-1.1, D, -0.75), Vector3(-9, D, -7.0), &"fold", 0.3)
	_umbrella(_aboard("zhen", &"character.zhen", Vector3(0.6, D, 1.0), Vector3(3.3, D, 0.0), &"idle", 0.7))
	hold.set_lamp(true, Vector3(1.9, D, 0.62))
	_bed_of(BEDS + "harbour.ogg", -8.0)
	_shot(Vector3(12.5, 3.6, 8.0), Vector3(0.0, 2.0, 0.0), Vector3(9.4, 3.4, 6.2), Vector3(1.0, 1.9, 0.0), 11.0, 40.0)
	await _fade(0.0, 2.0)
	await _lulu()
	await _knock()
	await _rest(3.2)
	await _cut()
	var h := HarvestHold.HATCH
	_shot(h + Vector3(2.6, 1.5, 2.5), h + Vector3(-0.8, 0.35, -0.3), h + Vector3(1.5, 0.95, 1.6), h + Vector3(-0.1, 0.0, 0.0), 15.0, 38.0)
	await _fade(0.0, 1.0)
	await _rest(1.6)
	await _knock()
	await _rest(1.2)
	await _line("a4_endings.boat_shut", 2.6)
	await _knock()
	await _rest(1.4)
	_shade.color.a = 1.0
	await _rest(0.8)
#endregion


#region The plane
## Two seats, a window: hung on the camera, so it goes where she flies.
func _cabin(back := false) -> void:
	var s := stage
	var k := MeshKit.new()
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color(0.016, 0.017, 0.020)
	trim.roughness = 0.85
	k.set_material("trim", trim)
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.80, 0.79, 0.75)
	red.roughness = 0.5
	k.set_material("wing", red)
	if back:   # the rear window
		k.box("trim", Vector3(0, -0.63, -0.9), Vector3(3.4, 0.62, 0.05))
		k.box("trim", Vector3(0, 0.64, -0.9), Vector3(3.4, 0.62, 0.05))
		for side in [-1.0, 1.0]:
			k.box("trim", Vector3(side * 1.18, 0, -0.9), Vector3(0.9, 1.6, 0.05), Basis(Vector3.BACK, side * -0.28))
		k.box("wing", Vector3(0.86, 0.02, -3.6), Vector3(0.10, 1.15, 0.8))   # the fin
		k.box("wing", Vector3(0.86, -0.44, -3.5), Vector3(2.3, 0.06, 0.62))
	else:   # the side window, over the seats
		k.box("trim", Vector3(0, -0.60, -0.92), Vector3(3.0, 0.62, 0.06))
		k.box("trim", Vector3(0, 0.66, -0.92), Vector3(3.0, 0.50, 0.06))
		k.box("trim", Vector3(-0.90, 0, -0.92), Vector3(0.30, 1.6, 0.06), Basis(Vector3.BACK, 0.16))
		k.box("trim", Vector3(0.98, 0, -0.92), Vector3(0.44, 1.6, 0.06), Basis(Vector3.BACK, -0.22))
		k.box("wing", Vector3(1.15, 1.06, -4.4), Vector3(1.6, 0.12, 6.0), Basis(Vector3.RIGHT, 0.05))   # the high wing, its strut
		k.tube("wing", Vector3(0.62, -0.86, -1.2), Vector3(1.25, 1.0, -3.4), 0.032, 8)
	var mi := MeshInstance3D.new()
	mi.mesh = k.commit()
	s.cam.add_child(mi)
	if f("side_umbrella_back"):   # between the seats, its handle in the light of the window (WP-215)
		var su := StreetKit.single("umbrella_su", Color.WHITE, -0.3)
		s.cam.add_child(su)
		su.position = Vector3(-0.30, -1.02, -0.80)
		su.rotation = Vector3(0.05, 0.6, -0.16)


## Taipei from the air at sunrise: roofs in the mist, the tower over them.
func _city() -> void:
	var s := stage
	var rng := RandomNumberGenerator.new()
	rng.seed = 101
	var keys := []
	for i in 4:
		var key := "far%d" % i
		s.kit.set_material(key, StreetKit.block_material([Color(0.52, 0.50, 0.47), Color(0.44, 0.44, 0.45), Color(0.56, 0.50, 0.44), Color(0.40, 0.42, 0.42)][i]))
		keys.append(key)
	var ground := s.paint("ground", Color(0.13, 0.14, 0.13), 1.0)
	s.kit.box(ground, Vector3(0, -1.0, 0), Vector3(30000, 1.0, 30000))
	s.cam.far = 12000.0
	for gx in range(-17, 18):
		for gz in range(-17, 18):
			var c := Vector3(gx * 82.0, 0, gz * 82.0)
			if c.length() < 95.0 or gx % 6 == 0 or gz % 7 == 0:   # the wide roads
				continue
			var lots := 2 if rng.randf() < 0.72 else 1
			for a in lots:
				var h := rng.randf_range(12.0, 30.0) if rng.randf() < 0.86 else rng.randf_range(45.0, 105.0)
				var w := 62.0 / lots - 5.0
				s.kit.box(keys[rng.randi() % 4], c + Vector3((a - (lots - 1) * 0.5) * 34.0, h * 0.5, rng.randf_range(-3, 3)), Vector3(w, h, rng.randf_range(38.0, 60.0)))
	var hill := s.paint("hill", Color(0.15, 0.19, 0.17), 1.0)
	StreetKit.ridge(s.kit, hill, -2900.0, -5200.0, 5200.0, [[-3100.0, 300.0, 1100.0], [-900.0, 210.0, 900.0], [1500.0, 340.0, 1300.0], [3900.0, 260.0, 900.0]], 34.0, 5.0)
	StreetKit.ridge(s.kit, hill, -4300.0, -6200.0, 6200.0, [[-2000.0, 640.0, 1500.0], [900.0, 560.0, 1300.0], [3600.0, 700.0, 1700.0]], 46.0, 2.0)
	s.built()


func _tower() -> void:
	var s := stage
	s.light_up(Color(0.20, 0.33, 0.55), Color(1.0, 0.70, 0.46), Color(0.55, 0.56, 0.66), 0.55, Color(0.90, 0.66, 0.54), 0.00016, Color(1.0, 0.72, 0.46), 1.7, 11.0, 58.0)
	s.env.fog_height = 26.0
	s.env.fog_height_density = 0.022
	s.sun.directional_shadow_max_distance = 1500.0
	_city()
	var t := T101TowerExterior.new()
	s.add_child(t)
	_cabin()
	_bed_of(SOUNDS + "cabin.ogg", -11.0)
	var secs := 34.0 if ending.exposed else 20.0
	_shot(Vector3(-560, 255, 470), Vector3(120, 262, 0), Vector3(-90, 415, 640), Vector3(118, 318, 0), secs, 48.0)
	await _fade(0.0, 2.4)
	await _rest(1.0)
	await _line("a4_endings.plane", 1.5)
	await _lulu()
	await _rest(7.0)


## What Zhen sees in the mirror.
func _mirror() -> void:
	var s := stage
	s.light_up(Color(0.13, 0.17, 0.27), Color(0.60, 0.44, 0.40), Color(0.40, 0.42, 0.52), 0.45, Color(0.46, 0.38, 0.38), 0.0030, Color(1.0, 0.66, 0.44), 0.9, 6.0, 30.0)
	var tar := s.paint("tar", Color(0.075, 0.078, 0.082), 0.9)
	var grass := s.paint("grass", Color(0.11, 0.13, 0.07), 1.0)
	var line := s.paint("line", Color(0.72, 0.72, 0.68), 0.8)
	var lit := s.paint("edge", Color(1.0, 0.86, 0.60), 0.5, 0.0, 3.0)
	s.kit.box(grass, Vector3(0, -0.12, -700), Vector3(1600, 0.1, 2200))
	s.kit.box(tar, Vector3(0, -0.05, -600), Vector3(45, 0.1, 2000))
	for k in 40:
		s.kit.box(line, Vector3(0, 0.005, 60.0 - k * 45.0), Vector3(0.9, 0.012, 26.0))
		for side in [-1.0, 1.0]:
			s.kit.box(lit, Vector3(side * 23.4, 0.25, 60.0 - k * 45.0), Vector3(0.24, 0.3, 0.24))
	var hill := s.paint("hill", Color(0.10, 0.11, 0.13), 1.0)
	StreetKit.ridge(s.kit, hill, -1700.0, -2200.0, 2200.0, [[-700.0, 210.0, 460.0], [500.0, 260.0, 540.0]], 20.0, 2.0)
	s.built()
	for w in [[Vector3(-6.0, 0, -30), 0.2], [Vector3(5.5, 0, -43), -0.15]]:   # somebody drove after them, again
		VehicleModels.leave(s, null, Transform3D(Basis(Vector3.UP, PI + float(w[1])), w[0]), "sedan", "", Color(0.6, 0.6, 0.62))
		for x in [-0.6, 0.6]:
			var o := SpotLight3D.new()
			o.position = (w[0] as Vector3) + Vector3(x, 0.7, 2.4)
			o.rotation.y = PI
			o.light_energy = 5.0
			o.light_color = Color(1.0, 0.94, 0.80)
			o.spot_range = 60.0
			o.spot_angle = 20.0
			s.add_child(o)
	var after := []
	for k in 9:
		var look : StringName = [&"character.neighbour", &"character.infected_runner", &"character.infected_student"][k % 3]
		var at := Vector3(-7.0 + k * 1.7 + sin(k * 3.0), 0, -13.0 - 7.0 * absf(sin(k * 1.7)))
		var n := s.person("after%d" % k, look, at, at + Vector3(0, 0, 9), &"run", 0.21 * k)
		after.append(n)
		if !StorySequence.fast:
			s.create_tween().tween_property(n, ^"position:z", at.z + 52.0, 15.0)
	_cabin(true)
	_bed_of(SOUNDS + "cabin.ogg", -8.0)
	# Facing back: she runs, lifts, and the ground falls away.
	_shot(Vector3(0, 2.0, 0.0), Vector3(0, 1.4, -40.0), Vector3(0, 2.3, 34.0), Vector3(0, 0.9, -20.0), 9.0, 50.0)
	await _fade(0.0, 1.4)
	await _rest(7.4)
	_shot(Vector3(0, 2.3, 34.0), Vector3(0, 0.9, -20.0), Vector3(0, 58.0, 260.0), Vector3(0, 0.0, 10.0), 15.0, 50.0)
	await _line("a4_endings.amy_mirror", 1.5)
	await _lulu()
	await _rest(7.0)
#endregion


#region Lane A
## The FamiWay in Lane A, its front at z = 0 and the shop behind it, and the lane before it.
func _shop(night: bool) -> StoreInstance:
	var s := stage
	var store := StoreBuilder.build(load("res://game/world/stores/layouts/famiway_residential.tres"), null, false)
	s.add_child(store)
	var road := s.paint("road", Color(0.10, 0.10, 0.105), 0.92)
	var house := []
	for i in 3:
		var key := "house%d" % i
		s.kit.set_material(key, _plaster([Color(0.50, 0.48, 0.44), Color(0.46, 0.38, 0.35), Color(0.36, 0.38, 0.40)][i]))
		house.append(key)
	s.kit.box(road, Vector3(0, -0.12, 5.0), Vector3(70, 0.2, 9.0))
	s.kit.box(house[2], Vector3(0, -0.06, 0.9), Vector3(70, 0.12, 1.8))
	s.kit.box(house[0], Vector3(0, 9.8, -6.0), Vector3(9.4, 11.4, 12.0))   # the flats over the shop
	for k in 6:
		var x := (-1.0 if k % 2 else 1.0) * (10.2 + 10.6 * (k / 2))
		var h := [14.0, 16.5, 13.0, 18.0, 15.0, 12.5][k] as float
		s.kit.box(house[k % 3], Vector3(x, h * 0.5, -6.0), Vector3(10.4, h, 12.0))
		s.part("shutter", Vector3(x - 1.7, 0.02, 0.06), 0.0, Color(0.48, 0.50, 0.50), 0.6)
		s.part("shutter", Vector3(x + 1.7, 0.02, 0.06), 0.0, Color(0.40, 0.45, 0.46), 0.6)
	for k in 7:
		var h := [15.0, 13.0, 17.0, 14.0, 12.0, 18.0, 14.0][k] as float
		s.kit.box(house[(k + 1) % 3], Vector3(-31.5 + k * 10.5, h * 0.5, 15.6), Vector3(10.3, h, 12.0))
		for q in 2:
			s.part("shutter", Vector3(-33.2 + k * 10.5 + q * 3.4, 0.02, 9.56), PI, Color(0.44, 0.46, 0.46), 0.6)
	s.built()
	for k in 14:   # windows and what hangs under them, both sides of the lane
		for fl in 3:
			var near := k % 2 == 0
			var x := -31.0 + k * 4.7
			var y := 4.6 + fl * 3.3
			if near and absf(x) < 4.6 and fl == 0:
				continue
			s.part(["win_a", "win_b", "win_c", "win_d"][(k + fl) % 4], Vector3(x, y, 0.02) if near else Vector3(x, y, 9.58), 0.0 if near else PI, Color.WHITE, 0.55)
			if (k + fl) % 3 == 0:
				s.part("ac_window", Vector3(x + 1.3, y - 0.2, 0.05) if near else Vector3(x + 1.3, y - 0.2, 9.55), 0.0 if near else PI, Color.WHITE, 0.6)
	s.part("lamp_road", Vector3(9.5, 0, 1.6), PI * 0.5, Color.WHITE, 0.5, 0.62)
	s.part("pots_row", Vector3(6.4, 0.0, 0.7), 0.0, Color.WHITE, 0.4)
	s.part("bicycle", Vector3(-6.6, 0.0, 0.9), 0.4, Color.WHITE, 0.5)
	if night:
		store.set_power(false)
	return store


func _plaster(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.92
	return m


## The shutter over the shop's door and window: one panel, run up by hand.
func _shutter(open: bool) -> Node3D:
	var s := stage
	var n := Node3D.new()
	s.add_child(n)
	for k in 3:
		var p := StreetKit.single("shutter", Color(0.55, 0.57, 0.56), 0.45)
		p.position = Vector3(-3.0 + 3.0 * k, 0.0, 0.42)
		n.add_child(p)
	_roll(1.0 if open else 0.0, n)
	return n


## The shutter run up by [param k] (0 to 1): it goes into its box, not up the wall.
func _roll(k: float, sh: Node3D) -> void:
	if is_instance_valid(sh):
		sh.scale.y = lerpf(1.0, 0.07, k)
		sh.position.y = 3.03 * (1.0 - sh.scale.y)


## Months later. The first in is Mr. Wu, if there is still a Mr. Wu.
func _opening() -> void:
	var s := stage
	s.light_up(Color(0.36, 0.52, 0.74), Color(0.94, 0.88, 0.78), Color(0.74, 0.74, 0.74), 0.20, Color(0.9, 0.86, 0.78), 0.0025, Color(1.0, 0.93, 0.80), 1.9, 40.0, 205.0)
	var store := _shop(false)
	store.set_power(false)
	var sh := _shutter(false)
	var till := _till(store)
	s.person("zhen", &"character.zhen", till, till + Vector3(-0.4, 0, 6), &"idle", 0.3)
	_bed_of(BEDS + "interior.ogg", -14.0)
	_shot(Vector3(0.9, 1.66, -6.3), Vector3(1.0, 1.25, 0.0), Vector3(0.8, 1.62, -5.5), Vector3(0.7, 1.30, 0.0), 14.0, 56.0)
	await _fade(0.0, 1.2)
	await _lulu()
	await _line("a4_endings.stay", 1.2)
	if over:
		return
	var t := s.create_tween()
	t.tween_method(_roll.bind(sh), 0.0, 1.0, 0.05 if StorySequence.fast else 3.5).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(s.env, ^"ambient_light_energy", 0.85, 0.05 if StorySequence.fast else 3.5)   # morning comes in under it
	await _rest(_sound(SOUNDS + "shutter_up.ogg", -3.0))
	if over:
		return
	_sound(SOUNDS + "lamp_clack.ogg", -6.0)
	store.set_power(true)
	await _rest(1.6)
	var there := f("a3_wu_met") and !f("a3_line_nobody")
	var first := s.person("first", &"character.mr_wu" if there else &"character.ting", Vector3(0.2, 0, 6.5), Vector3(0.1, 0, 0), &"walk")
	store.set_door_open(1.0)
	t = s.create_tween()
	t.tween_property(first, ^"position", Vector3(0.15, 0, -1.6), 0.05 if StorySequence.fast else 5.4)
	await _rest(5.4)
	if over:
		return
	first.play(&"idle", 0.25)
	_sound(SOUNDS + "coffee.ogg", -8.0)
	_shot(till + Vector3(-0.9, 1.62, -0.9), Vector3(0.1, 1.35, -1.6), till + Vector3(-0.7, 1.60, -0.7), Vector3(0.1, 1.38, -1.6), 9.0, 40.0)
	await _rest(1.4)
	if there:
		await _line("a4_endings.wu", 0.7)
		_shot(Vector3(0.75, 1.52, -1.75), till + Vector3(0, 1.38, 0), Vector3(0.85, 1.52, -1.82), till + Vector3(0, 1.40, 0), 6.0, 44.0)
		await _line("a4_endings.wu_zhen", 2.8)
	else:
		await _rest(4.0)


## Where the clerk stands, facing the shop.
func _till(store: StoreInstance) -> Vector3:
	var r : Rect2 = store.areas.get("counter", Rect2(1.5, -4.0, 2.0, 2.0))
	return Vector3(r.get_center().x, 0, r.get_center().y)


func _night_shift() -> void:
	var s := stage
	s.light_up(Color(0.010, 0.014, 0.030), Color(0.030, 0.036, 0.055), Color(0.20, 0.25, 0.38), 0.16, Color(0.03, 0.035, 0.05), 0.012, Color(0.55, 0.66, 0.95), 0.10, 50.0, 30.0)
	var store := _shop(true)
	for l in store.emergency_lights:
		l.visible = false
	var sh := _shutter(false)
	_bed_of(BEDS + "night.ogg", -10.0)
	_shot(Vector3(-19.0, 1.7, 7.6), Vector3(0.0, 2.2, 0.0), Vector3(-15.0, 1.7, 7.0), Vector3(0.0, 2.1, 0.0), 13.0, 40.0)
	await _fade(0.0, 2.2)
	await _lulu()
	await _rest(1.2)
	if over:
		return
	var t := s.create_tween()
	t.tween_method(_roll.bind(sh), 0.0, 1.0, 0.05 if StorySequence.fast else 3.5).set_trans(Tween.TRANS_SINE)
	await _rest(_sound(SOUNDS + "shutter_up.ogg", -7.0) + 0.6)
	if over:
		return
	_sound(SOUNDS + "lamp_clack.ogg", -4.0)
	var till := _till(store)
	s.person("zhen", &"character.zhen", till, till + Vector3(-0.4, 0, 6), &"idle", 0.3)
	store.set_power(true)   # all of them
	s.lamp(Vector3(0, 2.4, 2.2), Color(0.88, 0.96, 1.0), 2.4, 13.0)
	await _rest(3.6)
	await _cut()
	_shot(Vector3(0.4, 1.7, 8.6), Vector3(0.3, 1.7, -2.0), Vector3(0.4, 1.65, 4.6), Vector3(0.5, 1.5, -3.0), 15.0, 46.0)
	await _fade(0.0, 1.0)
	await _rest(2.6)
	await _rest(_sound(SOUNDS + "phone_ring.ogg", -9.0) - 0.4)
	await _line("a4_endings.night", 1.4)
	if over:
		return
	# Somebody has seen it: a torch, down at the lane's end.
	_shot(Vector3(4.6, 1.9, 1.5), Vector3(-26.0, 1.2, 5.5), Vector3(4.2, 1.9, 1.7), Vector3(-26.0, 1.2, 5.5), 8.0, 38.0)
	var o := s.lamp(Vector3(-27.0, 1.25, 6.0), Color(1.0, 0.94, 0.78), 1.6, 7.0)
	var bulb := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 0.05
	sp.height = 0.1
	var m := StandardMaterial3D.new()
	m.emission_enabled = true
	m.emission = Color(1.0, 0.95, 0.82)
	m.emission_energy_multiplier = 12.0
	sp.material = m
	bulb.mesh = sp
	o.add_child(bulb)
	s.person("comes", &"character.ting", Vector3(-27.2, 0, 6.2), Vector3(0, 0, 4), &"walk")
	var c := s.cast["comes"] as Node3D
	t = s.create_tween().set_parallel(true)
	t.tween_property(o, ^"position:x", -20.0, 6.5)
	t.tween_property(c, ^"position:x", -20.2, 6.5)
	await _rest(5.5)


## It works on him alone.
func _lab() -> void:
	var s := stage
	s.light_up(Color(0.03, 0.04, 0.07), Color(0.09, 0.10, 0.14), Color(0.24, 0.30, 0.36), 0.20, Color(0.06, 0.08, 0.10), 0.004, Color(0.6, 0.7, 0.95), 0.12, 40.0, 190.0)
	var floor_ := s.paint("floor", Color(0.42, 0.45, 0.45), 0.35)
	var wall := s.paint("wall", Color(0.62, 0.65, 0.64), 0.6)
	var frame := s.paint("frame", Color(0.12, 0.13, 0.14), 0.5, 0.3)
	s.kit.box(floor_, Vector3(0, -0.05, 0), Vector3(16, 0.1, 14))
	s.kit.box(wall, Vector3(-8, 4.6, 0), Vector3(0.2, 9.2, 14))
	s.kit.box(wall, Vector3(0, 9.3, 0), Vector3(16, 0.2, 14))
	for k in 9:   # a wall of glass, and the city behind it with no light in it
		s.kit.box(frame, Vector3(-8.0 + k * 2.0, 4.6, -7.0), Vector3(0.09, 9.2, 0.12))
	for y in [0.4, 3.1, 6.2, 9.1]:
		s.kit.box(frame, Vector3(0, y, -7.0), Vector3(16, 0.09, 0.12))
	for i in 3:
		s.kit.set_material("far%d" % i, StreetKit.block_material([Color(0.20, 0.21, 0.23), Color(0.17, 0.18, 0.20), Color(0.23, 0.22, 0.22)][i]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for k in 60:
		var h := rng.randf_range(12.0, 46.0)
		s.kit.box("far%d" % (k % 3), Vector3(rng.randf_range(-210, 210), h * 0.5 - 12.0, -60.0 - rng.randf() * 230.0), Vector3(rng.randf_range(14, 30), h, rng.randf_range(14, 26)))
	s.built()
	s.part("bioreactor", Vector3(-4.2, 0, -3.6), 0.4, Color.WHITE, 0.1)
	s.part("lab_bench", Vector3(3.6, 0, -5.6), 0.0, Color.WHITE, 0.1)
	s.part("office_chair", Vector3(1.0, 0, -4.4), PI, Color.WHITE, 0.2)
	s.person("zhen", &"character.zhen", Vector3(1.0, 0.02, -4.44), Vector3(1.4, 0, -20), &"sit", 0.5)
	if f("a2_lin_protect"):
		s.person("lin", &"character.dr_lin", Vector3(4.2, 0, -4.7), Vector3(4.2, 0, -7), &"fold", 0.2)
	s.lamp(Vector3(-3.0, 3.0, -2.0), Color(0.25, 0.95, 0.86), 1.5, 8.0)
	s.lamp(Vector3(3.8, 1.9, -5.2), Color(1.0, 0.84, 0.62), 0.8, 3.6)
	_bed_of(BEDS + "lab.ogg", -9.0)
	_shot(Vector3(4.8, 1.9, 3.4), Vector3(-0.6, 2.1, -6.0), Vector3(3.2, 1.7, 0.4), Vector3(0.6, 1.7, -7.0), 20.0, 48.0)
	await _fade(0.0, 2.2)
	await _lulu()
	await _rest(3.0)
	await _line("a4_endings.stay", 4.0)
#endregion
