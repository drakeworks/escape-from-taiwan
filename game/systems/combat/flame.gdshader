shader_type spatial;
// Fire seen from near (WP-239): every instance is a sheet that turns to the eye about its own upright, and its tongues are noise that climbs.
// Fires far off in the city: assets/street/city/basin_flame.gdshader.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform float strength = 1.0;                                // 0 out, 1 burning
uniform vec3 core : source_color = vec3(1.0, 0.70, 0.24);
uniform vec3 body : source_color = vec3(1.0, 0.33, 0.04);
uniform vec3 edge : source_color = vec3(0.75, 0.07, 0.0);
uniform float bright = 2.3;
varying float seed;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	seed = INSTANCE_CUSTOM.x;
	vec3 at = MODEL_MATRIX[3].xyz;
	vec3 to_eye = CAMERA_POSITION_WORLD - at;
	to_eye.y = 0.0;
	to_eye = length(to_eye) > 0.001 ? normalize(to_eye) : vec3(0.0, 0.0, 1.0);
	vec3 side = cross(vec3(0.0, 1.0, 0.0), to_eye);
	float wide = length(MODEL_MATRIX[0].xyz);
	float tall = length(MODEL_MATRIX[1].xyz) * mix(0.25, 1.0, strength) * (0.86 + 0.14 * sin(TIME * (3.1 + 2.0 * seed) + seed * 40.0));
	// the sheet stands on its foot (the quad's lower edge is y = 0) and its tip sways
	float sway = sin(TIME * (2.3 + seed) + seed * 30.0) * 0.12 * VERTEX.y * VERTEX.y;
	vec3 world = at + side * (VERTEX.x + sway) * wide + vec3(0.0, VERTEX.y * tall, 0.0);
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
	MODELVIEW_MATRIX = mat4(1.0);
}

void fragment() {
	float up = 1.0 - UV.y;
	float x = UV.x * 2.0 - 1.0;
	float t = TIME * (0.9 + 0.3 * seed) + seed * 17.0;
	// how high the fire stands across the sheet: several tongues that come and go
	float tongues = noise(vec2(x * 2.6 + seed * 31.0, t * 1.5)) * 0.62 + noise(vec2(x * 6.4 - seed * 13.0, t * 2.6)) * 0.38;
	float high = (1.0 - x * x) * (0.16 + 1.05 * tongues * tongues * 1.5);
	float n = noise(vec2(x * 3.4 + seed * 7.0, up * 3.0 - t * 2.6)) * 0.6 + noise(vec2(x * 8.0, up * 6.5 - t * 4.4)) * 0.4;
	float heat = clamp((high - up) / max(high, 0.05) * 1.15 + (n - 0.5) * 1.1, 0.0, 1.0) * smoothstep(1.0, 0.7, abs(x));
	// yellow at the foot and in the thick of it, orange above, red where it tears off
	float hot = heat - up * 0.55;
	vec3 c = mix(edge, body, smoothstep(-0.25, 0.3, hot));
	c = mix(c, core, smoothstep(0.25, 0.85, hot));
	ALBEDO = c * bright;
	// the foot is round and soft, so that no sheet shows where it stands; thin before one's face
	float foot = smoothstep(0.0, 0.26, up - 0.13 * x * x + 0.05 * (n - 0.5));
	ALPHA = smoothstep(0.02, 0.62, heat) * foot * 0.72 * strength * smoothstep(0.35, 1.1, -VERTEX.z);
}
