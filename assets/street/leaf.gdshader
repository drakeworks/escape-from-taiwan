shader_type spatial;
render_mode cull_disabled;
// Trees, hedges, creepers and pots (WP-208, WP-225): sprays of leaves cut out of leaves.png (their own colours, photographed) on squares and lumps, lit as the
// round crown they make up, light through them from behind, wet leaves shining, a little wind. Bark, clay and stone in the same mesh use the picture's white
// corner and have their grain (grain.gdshaderinc).

uniform sampler2D sheet : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grime : filter_linear_mipmap, repeat_enable;

uniform float wet = 0.0;

#include "res://assets/street/grain.gdshaderinc"

uniform float wind = 1.0;                    // 0 indoors
varying vec3 at;
varying vec3 out_n;
varying flat float leafy;
varying vec3 op;
varying vec3 on;
varying flat vec2 shift;
varying flat vec3 copy_;                     // no two trees are one green

void vertex() {
	leafy = UV.x + UV.y > 0.012 ? 1.0 : 0.0;
	vec3 big = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	op = VERTEX * big;
	on = NORMAL / big;
	shift = fract(MODEL_MATRIX[3].xz * vec2(0.371, 0.617));
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	out_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float q = fract(sin(dot(floor(MODEL_MATRIX[3].xz * 4.0), vec2(12.9898, 78.233))) * 43758.5453);
	float r = fract(q * 57.31);
	copy_ = vec3(0.86 + 0.34 * q, 0.90 + 0.18 * q, 0.80 + 0.30 * r) * (0.88 + 0.22 * r);
	float gust = 0.55 + 0.45 * sin(TIME * 0.37 + at.x * 0.05 + at.z * 0.04);
	float sway = leafy * smoothstep(0.1, 5.0, VERTEX.y) * 0.040 * gust * wind;
	VERTEX.x += sin(TIME * 1.3 + at.x * 0.7 + at.y * 1.9) * sway;
	VERTEX.z += sin(TIME * 1.7 + at.z * 0.8 + at.y * 1.3) * sway;
}

void fragment() {
	vec3 col = COLOR.rgb * COLOR.rgb;
	float rough = clamp(UV2.x * 2.0, 0.05, 1.0);
	vec3 g = texture(grime, vec2(at.x + at.y * 0.3, at.z) / 5.3).rgb;
	vec3 through = vec3(0.0);
	float shine = 0.35;
	if (leafy > 0.5) {
		vec4 t = texture(sheet, UV);
		vec2 px = UV * vec2(textureSize(sheet, 0));
		float mip = max(0.0, 0.5 * log2(max(dot(dFdx(px), dFdx(px)), dot(dFdy(px), dFdy(px)))));
		vec3 own_ = mix(vec3(dot(t.rgb, vec3(0.30, 0.59, 0.11))), t.rgb, 0.88);
		col *= own_ * 1.62 * copy_;
		ALPHA = clamp(t.a * (1.0 + mip * 0.28), 0.0, 1.0);
		through = col * vec3(0.60, 0.62, 0.22);
		float light = dot(t.rgb, vec3(0.3, 0.6, 0.1));
		rough = mix(0.62 - 0.5 * light, 0.30, wet);
		shine = mix(0.16, 0.40, wet) * (1.0 - 0.8 * smoothstep(8.0, 30.0, -VERTEX.z));        // the round normals would mirror the sky at the edges
		NORMAL = normalize((VIEW_MATRIX * vec4(out_n, 0.0)).xyz);
	} else {
		ALPHA = 1.0;
		vec3 nn = normalize((VIEW_MATRIX * vec4(FRONT_FACING ? out_n : -out_n, 0.0)).xyz);
		grained(COLOR.a, op, on, shift, VERTEX, dFdx(op), dFdy(op), dFdx(VERTEX), dFdy(VERTEX), nn, col, rough);
		NORMAL = nn;
		rough = mix(rough, min(rough, 0.3), wet * 0.7);
		shine = rough > 0.68 ? 0.05 : 0.45;
	}
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	col *= 0.86 + 0.28 * g.b;
	ALBEDO = col * mix(1.0, 0.78, wet);
	ROUGHNESS = rough;
	SPECULAR = shine;
	METALLIC = 0.0;
	BACKLIGHT = through;
}
