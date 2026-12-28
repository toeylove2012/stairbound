shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform float t = 0.0; uniform float on = 0.0; uniform float full = 0.0;
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; float s = length(MODEL_MATRIX[0].xyz); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * s, 1.0); }
void fragment() { vec2 u = (UV - 0.5) * 2.0; float r = length(u), k = fract(t * 0.9), a = atan(u.x, u.y) / TAU + 0.5; float g = smoothstep(0.05, 0.0, abs(r - mix(0.95, 0.52, k))) * k * 0.9 + smoothstep(0.022, 0.0, abs(r - 0.5)) * 0.55 + smoothstep(0.05, 0.0, abs(r - 0.5)) * step(a, full) * 0.9; ALBEDO = vec3(1.0, 0.62, 0.45) * g * on; }
