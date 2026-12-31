shader_type spatial;
// A block on fire, from the tower (WP-232, BasinCity). VERTEX: x -0.5..0.5, y 0..1, scaled by its place; INSTANCE_CUSTOM.r: which one it is.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;

uniform float lit = 0.0;
varying vec2 p;
varying flat float seed;
varying flat float dim;

float hash(vec2 q) { return fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5453); }
float soft(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 q) { return soft(q) * 0.55 + soft(q * 2.1 + 3.7) * 0.28 + soft(q * 4.3 + 9.1) * 0.17; }

void vertex() {
	vec3 foot = MODEL_MATRIX[3].xyz;
	vec3 to = CAMERA_POSITION_WORLD - foot;
	vec3 side = normalize(vec3(to.z, 0.0, -to.x));
	vec3 at = foot + side * VERTEX.x * length(MODEL_MATRIX[0].xyz) + vec3(0.0, VERTEX.y * length(MODEL_MATRIX[1].xyz), 0.0);
	seed = INSTANCE_CUSTOM.r * 31.0;
	dim = exp(-length(to) / 8000.0);
	p = VERTEX.xy;
	VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float u = p.x * 2.0;
	float tongues = fbm(vec2(u * 3.0 + seed, TIME * 0.55 + seed));
	float high = (1.0 - u * u) * (0.30 + 0.95 * tongues);
	float n = fbm(vec2(u * 4.0 + seed, p.y * 3.4 - TIME * 1.3));
	float f = smoothstep(high, high * 0.25, p.y + (n - 0.5) * 0.30) * smoothstep(1.0, 0.75, abs(u));
	vec3 c = mix(vec3(1.0, 0.16, 0.015), vec3(1.0, 0.58, 0.16), f * f * (0.5 + n));
	float halo = exp(-dot(vec2(u * 1.7, (p.y - 0.15) * 2.4), vec2(u * 1.7, (p.y - 0.15) * 2.4)) * 1.6) * smoothstep(1.0, 0.6, abs(u)) * 0.16;
	ALBEDO = (c * f * 1.5 + vec3(1.0, 0.30, 0.07) * halo) * mix(0.55, 1.5, lit) * dim;
}
