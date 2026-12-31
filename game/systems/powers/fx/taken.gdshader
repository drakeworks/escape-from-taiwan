shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
// WP-223: the infected on Zhen's strings (PUPPET): it stays the body it is; violet threads run over it and tighten, its outline burns a little.
uniform vec4 tint : source_color = vec4(0.62, 0.30, 1.0, 1.0);
uniform float shown = 0.0;
uniform float pull = 0.0;        // a jerk on the strings: everything flares
varying vec3 in_it;

float h(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1, 0, 0)), f.x), mix(h(i + vec3(0, 1, 0)), h(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(h(i + vec3(0, 0, 1)), h(i + vec3(1, 0, 1)), f.x), mix(h(i + vec3(0, 1, 1)), h(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	in_it = VERTEX;
	VERTEX += NORMAL * 0.0015;
}

void fragment() {
	float edge = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	vec3 q = in_it * vec3(13.0, 7.0, 13.0);
	float a = abs(n(q + vec3(0.0, TIME * 0.5, 0.0)) - 0.5), b = abs(n(q * 1.9 + 11.0) - 0.5);
	float run = 0.5 + 0.5 * sin(in_it.y * 9.0 - TIME * 7.0);                 // it is pulled upwards
	float threads = smoothstep(0.030, 0.0, a) * (0.35 + 0.65 * run) + 0.5 * smoothstep(0.022, 0.0, b);
	float rim = edge * edge * edge;
	ALBEDO = tint.rgb * (0.9 + 0.8 * rim) + vec3(0.5, 0.4, 0.6) * threads * 0.6 + vec3(0.9, 0.8, 1.0) * pull * 0.6;
	ALPHA = clamp(rim * 0.62 + threads * 0.70 + pull * (0.25 + rim), 0.0, 0.95) * shown;
}
