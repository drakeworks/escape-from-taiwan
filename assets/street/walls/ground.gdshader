shader_type spatial;
// Grass and sand (WP-208; tools/textures/make_ground.py): the picture laid twice, turned and scaled, so it does not show that it repeats; worn
// to earth in patches; dark and firm where the water reaches it.

uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grime : filter_linear_mipmap, repeat_enable;
uniform float metres = 1.8;
uniform vec4 earth : source_color = vec4(0.23, 0.19, 0.13, 1.0);
uniform float worn = 0.3;            // how much of it is bare earth
uniform float shore = -100.0;        // the water's height: wet below and a little above
uniform float wet = 0.0;
uniform float greens = 0.0;          // 1: grass

varying vec3 at;
varying vec3 nrm;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 m = at.xz;
	vec3 g = texture(grime, m / 11.0).rgb;
	vec3 g2 = texture(grime, m.yx / 3.7 + 0.31).rgb;
	vec2 m2 = mat2(vec2(0.83, 0.56), vec2(-0.56, 0.83)) * m / 1.37;
	float k = smoothstep(0.42, 0.58, g.g + (g2.b - 0.5) * 0.3);
	vec3 col = mix(texture(picture, m / metres).rgb, texture(picture, m2 / metres).rgb, k);
	vec3 n1 = mix(texture(relief, m / metres).rgb, texture(relief, m2 / metres).rgb, k) * 2.0 - 1.0;
	// from some way off the picture's own repeat would show: there it is laid five times larger and mostly its mean (WP-221)
	float off = smoothstep(0.006, 0.05, max(fwidth(m.x), fwidth(m.y)));
	vec3 mean = textureLod(picture, m / metres, 7.0).rgb;
	col = mix(col, mean * (0.55 + 0.9 * texture(picture, m2.yx / (metres * 5.3)).g / max(mean.g, 0.02) * 0.5), off * 0.85);
	vec3 wide = texture(grime, m / 37.0).rgb;
	vec3 wider = texture(grime, m.yx / 121.0 + 0.4).rgb;
	col *= (0.70 + 0.60 * wide.g) * (0.80 + 0.42 * wider.b);
	if (greens > 0.5) {   // a lawn nobody waters or mows: duller than the picture, straw where it dries, darker where it grows tall
		col = mix(vec3(dot(col, vec3(0.30, 0.59, 0.11))), col, 0.74) * vec3(1.00, 0.90, 0.88);
		col = mix(col, vec3(0.205, 0.170, 0.075) * (0.6 + 0.9 * g2.g), smoothstep(0.50, 0.80, wide.b * 0.6 + g.b * 0.5) * 0.55);
		col = mix(col, col * vec3(0.55, 0.62, 0.52), smoothstep(0.52, 0.66, wider.g * 0.55 + g2.r * 0.5) * 0.8);
	}
	float e = smoothstep(1.0 - worn * 0.62, 1.06 - worn * 0.62, g.g * 0.8 + g2.g * 0.45);
	col = mix(col, earth.rgb * (0.75 + 0.5 * g2.b), e);
	float rough = 0.95;
	float damp = 1.0 - smoothstep(shore + 0.12, shore + 0.55, at.y + (g2.g - 0.5) * 0.25);
	col *= mix(1.0, 0.46, max(damp, wet * 0.75));
	rough = mix(rough, 0.42, max(damp, wet * 0.6));
	vec3 n = normalize(nrm);
	if (n.y > 0.5) {
		n = normalize(vec3(n1.x, 0.0, -n1.y) * mix(0.9, 0.25, max(e, damp)) + n);
	}
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.25;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
