shader_type spatial;
render_mode cull_disabled;
// Cables (WP-208): thin black lines against the sky. Far off, where one is finer than a pixel, it is drawn as wide as a pixel and as much
// fainter: no dashes, no shimmer.

uniform vec4 colour : source_color = vec4(0.16, 0.16, 0.165, 1.0);

varying float faint;

void vertex() {
	vec3 v = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float px = -v.z * (2.0 / PROJECTION_MATRIX[1][1]) / VIEWPORT_SIZE.y;   // metres a pixel covers there
	float more = max(px * 0.62 - 0.012, 0.0);
	VERTEX += NORMAL * more;
	faint = clamp(0.012 / max(px * 0.5, 0.0001), 0.45, 1.0);
}

void fragment() {
	ALBEDO = mix(vec3(0.42, 0.45, 0.48), colour.rgb, faint);
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
}
