shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// WP-218: the way of the stool through the air, all round him: UV.x the turn (0..1, the way it goes), UV.y across it (WP-223: from below the seat's way,
// out over it, to above). Threads of red drawn out behind, thickest where the seat went; the front of it pale; between the threads the street is seen.
uniform vec4 body : source_color = vec4(0.72, 0.045, 0.030, 1.0);
uniform vec4 edge : source_color = vec4(1.0, 0.80, 0.62, 1.0);
uniform float head = 0.0;      // how far it has come (turns)
uniform float length_ = 0.42;  // how long a streak it draws (turns)
uniform float strength = 0.8;

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float back = head - UV.x;
	if (back < 0.0 || back > length_) {
		discard;
	}
	float k = back / length_;
	float bow = (UV.y - 0.5) * (1.0 + 0.7 * k);                            // it narrows as it is left behind
	float across = 1.0 - smoothstep(0.10, 0.46, abs(bow));
	float fine = n(vec2(UV.x * 22.0, UV.y * 64.0)) * 0.55 + n(vec2(UV.x * 9.0, UV.y * 23.0)) * 0.45;
	float torn = smoothstep(k * 0.85 - 0.10, k * 0.85 + 0.30, fine);       // the threads run out one by one
	float lip = (1.0 - smoothstep(0.0, 0.16, k)) * across;
	float bright = pow(n(vec2(UV.x * 6.0, UV.y * 41.0 + 9.0)), 3.0);
	ALBEDO = mix(body.rgb * (0.55 + 0.9 * fine), edge.rgb, clamp(lip * 0.55 + bright * (1.0 - k) * 0.7, 0.0, 1.0));
	ALPHA = pow(1.0 - k, 1.25) * across * torn * (0.40 + 0.60 * fine) * strength * smoothstep(0.0, 0.012, back);
}
