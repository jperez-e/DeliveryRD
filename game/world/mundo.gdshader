shader_type spatial;
render_mode specular_disabled;
// Material único de la ciudad: todo el color viene en los vértices.
// COLOR.a = 1: opaco normal. 0.5..1: ventana que se enciende de noche. < 0.5: brilla siempre con su color.
// UV.x: cuánto mueve el viento ese vértice. UV.y = 1: suelo que se moja.
global uniform float noche;
global uniform float mojado;
global uniform vec4 cielo_color : source_color;
global uniform float viento;
varying vec3 col;
varying float up;

void vertex() {
	col = COLOR.rgb;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (UV.x > 0.0) {
		float s = sin(TIME * (1.1 + viento) + w.x * 0.13 + w.z * 0.17);
		VERTEX.x += s * UV.x * viento;
		VERTEX.z += cos(TIME * 1.3 + w.x * 0.2) * UV.x * viento * 0.5;
	}
	up = UV.y * step(0.7, (MODEL_MATRIX * vec4(NORMAL, 0.0)).y);
}

void fragment() {
	float w = mojado * up;
	ALBEDO = col * (1.0 - 0.38 * w);
	ROUGHNESS = 1.0;
	vec3 e = vec3(0.0);
	if (COLOR.a < 0.5) {
		e = col * (0.55 + 1.1 * noche);
	} else if (COLOR.a < 0.995) {
		e = mix(vec3(1.0, 0.62, 0.25), vec3(0.75, 0.88, 1.0), step(0.75, COLOR.a)) * noche * 0.85;
	}
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = e + cielo_color.rgb * f * w * 0.55;
}
