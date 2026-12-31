shader_type spatial;
// Generic city facade: wall or curtain-wall colour with a world-space window grid.
// Windows are dark glass by day; at night a random share of them glow (global t101_night).
// Roofs (upward faces) stay plain. Works on any box, including MultiMesh instances.

uniform vec4 base_color : source_color = vec4(0.46, 0.46, 0.45, 1.0);
uniform vec4 window_color : source_color = vec4(0.12, 0.15, 0.18, 1.0);
uniform float base_metallic = 0.0;
uniform float base_roughness = 0.8;
uniform float storey = 3.4;
uniform float bay = 3.0;
uniform vec2 window_size = vec2(0.62, 0.55);   // fraction of bay width / storey height
uniform float lit_fraction = 0.22;
uniform vec4 lit_warm : source_color = vec4(1.0, 0.82, 0.55, 1.0);
uniform vec4 lit_cool : source_color = vec4(0.82, 0.9, 1.0, 1.0);
uniform float lit_energy = 0.85;
global uniform float t101_night;
global uniform float t101_lit_scale;      // scales the lit share (1 normal city, low in the outbreak state)

varying vec3 w_pos;
varying vec3 w_nrm;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec3 col = base_color.rgb;
	float metal = base_metallic;
	float rough = base_roughness;
	vec3 emit = vec3(0.0);
	if (abs(w_nrm.y) < 0.5 && w_pos.y > 3.0) {
		float u = abs(w_nrm.x) > abs(w_nrm.z) ? w_pos.z : w_pos.x;
		vec2 g = vec2(u / bay, w_pos.y / storey);
		vec2 cell = floor(g);
		vec2 f = fract(g);
		vec2 m = step(abs(f - 0.5), window_size * 0.5);
		float win = m.x * m.y;
		col = mix(col, window_color.rgb, win);
		metal = mix(metal, 0.6, win);
		rough = mix(rough, 0.12, win);
		float seed = hash(cell + floor(w_nrm.xz * 3.0) * 17.0);
		float lit = step(seed, lit_fraction * t101_lit_scale) * win * t101_night;
		vec3 lc = mix(lit_warm.rgb, lit_cool.rgb, step(0.6, hash(cell.yx + 3.1)));
		emit = lc * lit * lit_energy * (0.6 + 0.4 * hash(cell * 1.7));
	}
	ALBEDO = col;
	METALLIC = metal;
	ROUGHNESS = rough;
	EMISSION = emit;
}
