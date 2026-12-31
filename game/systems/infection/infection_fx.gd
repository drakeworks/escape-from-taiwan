extends CanvasLayer
class_name InfectionFX
## Blurred-vision pulse for the infection (WP-031): a full-screen blur and dark vignette that fade in and
## out. Created on the first pulse; Infection skips it when the accessibility setting is off.

const SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float strength = 0.0;
void fragment() {
	vec4 c = textureLod(screen_tex, SCREEN_UV, strength * 3.0);
	float v = smoothstep(0.35, 0.85, distance(SCREEN_UV, vec2(0.5)));
	c.rgb = mix(c.rgb, c.rgb * vec3(0.55, 0.45, 0.4), v * strength);
	COLOR = vec4(c.rgb, 1.0);
}
"""

var rect : ColorRect
var material : ShaderMaterial
var _tween : Tween
var _strength := 0.0
## The headless test server has no material storage; the value is still tracked.
var _render := DisplayServer.get_name() != "headless"


func _init() -> void:
	layer = 4
	rect = ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER
	material = ShaderMaterial.new()
	material.shader = sh
	rect.material = material
	rect.visible = false
	add_child(rect)


func strength() -> float:
	return _strength


## One pulse up to [param peak] (0-1) and back over about 2.5 s.
func pulse(peak: float) -> void:
	if _tween:
		_tween.kill()
	rect.visible = true
	_tween = create_tween()
	_tween.tween_method(_set_strength, 0.0, peak, 0.8)
	_tween.tween_interval(0.6)
	_tween.tween_method(_set_strength, peak, 0.0, 1.1)
	_tween.tween_callback(func(): rect.visible = false)


func _set_strength(v: float) -> void:
	_strength = v
	if _render:
		material.set_shader_parameter("strength", v)
