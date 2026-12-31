shader_type spatial;
// The cars built by tools/assets/cars (WP-202). One picture a type: its alpha says where the paint is, which takes the
// colour given (or each copy's own, for the far cars); the second picture holds roughness and metal, and in its red where the glass is (0);
// the third the relief of seams and lamps. Behind the glass a cabin is drawn (WP-228): its seats, wheel, lining and far windows, as deep as they
// are. Dust lies on what faces up and on the sills, rain has run down the flanks; a burnt-out car is char and rust.

uniform sampler2D body : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D orm : filter_linear_mipmap, repeat_disable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap, repeat_disable;
uniform vec4 paint : source_color = vec4(0.8, 0.8, 0.8, 1.0);
uniform float dust = 0.5;
uniform float burnt = 0.0;
uniform bool by_copy = false;
uniform vec3 cab_lo = vec3(-0.72, 0.35, -1.70);      // the cabin's room, metres in the car's own frame (VehicleModels.CABIN)
uniform vec3 cab_hi = vec3(0.72, 1.42, 1.15);
uniform float belt = 0.95;                            // where its windows begin
uniform vec4 rows = vec4(-0.15, -1.05, -99.0, -99.0);  // where its rows of seats stand, their backs
uniform float row_step = 0.0;                         // over 0: rows all along, so far apart, from rows.x back (a bus)
uniform float dash = 0.72;                            // the dashboard's edge

varying vec3 at;
varying flat vec2 place;
varying vec3 up;
varying flat float which;
varying vec3 eye;                                     // the camera in the car's own frame

float hash(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float noise(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	at = VERTEX;
	up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	which = float(INSTANCE_ID % 61);
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	place = MODEL_MATRIX[3].xz;
}

float seat(vec2 p, vec2 half_, float round_) {   // below 0: within a rounded box
	vec2 d = abs(p) - half_ + round_;
	return length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0) - round_;
}

// What one sees through a pane at p looking along d.
vec3 cabin(vec3 p, vec3 d, float kind) {
	vec3 inv = 1.0 / (abs(d) + 1e-5) * sign(d + vec3(1e-7));
	vec3 a = (cab_lo - p) * inv;
	vec3 b = (cab_hi - p) * inv;
	vec3 far = max(a, b);
	float t = max(min(far.x, min(far.y, far.z)), 0.0);
	vec3 q = p + d * t;
	vec3 cloth = kind < 0.45 ? vec3(0.040, 0.040, 0.043) : (kind < 0.75 ? vec3(0.16, 0.135, 0.105) : vec3(0.085, 0.088, 0.095));
	vec3 col;
	if (far.y <= t + 1e-4) {
		col = d.y > 0.0 ? vec3(0.20, 0.195, 0.18) : vec3(0.012);                                           // the lining over one's head, the floor
	} else if (q.y > belt + 0.03 && q.y < cab_hi.y - 0.07) {
		bool post = far.x <= t + 1e-4 && (abs(q.z - rows.x) < 0.05 || abs(q.z - rows.y) < 0.06);
		col = post ? vec3(0.05) : mix(vec3(0.17, 0.18, 0.18), vec3(0.34, 0.37, 0.40), smoothstep(belt, cab_hi.y, q.y));      // out again on the far side
	} else {
		col = far.x <= t + 1e-4 ? cloth * 0.55 : vec3(0.03);
	}
	float n = 1e6;
	for (int i = 0; i < 7; i++) {
		float z = row_step > 0.0 ? rows.x - float(i) * row_step : (i < 4 ? rows[i] : -99.0);
		float s = (z - p.z) * inv.z;
		if (z < -90.0 || s <= 0.0 || s >= min(t, n)) {
			continue;
		}
		vec3 h = p + d * s;
		float w = cab_hi.x * 0.52;
		float x = abs(h.x) - w;
		float back = seat(vec2(x, h.y - (belt - 0.28)), vec2(cab_hi.x * 0.34, 0.36), 0.10);
		float head = seat(vec2(x, h.y - (belt + 0.19)), vec2(0.13, 0.085), 0.05);
		if (min(back, head) < 0.0) {
			n = s;
			col = cloth * (d.z > 0.0 ? 0.75 : 1.0) * (0.55 + 0.45 * smoothstep(-0.05, 0.0, min(back, head) * -1.0 + 0.0) ) * (0.6 + 0.4 * smoothstep(belt - 0.5, belt + 0.2, h.y));
		}
	}
	float s1 = (dash - p.z) * inv.z;       // the wheel, on the left, and the dashboard under it
	if (s1 > 0.0 && s1 < min(t, n)) {
		vec3 h = p + d * s1;
		if (h.y < belt - 0.02 + 0.04 * cos(h.x * 3.0)) {
			col = vec3(0.022);
			n = s1;
		}
	}
	float s2 = (dash - 0.22 - p.z) * inv.z;
	if (s2 > 0.0 && s2 < min(t, n)) {
		vec3 h = p + d * s2 - vec3(cab_hi.x * 0.52, belt - 0.03, 0.0);
		if (abs(length(h.xy) - 0.175) < 0.016 || (abs(h.y + 0.02) < 0.018 && abs(h.x) < 0.17)) {
			col = vec3(0.02);
		}
	}
	return col;
}

