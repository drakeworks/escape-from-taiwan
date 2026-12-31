// Everything one can pick up or hold (WP-200, built by tools/assets/items): the colour on the vertices (its square root),
// printed labels from one shared sheet (white where nothing is printed), roughness and metal in UV2. A fine grain and
// faint smudges keep large plain faces alive close to the eye.

#ifdef HELD
global uniform float viewmodel_fov;
global uniform float viewmodel_third;      // 1: he is seen from outside (ZhenBodyArms), and this is a thing in the world
#endif
uniform sampler2D labels : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float glow = 0.0;
instance uniform float glint = 0.0;   // lying to be found (ItemLook): a soft gleam now and then
instance uniform float lit = 0.0;     // burning by itself (a flare in flight)

varying flat float phase;

varying vec3 at;

float hash(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float noise(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	at = VERTEX;
	phase = dot(MODEL_MATRIX[3].xyz, vec3(1.7, 0.9, 2.3));
#ifdef HELD
	if (viewmodel_third < 0.5) {
		float f = 1.0 / tan(radians(viewmodel_fov) * 0.5);
		PROJECTION_MATRIX[1][1] = sign(PROJECTION_MATRIX[1][1]) * f;
		PROJECTION_MATRIX[0][0] = f * VIEWPORT_SIZE.y / VIEWPORT_SIZE.x;
	}
	POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	if (viewmodel_third < 0.5) {
		POSITION.z = mix(POSITION.z, 0.0, 0.999);
	}
#endif
}

void fragment() {
	vec3 col = COLOR.rgb * COLOR.rgb * texture(labels, UV).rgb;
	// The grain goes where it would be finer than a pixel.
	float px = length(fwidth(at));
	float fine = (noise(at * 900.0) - 0.5) * (1.0 - smoothstep(0.0004, 0.0012, px));
	float broad = noise(at * 34.0) * 0.65 + noise(at * 110.0) * 0.35;
	float rough = UV2.x;
	float metal = UV2.y;
	col *= 1.0 + fine * 0.16 + (broad - 0.5) * mix(0.20, 0.12, metal);
	rough = clamp(rough + (broad - 0.45) * mix(0.26, 0.14, metal) * (1.0 - 0.5 * rough) + fine * 0.12, 0.05, 1.0);
	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = 0.5;
	EMISSION = col * (glow + lit) + (col * 0.7 + 0.06) * glint * pow(max(sin(TIME * 1.5 + phase), 0.0), 16.0);
}
