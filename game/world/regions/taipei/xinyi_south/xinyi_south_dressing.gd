class_name XinyiSouthDressing
extends Node3D
## Outbreak dressing of Xinyi South (WP-037, D-066): shutters pulled down over the arcade shops,
## invented shop signs in Traditional Chinese and English, evacuation / curfew / missing-person notices,
## spray-painted warnings, rubbish piled up since the collection stopped, overhead cables, street lamps
## (a few dead, one flickering) and ambient loops (wind, a dripping pipe in Alley C).
## Built for the draw-call budget: one merged mesh per material (shutters, boards, paper, poles,
## cables), one MultiMesh for every rubbish bag, one Label3D per text line, no shadows from small props.
## Visual only (no colliders), so the navmesh (static colliders) and every route are unchanged.
## Sign texts and places: signage.json (the CJK font is subset to exactly those characters).
## First day (WP-134, D-095): the outbreak has only just happened, so the street looks almost normal.
## Signs marked "stage": "later" in signage.json (the spray-painted warnings, the missing-person poster)
## are kept for later chapters but not built; only some shutters are down (one half up, the rest of the
## shops left open), the rubbish is the bags residents dropped at the garbage truck (Taipei has no street
## bins: bags go straight onto the truck), and there are fresh signs of panic: knocked-over scooters,
## a dropped bubble tea, a lost slipper and helmet. The truck itself is a GarbageTruck.

const SIGNAGE := "res://game/world/regions/taipei/xinyi_south/signage.json"
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const WIND := preload("res://assets/Audio/Ambience/wind_loop.wav")
const DRIP := preload("res://assets/Audio/Ambience/drip_loop.wav")
const GROUND := XinyiSouthBuilder.GROUND
const ARCADE_WALL_Z := 99.0 + XinyiSouthBuilder.ARCADE_DEPTH   # ground-floor shop fronts under the arcades
## Shutter spans (x0, x1) on the arcade shop fronts; doors (commercial x -95, store x -62) stay clear.
## The 7GO shop front (x -73..-62, WP-114) stays clear too.
## First day: which shutters are down, half up (someone ducked under) or open (a dark shop front).
const STAGE := "first_day"
const SHUTTER_STATE := ["open", "down", "half", "down", "open", "down", "open", "down"]
const SHUTTERS := [[-107.4, -103.0], [-102.6, -97.2], [-93.0, -88.0], [-87.6, -82.6], [-78.4, -73.6], [-61.4, -55.0], [-54.6, -49.8], [-49.4, -45.0]]
## First-day rubbish: the bags residents were holding when the garbage truck stopped: centre (x, z),
## bag count, spread (m), ground height (the road is 0.15 m below the sidewalk).
const PILES := [[Vector2(-57.2, 95.7), 6, 0.7, GROUND], [Vector2(-53.8, 95.6), 3, 0.4, GROUND], [Vector2(-56.9, 93.6), 3, 0.6, 0.0]]
## Later chapters: rubbish piled up since the collection stopped (WP-037). Not built on the first day.
const PILES_LATER := [[Vector2(-43.2, 119.0), 7, 0.9], [Vector2(-36.8, 141.0), 6, 0.8], [Vector2(-70.0, 153.9), 8, 1.0],
	[Vector2(-104.0, 147.9), 6, 0.9], [Vector2(-81.3, 106.0), 5, 0.5], [Vector2(-45.5, 99.6), 5, 0.7], [Vector2(-12.6, 152.6), 6, 0.8]]
