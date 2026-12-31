shader_type spatial;
// A city's blocks seen from far off (WP-208): storeys of dark windows, slabs and streaks on a plain box, a few lights after dark.

uniform sampler2D grime : filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(0.6, 0.58, 0.54, 1.0);

uniform float lit = 0.0;       // StreetKit.set_lit: 0 by day, 1 at night
uniform float homes = 0.05;    // how many windows have a light behind them then

varying vec3 at;
varying vec3 nrm;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = abs(nrm);
	vec3 col = tint.rgb;
	vec3 glow = vec3(0.0);
	if (n.y < 0.5) {
		vec2 m = vec2(n.x > n.z ? at.z : at.x, at.y) / vec2(3.1, 3.2);
		vec2 c = floor(m);
		vec2 f = fract(m);
		vec2 w = fwidth(m);
		float far = smoothstep(0.35, 1.1, max(w.x, w.y));
		float r = hash(c);
		float wide = r < 0.45 ? 0.36 : 0.24;
		float win = smoothstep(0.5 - wide - w.x, 0.5 - wide + w.x, f.x) * (1.0 - smoothstep(0.5 + wide - w.x, 0.5 + wide + w.x, f.x)) * smoothstep(0.30 - w.y, 0.30 + w.y, f.y) * (1.0 - smoothstep(0.78 - w.y, 0.78 + w.y, f.y));
		win = mix(win, 0.28, far);
		float slab = mix(1.0 - smoothstep(0.05, 0.05 + w.y * 1.5 + 0.01, f.y), 0.06, far);
		vec3 g = texture(grime, vec2(m.x, -m.y) / 9.0).rgb;
		col *= 0.80 + 0.30 * hash(vec2(c.x, 3.0)) * (1.0 - far);
		col *= mix(1.0, 0.62, clamp(g.r * 1.1 + (g.g - 0.45), 0.0, 1.0));
		col = mix(col, vec3(0.075, 0.09, 0.10) * (0.7 + 0.9 * r), win * 0.85);
		col = mix(col, col * 0.62, slab);
		float on = step(1.0 - homes, hash(c + 17.0)) * lit;
		glow = mix(vec3(1.0, 0.62, 0.28), vec3(0.80, 0.90, 1.0), step(0.7, hash(c + 41.0))) * win * on * (0.35 + 0.5 * hash(c + 5.0));
	} else {
		col *= 0.45;
	}
	ALBEDO = col;
	EMISSION = glow;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
}
