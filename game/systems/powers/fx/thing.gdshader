shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;
// WP-218: whatever a power handles, and the hands that handle it: painted (colour, relief, roughness) or coloured by its points. In the hand it is drawn
// with the weapons' own view and in front of the world, as ViewmodelSpace does; thrown, it is a thing in the world like any other.
global uniform float viewmodel_fov;
global uniform float viewmodel_third;                          // 1: he is seen from outside, and what is in his hands is a thing in the world (WP-223)
uniform float in_hand = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D rough : filter_linear_mipmap_anisotropic, hint_default_white;
uniform float rough_by = 1.0;
uniform float relief_by = 1.0;
uniform float by_points = 0.0;                                  // 1: the points' own colours
uniform float paper = 0.0;                                      // 1: a point whose UV.x is 1 takes the tint, the rest keep their own
uniform vec3 through : source_color = vec3(0.0);                // light that comes through it (skin, cloth, paper)
uniform float knit = 0.0;                                      // a knitted glove: this many stitches across the picture
uniform vec3 glow : source_color = vec3(0.0);
uniform float glow_by = 1.0;
uniform sampler2D veins : filter_linear_mipmap_anisotropic, hint_default_black;      // zhen_veins.png: r the veins, g the way the blood goes, b how far from the cuts
uniform float alive = 0.0;                                      // how much the virus lights in them (REGENERATE)
uniform float beat = 0.0;
uniform float cut = 0.0;                                        // how far his cuts are open, 1..0
uniform float scar = 0.0;                                       // and how plain it is where they were
varying vec3 pts;

void vertex() {
	pts = mix(vec3(1.0), COLOR.rgb, by_points);
	if (paper > 0.5) {
		pts = UV.x > 0.5 ? INSTANCE_CUSTOM.rgb : COLOR.rgb;
	}
	if (in_hand > 0.5 && viewmodel_third < 0.5) {
		float f = 1.0 / tan(radians(viewmodel_fov) * 0.5);
		PROJECTION_MATRIX[1][1] = sign(PROJECTION_MATRIX[1][1]) * f;
		PROJECTION_MATRIX[0][0] = f * VIEWPORT_SIZE.y / VIEWPORT_SIZE.x;
	}
	POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	if (in_hand > 0.5 && viewmodel_third < 0.5) {
		POSITION.z = mix(POSITION.z, 0.0, 0.999);
	}
}

void fragment() {
	vec3 c = paper > 0.5 ? pts : texture(paint, UV).rgb * tint.rgb * pts;
	if (knit > 0.5) {
		vec2 g = UV * knit * vec2(1.0, 1.35);
		float v = fract(g.y + abs(fract(g.x) - 0.5));                      // stitches are little Vs, one row in the next
		float edge = smoothstep(0.0, 0.30, v) * (1.0 - smoothstep(0.72, 1.0, v)) * (1.0 - 0.45 * smoothstep(0.36, 0.5, abs(fract(g.x) - 0.5)));
		c *= mix(0.80, 0.52 + 0.52 * edge, 1.0 - smoothstep(0.35, 1.1, max(fwidth(g.x), fwidth(g.y))));      // finer than a pixel: its mean
	}
	ALBEDO = c;
	NORMAL_MAP = texture(relief, UV).rgb;
	NORMAL_MAP_DEPTH = relief_by;
	ROUGHNESS = clamp(texture(rough, UV).r * rough_by, 0.05, 1.0);
	SPECULAR = 0.45;
	BACKLIGHT = through;
	EMISSION = glow * glow_by * c;
	if (alive > 0.0 || cut > 0.0 || scar > 0.0) {
		vec3 v = texture(veins, UV).rgb;
		float run = pow(0.5 + 0.5 * sin((v.g * 2.4 - TIME * 1.15) * 6.2832), 4.0);             // it runs to his finger tips
		float d = v.b + (texture(rough, UV * 3.0).r - 0.5) * 0.10;
		float w = 0.46 * cut;
		float open_ = cut > 0.001 ? 1.0 - smoothstep(w * 0.70, w, d) : 0.0;
		float lips = cut > 0.001 ? smoothstep(w * 0.6, w, d) * (1.0 - smoothstep(w, w + 0.34, d)) : 0.0;
		float seam = (1.0 - smoothstep(0.03, 0.16, d)) * scar * (1.0 - open_);
		vec3 raw = mix(vec3(0.20, 0.012, 0.010), vec3(0.055, 0.004, 0.004), 1.0 - smoothstep(0.0, w * 0.55 + 0.001, d));
		vec3 skin = mix(ALBEDO, ALBEDO * vec3(0.80, 0.42, 0.38), lips * (0.75 * smoothstep(0.0, 0.2, cut)));
		skin = mix(skin, skin * vec3(1.16, 0.96, 0.92), seam * 0.8);
		skin = mix(skin, skin * vec3(0.30, 0.78, 0.26), clamp(alive * v.r * 0.85, 0.0, 1.0));      // green where it runs, by day too
		ALBEDO = mix(skin, raw, open_);
		ROUGHNESS = mix(ROUGHNESS, 0.30, open_);
		float heal = (lips + seam * 0.7) * alive;
		EMISSION += glow * alive * (v.r * v.r * (0.10 + 0.85 * run + 0.45 * beat) + v.r * 0.05 + heal * 0.55 + 0.012 + 0.018 * beat) * (1.0 - open_);
	}
}
