shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
// Rain carried in on people's shoes (WP-258): thin water on the shop's tiles, its edge broken up; [dry] 0..1 takes it away from the left to the right, as it is mopped.

uniform float dry : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D grime : filter_linear_mipmap, repeat_enable;

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float n = texture(grime, UV * 0.55 + vec2(0.31, 0.17)).g;
	float m = texture(grime, UV * 1.9).b;
	float edge = 1.0 - length(p * vec2(0.96, 1.0)) + (n - 0.5) * 0.75 + (m - 0.5) * 0.22;
	float wet = smoothstep(0.10, 0.22, edge);
	float line = UV.x + (m - 0.5) * 0.16;
	float front = dry * 1.3 - 0.15;
	float left = smoothstep(front - 0.02, front + 0.10, line);      // what the mop has not reached
	float film = (1.0 - left) * (1.0 - smoothstep(0.55, 1.0, dry)) * 0.35;      // and the thin film behind it, which goes too
	ALBEDO = vec3(0.035, 0.040, 0.045);
	ROUGHNESS = mix(0.16, 0.05, left);
	SPECULAR = 0.6;
	METALLIC = 0.0;
	ALPHA = wet * max(left, film) * 0.42 * (1.0 - step(0.999, dry));
}
