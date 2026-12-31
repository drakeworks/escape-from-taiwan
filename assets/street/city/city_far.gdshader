shader_type spatial;
// The city's rows of houses from afar (WP-208, CityFabric): their own photographs on flat faces. INSTANCE_CUSTOM.r 0: this copy is drawn in full now; g: its roof (WP-232: a sheet-metal one here and there).

uniform sampler2D pictures : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D night : source_color, filter_linear_mipmap_anisotropic, repeat_disable, hint_default_black;   // the same, only what burns
uniform float wet = 0.0;
uniform float lit = 0.0;   // the city's lamps (StreetKit.set_lit)

varying vec3 nrm;
varying flat vec4 sheet;
varying float up;
varying vec3 at;

void vertex() {
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float r = INSTANCE_CUSTOM.g;
	vec3 metal = vec3(0.33, 0.32, 0.31);
	if (r < 0.09) { metal = vec3(0.42, 0.13, 0.09); }
	else if (r < 0.16) { metal = vec3(0.13, 0.30, 0.22); }
	else if (r < 0.21) { metal = vec3(0.20, 0.32, 0.48); }
	else if (r < 0.32) { metal = vec3(0.62, 0.62, 0.60); }
	sheet = vec4(metal * (0.8 + 0.35 * fract(sin(r * 889.7) * 43758.5453)), (r < 0.38) ? 0.88 : 0.0);
	up = step(0.5, NORMAL.y);
	at = VERTEX;
	if (INSTANCE_CUSTOM.r < 0.5) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	vec4 c = texture(pictures, UV);
	vec3 a = c.rgb;
	if (up > 0.5) {
		a = mix(a, sheet.rgb * (0.94 + 0.06 * sin(at.x * 7.0)) * (0.82 + 0.36 * c.g), sheet.a * step(at.z, -2.2));
	}
	ALBEDO = a * mix(1.0, 0.72, wet);
	ROUGHNESS = mix(0.85, 0.45, wet);
	SPECULAR = 0.25;
	EMISSION = texture(night, UV).rgb * lit * 1.25;
	NORMAL = normalize((VIEW_MATRIX * vec4(nrm, 0.0)).xyz);
}
