shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// WP-223: a push that goes through the air (a brute's palms, a scream): a bowl of it, open towards where it came from (PowerFx.push). UV.x round it, UV.y from
// its middle to its rim. The air is thickest near the rim: the street behind is bent there, and pale threads are drawn along it. Drawn before all that is
// seen through, as bend.gdshader.
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec4 tint : source_color = vec4(0.86, 0.90, 0.96, 0.6);
uniform float bend = 0.05;
uniform float k = 0.0;       // how far it has come, 0..1

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 way = vec2(sin(UV.x * 6.2832), cos(UV.x * 6.2832));
	float torn = clamp(0.25 + 1.1 * n(way * 2.2 + k * 1.2) * n(way * 5.1 - k * 2.0) * 1.8, 0.0, 1.0);
	float body = smoothstep(0.25, 0.80, UV.y) * (1.0 - smoothstep(0.84, 1.0, UV.y));      // thickest a little inside the rim, nothing at it
	float go = smoothstep(0.0, 0.12, k) * (1.0 - k) * (1.0 - k * 0.3);
	float air = body * go;
	float ripple = sin((UV.y * 3.0 - k * 2.0) * 6.2832);
	vec2 off = NORMAL.xy * (FRONT_FACING ? 1.0 : -1.0) * bend * air * (0.7 + 0.5 * ripple) * (0.4 + torn);
	// his own hands and what he holds (drawn at the very front of the depth) are not bent: they are this side of it
	off *= step(0.004, textureLod(depth_texture, SCREEN_UV + off * 1.12, 0.0).r) * step(0.004, textureLod(depth_texture, SCREEN_UV + off * 0.88, 0.0).r);
	vec2 to = clamp(SCREEN_UV + off, vec2(0.002), vec2(0.998));
	vec3 c = vec3(textureLod(screen, clamp(SCREEN_UV + off * 1.12, vec2(0.002), vec2(0.998)), 0.0).r, textureLod(screen, to, 0.0).g, textureLod(screen, clamp(SCREEN_UV + off * 0.88, vec2(0.002), vec2(0.998)), 0.0).b);
	float a = UV.x * 150.0;
	float thread = pow(n(vec2(a, UV.y * 1.3 - k * 2.0)) * 0.6 + n(vec2(a * 3.1, UV.y * 2.0 - k * 3.0)) * 0.4, 3.5);
	ALBEDO = c * (1.0 + 0.10 * air * ripple) + tint.rgb * tint.a * air * torn * (thread * 0.9 + 0.035);
	ALPHA = clamp(air * 8.0, 0.0, 1.0);
}
