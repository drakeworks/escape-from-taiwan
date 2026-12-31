shader_type spatial;
// Textured facade for the generated district buildings (WP-132, D-094; SurfaceTextures.facade()). World-space planar mapping (no
// UVs or tangents needed): walls tile the facade texture, upward faces (roofs, ledges) take the roof
// texture, undersides (a shop's ceiling, an arcade's soffit) are plain painted concrete (WP-198). Water-streak grime repeats once per storey and a dirt band darkens the first metre, so the
// walls look lived-in, not new. Normal maps are OpenGL (ambientCG "NormalGL"), applied in world space.

uniform sampler2D wall_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_rough : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D roof_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D roof_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D grime : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 roof_tint : source_color = vec4(1.0);
uniform float wall_size = 1.14;        // metres per wall texture
uniform float roof_size = 2.0;
uniform float grime_size = 3.2;        // metres per grime repeat (about a storey)
uniform float grime_strength = 0.55;
uniform float ground_dirt = 0.25;      // darkening at the foot of the wall
uniform float ground_y = 0.15;
uniform float rough_scale = 1.0;
uniform float normal_strength = 1.0;
uniform float wash = 0.0;              // fades a strong wall colour towards pale grey (sun-bleached mosaic)

varying vec3 w_pos;
varying vec3 w_nrm;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(w_nrm);
	vec3 a = abs(n);
	vec3 t;            // world direction of +u
	vec3 b;            // world direction of "up" in the image (OpenGL normal maps)
	vec2 uv;
	vec3 col;
	vec3 nts;
	float rough;
	if (a.y >= a.x && a.y >= a.z) {
		uv = w_pos.xz / roof_size;
		t = vec3(1.0, 0.0, 0.0);
		b = vec3(0.0, 0.0, -1.0);
		col = texture(roof_albedo, uv).rgb * roof_tint.rgb;
		nts = texture(roof_normal, uv).rgb * 2.0 - 1.0;
		rough = 0.85;
		if (n.y < 0.0) {
			col = vec3(0.62, 0.61, 0.58) * (0.94 + 0.12 * texture(grime, uv * 0.4).r);
			nts = vec3(0.0, 0.0, 1.0);
			rough = 0.95;
		}
	} else {
		float u = a.x >= a.z ? w_pos.z : w_pos.x;
		t = a.x >= a.z ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
		b = vec3(0.0, 1.0, 0.0);
		uv = vec2(u, -w_pos.y) / wall_size;
		// Seen along the wall, rows of tiles get finer than a pixel and made moire rings: go over to the tile's mean there (WP-198).
		vec2 fine = fwidth(uv);
		float far = smoothstep(0.012, 0.05, max(fine.x, fine.y));
		col = mix(mix(texture(wall_albedo, uv).rgb, textureLod(wall_albedo, uv, 7.0).rgb, far), vec3(0.8), wash) * tint.rgb;
		nts = mix(texture(wall_normal, uv).rgb * 2.0 - 1.0, vec3(0.0, 0.0, 1.0), far);
		rough = texture(wall_rough, uv).r * rough_scale;
		float g = texture(grime, vec2(u, -w_pos.y) / grime_size).r;
		col *= mix(1.0, g, grime_strength);
		float foot = 1.0 - smoothstep(ground_y, ground_y + 1.0, w_pos.y);
		col *= 1.0 - ground_dirt * foot;
	}
	nts.xy *= normal_strength;
	vec3 wn = normalize(t * nts.x + b * nts.y + n * max(nts.z, 0.05));
	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.6, 1.0);   // sun-weathered: rough plaster glittered like foil in low sun (WP-198)
	SPECULAR = 0.3;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
}
