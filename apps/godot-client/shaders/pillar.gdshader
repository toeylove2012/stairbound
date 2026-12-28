shader_type spatial;
// A column of power that comes down: streaks that run round it and fall, brighter at the edge. k: 0 thin and high .. 1 wide and gone.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float amount = 1.0; uniform float twist = 1.0; uniform vec3 c1 = vec3(1.0, 0.3, 0.05); uniform vec3 c2 = vec3(1.0, 0.8, 0.5); uniform float fine = 1.0; varying vec3 nw; varying vec3 pw;
void vertex() { pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nw = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() { float y = UV.y, n = texture(noise, vec2(UV.x * 1.0 * fine + y * twist * 0.35 - t * 0.9 * twist, y * 0.30 - t * 1.6)).g, m = texture(noise, vec2(UV.x * 3.0 * fine + y * twist - t * 1.3 * twist, y * 0.5 - t * 2.3)).r, f = 1.0 - abs(dot(nw, normalize(CAMERA_POSITION_WORLD - pw))); float a = smoothstep(0.42, 0.75, n * 0.6 + m * 0.5) * (0.35 + 0.9 * f) * smoothstep(0.0, 0.25, y) * smoothstep(1.0, 0.94, y); ALBEDO = (c1 * a + c2 * smoothstep(0.62, 0.9, n * 0.6 + m * 0.5) * 0.9) * amount; }
