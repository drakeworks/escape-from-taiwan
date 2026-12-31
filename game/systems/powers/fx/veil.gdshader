shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
// WP-223: what a power does to his own sight, over the whole picture (PowerFx.veil): its edges close in in a colour and beat with his heart, and a wave
// runs out from him over everything there is, drawing the street's outline as it passes.
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec4 tint : source_color = vec4(1.0, 0.10, 0.06, 1.0);
uniform vec3 from = vec3(0.0);
uniform float front = -1.0;      // m; below 0: no wave
uniform float reach = 30.0;
uniform float edge = 0.0;        // how much of the edges it takes, 0..1
uniform float beat = 0.0;

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 0.0, 1.0);
}

vec3 place(vec2 uv, mat4 inv_p, mat4 inv_v) {
	vec4 q = inv_p * vec4(uv * 2.0 - 1.0, textureLod(depth_texture, uv, 0.0).r, 1.0);
	return (inv_v * vec4(q.xyz / q.w, 1.0)).xyz;
}

void fragment() {
	vec2 p = (SCREEN_UV - 0.5) * vec2(1.9, 2.0);
	float r = length(p * p * (0.35 + 0.65 * abs(p)));
	float smoke = n(p * 3.0 + vec2(0.0, TIME * 0.25)) * 0.6 + n(p * 7.0 - vec2(TIME * 0.2, 0.0)) * 0.4;
	float side = smoothstep(0.35 - 0.10 * beat, 1.35, r + (smoke - 0.5) * 0.35) * edge * (0.72 + 0.28 * beat);
	float wave = 0.0;
	if (front > 0.0 && front < reach) {
		vec3 w = place(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
		float d = front - distance(w, from);
		float left = 1.0 - front / reach;
		float line = exp(-d * d / (0.0014 * (1.0 + front * front * 0.02)));
		float wake = step(0.0, d) * exp(-d / (0.8 + front * 0.10));
		float after = smoothstep(0.10, 0.0, abs(fract(d * 1.1) - 0.5)) * step(0.4, d);      // thin rings after it
		wave = (line * 0.95 + wake * (0.17 + 0.22 * after)) * pow(left, 0.6);
	}
	ALBEDO = mix(tint.rgb * mix(0.16, 0.45, beat), tint.rgb * 1.3, clamp(wave * 2.0, 0.0, 1.0));
	ALPHA = clamp(max(side * 0.85, wave) * tint.a, 0.0, 0.95);
}
