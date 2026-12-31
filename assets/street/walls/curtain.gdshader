shader_type spatial;
// A tower's wall of glass (WP-208): panes in thin frames, a dark band at every floor, a dim office behind each one, seen into at an angle, blinds
// down here and there, panes cracked, boarded or gone.

uniform vec2 pane = vec2(1.5, 3.8);          // a pane's width, a storey's height (m)
uniform float band = 0.28;                   // how much of a storey is spandrel
uniform vec4 glass : source_color = vec4(0.13, 0.19, 0.22, 1.0);
uniform vec4 frame : source_color = vec4(0.34, 0.36, 0.37, 1.0);
uniform float foot = 0.15;                   // where the storeys begin
uniform sampler2D grime : filter_linear_mipmap, repeat_enable;

varying vec3 at;
varying vec3 nrm;

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.31, 289.17))) * 15731.743); }

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(nrm);
	bool ew = abs(n.x) > abs(n.z);
	vec2 m = vec2(ew ? at.z : at.x, at.y - foot);
	vec2 q = m / pane;
	vec2 cell = floor(q);
	vec2 f = fract(q);
	vec2 w = fwidth(q);
	float far = smoothstep(0.25, 0.9, max(w.x, w.y));
	float r = hash(cell);
	float r2 = hash(cell + 17.3);
	// The room behind: a box one pane wide (three panes to a room), five metres deep.
	vec3 ray = normalize(at - CAMERA_POSITION_WORLD);
	vec3 side = ew ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	vec3 d = vec3(dot(ray, side), ray.y, max(-dot(ray, n), 0.05));
	vec3 room = vec3(pane.x * 4.0, pane.y, 5.5);
	vec2 rm = vec2(mod(m.x, room.x), mod(m.y, room.y));
	vec3 inv = 1.0 / d;
	float tx = ((d.x > 0.0 ? room.x : 0.0) - rm.x) * inv.x;
	float ty = ((d.y > 0.0 ? room.y * 0.93 : 0.0) - rm.y) * inv.y;
	float tz = room.z * inv.z;
	float t = min(tx, min(ty, tz));
	vec3 hit = vec3(rm, 0.0) + d * t;
	vec2 rc = floor(m / room.xy);
	vec3 wall = mix(vec3(0.20, 0.19, 0.17), vec3(0.14, 0.15, 0.16), hash(rc + 5.0));
	vec3 inside = t == tz ? wall * 0.5 : (t == ty ? (d.y > 0.0 ? vec3(0.17, 0.17, 0.165) * (0.7 + 0.5 * step(0.5, fract(hit.x * 0.8)) * step(0.72, fract(hit.z * 0.5))) : vec3(0.05, 0.048, 0.045)) : wall * 0.7);
	inside *= exp(-hit.z * 0.32);
	if (t == tz && hash(rc + 9.0) < 0.5) {   // something stands at the back
		inside *= hit.y < 1.1 + hash(rc) ? 0.55 : 1.0;
	}
	float blind = r < 0.30 ? 0.25 + 0.75 * r2 : 0.0;
	float up = (f.y - band) / (1.0 - band);
	float down = step(1.0 - blind, up) * step(0.0, up);
	inside = mix(inside, vec3(0.42, 0.41, 0.37) * (0.75 + 0.25 * step(0.5, fract(m.y * 14.0))) * 0.7, down * (1.0 - far));
	float fres = pow(1.0 - clamp(d.z, 0.0, 1.0), 3.0);
	vec3 col = mix(inside, glass.rgb, 0.30 + 0.25 * fres);
	float rough = 0.06;
	float metal = 0.0;
	float spec = 0.65;
	col = mix(col, glass.rgb * 0.55 + vec3(0.02), far * 0.8);
	if (r2 > 0.985) {   // gone: the hole is black
		col = vec3(0.012);
		rough = 0.9;
		spec = 0.0;
	} else if (r2 > 0.972) {   // boarded up
		col = vec3(0.34, 0.25, 0.16) * (0.8 + 0.3 * hash(vec2(floor(m.y * 6.0), cell.x)));
		rough = 0.85;
		spec = 0.1;
	}
	float span = 1.0 - smoothstep(band - w.y, band + w.y, f.y);
	col = mix(col, frame.rgb * 0.45, span);
	rough = mix(rough, 0.30, span);
	vec2 e = min(f, 1.0 - f) * pane;
	float bar = max(1.0 - smoothstep(0.03, 0.03 + w.x * pane.x, e.x), 1.0 - smoothstep(0.035, 0.035 + w.y * pane.y, min(e.y, abs(f.y - band) * pane.y)));
	bar = mix(bar, 0.12, far);
	col = mix(col, frame.rgb, bar);
	rough = mix(rough, 0.45, bar);
	vec3 g = texture(grime, vec2(m.x, -m.y) / vec2(7.0, 11.0)).rgb;
	col *= mix(1.0, 0.66, clamp(g.r * 0.9 + (g.g - 0.5) * 0.5, 0.0, 1.0));
	rough += g.r * 0.18;
	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.04, 1.0);
	METALLIC = metal;
	SPECULAR = spec;
}
