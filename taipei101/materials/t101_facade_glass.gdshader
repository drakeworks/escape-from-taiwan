shader_type spatial;
// Taipei 101 curtain-wall glass.
// - Outside (front faces): blue-green reflective glass, mostly opaque, procedural vertical mullions,
//   and at night randomly lit office windows.
// - Inside (back faces): high transparency so views out of the building work.
// UV is box-projected in metres by MeshKit: UV.x runs along the facade, UV.y = -height.
render_mode blend_mix, cull_disabled, depth_draw_opaque, specular_schlick_ggx;

global uniform float t101_night;          // 0 = day, 1 = night (set by T101Lighting)
global uniform float t101_lit_scale;      // scales the lit share (1 normal city, low in the outbreak state)
global uniform vec4 t101_wash;            // rgb: night colour of the facade floodlighting, a: strength
global uniform vec4 t101_crown;           // rgb: colour of the day on the crown (top section), a: strength
global uniform vec4 t101_modules;         // x: base of module 1 (m), y: module height, z: top of module 8
uniform vec3 tint : source_color = vec3(0.16, 0.36, 0.38);
uniform vec3 deep_tint : source_color = vec3(0.05, 0.14, 0.17);
uniform float outside_alpha : hint_range(0.0, 1.0) = 0.94;
uniform float inside_alpha : hint_range(0.0, 1.0) = 0.14;
uniform float mullion_spacing = 1.55;     // E: panel width
uniform float mullion_width = 0.09;
uniform vec3 mullion_color : source_color = vec3(0.42, 0.47, 0.5);
uniform float floor_height = 4.2;         // used only to vary lit windows per storey
uniform float lit_fraction : hint_range(0.0, 1.0) = 0.26;
uniform vec3 window_light : source_color = vec3(0.86, 0.95, 0.84);
uniform float window_light_energy = 1.1;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	float u = UV.x / mullion_spacing;
	float cell_u = floor(u);
	float fu = fract(u);
	float mull = 1.0 - smoothstep(0.0, mullion_width / mullion_spacing, min(fu, 1.0 - fu));
	float storey = floor(-UV.y / floor_height);

	if (FRONT_FACING) {
		// Exterior view: tinted reflective glass, slightly darker towards the bottom of each panel.
		float v = fract(-UV.y / floor_height);
		vec3 glass = mix(deep_tint, tint, 0.55 + 0.45 * v);
		ALBEDO = mix(glass, mullion_color, mull);
		METALLIC = mix(0.85, 0.6, mull);
		ROUGHNESS = mix(0.06, 0.4, mull);
		SPECULAR = 0.7;
		ALPHA = mix(outside_alpha, 1.0, mull);
		// Night: lit windows (3-panel groups share a light state).
		float r = hash(vec2(floor(cell_u / 3.0), storey) + floor(NODE_POSITION_WORLD.xz * 0.1));
		float lit = step(1.0 - lit_fraction * t101_lit_scale, r) * (1.0 - mull);
		float warm = 0.7 + 0.6 * hash(vec2(storey, floor(cell_u / 3.0)) + 3.1);
		EMISSION = window_light * lit * warm * window_light_energy * t101_night * smoothstep(0.15, 0.85, v);
		// Night floodlighting: each module is washed from its base deck upwards (fading with height),
		// in the colour of the day (T101Lighting). The base section gets a softer wash from the podium roof.
		float h = -UV.y;
		float wash = 0.0;
		if (h >= t101_modules.x && h < t101_modules.z) {
			float k = fract((h - t101_modules.x) / t101_modules.y);
			wash = pow(1.0 - k, 2.2);
		} else if (h < t101_modules.x) {
			wash = 0.35 * pow(1.0 - clamp(h / t101_modules.x, 0.0, 1.0), 1.5);
		}
		EMISSION += t101_wash.rgb * t101_wash.a * wash * t101_night * (1.0 - mull * 0.5);
		// Crown (91F and above): lit in the colour of the day.
		if (h >= t101_modules.z) {
			EMISSION += t101_crown.rgb * t101_crown.a * t101_night * (0.55 + 0.45 * v);
		}
	} else {
		// Interior view: clear glass with a faint tint and visible mullions.
		// (Lit from the rooms and shining with the sky it lay over the city like a mist by night: WP-232.)
		ALBEDO = mix(tint * 0.22, mullion_color * 0.5, mull);
		METALLIC = 0.0;
		SPECULAR = mix(0.12, 0.4, mull);
		ROUGHNESS = mix(0.10, 0.4, mull);
		ALPHA = mix(inside_alpha, 1.0, mull);
	}
}