## Street lamps: base (x, z), arm direction, state ("on", "flicker", "dead"), and optionally "wall" (a
## bracket lamp 4.2 m up a wall, for lanes too narrow for a pole). White LED, as Taipei's lamps have been
## since 2018; on from dusk, off by day. The outbreak has only just happened: one flickers, one is dead
## (WP-130, D-091; WP-037 had half of them dead).
const LAMPS := [[Vector2(-42.95, 130.0), Vector3(1, 0, 0), "dead", "front"], [Vector2(-35.6, 165.0), Vector3(-1, 0, 0), "flicker"],
	[Vector2(-35.6, 182.0), Vector3(-1, 0, 0), "on"], [Vector2(-60.0, 153.6), Vector3(0, 0, -1), "on"],
	[Vector2(-90.0, 146.4), Vector3(0, 0, 1), "on"], [Vector2(-20.0, 146.4), Vector3(0, 0, 1), "on"],
	[Vector2(-35.6, 105.0), Vector3(-1, 0, 0), "on"], [Vector2(-42.95, 118.0), Vector3(1, 0, 0), "on", "front"],
	[Vector2(-35.6, 140.0), Vector3(-1, 0, 0), "on"], [Vector2(-44.4, 175.0), Vector3(1, 0, 0), "on"],
	[Vector2(-105.0, 153.6), Vector3(0, 0, -1), "on"], [Vector2(-50.0, 146.4), Vector3(0, 0, 1), "on"],
	[Vector2(-28.0, 153.6), Vector3(0, 0, -1), "on"],
	[Vector2(-82.0, 112.0), Vector3(1, 0, 0), "on", "wall"], [Vector2(-82.0, 132.0), Vector3(1, 0, 0), "on", "wall"]]
const LAMP_COLOUR := Color(0.86, 0.94, 1.0)
const LAMP_ENERGY := 11.0
const SIGN_DAY_GLOW := 0.35
const SIGN_NIGHT_GLOW := 2.4
var signs : Array = []
## Signs in signage.json kept for later chapters and not built now (WP-134).
var later_signs : Array = []
var fallen : MultiMeshInstance3D
var shutter_states := {}
var labels : Array[Label3D] = []
var bags : MultiMeshInstance3D
var flicker_lights : Array[Light3D] = []
var lights : Array[Light3D] = []
var night := 0.0
var _boards : Array[StandardMaterial3D] = []
var _lamp_head : StandardMaterial3D
var ambience : Array[AudioStreamPlayer3D] = []
var _rng := RandomNumberGenerator.new()
var _flicker_t := 0.0


func _ready() -> void:
	_rng.seed = 37
	var kit := MeshKit.new()
	kit.set_material("paper", _mat(Color(0.93, 0.92, 0.86), 1.0, 0.0))
	kit.set_material("plate_blue", _mat(Color(0.07, 0.26, 0.6), 0.35, 0.1))   # lane plates (WP-133)
	_panic_materials(kit)
	_lamp_head = _mat(Color(0.9, 0.95, 1.0), 0.3, 0.0)
	_lamp_head.emission_enabled = true
	_lamp_head.emission = LAMP_COLOUR
	kit.set_material("lamp_head", _lamp_head)
	_shutters()
	_load_signs(kit)
	_lamps(kit)
	_panic_props(kit)
	var mi := MeshInstance3D.new()
	mi.name = "DressingMesh"
	mi.mesh = kit.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_rubbish()
	_fallen_scooters()
	_ambience()
	_on_night.call_deferred(-1.0)


## Night factor from the Taipei lighting (0 day .. 1 night): lamps, lamp heads and light-box signs.
func _on_night(n: float) -> void:
	if n < 0.0:
		var lighting := get_tree().get_first_node_in_group(&"t101_lighting") if is_inside_tree() else null
		if lighting == null:
			return
		if !lighting.night_factor_changed.is_connected(_on_night):
			lighting.night_factor_changed.connect(_on_night)
	var lighting_now := get_tree().get_first_node_in_group(&"t101_lighting") if is_inside_tree() else null
	night = float(lighting_now.get("lamps")) if lighting_now else n   # lamps come on at sunset
	for l in lights:
		l.visible = night > 0.05
		if !(l in flicker_lights):
			l.light_energy = LAMP_ENERGY * night
	_lamp_head.emission_energy_multiplier = 4.0 * night
	for m in _boards:
		m.emission_energy_multiplier = lerpf(SIGN_DAY_GLOW, SIGN_NIGHT_GLOW, night)


