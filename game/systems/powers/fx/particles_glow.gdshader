shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;
// WP-218: fire, sparks, flashes. The colour's alpha is how strong. What is thickest is hottest: white at its heart while it is young, its own colour round
// it, and darker as it dies (WP-223); a flash that touches the ground or a wall does not end there in a line.
#include "res://game/systems/powers/fx/particles.gdshaderinc"
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform float strength = 1.0;

void vertex() {
	vec3 p; vec2 u; float k; vec4 w;
	place(VERTEX, MODEL_MATRIX, INSTANCE_CUSTOM, float(INSTANCE_ID), VIEW_MATRIX, p, u, k, w);
	age = k;
	lie = w;
	cell_ = INSTANCE_CUSTOM.z;
	tint = COLOR;
	VERTEX = p;
	UV = u;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float a = texture(sheet, UV).r;
	float d = texture(depth_texture, SCREEN_UV).r;
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	float room = clamp((VERTEX.z - q.z / q.w) / 0.18 + 0.12, 0.0, 1.0);
	float fade = (1.0 - age) * (1.0 - age * age);
	if (cell_ > 4.5 && cell_ < 7.5) {                                    // fire goes out from its thin places inwards
		a = clamp((a - age * 0.55) / (1.0 - age * 0.45), 0.0, 1.0);
	}
	vec3 c = mix(tint.rgb * mix(vec3(1.0), tint.rgb, clamp(age * 1.2 - a, 0.0, 0.8)), vec3(1.0, 0.94, 0.80), smoothstep(0.45, 1.0, a) * clamp(1.05 - age * 2.2, 0.0, 1.0));
	ALBEDO = c * (a * a * 0.6 + a * 0.4) * fade * tint.a * strength * room;
}
