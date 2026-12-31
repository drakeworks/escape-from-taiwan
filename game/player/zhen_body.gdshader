// WP-153 (D-222), WP-168: Zhen's third-person body: his own picture, with what he wears painted over it by the mask (red:
// the top, green: the forearms, blue: the hands; each times how lit the spot is, so folds and hems stay readable).
// A colour with alpha 0 leaves the picture as it is.
shader_type spatial;
render_mode cull_back;

uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, filter_linear_mipmap;
uniform sampler2D mask : filter_linear_mipmap;
uniform vec4 top_color : source_color = vec4(0.0);
uniform vec4 forearm_color : source_color = vec4(0.0);
uniform vec4 hand_color : source_color = vec4(0.0);
uniform sampler2D shine : filter_linear_mipmap;   // green: how rough
uniform vec3 glow : source_color = vec3(0.0);     // REGENERATE (WP-223): his veins alight, as he sees them himself (thing.gdshader)
uniform float alive = 0.0;
varying vec3 in_it;

float h(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1, 0, 0)), f.x), mix(h(i + vec3(0, 1, 0)), h(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(h(i + vec3(0, 0, 1)), h(i + vec3(1, 0, 1)), f.x), mix(h(i + vec3(0, 1, 1)), h(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	in_it = VERTEX;
}

void fragment() {
	vec3 c = texture(picture, UV).rgb;
	vec3 m = texture(mask, UV).rgb;
	c = mix(c, top_color.rgb * m.r, smoothstep(0.2, 0.4, m.r) * top_color.a);
	c = mix(c, forearm_color.rgb * m.g, smoothstep(0.2, 0.4, m.g) * forearm_color.a);
	c = mix(c, hand_color.rgb * m.b, smoothstep(0.2, 0.4, m.b) * hand_color.a);
	ALBEDO = c;
	NORMAL_MAP = texture(relief, UV).rgb;
	ROUGHNESS = texture(shine, UV).g;
	SPECULAR = 0.35;
	if (alive > 0.0) {
		float skin = max(smoothstep(0.2, 0.4, m.g) * (1.0 - forearm_color.a), smoothstep(0.2, 0.4, m.b) * (1.0 - hand_color.a));
		float vein = smoothstep(0.05, 0.0, abs(n(in_it * vec3(24.0, 17.0, 24.0)) - 0.5)) + 0.35 * smoothstep(0.04, 0.0, abs(n(in_it * vec3(52.0, 36.0, 52.0) + 3.0) - 0.5));
		EMISSION = glow * alive * skin * (vein * (0.12 + 0.42 * pow(0.5 + 0.5 * sin(TIME * 7.0 + in_it.y * 14.0), 2.0)) + 0.02);
	}
}
