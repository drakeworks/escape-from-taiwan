class_name PowerParticles
extends Node3D
## WP-218 (D-291): the particles of all the powers: two rings of instances, one of light (sparks, fire, flashes), one of matter (smoke, drops, froth, scraps
## of paper), drawn in one call each however many rockets fly. An instance is written once, when it is born (or before: [param delay]), and moves by itself
## in the shader (fx/particles.gdshaderinc), so a storm costs the processor only its launching. The oldest go when a ring is full.
## One for the scene ([method of]); the player's PowerCaster has it ready from the start, so its shaders are warm.

const DIR := "res://assets/powers/fx/"
const GLOW_MAX := 4096
const PUFF_MAX := 1024
## The cells of sheet_glow.png.
## SHOCK: the torn front of a blow; BLOW: what flies off it, to the right (drawn with a tail it goes that way).
enum Glow { SOFT, STREAK, STAR, CORE, SHOCK, FIRE_A, FIRE_B, FIRE_C, EMBER, FORK_A, FORK_B, BLOW, RAGGED, DASH, RAYS, SPECKS }
## The cells of sheet_puff.png (0-7: smoke; WISP: dust that flies, its head on the right: with a tail).
enum Puff { SMOKE, DROP = 8, SPLASH = 9, FROTH = 10, GRIT = 11, PAPER_A = 12, PAPER_B = 13, WISP_A = 14, WISP_B = 15 }

var born := {&"glow": 0, &"puff": 0}      # how many ever (for the tests)
var _rings := {}                          # name -> [multimesh instance, material, next, capacity]
var _now := 0.0
var _until := 0.0


## The scene's particles, made when there are none yet.
static func of(tree: SceneTree) -> PowerParticles:
	for n in tree.get_nodes_in_group(&"power_particles"):
		if !n.is_queued_for_deletion():
			return n as PowerParticles
	var p := PowerParticles.new()
	p.name = "PowerParticles"
	tree.current_scene.add_child(p)
	return p


