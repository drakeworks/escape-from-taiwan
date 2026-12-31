class_name MenuBackdrop
extends Control
## WP-149 (D-215), WP-230: the main menu's backdrop: Zhen on the hill over Xinyi, the city burning below him (the game's own Taipei, taken by
## tools/branding/title_scene.gd and laid over as a night by tools/branding/make_menu_backdrop.py), with a searchlight sweeping the sky, rain falling over it and a very
## slow drift in. The picture keeps its shape and covers the window whatever its size (the stage is the
## picture's 1920 x 1080, scaled to cover and centred). The left third is dark, so the menu reads over it.
## Added behind the menu by EFTMainMenu; it takes no input.
## Reduced motion (WP-150, D-216): the picture stands still: the beam held at its arc's middle, no drift, the rain's
## streaks frozen. It follows the option as it changes (the options menu opens over the backdrop).

const SIZE := Vector2(1920, 1080)
const BACKDROP := "res://game/assets/branding/menu_backdrop.png"
const BEAM := "res://game/assets/branding/menu_beam.png"
const RAIN := "res://game/menus/menu_rain.gdshader"
## Where the searchlight stands (in the picture), the arc it sweeps (degrees, 0 = right, -90 = up) and how long
## one sweep takes. The arc keeps the beam in the sky right of the menu.
const BEAM_FROM := Vector2(1392, 640)
const BEAM_ARC := Vector2(-116.0, -58.0)
const BEAM_PERIOD := 26.0
## The drift: how far in it zooms and how long one way takes.
const DRIFT := 0.035
const DRIFT_PERIOD := 70.0

var stage : Control
var picture : TextureRect
var beam : TextureRect
var rain : ColorRect
var t := 0.0
## True while reduced motion holds the backdrop still.
var still := false


func _ready() -> void:
	name = "MenuBackdrop"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	stage = Control.new()
	stage.name = "Stage"
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.size = SIZE
	stage.pivot_offset = SIZE * 0.5
	add_child(stage)
	picture = TextureRect.new()
	picture.name = "Picture"
	picture.texture = load(BACKDROP)
	picture.size = SIZE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(picture)
	beam = TextureRect.new()
	beam.name = "Beam"
	beam.texture = load(BEAM)
	beam.size = Vector2(1400, 340)
	beam.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	beam.stretch_mode = TextureRect.STRETCH_SCALE
	beam.pivot_offset = Vector2(0, beam.size.y * 0.5)
	beam.position = BEAM_FROM - beam.pivot_offset
	beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	beam.material = add
	beam.modulate = Color(1, 1, 1, 0.55)
	stage.add_child(beam)
	rain = ColorRect.new()
	rain.name = "Rain"
	rain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sm := ShaderMaterial.new()
	sm.shader = load(RAIN)
	rain.material = sm
	add_child(rain)
	resized.connect(_fit)
	var acc := get_node_or_null(^"/root/Accessibility")
	if acc:
		acc.changed.connect(_on_accessibility_changed)
	_on_accessibility_changed()
	_fit()
	_step(0.0)


func _on_accessibility_changed() -> void:
	var acc := get_node_or_null(^"/root/Accessibility")
	set_still(acc != null and bool(acc.reduced_motion))


## Holds the backdrop still (reduced motion) or lets it move again.
func set_still(on: bool) -> void:
	still = on
	(rain.material as ShaderMaterial).set_shader_parameter(&"motion", 0.0 if on else 1.0)
	_step(0.0)


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_step(delta)


## Moves the beam and the drift on by [param delta] seconds.
func _step(delta: float) -> void:
	if still:
		beam.rotation = deg_to_rad(lerpf(BEAM_ARC.x, BEAM_ARC.y, 0.5))
		stage.scale = Vector2.ONE * cover_scale()
		return
	t += delta
	var k := 0.5 - 0.5 * cos(TAU * t / BEAM_PERIOD)
	beam.rotation = deg_to_rad(lerpf(BEAM_ARC.x, BEAM_ARC.y, k))
	var d := 1.0 + DRIFT * (0.5 - 0.5 * cos(TAU * t / (2.0 * DRIFT_PERIOD)))
	stage.scale = Vector2.ONE * cover_scale() * d


## The scale at which the picture covers the backdrop.
func cover_scale() -> float:
	var s := size if size.x > 0 and size.y > 0 else SIZE
	return maxf(s.x / SIZE.x, s.y / SIZE.y)


func _fit() -> void:
	var s := size if size.x > 0 and size.y > 0 else SIZE
	stage.position = (s - SIZE) * 0.5
	stage.scale = Vector2.ONE * cover_scale()
