shader_type spatial;
// The soft ring of light round a lamp far off (WP-253): it is what one walks towards at night. Always turned to the eye; faint from near.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform vec3 colour : source_color = vec3(1.0);
uniform float power = 0.0;      // 0 by day

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	float d = length(UV * 2.0 - 1.0);
	float soft = max(0.0, 1.0 - d);
	float far = smoothstep(12.0, 55.0, -VERTEX.z);
	ALBEDO = colour * power * (soft * soft * soft * 0.9 + smoothstep(0.16, 0.0, d) * 1.6) * far;
}
