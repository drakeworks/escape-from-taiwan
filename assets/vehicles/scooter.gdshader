shader_type spatial;
// The scooters (WP-208): colours from the small picture; where UV2.x is over 1 the paint, which is the copy's own colour (COLOR) times
// [paint]. A little dust below.

uniform sampler2D skin : source_color, filter_linear, repeat_disable;
uniform vec4 paint : source_color = vec4(1.0);

varying vec3 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec3 col = texture(skin, UV).rgb;
	float rough = UV2.x;
	if (rough > 1.5) {
		rough -= 2.0;
		col = COLOR.rgb * paint.rgb * 0.70;
	}
	float dust = smoothstep(0.35, -0.33, at.y) * 0.32;
	ALBEDO = mix(col, vec3(0.17, 0.155, 0.13), dust);
	ROUGHNESS = clamp(mix(rough, 0.9, dust * 1.4), 0.05, 1.0);
	METALLIC = UV2.y * (1.0 - dust);
}
