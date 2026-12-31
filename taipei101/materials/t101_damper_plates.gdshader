shader_type spatial;
// The damper's ball (KI-089): one smooth sphere, its 41 plates drawn on it. As real discs they stepped out by millimetres, less than a pixel from
// the gallery, and the lines between them broke up into dashes. Here a line is never thinner than a pixel: it pales instead, and goes with the distance.
uniform vec3 paint : source_color = vec3(0.80, 0.50, 0.13);
uniform float plate = 0.134;      // one plate's height, m
uniform float gap = 0.014;        // the dark line between two, m
varying float high;
varying vec3 at;

void vertex() {
	high = VERTEX.y;
	at = VERTEX;
}

float worn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1.0, 0.0), vec2(127.1, 311.7)), dot(i + vec2(0.0, 1.0), vec2(127.1, 311.7)),
			dot(i + vec2(1.0, 1.0), vec2(127.1, 311.7)))) * 43758.5453);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}

void fragment() {
	float px = max(fwidth(high), 0.00001);
	float k = high / plate;
	float off = abs(fract(k) - 0.5) * plate;              // 0 in the middle of a plate, half a plate at its edge
	float wide = max(gap, px * 1.4);
	float line = smoothstep(plate * 0.5 - wide * 0.5 - px, plate * 0.5 - wide * 0.5 + px * 0.5, off) * (gap / wide);
	line *= 1.0 - smoothstep(plate * 0.22, plate * 0.5, px);
	float each = fract(sin(floor(k) * 12.9898) * 43758.5453);
	float near = 1.0 - smoothstep(plate * 0.10, plate * 0.35, px);
	float rub = worn(vec2(atan(at.z, at.x) * 9.0, high * 2.4)) - 0.5;
	ALBEDO = paint * (1.0 + (each - 0.5) * 0.10 * near + rub * 0.10) * (1.0 - 0.72 * line);
	METALLIC = 0.30;
	SPECULAR = 0.4;
	ROUGHNESS = 0.46 + rub * 0.08 + line * 0.3;
}
