shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
global uniform float noche;
void vertex() { if (noche < 0.05) VERTEX = vec3(0.0, -50.0, 0.0); }
void fragment() { float r = clamp(1.0 - length(UV), 0.0, 1.0); ALBEDO = COLOR.rgb * r * r * noche * 0.5; }
