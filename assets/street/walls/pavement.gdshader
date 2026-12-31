shader_type spatial;
// A Taiwanese pavement (WP-208): grey tiles 10 cm square laid by each shop for itself, so the colour changes every few metres; stained,
// patched with bare concrete.

uniform sampler2D pattern : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grime : filter_linear_mipmap, repeat_enable;
uniform sampler2D concrete : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 2.4;      // metres the pattern covers
uniform vec4 all_one : source_color = vec4(0.0);   // one colour all over (alpha 1), not each shop its own

uniform float bump = 1.0;      // how deep the joints look (big slabs: shallow)
uniform float patched = 1.0;   // how much of it is mended with cement
uniform float dirt = 1.0;      // how stained it is
uniform float plain = 0.0;     // how even its tiles are, how thin the joints
uniform float polish = 0.0;    // an indoor floor, waxed for years
uniform float seam = 0.0;      // the joints' width in metres (0: as the picture has them); a tile is a 24th of the pattern
uniform vec4 joint : source_color = vec4(0.438, 0.435, 0.424, 1.0);

uniform float wet = 0.0;       // rain on it (StreetKit.set_wet, by Weather)
uniform float indoors = 0.0;   // a room's floor or ceiling: it does not rain there (WP-219: puddles stood in every tiled room)

varying vec3 at;
varying vec3 nrm;

float hash(float p) { p = fract(p * 0.1031); p *= p + 33.33; p *= p + p; return fract(p); }

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 m = at.xz;
	vec3 conc = texture(concrete, m / 2.8).rgb;
	vec3 g = texture(grime, m / 6.0).rgb;
	vec3 g2 = texture(grime, m.yx / 1.9 + 0.31).rgb;
	float lot = floor(at.x / 5.5);
	float r = hash(lot * 7.0 + 3.0);
	vec3 one = r < 0.35 ? vec3(0.30, 0.295, 0.28) : (r < 0.6 ? vec3(0.36, 0.33, 0.28) : (r < 0.8 ? vec3(0.25, 0.16, 0.13) : vec3(0.22, 0.235, 0.23)));
	float bare = step(hash(lot * 3.0 + 11.0), 0.30) * (1.0 - all_one.a);
	one = mix(one, all_one.rgb, all_one.a);
	vec2 uv = m / tile;
	float far = smoothstep(0.006, 0.022, max(fwidth(uv.x), fwidth(uv.y)));
	vec3 p = mix(texture(pattern, uv).rgb, textureLod(pattern, uv, 8.0).rgb, far);
	p.r = mix(p.r, 0.80, plain);
	p.g = mix(p.g, 1.0, plain * 0.55);
	vec3 nts = mix(texture(relief, uv).rgb * 2.0 - 1.0, vec3(0.0, 0.0, 1.0), far);
	if (seam > 0.0) {   // a room's tiles: laid close
		float one_tile = tile / 24.0;
		vec2 t = m / one_tile;
		vec2 off = (0.5 - abs(fract(t) - 0.5)) * one_tile;      // metres to the nearest joint, each way
		vec2 soft = max(fwidth(m), vec2(0.0004));
		vec2 line = clamp((vec2(seam * 0.5) - off) / soft + 0.5, 0.0, 1.0) * clamp(seam / soft, 0.0, 1.0);
		p.g = 1.0 - max(line.x, line.y);
		p.b = 0.70;
		p.r = 0.76 + 0.08 * hash(floor(t.x) * 1.7 + floor(t.y) * 31.0);
		nts = vec3(0.0, 0.0, 1.0);
	}
	vec3 col = mix(joint.rgb, one * (0.45 + 0.75 * p.r), p.g);
	float rough = mix(0.9, p.b + 0.22, p.g);
	float patch_ = max(bare, smoothstep(0.66, 0.72, g.g + (g2.b - 0.5) * 0.06)) * patched;
	vec3 cement = conc * mix(vec3(0.46, 0.455, 0.44), vec3(0.21, 0.208, 0.20), all_one.a);
	col = mix(col, cement, patch_ * mix(1.0, 0.7, all_one.a));
	nts = mix(nts, vec3(0.0, 0.0, 1.0), patch_);
	rough = mix(rough, 0.93, patch_);
	col *= mix(1.0, 0.45, clamp((g2.g - 0.42) * 1.8 + (g.b - 0.5) * 0.5, 0.0, 1.0) * dirt);
	rough = mix(rough, 0.34 + 0.30 * g2.g, polish);
	float rained = wet * (1.0 - indoors);
	float pool = smoothstep(0.50, 0.62, g.g * 0.7 + g2.g * 0.3) * rained;   // water stands in the hollows
	col *= mix(1.0, 0.50, rained) * mix(1.0, 0.72, pool);
	rough = mix(rough, mix(0.34, 0.03, pool), rained);
	nts = mix(nts, vec3(0.0, 0.0, 1.0), pool);
	vec3 n = normalize(nrm);
	if (n.y > 0.7) {
		n = normalize(vec3(nts.x, 0.0, -nts.y) * 0.8 * bump + n * max(nts.z, 0.3));
	}
	ALBEDO = col;
	ROUGHNESS = clamp(rough, mix(mix(0.35, 0.22, polish), 0.03, rained), 1.0);
	SPECULAR = 0.4;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
