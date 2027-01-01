shader_type spatial;
render_mode cull_disabled, skip_vertex_transform;
// Wires (WP-208, made anew in WP-248): a strip turned to the eye (MeshKit.wire), with as much of each pixel filled as the wire covers of it. Far off,
// where it is finer than a pixel, it grows fainter in place of breaking up into dashes that flicker as he walks. (Until 0277 the widening had the
// wrong sign and did nothing: from above, every wire was a row of pale dashes.)

uniform vec4 colour : source_color = vec4(0.16, 0.16, 0.165, 1.0);
const float SOFT = 0.62;      // half a pixel, and a little

varying float away;           // metres from the wire's middle line
varying float pixel;          // metres of half a pixel there
varying vec3 across;

void vertex() {
	vec3 at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 along = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 side = cross(along, -at);
	across = length(side) > 0.00001 ? normalize(side) : vec3(0.0, 1.0, 0.0);
	pixel = max(-at.z, 0.01) * 2.0 / abs(PROJECTION_MATRIX[1][1]) / VIEWPORT_SIZE.y * SOFT;      // (abs: Godot 4.2 turns the picture over in this matrix)
	away = UV.x * (UV.y + pixel);
	VERTEX = at + across * away;
	NORMAL = normalize(cross(across, along));
}

void fragment() {
	float r = UV.y;
	float round_ = clamp(away / max(r, pixel), -1.0, 1.0);
	vec3 n = normalize(NORMAL);
	n = dot(n, VIEW) < 0.0 ? -n : n;
	NORMAL = normalize(n * sqrt(1.0 - round_ * round_ * 0.9) + normalize(across) * round_);
	ALBEDO = colour.rgb;
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
	ALPHA = clamp((min(away + pixel, r) - max(away - pixel, -r)) / (2.0 * pixel), 0.0, 1.0);
}
