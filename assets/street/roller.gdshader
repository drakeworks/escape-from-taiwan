shader_type spatial;
render_mode cull_disabled;
// A roller shutter's slats on a flat box (WP-204): the box is [drop] metres high, scaled from 1; the slats are counted from its foot, so
// that they come down with it. A little rust and dirt towards the foot.

uniform float drop = 1.0;
uniform vec3 colour : source_color = vec3(0.60, 0.61, 0.60);
uniform float slat = 0.078;

varying vec3 at;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	at = vec3(VERTEX.x, (VERTEX.y + 0.5) * drop, VERTEX.z);
}

void fragment() {
	float n = at.y / slat;
	float f = fract(n);
	float far = clamp(fwidth(n) * 1.4, 0.0, 1.0);
	float seam = smoothstep(0.0, 0.10, f) * smoothstep(1.0, 0.90, f);
	float curve = (f - 0.5) * 1.5;   // each slat bulges a little
	vec3 up = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	NORMAL = normalize(mix(NORMAL + up * curve * 0.55, NORMAL, far));
	float dirt = noise(at.xy * vec2(1.7, 3.0)) * 0.6 + noise(at.xy * vec2(9.0, 21.0)) * 0.4;
	float streak = noise(vec2(at.x * 14.0, at.y * 0.7));
	float low = smoothstep(1.1, 0.0, at.y);
	vec3 col = colour * mix(0.82, 1.08, dirt) * mix(mix(0.42, 1.0, seam), 0.92, far);
	col = mix(col, vec3(0.30, 0.17, 0.09), smoothstep(0.62, 0.95, streak) * (0.18 + 0.45 * low));
	col *= mix(1.0, 0.72, low * dirt);
	ALBEDO = col;
	METALLIC = 0.35;
	ROUGHNESS = 0.42 + 0.35 * dirt;
}
