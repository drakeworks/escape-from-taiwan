shader_type spatial;
render_mode cull_disabled, depth_draw_never;
// Clear glass (KI-090): what is behind it is seen as it is; only looked at aslant it holds a faint reflection. (It was a pale body at 18 %, and a pane is a
// box: four faces of it one behind the other made a fog of it.)
uniform vec3 tint : source_color = vec3(0.10, 0.17, 0.16);
uniform float body = 0.030;           // how much of the glass itself is seen, straight on, a face
uniform float aslant = 0.16;          // and at a grazing look

void fragment() {
	float f = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 4.0);
	ALBEDO = tint;
	METALLIC = 0.0;
	SPECULAR = 0.6;
	ROUGHNESS = 0.06;
	ALPHA = FRONT_FACING ? mix(body, aslant, f) : body * 0.5;
}