func _mat(c: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


#region Shutters
## Which shutter stands how; XinyiSouthStreetKit hangs them (WP-208).
func _shutters() -> void:
	for i in SHUTTERS.size():
		shutter_states[i] = SHUTTER_STATE[i]
#endregion


#region Signs
func _load_signs(kit: MeshKit) -> void:
	var f := FileAccess.open(SIGNAGE, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text()) if f else null
	if typeof(data) != TYPE_DICTIONARY:
		push_warning("XinyiSouthDressing: cannot read %s" % SIGNAGE)
		return
	signs = []
	for s in data.signs:
		if String(s.get("stage", STAGE)) != STAGE:
			later_signs.append(s)
		else:
			signs.append(s)
	for s in signs:
		var pos := Vector3(s.pos[0], s.pos[1], s.pos[2])
		var normal := _normal(s.faces)
		if String(s.kind) in ["plate", "notice", "poster"] and absf(pos.x + 81.94) > 0.1:
			pos += normal * 0.24   # on the closed ground floors that stand before the walls (not in the alley)
		var w := float(s.width)
		match String(s.kind):
			"shop", "vertical":
				continue   # hung on the fronts by XinyiSouthStreetKit (WP-208)
			"plate":   # blue lane / house-number plate on a wall (WP-133): white text, enamel blue
				kit.box("plate_blue", pos - normal * 0.015, _oriented(normal, w, w * 0.4, 0.02))
				_label(s.zh, pos + Vector3(0, w * 0.07, 0), normal, 22, Color(1, 1, 1), 0.0, false)
				_label(s.en, pos - Vector3(0, w * 0.12, 0), normal, 10, Color(1, 1, 1), 0.0, false)
			"notice", "poster":
				kit.box("paper", pos - normal * 0.005, _oriented(normal, w, w * 1.3, 0.01), Basis(normal, _rng.randf_range(-0.06, 0.06)))
				var big := String(s.kind) == "poster"
				_label(s.zh, pos + Vector3(0, w * 0.32, 0), normal, 72 if big else 26, Color(0.75, 0.08, 0.06) if big else Color(0.1, 0.1, 0.1), w * 0.9, false)
				_label(s.en, pos - Vector3(0, w * 0.18, 0), normal, 18 if !big else 22, Color(0.1, 0.1, 0.1), w * 0.9, false)
			"graffiti":
				var l := _label(String(s.zh) + "  " + String(s.en), pos, normal, 150, Color(0.72, 0.06, 0.04, 0.92))
				l.rotation.z = _rng.randf_range(-0.08, 0.05)
				l.outline_size = 0


static func _normal(faces: String) -> Vector3:
	match faces:
		"n":
			return Vector3(0, 0, -1)
		"s":
			return Vector3(0, 0, 1)
		"e":
			return Vector3(1, 0, 0)
	return Vector3(-1, 0, 0)


## Box size for a panel facing [param normal]: width along the wall, height, depth along the normal.
static func _oriented(normal: Vector3, w: float, h: float, d: float) -> Vector3:
	return Vector3(d, h, w) if absf(normal.x) > 0.5 else Vector3(w, h, d)


## Sign board: a faint emission keeps its colour readable on the shaded north facades.
func _board(c: Color) -> StandardMaterial3D:
	var m := _mat(c, 0.7, 0.0)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = SIGN_DAY_GLOW
	_boards.append(m)   # light boxes at night (_on_night)
	return m


func _label(text: String, pos: Vector3, normal: Vector3, size: int, colour: Color, wrap_width := 0.0, shaded := true) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = FONT
	l.font_size = size
	l.pixel_size = 0.005 if size >= 100 else 0.004
	l.modulate = colour
	l.outline_size = 0
	l.shaded = shaded
	l.double_sided = false
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if wrap_width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.width = wrap_width / l.pixel_size
	l.position = pos + normal * 0.02
	l.rotation.y = atan2(normal.x, normal.z)   # Label3D faces +z
	add_child(l)
	labels.append(l)
	return l
#endregion


#region Lamps and cables
func _lamps(kit: MeshKit) -> void:
	for lamp in LAMPS:
		var b : Vector2 = lamp[0]
		var arm : Vector3 = lamp[1]
		var base := Vector3(b.x, GROUND, b.y)
		# The pole, the arm and the lamp's body are the kit's (XinyiSouthStreetKit.LAMP_Y); here the glowing plate and the light.
		var head := base + Vector3(0, XinyiSouthStreetKit.lamp_y(lamp) + 0.36, 0) + arm * XinyiSouthStreetKit.LAMP_REACH
		if lamp[2] == "dead":
			continue
		kit.box("lamp_head", head + Vector3(0, -0.045, 0), Vector3(0.44, 0.012, 0.15) if absf(arm.x) > 0.5 else Vector3(0.15, 0.012, 0.44))
		var light := SpotLight3D.new()   # a downward pool of light, as street lamps throw
		light.position = head + Vector3(0, -0.2, 0)
		light.rotation = Vector3(-PI * 0.5, 0, 0)
		light.light_color = LAMP_COLOUR
		light.light_energy = 0.0
		light.spot_range = 17.0
		light.spot_angle = 68.0
		light.spot_attenuation = 0.75
		light.light_volumetric_fog_energy = 1.5
		light.shadow_enabled = false
		add_child(light)
		lights.append(light)
		if lamp[2] == "flicker":
			flicker_lights.append(light)


func _process(delta: float) -> void:
	if flicker_lights.is_empty():
		return
	_flicker_t -= delta
	if _flicker_t > 0.0:
		return
	_flicker_t = _rng.randf_range(0.04, 0.4)
	for l in flicker_lights:
		l.light_energy = 0.0 if _rng.randf() < 0.35 else _rng.randf_range(0.5, 1.2) * LAMP_ENERGY * night
#endregion


#region Rubbish and ambience
const BAG_MODEL := "res://assets/Models/Quaternius/ZombieApocalypse/TrashBag_1.gltf"

func _rubbish() -> void:
	var total := 0
	for p in PILES:
		total += int(p[1])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var bag := SphereMesh.new()
	bag.radius = 0.3
	bag.height = 0.5
	bag.radial_segments = 10
	bag.rings = 5
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.35
	bag.material = m
	mm.mesh = bag
	# Quaternius bin bag (Zombie Apocalypse Kit, CC0; WP-135, D-097), 0.55 m tall; the sphere if missing.
	var model := ResourceLoader.exists(BAG_MODEL)
	if model:
		mm.mesh = ModelLibrary.merged(BAG_MODEL, Vector3(0, 0.55, 0))
	mm.instance_count = total
	var colours := [Color(0.06, 0.06, 0.07), Color(0.15, 0.16, 0.18), Color(0.55, 0.7, 0.85), Color(0.9, 0.9, 0.88)]
	var i := 0
	for p in PILES:
		var c : Vector2 = p[0]
		for k in int(p[1]):
			var off := Vector2(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1)) * float(p[2])
			var s := _rng.randf_range(0.8, 1.25)
			var basis := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(s, s * _rng.randf_range(0.8, 1.1), s))
			var y := float(p[3]) + (0.0 if model else 0.22 * s) + (0.3 if k >= 4 else 0.0)
			mm.set_instance_transform(i, Transform3D(basis, Vector3(c.x + off.x, y, c.y + off.y)))
			mm.set_instance_color(i, colours[_rng.randi() % colours.size()])
			i += 1
	bags = MultiMeshInstance3D.new()
	bags.name = "Rubbish"
	bags.multimesh = mm
	bags.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bags)


