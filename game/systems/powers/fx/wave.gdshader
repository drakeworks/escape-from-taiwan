shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, specular_disabled, diffuse_lambert_wrap;
// WP-218: dust that runs out over the ground in a ring; k 0..1 how far it has come. WP-223: rolled along by its own front, thin threads drawn out behind it,
// and lit as something that has a height; what stands up from the ground is PowerFx.wave's own puffs.
uniform vec4 tint : source_color = vec4(0.75, 0.70, 0.62, 0.7);
uniform float k = 0.0;
uniform float half_angle = 4.0;      // how wide the wedge is it runs in, each side of -z (rad; more than pi: all round)

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}
float f(vec2 p) { return n(p) * 0.50 + n(p * 2.3 + 7.0) * 0.28 + n(p * 5.1 + 3.0) * 0.15 + n(p * 11.0) * 0.07; }

float thick(vec2 p) {
	float r = length(p);
	vec2 d = p / max(r, 0.001);
	float roll = f(d * 5.0 + p * 6.0 - d * k * 5.0);                        // it turns over as it goes
	float threads = f(vec2(atan(p.y, p.x) * 9.0, r * 2.2 - k * 2.0));       // and is drawn out along its way
	float at = k * 0.90 + (roll - 0.5) * 0.16;
	float front = smoothstep(at, at - 0.05, r) * smoothstep(at - 0.12 - 0.42 * k, at - 0.02, r);
	float wedge = 1.0 - smoothstep(half_angle - 0.45, half_angle, abs(atan(p.x, -p.y)) + (roll - 0.5) * 0.5);
	return front * wedge * clamp(mix(threads, roll, smoothstep(at - 0.25, at, r)) * 1.7 - 0.35, 0.0, 1.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float a = thick(p);
	float e = 0.012;
	vec2 g = vec2(thick(p + vec2(e, 0.0)) - a, thick(p + vec2(0.0, e)) - a) / e;
	vec3 up = normalize(vec3(-g.x * 0.10, 1.0, -g.y * 0.10));
	NORMAL = normalize((VIEW_MATRIX * vec4(up, 0.0)).xyz);
	ALBEDO = tint.rgb * (0.65 + 0.5 * a);
	ROUGHNESS = 1.0;
	ALPHA = clamp(a, 0.0, 1.0) * tint.a * pow(1.0 - k, 0.7) * smoothstep(0.0, 0.10, k);
}
