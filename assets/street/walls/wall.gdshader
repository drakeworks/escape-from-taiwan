shader_type spatial;
// Taiwanese street walls (WP-208): small tiles of any colour over their joints (tools/textures/make_walls.py), or bare concrete;
// black rain streaks from every ledge, green at the foot, bleached above. Laid out in the world, a tile its true size.

uniform sampler2D pattern : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grime : filter_linear_mipmap, repeat_enable;
uniform sampler2D concrete : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(0.94, 0.95);       // metres the pattern covers
uniform vec4 tint : source_color = vec4(0.6, 0.6, 0.58, 1.0);
uniform vec4 tint_b : source_color = vec4(0.6, 0.6, 0.58, 1.0);   // some tiles take this
uniform vec4 joint : source_color = vec4(0.45, 0.45, 0.43, 1.0);
uniform float pitched = 0.0;                 // 1: a sloping tiled roof: the pattern runs down it
uniform float bare = 0.0;                    // 1: concrete, no tiles
uniform float indoors = 0.0;                 // 1: painted plaster or tiles inside a shop: no rain, scuffs at the foot
uniform vec4 dado : source_color = vec4(0.5, 0.6, 0.55, 0.0);   // the lower wall's paint, up to its alpha times 10 metres
uniform float coat = 0.0;                    // 1: concrete with a coat of tint, peeling
uniform float wear = 0.6;                    // how black the rain has made it
uniform float floor_y = 3.3;                 // the slabs: streaks start under each
uniform float storey = 3.0;
uniform vec2 panels = vec2(0.0);              // sheets of cladding, so many metres wide and high, thin black joints between them
uniform float upstairs = 0.0;                // 1: the painted dado on every storey, not only the ground floor

uniform float ground_y = 0.15;

uniform float wet = 0.0;                     // rain on it (StreetKit.set_wet)