## Fresh panic (first day): knocked-over scooters, as one MultiMesh. [x, z, yaw, ground].
const FALLEN := [[-58.6, 96.3, 0.4, GROUND], [-42.3, 113.0, 1.9, GROUND], [-86.5, 149.3, -0.3, GROUND], [-27.0, 150.8, 2.6, GROUND]]


func _fallen_scooters() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = TaipeiOutbreakDressing.scooter_mesh(TaipeiOutbreakDressing.scooter_paint())
	mm.instance_count = FALLEN.size()
	for i in FALLEN.size():
		var f : Array = FALLEN[i]
		var b := Basis(Vector3.UP, float(f[2])) * Basis(Vector3(0, 0, 1), 1.38)   # on its side
		mm.set_instance_transform(i, Transform3D(b, Vector3(float(f[0]), float(f[3]) + 0.24, float(f[1]))))
		mm.set_instance_color(i, TaipeiOutbreakDressing.SCOOTER_COLOURS[(i * 3 + 1) % TaipeiOutbreakDressing.SCOOTER_COLOURS.size()])
	fallen = MultiMeshInstance3D.new()
	fallen.name = "FallenScooters"
	fallen.multimesh = mm
	fallen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fallen)


func _panic_materials(kit: MeshKit) -> void:
	kit.set_material("tea_cup", _mat(Color(0.86, 0.74, 0.56), 0.3, 0.0))
	kit.set_material("tea_lid", _mat(Color(0.95, 0.95, 0.95), 0.2, 0.0))
	kit.set_material("tea_spill", _mat(Color(0.42, 0.27, 0.15), 0.12, 0.0))
	kit.set_material("pearl", _mat(Color(0.07, 0.04, 0.03), 0.2, 0.0))
	kit.set_material("straw", _mat(Color(0.2, 0.55, 0.85), 0.4, 0.0))
	kit.set_material("slipper", _mat(Color(0.2, 0.35, 0.75), 0.7, 0.0))
	kit.set_material("helmet", _mat(Color(0.9, 0.88, 0.82), 0.3, 0.1))


