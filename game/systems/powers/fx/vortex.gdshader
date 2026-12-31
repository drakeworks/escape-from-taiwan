shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, diffuse_burley, specular_schlick_ggx;
// WP-218: a whirlpool of brown-sugar milk tea seen into: the plane is its surface, the eye's ray is followed down into the funnel under it, so the hole is deep
// from wherever it is looked at and never stands in the way. Turns round and inwards; darkest where it goes through.
global uniform float viewmodel_fov;
global uniform float viewmodel_third;                          // 1: he is seen from outside, and what is in his hands is a thing in the world (WP-223)
uniform float in_hand = 0.0;
uniform sampler2D tea : filter_linear_mipmap, repeat_enable;     // r sugar, g froth, b grain
uniform float time = 0.0;
uniform float grown = 1.0;                                        // 0..1: how far it is open
uniform float deep = 2.4;                                         // the funnel's depth (m) at radius 1 of the plane's own measure
uniform float radius = 5.0;                                       // of the surface (m)
uniform vec4 milk : source_color = vec4(0.62, 0.420, 0.268, 1.0);
uniform vec4 sugar : source_color = vec4(0.27, 0.105, 0.030, 1.0);
uniform vec4 foam : source_color = vec4(0.70, 0.565, 0.420, 1.0);
uniform float warmth = 0.16;                                      // its own faint light: it must read at night
varying vec3 eye_local;
varying vec3 at_local;

void vertex() {
	eye_local = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	at_local = VERTEX;
	if (in_hand > 0.5 && viewmodel_third < 0.5) {
		float f = 1.0 / tan(radians(viewmodel_fov) * 0.5);
		PROJECTION_MATRIX[1][1] = sign(PROJECTION_MATRIX[1][1]) * f;
		PROJECTION_MATRIX[0][0] = f * VIEWPORT_SIZE.y / VIEWPORT_SIZE.x;
	}
	POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	if (in_hand > 0.5 && viewmodel_third < 0.5) {
		POSITION.z = mix(POSITION.z, 0.0, 0.999);
	}
}

float floor_at(float r) {          // the funnel: shallow at the rim, falling away towards the middle (r 0..1)
	float x = clamp(1.0 - r, 0.0, 1.0);
	return -deep * (x * x * 0.35 + 0.65 * pow(x, 7.0));
}

vec4 look(vec2 p, out float r) {   // what the tea shows at p (the plane's measure, 0..1 to the rim)
	r = length(p);
	float a = atan(p.y, p.x) / 6.28318;
	float lr = log(max(r, 0.02));
	float turn = a - 0.42 * lr - time * (0.16 + 0.10 / (r + 0.28));
	float lod = clamp(1.5 - r * 1.5, 0.0, 3.0);
	vec4 big = textureLod(tea, vec2(turn, lr * 0.55 + time * 0.10), lod);
	vec4 fine = textureLod(tea, vec2(turn * 3.0 + 0.37, lr * 1.3 + time * 0.22), lod + 0.6);
	return vec4(max(big.r, fine.r * 0.55), max(big.g * 0.8, fine.g * 0.65), (big.b + fine.b) * 0.5, turn);
}

void fragment() {
	vec3 d = normalize(at_local - eye_local);
	vec3 p = at_local;
	float r = length(p.xz);
	if (d.y < -0.01) {             // down into it, step by step
		float step_ = 0.055;
		for (int i = 0; i < 26; i++) {
			vec3 q = p + d * step_;
			float g = floor_at(length(q.xz) / max(grown, 0.02));
			if (q.y <= g) {
				step_ *= 0.5;
				if (step_ < 0.004) {
					break;
				}
				continue;
			}
			p = q;
			step_ *= 1.10;
			if (length(p.xz) > 1.4) {
				break;
			}
		}
	}
	float rr;
	vec4 t = look(p.xz / max(grown, 0.02), rr);
	float surface = length(at_local.xz) / max(grown, 0.02);
	// the rim: froth in lobes, thinning into nothing
	float ang = atan(at_local.z, at_local.x);
	float lobes = 0.024 * sin(ang * 5.0 + time * 1.3) + 0.014 * sin(ang * 11.0 - time * 2.1) + 0.03 * (t.g - 0.3);
	float rim = surface + lobes;
	float froth = clamp(t.g * 0.85 - 0.16 + smoothstep(0.885, 0.955, rim) * (0.45 + t.b * 0.8), 0.0, 1.0) * smoothstep(0.16, 0.5, rr);
	float dark = smoothstep(0.66, 0.20, rr);
	vec3 c = mix(milk.rgb, sugar.rgb, clamp(t.r * 1.15 + dark * 0.55, 0.0, 1.0));
	c = mix(c, foam.rgb, froth);
	c *= mix(1.0, 0.004, smoothstep(0.52, 0.17, rr));      // the hole
	ALBEDO = c;
	// thick and glossy: it slopes to the middle, with ridges where the sugar runs
	vec2 out_ = normalize(at_local.xz + vec2(1e-5));
	float slope = 0.75 * smoothstep(1.0, 0.1, rr);
	float ridge = (t.r - 0.35) * 0.55;
	float lip = smoothstep(0.885, 0.975, rim);             // and a rounded edge, the thickness of the tea (WP-223)
	slope -= lip * lip * 0.9;
	vec3 n = normalize(vec3(-out_.x * (slope + ridge) - out_.y * ridge * 0.8, 1.0, -out_.y * (slope + ridge) + out_.x * ridge * 0.8));
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n / vec3(1.0), 0.0)).xyz);
	ROUGHNESS = mix(0.12, 0.65, froth);
	SPECULAR = 0.55 * (1.0 - dark);
	EMISSION = c * warmth;
	float edge = rim + 0.03 * (t.b - 0.5);
	float body = 1.0 - smoothstep(0.970, 0.988, edge);
	float shade = (1.0 - smoothstep(0.975, 1.055, edge)) * 0.55 * (1.0 - in_hand);      // it lies on the street: dark round its foot
	ALBEDO *= body;
	EMISSION *= body;
	SPECULAR *= body;
	ALPHA = max(body, shade) * smoothstep(0.0, 0.12, grown);
}
