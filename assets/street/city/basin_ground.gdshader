shader_type spatial;
// The basin's ground from the tower (WP-232, BasinCity): one picture of it (alpha: 1 dry, 0 water), woods on what rises over it, haze-coloured fields beyond it.

uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D woods : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 corner;
uniform float side = 12288.0;
uniform float wet = 0.0;
uniform float lit = 0.0;

uniform vec3 fires[12];         // x, z, how far it lights
varying vec3 at;
varying vec3 nrm;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float soft(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (max(abs(at.x), abs(at.z)) < 699.0) {
		discard;         // the part that is walked has its own ground: seen from the top, 30 cm under it would show through
	}
	vec2 uv = (at.xz - corner) / side;
	vec2 rim = min(uv, 1.0 - uv);
	float on = smoothstep(0.0, 0.03, min(rim.x, rim.y));
	vec4 g = texture(picture, clamp(uv, 0.0, 1.0));
	float patches = soft(at.xz / 340.0) * 0.6 + soft(at.xz / 90.0) * 0.4;
	vec3 plain = mix(vec3(0.30, 0.31, 0.27), vec3(0.20, 0.25, 0.15), patches);
	vec3 ground = mix(plain, g.rgb, on);
	float water = (1.0 - g.a) * on;
	// the woods: the same picture at two sizes, so that it does not show as squares from high up
	vec3 near_ = texture(woods, at.xz / 64.0).rgb;
	vec3 wide = texture(woods, at.xz / 410.0 + 0.37).rgb;
	vec3 tree = mix(near_, wide, 0.45) * mix(0.72, 1.25, patches);
	tree = mix(tree, tree * vec3(1.25, 1.18, 0.72), smoothstep(0.62, 0.8, soft(at.xz / 150.0 + 7.0)) * 0.7);      // bamboo
	float slope = 1.0 - nrm.y;
	tree *= mix(1.05, 0.70, smoothstep(0.02, 0.30, slope));
	float hill = smoothstep(0.6, 7.0, at.y);
	vec3 a = mix(ground, tree, hill);
	water *= 1.0 - hill;
	ALBEDO = a * mix(1.0, 0.72, wet);
	ROUGHNESS = mix(0.92, 0.12, water);
	SPECULAR = mix(0.15, 0.5, water);
	if (lit > 0.0) {
		float g_ = 0.0;
		for (int i = 0; i < 12; i++) {
			vec2 to = fires[i].xy - at.xz;
			float d = dot(to, to) / (fires[i].z * fires[i].z);
			g_ += fires[i].z * 0.016 / (1.0 + d * 7.0 + d * d * 14.0);
		}
		EMISSION = ((a + 0.03) * vec3(1.0, 0.36, 0.09) * g_ * 0.8 + a * vec3(0.010, 0.016, 0.024)) * lit;
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(nrm, 0.0)).xyz);
}
