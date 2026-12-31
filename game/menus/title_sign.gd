class_name TitleSign
extends Control
## The title (WP-230): Taiwan's green emergency-exit sign, lit (tools/branding/make_title_sign.py), its light on the night round it. One of its tubes is tired: now
## and then it stutters. Reduced motion (WP-150): it burns steadily.

const PICTURE := "res://game/assets/branding/title_sign.png"
const GLOW := "res://game/assets/branding/title_glow.png"
const SIZE := Vector2(580, 148)
const EDGE := 13.0                   # the picture's empty edge (the box's shadow)

var box : TextureRect
var glow : TextureRect
var _next := 7.0                     # s to the next stutter
var _t := -1.0                       # s into one


func _ready() -> void:
	name = "TitleSign"
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow = _picture(GLOW, Rect2(-SIZE.x * 0.33, -SIZE.y * 1.12, SIZE.x * 1.66, SIZE.x * 0.83))
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = add
	box = _picture(PICTURE, Rect2(-EDGE, 0, SIZE.x, SIZE.y))


func _picture(path: String, r: Rect2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.position = r.position
	t.size = r.size
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	return t


func _process(delta: float) -> void:
	var acc := get_node_or_null(^"/root/Accessibility")
	if acc and acc.reduced_motion:
		_light(1.0)
		return
	if _t < 0.0:
		_next -= delta
		if _next <= 0.0:
			_t = 0.0
			_next = randf_range(9.0, 22.0)
		return
	_t += delta
	_light(1.0 if _t > 0.62 else [1.0, 0.62, 0.95, 0.55, 1.0, 1.0, 0.7, 1.0][int(_t / 0.08) % 8])
	if _t > 0.62:
		_t = -1.0


func _light(k: float) -> void:
	box.modulate = Color(k, k, k)
	glow.modulate = Color(k, k, k)
