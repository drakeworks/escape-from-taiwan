shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
// WP-218: the print of the slipper's sole over the head of whom it goes for.
uniform sampler2D sole : filter_linear_mipmap, repeat_disable;
uniform vec4 tint : source_color = vec4(0.45, 0.68, 1.0, 1.0);
uniform float turn = 0.0;
uniform float size = 0.42;
uniform float shown = 1.0;

void vertex() {
	vec2 c = VERTEX.xy;
	float a = cos(turn), b = sin(turn);
	VERTEX = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz + vec3(mat2(vec2(a, b), vec2(-b, a)) * c * size, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float s = texture(sole, UV).r;
	float glow = textureLod(sole, UV, 4.0).r;
	ALBEDO = mix(tint.rgb * 0.35, vec3(1.0), s);
	ALPHA = clamp(s + glow * 0.75, 0.0, 1.0) * shown;
}
