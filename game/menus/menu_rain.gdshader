// WP-149 (D-215): rain over the main menu's backdrop. Two layers of thin, slanted streaks falling at different
// speeds; each column has its own phase and speed, so the streaks never line up. Faint: the menu stays readable.
shader_type canvas_item;

uniform float strength = 0.22;
uniform float slant = 0.18;
// WP-150 (D-216): 0 under reduced motion: the streaks stand still.
uniform float motion = 1.0;

float hash(float n) { return fract(sin(n * 127.1) * 43758.5453); }

float layer(vec2 uv, float cols, float speed, float len, float seed) {
	uv.x += uv.y * slant;
	float c = floor(uv.x * cols);
	float r = hash(c + seed);
	if (r < 0.35) return 0.0;                     // not every column has a drop
	float y = fract(uv.y * 1.6 - TIME * motion * speed * (0.8 + 0.4 * r) + r * 7.0);
	float x = fract(uv.x * cols) - 0.5;
	float body = smoothstep(len, 0.0, y) * step(0.0, y);
	return body * smoothstep(0.12, 0.0, abs(x)) * (0.5 + 0.5 * r);
}

void fragment() {
	vec2 uv = UV;
	float a = layer(uv, 170.0, 1.1, 0.09, 3.0) * 0.6 + layer(uv, 90.0, 1.7, 0.14, 11.0);
	COLOR = vec4(0.75, 0.82, 0.9, clamp(a * strength, 0.0, 1.0));
}
