shader_type spatial;
// The slope of a wooded hill (WP-191, WP-221, WP-225): woods painted on it (tools/textures/make_hillside.py), 64 m a tile, on whichever side it faces; from near, the
// floor of the woods: earth and fallen leaves. Its points may be coloured (StreetKit.hillside: hollows darker, bamboo lighter).

uniform sampler2D woods : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D woods_relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D floor_ : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D floor_relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float wet = 0.0;
uniform float lit = 0.0;

varying vec3 at;
varying vec3 nrm;

vec3 on_sides(sampler2D s, vec3 p, vec3 w) {
	return texture(s, p.zy).rgb * w.x + texture(s, p.xz).rgb * w.y + texture(s, p.xy).rgb * w.z;
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 w = pow(abs(nrm), vec3(4.0));
	w /= w.x + w.y + w.z;
	vec3 p = vec3(at.x, -at.y, at.z) / 64.0;
	vec3 col = on_sides(woods, p, w) * COLOR.rgb * vec3(0.66, 0.74, 0.70);      // the light that gets between the crowns standing on it
	vec3 lie = on_sides(woods_relief, p, w) * 2.0 - 1.0;
	float near = 1.0 - smoothstep(9.0, 34.0, -VERTEX.z);
	float bend = 1.4;
	if (near > 0.01) {
		vec3 q = vec3(at.x, -at.y, at.z) / 2.4;
		vec3 soil = on_sides(floor_, q, w);
		float moss = smoothstep(0.42, 0.62, texture(floor_, at.xz / 9.0).g + 0.25);
		float tone = dot(soil, vec3(0.35, 0.5, 0.15));
		soil = mix(mix(vec3(tone), soil, 0.45) * vec3(0.62, 0.52, 0.42), tone * vec3(0.46, 0.66, 0.26), clamp(moss, 0.25, 0.9));
		col = mix(col, soil, near);
		lie = mix(lie, on_sides(floor_relief, q, w) * 2.0 - 1.0, near);
		bend = mix(bend, 1.0, near);
	}
	vec3 n = w.y > max(w.x, w.z) ? vec3(lie.x, 0.0, -lie.y) : (w.x > w.z ? vec3(0.0, lie.y, lie.x) : vec3(lie.x, lie.y, 0.0));
	ALBEDO = col * mix(1.0, 0.72, wet);
	ROUGHNESS = mix(0.95, 0.70, wet);
	SPECULAR = 0.2;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(nrm + n * bend), 0.0)).xyz);
}
