// What things are made of, seen from near (WP-227): shared by part.gdshader and leaf.gdshader. The vertex's alpha says which of the sixteen kinds and
// along which axis its grain runs ((kind * 4 + axis) / 255; 252 and over: none); the picture is laid on the thing itself, in metres, from the side one looks at.

uniform sampler2DArray grain : filter_linear_mipmap_anisotropic, repeat_enable;          // tools/assets/street/grain.py

// By kind (tools/assets/street/kinds.py): nothing, wood, split bamboo, brushed metal, painted sheet, plastic, cloth, china, card, stone, rubber, baked, wicker, leather, bark, film
const float TILE[16] = { 0.7, 0.6, 0.30, 0.5, 0.8, 0.5, 0.20, 0.8, 0.4, 0.7, 0.25, 0.10, 0.16, 0.14, 0.8, 0.35 };      // metres a square covers
const float BEND[16] = { 0.3, 0.8, 0.9, 0.30, 0.22, 0.35, 0.8, 0.22, 0.6, 0.8, 0.7, 0.8, 1.0, 0.8, 1.0, 0.7 };              // how much of its lie
const float TONE[16] = { 0.6, 0.95, 0.85, 0.6, 0.6, 0.65, 0.85, 0.6, 0.9, 0.85, 0.9, 0.9, 0.9, 1.0, 1.0, 0.9 };          // of its light and dark
const float DULL[16] = { 0.3, 0.35, 0.3, 0.30, 0.35, 0.35, 0.1, 0.35, 0.1, 0.2, 0.3, 0.3, 0.2, 0.3, 0.1, 0.2 };        // of its shine

void grained(float code_, vec3 op, vec3 on, vec2 shift, vec3 v, vec3 px, vec3 py, vec3 vx, vec3 vy, inout vec3 n, inout vec3 col, inout float rough) {
	int code = int(code_ * 255.0 + 0.5);
	float close_ = 1.0 - smoothstep(9.0, 15.0, -v.z);
	if (code < 252 && close_ > 0.01) {
		int kind = min(code / 4, 15);
		int g_ = min(code - kind * 4, 2);
		vec3 a_ = abs(on);
		int n_ = a_.x > a_.y ? (a_.x > a_.z ? 0 : 2) : (a_.y > a_.z ? 1 : 2);   // the side of the thing one looks at
		if (g_ == n_) {
			g_ = (n_ + 1) % 3;
		}
		int o_ = 3 - n_ - g_;
		float k = 1.0 / TILE[kind];
		vec2 u1 = vec2(px[o_], px[g_]) * k;
		vec2 u2 = vec2(py[o_], py[g_]) * k;
		vec4 d = textureGrad(grain, vec3(vec2(op[o_], op[g_]) * k + shift, float(kind)), u1, u2);
		vec3 c2 = cross(vy, n);
		vec3 c1 = cross(n, vx);
		vec3 T = c2 * u1.x + c1 * u2.x;
		vec3 B = c2 * u1.y + c1 * u2.y;
		float inv = inversesqrt(max(max(dot(T, T), dot(B, B)), 1e-16));
		vec2 lie = (d.rg * 2.0 - 1.0) * BEND[kind] * close_;
		n = normalize(T * inv * lie.x + B * inv * lie.y + n * sqrt(max(1.0 - dot(lie, lie), 0.05)));
		col *= max(1.0 + (d.b * 2.0 - 1.0) * TONE[kind] * close_, 0.05);
		rough = clamp(rough + (d.a * 2.0 - 1.0) * DULL[kind] * close_, 0.04, 1.0);
	}
}
