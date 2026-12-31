shader_type spatial;
// The basin's houses from the tower (WP-232, BasinCity): the rows' own photographs; no two rows quite the same colour, a sheet-metal roof here and there.
// INSTANCE_CUSTOM: g how it is tinted, b its roof, a which windows burn.

uniform sampler2D pictures : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D night : source_color, filter_linear_mipmap_anisotropic, repeat_disable, hint_default_black;
uniform float wet = 0.0;
uniform float lit = 0.0;

uniform vec3 fires[12];         // x, z, how far it lights

varying flat vec3 tint;
varying vec3 glow;
varying flat vec4 sheet;
varying float up;
varying float foot;
varying vec3 at;

float hash(float n) { return fract(sin(n * 127.1) * 43758.5453); }

void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	float k = c.g;
	tint = mix(vec3(0.80, 0.80, 0.82), vec3(1.10, 1.07, 1.02), hash(k)) * mix(vec3(1.0), mix(vec3(1.06, 0.97, 0.88), vec3(0.92, 0.98, 1.02), step(0.5, hash(k + 0.3))), 0.8);
	float r = c.b;
	vec3 metal = vec3(0.33, 0.32, 0.31);
	if (r < 0.09) { metal = vec3(0.42, 0.13, 0.09); }
	else if (r < 0.16) { metal = vec3(0.13, 0.30, 0.22); }
	else if (r < 0.21) { metal = vec3(0.20, 0.32, 0.48); }
	else if (r < 0.32) { metal = vec3(0.62, 0.62, 0.60); }
	sheet = vec4(metal * mix(0.8, 1.15, hash(r * 7.0)), (r < 0.38) ? 0.88 : 0.0);
	up = step(0.5, NORMAL.y);
	foot = VERTEX.y;
	at = VERTEX;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	float g = 0.0;
	for (int i = 0; i < 12; i++) {
		vec3 to = vec3(fires[i].x, 26.0, fires[i].y) - w;
		float d = dot(to, to) / (fires[i].z * fires[i].z);
		g += fires[i].z * 0.016 * max(dot(n, normalize(to)) * 0.7 + 0.3, 0.0) / (1.0 + d * 7.0 + d * d * 14.0);
	}
	glow = vec3(1.0, 0.36, 0.09) * g;
}

void fragment() {
	vec4 c = texture(pictures, UV);
	vec3 a = c.rgb * tint;
	if (up > 0.5) {
		float ribs = 0.94 + 0.06 * sin(at.x * 7.0);
		a = mix(a * 0.88, sheet.rgb * ribs * (0.82 + 0.36 * c.g), sheet.a * step(at.z, -2.2));
	} else {
		a *= mix(0.55, 1.0, smoothstep(0.0, 11.0, foot));       // the lanes are narrow: little of the sky reaches down there
	}
	ALBEDO = a * mix(1.0, 0.72, wet);
	ROUGHNESS = mix(0.85, 0.45, wet);
	SPECULAR = 0.2;
	EMISSION = (texture(night, UV).rgb * 1.25 + a * (glow + vec3(0.010, 0.016, 0.024))) * lit;         // (and a little of the moon)
}
