shader_type spatial;
render_mode blend_mix, depth_draw_never;
// Paint on the road (WP-208): a mark of the sheet (INSTANCE_CUSTOM: its place) or, with no width, a plain stripe; COLOR is the paint. Worn
// through where wheels pass.

uniform sampler2D sheet : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grime : filter_linear_mipmap, repeat_enable;

uniform float wet = 0.0;

varying vec3 at;
varying flat vec4 place;
varying flat vec4 paint;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	place = INSTANCE_CUSTOM;
	paint = COLOR;
	// A hair nearer to the eye than the road it lies on, the farther the more: no flicker far down a street. Its place on the screen stays.
	vec4 seen = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * vec4(seen.xyz * 0.9985, 1.0);
}

void fragment() {
	float a = place.z > 0.0 ? texture(sheet, place.xy + UV * place.zw).r : 1.0;
	vec3 g = texture(grime, at.xz / 1.7).rgb;
	vec3 g2 = texture(grime, at.zx / 0.43).rgb;
	float worn = smoothstep(0.30, 0.62, g.g * 0.6 + g2.b * 0.35 + g2.g * 0.25 - paint.a * 0.28);
	ALBEDO = paint.rgb * (0.70 + 0.35 * g.b);
	ALPHA = a * mix(0.10, 0.93, worn);
	ALBEDO *= mix(1.0, 0.70, wet);
	ROUGHNESS = mix(0.8, 0.22, wet);
	SPECULAR = 0.3;
}