void fragment() {
	vec4 c = texture(body, UV);
	vec3 m = texture(orm, UV).rgb;
#ifdef DRIVEN
	// A car one sits in (VehicleModels.driven_mesh, both sides drawn): from inside, open windows and a dark lining.
	if (!FRONT_FACING && m.r < 0.5) {
		discard;
	}
#endif
	vec3 own = by_copy ? COLOR.rgb : paint.rgb;
	vec3 col = mix(c.rgb, min(c.rgb * own * 1.75, vec3(1.0)), c.a);
	float rough = m.g;
	float metal = m.b;
	bool pane = m.r < 0.5 && burnt < 0.5;
	float kind = fract(sin(dot(floor(place * 2.0), vec2(12.9898, 78.233))) * 43758.5453);
	if (pane) {      // through tinted film
		col = cabin(at, normalize(at - eye), kind) * vec3(0.62, 0.68, 0.70);
	}
	vec3 q = at + vec3(which * 3.7, 0.0, which * 1.3);
	float n = noise(q * 3.0) * 0.6 + noise(q * 11.0) * 0.4;
	float lies = smoothstep(0.35, 0.95, up.y) * (0.45 + 0.55 * n) + smoothstep(0.75, 0.2, at.y) * (0.25 + 0.75 * n) * 0.7;
	lies = clamp(lies * dust * (pane ? 0.35 : 1.0), 0.0, 0.85);   // glass keeps less
	// rain has run down what stands, thickest from the seams and the roof's edge
	float runs = smoothstep(0.52, 0.80, noise(vec3((q.x + q.z) * 13.0, q.y * 0.9, 1.0)) * 0.7 + noise(vec3((q.x - q.z) * 31.0, q.y * 1.7, 5.0)) * 0.4) * smoothstep(0.45, 0.1, abs(up.y));
	runs *= m.g > 0.85 ? 0.0 : 1.0;
	lies = max(lies, runs * dust * (pane ? 0.14 : 0.16));
	col = mix(col, vec3(0.27, 0.245, 0.205), lies);
	col = mix(col, vec3(0.055, 0.052, 0.046), runs * dust * (pane ? 0.05 : 0.30) * smoothstep(0.02, 0.5, dot(col, vec3(0.33))));
	rough = mix(rough, 0.92, clamp(lies * 1.5, 0.0, 1.0));
	metal *= 1.0 - lies;
	if (burnt > 0.0) {
		vec3 char_ = mix(vec3(0.022, 0.020, 0.019), vec3(0.20, 0.085, 0.035), smoothstep(0.45, 0.75, noise(q * 2.2) * 0.65 + noise(q * 17.0) * 0.35));
		char_ = mix(char_, vec3(0.24, 0.23, 0.22), smoothstep(0.62, 0.8, noise(q * 5.0)) * 0.5);
		col = mix(col, (c.a > 0.5 || m.r > 0.5) ? char_ : vec3(0.004), burnt);
		rough = mix(rough, 0.95, burnt);
		metal *= 1.0 - burnt;
	}
	// The relief, in a frame made from the picture's own directions on the surface.
	vec3 px = dFdx(VERTEX); vec3 py = dFdy(VERTEX); vec2 ux = dFdx(UV); vec2 uy = dFdy(UV);
	vec3 a = cross(py, NORMAL); vec3 b = cross(NORMAL, px);
	vec3 t = a * ux.x + b * uy.x; vec3 s = a * ux.y + b * uy.y;
	float k = inversesqrt(max(max(dot(t, t), dot(s, s)), 1e-12));
	float spread = abs(ux.x) + abs(ux.y) + abs(uy.x) + abs(uy.y);   // plain-coloured parts sit on one dot: no directions there
	vec3 r = texture(relief, UV).xyz * 2.0 - 1.0;
	r.z = sqrt(max(1.0 - dot(r.xy, r.xy), 0.0));
	if (spread > 2e-6) {
		NORMAL = normalize(t * k * r.x - s * k * r.y + NORMAL * max(r.z, 0.2));
	}
#ifdef DRIVEN
	if (!FRONT_FACING) {
		col = up.y > 0.5 ? vec3(0.30, 0.29, 0.27) : vec3(0.045, 0.045, 0.048);
		rough = 0.95;
		metal = 0.0;
	}
#endif
	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = 0.5;
	CLEARCOAT = c.a * (1.0 - burnt) * (1.0 - clamp(lies * 1.6, 0.0, 1.0)) * 0.6;      // the lacquer over the paint
	CLEARCOAT_ROUGHNESS = 0.07;
}
