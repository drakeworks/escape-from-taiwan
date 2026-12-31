// WP-222: hair of narrow cards with single hairs on them (tools/assets/people/grow.py), drawn twice: hair.gdshader the solid cores, hair_soft.gdshader the single hairs and soft edges over
// them, near by only. Light runs along the hair (two highlights: one white, one in the hair's own colour), and hardly reaches what is deep in it.
// COLOR: r light that gets there, g the lock's own shade, b how far from the root (two centimetres).

uniform sampler2D hairs : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 tint : source_color = vec4(0.09, 0.08, 0.075, 1.0);
uniform float gloss : hint_range(0.0, 2.0) = 1.0;
uniform float fullness : hint_range(0.5, 4.0) = 1.35;   // how solid a hair's core is

const float REACH = 9.0;   // metres: beyond, the soft hairs are left out

varying float own;
varying float grey;
varying vec3 run;

#ifdef SOFT
void vertex() {
	if (length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz) > REACH) {
		VERTEX = vec3(0.0);
	}
}
#endif

void fragment() {
	vec4 t = texture(hairs, UV);
	float lash = step(0.875, UV.y);
	t.a *= max(lash, smoothstep(0.0, 0.40, COLOR.b));                 // a lock comes out of the hair below it: it has no edge at its root
	float edge_on = smoothstep(0.03, 0.14, abs(dot(normalize(cross(dFdx(VERTEX), dFdy(VERTEX))), normalize(VERTEX))));   // a card seen on edge is no hair at all
#ifdef SOFT
	ALPHA = clamp(t.a * 1.15, 0.0, 1.0) * edge_on * smoothstep(REACH, REACH * 0.6, length(VERTEX));
#else
	float lod = clamp(textureQueryLod(hairs, UV).x, 0.0, 4.0);
	float few = max(step(0.75, UV.x), lash);                          // the columns of a few loose hairs, and lashes: only ever soft
	ALPHA = clamp(t.a * (fullness + lod * 0.30), 0.0, 1.0) * edge_on * (1.0 - few);   // far away the hairs run together, and must not vanish
	ALPHA_SCISSOR_THRESHOLD = 0.6;
#endif
	own = COLOR.g;
	run = normalize(BINORMAL);
	float lit = COLOR.r;
	grey = t.r;
	float pale = clamp(dot(tint.rgb, vec3(0.6)), 0.0, 1.0);             // white hair is not striped
	ALBEDO = tint.rgb * mix(mix(0.25, 1.75, t.r), mix(0.40, 1.38, t.r), pale) * mix(0.75, 1.3, own) * mix(0.45, 1.0, lit);
	NORMAL_MAP = texture(relief, UV).rgb;
	NORMAL_MAP_DEPTH = 1.0;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	ROUGHNESS = 0.58;
	SPECULAR = 0.10 + 0.08 * lit;
	AO = mix(0.6, 1.0, lit);
	AO_LIGHT_AFFECT = 0.55;
}

float strand(vec3 along_hair, vec3 h, float e) {
	float c = dot(along_hair, h);
	return smoothstep(-1.0, 0.0, c) * pow(max(1.0 - c * c, 0.0), e * 0.5);
}

void light() {
	float shift = (own - 0.5) * 0.22;
	vec3 b = run;
	vec3 h = normalize(LIGHT + VIEW);
	float nl = dot(NORMAL, LIGHT);
	float wrap = clamp((nl + 0.35) / 1.35, 0.0, 1.0);
	float tl = dot(b, LIGHT);
	float dif = mix(wrap, sqrt(max(1.0 - tl * tl, 0.0)) * wrap, 0.6);
	DIFFUSE_LIGHT += dif * ATTENUATION * LIGHT_COLOR / PI;
	float gate = smoothstep(-0.15, 0.35, nl);
	float s1 = strand(normalize(b + NORMAL * (shift - 0.08)), h, 160.0);
	float s2 = strand(normalize(b + NORMAL * (shift + 0.12)), h, 34.0);
	SPECULAR_LIGHT += (s1 * 0.05 + s2 * (0.022 + 1.3 * ALBEDO)) * mix(0.35, 1.7, grey) * gloss * gate * ATTENUATION * LIGHT_COLOR / PI;
}