## Dropped bubble teas (one by the truck queue, one in Lane A), a lost blue-and-white slipper and a
## scooter helmet by a fallen scooter.
const TEAS := [Vector3(-55.2, 0.0, 96.1), Vector3(-41.8, 0.0, 108.5)]


func _panic_props(kit: MeshKit) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 134
	for t in TEAS:
		var c := Vector3(t.x, GROUND + XinyiSouthBuilder.OVERLAY_MARKING_Y, t.z)
		var spill := []
		for i in 14:
			var a := TAU * i / 14.0
			var rad := 0.32 + r.randf_range(-0.08, 0.14) + (0.25 if i == 3 else 0.0)
			spill.append(c + Vector3(cos(a) * rad * 1.3, 0, sin(a) * rad))
		kit.face("tea_spill", spill, Vector3.UP)
		for i in 9:                                          # tapioca pearls in the spill
			kit.sphere("pearl", c + Vector3(r.randf_range(-0.3, 0.35), 0.01, r.randf_range(-0.22, 0.22)), 0.012, 3, 6)
		var a0 := Vector3(0.05, 0.05, 0.02) + c
		var a1 := a0 + Vector3(-0.17, 0, -0.06)              # the cup on its side, lid end towards the spill
		kit.tube("tea_cup", a0, a1, 0.047, 12)
		kit.sphere("tea_lid", a1 + (a1 - a0).normalized() * 0.005, 0.048, 4, 10)
		kit.tube("straw", a1, a1 + Vector3(-0.12, 0.05, 0.02), 0.006, 6)
	var sl := Vector3(-42.6, GROUND + 0.015, 109.3)          # slipper (藍白拖)
	kit.box("slipper", sl, Vector3(0.1, 0.025, 0.26), Basis(Vector3.UP, 0.7))
	kit.box("tea_lid", sl + Vector3(0, 0.025, 0), Vector3(0.11, 0.025, 0.07), Basis(Vector3.UP, 0.7))
	kit.sphere("helmet", Vector3(-85.7, GROUND + 0.08, 149.9), 0.16, 5, 10)   # helmet, half sunk as if rolled


func _ambience() -> void:
	for spec in [[WIND, Vector3(-40.0, 4.0, 150.0), 30.0, -14.0, 120.0], [DRIP, Vector3(-80.5, 1.0, 118.0), 3.0, -6.0, 20.0]]:
		var stream := spec[0] as AudioStreamWAV
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = stream.data.size() / 2   # 16-bit mono: frames
		var a := AudioStreamPlayer3D.new()
		a.stream = stream
		a.position = spec[1]
		a.unit_size = spec[2]
		a.volume_db = spec[3]
		a.max_distance = spec[4]
		a.bus = &"World"   # WP-092: rings in the space it is heard in
		a.autoplay = true
		add_child(a)
		ambience.append(a)
#endregion
