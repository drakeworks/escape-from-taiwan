shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
// WP-223: one of the hive, felt through walls (HIVE SENSE): not a red shape cut out of the street but a body of dark red glass, its outline alight, the
// virus running in threads under its skin and a heart going in its chest. Whoever the wave has just reached flares.
uniform vec4 tint : source_color = vec4(1.0, 0.12, 0.08, 1.0);
uniform float shown = 0.0;       // 0..1
uniform float front = 0.0;       // how far the wave has come (m) from
uniform vec3 from = vec3(0.0);
uniform float beat = 0.0;        // the heart, 0..1
varying vec3 at;
varying vec3 in_it;
varying float far;

float h(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1, 0, 0)), f.x), mix(h(i + vec3(0, 1, 0)), h(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(h(i + vec3(0, 0, 1)), h(i + vec3(1, 0, 1)), f.x), mix(h(i + vec3(0, 1, 1)), h(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	in_it = VERTEX;
	far = distance(NODE_POSITION_WORLD, from);
}

void fragment() {
	float edge = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float rim = edge * edge * edge;
	vec3 q = in_it * vec3(9.0, 5.5, 9.0) + vec3(0.0, -TIME * 0.35, 0.0);
	float a = abs(n(q) - 0.5), b = abs(n(q * 2.1 + 5.0) - 0.5);
	float threads = smoothstep(0.045, 0.0, a) + 0.6 * smoothstep(0.05, 0.0, b);
	float heart = exp(-dot(in_it - vec3(0.02, 1.28, 0.0), in_it - vec3(0.02, 1.28, 0.0)) / 0.016);
	float d = front - distance(at, from);
	float on = clamp(d + 0.5, 0.0, 1.0);
	float flare = on * exp(-max(d, 0.0) / 1.6) * step(0.0, 40.0 - front);
	vec3 hot = vec3(1.0, 0.62, 0.42);
	ALBEDO = tint.rgb * (0.10 + 1.15 * rim + 0.55 * threads * (0.6 + 0.4 * beat)) + hot * (heart * (0.25 + 1.4 * beat) + flare * (0.25 + rim) + pow(edge, 9.0) * 0.30);
	ALPHA = clamp(0.30 + 0.75 * rim + 0.30 * threads + heart * 0.7 + flare * 0.5, 0.0, 0.96) * on * shown * tint.a;
}
