shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// WP-218: the streak behind the slipper: UV.x 0 at its end, 1 at what flies; UV.y across.
uniform vec4 core : source_color = vec4(0.93, 0.96, 1.0, 1.0);
uniform vec4 rim : source_color = vec4(0.10, 0.28, 0.75, 1.0);
uniform float strength = 0.6;

void fragment() {
	float y = abs(UV.y * 2.0 - 1.0);
	float lines = 0.75 + 0.25 * sin(UV.y * 60.0);
	ALBEDO = mix(core.rgb, rim.rgb, smoothstep(0.25, 0.85, y));
	ALPHA = pow(UV.x, 1.7) * (1.0 - smoothstep(0.72, 1.0, y)) * strength * lines;
}
