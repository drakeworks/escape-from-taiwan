shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// WP-218: the air of a shock wave: what is behind it, bent. The picture it bends is the one of the solid things, so it is drawn before everything that is
// seen through (PowerFx: render_priority), or it would wipe that away (WP-223).
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest, repeat_disable;
uniform float strength = 0.0;
varying float torn;

void vertex() {
	float a = atan(VERTEX.x, VERTEX.z);
	torn = 0.72 + 0.28 * sin(a * 5.0 + 1.0) * sin(a * 3.0) + 0.12 * sin(a * 17.0);
}

void fragment() {
	float band = sin(UV.y * 3.14159);
	band *= band;
	float rim = pow(1.0 - abs(NORMAL.z), 1.5);
	vec2 off = NORMAL.xy * strength * band * torn * (0.35 + rim);
	off *= step(0.004, textureLod(depth_texture, SCREEN_UV + off, 0.0).r);      // not his own hands
	vec3 c = textureLod(screen, clamp(SCREEN_UV + off, vec2(0.002), vec2(0.998)), 0.0).rgb;
	ALBEDO = c * (1.0 + rim * band * strength * 4.0);
	ALPHA = band * clamp(strength * 60.0, 0.0, 1.0);
}
