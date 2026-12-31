shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
// Chain-link (WP-208): galvanised wire in diamonds of 6 cm, a haze from far off.

uniform vec4 wire : source_color = vec4(0.58, 0.60, 0.60, 1.0);

varying vec3 at;
varying vec3 nrm;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nrm = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec2 m = vec2(abs(nrm.x) > abs(nrm.z) ? at.z : at.x, at.y) / 0.085;
	vec2 d = vec2(m.x + m.y, m.x - m.y);
	vec2 w = fwidth(d);
	vec2 e = abs(fract(d) - 0.5);
	float far = smoothstep(0.35, 0.9, max(w.x, w.y));
	vec2 on = smoothstep(vec2(0.045) + w, vec2(0.045), 0.5 - e);
	float a = mix(max(on.x, on.y), 0.20, far);
	ALBEDO = wire.rgb * (on.x > on.y ? 1.0 : 0.8);
	METALLIC = 0.35;
	ROUGHNESS = 0.6;
	ALPHA = a;
}