func _init() -> void:
	add_to_group(&"power_particles")
	top_level = true
	for r in [[&"glow", GLOW_MAX, "particles_glow", "sheet_glow"], [&"puff", PUFF_MAX, "particles_puff", "sheet_puff"]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://game/systems/powers/fx/%s.gdshader" % r[2])
		m.set_shader_parameter(&"sheet", load(DIR + r[3] + ".png"))
		var q := QuadMesh.new()
		q.material = m
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = q
		mm.instance_count = r[1]
		mm.visible_instance_count = 0
		var mi := MultiMeshInstance3D.new()
		mi.name = String(r[0]).capitalize()
		mi.multimesh = mm
		mi.custom_aabb = AABB(Vector3(-4000, -4000, -4000), Vector3(8000, 8000, 8000))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.sorting_offset = 900.0 if r[0] == &"puff" else 1000.0      # its place says nothing of where its particles are: over whatever else is seen through
		mi.visible = false
		add_child(mi)
		_rings[r[0]] = [mi, m, 0, r[1]]


func _ready() -> void:
	global_transform = Transform3D.IDENTITY
	set_process(false)


func _process(delta: float) -> void:
	_now += delta
	for k in _rings:
		(_rings[k][1] as ShaderMaterial).set_shader_parameter(&"now", _now)
	if _now > _until:      # nothing left: rest, and begin again from nought
		_now = 0.0
		_until = 0.0
		for k in _rings:
			_rings[k][2] = 0
			(_rings[k][0] as MultiMeshInstance3D).visible = false
			(_rings[k][0] as MultiMeshInstance3D).multimesh.visible_instance_count = 0
		set_process(false)


## How many are in the air now, at most (their places in the rings).
func alive() -> int:
	return (_rings[&"glow"][0] as MultiMeshInstance3D).multimesh.visible_instance_count + (_rings[&"puff"][0] as MultiMeshInstance3D).multimesh.visible_instance_count if is_processing() else 0


## Light: [param cell] of Glow. [param sizes] (m) at first and at last; [param tail]: seconds of its way drawn behind it.
func glow(cell: int, at: Vector3, v: Vector3, sizes: Vector2, life: float, c: Color, gravity := 0.0, drag := 0.0, tail := 0.0, delay := 0.0, turn := 0.0) -> void:
	_put(&"glow", cell, at, v, sizes, life, c, gravity, drag, 0.0, tail, delay, turn)


## Matter: [param cell] of Puff; the colour's alpha is how thick.
func puff(cell: int, at: Vector3, v: Vector3, sizes: Vector2, life: float, c: Color, gravity := 0.0, drag := 0.0, wander := 0.0, delay := 0.0, turn := 0.0, tail := 0.0) -> void:
	_put(&"puff", cell, at, v, sizes, life, c, gravity, drag, wander, tail, delay, turn)


func _put(ring: StringName, cell: int, at: Vector3, v: Vector3, sizes: Vector2, life: float, c: Color, gravity: float, drag: float, wander: float, tail: float, delay: float, turn: float) -> void:
	var r : Array = _rings[ring]
	var mi := r[0] as MultiMeshInstance3D
	var mm := mi.multimesh
	var i : int = r[2] % r[3]
	r[2] += 1
	born[ring] += 1
	mm.set_instance_transform(i, Transform3D(v, Vector3(gravity, drag, wander), Vector3(sizes.x, sizes.y, tail), at))
	mm.set_instance_color(i, c)
	mm.set_instance_custom_data(i, Color(_now + delay, life, float(cell), turn))
	if mm.visible_instance_count <= i:
		mm.visible_instance_count = i + 1
	_until = maxf(_until, _now + delay + life)
	if !is_processing():
		mi.visible = true
		set_process(true)
	elif !mi.visible:
		mi.visible = true


#region What several powers share
## Sparks thrown from [param at] round [param dir] (in a cone of [param spread], 0..1; 1 all round).
func sparks(at: Vector3, dir: Vector3, n: int, speed: float, c: Color, spread := 1.0, life := 0.5, size := 0.05, gravity := 7.0, delay := 0.0) -> void:
	for k in n:
		var d := (dir * (1.0 - spread) + _any() * spread).normalized()
		glow(Glow.STREAK, at, d * speed * randf_range(0.35, 1.0), Vector2(size, size * 0.4), life * randf_range(0.5, 1.0), c, gravity, 1.6, 0.045, delay)


## A puff of [param n] clouds that spread along the ground or rise.
func cloud(at: Vector3, n: int, reach: float, size: float, life: float, c: Color, rise := 0.35, flat := 0.35, delay := 0.0) -> void:
	for k in n:
		var d := _any() * reach
		d.y = absf(d.y) * flat + rise
		puff(randi() % 8, at + d * 0.10, d, Vector2(size * randf_range(0.35, 0.55), size * randf_range(0.8, 1.25)), life * randf_range(0.7, 1.0), c, 0.0, 1.9, 0.15, delay, randf_range(-0.08, 0.08))


## A blow has landed at [param at] and goes on to [param out]: a white heart for a blink, light flung off the far side, the torn front of it in the air, grit
## and dust driven the same way. [param size]: 1 for a stool against a chest; [param bright] 0..1: how much of the light (air that strikes gives none).
func blow(at: Vector3, out: Vector3, size: float, c: Color, dust: Color, bright := 1.0) -> void:
	var d := out.normalized() if out.length() > 0.01 else Vector3.UP
	if bright > 0.0:
		glow(Glow.CORE, at, Vector3.ZERO, Vector2(0.45, 0.75) * size, 0.085, Color(c, 1.2 * bright))
		glow(Glow.SOFT, at, Vector3.ZERO, Vector2(2.4, 1.8) * size, 0.16, Color(c, 0.40 * bright))
		glow(Glow.STAR, at, Vector3.ZERO, Vector2(0.5, 1.4) * size, 0.12, Color(c, 0.8 * bright))
		sparks(at, d, 9, 11.0 * size, Color(c, 1.2 * bright), 0.45, 0.42, 0.045 * size, 9.0)
		for k in 3:
			glow(Glow.BLOW, at - d * 0.25 * size, (d + _any() * 0.35).normalized() * (13.0 - 2.0 * k) * size, Vector2(0.95, 0.70) * size, 0.15 + 0.03 * k, Color(c, (1.1 - 0.25 * k) * bright), 0.0, 6.0, 0.13)
	glow(Glow.SHOCK, at + d * 0.1, d * 1.5, Vector2(0.35, 1.9) * size, 0.16, Color(c, lerpf(0.20, 0.34, bright)))
	for k in 3:
		puff(Puff.GRIT, at + _any() * 0.12, (d * randf_range(3.5, 7.0) + _any() * 1.6 + Vector3(0, 1.2, 0)) * size, Vector2(0.22, 0.75) * size, randf_range(0.35, 0.6), Color(dust.darkened(0.45), 0.95), 9.0, 1.2, 0.0, 0.0, randf_range(-1.0, 1.0))
	for k in 5:
		puff(randi() % 8, at + _any() * 0.15, (d * randf_range(1.0, 5.0) + _any() * 1.1) * size, Vector2(0.35, randf_range(1.0, 1.7)) * size, randf_range(0.5, 1.0), dust, -0.3, 3.0, 0.1, 0.0, randf_range(-0.12, 0.12))
	for k in 4:
		puff(Puff.WISP_A + k % 2, at, (d + _any() * 0.45).normalized() * randf_range(5.0, 9.0) * size, Vector2(0.16, 0.42) * size, randf_range(0.28, 0.45), Color(dust, dust.a * 0.9), 0.0, 3.2, 0.0, 0.0, 0.0, 0.16)


static func _any() -> Vector3:
	var y := randf_range(-1.0, 1.0)
	var a := randf() * TAU
	var r := sqrt(1.0 - y * y)
	return Vector3(cos(a) * r, y, sin(a) * r)
#endregion
