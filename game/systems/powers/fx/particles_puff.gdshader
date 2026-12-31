shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, specular_disabled, diffuse_lambert_wrap;
// WP-218: smoke, dust, drops, froth, paper: matter, lit by what burns beside it. It thins where it meets a wall or the ground, and close to the eye.
// WP-223: each picture knows its own shape (sheet_puff.png: r, g which way it looks, b how much light gets in), so a cloud has folds, a lit side and a
// shaded one; smoke goes away from its thin places inwards, in wisps, while paper, drops and chips stay whole to the end.
#include "res://game/systems/powers/fx/particles.gdshaderinc"
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform float soft = 0.45;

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
	vec4 s = texture(sheet, UV);
	float cloud = cell_ < 7.5 || cell_ > 13.5 ? 1.0 : 0.0;
	float d = texture(depth_texture, SCREEN_UV).r;
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	float room = clamp((VERTEX.z - q.z / q.w) / mix(0.04, soft, cloud), 0.0, 1.0);
	s.a = mix(s.a, s.a * s.a * (1.6 - 0.6 * s.a), cloud);
	float bare = smoothstep(0.12, 1.0, age) * 0.72;
	float a = mix(s.a, clamp((s.a - bare) / (1.0 - bare), 0.0, 1.0) * (1.0 - age * age) * clamp(age * 16.0, 0.0, 1.0), cloud);
	vec2 n = s.rg * 2.0 - 1.0;
	n = lie.xy * n.x + lie.zw * n.y;
	NORMAL = normalize(vec3(n, sqrt(max(1.0 - dot(n, n), 0.04))));
	ALBEDO = tint.rgb * (0.34 + 1.32 * s.b);
	BACKLIGHT = tint.rgb * 0.30 * s.b * cloud;
	ROUGHNESS = 1.0;
	ALPHA = a * tint.a * room * clamp((-VERTEX.z - 0.35) / 0.9, 0.0, 1.0);
}
