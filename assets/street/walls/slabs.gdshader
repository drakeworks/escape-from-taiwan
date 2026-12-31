shader_type spatial;
// A quay's or an apron's concrete (WP-221): slabs poured one by one, each a little different, thin joints sealed with tar, cracks, tyre marks along the lanes, oil where
// machines stood, patches cut out and filled; in the rain the slabs' low corners hold water. (The pavement's picture blown up to this size was a blur.)

uniform sampler2D concrete : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grime : filter_linear_mipmap, repeat_enable;
uniform vec4 tone : source_color = vec4(0.44, 0.43, 0.40, 1.0);
uniform vec2 slab = vec2(5.0, 5.0);      // metres
uniform float worn = 0.7;                // how much has driven over it
uniform float lanes = 0.0;               // 0: the tyre marks run along z, 1: along x
uniform float wet = 0.0;                 // StreetKit.set_wet

varying vec3 at;
varying vec3 nrm;

float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(nrm);
	vec2 m = n.y > 0.7 ? at.xz : (abs(n.x) > abs(n.z) ? at.zy : at.xy);
	vec2 px = max(fwidth(m), vec2(0.0005));
	float fine = 1.0 - smoothstep(0.02, 0.12, max(px.x, px.y));
	vec2 k = floor(m / slab);
	vec2 f = (m / slab - k) * slab;                                     // metres into the slab
	float h = hash(k + 7.0);
	float h2 = hash(k * 1.7 + 31.0);
	vec3 g = texture(grime, m / 9.0).rgb;
	vec3 g2 = texture(grime, m.yx / 2.3 + 0.37).rgb;
	vec3 far_g = texture(grime, m / 47.0 + 0.13).rgb;                   // so that a wide yard is not all one
	vec2 turn = h2 > 0.5 ? m : m.yx + 1.7;                              // each pour's own grain
	vec3 c = texture(concrete, turn / 3.1).rgb;
	vec3 col = tone.rgb * (0.62 + 0.75 * c.g) * mix(0.84, 1.12, h);
	col = mix(col, col * vec3(1.04, 1.0, 0.92), h2);
	float rough = 0.86;
	vec3 nts = mix(vec3(0.0, 0.0, 1.0), texture(relief, turn / 3.1).rgb * 2.0 - 1.0, 0.55 * fine);
	// a slab in fifteen was broken out and poured again, darker and smooth
	float mended = step(0.935, hash(k + 91.0));
	col = mix(col, tone.rgb * vec3(0.62, 0.62, 0.61) * (0.8 + 0.4 * c.g), mended);
	// the dirt of years
	float d = clamp((g2.g - 0.40) * 1.5 + (g.b - 0.5) * 0.7 + (far_g.g - 0.5) * 0.9, 0.0, 1.0);
	col *= mix(1.0, 0.62, d * (0.45 + 0.55 * worn));
	// tyres: two dark bands along the lanes, broken up
	vec2 l = lanes > 0.5 ? m.yx : m;
	float lane = fract(l.x / 7.5) * 7.5;
	float band = max(smoothstep(0.42, 0.12, abs(lane - 2.7)), smoothstep(0.42, 0.12, abs(lane - 4.8)));
	float ragged = texture(grime, vec2(l.x / 3.0, l.y / 26.0)).g;
	col *= 1.0 - 0.36 * worn * band * smoothstep(0.38, 0.62, ragged);
	// a skid, here and there
	float sk = hash(floor(l / vec2(7.5, 31.0)));
	float bend = lane - 3.6 - sin(l.y * 0.13 + sk * 9.0) * 0.9;
	col *= 1.0 - 0.45 * worn * step(0.72, sk) * smoothstep(0.17, 0.09, abs(abs(bend) - 0.62)) * smoothstep(0.35, 0.6, texture(grime, l / vec2(1.4, 17.0)).r);
	// oil, dropped where things stand
	vec2 ok = floor(m / 3.7);
	vec2 oc = (vec2(hash(ok + 3.0), hash(ok + 13.0)) * 0.6 + 0.2) * 3.7;
	float od = length(m - ok * 3.7 - oc) + (g2.r - 0.5) * 0.34;
	float oil = step(0.80, hash(ok + 23.0)) * (1.0 - smoothstep(0.10, 0.10 + 0.42 * hash(ok + 5.0), od)) * worn;
	col *= 1.0 - 0.62 * oil;
	rough = mix(rough, 0.52, oil);
	// cracks: from edge to edge of some slabs
	float wob = (texture(grime, m / 1.6).r - 0.5) * 0.50 + (texture(grime, m / 5.0).b - 0.5) * 0.9;
	vec2 dir = normalize(vec2(h - 0.5, h2 - 0.45) + 0.001);
	float cr = abs(dot(f - slab * 0.5, dir) + wob);
	float w = 0.006 + max(px.x, px.y) * 0.6;
	float crack = step(0.62, hash(k + 53.0)) * (1.0 - smoothstep(w * 0.4, w, cr)) * clamp(0.010 / w, 0.0, 1.0);
	col *= 1.0 - 0.75 * crack;
	// the joints: 14 mm of tar, their edges chipped
	vec2 e = min(f, slab - f) - (g2.b - 0.45) * 0.016;
	vec2 half_w = vec2(0.008);
	vec2 line = clamp((half_w - e) / px + 0.5, 0.0, 1.0) * clamp(2.0 * half_w / px, 0.0, 1.0);
	float j = max(line.x, line.y);
	col = mix(col, vec3(0.070, 0.068, 0.064), j * 0.92);
	rough = mix(rough, 0.72, j);
	float edge = 1.0 - smoothstep(0.0, 0.32, min(e.x, e.y));            // the damp dirt beside them
	col *= 1.0 - 0.16 * edge * (0.4 + 0.9 * g2.g);
	// weeds' green and rust along some joints
	col = mix(col, vec3(0.105, 0.120, 0.055), (1.0 - smoothstep(0.01, 0.055, min(e.x, e.y))) * smoothstep(0.60, 0.74, texture(grime, m / 13.0 + 0.6).r) * fine * 0.7);
	float pool = smoothstep(0.50, 0.63, g.g * 0.55 + edge * 0.16 + far_g.r * 0.30) * wet * step(0.7, n.y);
	col *= mix(1.0, 0.55, wet) * mix(1.0, 0.72, pool);
	rough = mix(rough, mix(0.36, 0.04, pool), wet);
	nts = mix(nts, vec3(0.0, 0.0, 1.0), max(pool, j));
	if (n.y > 0.7) {
		n = normalize(vec3(nts.x, 0.0, -nts.y) * 0.6 + n * max(nts.z, 0.3));
	}
	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.04, 1.0);
	SPECULAR = 0.35;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
