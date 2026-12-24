shader_type spatial;
render_mode specular_disabled;
global uniform vec4 cielo_color : source_color;
global uniform float noche;
varying vec3 w; varying vec3 col;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; col = COLOR.rgb; }
void fragment() {
	float a = sin(w.x * 0.35 + TIME * 1.1 + sin(w.z * 0.22 + TIME * 0.6) * 2.0) * sin(w.z * 0.5 - TIME * 0.8 + sin(w.x * 0.15) * 2.0);
	float foam = smoothstep(0.82, 0.95, a);
	float shore = smoothstep(287.0 + sin(TIME * 0.7 + w.x * 0.05) * 1.4, 283.0, w.z) * step(268.0, w.z);
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = mix(col, vec3(1.0), foam * 0.35 + shore * 0.6);
	EMISSION = cielo_color.rgb * (0.08 + f * 0.4);
	ROUGHNESS = 1.0;
}