varying vec3 at;
varying vec3 nrm;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(nrm);
	vec3 a = abs(n);
	bool roof = pitched > 0.5 && n.y > 0.2;
	bool flat_ = a.y > 0.7 && !roof;
	float u = a.x >= a.z ? at.z : at.x;
	vec3 t = flat_ ? vec3(1.0, 0.0, 0.0) : (a.x >= a.z ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0));
	vec3 b = flat_ ? vec3(0.0, 0.0, -1.0) : vec3(0.0, 1.0, 0.0);
	vec2 m = flat_ ? at.xz : vec2(u, -at.y);
	if (roof) {   // down the slope: the way the normal leans
		vec3 lean = a.x >= a.z ? vec3(sign(n.x), 0.0, 0.0) : vec3(0.0, 0.0, sign(n.z));
		b = normalize(-lean + n * dot(lean, n));
		m = vec2(u, dot(at, lean) / max(n.y, 0.2));
	}
	vec3 conc = texture(concrete, m / 2.6).rgb;
	vec3 col = conc * vec3(0.80, 0.79, 0.76);
	float rough = 0.95;
	vec3 nts = vec3(0.0, 0.0, 1.0);
	float is_bare = flat_ ? 1.0 : bare;
	if (flat_ && n.y < 0.0) {
		col = vec3(0.60, 0.595, 0.565) * (0.88 + 0.16 * conc.r);   // a ceiling, whitewashed once
	}
	if (flat_ && n.y > 0.0) {
		col *= 0.70;   // roofs and terraces, black with old rain
	}
	if (panels.x > 0.0 && !flat_) {
		vec2 q = vec2(m.x, at.y - ground_y) / panels;
		vec2 cell = floor(q);
		vec2 d = (0.5 - abs(fract(q) - 0.5)) * panels;
		vec2 aa = max(fwidth(m), vec2(0.0015));
		float gap = max(1.0 - smoothstep(0.008, 0.008 + aa.x * 1.5, d.x), 1.0 - smoothstep(0.008, 0.008 + aa.y * 1.5, d.y));
		gap *= 1.0 - smoothstep(0.02, 0.12, max(aa.x, aa.y)) * 0.75;
		col = tint.rgb * (0.95 + 0.08 * fract(sin(dot(cell, vec2(12.99, 78.23))) * 43758.5));
		col = mix(col, indoors > 0.5 ? tint.rgb * 0.45 : vec3(0.03), gap);
		rough = 0.42;
		if (indoors > 0.5 && at.y - ground_y < 0.14) {
			col = vec3(0.055, 0.055, 0.058);   // the skirting
		}
		is_bare = 0.0;
	}
	else if (is_bare < 0.5) {
		vec2 uv = m / size;
		vec2 fine = fwidth(uv);
		float far = smoothstep(0.010, 0.045, max(fine.x, fine.y));
		vec3 p = mix(texture(pattern, uv).rgb, textureLod(pattern, uv, 7.0).rgb, far);
		vec3 body = mix(tint.rgb, tint_b.rgb, smoothstep(0.80, 0.86, p.r));
		col = mix(joint.rgb * (0.8 + 0.4 * conc.r), body * (0.42 + 0.86 * p.r), p.g);
		rough = p.b;
		nts = mix(texture(relief, uv).rgb * 2.0 - 1.0, vec3(0.0, 0.0, 1.0), max(far, indoors * 0.6));   // glazed tiles indoors lie almost flat
	}
	if (indoors > 0.5 && !flat_ && bare > 0.5 && panels.x < 0.01) {
		col = tint.rgb * (0.93 + 0.12 * conc.r);
		float h = upstairs > 0.5 && at.y > floor_y ? fract((at.y - floor_y) / storey) * storey : at.y - ground_y;
		float edge = dado.a * 10.0;
		if (edge > 0.05) {
			col = mix(col, dado.rgb * (0.90 + 0.16 * conc.r), 1.0 - step(edge, h));
			col *= mix(1.0, 0.55, step(edge - 0.02, h) * (1.0 - step(edge + 0.02, h)));
		}
		rough = 0.75;
	}
	if (coat > 0.5 && !flat_) {
		vec3 pe = texture(grime, m / 5.0 + 0.6).rgb;
		float on = smoothstep(coat * 0.6 + 0.02, coat * 0.6 - 0.02, pe.g + (texture(grime, m / 1.3).b - 0.5) * 0.10);
		col = mix(col, tint.rgb * (0.86 + 0.2 * conc.r), on * 0.92);
	}
	// Weather
	vec3 g = texture(grime, m / 8.0).rgb;
	vec3 g2 = texture(grime, m / vec2(3.1, 5.0) + 0.37).rgb;
	float y = at.y - floor_y;
	float under = at.y > floor_y ? 1.0 - fract(y / storey) : clamp((floor_y - at.y) / storey, 0.0, 1.0);   // 0 just under a slab
	under = flat_ ? 0.5 : under;
	float streak = max(g.r, g2.r * 0.8) * (1.0 - smoothstep(0.05, 0.95, 1.0 - under) * 0.75);
	streak *= flat_ || roof ? 0.0 : 1.0 - indoors;
	float dark = clamp(streak * 1.25 + (g.g - 0.45) * 0.9 + (g2.g - 0.5) * 0.4, 0.0, 1.0) * wear * (is_bare > 0.5 ? 1.0 : 0.72);
	col *= mix(vec3(1.0), vec3(0.20, 0.205, 0.19), dark);
	col *= 0.90 + 0.20 * g.b;
	float foot = flat_ ? 0.0 : (1.0 - 0.55 * indoors) * (1.0 - smoothstep(ground_y, ground_y + 0.9 - 0.5 * indoors, at.y + (g.g - 0.5) * 0.7));
	col = mix(col, col * vec3(0.42, 0.47, 0.36), foot * 0.75);
	rough = mix(rough, 0.95, clamp(dark + foot * 0.6 + 0.12, 0.0, 1.0));
	float w_ = wet * (1.0 - indoors) * (flat_ && n.y < 0.0 ? 0.0 : 1.0) * clamp(0.45 + dark * 0.8 + foot, 0.0, 1.0);
	col *= mix(1.0, 0.66, w_);
	rough = mix(rough, 0.30, w_ * 0.8);
	vec3 wn = normalize(t * nts.x + b * nts.y + n * max(nts.z, 0.2));
	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.25, 1.0);
	SPECULAR = 0.4;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
}
