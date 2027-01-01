extends CanvasLayer
class_name CombatFeedbackHUD
## Hit marker and damage-direction indicator (WP-020), drawn in code around the screen centre.
## Hit marker: four short diagonal strokes; white = body, amber = head, red and larger = kill; fades fast.
## Hurt: a red arc on a ring around the centre, pointing at the attacker; fades over a second.
## The veil (WP-206): blood at the edges of the view, thicker with a worse wound, gone in [constant WOUND_TIME] s; below [constant LOW] of the
## health it stays, and beats slowly (still with reduced motion). Without blood (Accessibility.gore) it is a dark edge instead.

const COLOURS := {&"body": Color(1, 1, 1), &"head": Color(1.0, 0.72, 0.15), &"kill": Color(0.95, 0.15, 0.12)}
const HIT_TIME := 0.25
const HURT_TIME := 1.0
const RING := 120.0
const WOUND_TIME := 1.6
const LOW := 0.35
const VEIL := "res://assets/VFX/fx/hurt.png"

var canvas : Control
var veil : TextureRect
## The player's health, 0..1 (CombatFeedback).
var health := 1.0
var _wound := 0.0
var _beat := 0.0
var hit_kind : StringName = &""
var hit_left := 0.0
## Active hurt arcs: [angle, time left].
var arcs : Array = []


func _init() -> void:
	layer = 6
	add_to_group(PlayerHudManager.LAYERS)
	veil = TextureRect.new()
	veil.name = "Veil"
	veil.texture = load(VEIL)
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	veil.stretch_mode = TextureRect.STRETCH_SCALE
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.visible = false
	var under := CanvasLayer.new()   # under the rest of the HUD: the bars stay readable
	under.name = "VeilLayer"
	under.layer = -1
	under.add_child(veil)
	add_child(under)
	canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(_draw_feedback)
	add_child(canvas)


func show_hit(kind: StringName) -> void:
	hit_kind = kind
	hit_left = HIT_TIME * (1.6 if kind == &"kill" else 1.0)
	canvas.queue_redraw()


func show_hurt(angle: float) -> void:
	arcs.append([angle, HURT_TIME])
	if arcs.size() > 4:
		arcs.pop_front()
	canvas.queue_redraw()


func show_wound(damage: float) -> void:
	_wound = maxf(_wound, clampf(0.30 + damage / 45.0, 0.0, 1.0))


## How much of the veil shows now, 0..1.
func veil_amount() -> float:
	var low := smoothstep(LOW, 0.05, health) if health < LOW and health > 0.0 else 0.0
	var beat := 0.82 + 0.18 * pow(absf(sin(_beat * PI * 0.95)), 3.0) if Accessibility.motion() > 0.0 else 0.9
	return clampf(maxf(_wound, low * 0.85 * beat), 0.0, 1.0)


func _veil(delta: float) -> void:
	_wound = maxf(0.0, _wound - delta / WOUND_TIME)
	_beat += delta
	var a := veil_amount()
	veil.visible = a > 0.01
	if veil.visible:
		veil.modulate = Color(1, 1, 1, a * 0.85) if Accessibility.gore == "full" else (Color(1, 1, 1, a * 0.45) if Accessibility.gore == "less" else Color(0.05, 0.05, 0.05, a * 0.7))


func is_hit_visible() -> bool:
	return hit_left > 0.0


func _process(delta: float) -> void:
	_veil(delta)
	if hit_left <= 0.0 and arcs.is_empty():
		return
	hit_left = maxf(0.0, hit_left - delta)
	for a in arcs:
		a[1] -= delta
	arcs = arcs.filter(func(a): return a[1] > 0.0)
	canvas.queue_redraw()


func _draw_feedback() -> void:
	var c := canvas.size * 0.5
	if hit_left > 0.0:
		var col : Color = Accessibility.colour(StringName("hit_" + String(hit_kind)), COLOURS.get(hit_kind, Color.WHITE))   # WP-098
		col.a = clampf(hit_left / HIT_TIME, 0.0, 1.0)
		var r0 := 9.0 if hit_kind != &"kill" else 11.0
		var r1 := 17.0 if hit_kind != &"kill" else 24.0
		for k in 4:
			var d := Vector2.from_angle(PI * 0.25 + k * PI * 0.5)
			canvas.draw_line(c + d * r0, c + d * r1, col, 3.0 if hit_kind == &"kill" else 2.0, true)
	for a in arcs:
		var col : Color = Accessibility.colour(&"hurt", Color(0.9, 0.1, 0.08))   # WP-098: the palette
		col.a = clampf(float(a[1]) / HURT_TIME, 0.0, 1.0) * 0.85
		var mid : float = float(a[0]) - PI * 0.5   # 0 = up on screen
		canvas.draw_arc(c, RING, mid - 0.35, mid + 0.35, 20, col, 10.0, true)
