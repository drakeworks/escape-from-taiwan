// WP-218: a particle that needs nobody: each instance carries where and when it was born and how it was thrown, and the vertex shader works out where it is
// now (drag and gravity have a closed form). The instance's transform is not one: column 0 the velocity, 1 (gravity, drag, wander), 2 (size at first, at
// last, seconds of tail), 3 the place. INSTANCE_CUSTOM: birth, life, cell of the 4 x 4 sheet, turns a second.
uniform sampler2D sheet : filter_linear_mipmap, repeat_disable;
uniform float now = 0.0;
varying float age;
varying vec4 tint;
varying flat vec4 lie;  // how the picture lies on the screen (its x and y there), for whoever lights it
varying flat float cell_;      // all set by the vertex() that calls place()

float hash(float n) { return fract(sin(n * 91.3458) * 47453.5453); }

void place(vec3 corner, mat4 inst, vec4 custom, float id, mat4 view, out vec3 pos, out vec2 uv, out float how_old, out vec4 way) {
	way = vec4(1.0, 0.0, 0.0, 1.0);
	float t = now - custom.x;
	float k = t / max(custom.y, 0.001);
	how_old = k;
	if (t < 0.0 || k >= 1.0) {
		pos = vec3(0.0, 0.0, 10.0);   // behind the eye
		uv = vec2(0.0);
		how_old = 1.0;
		return;
	}
	vec3 v0 = inst[0].xyz;
	float gravity = inst[1].x, drag = inst[1].y, wander = inst[1].z;
	float e = exp(-drag * t);
	float f = drag > 0.01 ? (1.0 - e) / drag : t;
	float g = drag > 0.01 ? (t - f) / drag : 0.5 * t * t;
	vec3 p = inst[3].xyz + v0 * f - vec3(0.0, gravity * g, 0.0);
	vec3 v = v0 * e - vec3(0.0, gravity * f, 0.0);
	float r = hash(id + custom.x);
	p += wander * k * vec3(sin(t * 2.3 + r * 40.0), 0.4 * sin(t * 1.7 + r * 70.0), cos(t * 1.9 + r * 90.0));
	float s = mix(inst[2].x, inst[2].y, sqrt(k)) * 0.5;
	if (custom.z > 7.5 && custom.z < 13.5) {      // a drop, a chip, a scrap does not fade: it is small, and then it is gone
		s *= 1.0 - smoothstep(0.84, 1.0, k);
	}
	vec3 head = (view * vec4(p, 1.0)).xyz;
	vec2 c = corner.xy;            // a quad of 1 x 1 round the middle
	float tail = min(inst[2].z, t + 0.008);
	if (tail > 0.0) {              // drawn out behind it, along the way it came; the sheet's streaks have their head on the right
		vec3 back = (view * vec4(p - v * tail, 1.0)).xyz;
		vec3 along = head - back;
		vec3 side = cross(along, head + back);
		side = length(side) > 1e-6 ? normalize(side) : vec3(0.0, 1.0, 0.0);
		pos = mix(back, head + normalize(along + vec3(1e-6)) * s, c.x + 0.5) + side * c.y * 2.0 * s;
		way = vec4(normalize(along.xy + vec2(1e-6)), side.xy);
	} else {
		float a = r * 6.2832 + custom.w * 6.2832 * t;
		way = vec4(cos(a), sin(a), -sin(a), cos(a));
		vec2 q = c;
		if (custom.z > 11.5 && custom.z < 13.5 && custom.w != 0.0) {      // a scrap of paper turns over as it falls
			float over = t * (5.0 + 5.0 * r) + r * 50.0;
			q.y *= cos(over);
			way.zw *= sign(cos(over));
		}
		pos = head + vec3(mat2(way.xy, vec2(-sin(a), cos(a))) * q * 2.0 * s, 0.0);
	}
	vec2 cell = vec2(mod(custom.z, 4.0), floor(custom.z / 4.0));
	uv = (cell + vec2(c.x + 0.5, 0.5 - c.y)) / 4.0;
}
