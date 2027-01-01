class_name PowerPanel
extends Control
## WP-218 (D-291): the equipped power at the lower left ([Vitals] gives it its place over the quick slots, WP-248): its picture in a ring that fills while it recharges, its name, the serum it costs (red when there
## is not enough), the keys. Made and fed by the PowerCaster ([method show_power]); it springs once when the power is ready again or another is taken.

const RING := 34.0
const READY := Color(0.20, 0.85, 0.80)
const WAIT := Color(0.55, 0.60, 0.62)
const POOR := Color(1.0, 0.36, 0.28)
const ICONS := "res://game/systems/powers/icons/%s.png"

var id : StringName = &""
var charge := 1.0              # 0..1: how far it has recharged
var ready_ := true
var _pic : Texture2D
var _name : Label
var _line : Label
var _wait : Label
var _pop := 0.0
var _poor := false
var _casting := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = 24.0
	offset_right = 330.0
	offset_top = -232.0
	offset_bottom = -156.0
	_name = _text(20, Vector2(RING * 2.0 + 14.0, 12.0), HORIZONTAL_ALIGNMENT_LEFT)
	_line = _text(16, Vector2(RING * 2.0 + 14.0, 38.0), HORIZONTAL_ALIGNMENT_LEFT)
	_line.add_theme_color_override(&"font_color", Color(0.86, 0.88, 0.88))
	_wait = _text(20, Vector2(0, RING - 14.0), HORIZONTAL_ALIGNMENT_CENTER)
	_wait.size = Vector2(RING * 2.0, 28)


func _text(size_: int, at: Vector2, al: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.position = at
	l.horizontal_alignment = al
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override(&"font_size", size_)
	l.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override(&"outline_size", 5)
	add_child(l)
	return l


## The picture for [param d]: its own (icons/<id>.png), else its syringe.
static func picture(d: PowerDefinition) -> Texture2D:
	var f := ICONS % d.id
	return load(f) if ResourceLoader.exists(f) else d.icon


## What is shown now. [param left] and [param whole]: s of recharging left, and in all.
func show_power(d: PowerDefinition, title: String, cost: float, have: float, left: float, whole: float, casting: bool, others: bool) -> void:
	visible = d != null
	if d == null:
		return
	var now_ready := left <= 0.0 and !casting
	var c := 1.0 - clampf(left / maxf(whole, 0.01), 0.0, 1.0)
	var poor := have < cost
	if d.id == id and now_ready == ready_ and is_equal_approx(c, charge) and poor == _poor and casting == _casting and _name.text == title:
		return
	if d.id != id or (now_ready and !ready_):
		_pop = 1.0
	if d.id != id:
		_pic = picture(d)
	id = d.id
	charge = c
	ready_ = now_ready
	_poor = poor
	_casting = casting
	_name.text = title
	_name.modulate.a = 1.0 if now_ready else 0.72
	var use := InputLabels.label(&"power_use")
	_line.text = "[%s]   %d serum%s" % [use, roundi(cost), "      [%s] next" % (("hold " + use) if InputLabels.using_pad() else InputLabels.label(&"power_cycle")) if others else ""]
	_line.modulate = POOR if poor else Color.WHITE
	_wait.text = "%d" % ceili(left) if left > 0.0 and !casting else ""
	queue_redraw()


func _process(delta: float) -> void:
	if _pop > 0.0:
		_pop = maxf(_pop - delta * 3.2, 0.0)
		queue_redraw()


func _draw() -> void:
	var c := Vector2(RING, RING)
	var r := RING * (1.0 + 0.16 * sin(_pop * PI))
	draw_circle(c, r, Color(0.03, 0.04, 0.05, 0.72))
	if _pic:
		var s := r * 1.62
		draw_texture_rect(_pic, Rect2(c - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, 1.0 if ready_ or _casting else 0.38))
	draw_arc(c, r - 1.5, 0.0, TAU, 48, Color(1, 1, 1, 0.14), 3.0, true)
	var col := POOR if _poor else (READY if ready_ or _casting else WAIT)
	if charge > 0.0:
		draw_arc(c, r - 1.5, -PI * 0.5, -PI * 0.5 + TAU * charge, 48, col, 3.0, true)
	if _pop > 0.0:
		draw_arc(c, r + (1.0 - _pop) * 16.0, 0.0, TAU, 48, Color(col, _pop * 0.7), 2.0, true)
