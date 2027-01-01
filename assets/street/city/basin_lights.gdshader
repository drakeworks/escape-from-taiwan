shader_type spatial;
// What burns in the basin by night, seen from the tower (WP-232, BasinCity): a point each, never smaller than a dot of the screen. INSTANCE_CUSTOM: colour; a from 2 on: it blinks.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;

uniform float lit = 0.0;
varying flat vec3 colour;
varying vec2 p;

void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 v = (VIEW_MATRIX * vec4(at, 1.0)).xyz;
	float far = length(v);
	float dot_ = far * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);    // a dot of the screen there (m). abs: Godot 4.2 turns the picture over in this matrix; until 0277 it came out below nothing, and most lights fell between the dots
	float wide = max(size, dot_ * 0.8);
	float dim = clamp(size / wide, 0.10, 1.0) * exp(-far / 9000.0);          // what is smaller than a dot is as bright as its part of it
	float k = INSTANCE_CUSTOM.a;
	if (k >= 2.0) { dim = max(dim, 0.5) * smoothstep(0.35, 0.5, abs(fract(TIME * 0.42 + k * 7.0) - 0.5) * 1.4); }
	colour = INSTANCE_CUSTOM.rgb * dim * lit * 7.0;
	p = VERTEX.xy * 2.0;
	v.xy += VERTEX.xy * wide * 3.6;
	v.z += 0.6;
	VERTEX = v;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float r = dot(p, p);
	ALBEDO = colour * (exp(-r * 6.0) + 0.10 * max(1.0 - r, 0.0));
}
