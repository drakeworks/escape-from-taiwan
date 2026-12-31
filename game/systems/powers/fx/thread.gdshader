shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// WP-223: a thread of light (the puppet's strings): UV.y across it, UV.x along it (0 at the hand), COLOR.a how much of it there is.
uniform vec4 tint : source_color = vec4(0.72, 0.50, 1.0, 1.0);

void fragment() {
	float y = abs(UV.y * 2.0 - 1.0);
	float core = exp(-y * y * 30.0), halo = exp(-y * y * 5.0) * (1.0 - y);
	float bead = pow(0.5 + 0.5 * sin((UV.x * 1.2 - TIME * 1.5) * 6.2832), 14.0);      // what he wants runs down it
	ALBEDO = (mix(tint.rgb, vec3(1.0), 0.65) * core * (0.75 + 1.6 * bead) + tint.rgb * halo * (0.22 + 0.55 * bead)) * COLOR.a;
}
