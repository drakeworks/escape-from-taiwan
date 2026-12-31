shader_type spatial;
render_mode cull_disabled;
// The parts of the street (WP-208, tools/assets/street): the colour on the vertices (its square root), roughness and metal in UV2; where UV2.x is
// over a half the vertex takes the copy's own colour (INSTANCE_CUSTOM.rgb; .a: how old, 0..1; below 0: as old, but indoors, where no rain has run down it). Rust and soot by age.

uniform sampler2D labels : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grime : filter_linear_mipmap, repeat_enable;
uniform sampler2D mirror_street : source_color, filter_linear_mipmap, repeat_enable;    // what the mirrors show (KI-069, tools/assets/street/mirror_world.py)
uniform sampler2D mirror_room : source_color, filter_linear_mipmap, repeat_enable;
uniform float lit = 0.0;                     // the city's lamps, 0 by day, 1 at night: what burns (own.a over 2) glows

uniform float wet = 0.0;                     // rain on it (StreetKit.set_wet)

varying vec3 at;
varying vec3 up;
varying flat vec4 own;
#include "res://assets/street/grain.gdshaderinc"

varying vec3 op;                             // where on the thing itself, metres
varying vec3 on;
varying flat vec2 shift;                     // no two copies show the same piece of grain

void vertex() {
	vec3 big = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	op = VERTEX * big;
	on = NORMAL / big;
	shift = fract(MODEL_MATRIX[3].xz * vec2(0.371, 0.617));
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	own = INSTANCE_CUSTOM;
}

void fragment() {
	vec3 col = COLOR.rgb * COLOR.rgb * texture(labels, UV).rgb;
	float metal = UV2.y;
	bool tinted = UV2.x > 0.5;
	float rough = tinted ? UV2.x * 2.0 - 1.0 : UV2.x * 2.0;
	if (tinted) {
		col *= own.rgb;
	}
	float bare = rough;
	// what it is made of, seen from near
	vec3 nn = NORMAL;
	grained(COLOR.a, op, on, shift, VERTEX, dFdx(op), dFdy(op), dFdx(VERTEX), dFdy(VERTEX), nn, col, rough);
	NORMAL = nn;
	bool lies = abs(up.y) > 0.6;
	vec2 m = lies ? at.xz : (abs(up.x) > abs(up.z) ? at.zy : at.xy);
	vec3 g = texture(grime, vec2(m.x, -m.y) / vec2(2.3, 3.7)).rgb;
	bool inside = own.a < -0.001;
	g.r *= (lies || inside) ? 0.0 : 1.0;   // rain runs down what stands
	vec3 g2 = texture(grime, vec2(m.x + at.y * 0.13, m.y) / 3.3).rgb;
	float old = inside ? -own.a : (own.a > 3.5 ? own.a - 4.0 : (own.a > 1.5 ? own.a - 2.0 : own.a));
	float soot = clamp(g.r * 0.9 + (g.g - 0.35) * 0.9, 0.0, 1.0) * ((inside ? 0.10 : 0.25) + 0.6 * old);
	col *= mix(vec3(1.0), vec3(0.30, 0.29, 0.27), soot);
	if (tinted && metal > 0.1) {   // painted iron: rust where the paint has gone
		float r = smoothstep(0.90 - 0.26 * old, 1.02 - 0.24 * old, g2.g * 0.75 + g2.b * 0.45);
		col = mix(col, vec3(0.16, 0.065, 0.028) * (0.6 + g2.b), r);
		rough = mix(rough, 0.95, r);
		metal *= 1.0 - r;
	}
	col = mix(col, vec3(0.20, 0.185, 0.155), smoothstep(0.75, 1.0, up.y) * 0.35 * (bare < 0.54 ? 1.0 : 0.0));   // dust
	if (own.a > 3.5) {   // a lit room: its panes, brighter where the curtain is
		float r0 = tinted ? UV2.x * 2.0 - 1.0 : UV2.x * 2.0;
		bool pane = metal < 0.05 && (r0 < 0.14 || r0 > 0.945 || abs(r0 - 0.45) < 0.02 || abs(r0 - 0.70) < 0.015);
		EMISSION = pane ? own.rgb * lit * (r0 < 0.14 ? 0.55 : 0.95) * (0.65 + 0.5 * g2.b) : vec3(0.0);
	}
	else EMISSION = own.a > 1.5 ? col * vec3(3.2, 2.4, 1.6) * lit * (0.55 + 0.45 * (1.0 - abs(up.y))) : vec3(0.0);
	float w_ = (inside ? 0.0 : wet) * (0.45 + 0.55 * smoothstep(0.2, 0.9, up.y));
	col *= mix(1.0, 0.74, w_);
	rough = mix(rough, min(rough, 0.24), w_ * 0.85);
	ALBEDO = col;
	ROUGHNESS = clamp(rough + soot * 0.3, 0.05, 1.0);
	METALLIC = metal;
	SPECULAR = rough > 0.68 && metal < 0.05 ? 0.0 : 0.45;   // leaves, cloth and wood would mirror the sky at a low angle
	bool bent = metal > 0.97 && abs(UV2.x - 0.030) < 0.002;                   // the convex one at a corner
	bool flat_ = !tinted && abs(metal - 0.35) < 0.02 && abs(UV2.x - 0.025) < 0.002;   // one on a wall
	if (bent || flat_) {
		vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
		vec3 d = normalize((INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz);
		if (flat_) {   // the picture was taken by one that looks along +x: turned to where this one looks
			vec3 f = normalize(vec3(n.x, 0.0, n.z) + vec3(1e-5, 0.0, 0.0));
			d = vec3(dot(d, f), d.y, dot(d, vec3(-f.z, 0.0, f.x)));
		}
		vec2 uv = vec2(atan(d.x, -d.z) / 6.2831853 + 0.5, acos(clamp(d.y, -1.0, 1.0)) / 3.14159265);
		float dirt = 1.0 - 0.35 * soot;
		if (bent) {
			vec3 day = textureLod(mirror_street, vec2(uv.x, clamp(uv.y, 0.004, 0.996) * 0.5), 0.8).rgb;
			vec3 night = textureLod(mirror_street, vec2(uv.x, 0.5 + clamp(uv.y, 0.004, 0.996) * 0.5), 0.8).rgb;
			ALBEDO = day * (1.0 - lit) * dirt;
			EMISSION = mix(day * 0.22, night * 0.9, lit) * dirt;
		} else {
			ALBEDO = textureLod(mirror_room, uv, 0.5).rgb * dirt;
			EMISSION = vec3(0.0);
		}
		METALLIC = 0.0;
		ROUGHNESS = 0.06;
		SPECULAR = 0.35;
	}
}
