shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform vec3 alto : source_color; uniform vec3 bajo : source_color; uniform vec3 sol_color : source_color;
uniform vec3 sol_dir; uniform float noche_c; uniform float nubes; uniform float gris;
varying vec3 d;
float h(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { d = VERTEX; }
void fragment() {
	vec3 v = normalize(d);
	float y = max(v.y, 0.0);
	vec3 c = mix(bajo, alto, pow(y, 0.55));
	float s = max(dot(v, normalize(sol_dir)), 0.0);
	c += sol_color * (smoothstep(0.9988, 0.9994, s) * 1.4 + pow(s, 24.0) * 0.28) * (1.0 - gris);
	if (v.y > 0.02) {
		vec2 q = v.xz / (v.y + 0.22) * 1.5 + vec2(TIME * 0.006, 0.0);
		float k = n(q * 1.4) * 0.6 + n(q * 3.1) * 0.4;
		float m = smoothstep(0.72 - nubes * 0.45, 0.8 - nubes * 0.38, k) * smoothstep(0.02, 0.2, v.y);
		c = mix(c, mix(bajo, vec3(1.0), 0.7 * (1.0 - noche_c)) * (1.0 - 0.35 * gris), m * 0.8);
		vec2 g = floor(v.xz / (v.y + 0.4) * 260.0);
		c += vec3(step(0.9975, h(g + 0.5))) * noche_c * step(0.12, v.y) * (1.0 - m) * (1.0 - gris) * 0.8 * h(g + 3.0);
	}
	ALBEDO = c;
}
