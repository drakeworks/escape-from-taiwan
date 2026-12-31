shader_type spatial;
// The smoke over a burning block (WP-232, BasinCity): a ribbon that rises, thins and leans with the wind and is turned to the eye all along its way; lit from below by night.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;

uniform float lit = 0.0;
uniform float wet = 0.0;
const vec3 WIND = vec3(0.88, 0.0, 0.47);
varying vec2 p;
varying flat float seed;
varying flat float tall;

float hash(vec2 q) { return fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5453); }
float soft(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 q) { return soft(q) * 0.5 + soft(q * 2.03 + 3.7) * 0.27 + soft(q * 4.1 + 9.1) * 0.15 + soft(q * 8.3 + 1.3) * 0.08; }

vec3 way(vec3 foot, float y, float H, float s) {
	float up = (1.0 - exp(-2.4 * y)) / (1.0 - exp(-2.4));
	vec3 over = vec3(-WIND.z, 0.0, WIND.x) * sin(y * 5.0 + s * 9.0 + TIME * 0.03) * H * 0.05 * y;
	return foot + vec3(0.0, up * H, 0.0) + WIND * H * (0.10 * y + 1.35 * y * y) + over;
}

void vertex() {
	vec3 foot = MODEL_MATRIX[3].xyz;
	float W = length(MODEL_MATRIX[0].xyz);
	float H = length(MODEL_MATRIX[1].xyz);
	seed = INSTANCE_CUSTOM.r;
	tall = H / W;
	float y = VERTEX.y;
	vec3 c = way(foot, y, H, seed);
	vec3 along = normalize(way(foot, y + 0.01, H, seed) - way(foot, y - 0.01, H, seed));
	vec3 side = normalize(cross(along, CAMERA_POSITION_WORLD - c));
	vec3 at = c + side * VERTEX.x * W * mix(0.55, 3.4, pow(y, 0.85));
	p = vec2(VERTEX.x * 2.0, y);
	VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float wide = mix(0.55, 3.4, pow(p.y, 0.85));
	vec2 q = vec2(p.x * wide * 0.75 + seed * 40.0, p.y * tall * 1.5 - TIME * 0.035);
	float n = fbm(q + vec2(fbm(q * 0.7 + 5.0), 0.0) * 0.8);
	float d = smoothstep(1.0, 0.35, abs(p.x) + (n - 0.45) * 1.3);
	d *= smoothstep(0.0, 0.03, p.y) * (1.0 - smoothstep(0.30, 1.0, p.y)) * smoothstep(1.0, 0.82, abs(p.x));
	float light = clamp(0.25 + n * 0.75 + p.y * 0.35, 0.0, 1.0);
	vec3 day = mix(vec3(0.045, 0.042, 0.040), vec3(0.30, 0.29, 0.285), light) * mix(1.0, 0.7, wet);
	vec3 night = vec3(0.006, 0.007, 0.009) * (0.5 + light) + vec3(0.95, 0.30, 0.07) * exp(-p.y * 11.0) * (0.25 + n * 0.75) * 0.75;
	ALBEDO = mix(day, night, lit);
	ALPHA = clamp(d * mix(0.95, 0.55, p.y), 0.0, 1.0);
}
