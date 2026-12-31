class_name SignalMan
extends Node3D
## WP-215 (side_greenman): the lights for people at one crossing of Xinyi Road, still working: red, he stands; green, he walks, with the seconds over him, and
## for the last seven of them he runs. Drawn as the lamps are, out of dots.

const RED := 24.0
const GREEN := 34.0
const RUNS := 7.0
const DOTS := 32
const HEADS := [[Vector3(-2.0, 2.45, 95.72), PI], [Vector3(-2.0, 2.45, 54.28), 0.0], [Vector3(-1.72, 1.95, 96.0), PI * 0.5], [Vector3(-1.72, 1.95, 54.0), PI * 0.5]]

static var _stand : ImageTexture
static var _walk : Array[ImageTexture] = []
static var _run : Array[ImageTexture] = []

var x := 0.0
var green := false
var left := RED
var _t := 0.0
var _man : Array[StandardMaterial3D] = []       # below: green
var _still : Array[StandardMaterial3D] = []     # above: red
var _counts : Array[Label3D] = []
var _beeps : AudioStreamPlayer3D


func _ready() -> void:
	SignalMan.draw_him()
	for h : Array in HEADS:
		var head := StreetKit.single("signal_ped", Color.WHITE, 0.2)
		add_child(head)
		head.global_position = Vector3(x, 0, 0) + (h[0] as Vector3)
		head.rotation.y = h[1]
		_still.append(_lamp(head, 0.175))
		_man.append(_lamp(head, -0.175))
		var l := Label3D.new()
		l.font_size = 72
		l.pixel_size = 0.0034
		l.modulate = Color(1.0, 0.62, 0.12)
		l.outline_size = 0
		l.shaded = false
		l.position = Vector3(0, 0.175, 0.095)
		head.add_child(l)
		_counts.append(l)
	_beeps = AudioStreamPlayer3D.new()
	_beeps.stream = load("res://assets/Audio/Taiwan/crosswalk.ogg")
	_beeps.bus = &"World"
	_beeps.unit_size = 3.5
	_beeps.max_distance = 45.0
	add_child(_beeps)
	_beeps.global_position = Vector3(x - 2.0, 2.4, 95.8)
	_beeps.finished.connect(func(): if green: _beeps.play())
	_show()


func _lamp(head: Node3D, y: float) -> StandardMaterial3D:
	var q := MeshInstance3D.new()
	var m := QuadMesh.new()
	m.size = Vector2(0.29, 0.29)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.albedo_texture = _stand
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.material = mat
	q.mesh = m
	q.position = Vector3(0, y, 0.0925)
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	head.add_child(q)
	mat.set_meta(&"quad", q)
	return mat


## Six seconds more of red: he has just said that he knows nobody is coming.
func wait_a_little() -> void:
	if !green:
		left = clampf(left, 4.0, 7.0)


func _process(delta: float) -> void:
	left -= delta
	_t += delta
	if left <= 0.0:
		green = !green
		left = GREEN if green else RED
		if green:
			_beeps.play()
		else:
			_beeps.stop()
	_show()


func _show() -> void:
	var fast := green and left < RUNS
	var frames : Array = _run if fast else _walk
	var k := int(_t * (13.0 if fast else 7.0)) % 8
	for i in _man.size():
		(_man[i].get_meta(&"quad") as Node3D).visible = green
		(_still[i].get_meta(&"quad") as Node3D).visible = !green
		_counts[i].visible = green
		if green:
			_man[i].albedo_texture = frames[k]
			_man[i].albedo_color = Color(0.25, 1.9, 0.95)
			_counts[i].text = "%d" % ceili(left)
		else:
			_still[i].albedo_color = Color(2.0, 0.22, 0.12)


## The man out of dots: standing, eight steps of a walk, eight of a run.
static func draw_him() -> void:
	if _stand:
		return
	_stand = _frame(-1.0, false)
	for k in 8:
		_walk.append(_frame(k / 8.0, false))
		_run.append(_frame(k / 8.0, true))


static func _frame(phase: float, run: bool) -> ImageTexture:
	var img := Image.create(DOTS * 4, DOTS * 4, true, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var lit := {}
	var line := func(a: Vector2, b: Vector2, w: float) -> void:
		var n := int(a.distance_to(b) * 3.0) + 1
		for i in n + 1:
			var c := a.lerp(b, float(i) / n)
			for dx in range(-2, 3):
				for dy in range(-2, 3):
					var q := Vector2i(roundi(c.x) + dx, roundi(c.y) + dy)
					if Vector2(q).distance_to(c) <= w:
						lit[q] = true
	var lean := 3.2 if run else (0.8 if phase >= 0.0 else 0.0)
	var bob := absf(sin(phase * TAU)) * (1.6 if run else 0.7) if phase >= 0.0 else 0.0
	var hip := Vector2(15.5, 18.0 - bob)
	var neck := hip + Vector2(lean, -8.0)
	line.call(neck + Vector2(lean * 0.25, -3.6), neck + Vector2(lean * 0.25, -3.6), 2.6)   # his head
	line.call(hip, neck, 1.9)
	if phase < 0.0:
		for s in [-1.0, 1.0]:
			line.call(hip + Vector2(s, 0), hip + Vector2(s * 1.8, 10.5), 1.2)
			line.call(neck + Vector2(s * 1.8, 0.6), neck + Vector2(s * 4.0, 8.0), 1.0)
	else:
		var wide := 0.95 if run else 0.52
		for s in [0.0, 0.5]:
			var a : float = sin((phase + s) * TAU) * wide
			var bend : float = maxf(cos((phase + s) * TAU), 0.0) * (1.5 if run else 0.55)
			var knee := hip + Vector2(sin(a), cos(a)) * 5.6
			line.call(hip, knee, 1.25)
			line.call(knee, knee + Vector2(sin(a - bend), cos(a - bend)) * 5.6, 1.15)
			var b : float = -a * 1.05
			var elbow := neck + Vector2(0, 1.0) + Vector2(sin(b), cos(b)) * 4.4
			line.call(neck + Vector2(0, 1.0), elbow, 1.0)
			line.call(elbow, elbow + Vector2(sin(b + (1.5 if run else 0.5)), cos(b + (1.5 if run else 0.5))) * 3.8, 1.0)
	for q : Vector2i in lit:
		if q.x < 0 or q.y < 0 or q.x >= DOTS or q.y >= DOTS:
			continue
		for i in 3:
			for j in 3:
				img.set_pixel(q.x * 4 + i, q.y * 4 + j, Color.WHITE)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
