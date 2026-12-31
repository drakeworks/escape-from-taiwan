shader_type spatial;
// Signs (WP-208): a box whose front and back show one sign of the sheet (UV 0..1 on them; UV2.x 1). INSTANCE_CUSTOM: the sign's place in
// the sheet (x, y, width, height). A lit one is a light box: COLOR.a of the copy says how bright it burns.

uniform sampler2D sheet : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float power = 1.0;

varying flat vec4 place;
varying flat float glow;

void vertex() {
	place = INSTANCE_CUSTOM;
	glow = COLOR.r;
}

void fragment() {
	vec3 side = vec3(0.13, 0.125, 0.12);
	bool face = UV2.x > 0.5;
	vec3 col = face ? texture(sheet, place.xy + clamp(UV, 0.004, 0.996) * place.zw).rgb : side;
	ALBEDO = col * 0.82;
	ROUGHNESS = face ? 0.45 : 0.8;
	SPECULAR = 0.4;
	EMISSION = face ? col * glow * power : vec3(0.0);
}
