shader_type spatial;
render_mode depth_test_disabled, unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint = vec3(1.0, 0.5, 0.15); uniform float amount = 0.0; uniform sampler2D noise : repeat_enable; uniform float t = 0.0;
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; float s = length(MODEL_MATRIX[0].xyz); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * s, 1.0); }
void fragment() { float d = length(UV - 0.5) * 2.0; ALBEDO = tint * pow(max(0.0, 1.0 - d), 2.4) * amount; }
