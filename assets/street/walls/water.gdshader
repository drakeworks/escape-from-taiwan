shader_type spatial;
render_mode depth_draw_always, cull_back;
// A river, a harbour, the sea (WP-208; tools/textures/make_ground.py): small waves on larger ones, moving with the wind; murky, so the bed shows
// only at the edge, where there is foam.

uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grime : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec4 deep : source_color = vec4(0.055, 0.095, 0.095, 1.0);
uniform vec4 shallow : source_color = vec4(0.20, 0.23, 0.18, 1.0);
uniform float murk = 1.6;            // how soon the bed is lost
uniform float swell = 0.5;           // how high it runs, 0..1
uniform float wet = 0.0;

varying vec3 at;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 m = at.xz;
	float t = TIME;
	vec3 a = texture(relief, m / 9.0 + vec2(0.011, 0.006) * t).rgb * 2.0 - 1.0;
	vec3 b = texture(relief, vec2(m.y, -m.x) / 4.1 + vec2(-0.014, 0.019) * t).rgb * 2.0 - 1.0;
	vec3 c = texture(relief, m.yx / 47.0 + vec2(0.0031, -0.0022) * t).rgb * 2.0 - 1.0;
	float dist = length(VERTEX);
	vec2 slope = (a.xy * 0.9 + vec2(-b.y, b.x) * 0.55 + c.yx * 1.3) * mix(0.10, 0.34, swell);
	slope *= mix(1.0, 0.22, smoothstep(30.0, 420.0, dist));
	vec3 n = normalize(vec3(slope.x, 1.0, -slope.y));
	float d = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	float bed = max(-v.z / v.w + VERTEX.z, 0.0);                                   // metres of water looked through
	float down = bed * clamp(normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz).y, 0.08, 1.0);
	float cover = 1.0 - exp(-bed * murk);
	vec3 col = mix(shallow.rgb, deep.rgb, clamp(1.0 - exp(-down * 1.1), 0.0, 1.0));
	float g = texture(grime, m / 70.0 + t * 0.0008).g;
	col *= 0.82 + 0.36 * g;                                                          // slicks and cat's paws
	float lap = 0.5 + 0.5 * sin(t * 0.7 + g * 20.0 + m.x * 0.15);
	vec3 f = texture(grime, m / 2.3 + slope * 0.4 + vec2(0.01, 0.02) * t).rgb;
	float foam = smoothstep(0.34 + 0.34 * lap, 0.0, down) * smoothstep(0.38, 0.66, f.g * 0.6 + f.b * 0.5);
	foam += smoothstep(0.80, 0.95, texture(grime, m / 19.0 + vec2(0.006, 0.0) * t).g * 0.75 + f.g * 0.3) * smoothstep(0.35, 1.0, swell) * 0.35;
	col = mix(col, vec3(0.62, 0.64, 0.60), clamp(foam, 0.0, 1.0) * 0.85);
	ALBEDO = col;
	ALPHA = clamp(max(cover, foam), 0.12, 1.0);
	ROUGHNESS = mix(mix(0.07, 0.26, smoothstep(40.0, 500.0, dist)), 0.8, clamp(foam, 0.0, 1.0)) + wet * 0.12;
	SPECULAR = 0.5;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
