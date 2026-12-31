shader_type spatial;
// The small parks between the city's houses (KI-095): grass, worn to earth in places. It lies two centimetres over the lanes' asphalt; from the tower's top that is
// far less than the depth buffer can tell apart, so it is drawn a hair nearer than it is (nothing at arm's length, some metres from half a kilometre).
uniform float wet = 0.0;
uniform float lit = 0.0;
varying vec2 at;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float soft(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION.z -= 0.0000012 * POSITION.w;
}

void fragment() {
	float near = 1.0 - smoothstep(0.02, 0.2, fwidth(at.x) + fwidth(at.y));
	float big = soft(at * 0.16) * 0.6 + soft(at * 0.55) * 0.4;
	float blades = mix(0.5, soft(at * vec2(34.0, 41.0)) * 0.6 + soft(at.yx * 13.0) * 0.4, near);
	vec3 grass = mix(vec3(0.050, 0.085, 0.028), vec3(0.100, 0.130, 0.050), big) * (0.62 + 0.76 * blades);
	vec3 earth = vec3(0.150, 0.115, 0.078) * (0.75 + 0.5 * blades);
	ALBEDO = mix(grass, earth, smoothstep(0.66, 0.80, big + 0.12 * (blades - 0.5))) * mix(1.0, 0.75, wet);
	ROUGHNESS = mix(0.95, 0.6, wet);
	SPECULAR = 0.15;
}
