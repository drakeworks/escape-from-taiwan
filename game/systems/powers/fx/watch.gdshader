shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// WP-218: the display of Zhen's watch: hours and minutes in seven-bar figures, the colon beating.
global uniform float viewmodel_fov;
uniform int minutes = 0;      // since midnight
uniform float beat = 1.0;

const int BARS[10] = int[](119, 36, 93, 109, 46, 107, 123, 37, 127, 111);   // top 1, top left 2, top right 4, middle 8, low left 16, low right 32, bottom 64

void vertex() {
	float f = 1.0 / tan(radians(viewmodel_fov) * 0.5);
	PROJECTION_MATRIX[1][1] = sign(PROJECTION_MATRIX[1][1]) * f;
	PROJECTION_MATRIX[0][0] = f * VIEWPORT_SIZE.y / VIEWPORT_SIZE.x;
	POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	POSITION.z = mix(POSITION.z, 0.0, 0.999);
}

float bar(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	float t = clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0);
	return 1.0 - smoothstep(0.075, 0.115, length(p - a - d * t));
}

float figure(vec2 p, int n) {   // a box of 1 x 2
	int m = BARS[n];
	float s = 0.0;
	if ((m & 1) != 0) s = max(s, bar(p, vec2(0.24, 0.1), vec2(0.76, 0.1)));
	if ((m & 2) != 0) s = max(s, bar(p, vec2(0.1, 0.24), vec2(0.1, 0.86)));
	if ((m & 4) != 0) s = max(s, bar(p, vec2(0.9, 0.24), vec2(0.9, 0.86)));
	if ((m & 8) != 0) s = max(s, bar(p, vec2(0.24, 1.0), vec2(0.76, 1.0)));
	if ((m & 16) != 0) s = max(s, bar(p, vec2(0.1, 1.14), vec2(0.1, 1.76)));
	if ((m & 32) != 0) s = max(s, bar(p, vec2(0.9, 1.14), vec2(0.9, 1.76)));
	if ((m & 64) != 0) s = max(s, bar(p, vec2(0.24, 1.9), vec2(0.76, 1.9)));
	return s;
}

void fragment() {
	vec2 p = UV * vec2(6.1, 4.4) - vec2(0.45, 1.2);
	int h = minutes / 60;
	int m = minutes % 60;
	float ink = figure(p, h / 10) * step(0.5, float(h / 10));
	ink = max(ink, figure(p - vec2(1.25, 0.0), h % 10));
	ink = max(ink, figure(p - vec2(2.95, 0.0), m / 10));
	ink = max(ink, figure(p - vec2(4.2, 0.0), m % 10));
	ink = max(ink, beat * (1.0 - smoothstep(0.10, 0.16, min(length(p - vec2(2.6, 0.62)), length(p - vec2(2.6, 1.38))))));
	ALBEDO = mix(vec3(0.42, 0.50, 0.40), vec3(0.03, 0.04, 0.035), ink * 0.92);
	ROUGHNESS = 0.18;
	EMISSION = vec3(0.10, 0.22, 0.14) * (1.0 - ink) * 0.35;
}
