shader_type spatial;
// A line of light from `a` to `b` that always faces us: a thread, a string, a beam. head and tail: which part of it is there.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 a = vec3(0.0); uniform vec3 b = vec3(1.0); uniform float w = 0.1; uniform float w2 = -1.0; uniform vec3 tint = vec3(1.0); uniform float head = 1.0; uniform float tail = 0.0; uniform float core = 1.0; uniform float t = 0.0; uniform float wave = 0.0; uniform float freq = 2.0; uniform float sag = 0.0; uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float smoke = 0.0; uniform vec3 bend = vec3(0.0);
void vertex() {
	float u = UV.x; vec3 p = mix(a, b, u) + bend * 4.0 * u * (1.0 - u), d = normalize(b - a + bend * 4.0 * (1.0 - 2.0 * u)), s = normalize(cross(d, normalize(CAMERA_POSITION_WORLD - p)));
	p += s * wave * sin(u * PI * freq) * cos(t * 47.0) - vec3(0.0, sag * 4.0 * u * (1.0 - u), 0.0); float ww = w2 < 0.0 ? w : mix(w, w2, u); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + s * (UV.y - 0.5) * ww, 1.0);
}
void fragment() {
	float u = UV.x, y = abs(UV.y - 0.5) * 2.0, on = smoothstep(head + 0.001, head - 0.015, u) * smoothstep(tail - 0.001, tail + 0.015, u); float n = mix(1.0, texture(noise, vec2(u * 1.7 - t * 0.25, UV.y * 0.35 + t * 0.07)).g * 1.6, smoke);
	ALBEDO = (tint * pow(max(0.0, 1.0 - y), 2.2) * n + mix(tint, vec3(1.0), 0.75) * smoothstep(0.32, 0.0, y) * core) * on;
}
