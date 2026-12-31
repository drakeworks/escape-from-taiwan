shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
// Lines and crossings of the wide roads and the car parks (WP-229): old thermoplastic, rubbed off where wheels pass, cracked, grey with dirt; the asphalt
// shows through. The lanes' own marks are StreetKit's (assets/street/paint.gdshader), worn the same way.

uniform sampler2D grime : filter_linear_mipmap, repeat_enable;
uniform vec4 paint : source_color = vec4(0.80, 0.79, 0.74, 1.0);
uniform float keeps = 0.62;          // how much of it is left, 0..1
uniform float wet = 0.0;
uniform float lit = 0.0;

varying vec3 at;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 seen = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * vec4(seen.xyz * 0.9985, 1.0);      // a hair nearer to the eye than the road: no flicker far down a street
}

void fragment() {
	vec3 g = texture(grime, at.xz / 1.9).rgb;
	vec3 g2 = texture(grime, at.zx / 0.47).rgb;
	vec3 wide = texture(grime, at.xz / 23.0).rgb;
	float left = keeps + (wide.g - 0.5) * 0.7;
	float worn = smoothstep(0.30, 0.62, g.g * 0.6 + g2.b * 0.35 + g2.g * 0.25 - 0.28 + left * 0.42);
	float crack = 1.0 - smoothstep(0.0, 0.05, abs(texture(grime, at.xz / 0.9 + 0.37).b - 0.5));
	ALBEDO = paint.rgb * (0.62 + 0.40 * g.b) * (1.0 - 0.35 * crack) * mix(1.0, 0.70, wet);
	ALPHA = mix(0.07, 0.90, worn) * (1.0 - 0.45 * crack);
	ROUGHNESS = mix(0.8, 0.22, wet);
	SPECULAR = 0.3;
}
