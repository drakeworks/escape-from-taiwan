shader_type spatial;
render_mode cull_disabled;
// The city's rows of houses from afar (WP-208, CityFabric): what stands on their roofs, on cards. INSTANCE_CUSTOM.r 0: this copy is drawn in full now.

uniform sampler2D pictures : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D night : source_color, filter_linear_mipmap_anisotropic, repeat_disable, hint_default_black;   // the same, only what burns
uniform float wet = 0.0;
uniform float lit = 0.0;   // the city's lamps (StreetKit.set_lit)

varying vec3 nrm;

void vertex() {
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	if (INSTANCE_CUSTOM.r < 0.5) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	vec4 c = texture(pictures, UV);
	if (c.a < 0.5) {
		discard;
	}
	ALBEDO = c.rgb * mix(1.0, 0.72, wet);
	ROUGHNESS = mix(0.85, 0.45, wet);
	SPECULAR = 0.25;
	EMISSION = texture(night, UV).rgb * lit * 1.25;
	NORMAL = normalize((VIEW_MATRIX * vec4(nrm, 0.0)).xyz);
}
